## Copied 2026-12-16 from Documents/USASPEND/scripts; paths now come from ../config.R.
## Stage 22: organization size from the IRS Business Master File (npmatch's
## unified BMF, 2026-08-20). Size = BMF revenue_amount (latest vintage):
##   small  < $1M   |   medium $1M - < $10M   |   large >= $10M
## EINs absent from the BMF, or with no revenue on file, are "unknown".
suppressPackageStartupMessages({ library(DBI); library(data.table) })
.f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1]
source(file.path(dirname(normalizePath(.f)), "..", "config.R")); guard_out()

bmf <- fs(bmf_path)   # crosswalk-EIN subset of the unified BMF 2026-08-20 (make_build_kit.R)

xw <- fread(xw_path, colClasses = "character")
eins <- unique(xw$ein)
con <- dbConnect(duckdb::duckdb())
dbExecute(con, "SET memory_limit='16GB'")
dbWriteTable(con, "keep", data.frame(ein = eins))
b <- as.data.table(dbGetQuery(con, sprintf("
  SELECT ein, org_name_display, org_addr_state, nteev2, subsection_code, foundation_code,
         TRY_CAST(revenue_amount AS DOUBLE) AS revenue_amount,
         TRY_CAST(asset_amount AS DOUBLE)   AS asset_amount,
         bmf_vintage_ym, last_year_in_bmf
  FROM read_csv('%s', header=true, all_varchar=true)
  WHERE ein IN (SELECT ein FROM keep)", bmf)))
dbDisconnect(con, shutdown = TRUE)
cat("BMF rows for crosswalk EINs:", nrow(b), " distinct EINs:", uniqueN(b$ein), "of", length(eins), "\n")
## one row per EIN: latest vintage
setorder(b, ein, -bmf_vintage_ym)
b <- b[, .SD[1], by = ein]
org <- merge(data.table(ein = eins), b, by = "ein", all.x = TRUE)
org[, size := fcase(is.na(revenue_amount) | revenue_amount <= 0, "unknown",
                    revenue_amount < 1e6, "small",
                    revenue_amount < 1e7, "medium",
                    default = "large")]
print(org[, .N, by = size][order(size)])
saveRDS(org, file.path(od, "org_size.rds"))
cat("ORG SIZE COMPLETE\n")
