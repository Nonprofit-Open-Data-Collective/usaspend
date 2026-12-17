# Nonprofit database pipeline: refresh and fresh build

Two ways to bring the nonprofit database up to date, plus a check that they
agree:

| Script | Where it runs | What it does |
|---|---|---|
| `make_build_kit.R` | laptop, once | Freezes the two inputs that don't come from USAspending: the UEI→EIN crosswalk and the BMF subset. |
| `refresh.R` | laptop | Updates the 2026-09 build. Re-pulls the archives for FY2026 onward, and applies the API change download to older years. |
| `fresh_build.R` | other machine | Rebuilds everything from the newest archives, FY2008 to now. |
| `fingerprint_build.R` | each machine | Writes small summary and checksum CSVs of one build for git. |
| `compare_fingerprints.R` | either | Compares two fingerprints, so neither database has to be copied. |
| `compare_builds.R` | laptop | Compares the two databases directly, once one has been copied over. |

`stages/` holds copies of stages 20–23 and 25 from
`Documents/USASPEND/scripts`. The only change is that their paths come from
`config.R`. File C outlays (stages 24, 26, 27) and the report visuals (29, 30)
are not part of these runs: they call the API for hours and don't affect the
comparison.

Neither driver writes to `NONPROFIT/`. `config.R` refuses any output folder
that resolves to it.

## 1. Laptop: build the kit

```powershell
Rscript pipeline/make_build_kit.R
```

This writes `Documents/USASPEND/build_kit/`, about 35 MB: `crosswalk_full.csv`,
`bmf_subset.csv` and `KIT_INFO.txt` with MD5 checksums. Copy this folder to the
other machine.

## 2. Other machine: fresh build

Requirements:

- R 4.4 with data.table, DBI, duckdb, httr2 and jsonlite
- This package, installed from a clone of the repo (on the laptop it is
  installed in `Documents/USASPEND/rlib_pipeline`, so set
  `R_LIBS` to that path when running there): `R CMD INSTALL .`. The repo
  is private, so clone it with your GitHub login.
- About 450 GB free under `USASPEND_ROOT` (about 50 GB of zips plus about 375 GB
  unpacked) and about 64 GB RAM. If the machine has less RAM, set
  `USASPEND_DUCK_MEM` below 36GB.

```powershell
$env:USASPEND_ROOT = "D:\USASPEND"          # anywhere with room
$env:USASPEND_KIT  = "D:\USASPEND\build_kit"
Rscript pipeline/fresh_build.R
```

The output goes to `<root>/NONPROFIT_fresh/`, with logs in `logs/` and a
`BUILD_INFO.json` that records the archive snapshot date. Expect most of a day,
mostly downloading and scanning. If the run is interrupted, rerun the same
command: finished downloads, parquets and stages are kept.

## 3. Laptop: refresh

```powershell
Rscript pipeline/refresh.R
```

The output goes to `Documents/USASPEND/NONPROFIT_refresh/`. The script runs
these steps:

1. Downloads the newest full archives for FY2026 onward (one per agency) into
   `ARCHIVE/`, next to the 2026-09 files.
2. Downloads every assistance and contract transaction whose
   `last_modified_date` falls between the 2026-09 data (minus 3 days of
   overlap) and the new snapshot, in monthly jobs, into `DELTA/`.
3. Copies the 2026-09 filtered rows for FY2008–FY2025, minus every transaction
   that appears in that change download (whatever its recipient), then adds
   back the changed rows for crosswalk UEIs. This way corrections, deletions
   and recipient changes all come through.
4. Filters the new archives (stage 20). Then it checks that the per-agency
   FY2026 files contain at least 95% of the transactions in the 2026-09
   all-agency FY2026 file, and stops if they don't. Finally it rebuilds stages
   21–23 and 25.

Extra disk: about 30 GB for the new archives, about 35 GB for the new build,
plus the change download.

## 4. Compare

Record each build and comparison in [BUILD_NOTES.md](BUILD_NOTES.md).

### Without copying the database: fingerprints

Each machine writes a fingerprint of its own build, about 400 KB of CSVs, and
commits it under `pipeline/fingerprints/<mode>_<snapshot>/`:

```powershell
# other machine (already done for fresh_2026-12-06)
Rscript pipeline/fingerprint_build.R D:\USASPEND\NONPROFIT_fresh
# laptop, after the refresh
Rscript pipeline/fingerprint_build.R $HOME\Documents\USASPEND\NONPROFIT_refresh
```

After pulling both, compare them on either machine:

```powershell
Rscript pipeline/compare_fingerprints.R refresh_2026-12-06 fresh_2026-12-06
```

`pipeline/fingerprints/compare_<A>_vs_<B>/COMPARE.md` reports the row counts,
the newest action and last-modified dates by award family, obligations by
fiscal year and award group, and disruption cohort counts. It also checks
every fiscal year × award group × agency group of transactions, every
organization bucket × year of `fy_panel`, every award group × agency of
`fy_awards` and every agency of the disruption cohort with a checksum that
changes if any row is added, missing or different. Groups whose checksums
differ are listed in `mismatched_cells.csv`. To see the rows behind them, run
this on both machines, commit the `detail/` folders, and rerun the comparison:

```powershell
Rscript pipeline/fingerprint_build.R <build_dir> --detail pipeline/fingerprints/compare_<A>_vs_<B>/mismatched_cells.csv
```

Matching newest dates alone prove little: both builds read the same snapshot,
so they can share the newest grant date and still differ in content. The
checksums are the real test.

### Copying the database

Alternatively, copy `usaspend_nonprofit.duckdb` and `BUILD_INFO.json` (about
5 GB) from the other machine's `NONPROFIT_fresh/` to the laptop, then:

```powershell
Rscript pipeline/compare_builds.R $HOME\Documents\USASPEND\NONPROFIT_refresh D:\copied\NONPROFIT_fresh
```

`NONPROFIT_refresh/compare/COMPARE.md` and CSVs report:

- row counts per table
- obligations by fiscal year
- transaction keys found in only one build, or with different amounts
- the largest organization × year differences
- disruption cohort counts

**Run both builds against the same monthly snapshot.** USAspending replaces the
archives each month, so check that `snapshot` matches in the two
`BUILD_INFO.json` files. If the snapshots differ, some differences are just
USAspending changes between the two dates.

## Measured behaviour the scripts depend on (2026-12-16)

- **The all-agency annual archives are gone.** `list_monthly_files` with
  `agency = "all"` answers `[]` for every year, and
  `FY2026_All_*_Full_20261206.zip` returns 403. The per-agency files list and
  download normally (for example `FY2026_012_Assistance_Full_20261206.zip`). So
  `config.R` lists the 112 award agencies one by one and downloads each
  agency's file.

- `bulk_download/awards` with `date_type = "last_modified_date"` works without
  an agency filter. Its CSVs carry every column the package maps. The date range
  is **end-exclusive**: a range of 09-10 to 09-10 returns 0 rows, while 09-10 to
  09-11 returns that day's rows.
- **Assistance data stops in early October 2026.** Rows changed per week:

  | Week | Contracts | Assistance |
  |---|---|---|
  | Sep 3–6 | 98k | 52k |
  | Oct 6–13 | 66k | 10 |
  | Nov 3–10 | 81k | 0 |
  | Dec 7–15 | 90k | 0 |

  Searching by `action_date` finds no assistance actions after early October
  either, so USAspending has loaded no new assistance data since then. The
  filter itself works. Until USAspending catches up, a refresh adds contract
  changes but almost no grant changes. Check this again before running.
- `list_monthly_files` also returns `[]` while the host is rate-limiting. An
  empty answer for an agency is accepted only if a USDA probe still lists files
  straight afterwards. Otherwise `get_manifest()` waits in 10-minute steps, for
  up to 7 hours.
