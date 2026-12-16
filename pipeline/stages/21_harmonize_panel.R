## Copied 2026-12-16 from Documents/USASPEND/scripts; paths now come from ../config.R.
## Stage 21: harmonize the filtered archive rows to the canonical schema, run
## the accounting normalizations (us_panel: dedupe, corrections/deletes,
## aggregate records, signed ledger, org x award x FY netting), and write the
## nonprofit database. Archive path => prime transactions only: no subawards
## (net_revenue = obligation_net, subaward_coverage "not_fetched").
suppressPackageStartupMessages({ library(usaspend); library(data.table); library(DBI) })
.f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1]
source(file.path(dirname(normalizePath(.f)), "..", "config.R")); guard_out()
pqd <- file.path(od, "raw_parquet")
options(usaspend.cache_dir = root, width = 200)
t00 <- Sys.time()
cat("usaspend build:", format(file.info(system.file("DESCRIPTION", package = "usaspend"))$mtime), "| outlay_model cells:", paste(usaspend::outlay_model$cells, collapse = " x "), "
")
stamp <- function(...) { cat(format(Sys.time(), "%H:%M:%S"), ..., "\n"); flush.console() }

xw <- fread(xw_path, colClasses = "character")
xw[, uei := toupper(trimws(uei))]
om <- unique(xw[nchar(uei) == 12, .(uei, org_id = ein)])
om <- om[!duplicated(uei)]

## ---- harmonize, archive by archive -----------------------------------------
maps <- list(assistance = usaspend:::tx_map_assistance(), contract = usaspend:::tx_map_contract())
extra <- c("action_type", "idv_type_code", "idv_type")
con <- dbConnect(duckdb::duckdb())
dbExecute(con, "SET memory_limit='24GB'")
files <- sort(list.files(pqd, "[.]parquet$", full.names = TRUE))
stamp("parquet files:", length(files))
parts <- lapply(files, function(f) {
  grp <- if (grepl("_Contracts_", basename(f))) "contract" else "assistance"
  pf <- gsub("\\\\", "/", f)
  cols <- dbGetQuery(con, sprintf("SELECT name FROM parquet_schema('%s')", pf))$name
  sel <- intersect(c(unname(maps[[grp]]), extra), cols)
  raw <- as.data.table(dbGetQuery(con, sprintf("SELECT %s FROM read_parquet('%s')",
                                               paste0('"', sel, '"', collapse = ","), pf)))
  h <- suppressMessages(us_harmonize_transactions(raw, grp, source_file = basename(f)))
  stamp(sprintf("%-45s %-10s %9d rows", basename(f), grp, nrow(h)))
  h
})
dbDisconnect(con, shutdown = TRUE)
tx <- rbindlist(parts, use.names = TRUE, fill = TRUE); rm(parts); gc()
stamp("harmonized transactions:", nrow(tx), " awards:", uniqueN(tx$award_key),
      " UEIs:", uniqueN(tx$recipient_uei))

ex <- structure(list(
  transactions = tx,
  subawards    = us_empty("subawards"),
  jobs         = data.table(file = basename(files)),
  org_map      = NULL,
  meta = list(uei = om$uei, uei_requested = om$uei, years = sort(unique(stats::na.omit(tx$action_fiscal_year))),
              award_types = us_award_type_codes("all"), source = "archive",
              subawards = "none", subsidiaries = FALSE, extracted_at = Sys.time())
), class = "usaspend_extract")
saveRDS(ex, file.path(od, "extract_nonprofit.rds"), compress = FALSE)
rm(tx); gc()

## ---- normalize + panel ------------------------------------------------------
p <- us_panel(ex, org_map = om, period = "fiscal")
stamp("panel built")
print(p)
saveRDS(p, file.path(od, "panel_fiscal.rds"), compress = FALSE)
rec <- us_reconcile(p)
cat("\nReconciliation status:\n"); print(rec[, .N, by = status][order(-N)])
aud <- us_audit(p); cat("\nAudit:\n"); print(aud)
saveRDS(rec, file.path(od, "reconcile_fiscal.rds"))

## ---- duckdb -----------------------------------------------------------------
db_path <- file.path(od, "usaspend_nonprofit.duckdb")
if (file.exists(db_path)) file.remove(db_path)
dcon <- dbConnect(duckdb::duckdb(), db_path)
put <- function(name, x) {
  x <- as.data.table(x)
  lc <- names(x)[vapply(x, is.list, logical(1))]
  if (length(lc)) x[, (lc) := lapply(.SD, function(v) vapply(v, paste, "", collapse = ";")), .SDcols = lc]
  dbWriteTable(dcon, name, as.data.frame(x), overwrite = TRUE)
  cat(sprintf("  %-28s %10d rows\n", name, nrow(x)))
}
cat("\nWriting", db_path, "\n")
put("crosswalk", xw)
for (nm in names(p)) if (is.data.frame(p[[nm]]) && nrow(p[[nm]])) put(paste0("fy_", nm), p[[nm]])
put("reconcile_fy", rec)
if (is.data.frame(aud)) put("audit_fy", aud)
dbDisconnect(dcon, shutdown = TRUE)
stamp("HARMONIZE+PANEL COMPLETE in", round(as.numeric(difftime(Sys.time(), t00, units = "mins")), 1), "min")
