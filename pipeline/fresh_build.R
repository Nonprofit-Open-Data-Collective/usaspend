## Fresh build of the full nonprofit database on another machine, from the
## newest USAspending annual archives (FY2008 to the current fiscal year). Since
## 2026-12 these come as one file per awarding agency (112 agencies), so the
## listing alone is about 4,500 requests (about an hour; cached and resumable).
##
## This is the reference for the laptop's refresh (refresh.R): same crosswalk,
## same BMF, same stage scripts, every year re-pulled. Run both against the
## same monthly snapshot, then compare them with compare_builds.R.
##
##   Rscript pipeline/fresh_build.R
##
## Output: <USASPEND_ROOT>/NONPROFIT_fresh (override with USASPEND_OUT).
## Needs: the usaspend package installed from this repo, the build kit copied
## from the laptop (USASPEND_KIT), ~450 GB free disk (about 50 GB of zips plus
## about 375 GB unpacked), ~64 GB RAM. Timing on the laptop in 2026-09: about
## 4 h of downloads, 15 min of filtering per 100 GB, 42 min harmonizing,
## 20 min imputing, 35 min of disruption flags.
##
## Resumable: rerun the same command after an interruption. Downloads, filtered
## parquets and finished stages are all kept.
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1])), "config.R"))
suppressPackageStartupMessages(library(usaspend))
here <- pipeline_dir()
od <- guard_out(norm(Sys.getenv("USASPEND_OUT", file.path(root, "NONPROFIT_fresh"))))
st <- file.path(od, "state"); dir.create(st, recursive = TRUE, showWarnings = FALSE)
stopifnot("build kit missing: copy it from the laptop and set USASPEND_KIT" = file.exists(xw_path) && file.exists(bmf_path))
dir.create(arch, recursive = TRUE, showWarnings = FALSE)
options(usaspend.cache_dir = root, timeout = 7200)
stamp("fresh build -> ", od, "   archives -> ", arch)
cat(readLines(file.path(kit, "KIT_INFO.txt")), sep = "\n")

free_gb <- if (.Platform$OS.type != "windows") NA else tryCatch(as.numeric(system2("powershell",
  c("-NoProfile", "-Command", sprintf("(Get-PSDrive %s).Free", substr(root, 1, 1))), stdout = TRUE)) / 1e9,
  error = function(e) NA)
stamp("free disk at ", root, ": ", round(free_gb), " GB")
if (!is.na(free_gb) && free_gb < 450) warning("Less than 450 GB free; the unpacked archives may not fit.")

fys <- 2008:current_fy()
man <- get_manifest(fys, file.path(st, "manifest.rds"))
snap <- max(man$snapshot)
write_build_info(od, list(mode = "fresh", snapshot = format(snap), archives = man$file_name,
                          started = format(Sys.time()), host = Sys.info()[["nodename"]]))
man <- download_archives(man)

run_stage(file.path(here, "stages", "20_archive_filter.R"), od,
          env = c(USASPEND_ARCHIVES = paste(basename(man$csv_dir), collapse = ";")))
for (s in c("21_harmonize_panel.R", "22_org_size.R", "23_impute_disruption.R", "25_report_tables.R"))
  run_stage(file.path(here, "stages", s), od)
write_build_info(od, list(finished = format(Sys.time())))
stamp("FRESH BUILD COMPLETE: ", od)
