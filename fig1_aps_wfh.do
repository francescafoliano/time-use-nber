********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 12 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Figure 1 without out-of-sample predictions: bi-monthly share of APS
*           respondents in work who work mainly or partly from home, 2012 to
*           2025, by sex, degree, health and age (four panels; health to
*           September 2024, see below). 2024-2025 from the household datasets. Replaces
*           pred_paper.png from predicted wfh APS.do (earlier version), whose
*           probit predictions (pre-2020 trends extrapolated to 2020-2024) are
*           no longer shown.
*   -> figures/fig1_aps_wfh.png/.pdf, tables/fig1_aps_wfh.xls
* Assumptions:
*   - Data: data/aps/prediction.dta (APS person files as prepared for
*     predicted wfh APS.do); wfh, weight2 (person weights), t2 (bi-monthly
*     period, value-labelled), female, hiqual1 (degree), age.
*   - Groups as in predicted wfh APS.do: health problem = LIMITA==1 or
*     LIMACT in 1-2 (not available before period 9, set to missing as in the
*     original); young = aged 40 or less.
*   - Weighted means by period and group (aweights weight2), as egen wmean in
*     the original code.
********************************************************************************

capture log close
log using "../log/fig1_aps_wfh.log", replace text
clear all
set more off
glo aps    "../data/aps"
glo fig    "../figures"
glo tables "../tables"
local c0 "42 120 214"
local c1 "27 160 90"

use t2 year wfh weight2 female hiqual1 age LIMITA LIMACT using "$aps/prediction.dta", clear
gen byte health = (LIMITA==1) | (LIMACT>=1 & LIMACT<=2)
local tl : value label t2

gen byte src = 1
preserve
tempfile hh
local first 1
foreach y in 24 25 {
    local sn = cond(`y'==24, "9451", "9599")
    use HOME AGE SEX HIQUAL22 REFDTE PHHWTA22 using "$aps/UKDA-`sn'-stata/stata/stata13/apsh_jd`y'_eul_phhwta22.dta", clear
    keep if HOME > 0 & AGE >= 18 & AGE <= 69
    gen d = date(REFDTE, "DMY")
    gen year = year(d)
    gen month = month(d)
    keep if year == 2000 + `y'
    if !`first' append using `hh'
    save `hh', replace
    local first 0
}
gen byte wfh = HOME < 4
gen byte female = SEX == 2
gen byte hiqual1 = HIQUAL22 >= 1 & HIQUAL22 <= 21
rename (AGE PHHWTA22) (age weight2)
gen t2 = 6*(year - 2012) + ceil(month/2)
gen byte health = .
gen byte src = 2
keep t2 year wfh weight2 female hiqual1 age health src
save `hh', replace
restore
append using `hh'
tab year src if year >= 2023
gen byte young  = age <= 40
tempfile res
local first 1
foreach g in female hiqual1 health young {
    preserve

    if "`g'"=="health" keep if src == 1
    else               drop if src == 1 & year >= 2024
    collapse (mean) wfh [aw=weight2], by(t2 `g')
    rename `g' grp
    gen str8 by = "`g'"
    if "`g'"=="health" replace wfh = . if t2 < 9
    drop if grp == .
    if !`first' append using `res'
    save `res', replace
    local first 0
    restore
}
use `res', clear
label values t2 `tl'
export excel using "$tables/fig1_aps_wfh.xls", firstrow(variables) replace

local xl `"xlabel(1 "2012" 13 "2014" 25 "2016" 37 "2018" 49 "2020" 61 "2022" 73 "2024" 85 "2026", labsize(vsmall)) xscale(range(0 86))"'
local common `"`xl' xline(48.5, lcolor(gs10) lpattern(dash)) ylabel(0(.1).5, format(%3.1f) labsize(vsmall) angle(0) glcolor(gs14)) xtitle("") ytitle("") graphregion(color(white)) plotregion(color(white)) legend(rows(1) size(vsmall) region(lstyle(none)) position(6))"'
local k 0
foreach g in female hiqual1 health young {
    local ++k
    local l0 : word `k' of "Men" "Non-graduates" "No health problems" "Age 41+"
    local l1 : word `k' of "Women" "Graduates" "Health problems" "Age 18-40"
    local tt : word `k' of "By sex" "By degree" "By health" "By age"
    twoway (scatter wfh t2 if by=="`g'" & grp==0, ms(S) msize(small) mcolor("`c0'%70")) ///
           (scatter wfh t2 if by=="`g'" & grp==1, ms(S) msize(small) mcolor("`c1'%70")), ///
        `common' legend(order(1 "`l0'" 2 "`l1'")) subtitle("`tt'", size(small)) name(p`k', replace)
}
graph combine p1 p2 p3 p4, ycommon rows(2) cols(2) imargin(small) graphregion(color(white)) name(f1, replace)
graph display f1, xsize(6.5) ysize(5.2)
graph export "$fig/fig1_aps_wfh.png", width(2400) replace
graph export "$fig/fig1_aps_wfh.pdf", replace

use `res', clear
keep if by == "female"
gen year = 2012 + floor((t2 - 1)/6)
tabstat wfh, by(year) format(%5.3f)
log close
