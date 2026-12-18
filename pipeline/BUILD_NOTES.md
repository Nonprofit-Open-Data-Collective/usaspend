# Build notes: comparing versions of the nonprofit database

A shared log for every build of the nonprofit database: the 2026-09 original,
the laptop refresh and the fresh build on the other machine. Each machine
appends its own entry, then commits and pushes, so differences can be traced
to a snapshot, a package version or the update strategy.

Add an entry when a build starts and fill it in when the build finishes. Put
comparison results under **Comparisons**. Newest entries go at the bottom of
each section.

## Entry template

```
### <build name> (<machine>, <start date>)
- Script / command:
- Package commit (git rev-parse --short HEAD):
- Archive snapshot (BUILD_INFO.json "snapshot"):   files:   source: All | per-agency
- Change window (refresh only):
- Kit (KIT_INFO.txt md5 of crosswalk / BMF subset):
- Finished:            run time:
- fy_transactions rows:        fy_panel rows:        awards:
- Coverage check (refresh only, BUILD_INFO.json "coverage_check"):
- Problems / reruns:
```

## Builds

### 2026-09 original (laptop, 2026-09-18)
- Scripts: `Documents/USASPEND/scripts/20`–`27` (before `pipeline/` existed)
- Package: installed build of 2026-09-18 (older than the repo's 2026-11-24 R code)
- Archive snapshot: 2026-09-06, 38 all-agency files (FY2008–FY2026), source: All
- Kit: crosswalk_full.csv md5 `681fd4e143a21aec8ae0dfa336e3ec56`. The BMF was
  the full 2026-08-20 file; `bmf_subset.csv` is cut from that same file.
- Data end: newest action_date 2026-09-06, newest last_modified_date 2026-09-04
- Row counts:

  | Table | Rows |
  |---|---|
  | fy_transactions | 10,641,743 |
  | fy_panel | 6,795,525 |
  | fy_awards | 5,113,737 |
  | disruption_active_2025 | 162,416 (23,239 disrupted) |

### Laptop refresh (laptop, 2026-12-16 to 2026-12-17)
- Script: `Rscript pipeline/refresh.R` with `R_LIBS=Documents/USASPEND/rlib_pipeline`
- Package commit: started on `18952bc`; restarted 2026-12-17 09:14 on `6d539d5`
  (change-zip download retry) with the package at `fc6cd51`
- Archive snapshot: 2026-12-06, per-agency, FY2026 (224 files; none listed yet
  for FY2027)
- Change window: last_modified_date 2026-09-01 to 2026-12-06 (requested as
  [from, to) month windows ending 2026-12-07). Changed transactions: 1,577,721
  contracts, 734,513 assistance; of those, 9,125 contract and 6,267 assistance
  crosswalk rows dated before FY2026. Assistance after Oct 1: 38 rows.
- Coverage check: the per-agency FY2026 files hold 99.94% of the contract keys
  (343,210 of 343,404) and 99.96% of the assistance keys (329,843 of 329,979)
  in the 2026-09 all-agency FY2026 files; they hold 398,894 and 391,575 keys in
  all.
- Finished: 2026-12-17 14:08. Stage times: 20 = 13.9 min, 21 = 74.6 min,
  22 = 0.1 min, 23 = 110.3 min, 25 = 6.8 min.
- Row counts: fy_transactions 10,762,641; fy_panel 6,867,694; fy_awards
  5,176,562; disruption_active_2025 162,450 (24,224 disrupted)
- Problems / reruns: on the first run the October contracts zip download failed
  silently (R's 60 s default timeout, one attempt), and the run lost a night
  resubmitting the job. Fixed in `6d539d5`; on the rerun every window succeeded
  first time.
- Rerun 2026-12-17 21:00–23:00 with the DoD key fix (see Comparisons): carried
  rows rebuilt, stages 21–25 rerun (21 = 41 min, 23 = 64.7 min, 25 = 3.8 min).
  Row counts after the fix: fy_transactions 10,759,230; fy_panel 6,867,648;
  fy_awards 5,176,559; disruption_active_2025 162,450 (24,224 disrupted).

### Fresh build (other machine, started 2026-12-16 14:03)
- Script / command: `Rscript pipeline/fresh_build.R` with
  `USASPEND_ROOT=D:\USASPEND`, `USASPEND_KIT=D:\USASPEND\build_kit`;
  log in `D:\USASPEND\fresh_build.log`
- Machine: Windows 11, R 4.5.3, 127 GB RAM, `USASPEND_DUCK_MEM` default (36GB)
- Package commit: started on `18952bc`; restarted 16:39 on `fc6cd51` (archive
  download retry fix), installed with `R CMD INSTALL .` into the default user
  library
- Archive snapshot: 2026-12-06   files: 4,256 (112 agencies x FY2008–FY2026 x
  2 families; none listed yet for FY2027)   source: per-agency
- Kit: copied from Dropbox `ncn-embed/build_kit`; crosswalk_full.csv md5
  `681fd4e143a21aec8ae0dfa336e3ec56`, bmf_subset.csv md5
  `7bf4b3592b902aa28ae484e8b21aaabf` (both match KIT_INFO.txt)
- Finished: 2026-12-17 04:02   run time: 14 h wall clock (listing 1 h 12 min;
  downloads 9 h 15 min after the restart; stages 20–25 2 h 8 min: 20 = 42.7 min,
  21 = 36 min, 22 = 0 min, 23 = 46.4 min, 25 = 3 min)
- Data end: newest action_date 2026-09-30 (grants 2026-09-29), newest
  last_modified_date 2026-12-01 (grants 2026-10-09)
- Row counts (2026-09 original in brackets):

  | Table | Rows |
  |---|---|
  | fy_transactions | 10,760,499 (10,641,743) |
  | fy_panel | 6,868,735 (6,795,525) |
  | fy_awards | 5,176,669 (5,113,737) |
  | disruption_active_2025 | 162,699 (162,416); 24,532 disrupted (23,239) |

- Problems / reruns: on the first download pass, 3,913 of 3,968 archive
  downloads failed silently right after the listing (the files downloaded fine
  minutes later; probably throttling). Stopped after pass 1, added per-file
  retry with backoff and failure logging (`fc6cd51`), reinstalled and reran:
  0 failed attempts, all 4,256 archives unpacked. Stage warnings: stage 21
  "37860 awards break the lifetime identity with no structural explanation";
  stage 25 data.table warnings about removing a missing `annual_funder` column.

## What changed at USAspending (as observed)

- **2026-12-16: the all-agency annual archives are no longer published.**
  `list_monthly_files` with `agency = "all"` returns `[]`, and
  `FY2026_All_*_Full_20261206.zip` returns 403. Per-agency files
  (`FY2026_012_Assistance_Full_20261206.zip`, …) are listed for all 112 award
  agencies. Builds from now on read per-agency files. The 2026-09 build is the
  last one made from all-agency files.
- **2026-12-16: no new assistance actions since early October 2026.** The bulk
  download finds no assistance actions with an action_date after early October,
  and assistance last-modified counts drop to zero (rows per week). **Correction
  2026-12-17:** the zero last-modified counts are a gap in the bulk download,
  not a stop in updates. The 2026-12-06 per-agency archives hold at least 1,600
  assistance rows for crosswalk organizations last modified 2026-09-24 to
  2026-12-01 (VA CFDA 64.024 on Oct 30, USDA on Oct 16, ...) that
  `bulk_download/awards` with `date_type = last_modified_date` does not return
  (see Comparisons):

  | Week | Assistance | Contracts |
  |---|---|---|
  | Sep 3–6 | 52k | 98k |
  | Oct 6–13 | 10 | 66k |
  | Nov 3–10 | 0 | 81k |
  | Dec 7–15 | 0 | 90k |

  Grant totals for FY2027 will be close to zero in any build until
  USAspending catches up.

## Comparisons

### refresh_2026-12-06 vs fresh_2026-12-06 (2026-12-17)

Report: `pipeline/fingerprints/compare_refresh_2026-12-06_vs_fresh_2026-12-06/COMPARE.md`
(the committed report is the second round, after the DoD fix, with row-level
detail from both machines).

**Round 1 (refresh as first built):** 767 groups differed.

- **FY2026 matched exactly** (contracts and assistance: same transactions,
  same obligations), and so did nearly all FY2008–FY2018.
- **DoD re-keyed contract transactions, and the refresh kept both copies.**
  The last segment of `contract_transaction_unique_key` (the transaction
  number) changed for thousands of DoD rows between the 2026-09 and 2026-12
  data (e.g. `..._W15QKN18D0040_16` became `..._W15QKN18D0040_0`). The refresh
  dropped a 2026-09 row only on an exact key match: 3,332 duplicates, about
  500 extra DoD contract rows per year in FY2019–FY2025 and +$1.1B in each of
  FY2024 and FY2025.
- **79 contract rows dated FY1999–FY2007** came in through the change download,
  which is not limited to FY2008+ like the archives.

**Fix (refresh.R):** contracts are now matched on the key without its last
segment, and change rows dated before 2007-10-01 are dropped. Checked: every
key group matched this way has at least as many change rows as 2026-09 rows,
and all 3,332 extra rows dropped are DoD.

**Round 2 (after the fix):** 654 groups differ; the DoD contract gap is gone
(contract obligations differ by $3.3M in all, was $79M). Row-level detail
(2.19 million transactions in the groups that differ):

| Status | Transactions | Obligations, fresh minus refresh |
|---|---|---|
| identical | 2,188,910 | 0 |
| fresh only | 1,292 (1,290 assistance) | +$302.8M |
| both, modified date differs | 799 (468 contract, 331 assistance) | 0 |
| refresh only | 23 (19 contract) | -$3.0M |
| both, amount differs | 9 | -$16.1M |

- **The remaining gap is assistance updates the change download misses.** All
  1,290 fresh-only assistance rows were last modified 2026-09-24 to
  2026-12-01, inside the change window: 676 VA (mostly CFDA 64.024, action date
  2024-10-01, modified 2026-10-30), 523 USDA (modified 2026-10-16), and a few
  at DoD, HUD, Justice and others. The bulk download returned only 38
  assistance rows for Oct 1 – Dec 6, but the 2026-12-06 archives have these
  rows. The 331 assistance rows with differing modified dates are the same
  miss. This is the source of the disruption difference (quiet terminations
  5,596 refresh vs 5,910 fresh; VA disrupted 921 vs 1,237): the fresh build is
  right.
- **Refresh-only rows** (19 DoD and other contracts, 4 assistance) are probably
  rows deleted at USAspending since 2026-09; the change download does not
  report deletions.
- **Contract modified dates:** 468 contract rows (201 SBA) have the same values
  but different last_modified_date; for SBA the change download's date
  (2026-12) is newer than the archive's (2026-06). Harmless.
- Headline counts (refresh / fresh): fy_transactions 10,759,230 / 10,760,499;
  fy_panel 6,867,648 / 6,868,735; fy_awards 5,176,559 / 5,176,669;
  disruption_active_2025 162,450 / 162,699, disrupted 24,224 / 24,532.
- Note on the detail round: both machines must export against the same
  `mismatched_cells.csv`. Exporting against a newer, smaller list makes the
  groups that were fixed look "fresh only" (9,372 spurious org-year
  differences here, 775 real).

**Conclusion so far:** the per-agency archives are reliable on both machines.
The API change download is reliable for contracts (with the key fix) but
misses assistance modifications, so the refresh cannot rely on it for
assistance in older fiscal years.

Detail exports (`--detail`) run to hundreds of MB, so they are not committed
(`detail/` is in `.gitignore`); share them through the Dropbox copy of the
repo instead.

Fingerprints committed so far (`pipeline/fingerprints/`):

- `fresh_2026-12-06`: the fresh build above, fingerprinted 2026-12-17.
- `refresh_2026-12-06`: the laptop refresh above, fingerprinted 2026-12-17.
