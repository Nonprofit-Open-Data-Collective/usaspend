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

### Laptop refresh (laptop, 2026-12-16)
- Script: `Rscript pipeline/refresh.R` with `R_LIBS=Documents/USASPEND/rlib_pipeline`
- Package commit: _fill in_
- Archive snapshot: 2026-12-06, per-agency, FY2026–FY2027 (224 files per FY)
- Change window: _fill in_
- Coverage check: _fill in_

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
- **2026-12-16: no new assistance data since early October 2026.** The bulk
  download finds no assistance actions with an action_date after early October,
  and assistance last-modified counts drop to zero (rows per week):

  | Week | Assistance | Contracts |
  |---|---|---|
  | Sep 3–6 | 52k | 98k |
  | Oct 6–13 | 10 | 66k |
  | Nov 3–10 | 0 | 81k |
  | Dec 7–15 | 0 | 90k |

  Grant totals for FY2027 will be close to zero in any build until
  USAspending catches up.

## Comparisons

_Results from `compare_fingerprints.R` or `compare_builds.R` (paste the
headline numbers and link the `COMPARE.md` they came from)._

Fingerprints committed so far (`pipeline/fingerprints/`):

- `fresh_2026-12-06`: the fresh build above, fingerprinted 2026-12-17.
