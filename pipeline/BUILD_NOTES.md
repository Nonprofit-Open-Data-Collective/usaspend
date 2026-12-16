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

### Fresh build (other machine, started 2026-12-16)
- _fill in from the template_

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

_Results from `compare_builds.R` (paste the headline numbers and link the
`COMPARE.md` they came from)._
