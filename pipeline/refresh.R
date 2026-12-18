## Refresh the nonprofit database on the laptop that holds the 2026-09 build.
##
## Strategy (the thing the fresh build checks):
##   1. Current fiscal years (FY2026 on): download the newest full annual
##      archives (one per agency since 2026-12) and filter them again. These years change the most, and a
##      full re-pull also picks up deleted records.
##   2. Older years (FY2008-FY2025): keep the 2026-09 filtered rows, but replace
##      every transaction USAspending modified since then. The changes come from
##      one bulk download of all transactions whose last_modified_date falls
##      between the old snapshot and the new one, split by month and family.
##      Every key in that download is removed from the old rows (whoever the
##      recipient), then the crosswalk rows of the download are added back, so
##      corrections, deletions (code "D") and recipient changes all land.
##   3. Check that the per-agency files cover the old all-agency FY2026 file,
##      then rebuild stages 21-23 and 25 into a NEW folder, NONPROFIT_refresh.
##
## Nothing in NONPROFIT/ or the 2026-09 archives is modified; new archives are
## added next to the old ones in ARCHIVE/, and the change download goes to
## DELTA/. Resumable: rerun the same command after an interruption.
##
##   Rscript pipeline/refresh.R
##
## Needs: the usaspend package installed from this repo, the build kit
## (make_build_kit.R), ~60 GB free disk, ~64 GB RAM.
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1])), "config.R"))
suppressPackageStartupMessages(library(usaspend))
here <- pipeline_dir()
od <- guard_out(norm(Sys.getenv("USASPEND_OUT", file.path(root, "NONPROFIT_refresh"))))
st <- file.path(od, "state"); dir.create(st, recursive = TRUE, showWarnings = FALSE)
stopifnot("build kit missing: run make_build_kit.R" = file.exists(xw_path) && file.exists(bmf_path))
options(usaspend.cache_dir = root, timeout = 7200)
stamp("refresh -> ", od)

## ---- 1. newest archives for the current fiscal years --------------------------
fys <- 2026:current_fy()
cut <- as.Date(sprintf("%d-10-01", min(fys) - 1L))           # rows before this come from the 2026-09 build
man <- get_manifest(fys, file.path(st, "manifest.rds"))
snap <- max(man$snapshot)
base_snap <- max(archive_info(sub("[.]parquet$", "", list.files(file.path(base_od, "raw_parquet"))))$snapshot, na.rm = TRUE)
if (snap <= base_snap) stop("USAspending has not published a snapshot newer than ", base_snap, " yet.")
man <- download_archives(man)
new_dirs <- basename(man$csv_dir)
write_build_info(od, list(mode = "refresh", base_snapshot = format(base_snap), snapshot = format(snap),
                          archives_refetched = new_dirs, started = format(Sys.time())))

## ---- 2. changes to older years via the bulk download API ----------------------
base_pq <- list.files(file.path(base_od, "raw_parquet"), "[.]parquet$", full.names = TRUE)
base_pq <- base_pq[archive_info(sub("[.]parquet$", "", basename(base_pq)))$fy < min(fys)]
con <- dbConnect(duckdb::duckdb())
base_mod <- as.Date(dbGetQuery(con, sprintf(
  "SELECT max(TRY_CAST(left(last_modified_date, 10) AS DATE)) AS m FROM read_parquet([%s], union_by_name=true)",
  paste0("'", fs(base_pq), "'", collapse = ",")))$m)
dbDisconnect(con, shutdown = TRUE)
d_start <- base_mod - 3L                                     # overlap: de-duplication keeps the newest version
d_end   <- snap
ddir <- file.path(root, "DELTA", sprintf("%s_%s", d_start, d_end)); dir.create(ddir, recursive = TRUE, showWarnings = FALSE)
stamp("change window: last_modified_date ", d_start, " to ", d_end, " (2026-09 rows modified up to ", base_mod, ")")

codes <- list(
  Contracts  = c("A", "B", "C", "D", "IDV_A", "IDV_B", "IDV_B_A", "IDV_B_B", "IDV_B_C", "IDV_C", "IDV_D", "IDV_E"),
  Assistance = c("02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "-1"))

## One bulk download job, polled to the end. Returns the unzip folder or NULL.
## Download a finished job's zip. R's default 60 s timeout silently truncated
## the large monthly contract zips (2026-12-17), and a failed download used to
## throw away the whole finished job. Now: a long timeout, up to 4 tries of the
## download alone with doubling backoff, each failure logged with its reason,
## and the zip checked before it is accepted.
fetch_zip <- function(url, z, tries = 4, backoff = 30) {
  old <- options(timeout = max(3600, getOption("timeout"))); on.exit(options(old))
  for (k in seq_len(tries)) {
    msgs <- character()
    r <- withCallingHandlers(
      tryCatch(utils::download.file(url, z, mode = "wb", quiet = TRUE), error = function(e) e),
      warning = function(w) { msgs <<- c(msgs, conditionMessage(w)); invokeRestart("muffleWarning") })
    if (inherits(r, "error")) msgs <- c(msgs, conditionMessage(r))
    ok <- !length(msgs) && file.exists(z) && !inherits(try(utils::unzip(z, list = TRUE), silent = TRUE), "try-error")
    if (ok) return(TRUE)
    unlink(z)
    stamp("  zip download failed (", k, "/", tries, "): ",
          if (length(msgs)) msgs[1] else "file missing or not a readable zip")
    if (k < tries) Sys.sleep(backoff * 2^(k - 1))
  }
  FALSE
}
fetch_window <- function(family, from, to) {
  dest <- file.path(ddir, sprintf("%s_%s_%s", family, from, to))
  if (dir.exists(dest) && length(list.files(dest, "[.]csv$"))) return(dest)
  body <- list(filters = list(prime_award_types = I(codes[[family]]), date_type = "last_modified_date",
                              date_range = list(start_date = format(from), end_date = format(to))),
               file_format = "csv")
  r <- usaspend:::us_api_try("bulk_download/awards/", body = body)
  if (!r$ok) {                                               # older API versions want the agency spelled out
    body$filters$agencies <- list(list(type = "awarding", tier = "toptier", name = "All"))
    r <- usaspend:::us_api_try("bulk_download/awards/", body = body)
  }
  if (!r$ok) { stamp("  submit failed ", family, " ", from, "..", to, ": ", r$error); return(NULL) }
  fn <- r$result$file_name
  stamp("  submitted ", family, " ", from, "..", to, " -> ", fn)
  t0 <- Sys.time()
  repeat {
    Sys.sleep(30)
    s <- us_download_status(fn)
    if (identical(s$status, "finished")) break
    if (identical(s$status, "failed")) { stamp("  job failed: ", s$message %||% ""); return(NULL) }
    if (difftime(Sys.time(), t0, units = "hours") > 6) { stamp("  job timed out"); return(NULL) }
  }
  z <- file.path(ddir, fn)
  if (!fetch_zip(s$file_url, z)) return(NULL)
  dir.create(dest, showWarnings = FALSE)
  utils::unzip(z, exdir = dest)
  stamp("  ", family, " ", from, "..", to, ": ", s$total_rows %||% "?", " rows")
  dest
}
## Measured 2026-12-16: the last_modified_date range is end-EXCLUSIVE (a
## 2026-09-10..2026-09-10 request returns 0 rows; 2026-09-10..2026-09-11 returns
## that day's 1,239 assistance rows). So windows run [from, to) and abut.
## A failed window is split in half until it succeeds or is one day long.
fetch_range <- function(family, from, to) {
  for (attempt in 1:3) { d <- fetch_window(family, from, to); if (!is.null(d)) return(d); Sys.sleep(300) }
  if (to - from <= 1) stop("change download failed for ", family, " on ", from)
  mid <- from + as.integer((to - from) %/% 2)
  c(fetch_range(family, from, mid), fetch_range(family, mid, to))
}
starts <- seq(d_start, d_end, by = "month")
wins <- data.table(from = starts, to = c(starts[-1], d_end + 1L))
for (fam in names(codes)) for (i in seq_len(nrow(wins))) fetch_range(fam, wins$from[i], wins$to[i])

## ---- 3. change rows -> parquet, and the set of changed keys ------------------
xw <- fread(xw_path, colClasses = "character")
ueis <- unique(toupper(trimws(xw$uei))); ueis <- ueis[nchar(ueis) == 12]
rp <- file.path(od, "raw_parquet"); dir.create(rp, showWarnings = FALSE)
keycol <- c(Contracts = "contract_transaction_unique_key", Assistance = "assistance_transaction_unique_key")
maps <- list(Contracts = usaspend:::tx_map_contract(), Assistance = usaspend:::tx_map_assistance())
con <- dbConnect(duckdb::duckdb())
dbExecute(con, sprintf("SET memory_limit='%s'", duck_mem))
dbExecute(con, sprintf("SET temp_directory='%s'", fs(file.path(od, "duck_tmp"))))
dbWriteTable(con, "keep", data.frame(uei = ueis), overwrite = TRUE)
n_delta <- list()
for (fam in names(codes)) {
  kf <- file.path(st, sprintf("delta_keys_%s.parquet", fam))
  dpq <- file.path(rp, sprintf("DELTA_%s_%s_%s.parquet", fam, format(d_start, "%Y%m%d"), format(d_end, "%Y%m%d")))
  csv <- list.files(list.files(ddir, paste0("^", fam, "_"), full.names = TRUE), "[.]csv$", full.names = TRUE)
  csv <- csv[grepl("PrimeTransactions", basename(csv))]
  if (!length(csv)) stop("no ", fam, " PrimeTransactions CSVs in ", ddir)
  src <- sprintf("read_csv([%s], header=true, all_varchar=true, delim=',', quote='\"', escape='\"', union_by_name=true, max_line_size=10000000)",
                 paste0("'", fs(csv), "'", collapse = ","))
  cols <- dbGetQuery(con, sprintf("DESCRIBE SELECT * FROM %s", src))$column_name
  miss <- setdiff(unname(maps[[fam]]), cols)
  if (keycol[[fam]] %in% miss || "recipient_uei" %in% miss) stop(fam, " change files lack ", keycol[[fam]], " or recipient_uei")
  if (length(miss)) stamp("WARNING ", fam, " change files lack mapped columns: ", paste(miss, collapse = ", "))
  if (!file.exists(kf)) dbExecute(con, sprintf("COPY (SELECT DISTINCT \"%s\" AS k FROM %s) TO '%s' (FORMAT PARQUET)",
                                               keycol[[fam]], src, fs(kf)))
  if (!file.exists(dpq)) dbExecute(con, sprintf(
    "COPY (SELECT * FROM %s WHERE upper(trim(recipient_uei)) IN (SELECT uei FROM keep)
       AND TRY_CAST(left(action_date, 10) AS DATE) >= DATE '2007-10-01'
       AND TRY_CAST(left(action_date, 10) AS DATE) < DATE '%s') TO '%s' (FORMAT PARQUET, COMPRESSION ZSTD)",
    src, format(cut), fs(dpq)))
  n_delta[[fam]] <- list(
    changed_keys = dbGetQuery(con, sprintf("SELECT count(*) n FROM read_parquet('%s')", fs(kf)))$n,
    crosswalk_rows_before_cut = dbGetQuery(con, sprintf("SELECT count(*) n FROM read_parquet('%s')", fs(dpq)))$n)
  stamp(fam, ": ", n_delta[[fam]]$changed_keys, " changed transactions, ",
        n_delta[[fam]]$crosswalk_rows_before_cut, " crosswalk rows before ", cut)
}

## ---- 4. carry the 2026-09 rows for older years, minus changed keys ----------
## Contracts are matched on the key WITHOUT its last segment (the transaction
## number): between the 2026-09 and 2026-12 data DoD renumbered that segment on
## thousands of rows (..._W15QKN18D0040_16 became ..._W15QKN18D0040_0), and an
## exact-key match kept both copies (3,332 duplicates; see BUILD_NOTES). Checked
## 2026-12-17: every key group matched this way has at least as many change
## rows as 2026-09 rows, so no transaction is dropped without a replacement.
match_expr <- function(fam, col)
  if (fam == "Contracts") sprintf("regexp_replace(%s, '_[^_]*$', '')", col) else col
dropped <- 0
for (f in base_pq) {
  fam <- if (grepl("_Contracts_", basename(f))) "Contracts" else "Assistance"
  to <- file.path(rp, basename(f))
  if (file.exists(to)) next
  kf <- file.path(st, sprintf("delta_keys_%s.parquet", fam))
  n0 <- dbGetQuery(con, sprintf("SELECT count(*) n FROM read_parquet('%s')", fs(f)))$n
  n1 <- dbExecute(con, sprintf(
    "COPY (SELECT b.* FROM read_parquet('%s') b
           ANTI JOIN (SELECT DISTINCT %s AS k FROM read_parquet('%s')) k ON %s = k.k)
     TO '%s' (FORMAT PARQUET, COMPRESSION ZSTD)",
    fs(f), match_expr(fam, "k"), fs(kf), match_expr(fam, sprintf("b.\"%s\"", keycol[[fam]])), fs(paste0(to, ".part"))))
  file.rename(paste0(to, ".part"), to)
  dropped <- dropped + (n0 - n1)
  stamp(sprintf("carried %-45s %9d rows (%d superseded)", basename(f), n1, n0 - n1))
}
dbDisconnect(con, shutdown = TRUE)
write_build_info(od, list(change_window = c(format(d_start), format(d_end)), change_counts = n_delta,
                          base_rows_superseded = if (dropped) dropped else NULL))

## ---- 5. filter the new archives, then rebuild --------------------------------
run_stage(file.path(here, "stages", "20_archive_filter.R"), od,
          env = c(USASPEND_ARCHIVES = paste(new_dirs, collapse = ";")))

## ---- coverage check: do the per-agency files add up to the old "All" file? ----
## The 2026-09 build read one all-agency archive per FY x family; the new
## snapshot comes as one file per agency. For the first refreshed year, the
## transactions in the old file should almost all reappear in the union of the
## agency files (only records deleted since 2026-09 may be missing).
cov_fy <- min(fys)
con <- dbConnect(duckdb::duckdb())
cov <- rbindlist(lapply(names(keycol), function(fam) {
  old <- list.files(file.path(base_od, "raw_parquet"), sprintf("^FY%d_All_%s_Full_.*[.]parquet$", cov_fy, fam), full.names = TRUE)
  new <- list.files(rp, sprintf("^FY%d_[^_]+_%s_Full_%s[.]parquet$", cov_fy, fam, format(snap, "%Y%m%d")), full.names = TRUE)
  if (!length(old) || !length(new)) return(NULL)
  src <- function(f) sprintf("read_parquet([%s], union_by_name=true)", paste0("'", fs(f), "'", collapse = ","))
  k <- keycol[[fam]]
  as.data.table(dbGetQuery(con, sprintf("
    WITH o AS (SELECT DISTINCT \"%s\" AS k FROM %s), n AS (SELECT DISTINCT \"%s\" AS k FROM %s)
    SELECT '%s' AS family, %d AS fy, (SELECT count(*) FROM o) AS keys_2026_09, (SELECT count(*) FROM n) AS keys_new,
           (SELECT count(*) FROM o SEMI JOIN n USING (k)) AS old_keys_found, %d AS agency_files",
    k, src(old), k, src(new), fam, cov_fy, length(new))))
}))
dbDisconnect(con, shutdown = TRUE)
cov[, pct_old_found := round(100 * old_keys_found / keys_2026_09, 2)]
print(cov)
write_build_info(od, list(coverage_check = cov))
if (nrow(cov) && any(cov$pct_old_found < 95))
  stop("Per-agency archives cover less than 95% of the 2026-09 FY", cov_fy, " transactions; see BUILD_INFO.json. ",
       "Stopping before the rebuild.")

for (s in c("21_harmonize_panel.R", "22_org_size.R", "23_impute_disruption.R", "25_report_tables.R"))
  run_stage(file.path(here, "stages", s), od)
write_build_info(od, list(finished = format(Sys.time())))
stamp("REFRESH COMPLETE: ", od)
