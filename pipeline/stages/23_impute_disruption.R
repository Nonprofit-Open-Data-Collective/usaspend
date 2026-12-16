## Copied 2026-12-16 from Documents/USASPEND/scripts; paths now come from ../config.R.
## Stage 23: preliminary outlay imputation + award-level disruption flags.
##
## Imputation: the package's bundled liquidation-curve model (pooled truth, pilot +
## 1,000-UEI sample, 2,785 awards; cells dur_bin x late_start x short_family).
## Two runs:
##   (a) current ledger  -> award x FY imputed cash (the database's outlay layer)
##   (b) ledger as of T0 -> expected cash FY2025+ had nothing changed, for the
##       awards active at T0: the "cash at stake" on disrupted awards.
##
## Disruption: for every award active at a reference date T (scheduled to be
## running on T), read the us_disruption_flags() signals in the window
## [T, T + W] and classify the award. T0 = 2025-01-20; the baseline cohort uses
## T = 2023-01-20 with the same window length, so every rate has a
## pre-period comparison (disruption is a change in the rate).
suppressPackageStartupMessages({ library(usaspend); library(data.table); library(DBI) })
.f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1]
source(file.path(dirname(normalizePath(.f)), "..", "config.R")); guard_out()
options(usaspend.cache_dir = root, width = 220, datatable.print.nrows = 100)
cat("usaspend build:", format(file.info(system.file("DESCRIPTION", package = "usaspend"))$mtime), "| outlay_model cells:", paste(usaspend::outlay_model$cells, collapse = " x "), "
")
stamp <- function(...) { cat(format(Sys.time(), "%H:%M:%S"), ..., "\n"); flush.console() }

p   <- readRDS(file.path(od, "panel_fiscal.rds"))
org <- readRDS(file.path(od, "org_size.rds"))
om  <- unique(p$org_map[in_sample == TRUE, .(uei, org_id)])
tx  <- p$transactions[recipient_uei %in% om$uei & !is.na(action_date) & !is.na(award_key)]
DATA_END <- max(tx$action_date[tx$action_date <= Sys.Date()])
stamp("in-sample transactions:", nrow(tx), " awards:", uniqueN(tx$award_key), " data end:", format(DATA_END))

## ---- agency groups -----------------------------------------------------------
ag_short <- function(x) fcase(
  x %like% "Health and Human",               "HHS",
  x %like% "International Development",      "USAID",
  x %like% "Department of State",            "State",
  x %like% "Department of Education",        "Education",
  x %like% "Housing and Urban",              "HUD",
  x %like% "Department of Defense",          "DoD",
  x %like% "Department of Agriculture",      "USDA",
  x %like% "Department of Justice",          "DOJ",
  x %like% "Department of Labor",            "Labor",
  x %like% "Environmental Protection",       "EPA",
  x %like% "National Science Foundation",    "NSF",
  x %like% "Aeronautics and Space",          "NASA",
  x %like% "Department of the Interior",     "Interior",
  x %like% "Homeland Security",              "DHS",
  x %like% "Department of Commerce",         "Commerce",
  x %like% "Department of Energy",           "Energy",
  x %like% "Department of Transportation",   "DOT",
  x %like% "Veterans Affairs",               "VA",
  x %like% "Department of the Treasury",     "Treasury",
  x %like% "Small Business Administration",  "SBA",
  x %like% "National Community Service|AmeriCorps", "AmeriCorps",
  x %like% "Endowment for the Arts",         "NEA",
  x %like% "Endowment for the Humanities",   "NEH",
  x %like% "Museum and Library",             "IMLS",
  is.na(x),                                  "Unknown",
  default = "Other")

## ---- (0) outlay model: the package's bundled outlay_model -----------------------
## Pooled truth (pilot + 1,000-UEI sample, 2,785 awards), cells dur_bin x
## late_start x short_family -- installed from main + claude/pooled-outlay-model
## (9bcd87a), 2026-09-18. Stage 12's agency split was rejected there (not
## significantly better, and it hard-codes one training mix's agency list).
model <- usaspend::outlay_model
stamp("bundled model: cells", paste(model$cells, collapse = " x "), "| truth awards", model$meta$n_awards,
      "| fitted", format(model$meta$fitted_at))
big <- NULL
impute <- function(ledger) usaspend::us_impute_outlays(ledger, model = model)

## ---- (a) current ledger ---------------------------------------------------------
imp <- impute(tx)
stamp("imputed award-years:", nrow(imp), " awards:", uniqueN(imp$award_key))
print(unique(imp[, .(award_key, imputation_method)])[, .N, by = imputation_method])
saveRDS(imp, file.path(od, "imputed_outlays.rds"), compress = FALSE)

## award -> org (dominant recipient), for rollups
aw_org <- tx[, .(amt = sum(abs(federal_action_obligation), na.rm = TRUE), n = .N),
             by = .(award_key, recipient_uei)][order(award_key, -amt, -n)][, .SD[1], by = award_key]
aw_org <- merge(aw_org[, .(award_key, recipient_uei)], om, by.x = "recipient_uei", by.y = "uei")
org_fy <- merge(imp, aw_org[, .(award_key, org_id)], by = "award_key")[
  , .(outlay_imputed = sum(outlay_imputed)), by = .(org_id, fy)]
obl_fy <- p$panel[, .(obligation_net = sum(obligation_net)), by = .(org_id, fy = year)]
org_fy <- merge(obl_fy, org_fy, by = c("org_id", "fy"), all = TRUE)
for (cc in c("obligation_net", "outlay_imputed")) set(org_fy, which(is.na(org_fy[[cc]])), cc, 0)
saveRDS(org_fy, file.path(od, "org_fy_obligation_imputed.rds"))
cat("\nAll orgs, by FY ($M): obligations vs imputed cash\n")
print(org_fy[fy >= 2015 & fy <= 2030, .(oblig_M = round(sum(obligation_net) / 1e6), imputed_M = round(sum(outlay_imputed) / 1e6)), by = fy][order(fy)])

## ---- disruption flags on the ledger ---------------------------------------------
f <- us_disruption_flags(tx)
f[, agency := ag_short(awarding_agency_name)]
stamp("flags computed")

## award attributes: originating agency = agency of the first action
setorder(f, award_key, action_date, modification_number)
spine <- f[, .(award_group = award_group[1], award_family = award_family[1],
               agency_orig = agency[1], agency_orig_name = awarding_agency_name[1],
               sub_agency = awarding_sub_agency_name[1],
               first_action = min(action_date), pop_start = min(pop_start_date, na.rm = TRUE),
               oblig_total = sum(federal_action_obligation, na.rm = TRUE)), by = award_key]
spine[is.infinite(pop_start), pop_start := NA]
spine <- merge(spine, aw_org[, .(award_key, org_id)], by = "award_key", all.x = TRUE)
spine <- merge(spine, org[, .(org_id = ein, size, revenue_amount)], by = "org_id", all.x = TRUE)
spine[is.na(size), size := "unknown"]

## disruption universe: grants/cooperative agreements and contracts (definitive,
## orders); loans, direct payments, insurance and IDV vehicles excluded; DLA
## supply orders excluded (routine cancel/re-date churn, see the vignette).
spine[, in_universe := award_family %in% c("grant", "contract") &
                       !sub_agency %like% "Defense Logistics"]

cohort <- function(T, W, label) {
  Tend <- T + W
  ## schedule in force at T: pop_end of the last action on/before T
  before <- f[action_date <= T, .(sched_end_T = pop_end_date[.N], oblig_T = sum(federal_action_obligation, na.rm = TRUE),
                                  last_pos_T = suppressWarnings(max(action_date[federal_action_obligation > 0]))),
              by = award_key]
  before[is.infinite(last_pos_T), last_pos_T := NA]
  a <- merge(spine[in_universe == TRUE], before, by = "award_key")
  a <- a[!is.na(sched_end_T) & sched_end_T >= T & (is.na(pop_start) | pop_start <= T)]
  ## implausible schedules (end > 15 years out) are data errors, not awards
  a <- a[sched_end_T <= T + 15 * 365]
  w <- f[award_key %in% a$award_key & action_date >= T & action_date <= Tend]
  s <- w[, .(
    n_actions_w      = .N,
    term_code        = any(dsr_term_code),
    term_text        = any(dsr_term_text),
    rescinded        = any(dsr_rescinded),
    end_cut_now      = any(dsr_end_cut & !is.na(pop_end_date) & pop_end_date <= action_date + 90),
    end_cut          = any(dsr_end_cut),
    early_deob       = any(dsr_early_deob),
    early_deob_amt   = -sum(federal_action_obligation[dsr_early_deob], na.rm = TRUE),
    deob_amt         = -sum(pmin(federal_action_obligation, 0), na.rm = TRUE),
    ceiling_cut      = any(dsr_ceiling_cut),
    ceiling_cut_amt  = -sum(ceiling_change[dsr_ceiling_cut], na.rm = TRUE),
    stop_work        = any(dsr_stop_work),
    extension        = any(dsr_extension),
    agency_change    = any(dsr_agency_change),
    novation         = any(dsr_novation),
    transfer_code    = any(dsr_transfer),
    recipient_change = any(dsr_recipient_change),
    pos_oblig_w      = sum(pmax(federal_action_obligation, 0), na.rm = TRUE),
    first_term_date  = suppressWarnings(min(action_date[dsr_term_code | dsr_term_text])),
    last_pos_w       = suppressWarnings(max(action_date[federal_action_obligation > 0]))), by = award_key]
  a <- merge(a, s, by = "award_key", all.x = TRUE)
  lgl <- names(a)[vapply(a, is.logical, logical(1)) & names(a) != "in_universe"]
  for (cc in lgl) set(a, which(is.na(a[[cc]])), cc, FALSE)
  for (cc in c("n_actions_w", "early_deob_amt", "deob_amt", "ceiling_cut_amt", "pos_oblig_w"))
    set(a, which(is.na(a[[cc]])), cc, 0)
  a[is.infinite(first_term_date), first_term_date := NA]
  a[is.infinite(last_pos_w), last_pos_w := NA]
  ## current schedule (end of window)
  sched_now <- f[award_key %in% a$award_key & action_date <= Tend, .(sched_end_w = pop_end_date[.N]), by = award_key]
  a <- merge(a, sched_now, by = "award_key", all.x = TRUE)

  ## missed continuation (assistance): last funding before/in the window, the
  ## schedule still ran > 400 days past it, the next year's money was due in the
  ## window, and nothing arrived within 120 days of due (45-day reporting lag)
  a[, last_pos := fcoalesce(last_pos_w, last_pos_T)]
  a[, due := last_pos + 365]
  a[, missed_continuation := award_group == "assistance" & !is.na(last_pos) &
                             sched_end_w > last_pos + 400 & due >= T &
                             due + 120 <= Tend - 45]
  a[is.na(missed_continuation), missed_continuation := FALSE]

  a[, terminated_formal := (term_code | term_text) & !rescinded]
  a[, terminated_quiet  := end_cut_now & !terminated_formal]
  a[, terminated := terminated_formal | terminated_quiet]
  a[, reduced := !terminated & (early_deob | ceiling_cut | (end_cut & !end_cut_now) | (rescinded & (term_code | term_text)))]
  a[, stalled := !terminated & !reduced & (missed_continuation | stop_work)]
  a[, transferred := agency_change | novation | transfer_code | recipient_change]
  a[, disrupted := terminated | reduced | stalled]
  a[, category := fcase(terminated_formal, "terminated (formal)", terminated_quiet, "terminated (quiet truncation)",
                        reduced, "reduced", stalled, "stalled", default = "none")]
  a[, cohort := label][, T := T][, Tend := Tend]
  a[]
}

W <- DATA_END - as.Date("2025-01-20")
act25 <- cohort(as.Date("2025-01-20"), W, "2025")
act23 <- cohort(as.Date("2023-01-20"), W, "2023 baseline")
stamp("cohorts: 2025 =", nrow(act25), " baseline =", nrow(act23), " window days =", as.integer(W))

## ---- (b) cash at stake: impute on the ledger as it stood at T0 ------------------
T0 <- as.Date("2025-01-20")
imp0 <- impute(tx[action_date < T0 & award_key %in% act25$award_key])
stake <- imp0[fy >= 2025, .(cash_expected_fy25plus = sum(outlay_imputed)), by = award_key]
act25 <- merge(act25, stake, by = "award_key", all.x = TRUE)
act25[is.na(cash_expected_fy25plus), cash_expected_fy25plus := 0]
cur <- imp[fy >= 2025, .(cash_imputed_now_fy25plus = sum(outlay_imputed)), by = award_key]
act25 <- merge(act25, cur, by = "award_key", all.x = TRUE)
act25[is.na(cash_imputed_now_fy25plus), cash_imputed_now_fy25plus := 0]

saveRDS(list(active_2025 = act25, active_2023 = act23, data_end = DATA_END, window_days = as.integer(W),
             big_agencies = big), file.path(od, "disruption_awards.rds"), compress = FALSE)
flagcols <- c("terminated_formal", "terminated_quiet", "terminated", "reduced", "stalled", "disrupted", "transferred",
              "term_code", "term_text", "rescinded", "end_cut", "early_deob", "ceiling_cut", "stop_work",
              "missed_continuation", "extension", "agency_change", "novation", "recipient_change")
cmp <- rbind(act25, act23, fill = TRUE)[, c(list(active = .N), lapply(.SD, function(v) round(100 * mean(v), 2))),
                                         by = cohort, .SDcols = flagcols]
cat("\n== Active-award cohorts: % flagged ==\n"); print(t(cmp))

## ---- database tables ------------------------------------------------------------
con <- dbConnect(duckdb::duckdb(), file.path(od, "usaspend_nonprofit.duckdb"))
dbWriteTable(con, "org_size", as.data.frame(org), overwrite = TRUE)
dbWriteTable(con, "imputed_outlays", as.data.frame(imp), overwrite = TRUE)
dbWriteTable(con, "org_fy_obligation_imputed", as.data.frame(org_fy), overwrite = TRUE)
dbWriteTable(con, "disruption_active_2025", as.data.frame(act25), overwrite = TRUE)
dbWriteTable(con, "disruption_active_2023", as.data.frame(act23), overwrite = TRUE)
dbWriteTable(con, "award_spine", as.data.frame(spine), overwrite = TRUE)
dbDisconnect(con, shutdown = TRUE)
stamp("IMPUTE+DISRUPTION COMPLETE")
