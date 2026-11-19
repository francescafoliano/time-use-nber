********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 9 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Figures 4a/4b (paid work), F1 (sleep) and F2 (travel): hourly
*           minutes on days working from home and away from home, and the
*           WFH difference with two bands:
*             - pointwise 95% confidence interval (b +/- 1.96 se), as before;
*             - simultaneous 95% band (sup-t; Montiel Olea and Plagborg-
*               Moller, 2019): b +/- c se, with c the bootstrap critical
*               value of the family (24 hours x 2 sexes) from
*               robust_rwolf_fast.do. Hours where the simultaneous band
*               excludes zero are significant after allowing for testing all
*               48 hourly differences of the figure.
*   -> figures/fig4a_work_bands, fig4b_work_bands_grad, figF1_sleep_bands,
*      figF2_travel_bands (.png/.pdf)
* Assumptions:
*   - Inputs: tables/app_timing_profiles.xls (hourly OLS estimates and
*     on-site means, appendix_timing_checks.do) and tables/robust_supt10k.xls
*     (critical values, 10,000 bootstrap replications).
*   - Same estimates as the current Figures 4, F1, F2; only the second band
*     is new.
********************************************************************************

capture log close
log using "../log/fig_timing_bands.log", replace text
clear all
set more off

glo fig    "../figures"
glo tables "../tables"

local cw "42 120 214"
local ca "240 120 30"
local cd "27 160 90"

import excel using "$tables/robust_supt10k.xls", firstrow clear
keep if inlist(fam, "fig4", "figF1", "figF2")
gen str6 act = cond(fam=="fig4", "work", cond(fam=="figF1", "sleep", "travel"))
keep act smp crit
list, noobs
tempfile cv
save `cv'

import excel using "$tables/app_timing_profiles.xls", firstrow clear
keep if inlist(act, "work", "sleep", "travel")
merge m:1 act smp using `cv'
tab _merge
assert _merge == 3
drop _merge
expand 2
bys smp act h: gen byte female = _n - 1
gen base = cond(female==1, basew, basem)
gen b    = cond(female==1, bw, bm)
gen se   = cond(female==1, sw, sm)
gen wfh  = base + b
gen lo   = b - 1.96*se
gen hi   = b + 1.96*se
gen slo  = b - crit*se
gen shi  = b + crit*se

gen byte sig_simul = (slo > 0 | shi < 0)
list smp act female h b se crit if sig_simul, sepby(smp act female) noobs

local fn_work_all    "fig4a_work_bands"
local fn_work_grad   "fig4b_work_bands_grad"
local fn_sleep_all   "figF1_sleep_bands"
local fn_travel_all  "figF2_travel_bands"
foreach k in work_all work_grad sleep_all travel_all {
    local a = substr("`k'", 1, strpos("`k'", "_") - 1)
    local s = substr("`k'", strpos("`k'", "_") + 1, .)
    local gl ""
    foreach g in 1 0 {
        local sx = cond(`g'==1, "Women", "Men")
        twoway (rarea slo shi h if smp=="`s'" & act=="`a'" & female==`g', color("`cd'%20") lwidth(none)) ///
               (rarea lo hi h if smp=="`s'" & act=="`a'" & female==`g', color("`cd'%60") lwidth(none))   ///
               (line wfh h if smp=="`s'" & act=="`a'" & female==`g', lcolor("`cw'") lwidth(medthick))    ///
               (line base h if smp=="`s'" & act=="`a'" & female==`g', lcolor("`ca'") lwidth(medthick)),  ///
            graphregion(color(white)) plotregion(color(white))                                        ///
            ylabel(, angle(0) labsize(small) glcolor(gs14)) yline(0, lcolor(gs8) lwidth(thin))        ///
            xlabel(0(2)22, labsize(small)) xscale(range(0 23))                                       ///
            xtitle("Hour of the day", size(small)) ytitle("Minutes in the hour", size(small))        ///
            subtitle("`sx'", size(medsmall))                                                          ///
            legend(order(3 "Working from home" 4 "Working away from home"                             ///
                         2 "Difference: 95% CI" 1 "95% simultaneous band")                            ///
                   rows(1) size(small) region(lcolor(white)) position(6))                            ///
            name(p_`g', replace)
        local gl "`gl' p_`g'"
    }
    grc1leg `gl', cols(2) ycommon graphregion(color(white))
    graph display, xsize(8) ysize(4)
    graph export "$fig/`fn_`k''.png", width(2400) replace
    graph export "$fig/`fn_`k''.pdf", replace
}

log close
