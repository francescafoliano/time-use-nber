********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Table 2 (all employees) and Table F2 (graduates). Shape of the
*           working day on days spent working from home and on-site:
*           start, end and length of the working day, blocks of paid work,
*           non-work minutes within the working day by activity.
* Input   : data/OTUS_daystruct.dta (data5_timing.do)
* Output  : tables/table2_F2.xls (on-site mean, WFH difference, robust SE,
*           Romano-Wolf p, by sample, outcome and sex)
* Assumptions:
*   - Specification of Table 1: OLS on WFH, WFH x female, female and
*     controls (incl. 2-digit SOC, region and wave dummies); diary weights;
*     robust SEs. Men: WFH; women: WFH + WFH x female.
*   - Romano-Wolf p-values: 10 measures (all but start and end) x 2 sexes,
*     10,000 bootstrap replications (rwolf.do); start and end not tested.
********************************************************************************

capture log close
log using "../log/table2_F2.log", replace text
clear all
set more off
set maxvar 10000

glo data   "../data"
glo tables "../tables"

if "$RWREPS" == "" global RWREPS 10000
local seed 20261109

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"
local Y  "start end span nblk gap gunp gcare gpc gtrav gbrk gleis goth"
local YRW "span nblk gap gunp gcare gpc gtrav gbrk gleis goth"

use "$data/OTUS_daystruct.dta", clear

tempname pf
tempfile res
postfile `pf' str5 smp str6 var byte sex double(base b se) long n using `res'
foreach s in all grad {
    foreach y of local Y {
        if "`s'"=="all" qui reg `y' wfh4h f_wfh female `X' [aw=dia_wt_a], robust
        else            qui reg `y' wfh4h f_wfh female `X' if ed1==1 [aw=dia_wt_a], robust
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
drop es

do rwolf.do
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
tempname pr pc
tempfile rw sc
postfile `pr' str8 fam str5 smp str6 var byte sex double(b_rw se_rw p_rw) long n_rw using `rw'
postfile `pc' str8 fam str5 smp double crit long nvalid using `sc'
foreach s in all grad {
    runfam, fam(table2) smp(`s') ys(`YRW') xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
}
postclose `pr'
postclose `pc'

use `res', clear
merge 1:1 smp var sex using `rw', keepusing(p_rw)
tab _merge
drop _merge
label define sx 0 "Men" 1 "Women"
label values sex sx
format base b se %9.2f
format p_rw %6.4f
list smp var sex base b se p_rw n, sepby(smp var) noobs
export excel using "$tables/table2_F2.xls", firstrow(variables) replace

log close
