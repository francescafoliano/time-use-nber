********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Minutes in an activity in each clock hour on days spent working
*           from home and on-site (equation 2), with the WFH difference, its
*           pointwise 95% confidence interval and a simultaneous 95% band:
*             Figure 4   paid work, all employees
*             Figure E1  sleep, all employees
*             Figure E2  travel, all employees
*             Figure F2  paid work, graduates
* Input   : data/OTUS_houract.dta, data/OTUS_daystruct.dta (data5_timing.do)
* Output  : figures/fig4, figE1, figE2, figF2 (.png/.pdf);
*           tables/fig4_figE1_E2_F2.xls (hourly estimates, Romano-Wolf p and
*           sup-t critical values)
* Assumptions:
*   - For each clock hour h, minutes in the activity in h regressed on the
*     Table 1 specification; diary weights; robust SEs. Men: WFH; women:
*     WFH + WFH x female. WFH line = on-site mean + difference. The 24
*     hourly differences add up to the daily difference of Table 1.
*   - Simultaneous band (sup-t): b +/- c x se, c = bootstrap critical value
*     for the 48 hourly differences of a figure (24 hours x 2 sexes),
*     10,000 replications (rwolf.do); Romano-Wolf p-values for the same 48
*     differences are reported in the text for paid work.
********************************************************************************

capture log close
log using "../log/fig4_figE1_E2_F2.log", replace text
clear all
set more off
set maxvar 10000

glo data   "../data"
glo fig    "../figures"
glo tables "../tables"

if "$RWREPS" == "" global RWREPS 10000
local seed 20261109

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

local cw "42 120 214"
local ca "240 120 30"
local cd "27 160 90"

use newid hrs min_work min_sleep min_travel using "$data/OTUS_houract.dta", clear
reshape wide min_work min_sleep min_travel, i(newid) j(hrs)
merge 1:1 newid using "$data/OTUS_daystruct.dta", keep(match)
tab _merge
drop _merge
count

* hourly estimates: paid work (all, graduates), sleep and travel (all)
tempname pp
tempfile resP
postfile `pp' str5 smp str6 act byte h byte sex double(base b se) long n using `resP'
foreach k in work_all work_grad sleep_all travel_all {
    local a = substr("`k'", 1, strpos("`k'", "_") - 1)
    local s = substr("`k'", strpos("`k'", "_") + 1, .)
    forvalues h = 0/23 {
        if "`s'"=="all" qui reg min_`a'`h' wfh4h f_wfh female `X' [aw=dia_wt_a], robust
        else            qui reg min_`a'`h' wfh4h f_wfh female `X' if ed1==1 [aw=dia_wt_a], robust
        local n = e(N)
        capture drop es
        gen byte es = e(sample)
        qui sum min_`a'`h' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
        post `pp' ("`s'") ("`a'") (`h') (0) (r(mean)) (_b[wfh4h]) (_se[wfh4h]) (`n')
        qui sum min_`a'`h' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
        local bw = r(mean)
        qui lincom wfh4h + f_wfh
        post `pp' ("`s'") ("`a'") (`h') (1) (`bw') (r(estimate)) (r(se)) (`n')
    }
}
postclose `pp'
drop es

* Romano-Wolf p-values and sup-t critical values
do rwolf.do
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
foreach a in work sleep travel {
    local Y`a' ""
    forvalues h = 0/23 {
        local Y`a' "`Y`a'' min_`a'`h'"
    }
}
tempname pr pc
tempfile rw sc
postfile `pr' str8 fam str5 smp str16 var byte sex double(b_rw se_rw p_rw) long n_rw using `rw'
postfile `pc' str8 fam str5 smp double crit long nvalid using `sc'
runfam, fam(work)   smp(all)  ys(`Ywork')   xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
runfam, fam(work)   smp(grad) ys(`Ywork')   xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
runfam, fam(sleep)  smp(all)  ys(`Ysleep')  xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
runfam, fam(travel) smp(all)  ys(`Ytravel') xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
postclose `pr'
postclose `pc'

use `rw', clear
gen str6 act = fam
gen byte h = real(substr(var, strlen(act) + 5, .))
keep act smp h sex p_rw
tempfile p
save `p'
use `sc', clear
rename fam act
list, noobs
tempfile cv
save `cv'

use `resP', clear
merge 1:1 act smp h sex using `p'
assert _merge == 3
drop _merge
merge m:1 act smp using `cv', keepusing(crit)
assert _merge == 3
drop _merge
gen wfh  = base + b
gen lo   = b - 1.96*se
gen hi   = b + 1.96*se
gen slo  = b - crit*se
gen shi  = b + crit*se
sort act smp sex h
format base b se wfh lo hi slo shi crit %9.3f
format p_rw %6.4f
export excel using "$tables/fig4_figE1_E2_F2.xls", firstrow(variables) replace

gen byte sig_simul = (slo > 0 | shi < 0)
list smp act sex h b se crit p_rw if sig_simul | p_rw < .10, sepby(smp act sex) noobs

local fn_work_all   "fig4"
local fn_sleep_all  "figE1"
local fn_travel_all "figE2"
local fn_work_grad  "figF2"
foreach k in work_all sleep_all travel_all work_grad {
    local a = substr("`k'", 1, strpos("`k'", "_") - 1)
    local s = substr("`k'", strpos("`k'", "_") + 1, .)
    local gl ""
    foreach g in 1 0 {
        local sx = cond(`g'==1, "Women", "Men")
        twoway (rarea slo shi h if smp=="`s'" & act=="`a'" & sex==`g', color("`cd'%20") lwidth(none)) ///
               (rarea lo hi h if smp=="`s'" & act=="`a'" & sex==`g', color("`cd'%60") lwidth(none))   ///
               (line wfh h if smp=="`s'" & act=="`a'" & sex==`g', lcolor("`cw'") lwidth(medthick))    ///
               (line base h if smp=="`s'" & act=="`a'" & sex==`g', lcolor("`ca'") lwidth(medthick)),  ///
            graphregion(color(white)) plotregion(color(white))                                     ///
            ylabel(, angle(0) labsize(small) glcolor(gs14)) yline(0, lcolor(gs8) lwidth(thin))     ///
            xlabel(0(2)22, labsize(small)) xscale(range(0 23))                                    ///
            xtitle("Hour of the day", size(small)) ytitle("Minutes in the hour", size(small))     ///
            subtitle("`sx'", size(medsmall))                                                       ///
            legend(order(3 "Working from home" 4 "Working away from home"                          ///
                         2 "Difference: 95% CI" 1 "95% simultaneous band")                         ///
                   rows(1) size(small) region(lcolor(white)) position(6))                         ///
            name(p_`g', replace)
        local gl "`gl' p_`g'"
    }
    grc1leg `gl', cols(2) ycommon graphregion(color(white))
    graph display, xsize(8) ysize(4)
    graph export "$fig/`fn_`k''.png", width(2400) replace
    graph export "$fig/`fn_`k''.pdf", replace
}

log close
