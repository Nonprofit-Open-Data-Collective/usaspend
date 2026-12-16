# Disk cleanup at project wrap-up

Written 2026-12-16. **Do not delete anything listed here until the project
wraps up.** The files are still useful while the analysis is active: they let
a stage be rerun without starting again from the raw archives. Delete them only
when nothing will be rerun.

All paths are under `C:/Users/jdlec/Documents/USASPEND/`. Sizes were measured
on 2026-12-16.

## 1. Temporary files: delete at wrap-up

| Path | Size | What it is |
|---|---|---|
| `NONPROFIT/duck_tmp/` | 8.3 GB | DuckDB spill files from stage 20 (`SET temp_directory`), last written 2026-09-18. They were left behind when that run's connection was not closed cleanly. Nothing reads them. Make sure no R or DuckDB process is running before you delete them. |

## 2. Large intermediates that can be rebuilt: delete at wrap-up

These are R objects built from `NONPROFIT/raw_parquet/` and the DuckDB file.
Each one can be rebuilt from the stage script shown.

| Path | Size | Built by | Notes |
|---|---|---|---|
| `NONPROFIT/panel_fiscal.rds` | 15.4 GB | `scripts/21_harmonize_panel.R` (about 42 min) | Fiscal-year panel. Stages 23 and 25 read it. |
| `NONPROFIT/extract_nonprofit.rds` | 10.1 GB | `scripts/21_harmonize_panel.R` | The harmonized transactions extract. Same rows as `raw_parquet/`, after harmonizing. |
| `NONPROFIT/imputed_outlays.rds` | 2.1 GB | `scripts/23_impute_disruption.R` (about 20 min) | Imputed outlays. Stages 25 and 28 read it. |

Total for sections 1 and 2: about 36 GB.

**Other work uses these files.** As of 2026-12-16, a separate data-extract
session working from `ncn-embed/DEV-NOTE.md` reads `panel_fiscal.rds`,
`imputed_outlays.rds` and other `NONPROFIT/` files. That work only reads them;
it does not change them. Check that it is finished before deleting anything
here.

All three files were saved with `compress = FALSE`. If you need space before
wrap-up, saving them again compressed would shrink them a lot without deleting
anything. The cost is slower loading.

## 3. Keep: the database itself

| Path | Size | Why keep it |
|---|---|---|
| `NONPROFIT/usaspend_nonprofit.duckdb` | 4.4 GB | The deliverable database. |
| `NONPROFIT/raw_parquet/` | 2.3 GB | All columns for 9.7M filtered rows. Harmonizing can be rerun from these files without scanning the 372 GB of archives again. |
| Small `.rds` files, `filec/`, `filec_control/`, `report/` | < 0.3 GB | Disruption flags, File C payments and report inputs. They are small, and the File C API pulls are slow to repeat. |

## 4. Decide at wrap-up: the raw annual archives

| Path | Size | Notes |
|---|---|---|
| `ARCHIVE/FY*_Full_20260906/` (unpacked CSVs) | 327 GB | Can be unpacked again from the zips below. This is the largest single saving. |
| `ARCHIVE/*.zip` | 44.7 GB | The 2026-09-06 USAspending snapshot. USAspending replaces these files each month, so this exact snapshot **cannot be downloaded again**. Keep the zips (or move them to cold storage) if results must be reproducible. |

## 5. Created by the refresh pipeline (`pipeline/`, 2026-12)

| Path | Notes |
|---|---|
| `DELTA/` | The change downloads used by `refresh.R`. Delete them once the refresh is checked against the fresh build. |
| `NONPROFIT_refresh/duck_tmp/`, `NONPROFIT_fresh/duck_tmp/` | Stage 20 removes these after a successful run. If one is still there, the run failed and the folder can be deleted. |
| `NONPROFIT_refresh/*.rds` | The same rebuildable intermediates as in section 2. |
| `ARCHIVE/FY2026*`, `ARCHIVE/FY2027*` (new snapshot) | Same reasoning as section 4. |
| `build_kit/` | Keep: these are the frozen inputs of both builds (35 MB). |

## How to delete (at wrap-up only)

```powershell
$u = Join-Path $env:USERPROFILE "Documents\USASPEND"
Remove-Item -Recurse "$u\NONPROFIT\duck_tmp"
Remove-Item "$u\NONPROFIT\panel_fiscal.rds", "$u\NONPROFIT\extract_nonprofit.rds", "$u\NONPROFIT\imputed_outlays.rds"
```
