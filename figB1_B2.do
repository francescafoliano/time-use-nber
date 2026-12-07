********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Figure B1 (self-reported productivity) and Figure B2 (enjoyment)
*           of work episodes, March 2024 and March 2025: weighted
*           distributions on days spent working from home and on-site, men
*           and women, all employees and graduates.
* Input   : data/data_prod.dta (data4_productivity.do)
* Output  : figures/figB1.png/.pdf, figures/figB2.png/.pdf
* Assumptions:
*   - Sample: estimation sample of the OLS productivity (B1) and enjoyment
*     (B2) models, all work episodes incl. respondents without an
*     occupation code, all employees and graduates.
*   - Diary weights rounded to integers and used as frequency weights
*     (twoway histogram accepts only fweights).
********************************************************************************

capture log close
log using "../log/figB1_B2.log", replace text
clear all
set more off

glo data "../data"
glo fig  "../figures"

use "$data/data_prod.dta", clear
drop if prod==.
replace prod=round(prod)
replace prod=6-prod
gen f_wfh=female*wfh4h
replace enj=round(enj)
replace dia_wt_a=round(dia_wt_a)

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
    local fn = cond("`y'"=="prod", "figB1", "figB2")
    grc1leg `glist', xcommon ycommon cols(2) rows(2) graphregion(color(white))
    graph display, xsize(7.5) ysize(5)
    graph export "$fig/`fn'.png", width(2400) replace
    graph export "$fig/`fn'.pdf", replace
}

log close
