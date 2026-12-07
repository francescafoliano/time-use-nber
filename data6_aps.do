********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Annual Population Survey person files, January-December 2012 to
*           2023 and October 2023 - September 2024, appended: people in work
*           aged 18-69, working from home, weights and characteristics.
* Input   : data/aps/UKDA-<SN>-stata/stata/stata13/apsp_jd<yy>_eul_pwta<xx>.dta
*           (SN 7274 ... 9248), data/aps/apsp_o23s24_eul_pwta22.dta
* Output  : data/aps/aps_wfh.dta
* Assumptions:
*   - In work: HOME > 0 (the question is asked of people in work).
*   - Working from home: HOME 1-3 (own home, same grounds or building, or
*     different places with home as a base).
*   - Each file keeps the interviews of its own calendar year (the October
*     2023 - September 2024 file keeps 2024); t2 = bi-monthly period, 1 =
*     January-February 2012.
*   - Degree (hiqual1): HIQUAL11/HIQUAL15 codes 1-26, HIQUAL22 codes 1-21.
*   - Person weights: PWTA18 (2012-2019), PWTA20 (2020), PWTA22 (2021-2024).
*   - Health: LIMITA (2012) or LIMACT (from 2013), kept for Figure 1.
********************************************************************************

capture log close
log using "../log/data6_aps.log", replace text
clear all
set more off

glo aps "../data/aps"

local sn "7274 7536 7684 7928 8160 8331 8461 8632 8789 8928 9069 9248"
tempfile all
forvalues y = 2012/2024 {
    local yy = `y' - 2000
    if `y' <= 2019      local wt "PWTA18"
    else if `y' == 2020 local wt "PWTA20"
    else                local wt "PWTA22"
    if `y' <= 2014      local hq "HIQUAL11"
    else if `y' <= 2021 local hq "HIQUAL15"
    else                local hq "HIQUAL22"
    local lim = cond(`y'==2012, "LIMITA", "LIMACT")
    if `y' <= 2023 {
        local s : word `=`y'-2011' of `sn'
        local f "$aps/UKDA-`s'-stata/stata/stata13/apsp_jd`yy'_eul_`=lower("`wt'")'.dta"
    }
    else local f "$aps/apsp_o23s24_eul_pwta22.dta"

    use `wt' AGE SEX `hq' MARDY6 REFDTE HOME `lim' using "`f'", clear
    keep if HOME>0
    gen wfh=(HOME<4)
    gen single=(MARDY6==2)
    rename `wt' weight2
    gen newdate=date(REFDTE,"DMY")
    gen month=month(newdate)
    gen year=year(newdate)
    drop if year==`y'-1
    gen t2 = 6*(`y'-2012) + ceil(month/2)
    keep if AGE>=18 & AGE<=69
    rename AGE age
    gen hiqual1 = (`hq'>=1 & `hq'<=cond("`hq'"=="HIQUAL22", 21, 26))
    gen female=(SEX==2)
    keep year t2 wfh weight2 female hiqual1 age single `lim'
    if `y' > 2012 append using `all'
    save `all', replace
}
drop if year==.

forvalues t = 1/78 {
    local y = 2012 + floor((`t'-1)/6)
    local m : word `=`t'-6*(`y'-2012)' of "Jan-Feb" "Mar-Apr" "May-Jun" "Jul-Aug" "Sep-Oct" "Nov-Dec"
    label define date `t' "`m' `y'", add
}
label values t2 date
label var wfh     "Works mainly or partly from home"
label var weight2 "APS person weight"
label var hiqual1 "Degree"
label var single  "Single"
label var t2      "Bi-monthly period"

sort year t2
tab year
save "$aps/aps_wfh.dta", replace

log close
