********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 5 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Figures 5a/5b: instantaneous enjoyment by activity, men and women,
*           all employees (5a) and graduates (5b), Nov 2022 - Mar 2025,
*           estimated as in equation (3): episode-level enjoyment on activity
*           dummies (base: sleeping and personal care), episode length and
*           individual fixed effects. Replaces the figure part of
*           reg_enj_episode_all_w.do (enj_2224_W.png, enj_2224gr_w.png), which
*           (i) did not control for episode length and (ii) included diaries
*           with less than 4 hours of paid work.
*           Also reports the test of working from home = working away from home.
*   -> figures/fig5a_enjoyment_all.png/.pdf, fig5b_enjoyment_grad.png/.pdf;
*      tables/fig5_enjoyment.xls
* Assumptions:
*   - Episodes rebuilt as in data_final_enj_sec.do: consecutive 5-minute slots
*     with the same main activity code (m_) within a diary; episode enjoyment
*     = mean of the slot values; episode length = 5 x number of slots (hours).
*   - Activity groups from groupsons.csv (1 sleep, 2 personal care, 3 work
*     away from home, 4 work from home, 5 travel, 6 unpaid work, 7 unpaid
*     care, 8 TV, 9 leisure, 10 wellbeing/fitness); other groups dropped;
*     sleep and personal care pooled as the baseline.
*   - Sample: weekday diaries of employees with at least 4 hours of paid
*     work (wfh4h non-missing), waves 5-9.
*   - xtreg, fe with diary weights (aweights, constant within respondent)
*     and SEs clustered by respondent; separately for men and women.
********************************************************************************

capture log close
log using "../log/fig5_enjoyment.log", replace text
clear all
set more off

glo data   "../data"
glo fig    "../figures"
glo tables "../tables"

local cm "42 120 214"
local cw "27 160 90"

import delimited "$data/groupsons.csv", clear encoding(latin1)
keep m_ group
tempfile g
save `g'
local first 1
foreach w in 1 2 3 4 5 6 7 8 9 {
    if `first' use id wave act m_ enj using "$data/OTUS_W`w'_secenjlong_final.dta", clear
    else       append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_ enj)
    local first 0
}
egen newid = group(id wave)
keep if wave >= 5
sort newid act
by newid: gen ep = sum(_n==1 | m_ != m_[_n-1])
collapse (mean) enj m_ (count) nslots=act, by(newid ep)
gen len = 5*nslots/60
label var len "Episode length (hours)"
merge m:1 m_ using `g', keep(master match) nogen
rename group group_m
merge m:1 newid using "$data/OTUS_mainlong_final.dta", keepusing(wfh4h female ed1 dia_wt_a) keep(match) nogen
keep if wfh4h < .
keep if inrange(group_m,1,10) & enj < .
gen byte g = group_m
replace g = 1 if g == 2
label define g 1 "Sleeping and personal care" 3 "Working away from home" 4 "Working from home" ///
               5 "Travelling" 6 "Unpaid work" 7 "Unpaid care" 8 "Watching TV" 9 "Leisure" 10 "Wellbeing/fitness"
label values g g
tab g female

xtset newid
tempname pf
tempfile res
postfile `pf' str5 smp byte female byte g double(b se) double(dwfh sewfh pwfh) long(n ng) using `res'
foreach s in all grad {
    forvalues f = 0/1 {
        if "`s'"=="all" qui xtreg enj i.g len if female==`f' [aw=dia_wt_a], fe vce(cluster newid)
        else            qui xtreg enj i.g len if female==`f' & ed1==1 [aw=dia_wt_a], fe vce(cluster newid)
        local n = e(N)
        local ng = e(N_g)
        qui lincom 4.g - 3.g
        local d = r(estimate)
        local sd = r(se)
        local p = r(p)
        foreach k in 3 4 5 6 7 8 9 10 {
            post `pf' ("`s'") (`f') (`k') (_b[`k'.g]) (_se[`k'.g]) (`d') (`sd') (`p') (`n') (`ng')
        }
        di "`s' female=`f': WFH - away = " %6.3f `d' " (" %5.3f `sd' "), p = " %6.4f `p' "; length coef " %6.3f _b[len] "; N=`n'"
    }
}
postclose `pf'
use `res', clear
format b se dwfh sewfh %6.3f
export excel using "$tables/fig5_enjoyment.xls", firstrow(variables) replace

gen double lo = b - 1.96*se
gen double hi = b + 1.96*se
gen double y  = 11 - g + cond(female==1, 0.15, -0.15)
local yl `"8 "Working away from home" 7 "Working from home" 6 "Travelling" 5 "Unpaid work" 4 "Unpaid care" 3 "Watching TV" 2 "Leisure" 1 "Wellbeing/fitness""'
foreach s in all grad {
    local fn = cond("`s'"=="all","fig5a_enjoyment_all","fig5b_enjoyment_grad")
    twoway (rcap lo hi y if smp=="`s'" & female==1, horizontal lcolor("`cw'") msize(small))  ///
           (scatter y b if smp=="`s'" & female==1, msymbol(O) mcolor("`cw'"))              ///
           (rcap lo hi y if smp=="`s'" & female==0, horizontal lcolor("`cm'") msize(small))  ///
           (scatter y b if smp=="`s'" & female==0, msymbol(O) mcolor("`cm'")),             ///
        graphregion(color(white)) plotregion(color(white))                                  ///
        ylabel(`yl', angle(0) labsize(small) noticks nogrid) yscale(range(0.5 8.5)) ytitle("") ///
        xlabel(-.6(.3)1.5, format(%3.1f) labsize(small) grid glcolor(gs14))                  ///
        xline(0, lcolor("190 30 45") lpattern(dash))                                        ///
        xtitle("Difference in enjoyment relative to sleeping and personal care (1-7 scale)", size(small)) ///
        legend(order(2 "Women" 4 "Men") rows(1) size(small) region(lcolor(white)) position(6)) ///
        xsize(7) ysize(4.5)
    graph export "$fig/`fn'.png", width(2400) replace
    graph export "$fig/`fn'.pdf", replace
}

log close
