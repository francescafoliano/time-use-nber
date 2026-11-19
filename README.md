# The Changing Nature of Work: What can we learn from Time Use Diaries?

Replication code for Foliano, Riley and Brown, *The Changing Nature of Work: What can we learn from Time Use Diaries?*, NBER/CRIW conference volume.

This repository contains **Stata do-files only**. It holds no data. The microdata are not public, and the access conditions do not allow them to be shared. Users must get the data from the data providers (see below) and place the files in the `data/` folder.

## Software

- Stata 19 (Stata 18 or later is needed for `dtable`)
- User-written commands, installed once:
  ```stata
  ssc install outreg2
  net install grc1leg, from("http://www.stata.com/users/vwiggins/")
  ```

## Data

| Source | Files expected | Folder |
|---|---|---|
| ONS Online Time Use Survey (OTUS), waves 1–9 (April 2020 – March 2025), diary files | `OTUS_W1_2020.csv`, `OTUS_W2_2020.csv`, `OTUS_W3_2021.csv`, `OTUS_W4_2022.csv`, `OTUS_W5_2022.csv`, `OTUS_W6_2023.csv`, `OTUS_W7_2023.csv`, `OTUS_W8_2024.csv`, `OTUS_W9_2025.csv` | `data/` |
| OTUS waves 8–9, productivity module | `OTUS_W8_2024_prod.csv`, `OTUS_W9_2025_prod.csv` | `data/` |
| OTUS waves 1–9 with SOC 2020 occupation codes | `OTUS_W1_2020.sav` … `OTUS_W9_2025.sav` | `data/occ/` |
| UK Time Use Survey 2014–2015 (UK Data Service, SN 8128) | `uktus15_individual.dta`, `uktus15_diary_ep_long.dta` | `data/uktus/` |
| Annual Population Survey, January–December person files 2012–2023 (UK Data Service SN 7274, 7536, 7684, 7928, 8160, 8331, 8461, 8632, 8789, 8928, 9069, 9248) and October 2023–September 2024 | `UKDA-<SN>-stata/stata/stata13/apsp_jd<yy>_eul_*.dta`, `apsp_o23s24_eul_pwta22.dta` | `data/aps/` |
| Annual Population Survey, household datasets 2024 and 2025 (SN 9451, 9599) | `UKDA-<SN>-stata/stata/stata13/apsh_jd<yy>_eul_phhwta22.dta` | `data/aps/` |

Two non-confidential lookup files are included in `data/`. `groupsons.csv` maps OTUS activity codes to the activity groups used in the paper. `OTUSclock.xlsx` maps 5-minute diary slots to clock time.

### Occupation codes

The models control for 2-digit SOC 2020 occupation dummies. When a respondent's SOC code is missing, it is kept as a separate category. The code uses **only the SOC code supplied with each OTUS wave**.

For the paper, missing codes were also filled with the code the same respondent reported in another OTUS wave. That step needs a person identifier that cannot be distributed, so it is not part of this repository. With the supplied codes only, fewer diaries have an occupation code. Estimates from this code can therefore differ slightly from the published ones. If ONS releases occupation codes for more respondents, the same code will use them without changes, and the number of observations with a valid SOC code will rise.

## How to run

1. Put the raw files in the folders listed above.
2. In Stata, change the working directory to `do/` and run `do master.do`.

`master.do` rebuilds the analysis files in `data/` from the raw files, then writes tables to `tables/` (.xls), figures to `figures/` (.png/.pdf) and logs to `log/`. All paths are relative to `do/`.

The Romano–Wolf files (`robust_rwolf_fast.do`, `enj_daily.do`, `check_enj_nonwork_rw.do`, `travel_split.do`) use 10,000 bootstrap replications and take several hours. Several files have a `local test` switch at the top that runs a quick check on a subsample or with fewer replications.

## Samples and definitions

- Weekday diaries of employees reporting at least four hours of paid work.
- Main analysis sample: November 2022 – March 2025 (waves 5–9). Results are also reported separately for university graduates.
- Working from home follows Pabilonia and Vernon: all paid work done at home, compared with at least four hours of paid work away from home. Mixed days are excluded (`data_wfh_pv.do`).
- ONS diary weights are used throughout.

## Map of exhibits

| Exhibit | Do-file(s) |
|---|---|
| Figure 1 | `fig1_aps_wfh.do` |
| Figures 2, 3, C3, G1 | `fig_wfh_waves.do` |
| Table 1, G1 | `reg_other_time_w.do`, `fig_table1_coefplot.do`, `robust_rwolf_fast.do` (Romano–Wolf p) |
| Table 2, G2 (shape of the working day), F2 | `appendix_timing_checks.do`, `appendix_timing_tables.do`, `robust_rwolf_fast.do` |
| Figures 4, F1, F2, G2 | `appendix_timing_checks.do`, `robust_rwolf_fast.do`, `fig_timing_bands.do` |
| Table 3, G3 (secondary activities) | `table2_secondary.do`, `robust_rwolf_fast.do` |
| Table "Enjoyment of the day", G5; Table E4 | `enj_daily.do` |
| Figures 5, G3 | `fig5_enjoyment.do` |
| Table 4, G4, D3 | `table3_productivity.do` |
| Tables C1, C2, C3 (OTUS columns) | `tableB_desc.do` |
| Table C3 (APS columns) | `data_aps.do`, `tableC3_aps.do` |
| Table C1 (WFH row), C4–C7 | `tableC_desc.do` |
| Figures C1, C2 | `fig_prod_histograms.do` |
| Tables D1a, D1b, E1 | `reg_other_time_w.do` |
| Table D2 | `reg_secondary_w.do` |
| Table E3 | `check_enj_nonwork.do`, `check_enj_nonwork_rw.do` |
| Table E5 | `travel_split.do` |

Figures B1–B2 (the OTUS questionnaire) and Tables "Measuring work" and C8 (activity list) are not generated by code.

## Data files built by the code

| Do-file | Output in `data/` |
|---|---|
| `raw_data.do` | `OTUS_W1.dta` … `OTUS_W9.dta` |
| `raw_data_occ.do` | `occ/OTUS_W*_occ.dta` |
| `data_final_otus.do` | `OTUS_W*_final.dta`, `OTUS_final.dta`, `data_for_comparison_*.dta` |
| `data_long_final_otus.do` | `OTUS_W*_mainlong_final.dta`, `OTUS_mainlong_final.dta`, `OTUS_mainlonghour_final.dta` |
| `data_final_enj_sec.do` | `OTUS_W*_secenjlong_final.dta`, `OTUS_seclong_final.dta`, `OTUS_enjlong_final.dta` |
| `data_w8w9.do` | `data_prod.dta` |
| `data_wfh_pv.do`, `data_workhours_fix.do` | update the files above in place |
| `appendix_timing_checks.do` | `OTUS_houract.dta`, `OTUS_daystruct.dta` |
| `data_aps.do` | `aps/prediction.dta` |
