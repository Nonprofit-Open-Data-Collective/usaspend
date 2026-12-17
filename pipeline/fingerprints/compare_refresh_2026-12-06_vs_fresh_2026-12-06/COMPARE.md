# Fingerprint comparison: refresh_2026-12-06 (A) vs fresh_2026-12-06 (B), 2026-12-17

- A: `refresh_2026-12-06`: snapshot 2026-12-06, changes 2026-09-01 to 2026-12-06, finished 2026-12-17 14:08:47
- B: `fresh_2026-12-06`: snapshot 2026-12-06, finished 2026-12-17 04:02:28
## Table row counts

`table_counts.csv`

| table_name | n_rows_A | n_rows_B | diff | pct |
|---|---|---|---|---|
| audit_fy | 10 | 10 | 0 | 0 |
| award_spine | 5,176,562 | 5,176,669 | 107 | 0.002 |
| crosswalk | 141,420 | 141,420 | 0 | 0 |
| disruption_active_2023 | 166,052 | 166,049 | -3 | -0.002 |
| disruption_active_2025 | 162,450 | 162,699 | 249 | 0.153 |
| fy_awards | 5,176,562 | 5,176,669 | 107 | 0.002 |
| fy_org_map | 141,420 | 141,420 | 0 | 0 |
| fy_panel | 6,867,694 | 6,868,735 | 1,041 | 0.015 |
| fy_transactions | 10,762,641 | 10,760,499 | -2,142 | -0.02 |
| imputed_outlays | 23,418,383 | 23,419,085 | 702 | 0.003 |
| org_fy_obligation_imputed | 825,078 | 825,131 | 53 | 0.006 |
| org_size | 138,299 | 138,299 | 0 | 0 |
| reconcile_fy | 5,176,562 | 5,176,669 | 107 | 0.002 |

## How recent the data is, by award family

`recency.csv`

| award_family | n_A | min_action_date_A | max_action_date_A | max_last_modified_A | n_B | min_action_date_B | max_action_date_B | max_last_modified_B |
|---|---|---|---|---|---|---|---|---|
| contract | 4,535,637 | 1999-09-30 | 2026-09-30 | 2026-12-06 | 4,532,212 | 2007-10-01 | 2026-09-30 | 2026-11-30 |
| direct_payment | 2,166,495 | 2007-10-01 | 2026-09-24 | 2026-09-30 | 2,166,495 | 2007-10-01 | 2026-09-24 | 2026-09-30 |
| grant | 3,129,486 | 2007-10-01 | 2026-09-29 | 2026-10-09 | 3,129,163 | 2007-10-01 | 2026-09-29 | 2026-10-09 |
| idv | 118,778 | 2002-09-30 | 2026-09-30 | 2026-12-03 | 118,775 | 2007-10-01 | 2026-09-30 | 2026-11-30 |
| loan | 606,469 | 2007-10-01 | 2026-09-18 | 2026-09-30 | 606,469 | 2007-10-01 | 2026-09-18 | 2026-09-30 |
| other | 48,436 | 2007-11-15 | 2026-09-26 | 2026-09-30 | 48,415 | 2007-11-15 | 2026-09-26 | 2026-09-30 |
| unknown | 157,340 | 2007-10-01 | 2026-09-30 | 2026-12-01 | 158,970 | 2007-10-01 | 2026-09-30 | 2026-12-01 |

## Transactions and obligations by fiscal year and award group

`by_fiscal_year.csv`

| fy | award_group | n_A | n_B | obl_A | obl_B | agencies | agencies_differ | obl_diff | obl_diff_pct |
|---|---|---|---|---|---|---|---|---|---|
| 1999 | contract | 1 | 0 | 1,381,000 | 0 | 1 | 1 | -1,381,000 | -138,100,000 |
| 2002 | contract | 1 | 0 | 0 | 0 | 1 | 1 | 0 | 0 |
| 2003 | contract | 9 | 0 | 1,378,886 | 0 | 2 | 2 | -1,378,886 | -137,888,600 |
| 2004 | contract | 9 | 0 | 5,118,177 | 0 | 2 | 2 | -5,118,177 | -511,817,700 |
| 2005 | contract | 14 | 0 | 17,759,678 | 0 | 3 | 3 | -17,759,678 | -1,775,967,800 |
| 2006 | contract | 17 | 0 | 10,484,163 | 0 | 3 | 3 | -10,484,163 | -1,048,416,300 |
| 2007 | contract | 28 | 0 | 13,531,272 | 0 | 2 | 2 | -13,531,272 | -1,353,127,200 |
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
| 2014 | contract | 65,278 | 65,276 | 20,078,929,749 | 20,078,488,645 | 60 | 3 | -441,104 | -0.0022 |
| 2015 | assistance | 265,659 | 265,659 | 59,932,763,613 | 59,932,763,613 | 36 | 0 | 0 | 0 |
| 2015 | contract | 114,724 | 114,723 | 20,454,446,730 | 20,454,446,730 | 57 | 3 | 0 | 0 |
| 2016 | assistance | 274,731 | 274,731 | 62,700,021,734 | 62,700,021,734 | 35 | 0 | 0 | 0 |
| 2016 | contract | 108,276 | 108,270 | 21,048,737,314 | 21,047,780,109 | 54 | 3 | -957,205 | -0.0045 |
| 2017 | assistance | 235,227 | 235,227 | 60,322,607,819 | 60,322,607,819 | 34 | 0 | 0 | 0 |
| 2017 | contract | 112,172 | 112,166 | 21,932,257,504 | 21,932,016,304 | 58 | 3 | -241,200 | -0.0011 |
| 2018 | assistance | 214,325 | 214,325 | 63,954,130,415 | 63,954,130,415 | 35 | 0 | 0 | 0 |
| 2018 | contract | 124,390 | 124,356 | 23,245,848,169 | 23,218,026,446 | 56 | 5 | -27,821,723 | -0.1198 |
| 2019 | assistance | 217,127 | 217,127 | 68,382,956,486 | 68,380,956,486 | 38 | 1 | -2,000,000 | -0.0029 |
| 2019 | contract | 413,594 | 413,404 | 24,194,214,278 | 23,998,987,068 | 57 | 5 | -195,227,210 | -0.8135 |
| 2020 | assistance | 267,034 | 267,045 | 89,710,412,147 | 89,713,110,301 | 38 | 3 | 2,698,154 | 0.003 |
| 2020 | contract | 399,511 | 399,080 | 26,364,137,815 | 26,039,123,396 | 55 | 6 | -325,014,419 | -1.2482 |
| 2021 | assistance | 270,369 | 270,398 | 117,092,179,246 | 117,102,557,107 | 36 | 5 | 10,377,861 | 0.0089 |
| 2021 | contract | 303,382 | 302,833 | 27,423,804,580 | 27,073,729,007 | 57 | 6 | -350,075,573 | -1.293 |
| 2022 | assistance | 355,476 | 355,558 | 98,142,416,096 | 98,155,262,539 | 39 | 3 | 12,846,443 | 0.0131 |
| 2022 | contract | 394,073 | 393,529 | 30,255,343,390 | 29,882,860,859 | 55 | 7 | -372,482,531 | -1.2465 |
| 2023 | assistance | 427,939 | 428,048 | 110,905,588,642 | 110,928,866,241 | 38 | 6 | 23,277,599 | 0.021 |
| 2023 | contract | 442,761 | 442,224 | 32,899,016,105 | 32,393,303,534 | 57 | 6 | -505,712,571 | -1.5612 |
| 2024 | assistance | 446,167 | 446,676 | 132,830,986,080 | 132,845,460,694 | 40 | 9 | 14,474,614 | 0.0109 |
| 2024 | contract | 446,338 | 445,819 | 33,789,808,579 | 32,653,925,003 | 59 | 7 | -1,135,883,576 | -3.4786 |
| 2025 | assistance | 418,980 | 419,526 | 100,601,188,227 | 100,825,356,507 | 36 | 9 | 224,168,280 | 0.2223 |
| 2025 | contract | 405,205 | 404,675 | 28,390,155,296 | 27,308,294,610 | 58 | 7 | -1,081,860,686 | -3.9617 |
| 2026 | assistance | 391,575 | 391,575 | 94,862,003,684 | 94,862,003,684 | 37 | 0 | 0 | 0 |
| 2026 | contract | 398,894 | 398,894 | 28,141,137,179 | 28,141,137,179 | 56 | 0 | 0 | 0 |

Fiscal year x award group x agency groups, by status (a checksum match means the groups hold the same rows):

`transaction_status.csv`

| status | groups | transactions_A | transactions_B |
|---|---|---|---|
| identical | 1,645 | 8,569,489 | 8,569,489 |
| same transactions, values differ | 60 | 1,015,614 | 1,015,614 |
| different transactions | 45 | 1,177,459 | 1,175,396 |
| group in A only | 14 | 79 | 0 |


`transaction_groups_differ.csv` (first 40 of 119 rows)

| fy | award_group | agency | status | n_A | n_B | n_diff | obl_diff |
|---|---|---|---|---|---|---|---|
| 2024 | contract | 097 | different transactions | 63,210 | 62,692 | -518 | -1,135,956,680 |
| 2025 | contract | 097 | different transactions | 58,603 | 58,074 | -529 | -1,081,830,686 |
| 2023 | contract | 097 | different transactions | 63,446 | 62,909 | -537 | -505,712,571 |
| 2022 | contract | 097 | different transactions | 60,377 | 59,833 | -544 | -372,482,531 |
| 2021 | contract | 097 | different transactions | 59,053 | 58,506 | -547 | -350,075,573 |
| 2020 | contract | 097 | different transactions | 63,953 | 63,523 | -430 | -323,275,782 |
| 2019 | contract | 097 | different transactions | 75,375 | 75,185 | -190 | -195,227,210 |
| 2025 | assistance | 036 | different transactions | 1,346 | 1,678 | 332 | 189,878,360 |
| 2025 | assistance | 012 | different transactions | 8,338 | 8,533 | 195 | 29,050,101 |
| 2018 | contract | 097 | different transactions | 83,266 | 83,232 | -34 | -27,821,723 |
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
| 2016 | contract | 097 | different transactions | 66,094 | 66,088 | -6 | -957,205 |
| 2020 | assistance | 012 | different transactions | 8,673 | 8,683 | 10 | 698,154 |
| 2014 | contract | 097 | different transactions | 21,874 | 21,872 | -2 | -441,104 |
| 2025 | assistance | 069 | different transactions | 536 | 536 | 0 | -300,000 |
| 2017 | contract | 097 | different transactions | 68,719 | 68,713 | -6 | -241,200 |
| 2024 | assistance | 089 | different transactions | 3,992 | 3,993 | 1 | 139,548 |
| 2021 | assistance | 086 | different transactions | 33,571 | 33,572 | 1 | 106,450 |
| 2025 | assistance | 019 | different transactions | 3,276 | 3,277 | 1 | -106,048 |
| 2024 | contract | 080 | different transactions | 2,830 | 2,829 | -1 | 73,104 |
| 2025 | contract | 3300 | different transactions | 69 | 68 | -1 | -30,000 |
| 2021 | assistance | 015 | different transactions | 1,866 | 1,868 | 2 | -7,052 |
| 2025 | assistance | 015 | different transactions | 2,408 | 2,409 | 1 | -574 |
| 2008 | contract | 080 | same transactions, values differ | 3,198 | 3,198 | 0 | 0 |
| 2009 | contract | 080 | same transactions, values differ | 3,230 | 3,230 | 0 | 0 |
| 2010 | contract | 080 | same transactions, values differ | 3,282 | 3,282 | 0 | 0 |

## Organization x fiscal year net obligations (fy_panel, 256 organization buckets per year)

`org_years_by_year.csv`

| year | org_years_A | org_years_B | obl_net_A | obl_net_B | buckets_differ |
|---|---|---|---|---|---|
| 1999 | 1 | 0 | 1,381,000 | 0 | 1 |
| 2002 | 1 | 0 | 0 | 0 | 1 |
| 2003 | 2 | 0 | 1,378,886 | 0 | 2 |
| 2004 | 4 | 0 | 5,118,177 | 0 | 4 |
| 2005 | 4 | 0 | 17,759,678 | 0 | 4 |
| 2006 | 3 | 0 | 10,484,163 | 0 | 3 |
| 2007 | 9 | 0 | 13,531,272 | 0 | 9 |
| 2008 | 14,482 | 14,482 | 44,164,771,227 | 44,164,771,227 | 0 |
| 2009 | 16,470 | 16,470 | 74,953,981,905 | 74,953,981,905 | 0 |
| 2010 | 18,522 | 18,522 | 81,648,606,405 | 81,648,606,405 | 0 |
| 2011 | 22,720 | 22,720 | 76,511,864,861 | 76,511,864,861 | 0 |
| 2012 | 22,549 | 22,549 | 73,449,837,361 | 73,449,837,361 | 0 |
| 2013 | 23,111 | 23,111 | 73,544,443,306 | 73,544,443,306 | 0 |
| 2014 | 23,857 | 23,857 | 77,813,750,632 | 77,813,309,528 | 2 |
| 2015 | 24,860 | 24,860 | 80,387,210,344 | 80,387,210,344 | 1 |
| 2016 | 24,800 | 24,800 | 83,748,759,047 | 83,747,801,842 | 3 |
| 2017 | 25,779 | 25,779 | 82,254,865,319 | 82,254,624,119 | 4 |
| 2018 | 25,264 | 25,264 | 87,199,978,583 | 87,172,156,859 | 4 |
| 2019 | 26,366 | 26,366 | 92,577,170,771 | 92,379,943,561 | 9 |
| 2020 | 29,956 | 29,957 | 116,074,549,960 | 115,752,233,694 | 22 |
| 2021 | 32,797 | 32,799 | 144,515,983,828 | 144,176,286,114 | 40 |
| 2022 | 35,383 | 35,385 | 128,397,759,496 | 128,038,123,406 | 47 |
| 2023 | 35,071 | 35,076 | 143,804,604,748 | 143,322,169,774 | 65 |
| 2024 | 35,388 | 35,413 | 166,620,794,665 | 165,499,385,710 | 195 |
| 2025 | 30,877 | 30,951 | 128,991,343,524 | 128,133,651,117 | 193 |
| 2026 | 30,723 | 30,723 | 123,003,140,862 | 123,003,140,862 | 0 |

## Awards (fy_awards) by award group

`awards_by_group.csv`

| award_group | awards_A | awards_B | obligated_A | obligated_B | agencies_differ |
|---|---|---|---|---|---|
| assistance | 1,267,662 | 1,267,775 | 1,500,922,263,849 | 1,501,012,904,585 | 23 |
| contract | 3,908,900 | 3,908,894 | 442,482,780,194 | 442,403,757,061 | 9 |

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
767 groups differ: awards 32, disruption_agencies 7, org_years 609, transactions 119.
They are listed in `mismatched_cells.csv`. For row-level detail, run on each machine:
    Rscript pipeline/fingerprint_build.R <build_dir> --detail C:/Users/jdlec/Dropbox/00 - URBAN/00-GITHUB/usaspend/pipeline/fingerprints/compare_refresh_2026-12-06_vs_fresh_2026-12-06/mismatched_cells.csv
_No row-level detail yet: refresh_2026-12-06 has no detail/ folder._
