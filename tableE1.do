********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Table E1. Minutes in each activity in five parts of the day on
*           days spent working from home and on-site, all employees.
* Input   : data/OTUS_houract.dta, data/OTUS_daystruct.dta (data5_timing.do)
* Output  : tables/tableE1.xls (on-site mean, WFH difference, robust SE,
*           Romano-Wolf p, by activity, part of the day and sex)
* Assumptions:
*   - Parts of the day: 1 = 06:00-09:00, 2 = 09:00-12:00, 3 = 12:00-14:00,
*     4 = 14:00-18:00, 5 = 18:00-22:00.
*   - Leisure excludes time "on a work break" (shown separately).
*   - Specification of Table 1; diary weights; robust SEs. Men: WFH; women:
*     WFH + WFH x female.
*   - Romano-Wolf p-values: 11 activities x 5 parts of the day x 2 sexes,
*     10,000 bootstrap replications (rwolf.do); activities reported in fewer
*     than 10 diaries in a part of the day are not tested.
********************************************************************************

capture log close
log using "../log/tableE1.log", replace text
clear all
set more off
set maxvar 10000

glo data   "../data"
glo tables "../tables"

if "$RWREPS" == "" global RWREPS 10000
local seed 20261109

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"
local A "work travel sleep pcare unpaid care leisx brk tv well oth"

use "$data/OTUS_houract.dta", clear
gen byte win = .
replace win = 1 if inrange(hrs, 6, 8)
replace win = 2 if inrange(hrs, 9, 11)
replace win = 3 if inrange(hrs, 12, 13)
replace win = 4 if inrange(hrs, 14, 17)
replace win = 5 if inrange(hrs, 18, 21)
gen min_leisx = min_leis - min_brk
keep if win < .
collapse (sum) min_work min_sleep min_pcare min_travel min_unpaid min_care min_tv min_leisx min_brk min_well min_oth, by(newid win)
reshape wide min_*, i(newid) j(win)
merge 1:1 newid using "$data/OTUS_daystruct.dta", keep(match)
tab _merge
drop _merge

local Y ""
foreach a of local A {
    forvalues j = 1/5 {
        local Y "`Y' min_`a'`j'"
    }
}

tempname pf
tempfile res
postfile `pf' str12 var byte sex double(base b se) long n using `res'
foreach y of local Y {
    qui reg `y' wfh4h f_wfh female `X' [aw=dia_wt_a], robust
    local n = e(N)
    capture drop es
    gen byte es = e(sample)
    qui sum `y' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
    post `pf' ("`y'") (0) (r(mean)) (_b[wfh4h]) (_se[wfh4h]) (`n')
    qui sum `y' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
    local bw = r(mean)
    qui lincom wfh4h + f_wfh
    post `pf' ("`y'") (1) (`bw') (r(estimate)) (r(se)) (`n')
}
postclose `pf'
drop es

do rwolf.do
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
tempname pr pc
tempfile rw sc
postfile `pr' str8 fam str5 smp str12 var byte sex double(b_rw se_rw p_rw) long n_rw using `rw'
postfile `pc' str8 fam str5 smp double crit long nvalid using `sc'
runfam, fam(tableE1) smp(all) ys(`Y') xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
postclose `pr'
postclose `pc'

use `res', clear
merge 1:1 var sex using `rw', keepusing(p_rw)
tab _merge
drop _merge
gen str6 act  = substr(var, 5, strlen(var) - 5)
gen byte part = real(substr(var, -1, 1))
label define part 1 "06:00-09:00" 2 "09:00-12:00" 3 "12:00-14:00" 4 "14:00-18:00" 5 "18:00-22:00"
label values part part
label define sx 0 "Men" 1 "Women"
label values sex sx
order act part sex base b se p_rw n
drop var
format base b se %9.1f
format p_rw %6.4f
list, sepby(act) noobs
export excel using "$tables/tableE1.xls", firstrow(variables) replace

log close
