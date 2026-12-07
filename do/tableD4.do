********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Table D4. Travel to or from paid work and other travel on days
*           spent working from home and on-site, September 2023 - March 2025.
* Input   : data/OTUS_W*_secenjlong_final.dta, data/OTUS_mainlong_final.dta
* Output  : tables/tableD4.xls (on-site mean, WFH difference, robust SE,
*           conventional and Romano-Wolf p, by outcome and sex)
* Assumptions:
*   - Detailed travel codes exist only from wave 7 (September-October
*     2023): code 106 = travel to or from paid work (incl. conferences and
*     clients), codes 107-111 = other travel. Minutes = 5 x slots.
*   - Total travel equals eptime5 of OTUS_mainlong_final (checked).
*   - Specification of Table 1; diary weights; robust SEs. Men: WFH;
*     women: WFH + WFH x female.
*   - Romano-Wolf p-values: 3 outcomes x 2 sexes, 10,000 bootstrap
*     replications (rwolf.do).
********************************************************************************

capture log close
log using "../log/tableD4.log", replace text
clear all
set more off

if "$RWREPS" == "" global RWREPS 10000
local seed 20261113
glo data   "../data"
glo tables "../tables"

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

use id wave act m_ using "$data/OTUS_W1_secenjlong_final.dta", clear
forvalues w = 2/9 {
    append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_)
}
egen newid = group(id wave)
keep if wave >= 7
gen double tr_work  = 5*(m_ == 106)
gen double tr_other = 5*inrange(m_, 107, 111)
gen double tr_all   = 5*(m_ == 18 | inrange(m_, 106, 111))
collapse (sum) tr_work tr_other tr_all, by(newid)
label var tr_work  "Travel to or from paid work (minutes)"
label var tr_other "Other travel (minutes)"
label var tr_all   "All travel (minutes)"
tempfile tr
save `tr'

use "$data/OTUS_mainlong_final.dta", clear
keep if wave >= 7 & wfh4h < .
merge 1:1 newid using `tr', keep(master match)
tab _merge
assert _merge == 3
drop _merge
count

gen double dchk = abs(tr_all - eptime5)
sum dchk
assert dchk < 0.01
drop dchk
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female

local Y "tr_all tr_work tr_other"

table (female) (wfh4h) [aw=dia_wt_a], statistic(mean tr_all tr_work tr_other) nformat(%6.1f)
tempname pf
tempfile res
postfile `pf' str8 var byte sex double(base b se p) long n using `res'
foreach y of local Y {
    qui reg `y' wfh_m wfh_w female `X' [pw=dia_wt_a], vce(robust)
    capture drop es
    gen byte es = e(sample)
    local n = e(N)
    foreach v in m w {
        local sx = cond("`v'"=="m", 0, 1)
        local b  = _b[wfh_`v']
        local se = _se[wfh_`v']
        local p  = 2*ttail(e(df_r), abs(`b'/`se'))
        qui sum `y' if es & wfh4h==0 & female==`sx' [aw=dia_wt_a]
        post `pf' ("`y'") (`sx') (r(mean)) (`b') (`se') (`p') (`n')
    }
}
postclose `pf'

do rwolf.do
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
tempname pr pc
tempfile rw sc
postfile `pr' str8 fam str5 smp str8 var byte sex double(b_rw se_rw p_rw) long n_rw using `rw'
postfile `pc' str8 fam str5 smp double crit long nvalid using `sc'
runfam, fam(tableD4) smp(all) ys(`Y') xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
postclose `pr'
postclose `pc'

use `res', clear
merge 1:1 var sex using `rw', keepusing(p_rw)
tab _merge
assert _merge == 3
drop _merge
gen double pct = 100*b/base
label define sx 0 "Men" 1 "Women"
label values sex sx
format base b se pct %9.2f
format p p_rw %6.4f
list var sex base b se pct p p_rw n, sepby(var) noobs
export excel using "$tables/tableD4.xls", firstrow(variables) replace

log close
