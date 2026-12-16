## Compare two builds of the nonprofit database: the laptop's refresh against the
## fresh build from another machine. If the update strategy works, the two
## should agree up to records USAspending changed between their snapshots.
##
##   Rscript pipeline/compare_builds.R <refresh_dir> <fresh_dir> [out_dir]
##
## Each dir needs usaspend_nonprofit.duckdb and BUILD_INFO.json; copy the fresh
## build's two files to the laptop first (about 5 GB). Writes a markdown summary
## and CSVs of the differences to out_dir (default <refresh_dir>/compare).
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1])), "config.R"))
a <- commandArgs(trailingOnly = TRUE)
if (length(a) < 2) stop("usage: Rscript pipeline/compare_builds.R <refresh_dir> <fresh_dir> [out_dir]")
A <- norm(a[1]); B <- norm(a[2]); out <- norm(if (length(a) > 2) a[3] else file.path(A, "compare"))
dir.create(out, recursive = TRUE, showWarnings = FALSE)
md <- character()
say <- function(...) { line <- paste0(...); cat(line, "\n"); md <<- c(md, line) }
tab <- function(x, name) {
  x <- as.data.table(x); fwrite(x, file.path(out, paste0(name, ".csv")))
  print(x, nrows = 40)
  md <<- c(md, "", paste0("`", name, ".csv`"), "", knitr_like(x), "")
}
knitr_like <- function(x, n = 25) {
  x <- head(x, n)
  f <- function(v) if (is.numeric(v)) format(v, big.mark = ",", scientific = FALSE, trim = TRUE) else as.character(v)
  body <- vapply(seq_len(nrow(x)), function(i) paste0("| ", paste(vapply(x[i], f, ""), collapse = " | "), " |"), "")
  c(paste0("| ", paste(names(x), collapse = " | "), " |"), paste0("|", strrep("---|", ncol(x))), body)
}

## the 2026-09 build (NONPROFIT/) predates BUILD_INFO.json: treat it as snapshot 2026-09-06
info <- lapply(c(refresh = A, fresh = B), function(d) {
  f <- file.path(d, "BUILD_INFO.json")
  if (file.exists(f)) jsonlite::read_json(f) else list(snapshot = "2026-09-06 (no BUILD_INFO.json)")
})
say("# Refresh vs fresh build: ", format(Sys.Date()))
say("")
say("- refresh: `", A, "` (snapshot ", info$refresh$snapshot, ", changes ", paste(unlist(info$refresh$change_window), collapse = " to "), ")")
say("- fresh:   `", B, "` (snapshot ", info$fresh$snapshot, ", built on ", info$fresh$host %||% "?", ")")
if (!identical(info$refresh$snapshot, info$fresh$snapshot))
  say("- **Snapshots differ.** Some differences below are USAspending changes between the two dates, not refresh errors.")

con <- dbConnect(duckdb::duckdb())
dbExecute(con, sprintf("ATTACH '%s' AS r (READ_ONLY)", fs(file.path(A, "usaspend_nonprofit.duckdb"))))
dbExecute(con, sprintf("ATTACH '%s' AS f (READ_ONLY)", fs(file.path(B, "usaspend_nonprofit.duckdb"))))
q <- function(sql) as.data.table(dbGetQuery(con, sql))
tables <- function(db) q(sprintf("SELECT table_name FROM information_schema.tables WHERE table_catalog = '%s'", db))$table_name

## ---- 1. table sizes -----------------------------------------------------------
say("", "## Table row counts")
tn <- intersect(tables("r"), tables("f"))
rc <- rbindlist(lapply(sort(tn), function(t) q(sprintf(
  "SELECT '%s' AS table_name, (SELECT count(*) FROM r.\"%s\") AS refresh, (SELECT count(*) FROM f.\"%s\") AS fresh", t, t, t))))
rc[, diff := fresh - refresh][, pct := round(100 * diff / pmax(fresh, 1), 3)]
tab(rc, "table_counts")
only <- list(refresh = setdiff(tables("r"), tn), fresh = setdiff(tables("f"), tn))
if (length(unlist(only))) say("Tables in one build only: ", paste(names(unlist(only)), unlist(only), collapse = "; "))

## ---- 2. obligations by fiscal year ------------------------------------------
say("", "## Transactions and obligations by fiscal year and award group")
fy <- q("
  WITH r AS (SELECT action_fiscal_year AS fy, award_group, count(*) n, sum(federal_action_obligation) obl FROM r.fy_transactions GROUP BY ALL),
       f AS (SELECT action_fiscal_year AS fy, award_group, count(*) n, sum(federal_action_obligation) obl FROM f.fy_transactions GROUP BY ALL)
  SELECT coalesce(r.fy, f.fy) fy, coalesce(r.award_group, f.award_group) award_group,
         r.n AS n_refresh, f.n AS n_fresh, round(r.obl) AS obl_refresh, round(f.obl) AS obl_fresh,
         round(coalesce(f.obl, 0) - coalesce(r.obl, 0)) AS obl_diff
  FROM r FULL JOIN f USING (fy, award_group) ORDER BY 1, 2")
fy[, obl_diff_pct := round(100 * obl_diff / pmax(abs(obl_fresh), 1), 4)]
tab(fy, "by_fiscal_year")

## ---- 3. transaction-level differences ---------------------------------------
say("", "## Transaction keys")
dbExecute(con, "CREATE TEMP TABLE kd AS
  SELECT coalesce(r.transaction_key, f.transaction_key) AS transaction_key,
         coalesce(r.action_fiscal_year, f.action_fiscal_year) AS fy,
         coalesce(r.award_group, f.award_group) AS award_group,
         r.transaction_key IS NOT NULL AS in_refresh, f.transaction_key IS NOT NULL AS in_fresh,
         r.federal_action_obligation AS obl_refresh, f.federal_action_obligation AS obl_fresh,
         r.last_modified_date AS mod_refresh, f.last_modified_date AS mod_fresh
  FROM r.fy_transactions r FULL JOIN f.fy_transactions f USING (transaction_key)")
kd <- q("SELECT CASE WHEN NOT in_fresh THEN 'refresh only' WHEN NOT in_refresh THEN 'fresh only'
                     WHEN obl_refresh IS DISTINCT FROM obl_fresh THEN 'both, amount differs'
                     WHEN mod_refresh IS DISTINCT FROM mod_fresh THEN 'both, modified date differs'
                     ELSE 'identical' END AS status,
                count(*) AS transactions,
                round(sum(coalesce(obl_fresh, 0) - coalesce(obl_refresh, 0))) AS obl_diff
         FROM kd GROUP BY 1 ORDER BY 2 DESC")
tab(kd, "transaction_status")
say("", "Differences by fiscal year (non-identical transactions only):")
tab(q("SELECT fy, sum((NOT in_fresh)::INT) refresh_only, sum((NOT in_refresh)::INT) fresh_only,
              sum((in_fresh AND in_refresh AND obl_refresh IS DISTINCT FROM obl_fresh)::INT) amount_differs
       FROM kd WHERE NOT (in_fresh AND in_refresh AND obl_refresh IS NOT DISTINCT FROM obl_fresh
                          AND mod_refresh IS NOT DISTINCT FROM mod_fresh)
       GROUP BY fy ORDER BY fy"), "diff_by_fy")
say("", "Largest differences (by absolute amount):")
tab(q("SELECT * FROM kd WHERE NOT (in_fresh AND in_refresh AND obl_refresh IS NOT DISTINCT FROM obl_fresh)
       ORDER BY abs(coalesce(obl_fresh, 0) - coalesce(obl_refresh, 0)) DESC LIMIT 200"), "largest_transaction_diffs")

## ---- 4. organization x fiscal year ------------------------------------------
say("", "## Organization x fiscal year net obligations (fy_panel)")
of <- q("
  WITH r AS (SELECT org_id, year, sum(obligation_net) v FROM r.fy_panel GROUP BY ALL),
       f AS (SELECT org_id, year, sum(obligation_net) v FROM f.fy_panel GROUP BY ALL)
  SELECT org_id, year, r.v AS refresh, f.v AS fresh, coalesce(f.v, 0) - coalesce(r.v, 0) AS diff
  FROM r FULL JOIN f USING (org_id, year)")
say("org x FY cells: ", nrow(of), "; differ by more than $1: ", of[abs(diff) > 1, .N],
    "; by more than 1% and $10,000: ", of[abs(diff) > 1e4 & abs(diff) > 0.01 * pmax(abs(fresh), abs(refresh), na.rm = TRUE), .N])
tab(head(of[abs(diff) > 1][order(-abs(diff))], 200), "largest_org_fy_diffs")

## ---- 5. disruption cohort ----------------------------------------------------
if ("disruption_active_2025" %in% tn) {
  say("", "## Disruption cohort (awards active 2025-01-20)")
  cols <- q("SELECT column_name FROM information_schema.columns WHERE table_catalog = 'r' AND table_name = 'disruption_active_2025'")$column_name
  flags <- intersect(c("disrupted", "terminated", "reduced", "stalled", "terminated_formal", "terminated_quiet"), cols)
  if (length(flags)) tab(q(sprintf("
    SELECT 'refresh' AS build, count(*) AS awards, %s FROM r.disruption_active_2025 UNION ALL
    SELECT 'fresh', count(*), %s FROM f.disruption_active_2025",
    paste(sprintf("sum(%s::INT) AS %s", flags, flags), collapse = ", "),
    paste(sprintf("sum(%s::INT)", flags), collapse = ", "))), "disruption_counts")
}
dbDisconnect(con, shutdown = TRUE)
writeLines(md, file.path(out, "COMPARE.md"))
cat("\nWrote", file.path(out, "COMPARE.md"), "\n")
