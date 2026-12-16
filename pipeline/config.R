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

## Archive file names carry the agency and the snapshot date:
##   FY2026_All_Assistance_Full_20260906   (all agencies; published until 2026-09)
##   FY2026_012_Assistance_Full_20261206   (one agency, by toptier code; from 2026-12)
archive_info <- function(names) {
  m <- regmatches(names, regexec("^FY([0-9]{4})_([^_]+)_(Assistance|Contracts)_Full_([0-9]{8})", names))
  g <- function(i) vapply(m, function(x) if (length(x)) x[i] else NA_character_, "")
  data.table(name = names, fy = as.integer(g(2)), agency = g(3), family = g(4),
             snapshot = as.Date(g(5), "%Y%m%d"))
}

## Unpacked archives under ARCHIVE from the newest snapshot only. A snapshot is
## either one "All" file per FY x family or one file per agency; never mix them.
latest_archive_dirs <- function(fys = NULL) {
  d <- list.dirs(arch, recursive = FALSE, full.names = FALSE)
  a <- archive_info(d)[!is.na(fy)]
  if (!is.null(fys)) a <- a[fy %in% fys]
  a[snapshot == max(snapshot)][order(fy, family, agency)]
}

current_fy <- function(d = Sys.Date()) {
  y <- as.integer(format(d, "%Y")); if (as.integer(format(d, "%m")) >= 10) y + 1L else y
}

## ---- archive manifest + download --------------------------------------------
## Measured 2026-12-16: the all-agency archives are no longer published.
## list_monthly_files answers {"monthly_files": []} for agency "all" in every
## year, and FY2026_All_*_Full_20261206.zip is 403, while the per-agency
## files (FY2026_012_Assistance_Full_20261206.zip) list and download normally.
## So the manifest is built agency by agency: 112 award agencies x FY x family.
## Each answer is cached, so an interrupted listing resumes where it stopped.
##
## The host also answers [] while rate-limiting (measured 2026-09-18), so an
## empty answer is only trusted if a known-good probe (USDA assistance) still
## lists files right after it.
list_award_agencies <- function() {
  r <- usaspend:::us_api_try("bulk_download/list_agencies/", body = list(type = "award_agencies"))
  if (!r$ok) stop("list_agencies failed: ", r$error)
  a <- c(r$result$agencies$cfo_agencies, r$result$agencies$other_agencies)
  unique(rbindlist(lapply(a, function(x) data.table(agency_id = as.integer(x$toptier_agency_id),
                                                    code = as.character(x$toptier_code), name = x$name))))
}

list_files_1 <- function(agency_id, fy, type) {
  for (k in 1:4) {
    r <- usaspend:::us_api_try("bulk_download/list_monthly_files/",
                               body = list(agency = agency_id, fiscal_year = fy, type = type))
    if (r$ok) {
      f <- r$result$monthly_files
      return(if (length(f)) rbindlist(lapply(f, function(x) data.table(
        fiscal_year = fy, type = type, agency_id = agency_id, file_name = x$file_name,
        url = x$url, updated_date = as.Date(x$updated_date)))) else data.table())
    }
    Sys.sleep(30 * k)
  }
  NULL                                                        # transport failure: retry on the next pass
}

probe_ok <- function(fy) {
  p <- list_files_1(14L, fy, "assistance")                    # USDA always has assistance files
  !is.null(p) && nrow(p) > 0
}

get_manifest <- function(fys, cache, max_wait_h = 7) {
  ag <- list_award_agencies()
  stamp(nrow(ag), " award agencies")
  grid <- CJ(agency_id = ag$agency_id, fiscal_year = as.integer(fys), type = c("assistance", "contracts"))
  grid[, key := paste(agency_id, fiscal_year, type, sep = "_")]
  got <- if (file.exists(cache)) readRDS(cache) else list()
  waits <- 0
  repeat {
    todo <- grid[!key %in% names(got)]
    if (!nrow(todo)) break
    if (!probe_ok(max(fys))) {
      waits <- waits + 1
      if (waits > max_wait_h * 6) stop("Archive listing never answered. Check https://www.usaspending.gov/download_center/award_data_archive")
      stamp("archive listing empty for the USDA probe (rate limit?); waiting 10 min"); Sys.sleep(600); next
    }
    stamp("listing ", nrow(todo), " agency x FY x family combinations")
    for (i in seq_len(nrow(todo))) {
      res <- list_files_1(todo$agency_id[i], todo$fiscal_year[i], todo$type[i])
      if (is.null(res)) next
      ## an empty answer counts only if the probe still answers afterwards
      if (!nrow(res) && !probe_ok(max(fys))) { stamp("rate limit hit mid-listing; pausing"); break }
      got[[todo$key[i]]] <- res
      if (i %% 50 == 0) { saveRDS(got, cache); stamp("  listed ", i, " of ", nrow(todo)) }
      Sys.sleep(0.3)
    }
    saveRDS(got, cache)
  }
  m <- rbindlist(got, fill = TRUE)
  m <- m[grepl("_Full_", file_name)]
  m[, c("snapshot", "agency") := archive_info(tools::file_path_sans_ext(file_name))[, .(snapshot, agency)]]
  m <- m[!is.na(snapshot)][order(fiscal_year, type, agency, -as.numeric(snapshot))][, .SD[1], by = .(fiscal_year, type, agency)]
  if (uniqueN(m$snapshot) > 1) stamp("WARNING: agencies are on different snapshots: ", paste(sort(unique(m$snapshot)), collapse = ", "))
  stamp("manifest: ", nrow(m), " archives from ", uniqueN(m$agency), " agencies, snapshot ", format(max(m$snapshot)))
  m[]
}

download_archives <- function(man, max_passes = 36) {
  options(usaspend.cache_dir = root)        # us_cache_dir("archive") -> <root>/archive (= ARCHIVE on Windows)
  ## done = the zip reads back cleanly and every CSV it lists is unpacked
  ## (some small agencies' zips may hold no rows at all)
  done1 <- function(z, d) {
    if (!file.exists(z)) return(FALSE)
    l <- try(utils::unzip(z, list = TRUE)$Name, silent = TRUE)
    if (inherits(l, "try-error")) return(FALSE)
    all(file.exists(file.path(d, l[grepl("[.]csv$", l)])))
  }
  done <- function(m) "csv_dir" %in% names(m) && all(mapply(done1, m$zip_path, m$csv_dir))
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
