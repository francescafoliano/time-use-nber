********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Figure 1. Proportion of APS respondents in work working mainly or
*           partly from home, bi-monthly, January 2012 - December 2025, by
*           sex, degree, health and age.
* Input   : data/aps/aps_wfh.dta (data6_aps.do); APS household datasets
*           2024 and 2025 (SN 9451, 9599)
* Output  : figures/fig1.png/.pdf; tables/fig1.xls (plotted values)
* Assumptions:
*   - 2012-2023: person datasets; 2024-2025: household datasets (full
*     calendar years), except for health, which has no answers in the
*     household datasets: the health panel uses the person datasets up to
*     September 2024 and starts in May-June 2013 (period 9).
*   - Health problem: LIMITA==1 or LIMACT 1-2. Young: aged 40 or less.
*   - Weighted means by period and group, APS person weights (aweights).
********************************************************************************

capture log close
log using "../log/fig1.log", replace text
clear all
set more off

glo aps    "../data/aps"
glo fig    "../figures"
glo tables "../tables"

local c0 "42 120 214"
local c1 "27 160 90"

use t2 year wfh weight2 female hiqual1 age LIMITA LIMACT using "$aps/aps_wfh.dta", clear
gen byte health = (LIMITA==1) | (LIMACT>=1 & LIMACT<=2)
local tl : value label t2
gen byte src = 1

* household datasets 2024 and 2025
preserve
tempfile hh
foreach y in 24 25 {
    local sn = cond(`y'==24, "9451", "9599")
    use HOME AGE SEX HIQUAL22 REFDTE PHHWTA22 using "$aps/UKDA-`sn'-stata/stata/stata13/apsh_jd`y'_eul_phhwta22.dta", clear
    keep if HOME > 0 & AGE >= 18 & AGE <= 69
    gen d = date(REFDTE, "DMY")
    gen year = year(d)
    gen month = month(d)
    keep if year == 2000 + `y'
    if `y'==25 append using `hh'
    save `hh', replace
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
gen byte young = age <= 40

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
export excel using "$tables/fig1.xls", firstrow(variables) replace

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
graph export "$fig/fig1.png", width(2400) replace
graph export "$fig/fig1.pdf", replace

log close
