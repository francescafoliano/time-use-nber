********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Work episodes with self-perceived productivity and instantaneous
*           enjoyment, OTUS waves 8 and 9 (March 2024, March 2025).
* Input   : data/OTUS_W8_2024_prod.csv, data/OTUS_W9_2025_prod.csv,
*           data/occ/OTUS_W*_occ.dta, data/groupsons.dta
* Output  : data/data_prod.dta (one row per work episode)
* Assumptions:
*   - Episode = consecutive 5-minute slots with the same main activity code
*     within a diary; productivity and enjoyment are the means over the
*     slots of the episode. Only paid work episodes (groups 3 and 4) kept.
*   - newid is numbered within each wave, so a diary is identified by
*     (newid, wave).
*   - WFH and SOC defined as in data2_diaries.do.
********************************************************************************

capture log close
log using "../log/data4_productivity.log", replace text
clear all
set more off
set maxvar 10000

glo data "../data"

use "$data/groupsons.dta", clear
tempfile groups
save `groups'

tempfile prod
foreach x in 8 9 {
    local f = cond(`x'==8, "OTUS_W8_2024", "OTUS_W9_2025")
    import delimited "$data/`f'_prod.csv", clear
    gen wave=`x'
    drop s2_* s3_* s4_* s5_* *_s?
    qui ds, has(type string)
    local s `r(varlist)'
    foreach v of local s {
        destring `v', replace
    }

    merge 1:1 serial using "$data/occ/OTUS_W`x'_occ.dta"
    tab _merge
    drop if _merge==2
    drop _merge

    include data0_covariates.do

    keep wave female age* region* child* single ed* mincome* totwork workinghometime coab-spousewno atleast4h ethn* publicsector supervise soc_2020 iqflag dia_wt_a m_* enj* prod*

    * slots 1-288 = 04:00-04:05 ... 03:55-04:00
    local c = 1
    foreach var of varlist m_0400_0405-m_0355_0400 {
        rename `var' m_`c'
        local ++c
    }
    gen id=_n
    reshape long m_ enj prod, i(id) j(act)
    egen newid=group(id wave)

    merge m:1 m_ using `groups'
    tab _merge
    drop if _merge==2
    drop _merge
    rename group group_m
    replace group_m=9999 if group_m==.

    * episodes: a new episode starts when the main activity code changes
    sort newid act
    by newid: gen newid_group = sum(_n==1 | m_!=m_[_n-1])

    keep if group_m==3 | group_m==4
    gen eptime=5
    collapse (sum) eptime (mean) enj prod m_ wave group_m workinghometime totwork female-ed3 healthcond housetenure-hhsize_missing workhours1-workhours3 dia_wt_a iqflag ethn* publicsector supervise soc_2020, by(newid newid_group)

    if `x'==9 append using `prod'
    save `prod', replace
}

gen byte wfh4h = (workinghometime == totwork) ///
    if totwork >= 240 & totwork < . & (workinghometime == totwork | totwork - workinghometime >= 240)
label var wfh4h "WFH day: all paid work at home (1) vs >= 4 hours away (0); mixed days missing"

tostring soc_2020, replace
gen soc2dig=substr(soc_2020,1,2)
destring soc2dig soc_2020, force replace
replace soc2dig=62 if soc2dig==63
replace soc2dig=0 if soc2dig==.
label var soc2dig "2-digit SOC 2020 (0 = missing)"

sort wave newid newid_group
count
tab wave wfh4h, m
save "$data/data_prod.dta", replace

log close
