# The Changing Nature of Work: What can we learn from Time Use Diaries?

Replication code for Foliano, Riley and Brown, *The Changing Nature of Work: What can we learn from Time Use Diaries?*, NBER/CRIW conference volume.

This repository contains **Stata do-files only**. It holds no data. The microdata are not public, and the access conditions do not allow them to be shared. Users must get the data from the data providers (see below) and place the files in the `data/` folder.

## Software

- Stata 19 (Stata 17 or later is needed for `table`)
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

Two lookup files are built by `data0_lookups.do`. `groupsons.dta` maps OTUS activity codes to the activity groups used in the paper. `OTUSclock.dta` maps 5-minute diary slots to clock time.

### Occupation codes

The models control for 2-digit SOC 2020 occupation dummies. When a respondent's SOC code is missing, it is kept as a separate category. The code uses **only the SOC code supplied with each OTUS wave**.

For the paper, missing codes were also filled with the code the same respondent reported in another OTUS wave. That step needs a person identifier that cannot be distributed, so it is not part of this repository. With the supplied codes only, fewer diaries have an occupation code. Estimates from this code can therefore differ slightly from the published ones. If ONS releases occupation codes for more respondents, the same code will use them without changes, and the number of observations with a valid SOC code will rise.

## How to run

1. Next to `do/`, create a `data/` folder and put the raw files in the folders listed above.
2. In Stata, change the working directory to `do/` and run `do master.do`.

`master.do` rebuilds the analysis files in `data/` from the raw files, then writes tables to `tables/` (.xls), figures to `figures/` (.png/.pdf) and logs to `log/`. It creates these folders if they do not exist. All paths are relative to `do/`.

The Romano–Wolf files (`table1_C1_D1_F1.do`, `fig4_figE1_E2_F2.do`, `table2_F2.do`, `table3_C2_F3.do`, `tableD4.do`, `tableE1.do`) use 10,000 bootstrap replications and take several hours. For a quick check, set `RWREPS` (Romano–Wolf replications) and `BSREPS` (bootstrap replications of `table4_D3_F5.do`) to a small number at the top of `master.do`.

## Samples and definitions

- Weekday diaries of employees reporting at least four hours of paid work.
- Main analysis sample: November 2022 – March 2025 (waves 5–9). Results are also reported separately for university graduates.
- Working from home follows Pabilonia and Vernon: all paid work done at home, compared with at least four hours of paid work away from home. Mixed days are excluded (`data2_diaries.do`).
- ONS diary weights are used throughout.

## Map of exhibits

Each do-file that produces exhibits is named after them. Exhibit numbers follow the chapter (appendices A–F).

| Exhibit | Do-file | Output in `tables/` |
|---|---|---|
| Figure 1 | `fig1.do` | `fig1.xls` |
| Figure 2 | `fig2.do` | `fig2.xls` |
| Figures 3, F1 | `fig3_figF1.do` | `fig3_figF1.xls` |
| Tables 1, C1a, C1b, D1, F1 | `table1_C1_D1_F1.do` | `table1_F1.xls`, `tableC1a.xls`, `tableC1b.xls`, `tableD1.xls` |
| Figures 4, E1, E2, F2 | `fig4_figE1_E2_F2.do` | `fig4_figE1_E2_F2.xls` |
| Tables 2, F2 | `table2_F2.do` | `table2_F2.xls` |
| Tables 3, C2, F3 | `table3_C2_F3.do` | `table3_F3.xls`, `tableC2.xls` |
| Tables 4, D3, F5 | `table4_D3_F5.do` | `table4_F5.xls`, `table4_D3_F5_decomp.xls` |
| Figures 5, F3 | `fig5_figF3.do` | `fig5_figF3.xls` |
| Tables 5, C3, F4 | `table5_C3_F4.do` | `table5_C3_F4.xls` |
| Figures B1, B2 | `figB1_B2.do` | |
| Tables B1, B2, B3 | `tableB1_B2_B3.do` | `tableB1_B2_B3.xls` |
| Tables B4–B7 | `tableB4_B7.do` | `tableB4_B7.xls` |
| Table D2 | `tableD2.do` | `tableD2.xls` |
| Table D4 | `tableD4.do` | `tableD4.xls` |
| Table E1 | `tableE1.do` | `tableE1.xls` |

Figures A1–A2 (the OTUS questionnaire) and Table B8 (activity list) are not generated by code.

## Data files built by the code

| Do-file | Output in `data/` |
|---|---|
| `data0_lookups.do` | `groupsons.dta`, `OTUSclock.dta` |
| `data1_import.do` | `OTUS_W1.dta` … `OTUS_W9.dta`, `occ/OTUS_W*_occ.dta` |
| `data2_diaries.do` | `OTUS_W*_mainlong_final.dta`, `OTUS_mainlong_final.dta` |
| `data3_secondary.do` | `OTUS_W*_secenjlong_final.dta`, `OTUS_seclong_final.dta` |
| `data4_productivity.do` | `data_prod.dta` |
| `data5_timing.do` | `OTUS_houract.dta`, `OTUS_daystruct.dta` |
| `data6_aps.do` | `aps/aps_wfh.dta` |

Two do-files are called by others and are not run on their own: `data0_covariates.do` (respondent characteristics, used by `data2`–`data4`) and `rwolf.do` (Romano–Wolf p-values and simultaneous confidence bands).
