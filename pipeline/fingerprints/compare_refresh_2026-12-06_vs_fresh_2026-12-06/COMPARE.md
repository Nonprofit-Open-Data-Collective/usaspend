# Fingerprint comparison: refresh_2026-12-06 (A) vs fresh_2026-12-06 (B), 2026-12-17

- A: `refresh_2026-12-06`: snapshot 2026-12-06, changes 2026-09-01 to 2026-12-06, finished 2026-12-17 23:00:32
- B: `fresh_2026-12-06`: snapshot 2026-12-06, finished 2026-12-17 04:02:28
## Table row counts

`table_counts.csv`

| table_name | n_rows_A | n_rows_B | diff | pct |
|---|---|---|---|---|
| audit_fy | 10 | 10 | 0 | 0 |
| award_spine | 5,176,559 | 5,176,669 | 110 | 0.002 |
| crosswalk | 141,420 | 141,420 | 0 | 0 |
| disruption_active_2023 | 166,052 | 166,049 | -3 | -0.002 |
| disruption_active_2025 | 162,450 | 162,699 | 249 | 0.153 |
| fy_awards | 5,176,559 | 5,176,669 | 110 | 0.002 |
| fy_org_map | 141,420 | 141,420 | 0 | 0 |
| fy_panel | 6,867,648 | 6,868,735 | 1,087 | 0.016 |
| fy_transactions | 10,759,230 | 10,760,499 | 1,269 | 0.012 |
| imputed_outlays | 23,418,148 | 23,419,085 | 937 | 0.004 |
| org_fy_obligation_imputed | 825,041 | 825,131 | 90 | 0.011 |
| org_size | 138,299 | 138,299 | 0 | 0 |
| reconcile_fy | 5,176,559 | 5,176,669 | 110 | 0.002 |

## How recent the data is, by award family

`recency.csv`

| award_family | n_A | min_action_date_A | max_action_date_A | max_last_modified_A | n_B | min_action_date_B | max_action_date_B | max_last_modified_B |
|---|---|---|---|---|---|---|---|---|
| contract | 4,532,229 | 2007-10-01 | 2026-09-30 | 2026-12-06 | 4,532,212 | 2007-10-01 | 2026-09-30 | 2026-11-30 |
| direct_payment | 2,166,495 | 2007-10-01 | 2026-09-24 | 2026-09-30 | 2,166,495 | 2007-10-01 | 2026-09-24 | 2026-09-30 |
| grant | 3,129,486 | 2007-10-01 | 2026-09-29 | 2026-10-09 | 3,129,163 | 2007-10-01 | 2026-09-29 | 2026-10-09 |
| idv | 118,775 | 2007-10-01 | 2026-09-30 | 2026-12-03 | 118,775 | 2007-10-01 | 2026-09-30 | 2026-11-30 |
| loan | 606,469 | 2007-10-01 | 2026-09-18 | 2026-09-30 | 606,469 | 2007-10-01 | 2026-09-18 | 2026-09-30 |
| other | 48,436 | 2007-11-15 | 2026-09-26 | 2026-09-30 | 48,415 | 2007-11-15 | 2026-09-26 | 2026-09-30 |
| unknown | 157,340 | 2007-10-01 | 2026-09-30 | 2026-12-01 | 158,970 | 2007-10-01 | 2026-09-30 | 2026-12-01 |

## Transactions and obligations by fiscal year and award group

`by_fiscal_year.csv`

| fy | award_group | n_A | n_B | obl_A | obl_B | agencies | agencies_differ | obl_diff | obl_diff_pct |
|---|---|---|---|---|---|---|---|---|---|
| 2008 | assistance | 236,059 | 236,059 | 26,906,737,740 | 26,906,737,740 | 28 | 0 | 0 | 0 |
| 2008 | contract | 195,424 | 195,424 | 17,258,033,485 | 17,258,033,485 | 54 | 1 | 0 | 0 |
| 2009 | assistance | 390,491 | 390,491 | 54,828,823,516 | 54,828,823,516 | 30 | 0 | 0 | 0 |
| 2009 | contract | 187,410 | 187,410 | 20,125,158,385 | 20,125,158,385 | 54 | 1 | 0 | 0 |
| 2010 | assistance | 451,033 | 451,033 | 61,541,241,527 | 61,541,241,527 | 31 | 0 | 0 | 0 |
| 2010 | contract | 171,651 | 171,651 | 20,107,364,877 | 20,107,364,877 | 60 | 1 | 0 | 0 |
| 2011 | assistance | 469,501 | 469,501 | 56,674,283,227 | 56,674,283,227 | 34 | 0 | 0 | 0 |
| 2011 | contract | 152,758 | 152,758 | 19,837,581,635 | 19,837,581,635 | 56 | 2 | 0 | 0 |
| 2012 | assistance | 240,469 | 240,469 | 53,913,350,390 | 53,913,350,390 | 35 | 0 | 0 | 0 |
| 2012 | contract | 150,893 | 150,893 | 19,536,486,976 | 19,536,486,976 | 59 | 2 | 0 | 0 |
| 2013 | assistance | 269,947 | 269,947 | 54,060,402,698 | 54,060,402,698 | 35 | 0 | 0 | 0 |
| 2013 | contract | 67,602 | 67,602 | 19,484,040,608 | 19,484,040,608 | 56 | 1 | 0 | 0 |
| 2014 | assistance | 266,117 | 266,117 | 57,734,820,878 | 57,734,820,878 | 37 | 0 | 0 | 0 |
| 2014 | contract | 65,276 | 65,276 | 20,078,488,645 | 20,078,488,645 | 60 | 3 | 0 | 0 |
| 2015 | assistance | 265,659 | 265,659 | 59,932,763,613 | 59,932,763,613 | 36 | 0 | 0 | 0 |
| 2015 | contract | 114,723 | 114,723 | 20,454,446,730 | 20,454,446,730 | 57 | 3 | 0 | 0 |
| 2016 | assistance | 274,731 | 274,731 | 62,700,021,734 | 62,700,021,734 | 35 | 0 | 0 | 0 |
| 2016 | contract | 108,270 | 108,270 | 21,047,780,109 | 21,047,780,109 | 54 | 3 | 0 | 0 |
| 2017 | assistance | 235,227 | 235,227 | 60,322,607,819 | 60,322,607,819 | 34 | 0 | 0 | 0 |
| 2017 | contract | 112,166 | 112,166 | 21,932,016,304 | 21,932,016,304 | 58 | 3 | 0 | 0 |
| 2018 | assistance | 214,325 | 214,325 | 63,954,130,415 | 63,954,130,415 | 35 | 0 | 0 | 0 |
| 2018 | contract | 124,356 | 124,356 | 23,218,026,446 | 23,218,026,446 | 56 | 5 | 0 | 0 |
| 2019 | assistance | 217,127 | 217,127 | 68,382,956,486 | 68,380,956,486 | 38 | 1 | -2,000,000 | -0.0029 |
| 2019 | contract | 413,404 | 413,404 | 23,998,987,068 | 23,998,987,068 | 57 | 5 | 0 | 0 |
| 2020 | assistance | 267,034 | 267,045 | 89,710,412,147 | 89,713,110,301 | 38 | 3 | 2,698,154 | 0.003 |
| 2020 | contract | 399,081 | 399,080 | 26,040,862,033 | 26,039,123,396 | 55 | 6 | -1,738,637 | -0.0067 |
| 2021 | assistance | 270,369 | 270,398 | 117,092,179,246 | 117,102,557,107 | 36 | 5 | 10,377,861 | 0.0089 |
| 2021 | contract | 302,836 | 302,833 | 27,073,864,767 | 27,073,729,007 | 57 | 6 | -135,760 | -0.0005 |
| 2022 | assistance | 355,476 | 355,558 | 98,142,416,096 | 98,155,262,539 | 39 | 3 | 12,846,443 | 0.0131 |
| 2022 | contract | 393,532 | 393,529 | 29,883,003,933 | 29,882,860,859 | 55 | 7 | -143,074 | -0.0005 |
| 2023 | assistance | 427,939 | 428,048 | 110,905,588,642 | 110,928,866,241 | 38 | 6 | 23,277,599 | 0.021 |
| 2023 | contract | 442,226 | 442,224 | 32,393,455,648 | 32,393,303,534 | 57 | 6 | -152,114 | -0.0005 |
| 2024 | assistance | 446,167 | 446,676 | 132,830,986,080 | 132,845,460,694 | 40 | 9 | 14,474,614 | 0.0109 |
| 2024 | contract | 445,821 | 445,819 | 32,654,000,274 | 32,653,925,003 | 59 | 7 | -75,271 | -0.0002 |
| 2025 | assistance | 418,980 | 419,526 | 100,601,188,227 | 100,825,356,507 | 36 | 9 | 224,168,280 | 0.2223 |
| 2025 | contract | 404,681 | 404,675 | 27,308,124,323 | 27,308,294,610 | 58 | 7 | 170,287 | 0.0006 |
| 2026 | assistance | 391,575 | 391,575 | 94,862,003,684 | 94,862,003,684 | 37 | 0 | 0 | 0 |
| 2026 | contract | 398,894 | 398,894 | 28,141,137,179 | 28,141,137,179 | 56 | 0 | 0 | 0 |

Fiscal year x award group x agency groups, by status (a checksum match means the groups hold the same rows):

`transaction_status.csv`

| status | groups | transactions_A | transactions_B |
|---|---|---|---|
| identical | 1,645 | 8,569,489 | 8,569,489 |
| same transactions, values differ | 65 | 1,379,600 | 1,379,600 |
| different transactions | 40 | 810,141 | 811,410 |


`transaction_groups_differ.csv` (first 40 of 105 rows)

| fy | award_group | agency | status | n_A | n_B | n_diff | obl_diff |
|---|---|---|---|---|---|---|---|
| 2025 | assistance | 036 | different transactions | 1,346 | 1,678 | 332 | 189,878,360 |
| 2025 | assistance | 012 | different transactions | 8,338 | 8,533 | 195 | 29,050,101 |
| 2024 | assistance | 012 | different transactions | 10,983 | 11,122 | 139 | 17,476,581 |
| 2024 | assistance | 036 | different transactions | 1,414 | 1,758 | 344 | -15,895,338 |
| 2024 | assistance | 086 | different transactions | 40,894 | 40,909 | 15 | 13,848,837 |
| 2022 | assistance | 012 | different transactions | 11,282 | 11,361 | 79 | 12,846,443 |
| 2023 | assistance | 012 | different transactions | 11,350 | 11,441 | 91 | 9,226,923 |
| 2023 | assistance | 086 | different transactions | 43,599 | 43,607 | 8 | 8,395,000 |
| 2021 | assistance | 097 | different transactions | 8,960 | 8,965 | 5 | 7,795,998 |
| 2023 | assistance | 097 | different transactions | 9,760 | 9,769 | 9 | 5,655,676 |
| 2025 | assistance | 091 | different transactions | 155,171 | 155,173 | 2 | 4,576,246 |
| 2021 | assistance | 012 | different transactions | 9,503 | 9,524 | 21 | 2,482,465 |
| 2019 | assistance | 019 | different transactions | 1,881 | 1,881 | 0 | -2,000,000 |
| 2020 | assistance | 019 | different transactions | 2,608 | 2,609 | 1 | 2,000,000 |
| 2020 | contract | 013 | different transactions | 836 | 835 | -1 | -1,738,637 |
| 2024 | assistance | 097 | different transactions | 10,255 | 10,258 | 3 | -1,095,014 |
| 2025 | assistance | 097 | different transactions | 9,787 | 9,792 | 5 | 1,070,195 |
| 2020 | assistance | 012 | different transactions | 8,673 | 8,683 | 10 | 698,154 |
| 2025 | assistance | 069 | different transactions | 536 | 536 | 0 | -300,000 |
| 2025 | contract | 097 | different transactions | 58,079 | 58,074 | -5 | 200,287 |
| 2023 | contract | 097 | different transactions | 62,911 | 62,909 | -2 | -152,114 |
| 2024 | contract | 097 | different transactions | 62,693 | 62,692 | -1 | -148,375 |
| 2022 | contract | 097 | different transactions | 59,836 | 59,833 | -3 | -143,074 |
| 2024 | assistance | 089 | different transactions | 3,992 | 3,993 | 1 | 139,548 |
| 2021 | contract | 097 | different transactions | 58,507 | 58,506 | -1 | -135,760 |
| 2021 | assistance | 086 | different transactions | 33,571 | 33,572 | 1 | 106,450 |
| 2025 | assistance | 019 | different transactions | 3,276 | 3,277 | 1 | -106,048 |
| 2024 | contract | 080 | different transactions | 2,830 | 2,829 | -1 | 73,104 |
| 2025 | contract | 3300 | different transactions | 69 | 68 | -1 | -30,000 |
| 2021 | assistance | 015 | different transactions | 1,866 | 1,868 | 2 | -7,052 |
| 2025 | assistance | 015 | different transactions | 2,408 | 2,409 | 1 | -574 |
| 2008 | contract | 080 | same transactions, values differ | 3,198 | 3,198 | 0 | 0 |
| 2009 | contract | 080 | same transactions, values differ | 3,230 | 3,230 | 0 | 0 |
| 2010 | contract | 080 | same transactions, values differ | 3,282 | 3,282 | 0 | 0 |
| 2011 | contract | 075 | same transactions, values differ | 5,643 | 5,643 | 0 | 0 |
| 2011 | contract | 080 | same transactions, values differ | 4,001 | 4,001 | 0 | 0 |
| 2012 | contract | 075 | same transactions, values differ | 6,125 | 6,125 | 0 | 0 |
| 2012 | contract | 080 | same transactions, values differ | 4,618 | 4,618 | 0 | 0 |
| 2013 | contract | 080 | same transactions, values differ | 4,319 | 4,319 | 0 | 0 |
| 2014 | contract | 080 | same transactions, values differ | 3,528 | 3,528 | 0 | 0 |

## Organization x fiscal year net obligations (fy_panel, 256 organization buckets per year)

`org_years_by_year.csv`

| year | org_years_A | org_years_B | obl_net_A | obl_net_B | buckets_differ |
|---|---|---|---|---|---|
| 2008 | 14,482 | 14,482 | 44,164,771,227 | 44,164,771,227 | 0 |
| 2009 | 16,470 | 16,470 | 74,953,981,905 | 74,953,981,905 | 0 |
| 2010 | 18,522 | 18,522 | 81,648,606,405 | 81,648,606,405 | 0 |
| 2011 | 22,720 | 22,720 | 76,511,864,861 | 76,511,864,861 | 0 |
| 2012 | 22,549 | 22,549 | 73,449,837,361 | 73,449,837,361 | 0 |
| 2013 | 23,111 | 23,111 | 73,544,443,306 | 73,544,443,306 | 0 |
| 2014 | 23,857 | 23,857 | 77,813,309,528 | 77,813,309,528 | 0 |
| 2015 | 24,860 | 24,860 | 80,387,210,344 | 80,387,210,344 | 0 |
| 2016 | 24,800 | 24,800 | 83,747,801,842 | 83,747,801,842 | 0 |
| 2017 | 25,779 | 25,779 | 82,254,624,119 | 82,254,624,119 | 0 |
| 2018 | 25,264 | 25,264 | 87,172,156,859 | 87,172,156,859 | 0 |
| 2019 | 26,366 | 26,366 | 92,381,943,561 | 92,379,943,561 | 2 |
| 2020 | 29,956 | 29,957 | 115,751,274,177 | 115,752,233,694 | 12 |
| 2021 | 32,797 | 32,799 | 144,166,044,013 | 144,176,286,114 | 26 |
| 2022 | 35,383 | 35,385 | 128,025,420,038 | 128,038,123,406 | 35 |
| 2023 | 35,071 | 35,076 | 143,299,044,292 | 143,322,169,774 | 51 |
| 2024 | 35,388 | 35,413 | 165,484,986,362 | 165,499,385,710 | 194 |
| 2025 | 30,877 | 30,951 | 127,909,312,553 | 128,133,651,117 | 190 |
| 2026 | 30,723 | 30,723 | 123,003,140,862 | 123,003,140,862 | 0 |

## Awards (fy_awards) by award group

`awards_by_group.csv`

| award_group | awards_A | awards_B | obligated_A | obligated_B | agencies_differ |
|---|---|---|---|---|---|
| assistance | 1,267,662 | 1,267,775 | 1,500,922,263,849 | 1,501,012,904,585 | 23 |
| contract | 3,908,897 | 3,908,894 | 442,407,049,078 | 442,403,757,061 | 9 |

## Disruption cohort (awards active 2025-01-20)

`disruption_counts.csv`

| build | awards | disrupted | terminated | terminated_formal | terminated_quiet | reduced | stalled | transferred | missed_continuation |
|---|---|---|---|---|---|---|---|---|---|
| refresh_2026-12-06 | 162,450 | 24,224 | 7,504 | 1,908 | 5,596 | 6,039 | 10,681 | 1,499 | 10,848 |
| fresh_2026-12-06 | 162,699 | 24,532 | 7,817 | 1,907 | 5,910 | 6,037 | 10,678 | 1,498 | 10,846 |


`disruption_categories.csv`

| category | cohort | n_A | n_B | diff |
|---|---|---|---|---|
| terminated (quiet truncation) | 2,025 | 5,596 | 5,910 | 314 |
| none | 2,025 | 138,226 | 138,167 | -59 |
| stalled | 2,025 | 10,681 | 10,678 | -3 |
| reduced | 2,025 | 6,039 | 6,037 | -2 |
| terminated (formal) | 2,025 | 1,908 | 1,907 | -1 |

Agencies whose cohort rows differ: 7 of 24

`disruption_agencies_differ.csv`

| agency | n_A | n_B | disrupted_A | disrupted_B |
|---|---|---|---|---|
| VA | 1,699 | 2,031 | 921 | 1,237 |
| DoD | 10,867 | 10,795 | 1,694 | 1,688 |
| USDA | 8,322 | 8,317 | 613 | 611 |
| DOT | 988 | 987 | 195 | 195 |
| HHS | 64,974 | 64,973 | 11,513 | 11,513 |
| NASA | 4,113 | 4,110 | 928 | 928 |
| State | 1,846 | 1,845 | 834 | 834 |

## Mismatched groups
654 groups differ: awards 32, disruption_agencies 7, org_years 510, transactions 105.
They are listed in `mismatched_cells.csv`. For row-level detail, run on each machine:
    Rscript pipeline/fingerprint_build.R <build_dir> --detail C:/Users/jdlec/Dropbox/00 - URBAN/00-GITHUB/usaspend/pipeline/fingerprints/compare_refresh_2026-12-06_vs_fresh_2026-12-06/mismatched_cells.csv
## Row-level differences (from detail/)

`detail_transaction_status.csv`

| status | transactions | obl_diff |
|---|---|---|
| identical | 2,188,910 | 0 |
| B only | 1,292 | 302,831,961 |
| both, modified date differs | 799 | 0 |
| A only | 23 | -2,985,802 |
| both, amount differs | 9 | -16,077,778 |


`detail_transactions_differ.csv` (first 40 of 2123 rows)

| transaction_key | fy_A | award_group_A | agency_A | award_key_A | recipient_uei_A | obl_A | action_date_A | last_modified_date_A | fy_B | award_group_B | agency_B | award_key_B | recipient_uei_B | obl_B | action_date_B | last_modified_date_B | status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 12H2_5880504003_-NONE-_10.001_4 | 2025 | assistance | 012 | ASST_NON_5880504003_012 | C1F5LNUF7W86 | 24,477,920 | 2025-06-18 | 2025-08-25 | 2025 | assistance | 012 | ASST_NON_5880504003_012 | C1F5LNUF7W86 | 10,405,560 | 2025-06-29 | 2026-10-16 | both, amount differs |
| 12H2_5860264006_-NONE-_10.001_2 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 012 | ASST_NON_5860264006_012 | SAFBJDMBB9A6 | 9,187,457 | 2025-09-12 | 2026-10-16 | B only |
| 12H2_5901015137_-NONE-_10.001_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 012 | ASST_NON_5901015137_012 | GT89MK46MF23 | 6,000,000 | 2025-09-30 | 2026-10-16 | B only |
| 2100_W9133L1923093_-NONE-_12.401_P21006 | NA | NA | NA | NA | NA | NA | NA | NA | 2021 | assistance | 097 | ASST_NON_W9133L1923093_097 | CHK3SBXVV7X9 | 5,531,427 | 2021-05-26 | 2026-11-25 | B only |
| 2100_W9133L2123098_-NONE-_12.401_P23008 | NA | NA | NA | NA | NA | NA | NA | NA | 2023 | assistance | 097 | ASST_NON_W9133L2123098_097 | CHK3SBXVV7X9 | 3,900,000 | 2023-04-17 | 2026-11-25 | B only |
| 3620_USVI752-4600-691-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_USVI752-4600-691-PD-24_036 | DJLWFTHKDKL1 | 3,868,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_VOAJ992-3546-573-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_VOAJ992-3546-573-PD-24_036 | NLDPMP8R7CH3 | 3,680,000 | 2024-10-01 | 2026-10-30 | B only |
| 9100_S282A250007_-NONE-_84.282_2 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 091 | ASST_NON_S282A250007_091 | PXJKZXDM1JL3 | 3,546,069 | 2025-09-24 | 2026-10-19 | B only |
| 3620_ABCC001-4914-637-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_ABCC001-4914-637-PD-24_036 | WWLGH9JQVNU5 | 3,392,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_USVI752-3967-600-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_USVI752-3967-600-PD-24_036 | M75VJN2X2AM3 | 3,256,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_USVI752-4405-593-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_USVI752-4405-593-PD-24_036 | K2EQWNMFJZW7 | 3,100,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_USVI752-4792-644-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_USVI752-4792-644-PD-24_036 | PMTNZ38WW961 | 3,068,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_VVSD525-5151-664-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_VVSD525-5151-664-PD-24_036 | JKWVXVYGJYF7 | 2,691,000 | 2024-10-01 | 2026-10-30 | B only |
| 12H2_5830925010_-NONE-_10.001_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 012 | ASST_NON_5830925010_012 | FXKMA43NTV21 | 2,500,000 | 2025-09-01 | 2026-10-16 | B only |
| 12H2_5901011135_-NONE-_10.001_8 | NA | NA | NA | NA | NA | NA | NA | NA | 2024 | assistance | 012 | ASST_NON_5901011135_012 | GT89MK46MF23 | 2,494,008 | 2024-09-30 | 2026-10-16 | B only |
| 12H2_5980825002_-NONE-_10.001_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 012 | ASST_NON_5980825002_012 | JZWRG5JGXS61 | 2,243,158 | 2025-04-01 | 2026-10-16 | B only |
| 3620_USVI752-3866-459-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_USVI752-3866-459-PD-24_036 | JBC1BZ3DFJF1 | 2,236,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_SACA347-3581-691-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_SACA347-3581-691-PD-24_036 | LF19U9DKFQM6 | 2,184,000 | 2024-10-01 | 2026-10-30 | B only |
| 12H2_5901010001_-NONE-_10.001_4 | NA | NA | NA | NA | NA | NA | NA | NA | 2022 | assistance | 012 | ASST_NON_5901010001_012 | GT89MK46MF23 | 2,177,971 | 2022-09-20 | 2026-10-16 | B only |
| 3620_SOIP461-3826-631-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_SOIP461-3826-631-PD-24_036 | HKFNF96ZVWK8 | 2,164,000 | 2024-10-01 | 2026-10-30 | B only |
| 12H2_5980623008_-NONE-_10.001_1 | NA | NA | NA | NA | NA | NA | NA | NA | 2024 | assistance | 012 | ASST_NON_5980623008_012 | G56PUALJ3KT5 | 2,140,292 | 2024-09-19 | 2026-10-16 | B only |
| 8620_B-23-CP-IL-0584_-NONE-_14.251_2023-08-04232160007546 | NA | NA | NA | NA | NA | NA | NA | NA | 2023 | assistance | 086 | ASST_NON_B-23-CP-IL-0584_086 | NXN8ZQ5QBKL8 | 2,000,000 | 2023-08-04 | 2026-10-30 | B only |
| 3620_AGFN203-4556-671-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_AGFN203-4556-671-PD-24_036 | Z6MLLZ5YDMD4 | 1,996,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_FACS451-3880-541-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_FACS451-3880-541-PD-24_036 | Z8HELNKAZJU7 | 1,976,000 | 2024-10-01 | 2026-10-30 | B only |
| 1323_2050_1331L520F13230143_0_TIRNO99D00005_0 | 2020 | contract | 013 | CONT_AWD_1331L520F13230143_1323_TIRNO99D00005_2050 | DMHDNDCPWUD1 | 1,738,637 | 2020-02-28 | 2023-09-26 | NA | NA | NA | NA | NA | NA | NA | NA | A only |
| 3620_USVI752-4664-580-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_USVI752-4664-580-PD-24_036 | YULJV3B9JRN7 | 1,712,000 | 2024-10-01 | 2026-10-30 | B only |
| 12H2_5830222024_-NONE-_10.001_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2022 | assistance | 012 | ASST_NON_5830222024_012 | TX2DAGQPENZ5 | 1,680,000 | 2022-09-18 | 2026-10-16 | B only |
| 3620_HARB932-3381-608-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_HARB932-3381-608-PD-24_036 | C19NR54NTDC8 | 1,668,000 | 2024-10-01 | 2026-10-30 | B only |
| 8620_B-24-CP-VI-2229_-NONE-_14.251_2024-08-20242330006650 | NA | NA | NA | NA | NA | NA | NA | NA | 2024 | assistance | 086 | ASST_NON_B-24-CP-VI-2229_086 | EQ2CG9SAE3K9 | 1,666,279 | 2024-08-20 | 2026-11-13 | B only |
| 3620_HLVI866-5073-593-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_HLVI866-5073-593-PD-24_036 | E6BAZ4XW2X58 | 1,652,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_CHOP038-4472-561-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_CHOP038-4472-561-PD-24_036 | MMVSXTC37FZ8 | 1,640,000 | 2024-10-01 | 2026-10-30 | B only |
| 2100_W9133L2123098_-NONE-_12.401_P21002 | NA | NA | NA | NA | NA | NA | NA | NA | 2021 | assistance | 097 | ASST_NON_W9133L2123098_097 | CHK3SBXVV7X9 | 1,625,000 | 2021-06-01 | 2026-11-25 | B only |
| 8620_B-24-CP-MA-0940_-NONE-_14.251_2024-08-20242330007250 | NA | NA | NA | NA | NA | NA | NA | NA | 2024 | assistance | 086 | ASST_NON_B-24-CP-MA-0940_086 | HF1YDWDPKNG1 | 1,616,279 | 2024-08-20 | 2026-11-06 | B only |
| 3620_VOAW984-4616-612-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_VOAW984-4616-612-PD-24_036 | PNW8G83VQVP6 | 1,576,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_HLII813-5075-593-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_HLII813-5075-593-PD-24_036 | E8PMD1L9U753 | 1,568,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_UVBH402-4125-632-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_UVBH402-4125-632-PD-24_036 | Y91AT2NKD9N5 | 1,560,000 | 2024-10-01 | 2026-10-30 | B only |
| 3620_VRCA571-4649-612-PD-24_-NONE-_64.024_0 | NA | NA | NA | NA | NA | NA | NA | NA | 2025 | assistance | 036 | ASST_NON_VRCA571-4649-612-PD-24_036 | YRLNNWGNERX4 | 1,556,000 | 2024-10-01 | 2026-10-30 | B only |
| 12E2_CPAP000000943504_-NONE-_10.760_0501 | NA | NA | NA | NA | NA | NA | NA | NA | 2021 | assistance | 012 | ASST_NON_CPAP000000943504_012 | D1MEH85QFN33 | -1,544,000 | 2021-02-26 | 2026-10-23 | B only |
| 12H2_5980623007_-NONE-_10.001_1 | NA | NA | NA | NA | NA | NA | NA | NA | 2024 | assistance | 012 | ASST_NON_5980623007_012 | G56PUALJ3KT5 | 1,543,657 | 2024-09-19 | 2026-10-16 | B only |
| 2100_W9133L2325004_-NONE-_12.401_P23002 | 2023 | assistance | 097 | ASST_NON_W9133L2325004_097 | G5L2M97NLEF3 | 0 | 2023-08-15 | 2025-10-01 | 2023 | assistance | 097 | ASST_NON_W9133L2325004_097 | G5L2M97NLEF3 | 1,500,000 | 2023-08-15 | 2026-11-25 | both, amount differs |

org x FY cells in mismatched buckets: 75483; differ by more than $1: 775

`detail_org_years_differ.csv` (first 40 of 779 rows)

| org_id | year | obl_net_A | nt_A | obl_net_B | nt_B | diff |
|---|---|---|---|---|---|---|
| 04-2103634 | 2025 | 167,018,388 | 627 | 152,946,028 | 628 | -14,072,360 |
| 95-4382752 | 2025 | 12,378,358 | 61 | 22,319,958 | 69 | 9,941,600 |
| 71-0236857 | 2025 | 9,685,991 | 10 | 18,873,448 | 11 | 9,187,457 |
| 54-1808745 | 2021 | 465,000 | 2 | 8,260,997 | 5 | 7,795,997 |
| 58-1856992 | 2025 | 6,449,006 | 9 | 13,965,006 | 15 | 7,516,000 |
| 95-4328112 | 2025 | 4,538,034 | 16 | 11,662,034 | 18 | 7,124,000 |
| 74-2466103 | 2025 | -153,487.6 | 63 | 6,588,425 | 65 | 6,741,913 |
| 94-1156347 | 2025 | 17,019,156 | 35 | 22,259,156 | 41 | 5,240,000 |
| 54-1808745 | 2023 | 7,217,102 | 5 | 12,117,102 | 7 | 4,900,000 |
| 58-0660607 | 2025 | 19,006,752 | 136 | 23,826,752 | 145 | 4,820,000 |
| 15-0532082 | 2024 | 729,539,814 | 2,804 | 734,309,992 | 2,817 | 4,770,178 |
| 56-2018822 | 2025 | NA | NA | 4,576,246 | 2 | 4,576,246 |
| 52-2003078 | 2023 | 77,656,371 | 1,184 | 81,820,008 | 1,201 | 4,163,637 |
| 46-4117124 | 2022 | 503,391,237 | 2,148 | 507,468,897 | 2,159 | 4,077,660 |
| 52-2003078 | 2025 | 63,952,786 | 1,351 | 67,990,754 | 1,364 | 4,037,967 |
| 56-0945001 | 2025 | 8,023,853 | 13 | 11,415,853 | 14 | 3,392,000 |
| 86-0724461 | 2025 | 1,650,000 | 2 | 4,906,000 | 4 | 3,256,000 |
| 74-2466103 | 2022 | 7,022,804 | 99 | 10,016,621 | 101 | 2,993,817 |
| 74-2466103 | 2024 | 3,619,623 | 87 | 6,557,701 | 98 | 2,938,078 |
| 95-3649525 | 2025 | 5,147,822 | 14 | 7,838,822 | 15 | 2,691,000 |
| 47-2412293 | 2025 | 590,100,000 | 2,511 | 592,745,794 | 2,537 | 2,645,794 |
| 36-2167910 | 2025 | 8,289,468 | 16 | 10,917,468 | 22 | 2,628,000 |
| 74-1613878 | 2025 | 354,617,333 | 1,346 | 357,117,333 | 1,347 | 2,500,000 |
| 52-1388917 | 2025 | 10,473,168 | 23 | 12,716,326 | 24 | 2,243,158 |
| 52-2003078 | 2024 | 83,736,524 | 1,517 | 85,909,752 | 1,534 | 2,173,228 |
| 34-1902451 | 2025 | -1,254,988 | 9 | 917,012.2 | 11 | 2,172,000 |
| 04-3240461 | 2025 | 15,071,605 | 12 | 17,235,605 | 13 | 2,164,000 |
| 11-2013303 | 2025 | 50,156,943 | 173 | 52,263,652 | 176 | 2,106,709 |
| 61-6033693 | 2025 | 263,484,964 | 1,100 | 265,500,084 | 1,107 | 2,015,120 |
| 36-3346917 | 2023 | 1,318,101 | 4 | 3,318,101 | 5 | 2,000,000 |
| 52-2158152 | 2019 | 30,690,665 | 29 | 28,690,665 | 28 | -2,000,000 |
| 52-2158152 | 2020 | 35,631,857 | 35 | 37,631,857 | 36 | 2,000,000 |
| 74-2033203 | 2025 | 17,701,534 | 13 | 19,697,534 | 15 | 1,996,000 |
| 34-0861121 | 2025 | 11,916,538 | 41 | 13,892,538 | 44 | 1,976,000 |
| 94-2699571 | 2025 | 48,050,307 | 20 | 49,986,307 | 22 | 1,936,000 |
| 47-0049123 | 2025 | 288,250,834 | 1,282 | 290,112,047 | 1,289 | 1,861,213 |
| 84-2095899 | 2020 | 1,402,656,145 | 1,212 | 1,400,917,508 | 1,211 | -1,738,637 |
| 47-2412293 | 2024 | 672,839,846 | 2,788 | 674,568,856 | 2,805 | 1,729,010 |
| 36-3599583 | 2025 | 9,041,657 | 23 | 10,753,657 | 25 | 1,712,000 |
| 02-0351932 | 2025 | 14,995,209 | 71 | 16,663,209 | 72 | 1,668,000 |


`detail_awards_differ.csv` (first 40 of 2811 rows)

| award_key | award_group_A | agency_A | total_obligated_A | n_transactions_A | latest_action_date_A | award_group_B | agency_B | total_obligated_B | n_transactions_B | latest_action_date_B |
|---|---|---|---|---|---|---|---|---|---|---|
| ASST_NON_SAQMIP23CA0133_019 | assistance | 019 | 28,389,507 | 2 | 2024-09-27 | assistance | 019 | 3,011,117 | 2 | 2024-09-27 |
| ASST_NON_15PJDP24GK04104MUMU_015 | assistance | 015 | 16,467,895 | 1 | 2024-09-27 | assistance | 015 | 28,467,895 | 1 | 2024-09-27 |
| ASST_NON_5860264006_012 | assistance | 012 | 9,280,260 | 2 | 2024-08-11 | assistance | 012 | 18,467,717 | 3 | 2025-09-12 |
| ASST_NON_046EE110_086 | assistance | 086 | 7,833,609 | 1 | 2024-03-27 | assistance | 086 | 0 | 1 | 2024-03-27 |
| ASST_NON_HC-143000841-619006-AKPLAN_027 | assistance | 027 | 86,360,760 | 1 | 2019-12-31 | assistance | 027 | 91,542,406 | 1 | 2019-12-31 |
| ASST_NON_5901010001_012 | assistance | 012 | 1,114,770 | 4 | 2021-09-30 | assistance | 012 | 6,109,512 | 8 | 2024-11-19 |
| ASST_NON_HU00012520065_097 | assistance | 097 | 2,894,117 | 1 | 2025-08-20 | assistance | 097 | 6,278,162 | 1 | 2025-08-20 |
| ASST_NON_AY2AX000073_075 | assistance | 075 | 11,846,606 | 2 | 2025-09-24 | assistance | 075 | 14,910,819 | 2 | 2025-09-24 |
| ASST_NON_5901010002_012 | assistance | 012 | 6,319,174 | 26 | 2024-07-17 | assistance | 012 | 9,324,013 | 39 | 2025-04-28 |
| ASST_NON_CLSS00000063250_012 | assistance | 012 | -491,941 | 2 | 2019-12-23 | assistance | 012 | 2,508,059 | 2 | 2019-12-23 |
| ASST_NON_SPRMCO24VC0228_019 | assistance | 019 | 2,500,000 | 3 | 2025-04-21 | assistance | 019 | 0 | 3 | 2025-04-21 |
| ASST_NON_5901011135_012 | assistance | 012 | 8,281,112 | 8 | 2023-09-30 | assistance | 012 | 10,775,121 | 9 | 2024-09-30 |
| ASST_NON_CLSS00000062747_012 | assistance | 012 | -1,230,183 | 2 | 2019-09-16 | assistance | 012 | 1,166,257 | 2 | 2019-09-16 |
| ASST_NON_B-23-CP-IL-0584_086 | NA | NA | NA | NA | NA | assistance | 086 | 2,000,000 | 1 | 2023-08-04 |
| ASST_NON_AMAS000000018931_012 | assistance | 012 | 11,259,055 | 6 | 2025-09-16 | assistance | 012 | 13,179,711 | 6 | 2025-09-16 |
| ASST_NON_P01CA234228_075 | assistance | 075 | 10,707,319 | 7 | 2023-06-12 | assistance | 075 | 12,609,387 | 7 | 2023-06-12 |
| ASST_NON_5802060179_012 | assistance | 012 | 1,858,456 | 4 | 2023-06-06 | assistance | 012 | 3,712,548 | 8 | 2024-09-16 |
| ASST_NON_5802081082_012 | assistance | 012 | 300,000 | 1 | 2023-07-10 | assistance | 012 | 2,072,093 | 4 | 2024-08-14 |
| CONT_AWD_1331L520F13230143_1323_TIRNO99D00005_2050 | contract | 013 | 1,738,637 | 3 | 2021-02-24 | NA | NA | NA | NA | NA |
| ASST_NON_5830222024_012 | assistance | 012 | 750,000 | 2 | 2024-09-18 | assistance | 012 | 2,430,000 | 4 | 2024-09-18 |
| ASST_NON_AP388972260A39_1601 | assistance | 1601 | 5,818,008 | 3 | 2025-04-14 | assistance | 1601 | 4,144,463 | 3 | 2025-04-14 |
| ASST_NON_B-24-CP-VI-2229_086 | NA | NA | NA | NA | NA | assistance | 086 | 1,666,279 | 1 | 2024-08-20 |
| ASST_NON_5980012001_012 | assistance | 012 | 327,677 | 5 | 2023-07-11 | assistance | 012 | 1,953,609 | 17 | 2024-09-27 |
| ASST_NON_B-24-CP-MA-0940_086 | NA | NA | NA | NA | NA | assistance | 086 | 1,616,279 | 1 | 2024-08-20 |
| ASST_NON_CPAP000000943504_012 | assistance | 012 | 1,544,000 | 1 | 2021-02-26 | assistance | 012 | 0 | 2 | 2021-02-26 |
| ASST_NON_5920012001_012 | assistance | 012 | 165,692 | 4 | 2023-06-12 | assistance | 012 | 1,706,040 | 15 | 2024-12-18 |
| ASST_NON_F24AP00826_014 | assistance | 014 | 1,463,194 | 1 | 2024-05-28 | assistance | 014 | 3,000,000 | 1 | 2024-05-28 |
| ASST_NON_B-23-CP-DE-0356_086 | NA | NA | NA | NA | NA | assistance | 086 | 1,500,000 | 1 | 2023-08-04 |
| ASST_NON_B-23-CP-TX-1420_086 | NA | NA | NA | NA | NA | assistance | 086 | 1,500,000 | 1 | 2023-08-04 |
| ASST_NON_FA95502410237_097 | assistance | 097 | 3,000,000 | 2 | 2025-07-08 | assistance | 097 | 4,500,000 | 2 | 2025-07-08 |
| ASST_NON_HC-143018956-619011-AKPLAN_027 | assistance | 027 | 24,520,560 | 1 | 2019-12-31 | assistance | 027 | 25,991,794 | 1 | 2019-12-31 |
| CONT_AWD_FA286014C0008_9700_-NONE-_-NONE- | contract | 097 | 1,378,686 | 4 | 2015-07-17 | contract | 097 | NA | 4 | 2015-07-17 |
| ASST_NON_CLSS00000057963_012 | assistance | 012 | -444.87 | 2 | 2018-06-25 | assistance | 012 | 1,333,293 | 2 | 2018-06-25 |
| ASST_NON_PE386122260A36_1601 | assistance | 1601 | 4,000,000 | 1 | 2022-06-23 | assistance | 1601 | 2,667,496 | 1 | 2022-06-23 |
| ASST_NON_B-24-CP-OH-1760_086 | NA | NA | NA | NA | NA | assistance | 086 | 1,166,279 | 1 | 2024-08-20 |
| ASST_NON_P30AG064190_075 | assistance | 075 | 3,229,131 | 13 | 2025-08-21 | assistance | 075 | 2,075,004 | 13 | 2025-08-21 |
| ASST_NON_AMAS000000077961_012 | assistance | 012 | 3,403,290 | 3 | 2025-05-12 | assistance | 012 | 4,532,761 | 3 | 2025-05-12 |
| ASST_NON_P41EB024495_075 | assistance | 075 | 9,621,090 | 9 | 2025-02-26 | assistance | 075 | 10,723,930 | 9 | 2025-02-26 |
| ASST_NON_KL2TR001856_075 | assistance | 075 | 13,764,540 | 18 | 2025-06-21 | assistance | 075 | 12,673,132 | 18 | 2025-06-21 |
| ASST_NON_2403297_049 | assistance | 049 | 1,200,000 | 1 | 2024-09-17 | assistance | 049 | 142,910 | 1 | 2024-09-17 |


`detail_disruption_differ.csv` (first 40 of 454 rows)

| award_key | org_id | agency_A | disrupted_A | category_A | agency_B | disrupted_B | category_B |
|---|---|---|---|---|---|---|---|
| ASST_NON_20233380040696_012 | 47-5540982 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_20244152043152_012 | 15-0532082 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_20246701342480_012 | 48-0680117 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_20246703442235_012 | 35-6002041 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5820382029_012 | 77-0387459 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5820722055_012 | 46-4117124 | USDA | FALSE | none | USDA | TRUE | stalled |
| ASST_NON_5830502008_012 | 85-0386047 | USDA | FALSE | none | USDA | TRUE | stalled |
| ASST_NON_5830602010_012 | 87-0217280 | USDA | TRUE | stalled | NA | NA | NA |
| ASST_NON_5850622014_012 | 56-2455310 | USDA | TRUE | stalled | NA | NA | NA |
| ASST_NON_5850622015_012 | 47-2412293 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5901011134_012 | 42-1356715 | USDA | FALSE | none | USDA | TRUE | stalled |
| ASST_NON_5901011135_012 | 74-2466103 | USDA | FALSE | none | USDA | TRUE | stalled |
| ASST_NON_5901012070_012 | 27-3227832 | USDA | TRUE | terminated (quiet truncation) | USDA | FALSE | none |
| ASST_NON_5901013006_012 | 52-1739376 | USDA | TRUE | terminated (quiet truncation) | NA | NA | NA |
| ASST_NON_5902041006_012 | 53-0196932 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5902061197_012 | 94-3283967 | NA | NA | NA | USDA | TRUE | stalled |
| ASST_NON_5902062098_012 | 61-6033693 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5902062114_012 | 62-6001636 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5902062140_012 | 47-2412293 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5902062150_012 | 47-2412293 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5902062158_012 | 47-0049123 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5902101131_012 | 54-1773406 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5920012001_012 | 52-2003078 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5920722002_012 | 47-2412293 | USDA | TRUE | stalled | NA | NA | NA |
| ASST_NON_5930001001_012 | 52-2003078 | USDA | TRUE | stalled | NA | NA | NA |
| ASST_NON_5930122001_012 | 84-0406810 | USDA | TRUE | stalled | USDA | FALSE | none |
| ASST_NON_5930504001_012 | 88-2116913 | USDA | TRUE | stalled | USDA | FALSE | none |
| ASST_NON_5950013001_012 | 52-2003078 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5950622001_012 | 47-2412293 | USDA | FALSE | none | NA | NA | NA |
| ASST_NON_5980012001_012 | 52-2003078 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5980621001_012 | 15-0532082 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5980621003_012 | 15-0532082 | NA | NA | NA | USDA | TRUE | stalled |
| ASST_NON_5980621004_012 | 15-0532082 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5980622010_012 | 11-2013303 | USDA | TRUE | stalled | USDA | FALSE | none |
| ASST_NON_5980623005_012 | 15-0532082 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_5980623007_012 | 15-0532082 | NA | NA | NA | USDA | TRUE | stalled |
| ASST_NON_5980623008_012 | 15-0532082 | NA | NA | NA | USDA | FALSE | none |
| ASST_NON_80NSSC23K1543_080 | 91-1471795 | NASA | FALSE | none | NA | NA | NA |
| ASST_NON_80NSSC25K7140_080 | 26-0150662 | NASA | FALSE | none | NA | NA | NA |
| ASST_NON_80NSSC25K7142_080 | 53-0196523 | NASA | FALSE | none | NA | NA | NA |

