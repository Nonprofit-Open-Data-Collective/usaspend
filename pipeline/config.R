## Shared settings and helpers for the nonprofit database pipeline.
##
## Every machine-specific path comes from an environment variable, so the same
## scripts run on the laptop that holds the 2026-09 database and on a fresh
## machine. Set them in ~/.Renviron or in the shell before calling a driver:
##
##   USASPEND_ROOT       data root            (default ~/Documents/USASPEND)
##   USASPEND_OUT        output database dir (set by the drivers)
##   USASPEND_KIT        folder holding crosswalk_full.csv + bmf_subset.csv
##                       (default <root>/build_kit; see make_build_kit.R)
##   USASPEND_DUCK_MEM   duckdb memory ceiling for the archive scan (default 36GB)
##   USASPEND_ARCHIVES   stage 20 only: ";"-separated archive folder names to
##                       scan (default: the newest snapshot of every FY x family)
##
## The 2026-09 database in <root>/NONPROFIT is read-only to this pipeline:
## a run whose output dir resolves to it stops before writing anything.

suppressPackageStartupMessages({ library(data.table); library(DBI) })

norm <- function(p) normalizePath(p, winslash = "/", mustWork = FALSE)
fs   <- function(x) gsub("\\\\", "/", x)

## On Windows R expands "~" to Documents, so build the default from USERPROFILE
home <- if (.Platform$OS.type == "windows") Sys.getenv("USERPROFILE") else Sys.getenv("HOME")
root <- norm(Sys.getenv("USASPEND_ROOT", file.path(home, "Documents", "USASPEND")))
arch      <- file.path(root, "ARCHIVE")
base_od   <- file.path(root, "NONPROFIT")            # the 2026-09 database: never written
kit       <- norm(Sys.getenv("USASPEND_KIT", file.path(root, "build_kit")))
xw_path   <- file.path(kit, "crosswalk_full.csv")
bmf_path  <- file.path(kit, "bmf_subset.csv")
duck_mem  <- Sys.getenv("USASPEND_DUCK_MEM", "36GB")
od        <- norm(Sys.getenv("USASPEND_OUT", ""))

guard_out <- function(dir = od) {
  if (!nzchar(dir)) stop("USASPEND_OUT is not set.")
  if (identical(tolower(norm(dir)), tolower(norm(base_od))))
    stop("Refusing to write into ", base_od, ": the 2026-09 database is kept untouched until wrap-up.")
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  invisible(dir)
}

stamp <- function(...) {
  cat(format(Sys.time(), "[%Y-%m-%d %H:%M:%S] "), ..., "\n", sep = "")
  flush.console()
}

## Archive file names carry the snapshot date: FY2026_All_Assistance_Full_20261206
archive_info <- function(names) {
  m <- regmatches(names, regexec("^FY([0-9]{4})_All_(Assistance|Contracts)_Full_([0-9]{8})", names))
  data.table(name = names,
             fy = as.integer(vapply(m, `[`, "", 2)),
             family = vapply(m, `[`, "", 3),
             snapshot = as.Date(vapply(m, `[`, "", 4), "%Y%m%d"))
}

## Newest unpacked snapshot of every FY x family under ARCHIVE
latest_archive_dirs <- function(fys = NULL) {
  d <- list.dirs(arch, recursive = FALSE, full.names = FALSE)
  a <- archive_info(d)[!is.na(fy)]
  if (!is.null(fys)) a <- a[fy %in% fys]
  a <- a[order(fy, family, -as.numeric(snapshot))][, .SD[1], by = .(fy, family)]
  a[]
}

current_fy <- function(d = Sys.Date()) {
  y <- as.integer(format(d, "%Y")); if (as.integer(format(d, "%m")) >= 10) y + 1L else y
}

## ---- archive manifest + download, patient about the host's rate limiting ----
## Measured 2026-09-18 and again 2026-12-16: while files.usaspending.gov is
## rate-limiting a client, list_monthly_files answers {"monthly_files": []} for
## every year. An empty manifest is an outage, not an empty archive.
get_manifest <- function(fys, cache, max_wait_h = 7) {
  if (file.exists(cache)) {
    m <- readRDS(cache)
    if (nrow(m) >= 2L * length(fys)) { stamp("manifest from cache: ", nrow(m), " archives"); return(m) }
  }
  for (i in seq_len(max_wait_h * 6)) {
    probe <- suppressWarnings(usaspend::us_archive_manifest(max(fys), "assistance"))
    if (nrow(probe) >= 1L) {
      m <- suppressWarnings(usaspend::us_archive_manifest(fys))
      if (nrow(m) >= 2L * length(fys)) {
        ## if a year lists more than one Full file, keep the newest
        m[, snapshot := archive_info(tools::file_path_sans_ext(file_name))$snapshot]
        m <- m[order(fiscal_year, type, -as.numeric(snapshot))][, .SD[1], by = .(fiscal_year, type)]
        saveRDS(m, cache); stamp("manifest: ", nrow(m), " archives, snapshot ", paste(unique(m$snapshot), collapse = ", "))
        return(m)
      }
      stamp("manifest returned ", nrow(m), " of ", 2L * length(fys), "; waiting 10 min")
    } else stamp("manifest empty (host rate limit?); attempt ", i, ", waiting 10 min")
    Sys.sleep(600)
  }
  stop("Archive manifest never resolved. Check https://www.usaspending.gov/download_center/award_data_archive")
}

download_archives <- function(man, max_passes = 36) {
  options(usaspend.cache_dir = root)        # us_cache_dir("archive") -> <root>/archive (= ARCHIVE on Windows)
  done <- function(m) "csv_dir" %in% names(m) &&
    all(vapply(m$csv_dir, function(d) dir.exists(d) && length(list.files(d, "[.]csv$")) > 0, logical(1)))
  for (pass in seq_len(max_passes)) {
    stamp("download pass ", pass)
    man <- tryCatch(usaspend::us_archive_download(man, unpack = TRUE), error = function(e) { stamp("pass error: ", conditionMessage(e)); man })
    if (done(man)) { stamp("all ", nrow(man), " archives unpacked"); return(man) }
    stamp("incomplete; waiting 10 min"); Sys.sleep(600)
  }
  stop("Archives still incomplete after ", max_passes, " passes.")
}

## ---- run one stage script in its own R process --------------------------------
## Stages hold 10-20 GB in memory; a fresh process per stage returns it to the
## OS. Output goes to <out>/logs/<stage>.log.
pipeline_dir <- function() {
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f)) dirname(norm(f[1])) else norm("pipeline")
}

run_stage <- function(script, out = od, env = character()) {
  logs <- file.path(out, "logs"); dir.create(logs, recursive = TRUE, showWarnings = FALSE)
  marker <- file.path(out, "state", paste0(basename(script), ".done"))
  if (file.exists(marker)) { stamp("skip ", basename(script), " (done; delete ", marker, " to rerun)"); return(invisible(TRUE)) }
  dir.create(dirname(marker), showWarnings = FALSE)
  log <- file.path(logs, sub("[.]R$", ".log", basename(script)))
  stamp("run ", basename(script), "  -> ", log)
  rs <- file.path(R.home("bin"), "Rscript")
  ## system2(env =) is not honoured on Windows: set the variables in this
  ## process, which the child inherits, and restore them afterwards
  envs <- c(USASPEND_ROOT = root, USASPEND_OUT = out, USASPEND_KIT = kit,
            USASPEND_DUCK_MEM = duck_mem, env)
  old <- Sys.getenv(names(envs), unset = NA, names = TRUE)
  do.call(Sys.setenv, as.list(envs))
  on.exit({ for (n in names(old)) if (is.na(old[[n]])) Sys.unsetenv(n) else do.call(Sys.setenv, setNames(list(old[[n]]), n)) }, add = TRUE)
  t0 <- Sys.time()
  st <- system2(rs, shQuote(script), stdout = log, stderr = log)
  mins <- round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
  if (!identical(st, 0L)) stop(basename(script), " failed (exit ", st, ") after ", mins, " min; see ", log)
  writeLines(format(Sys.time()), marker)
  stamp("done ", basename(script), " in ", mins, " min")
  invisible(TRUE)
}

write_build_info <- function(out, info) {
  f <- file.path(out, "BUILD_INFO.json")
  old <- if (file.exists(f)) jsonlite::read_json(f) else list()
  jsonlite::write_json(utils::modifyList(old, info), f, auto_unbox = TRUE, pretty = TRUE)
}
