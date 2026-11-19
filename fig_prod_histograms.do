********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 4 November 2026
* Author  : F. Foliano (figure code prepared with Claude)
* Purpose : Figures C1 and C2 (Appendix C): weighted distributions of
*           self-reported productivity (C1) and instantaneous enjoyment (C2)
*           of work episodes, remote vs workplace, by sex, all employees and
*           graduates. Redrawn on the REGRESSION SAMPLE of Figure 6 / Table D3
*           (estimation sample of the corresponding model in
*           reg_prod_episode_all_w.do: respondents with a valid SOC code,
*           non-missing covariates, at least 4 hours of paid work).
*           Replaces the commented-out histogram block of
*           reg_prod_episode_all_w.do (histo_prodmf_w.png, histo_enjallgr_w.png),
*           which used all episodes with non-missing productivity.
*   -> figures/fig_C1_prod_hist.png/.pdf, fig_C2_enj_hist.png/.pdf
* Assumptions:
*   - Distributions weighted by the diary weight dia_wt_a, rounded to an
*     integer and used as frequency weights (twoway histogram accepts only
*     fweights); same rounding as in the regressions.
*   - Productivity sample = e(sample) of the OLS productivity model (col 1);
*     enjoyment sample = e(sample) of the OLS enjoyment model (col 5), for
*     all employees and separately for graduates.
*   - schemepack (white_tableau) is not required: the look is reproduced
*     with explicit graph options.
********************************************************************************

capture log close
log using "../log/fig_prod_histograms.log", replace text
clear all
set more off

local test 0
local tp ""
if `test' == 1 local tp "test_"

glo data "../data"
glo fig  "../figures"

use "$data/data_prod", clear
drop if prod==.
replace prod=round(prod)
replace prod=6-prod
gen f_wfh=female*wfh4h
replace enj=round(enj)
replace dia_wt_a=round(dia_wt_a)

if `test' == 1 {
    set seed 20261104
    sample 50
}
local X "age1-age4 mincome_1-mincome_11 single child1-child3 ed1-ed3 totwork healthcond hhsize1-hhsize_missing ethn1 publicsector supervise i.soc2dig i.wave i.region"

foreach y in prod enj {
    qui reg `y' female wfh4h f_wfh `X' [pw=dia_wt_a], robust
    gen byte s_`y'_all = e(sample)
    qui reg `y' female wfh4h f_wfh `X' if ed1==1 [pw=dia_wt_a], robust
    gen byte s_`y'_grad = e(sample)
}
label define pr 1 "<70%" 2 "70-79%" 3 "80-89%" 4 "90-99%" 5 "100%"

foreach y in prod enj {
    foreach s in all grad {
        di _n "`y' `s': episodes by sex (0 men, 1 women) and WFH"
        tab female wfh4h if s_`y'_`s'
    }
}

local gopts graphregion(color(white)) plotregion(color(white))          ///
            ylabel(, angle(0) labsize(small) grid glpattern(dot) glcolor(gs10)) ///
            ytitle("Percent", size(small))

foreach y in prod enj {
    if "`y'"=="prod" {
        local xt "Self-reported productivity"
        local xl `"xlabel(1 "<70%" 2 "70-79%" 3 "80-89%" 4 "90-99%" 5 "100%", labsize(vsmall) grid glpattern(dot) glcolor(gs10))"'
    }
    else {
        local xt "Instantaneous enjoyment (1 = lowest, 7 = highest)"
        local xl `"xlabel(1(1)7, labsize(small) grid glpattern(dot) glcolor(gs10))"'
    }
    local glist ""
    foreach s in all grad {
        foreach g in 1 0 {
            local sx = cond(`g'==1, "Women", "Men")
            local sl = cond("`s'"=="all", "All", "Graduates")
            twoway (hist `y' if s_`y'_`s' & wfh4h==1 & female==`g' [fw=dia_wt_a], ///
                        discrete width(1) percent color(blue%40) lcolor(blue%60))   ///
                   (hist `y' if s_`y'_`s' & wfh4h==0 & female==`g' [fw=dia_wt_a], ///
                        discrete width(1) percent color(red%40) lcolor(red%60)),    ///
                `gopts' `xl' xtitle("`xt'", size(small))                          ///
                legend(order(1 "Remote working" 2 "Workplace") cols(2) pos(6))    ///
                subtitle("`sl' - `sx'") name(h_`y'_`s'_`g', replace)
            local glist "`glist' h_`y'_`s'_`g'"
        }
    }
    local fn = cond("`y'"=="prod", "fig_C1_prod_hist", "fig_C2_enj_hist")
    grc1leg `glist', xcommon ycommon cols(2) rows(2) graphregion(color(white))
    graph display, xsize(7.5) ysize(5)
    graph export "$fig/`tp'`fn'.png", width(2400) replace
    graph export "$fig/`tp'`fn'.pdf", replace
}

log close
