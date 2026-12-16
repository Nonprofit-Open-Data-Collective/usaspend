## Stage 20: filter annual archive CSVs to the crosswalk UEIs with duckdb. One
## raw parquet per archive, ALL columns kept (all_varchar), so harmonization can
## be re-run without re-scanning the CSVs. Resumable: an archive whose parquet
## exists is skipped.
##
## Each CSV part is scanned on its own and the parts are combined afterwards,
## with a fresh duckdb connection per archive: a whole-archive union_by_name
## scan of the COVID-era FY2020 assistance file exhausted a 40 GB limit, and a
## failed query left its memory pinned, failing every archive after it.
##
## Archives scanned: USASPEND_ARCHIVES (";"-separated folder names under
## ARCHIVE) or, by default, the newest snapshot of every FY x family.
.f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1]
source(file.path(dirname(normalizePath(.f)), "..", "config.R")); guard_out()
out <- file.path(od, "raw_parquet")
tmp <- file.path(od, "duck_tmp")
dir.create(out, recursive = TRUE, showWarnings = FALSE)

xw <- fread(xw_path, colClasses = "character")
ueis <- unique(toupper(trimws(xw$uei)))
ueis <- ueis[nchar(ueis) == 12]
cat("crosswalk UEIs:", length(ueis), "\n")

sel <- Sys.getenv("USASPEND_ARCHIVES", "")
dirs <- if (nzchar(sel)) file.path(arch, strsplit(sel, ";", fixed = TRUE)[[1]]) else file.path(arch, latest_archive_dirs()$name)
stopifnot(all(dir.exists(dirs)))
cat("archives:", length(dirs), "\n"); cat(" ", basename(dirs), sep = "\n  ")
unlink(list.files(out, "[.](part|p[0-9]+)$", full.names = TRUE))

open_con <- function() {
  con <- dbConnect(duckdb::duckdb())
  dbExecute(con, sprintf("SET memory_limit='%s'", duck_mem))
  dbExecute(con, "SET threads=8")
  dbExecute(con, "SET preserve_insertion_order=false")
  dbExecute(con, sprintf("SET temp_directory='%s'", fs(tmp)))
  dbWriteTable(con, "keep", data.frame(uei = ueis), overwrite = TRUE)
  con
}

n_err <- 0
for (d in dirs) {
  pq <- file.path(out, paste0(basename(d), ".parquet"))
  if (file.exists(pq)) { cat("skip", basename(d), "\n"); next }
  files <- list.files(d, "[.]csv$", full.names = TRUE)
  gb <- round(sum(file.size(files)) / 1e9, 1)
  t0 <- Sys.time()
  con <- open_con()
  pp <- character(0); res <- 0
  for (j in seq_along(files)) {
    pj <- fs(sprintf("%s.p%02d", pq, j))
    rj <- try(dbExecute(con, sprintf("COPY (
        SELECT r.* FROM read_csv('%s', header=true, all_varchar=true, delim=',',
                                 quote='\"', escape='\"', max_line_size=10000000) r
        WHERE upper(trim(r.recipient_uei)) IN (SELECT uei FROM keep)
      ) TO '%s' (FORMAT PARQUET, COMPRESSION ZSTD)", fs(files[j]), pj)), silent = TRUE)
    if (inherits(rj, "try-error")) { res <- rj; break }
    pp <- c(pp, pj); res <- res + rj
  }
  if (!inherits(res, "try-error")) {
    tmp_pq <- fs(paste0(pq, ".part"))
    r2 <- try(dbExecute(con, sprintf(
      "COPY (SELECT * FROM read_parquet([%s], union_by_name=true)) TO '%s' (FORMAT PARQUET, COMPRESSION ZSTD)",
      paste0("'", pp, "'", collapse = ","), tmp_pq)), silent = TRUE)
    if (inherits(r2, "try-error")) res <- r2 else file.rename(tmp_pq, pq)
  }
  try(dbDisconnect(con, shutdown = TRUE), silent = TRUE); rm(con); gc()
  unlink(c(pp, paste0(pq, ".part")))
  if (inherits(res, "try-error")) {
    n_err <- n_err + 1
    cat("ERROR", basename(d), ":", conditionMessage(attr(res, "condition")), "\n"); flush.console()
    next
  }
  mins <- round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
  cat(sprintf("%s  %5.1f GB csv -> %9d rows  %5.1f min  [%s]\n", basename(d), gb, res, mins,
              format(Sys.time(), "%H:%M"))); flush.console()
}
## the 2026-09 run left 8 GB of spill files behind; clean up after a good run
if (n_err) { cat("FILTER FAILED:", n_err, "archives errored\n"); quit(status = 1) }
unlink(tmp, recursive = TRUE)
cat("FILTER COMPLETE\n")
