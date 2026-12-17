## Fingerprint one build of the nonprofit database: small summary CSVs that
## can be committed to git and compared with compare_fingerprints.R, so two
## builds on different machines can be checked without copying the 5 GB
## database between them.
##
##   Rscript pipeline/fingerprint_build.R <build_dir> [name]
##   Rscript pipeline/fingerprint_build.R <build_dir> [name] --detail <mismatched_cells.csv>
##
## <build_dir> holds usaspend_nonprofit.duckdb (and BUILD_INFO.json, if any).
## Output: pipeline/fingerprints/<name>/, where name defaults to
## <mode>_<snapshot> from BUILD_INFO.json (for example fresh_2026-12-06), or
## original_2026-09-06 for the 2026-09 build, which predates BUILD_INFO.json.
##
## Each group's checksum is the sum of a 60-bit number taken from the MD5 of
## every row's key and values. The sum does not depend on row order, and MD5
## gives the same number on every machine and DuckDB version, so two builds
## that hold the same rows give the same checksum, and one added, missing or
## changed row changes it. Amounts are summed as whole cents, so floating-point
## order cannot make two equal builds look different.
##
## --detail exports the rows behind the groups that compare_fingerprints.R
## found to differ (its mismatched_cells.csv), into <name>/detail/. Commit
## those on both machines and rerun compare_fingerprints.R to see the
## individual transactions, organization-years and awards that differ.
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1])), "config.R"))
a <- commandArgs(trailingOnly = TRUE)
detail_file <- NULL
if (length(i <- which(a == "--detail"))) {
  detail_file <- norm(a[i + 1]); a <- a[-c(i, i + 1)]
}
if (length(a) < 1) stop("usage: Rscript pipeline/fingerprint_build.R <build_dir> [name] [--detail <mismatched_cells.csv>]")
B  <- norm(a[1])
db <- file.path(B, "usaspend_nonprofit.duckdb")
stopifnot("no usaspend_nonprofit.duckdb in build_dir" = file.exists(db))
bi <- file.path(B, "BUILD_INFO.json")
info <- if (file.exists(bi)) jsonlite::read_json(bi) else list(mode = "original", snapshot = "2026-09-06")
name <- if (length(a) > 1) a[2] else paste0(info$mode %||% "build", "_", info$snapshot)
out  <- file.path(pipeline_dir(), "fingerprints", name)
dir.create(out, recursive = TRUE, showWarnings = FALSE)

con <- dbConnect(duckdb::duckdb(), db, read_only = TRUE)
on.exit(dbDisconnect(con, shutdown = TRUE), add = TRUE)
q <- function(sql) as.data.table(dbGetQuery(con, sql))
put <- function(x, file) { fwrite(x, file.path(out, file)); stamp(file, ": ", nrow(x), " rows") }
tables <- q("SELECT table_name FROM information_schema.tables ORDER BY 1")$table_name
has <- function(t) t %in% tables

## h(): 60-bit integer from the MD5 of a text expression; sums kept exact as HUGEINT
h     <- function(expr) sprintf("('0x' || substr(md5(%s), 1, 15))::BIGINT::HUGEINT", expr)
cents <- function(x) sprintf("coalesce(round(%s * 100)::HUGEINT, 0)", x)
txt   <- function(x) sprintf("coalesce(CAST(%s AS VARCHAR), '')", x)
row_sig <- function(...) paste(vapply(c(...), txt, ""), collapse = " || '|' || ")
## org bucket: 256 buckets per year keep org x year checks small enough for git
bucket <- "(('0x' || substr(md5(org_id), 1, 2))::INTEGER)"

if (is.null(detail_file)) {
  stamp("fingerprinting ", db, " -> ", out)

  ## 1. row counts of every table
  put(rbindlist(lapply(tables, function(t) q(sprintf(
    "SELECT '%s' AS table_name, count(*)::BIGINT AS n_rows FROM \"%s\"", t, t)))), "table_counts.csv")

  if (has("fy_transactions")) {
    ## 2. how recent the data is, by award family
    put(q("SELECT award_family, count(*) AS n, min(action_date) AS min_action_date,
                  max(action_date) AS max_action_date, max(last_modified_date) AS max_last_modified
           FROM fy_transactions GROUP BY 1 ORDER BY 1"), "recency.csv")

    ## 3. transactions: one row per fiscal year x award group x awarding agency
    put(q(sprintf("
      SELECT action_fiscal_year AS fy, award_group, coalesce(awarding_agency_code, '') AS agency,
             count(*) AS n, CAST(sum(%s) AS VARCHAR) AS obl_cents,
             CAST(sum(%s) AS VARCHAR) AS key_sum, CAST(sum(%s) AS VARCHAR) AS row_sum
      FROM fy_transactions GROUP BY ALL ORDER BY 1, 2, 3",
      cents("federal_action_obligation"),
      h("transaction_key"),
      h(row_sig("transaction_key", "round(federal_action_obligation, 2)", "last_modified_date",
                "action_date", "recipient_uei", "award_key")))), "transactions.csv")
  }

  if (has("fy_panel")) {
    ## 4. organization x year: 256 buckets of organizations per year
    put(q(sprintf("
      WITH oy AS (SELECT org_id, year, sum(obligation_net) AS v, sum(n_transactions) AS nt
                  FROM fy_panel GROUP BY ALL)
      SELECT year, %s AS bucket, count(*) AS n_org_years, sum(nt)::BIGINT AS n_transactions,
             CAST(sum(%s) AS VARCHAR) AS obl_net_cents, CAST(sum(%s) AS VARCHAR) AS row_sum
      FROM oy GROUP BY ALL ORDER BY 1, 2",
      bucket, cents("v"), h(row_sig("org_id", "year", "round(v, 2)", "nt")))), "org_years.csv")
  }

  if (has("fy_awards")) {
    ## 5. awards by award group x awarding agency
    put(q(sprintf("
      SELECT award_group, coalesce(awarding_agency_code, '') AS agency, count(*) AS n,
             CAST(sum(%s) AS VARCHAR) AS obligated_cents, CAST(sum(%s) AS VARCHAR) AS row_sum
      FROM fy_awards GROUP BY ALL ORDER BY 1, 2",
      cents("total_obligated"),
      h(row_sig("award_key", "round(total_obligated, 2)", "n_transactions", "latest_action_date")))), "awards.csv")
  }

  if (has("disruption_active_2025")) {
    ## 6. disruption cohort: flag totals, then by category and by agency
    cols  <- q("SELECT column_name FROM information_schema.columns WHERE table_name = 'disruption_active_2025'")$column_name
    flags <- intersect(c("disrupted", "terminated", "terminated_formal", "terminated_quiet", "reduced",
                         "stalled", "transferred", "missed_continuation"), cols)
    put(q(sprintf("SELECT count(*) AS awards, %s FROM disruption_active_2025",
                  paste(sprintf("sum(%s::INT) AS %s", flags, flags), collapse = ", "))), "disruption_flags.csv")
    put(q("SELECT coalesce(category, '') AS category, coalesce(CAST(cohort AS VARCHAR), '') AS cohort, count(*) AS n
           FROM disruption_active_2025 GROUP BY ALL ORDER BY 1, 2"), "disruption_categories.csv")
    put(q(sprintf("
      SELECT coalesce(agency_orig, '') AS agency, count(*) AS n, sum(disrupted::INT) AS disrupted,
             CAST(sum(%s) AS VARCHAR) AS row_sum
      FROM disruption_active_2025 GROUP BY ALL ORDER BY 1",
      h(row_sig("award_key", "org_id", "disrupted", "category")))), "disruption_agencies.csv")
  }

  sha <- tryCatch(system2("git", c("-C", shQuote(pipeline_dir()), "rev-parse", "--short", "HEAD"), stdout = TRUE),
                  error = function(e) NA_character_)
  jsonlite::write_json(list(name = name, mode = info$mode, snapshot = info$snapshot,
                            change_window = info$change_window, finished = info$finished,
                            fingerprinted = format(Sys.time()), fingerprint_commit = sha,
                            duckdb = as.character(packageVersion("duckdb"))),
                       file.path(out, "info.json"), auto_unbox = TRUE, pretty = TRUE)
  stamp("fingerprint written to ", out)
} else {
  ## ---- --detail: rows behind the mismatched groups ------------------------------
  mm <- fread(detail_file, colClasses = "character")
  dd <- file.path(out, "detail"); dir.create(dd, showWarnings = FALSE)
  stamp("exporting detail for ", nrow(mm), " mismatched groups -> ", dd)
  dbWriteTable(con, "mm", mm, temporary = TRUE)
  put_d <- function(x, file) { fwrite(x, file.path(dd, file)); stamp("detail/", file, ": ", nrow(x), " rows") }
  if (nrow(mm[level == "transactions"]))
    put_d(q("SELECT t.transaction_key, t.action_fiscal_year AS fy, t.award_group,
                    coalesce(t.awarding_agency_code, '') AS agency, t.award_key, t.recipient_uei,
                    round(t.federal_action_obligation, 2) AS obl, t.action_date, t.last_modified_date
             FROM fy_transactions t JOIN mm ON mm.level = 'transactions'
               AND CAST(t.action_fiscal_year AS VARCHAR) = mm.k1 AND t.award_group = mm.k2
               AND coalesce(t.awarding_agency_code, '') = mm.k3
             ORDER BY 1"), "transactions.csv")
  if (nrow(mm[level == "org_years"]))
    put_d(q(sprintf("
      WITH oy AS (SELECT org_id, year, round(sum(obligation_net), 2) AS obl_net, sum(n_transactions) AS nt
                  FROM fy_panel GROUP BY ALL)
      SELECT oy.* FROM oy JOIN mm ON mm.level = 'org_years'
        AND CAST(oy.year AS VARCHAR) = mm.k1 AND CAST(%s AS VARCHAR) = mm.k2
      ORDER BY 1, 2", sub("org_id", "oy.org_id", bucket))), "org_years.csv")
  if (nrow(mm[level == "awards"]))
    put_d(q("SELECT a.award_key, a.award_group, coalesce(a.awarding_agency_code, '') AS agency,
                    round(a.total_obligated, 2) AS total_obligated, a.n_transactions, a.latest_action_date
             FROM fy_awards a JOIN mm ON mm.level = 'awards'
               AND a.award_group = mm.k1 AND coalesce(a.awarding_agency_code, '') = mm.k2
             ORDER BY 1"), "awards.csv")
  if (nrow(mm[level == "disruption_agencies"]))
    put_d(q("SELECT d.award_key, d.org_id, coalesce(d.agency_orig, '') AS agency, d.disrupted, d.category
             FROM disruption_active_2025 d JOIN mm ON mm.level = 'disruption_agencies'
               AND coalesce(d.agency_orig, '') = mm.k1
             ORDER BY 1"), "disruption.csv")
}
