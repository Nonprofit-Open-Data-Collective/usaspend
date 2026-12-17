## Compare the fingerprints of two builds (see fingerprint_build.R) without
## copying either database. Reports what compare_builds.R reports at group
## level, and lists the groups whose checksums differ.
##
##   Rscript pipeline/compare_fingerprints.R <fingerprint_A> <fingerprint_B> [out_dir]
##
## Arguments are fingerprint folders or names under pipeline/fingerprints/,
## for example refresh_2026-12-06 fresh_2026-12-06. Output (default
## pipeline/fingerprints/compare_<A>_vs_<B>/): COMPARE.md, CSVs, and
## mismatched_cells.csv. To see the individual rows behind the mismatches,
## run on each machine
##
##   Rscript pipeline/fingerprint_build.R <build_dir> --detail <out_dir>/mismatched_cells.csv
##
## commit both detail/ folders, and rerun this script: it then adds
## transaction-, organization-year-, award- and disruption-level differences.
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1])), "config.R"))
a <- commandArgs(trailingOnly = TRUE)
if (length(a) < 2) stop("usage: Rscript pipeline/compare_fingerprints.R <fingerprint_A> <fingerprint_B> [out_dir]")
fp_dir <- function(x) if (dir.exists(x)) norm(x) else norm(file.path(pipeline_dir(), "fingerprints", x))
A <- fp_dir(a[1]); B <- fp_dir(a[2])
for (d in c(A, B)) if (!file.exists(file.path(d, "info.json"))) stop("not a fingerprint folder: ", d)
nA <- basename(A); nB <- basename(B)
out <- norm(if (length(a) > 2) a[3] else file.path(pipeline_dir(), "fingerprints", paste0("compare_", nA, "_vs_", nB)))
dir.create(out, recursive = TRUE, showWarnings = FALSE)

md <- character()
say <- function(...) { line <- paste0(...); cat(line, "\n"); md <<- c(md, line) }
knitr_like <- function(x, n = 25) {
  x <- head(x, n)
  f <- function(v, nm) if (is.numeric(v) && !grepl("^(fy|year|bucket)(_A|_B)?$", nm)) format(v, big.mark = ",", scientific = FALSE, trim = TRUE) else as.character(v)
  body <- vapply(seq_len(nrow(x)), function(i) paste0("| ", paste(mapply(f, x[i], names(x)), collapse = " | "), " |"), "")
  c(paste0("| ", paste(names(x), collapse = " | "), " |"), paste0("|", strrep("---|", ncol(x))), body)
}
tab <- function(x, name, n = 25) {
  x <- as.data.table(x); fwrite(x, file.path(out, paste0(name, ".csv")))
  md <<- c(md, "", paste0("`", name, ".csv`", if (nrow(x) > n) paste0(" (first ", n, " of ", nrow(x), " rows)")), "", knitr_like(x, n), "")
}
## checksums and cent totals exceed 2^53, so they are read as text, never as numbers
big <- c("obl_cents", "key_sum", "row_sum", "obl_net_cents", "obligated_cents", "k1", "k2", "k3", "agency", "bucket")
rd <- function(d, f) {
  p <- file.path(d, f); if (!file.exists(p)) return(NULL)
  h <- names(fread(p, nrows = 0)); fread(p, colClasses = list(character = intersect(big, h)))
}
## row by row: TRUE where x and y differ, NA only equal to NA
neq <- function(x, y) { x <- as.character(x); y <- as.character(y); (is.na(x) != is.na(y)) | (!is.na(x) & !is.na(y) & x != y) }
## join two fingerprint tables on keys; flag rows that differ in any value column
cmp <- function(f, keys, vals) {
  x <- rd(A, f); y <- rd(B, f)
  if (is.null(x) || is.null(y)) return(NULL)
  m <- merge(x, y, by = keys, all = TRUE, suffixes = c("_A", "_B"))
  m[, differs := Reduce(`|`, lapply(vals, function(v) neq(get(paste0(v, "_A")), get(paste0(v, "_B")))))]
  m[]
}
cents_to_usd <- function(x) round(as.numeric(x) / 100)

iA <- jsonlite::read_json(file.path(A, "info.json")); iB <- jsonlite::read_json(file.path(B, "info.json"))
say("# Fingerprint comparison: ", nA, " (A) vs ", nB, " (B), ", format(Sys.Date()))
say("")
say("- A: `", nA, "`: snapshot ", iA$snapshot, if (length(iA$change_window)) paste0(", changes ", paste(unlist(iA$change_window), collapse = " to ")), ", finished ", iA$finished %||% "?")
say("- B: `", nB, "`: snapshot ", iB$snapshot, if (length(iB$change_window)) paste0(", changes ", paste(unlist(iB$change_window), collapse = " to ")), ", finished ", iB$finished %||% "?")
if (!identical(iA$snapshot, iB$snapshot))
  say("- **Snapshots differ.** Some differences below are USAspending changes between the two dates, not build errors.")
mism <- list()

## ---- 1. table sizes -----------------------------------------------------------
say("", "## Table row counts")
tc <- merge(rd(A, "table_counts.csv"), rd(B, "table_counts.csv"), by = "table_name", all = TRUE, suffixes = c("_A", "_B"))
tc[, diff := n_rows_B - n_rows_A][, pct := round(100 * diff / pmax(n_rows_B, 1), 3)]
tab(tc, "table_counts", 50)

## ---- 2. recency ----------------------------------------------------------------
say("", "## How recent the data is, by award family")
tab(merge(rd(A, "recency.csv"), rd(B, "recency.csv"), by = "award_family", all = TRUE, suffixes = c("_A", "_B")), "recency")

## ---- 3. transactions --------------------------------------------------------------
tr <- cmp("transactions.csv", c("fy", "award_group", "agency"), c("n", "obl_cents", "key_sum", "row_sum"))
if (!is.null(tr)) {
  say("", "## Transactions and obligations by fiscal year and award group")
  fy <- tr[, .(n_A = sum(n_A, na.rm = TRUE), n_B = sum(n_B, na.rm = TRUE),
               obl_A = sum(cents_to_usd(obl_cents_A), na.rm = TRUE), obl_B = sum(cents_to_usd(obl_cents_B), na.rm = TRUE),
               agencies = .N, agencies_differ = sum(differs)), by = .(fy, award_group)][order(fy, award_group)]
  fy[, obl_diff := obl_B - obl_A][, obl_diff_pct := round(100 * obl_diff / pmax(abs(obl_B), 1), 4)]
  tab(fy, "by_fiscal_year", 200)
  tr[, status := fcase(!differs, "identical",
                       is.na(n_A), "group in B only", is.na(n_B), "group in A only",
                       key_sum_A != key_sum_B, "different transactions",
                       default = "same transactions, values differ")]
  say("", "Fiscal year x award group x agency groups, by status (a checksum match means the groups hold the same rows):")
  tab(tr[, .(groups = .N, transactions_A = sum(n_A, na.rm = TRUE), transactions_B = sum(n_B, na.rm = TRUE)), by = status][order(-groups)], "transaction_status")
  tab(tr[(differs)][, .(fy, award_group, agency, status, n_A, n_B, n_diff = n_B - n_A,
                        obl_diff = cents_to_usd(obl_cents_B) - cents_to_usd(obl_cents_A))][order(-abs(obl_diff))],
      "transaction_groups_differ", 40)
  mism$transactions <- tr[(differs), .(level = "transactions", k1 = as.character(fy), k2 = award_group, k3 = agency)]
}

## ---- 4. organization x year -------------------------------------------------------
oy <- cmp("org_years.csv", c("year", "bucket"), c("n_org_years", "n_transactions", "obl_net_cents", "row_sum"))
if (!is.null(oy)) {
  say("", "## Organization x fiscal year net obligations (fy_panel, 256 organization buckets per year)")
  tab(oy[, .(org_years_A = sum(n_org_years_A, na.rm = TRUE), org_years_B = sum(n_org_years_B, na.rm = TRUE),
             obl_net_A = sum(cents_to_usd(obl_net_cents_A), na.rm = TRUE), obl_net_B = sum(cents_to_usd(obl_net_cents_B), na.rm = TRUE),
             buckets_differ = sum(differs)), by = year][order(year)], "org_years_by_year", 50)
  mism$org_years <- oy[(differs), .(level = "org_years", k1 = as.character(year), k2 = as.character(bucket), k3 = "")]
}

## ---- 5. awards ------------------------------------------------------------------------
aw <- cmp("awards.csv", c("award_group", "agency"), c("n", "obligated_cents", "row_sum"))
if (!is.null(aw)) {
  say("", "## Awards (fy_awards) by award group")
  tab(aw[, .(awards_A = sum(n_A, na.rm = TRUE), awards_B = sum(n_B, na.rm = TRUE),
             obligated_A = sum(cents_to_usd(obligated_cents_A), na.rm = TRUE), obligated_B = sum(cents_to_usd(obligated_cents_B), na.rm = TRUE),
             agencies_differ = sum(differs)), by = award_group][order(award_group)], "awards_by_group")
  mism$awards <- aw[(differs), .(level = "awards", k1 = award_group, k2 = agency, k3 = "")]
}

## ---- 6. disruption cohort ----------------------------------------------------------
df <- list(A = rd(A, "disruption_flags.csv"), B = rd(B, "disruption_flags.csv"))
if (!is.null(df$A) && !is.null(df$B)) {
  say("", "## Disruption cohort (awards active 2025-01-20)")
  tab(rbindlist(list(cbind(build = nA, df$A), cbind(build = nB, df$B)), fill = TRUE), "disruption_counts")
  dc <- merge(rd(A, "disruption_categories.csv"), rd(B, "disruption_categories.csv"), by = c("category", "cohort"), all = TRUE, suffixes = c("_A", "_B"))
  dc[is.na(n_A), n_A := 0L][is.na(n_B), n_B := 0L][, diff := n_B - n_A]
  tab(dc[order(-abs(diff))], "disruption_categories")
  da <- cmp("disruption_agencies.csv", "agency", c("n", "disrupted", "row_sum"))
  say("", "Agencies whose cohort rows differ: ", da[(differs), .N], " of ", nrow(da))
  tab(da[(differs), .(agency, n_A, n_B, disrupted_A, disrupted_B)][order(-abs(fcoalesce(disrupted_B, 0L) - fcoalesce(disrupted_A, 0L)))],
      "disruption_agencies_differ")
  mism$disruption <- da[(differs), .(level = "disruption_agencies", k1 = agency, k2 = "", k3 = "")]
}

mm <- rbindlist(mism)
fwrite(mm, file.path(out, "mismatched_cells.csv"))
say("", "## Mismatched groups")
say("", nrow(mm), " groups differ: ", paste(names(table(mm$level)), table(mm$level), sep = " ", collapse = ", "), ".")
say("They are listed in `mismatched_cells.csv`. For row-level detail, run on each machine:", "")
say("    Rscript pipeline/fingerprint_build.R <build_dir> --detail ", fs(file.path(out, "mismatched_cells.csv")), "")

## ---- 7. row-level detail, once both builds have exported it ------------------------
dA <- file.path(A, "detail"); dB <- file.path(B, "detail")
if (dir.exists(dA) && dir.exists(dB)) {
  say("", "## Row-level differences (from detail/)")
  t2 <- list(A = rd(dA, "transactions.csv"), B = rd(dB, "transactions.csv"))
  if (!is.null(t2$A) && !is.null(t2$B)) {
    k <- merge(t2$A, t2$B, by = "transaction_key", all = TRUE, suffixes = c("_A", "_B"))
    k[, status := fcase(is.na(fy_A), "B only", is.na(fy_B), "A only",
                        neq(obl_A, obl_B), "both, amount differs",
                        neq(last_modified_date_A, last_modified_date_B), "both, modified date differs",
                        default = "identical")]
    tab(k[, .(transactions = .N, obl_diff = round(sum(fcoalesce(obl_B, 0) - fcoalesce(obl_A, 0)))), by = status][order(-transactions)], "detail_transaction_status")
    tab(k[status != "identical"][order(-abs(fcoalesce(obl_B, 0) - fcoalesce(obl_A, 0)))], "detail_transactions_differ", 40)
  }
  o2 <- list(A = rd(dA, "org_years.csv"), B = rd(dB, "org_years.csv"))
  if (!is.null(o2$A) && !is.null(o2$B)) {
    o <- merge(o2$A, o2$B, by = c("org_id", "year"), all = TRUE, suffixes = c("_A", "_B"))
    o[, diff := fcoalesce(obl_net_B, 0) - fcoalesce(obl_net_A, 0)]
    say("", "org x FY cells in mismatched buckets: ", nrow(o), "; differ by more than $1: ", o[abs(diff) > 1, .N])
    tab(o[abs(diff) > 1 | is.na(obl_net_A) | is.na(obl_net_B)][order(-abs(diff))], "detail_org_years_differ", 40)
  }
  a2 <- list(A = rd(dA, "awards.csv"), B = rd(dB, "awards.csv"))
  if (!is.null(a2$A) && !is.null(a2$B)) {
    w <- merge(a2$A, a2$B, by = "award_key", all = TRUE, suffixes = c("_A", "_B"))
    w <- w[is.na(award_group_A) | is.na(award_group_B) | neq(total_obligated_A, total_obligated_B) |
           neq(n_transactions_A, n_transactions_B)]
    tab(w[order(-abs(fcoalesce(total_obligated_B, 0) - fcoalesce(total_obligated_A, 0)))], "detail_awards_differ", 40)
  }
  r2 <- list(A = rd(dA, "disruption.csv"), B = rd(dB, "disruption.csv"))
  if (!is.null(r2$A) && !is.null(r2$B)) {
    r <- merge(r2$A, r2$B, by = c("award_key", "org_id"), all = TRUE, suffixes = c("_A", "_B"))
    r <- r[is.na(agency_A) | is.na(agency_B) | neq(disrupted_A, disrupted_B) | neq(category_A, category_B)]
    tab(r, "detail_disruption_differ", 40)
  }
} else if (nrow(mm)) {
  say("", "_No row-level detail yet: ", if (!dir.exists(dA)) nA else nB, " has no detail/ folder._")
}

writeLines(md, file.path(out, "COMPARE.md"))
cat("\nWrote", file.path(out, "COMPARE.md"), "\n")
