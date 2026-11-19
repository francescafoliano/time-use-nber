********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 4 November 2026
* Author  : F. Foliano (figure code prepared with Claude)
* Purpose : Figure replacing Table 1 (time in main activities, WFH vs on-site),
*           in the style of fig_prod_coefplot.do: bars = WFH difference in
*           minutes per day, 95% CI caps, the difference as % of the on-site
*           mean printed next to each bar, on-site baselines (minutes) on a
*           second x-axis. (Revised 4 Nov 2026: the % scale made small
*           differences unreadable; the % version is kept in
*           fig_table1_coefplot_pct_version.do.) Men and women side by side; all employees and
*           graduates. Same regressions as reg_other_time_w.do
*           (tableact2224_w / tableact2224_wgr), which this file checks against.
*   -> figures/fig_time_all.png/.pdf, fig_time_grad.png/.pdf,
*      fig_time_combined.png/.pdf; tables/fig_time_coefplot.xls
* Assumptions:
*   - Sample: weekday diaries of employees with >=4 hours of paid work
*     (wfh4h non-missing), November 2022 - March 2025 (wave>4).
*   - OLS with the Table 1 controls, incl. 2-digit SOC (missing SOC as its own
*     category), region and wave dummies; diary weights dia_wt_a as aweights;
*     robust SEs.
*   - Men: coefficient on wfh4h. Women: wfh4h + f_wfh (lincom).
*   - % of on-site mean = 100 * b / baseline, baseline = weighted mean of the
*     outcome among on-site (wfh4h==0) workers of the same sex in the
*     estimation sample; the baseline is treated as fixed when scaling the
*     95% CI (b +/- 1.96 se).
********************************************************************************

capture log close
log using "../log/fig_table1_coefplot.log", replace text
clear all
set more off

local test 0
local tp ""
if `test' == 1 local tp "test_"

glo data    "../data"
glo fig     "../figures"
glo tables  "../tables"

local cm "42 120 214"
local cw "27 160 90"

local X "i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

local Y "eptime1 eptime2 eptime5 eptime6 eptime7 eptime8 eptime9 eptime10 eptime11 totwork"

use "$data/OTUS_mainlong_final.dta", clear
gen f_wfh = wfh4h*female
keep if wave > 4
if `test' == 1 {
    set seed 20261104
    sample 50
}

tempname pf
tempfile res
postfile `pf' str5 smp byte pos byte sex str8 var double(b se base) long n using `res'
foreach s in all grad {
    preserve
    if "`s'"=="grad" keep if ed1==1
    local k = 1
    foreach y of local Y {
        qui reg `y' wfh4h f_wfh `X' [aw=dia_wt_a], robust
        local N = e(N)
        capture drop es
        gen byte es = e(sample)
        qui sum `y' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
        local bm = r(mean)
        qui sum `y' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
        local bw = r(mean)
        post `pf' ("`s'") (`k') (0) ("`y'") (_b[wfh4h]) (_se[wfh4h]) (`bm') (`N')
        qui lincom wfh4h + f_wfh
        post `pf' ("`s'") (`k') (1) ("`y'") (r(estimate)) (r(se)) (`bw') (`N')
        local ++k
    }
    restore
}
postclose `pf'

use `res', clear
label define sx 0 "Men" 1 "Women"
label values sex sx
gen double lo  = b - 1.96*se
gen double hi  = b + 1.96*se
gen double rb  = 100*b /base
gen double rlo = 100*lo/base
gen double rhi = 100*hi/base
gen str3 star = cond(abs(b/se)>=2.576,"***",cond(abs(b/se)>=1.96,"**",cond(abs(b/se)>=1.645,"*","")))
format b se lo hi base %9.2f
format rb rlo rhi %9.1f
list smp var sex base b se star rb rlo rhi n, sepby(smp var) noobs

if `test' == 0 {

    export excel using "$tables/fig_time_coefplot.xls", firstrow(variables) replace
}

gen double x = pos + (sex - 0.5)*0.32

local gopts graphregion(color(white)) plotregion(color(white))        ///
            ylabel(-100(50)150, format(%9.0f) angle(0) labsize(small) glcolor(gs14) glwidth(thin)) ///
            yline(0, lcolor(gs6) lwidth(thin))

local n1a "Sleep"
local n1b ""
local n2a "Personal"
local n2b "care"
local n3a "Travel"
local n3b ""
local n4a "Unpaid"
local n4b "work"
local n5a "Unpaid"
local n5b "care"
local n6a "Watching"
local n6b "TV"
local n7a "Leisure"
local n7b ""
local n8a "Wellbeing/"
local n8b "fitness"
local n9a "Internet/"
local n9b "social media"
local n10a "Paid"
local n10b "work"

gen double ylab = cond(b>=0, hi + 4, lo - 4)
gen str8 plab = cond(rb>=0,"+","") + string(rb,"%9.0f") + "%"
foreach s in all grad {
    local xn ""
    local xb ""
    forvalues k = 1/10 {
        forvalues g = 0/1 {
            qui sum base if smp=="`s'" & pos==`k' & sex==`g', meanonly
            local m`g' = strtrim(string(r(mean), "%9.0f"))
        }
        local xn `"`xn' `k' `""`n`k'a'" "`n`k'b'""'"'
        local xb `"`xb' `k' "`m0' | `m1'""'
    }
    local ttl = cond("`s'"=="all", "All employees", "Graduates")
    twoway (bar b x if smp=="`s'" & sex==0, barwidth(0.30)               ///
                color("`cm'") lcolor(white) lwidth(thin))                ///
           (bar b x if smp=="`s'" & sex==1, barwidth(0.30)               ///
                color("`cw'") lcolor(white) lwidth(thin))                ///
           (rcap lo hi x if smp=="`s'", lcolor(gs3) lwidth(medthin)      ///
                msize(vsmall))                                           ///
           (scatter ylab x if smp=="`s'", msymbol(none) mlabel(plab)     ///
                mlabposition(0) mlabsize(vsmall) mlabcolor(gs5))         ///
           (scatteri 0 1 0 10, xaxis(2) msymbol(none)),                  ///
        graphregion(color(white)) plotregion(color(white))               ///
        ylabel(-80(20)60, format(%9.0f) angle(0) labsize(small) glcolor(gs14) glwidth(thin)) ///
        yline(0, lcolor(gs6) lwidth(thin))                               ///
        xlabel(`xn', noticks labsize(vsmall))                            ///
        xscale(range(0.5 10.5)) xtitle("")                               ///
        ytitle("WFH difference (minutes per day)", size(small))          ///
        xlabel(`xb', axis(2) noticks labsize(vsmall) labcolor("190 30 45")) ///
        xscale(axis(2) range(0.5 10.5) alt lstyle(none))                 ///
        xtitle("On-site mean (minutes per day): men | women", axis(2) size(vsmall) color("190 30 45")) ///
        legend(order(1 "Men" 2 "Women") rows(1) size(small)              ///
               region(lcolor(white)) position(6))                        ///
        subtitle("`ttl'", size(medsmall)) xsize(9) ysize(4.5) name(g_`s', replace)
    graph export "$fig/`tp'fig_time_`s'.png", width(2400) replace
    graph export "$fig/`tp'fig_time_`s'.pdf", replace
}

graph combine g_all g_grad, cols(1) xsize(9) ysize(9) graphregion(color(white)) ycommon
graph export "$fig/`tp'fig_time_combined.png", width(2400) replace
graph export "$fig/`tp'fig_time_combined.pdf", replace

log close
