## Build kit: the two non-USAspending inputs, frozen so that the refresh on the
## laptop and the fresh build elsewhere use byte-identical inputs.
##
##   crosswalk_full.csv  UEI -> EIN crosswalk (141,420 UEIs, 23 MB)
##   bmf_subset.csv      the unified BMF (npmatch, 2026-08-20) cut to the
##                       crosswalk EINs and the columns stage 22 reads (a few MB
##                       instead of 3.6 GB)
##
## Run once on the laptop, then copy the kit folder to the other machine and
## point USASPEND_KIT at it.
##
##   Rscript pipeline/make_build_kit.R [kit_dir]
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1])), "config.R"))

args <- commandArgs(trailingOnly = TRUE)
out <- norm(if (length(args)) args[1] else kit)
dir.create(out, recursive = TRUE, showWarnings = FALSE)

src_xw  <- file.path(root, "crosswalk_full.csv")
src_bmf <- Sys.getenv("USASPEND_BMF_FULL",
  "C:/Users/jdlec/Dropbox/00 - URBAN/00-GITHUB/npmatch/data-raw/bmf_unified_geocoded_2026-08-20.csv")
stopifnot(file.exists(src_xw), file.exists(src_bmf))

invisible(file.copy(src_xw, file.path(out, "crosswalk_full.csv"), overwrite = TRUE, copy.date = TRUE))
xw <- fread(src_xw, colClasses = "character")
eins <- unique(xw$ein)

con <- dbConnect(duckdb::duckdb())
invisible(dbExecute(con, "SET memory_limit='16GB'"))
dbWriteTable(con, "keep", data.frame(ein = eins))
dbExecute(con, sprintf("COPY (
  SELECT ein, org_name_display, org_addr_state, nteev2, subsection_code, foundation_code,
         revenue_amount, asset_amount, bmf_vintage_ym, last_year_in_bmf
  FROM read_csv('%s', header=true, all_varchar=true)
  WHERE ein IN (SELECT ein FROM keep)) TO '%s' (HEADER, DELIMITER ',')",
  fs(src_bmf), fs(file.path(out, "bmf_subset.csv"))))
dbDisconnect(con, shutdown = TRUE)

md5 <- tools::md5sum(file.path(out, c("crosswalk_full.csv", "bmf_subset.csv")))
writeLines(c(sprintf("built %s from %s", format(Sys.time()), basename(src_bmf)),
             sprintf("%s  %s  %.1f MB", unname(md5), basename(names(md5)), file.size(names(md5)) / 1e6)),
           file.path(out, "KIT_INFO.txt"))
cat(readLines(file.path(out, "KIT_INFO.txt")), sep = "\n")
cat("Copy", out, "to the other machine and set USASPEND_KIT to its path there.\n")
