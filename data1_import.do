********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Import the nine OTUS diary files (csv) and the SOC 2020 occupation
*           code supplied with each wave (sav).
* Input   : data/OTUS_W*_20??.csv, data/occ/OTUS_W*_20??.sav
* Output  : data/OTUS_W1.dta ... OTUS_W9.dta,
*           data/occ/OTUS_W1_occ.dta ... OTUS_W9_occ.dta
* Assumptions: only the SOC code supplied with each wave is used; no
*           information from other waves of the same respondent.
********************************************************************************

capture log close
log using "../log/data1_import.log", replace text
clear all
set more off
set maxvar 10000

glo data "../data"
glo occ  "../data/occ"

local files "OTUS_W1_2020 OTUS_W2_2020 OTUS_W3_2021 OTUS_W4_2022 OTUS_W5_2022 OTUS_W6_2023 OTUS_W7_2023 OTUS_W8_2024 OTUS_W9_2025"

forvalues w = 1/9 {
    local f : word `w' of `files'

    * diary file: all variables numeric
    import delimited "$data/`f'.csv", clear
    qui ds, has(type string)
    local s `r(varlist)'
    foreach v of local s {
        destring `v', replace
    }
    save "$data/OTUS_W`w'.dta", replace

    * occupation code supplied with the wave
    import spss "$occ/`f'.sav", clear
    keep Serial WkOrWkd SOC_2020
    rename *, lower
    qui ds, has(type string)
    local s `r(varlist)'
    foreach v of local s {
        destring `v', replace
    }
    save "$occ/OTUS_W`w'_occ.dta", replace
}

log close
