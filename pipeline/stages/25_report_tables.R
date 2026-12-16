## Copied 2026-12-16 from Documents/USASPEND/scripts; paths now come from ../config.R.
## Stage 25: tables for the two reports -- (1) size of disruption among active
## awards, (2) award profiles by organization size. Output: report_tables.rds
## and CSVs under NONPROFIT/report/.
suppressPackageStartupMessages({ library(usaspend); library(data.table); library(jsonlite) })
.f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1]
source(file.path(dirname(normalizePath(.f)), "..", "config.R")); guard_out()
rd <- file.path(od, "report"); dir.create(rd, showWarnings = FALSE)
options(width = 220, datatable.print.nrows = 60)
p   <- readRDS(file.path(od, "panel_fiscal.rds"))
org <- readRDS(file.path(od, "org_size.rds"))
dz  <- readRDS(file.path(od, "disruption_awards.rds"))
imp <- readRDS(file.path(od, "imputed_outlays.rds"))
a25 <- dz$active_2025; a23 <- dz$active_2023
## ---- flag repair (flags_version 2) ---------------------------------------------
## (1) missed_continuation was NA (not FALSE) for assistance awards with a
##     missing schedule, propagating NA to stalled / disrupted / category.
## (2) missed_continuation only counts for awards funded in ANNUAL increments:
##     at least one earlier gap of 240-500 days between positive funding
##     actions up to the last funding. Without that it flagged ~20% of the
##     baseline too -- multi-year awards funded up front (standard NSF grants,
##     the EPA GGRF awards) never expect a second payment.
fix_flags <- function(a) {
  a <- copy(a)
  pos <- unique(p$transactions[award_key %in% a$award_key & federal_action_obligation > 0,
                               .(award_key, d = action_date)])
  pos <- merge(pos, a[, .(award_key, last_pos)], by = "award_key")[d <= last_pos]
  setorder(pos, award_key, d)
  pos[, gap := as.integer(d - shift(d)), by = award_key]
  annual <- pos[, .(annual_funder = any(gap %between% c(240L, 500L), na.rm = TRUE)), by = award_key]
  a[, annual_funder := NULL]
  a <- merge(a, annual, by = "award_key", all.x = TRUE)
  a[is.na(annual_funder), annual_funder := FALSE]
  a[is.na(missed_continuation), missed_continuation := FALSE]
  a[, missed_continuation := missed_continuation & annual_funder]
  a[, stalled := !terminated & !reduced & (missed_continuation | stop_work)]
  a[, disrupted := terminated | reduced | stalled]
  a[, category := fcase(terminated_formal, "terminated (formal)", terminated_quiet, "terminated (quiet truncation)",
                        reduced, "reduced", stalled, "stalled", default = "none")]
  a
}
if (!identical(dz$flags_version, 2L)) {
  a25 <- fix_flags(a25); a23 <- fix_flags(a23)
  dz$active_2025 <- a25; dz$active_2023 <- a23; dz$flags_version <- 2L
  saveRDS(dz, file.path(od, "disruption_awards.rds"), compress = FALSE)
  con <- DBI::dbConnect(duckdb::duckdb(), file.path(od, "usaspend_nonprofit.duckdb"))
  DBI::dbWriteTable(con, "disruption_active_2025", as.data.frame(a25), overwrite = TRUE)
  DBI::dbWriteTable(con, "disruption_active_2023", as.data.frame(a23), overwrite = TRUE)
  DBI::dbDisconnect(con, shutdown = TRUE)
  cat("flags_version 2 written: disruption_awards.rds and database\n")
}
stopifnot(!anyNA(a25$disrupted), !anyNA(a23$disrupted))
xw  <- data.table::fread(xw_path, colClasses = "character")
con <- DBI::dbConnect(duckdb::duckdb(), file.path(od, "usaspend_nonprofit.duckdb"), read_only = TRUE)
spine <- as.data.table(DBI::dbGetQuery(con, "SELECT * FROM award_spine"))
DBI::dbDisconnect(con, shutdown = TRUE)
## ---- size floor: federal obligations are revenue --------------------------------
## Some crosswalk EINs are a small sibling of the real recipient (Washington
## University's UEI -> "Washington University Student Media"; MITRE -> "MITRE
## Engenuity"), and $0-revenue BMF filers include large recipients. Effective
## revenue = max(BMF revenue, largest single-FY net federal obligation FY2020-2024).
fedmax <- p$panel[year %between% c(2020, 2024), .(o = sum(obligation_net)), by = .(org_id, year)][
  , .(fed_max_fy = max(o)), by = org_id]
org <- merge(org, fedmax, by.x = "ein", by.y = "org_id", all.x = TRUE)
org[, size_bmf := size]
org[, revenue_eff := pmax(fcoalesce(revenue_amount, 0), fcoalesce(fed_max_fy, 0))]
org[, size := fcase(revenue_eff <= 0, "unknown", revenue_eff < 1e6, "small",
                    revenue_eff < 1e7, "medium", default = "large")]
out_reclass <- dcast(org[, .N, by = .(size_bmf, size)], size_bmf ~ size, value.var = "N", fill = 0)
cat("\n== size: BMF-only (rows) vs effective (cols) ==\n"); print(out_reclass)
remap <- function(d) { d[, size := org$size[match(org_id, org$ein)]]; d[is.na(size), size := "unknown"]; d }
a25 <- remap(a25); a23 <- remap(a23); spine <- remap(spine)
SZ <- c("small", "medium", "large", "unknown")
sz <- function(x) factor(x, SZ)
T0 <- as.Date("2025-01-20")
out <- list(meta = list(data_end = format(dz$data_end), window_days = dz$window_days,
                        n_crosswalk_uei = uniqueN(xw$uei), n_crosswalk_ein = uniqueN(xw$ein)))
out$size_reclass <- out_reclass

## ---- award spine with schedule ----------------------------------------------------
aw <- merge(spine, p$awards[, .(award_key, pop_start_date, pop_end_date, cfda_title, recipient_state)],
            by = "award_key", all.x = TRUE)
aw[, dur_yrs := as.numeric(pop_end_date - pop_start_date) / 365.25]
aw[dur_yrs < 0 | dur_yrs > 30, dur_yrs := NA]
aw[, first_fy := as.integer(format(first_action, "%Y")) + (as.integer(format(first_action, "%m")) >= 10)]
recent <- aw[first_fy >= 2020]
## contract purchase orders under $10K (2.28M, almost all AbilityOne orders via GSA
## FAS and DLA) are reported separately so they do not swamp the award profiles
recent[, micro := award_family == "contract" & oblig_total < 1e4]
out$micro_orders <- recent[(micro), .(orders = .N, orgs = uniqueN(org_id), dollars_M = round(sum(oblig_total) / 1e6, 1)), by = .(size = factor(size, c("small", "medium", "large", "unknown")))][order(size)]
recent_all <- recent; recent <- recent[micro == FALSE]

## ---- 1. organization coverage ---------------------------------------------------------
orgs <- copy(org)[, size := sz(size)]
with_aw <- unique(aw[!is.na(org_id), .(org_id)])[, any_award := TRUE]
rec_org <- unique(recent[!is.na(org_id), .(org_id)])[, recent_award := TRUE]
act_org <- unique(a25[, .(org_id)])[, active_T0 := TRUE]
dis_org <- unique(a25[disrupted == TRUE, .(org_id)])[, any_disrupted := TRUE]
orgs <- Reduce(function(x, y) merge(x, y, by.x = "ein", by.y = "org_id", all.x = TRUE),
               list(orgs, with_aw, rec_org, act_org, dis_org))
for (cc in c("any_award", "recent_award", "active_T0", "any_disrupted")) set(orgs, which(is.na(orgs[[cc]])), cc, FALSE)
out$orgs <- orgs[, .(orgs = .N, with_any_award = sum(any_award), with_award_fy2020plus = sum(recent_award),
                     with_active_award_T0 = sum(active_T0), with_disrupted_award = sum(any_disrupted),
                     pct_active_orgs_disrupted = round(100 * sum(any_disrupted) / sum(active_T0), 1),
                     median_revenue_M = round(median(revenue_amount, na.rm = TRUE) / 1e6, 2)),
                 by = size][order(size)]

## ---- 2. award profiles, awards first obligated FY2020+ -----------------------------
recent[, size := sz(size)]
out$awards_per_org <- recent[!is.na(org_id), .N, by = .(size, org_id)][, .(
  orgs = .N, awards = sum(N), mean_awards = round(mean(N), 1), median_awards = as.numeric(median(N)),
  p90_awards = quantile(N, .9), pct_one_award = round(100 * mean(N == 1), 1)), by = size][order(size)]
out$award_family <- dcast(recent[, .N, by = .(size, award_family)], size ~ award_family, value.var = "N", fill = 0)
gc_ <- recent[award_family %in% c("grant", "contract")]
out$award_size <- gc_[, .(awards = .N, total_oblig_B = round(sum(oblig_total) / 1e9, 2),
                          median_award_K = round(median(oblig_total) / 1e3, 1),
                          mean_award_K = round(mean(oblig_total) / 1e3, 1),
                          p90_award_K = round(quantile(oblig_total, .9) / 1e3, 1)),
                      by = .(size, award_family)][order(award_family, size)]
gc_[, size_bin := cut(oblig_total, c(-Inf, 5e4, 2.5e5, 1e6, 5e6, Inf),
                      labels = c("<$50K", "$50K-250K", "$250K-1M", "$1M-5M", "$5M+"))]
out$award_size_bins <- dcast(gc_[, .N, by = .(size, size_bin)][, pct := round(100 * N / sum(N), 1), by = size],
                             size ~ size_bin, value.var = "pct", fill = 0)
out$pop_length <- gc_[!is.na(dur_yrs), .(awards = .N, median_years = round(median(dur_yrs), 2),
                                         mean_years = round(mean(dur_yrs), 2),
                                         pct_multi_year = round(100 * mean(dur_yrs > 1.05), 1),
                                         pct_3plus_years = round(100 * mean(dur_yrs >= 3), 1)),
                      by = .(size, award_family)][order(award_family, size)]
ag <- gc_[, .(awards = .N, dollars = sum(oblig_total)), by = .(size, agency_orig)]
ag[, `:=`(pct_awards = round(100 * awards / sum(awards), 1), pct_dollars = round(100 * dollars / sum(dollars), 1)), by = size]
out$agencies <- ag[order(size, -dollars)][, .SD[1:8], by = size][!is.na(agency_orig)]
out$agency_orgs <- gc_[!is.na(org_id), .(orgs = uniqueN(org_id)), by = .(size, agency_orig)][
  , pct_orgs := round(100 * orgs / uniqueN(gc_[size == .BY$size & !is.na(org_id), org_id]), 1), by = size][order(size, -orgs)][, .SD[1:8], by = size]
out$n_agencies_per_org <- gc_[!is.na(org_id), .(n_ag = uniqueN(agency_orig)), by = .(size, org_id)][
  , .(median_agencies = as.numeric(median(n_ag)), pct_single_agency = round(100 * mean(n_ag == 1), 1)), by = size][order(size)]

## federal obligations per org and federal share of BMF revenue, FY2024
fy24 <- p$panel[year == 2024, .(fed_oblig = sum(obligation_net)), by = org_id]
fy24 <- merge(fy24, org[, .(org_id = ein, size, revenue_amount)], by = "org_id")
out$fed_fy2024 <- fy24[, .(orgs = .N, total_B = round(sum(fed_oblig) / 1e9, 2),
                           median_fed_K = round(median(fed_oblig) / 1e3, 1),
                           median_fed_to_revenue = round(median(fed_oblig / revenue_amount, na.rm = TRUE), 3)),
                       by = .(size = sz(size))][order(size)]

## ---- 3. disruption: cohort comparison -----------------------------------------------
fl <- c("disrupted", "terminated", "terminated_formal", "terminated_quiet", "reduced", "stalled", "transferred",
        "term_code", "term_text", "rescinded", "end_cut", "early_deob", "ceiling_cut", "stop_work",
        "missed_continuation", "extension", "agency_change", "novation", "recipient_change")
both <- rbind(a25, a23, fill = TRUE)
rt <- both[, c(list(active = .N), lapply(.SD, function(v) round(100 * mean(v), 2))), by = cohort, .SDcols = fl]
out$rates <- rt
cnt <- both[, c(list(active = .N), lapply(.SD, sum)), by = cohort, .SDcols = fl]
out$counts <- cnt
rate_by <- function(v) {
  x <- both[, .(active = .N, disrupted = sum(disrupted), pct = round(100 * mean(disrupted), 1),
                terminated = sum(terminated), reduced = sum(reduced), stalled = sum(stalled)), by = c("cohort", v)]
  w <- dcast(x, as.formula(paste(v, "~ cohort")), value.var = c("active", "disrupted", "pct", "terminated", "reduced", "stalled"))
  setnames(w, gsub(" baseline", "", names(w)))
  w[, excess_pp := pct_2025 - pct_2023]
  w[, excess_awards := round(disrupted_2025 - active_2025 * pct_2023 / 100)]
  w[order(-active_2025)]
}
out$by_agency <- rate_by("agency_orig")
out$by_family <- rate_by("award_family")
both[, size := sz(size)]
out$by_size   <- rate_by("size")[order(size)]

## dollars on 2025 active awards
out$dollars <- a25[, .(awards = .N, orgs = uniqueN(org_id),
                       oblig_to_T0_B = round(sum(oblig_T) / 1e9, 2),
                       deob_in_window_M = round(sum(deob_amt) / 1e6, 1),
                       early_deob_M = round(sum(early_deob_amt) / 1e6, 1),
                       ceiling_cut_M = round(sum(ceiling_cut_amt) / 1e6, 1),
                       new_oblig_in_window_B = round(sum(pos_oblig_w) / 1e9, 2),
                       cash_expected_fy25plus_B = round(sum(cash_expected_fy25plus) / 1e9, 2),
                       cash_imputed_now_fy25plus_B = round(sum(cash_imputed_now_fy25plus) / 1e9, 2)),
                   by = category][order(-awards)]
out$dollars_base <- a23[, .(awards = .N, oblig_to_T_B = round(sum(oblig_T) / 1e9, 2),
                            deob_in_window_M = round(sum(deob_amt) / 1e6, 1),
                            ceiling_cut_M = round(sum(ceiling_cut_amt) / 1e6, 1)), by = category][order(-awards)]
out$dollars_by_size <- a25[, .(active = .N, disrupted = sum(disrupted),
                               oblig_T_disrupted_B = round(sum(oblig_T[disrupted]) / 1e9, 2),
                               cash_at_stake_disrupted_B = round(sum(cash_expected_fy25plus[disrupted]) / 1e9, 2),
                               cash_at_stake_all_B = round(sum(cash_expected_fy25plus) / 1e9, 2)), by = .(size = sz(size))][order(size)]
## org exposure: share of an org's FY25+ expected cash sitting on disrupted awards
ox <- a25[, .(stake = sum(cash_expected_fy25plus), stake_dis = sum(cash_expected_fy25plus[disrupted]),
              n_act = .N, n_dis = sum(disrupted)), by = .(org_id, size)]
ox[, share := fifelse(stake > 0, stake_dis / stake, NA_real_)]
out$org_exposure <- ox[, .(orgs_active = .N, orgs_any_disrupted = sum(n_dis > 0),
                           pct_orgs_any = round(100 * mean(n_dis > 0), 1),
                           orgs_half_cash_disrupted = sum(share >= .5, na.rm = TRUE),
                           orgs_all_awards_disrupted = sum(n_dis == n_act)), by = .(size = sz(size))][order(size)]
## timing of first termination signal
tm <- a25[terminated_formal == TRUE & !is.na(first_term_date), .N, by = .(month = format(first_term_date, "%Y-%m"))][order(month)]
out$term_months <- tm
out$by_state <- a25[, .(active = .N, disrupted = sum(disrupted), pct = round(100 * mean(disrupted), 1)),
                    by = .(state = aw$recipient_state[match(award_key, aw$award_key)])][order(-disrupted)][1:15]
## top 20 disrupted awards by cash at stake (for the appendix)
out$top_awards <- a25[disrupted == TRUE][order(-cash_expected_fy25plus)][1:25, .(
  award_key, agency_orig, award_family, category, size,
  org = org$org_name_display[match(org_id, org$ein)],
  oblig_T_M = round(oblig_T / 1e6, 2), stake_M = round(cash_expected_fy25plus / 1e6, 2),
  deob_M = round(deob_amt / 1e6, 2), ceiling_cut_M = round(ceiling_cut_amt / 1e6, 2))]

## imputation overview
out$imputation <- unique(imp[, .(award_key, imputation_method)])[, .N, by = imputation_method]
out$imputed_by_fy <- readRDS(file.path(od, "org_fy_obligation_imputed.rds"))[fy >= 2016 & fy <= 2030,
  .(oblig_B = round(sum(obligation_net) / 1e9, 2), imputed_cash_B = round(sum(outlay_imputed) / 1e9, 2)), by = fy][order(fy)]

for (nm in names(out)) if (is.data.frame(out[[nm]])) { cat("\n==", nm, "==\n"); print(out[[nm]]); fwrite(out[[nm]], file.path(rd, paste0(nm, ".csv"))) }
saveRDS(out, file.path(rd, "report_tables.rds"))
writeLines(toJSON(out, dataframe = "rows", auto_unbox = TRUE, digits = NA, na = "null"), file.path(rd, "report_tables.json"))
cat("REPORT TABLES COMPLETE\n")
