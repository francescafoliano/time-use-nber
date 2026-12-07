********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Time in the main activities on days spent working from home and
*           on-site, November 2022 - March 2025 (equation 1):
*             Table 1   all employees: on-site mean, WFH difference (robust
*                       SE, Romano-Wolf p), % of the on-site mean
*             Table F1  the same for graduates
*             Table C1a full estimates, all employees
*             Table C1b full estimates, graduates
*             Table D1  full estimates, diaries with an occupation code
* Input   : data/OTUS_mainlong_final.dta
* Output  : tables/table1_F1.xls (Tables 1 and F1), tables/tableC1a.xls,
*           tables/tableC1b.xls, tables/tableD1.xls
* Assumptions:
*   - Sample: weekday diaries of employees with at least 4 hours of paid
*     work, all at home or at least 4 hours away (wfh4h non-missing), waves
*     5-9.
*   - OLS of minutes in each activity on WFH, female, WFH x female and
*     controls (incl. 2-digit SOC with missing SOC as its own category,
*     region and wave dummies); diary weights (aweights); robust SEs.
*   - Men: coefficient on WFH; women: WFH + WFH x female (lincom).
*   - On-site mean: weighted mean of the outcome among on-site diaries of
*     the same sex in the estimation sample.
*   - Romano-Wolf p-values: 10 activities x 2 sexes, 10,000 bootstrap
*     replications (rwolf.do).
********************************************************************************

capture log close
log using "../log/table1_C1_D1_F1.log", replace text
clear all
set more off
set maxvar 10000

glo data   "../data"
glo tables "../tables"

if "$RWREPS" == "" global RWREPS 10000
local seed 20261109

local XC "ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"
local X  "i.wave female `XC'"
local Y "eptime1 eptime2 eptime5 eptime6 eptime7 eptime8 eptime9 eptime10 eptime11 totwork"

use "$data/OTUS_mainlong_final.dta", clear
keep if wave > 4
gen f_wfh = wfh4h*female
label var f_wfh "WFH x Female"

* Tables 1 and F1: on-site means and WFH differences
tempname pf
tempfile res
postfile `pf' str5 smp str8 var byte sex double(base b se) long n using `res'
foreach s in all grad {
    foreach y of local Y {
        if "`s'"=="all" qui reg `y' wfh4h f_wfh `X' [aw=dia_wt_a], robust
        else            qui reg `y' wfh4h f_wfh `X' if ed1==1 [aw=dia_wt_a], robust
        local n = e(N)
        capture drop es
        gen byte es = e(sample)
        qui sum `y' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
        post `pf' ("`s'") ("`y'") (0) (r(mean)) (_b[wfh4h]) (_se[wfh4h]) (`n')
        qui sum `y' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
        local bw = r(mean)
        qui lincom wfh4h + f_wfh
        post `pf' ("`s'") ("`y'") (1) (`bw') (r(estimate)) (r(se)) (`n')
    }
}
postclose `pf'

* Romano-Wolf adjusted p-values
do rwolf.do
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar i.wave `XC'
local xs "wfh_m wfh_w female `r(varlist)'"
tempname pr pc
tempfile rw sc
postfile `pr' str8 fam str5 smp str8 var byte sex double(b_rw se_rw p_rw) long n_rw using `rw'
postfile `pc' str8 fam str5 smp double crit long nvalid using `sc'
foreach s in all grad {
    runfam, fam(table1) smp(`s') ys(`Y') xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
}
postclose `pr'
postclose `pc'

preserve
use `res', clear
merge 1:1 smp var sex using `rw', keepusing(p_rw)
tab _merge
assert _merge == 3
drop _merge
gen double pct = 100*b/base
label define sx 0 "Men" 1 "Women"
label values sex sx
format base b se pct %9.2f
format p_rw %6.4f
list smp var sex base b se p_rw pct n, sepby(smp var) noobs
export excel using "$tables/table1_F1.xls", firstrow(variables) replace
restore

* Tables C1a, C1b, D1: full estimates
local C1a ""
local C1b "if ed1==1"
local D1  "if soc2dig > 0"
foreach t in C1a C1b D1 {
    local opt "replace"
    foreach y of local Y {
        qui reg `y' wfh4h f_wfh `X' ``t'' [aw=dia_wt_a], robust
        qui lincom wfh4h + f_wfh
        local fwfh = r(estimate)
        local pv_fwfh = r(p)
        local se_fwfh = r(se)
        outreg2 using "$tables/table`t'.xls", ctitle("`y'") depvar ///
            adds(WFH Female, `fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
            keep(wfh4h female f_wfh) sortvar(female wfh4h f_wfh) ///
            bdec(3) tdec(3) alpha(.01, .05, .10) excel lab `opt'
        local opt "append"
    }
}

log close
