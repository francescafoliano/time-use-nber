********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Figure 3 (all employees) and Figure F1 (graduates). Probability
*           of working from home in each OTUS wave relative to March 2023,
*           men and women, with 95% confidence intervals.
* Input   : data/OTUS_mainlong_final.dta
* Output  : figures/fig3.png/.pdf, figures/figF1.png/.pdf;
*           tables/fig3_figF1.xls (estimates)
* Assumptions:
*   - Linear probability model for WFH (all paid work at home vs at least 4
*     hours away) on wave dummies, female and female x wave dummies, and
*     controls (incl. 2-digit SOC with missing SOC as its own category, and
*     region); diary weights (aweights); robust SEs.
*   - Men: wave coefficients; women: wave + female x wave (lincom).
*   - Baseline March 2023 (wave 6), so that the comparison with the other
*     March waves is not affected by seasonality.
********************************************************************************

capture log close
log using "../log/fig3_figF1.log", replace text
clear all
set more off

glo data   "../data"
glo fig    "../figures"
glo tables "../tables"

local cm "42 120 214"
local cw "27 160 90"

local covs "age1-age4 i.region mincome_1-mincome_11 single child1-child3 ed1-ed3 healthcond housetenure hhsize1-hhsize4 hhsize_missing workhours1-workhours3 spousewft-spousewno ethn1 i.soc2dig"

use "$data/OTUS_mainlong_final.dta", clear
tempname pg
tempfile wv
postfile `pg' str5 smp byte wave byte female double(b se) long n using `wv'
foreach s in all grad {
    preserve
    if "`s'"=="grad" keep if ed1==1
    qui reg wfh4h i.female##ib6.wave `covs' [aw=dia_wt_a], robust
    local n = e(N)
    forvalues k = 1/9 {
        if `k'==6 {
            post `pg' ("`s'") (`k') (0) (0) (0) (`n')
            post `pg' ("`s'") (`k') (1) (0) (0) (`n')
            continue
        }
        qui lincom `k'.wave
        post `pg' ("`s'") (`k') (0) (r(estimate)) (r(se)) (`n')
        qui lincom `k'.wave + 1.female#`k'.wave
        post `pg' ("`s'") (`k') (1) (r(estimate)) (r(se)) (`n')
    }
    restore
}
postclose `pg'
use `wv', clear
gen double lo = b - 1.96*se
gen double hi = b + 1.96*se
format b se lo hi %6.3f
list, sepby(smp) noobs
export excel using "$tables/fig3_figF1.xls", firstrow(variables) replace

gen double y = 10 - wave + cond(female==1, -0.15, 0.15)
local yl `"9 "Apr 2020" 8 "Sep 2020" 7 "Mar 2021" 6 "Mar 2022" 5 "Nov 2022" 4 "Mar 2023" 3 "Sep 2023" 2 "Mar 2024" 1 "Mar 2025""'
foreach s in all grad {
    twoway (scatteri 9.5 -.25 9.5 .35 6.5 .35 6.5 -.25 9.5 -.25, recast(area) color(gs14) lwidth(none)) ///
           (rcap lo hi y if smp=="`s'" & female==0, horizontal lcolor("`cm'") lwidth(medthin) msize(small)) ///
           (scatter y b if smp=="`s'" & female==0, msymbol(T) mcolor("`cm'"))                           ///
           (rcap lo hi y if smp=="`s'" & female==1, horizontal lcolor("`cw'") lwidth(medthin) msize(small)) ///
           (scatter y b if smp=="`s'" & female==1, msymbol(T) mcolor("`cw'")),                          ///
        graphregion(color(white)) plotregion(color(white))                                              ///
        ylabel(`yl', angle(0) labsize(small) noticks nogrid) yscale(range(0.5 9.6))                     ///
        xlabel(-.2(.1).3, format(%3.1f) labsize(small) grid glcolor(gs14)) xscale(range(-.25 .35))       ///
        xline(0, lcolor("190 30 45") lpattern(dash)) ytitle("")                                        ///
        xtitle("Difference relative to March 2023", size(small))                                     ///
        text(9.35 .33 "Pandemic restrictions", place(w) size(vsmall) color(gs7))                         ///
        legend(order(3 "Men" 5 "Women") rows(1) size(small) region(lcolor(white)) position(6))           ///
        xsize(6.5) ysize(5)
    local fn = cond("`s'"=="all", "fig3", "figF1")
    graph export "$fig/`fn'.png", width(2400) replace
    graph export "$fig/`fn'.pdf", replace
}

log close
