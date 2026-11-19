********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 5 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Figures 2 and 3 of the paper (WFH over time), replacing
*           measure_diaries_w.do (Figure 2, diaries_4hrsw.png) and
*           measure_diaries_w_coefplot.do (Figure 3, diaries2.png).
*   FIGURE 2  Weighted share of weekday diaries reporting at least 4 hours
*             of WFH, by sex (revised 5 Nov 2026: single panel; 11 Nov 2026: Figure 3 all employees only, graduates in Figure C4), UK TUS 2014/15 and OTUS waves 1-9,
*             in %, with 95% confidence intervals. "Only from home" is
*             drawn separately for the appendix (Figure C3).
*   12 NOV 2026: WFH = Pabilonia-Vernon definition (all paid work at home vs
*             >= 4 hours away; mixed days dropped), also for 2014/15;
*             Figure C3 = previous definition (>= 4 hours at home).
*   FIGURE 3  LPM for WFH: wave effects relative to March 2023
*             (revised 5 Nov 2026; was November 2022: a March baseline avoids
*             seasonal differences with the other March waves),
*             for men and women, all employees and graduates, with 95% CIs.
*             Also estimated: November 2022 and March 2022 baselines; separate
*             models by sex.
*   -> figures/fig2_wfh_share.png/.pdf, figC3_wfh_only.png/.pdf,
*      fig3_wfh_waves.png/.pdf (all employees), figC4_wfh_waves_grad.png/.pdf
*      (graduates); tables/fig2_wfh_share.xls,
*      tables/fig3_wfh_waves.xls
* Assumptions:
*   - Sample: weekday diaries of people in employment with at least 4 hours
*     of paid work (totwork>=240), as in the original Figure 2.
*   - OTUS: data/OTUS_mainlong_final.dta, diary weights dia_wt_a.
*   - UK TUS 2014/15: diary-level file rebuilt as in UKTUScomparison.do
*     (job==1, weekday diaries, work codes 1000-1310, home = WhereWhen
*     11/12, i.e. home or second home; until 5 Nov 2026 codes 14 other
*     people's home and 15 restaurant/cafe/pub were also counted as home), weighted with the diary weight dia_wt_b (the original
*     2014/15 bars were unweighted). SEs clustered by person.
*   - Figure 3 model (pooled, consistent with equation 1): wfh4h on female,
*     wave dummies, female x wave dummies and the controls of the original
*     do-file (incl. 2-digit SOC and region), diary weights, robust SEs.
*     Men: wave coefficients; women: wave + female x wave (lincom). The
*     original model omitted the female main effect (estimated at 0.002,
*     so the change is negligible).
********************************************************************************

capture log close
log using "../log/fig_wfh_waves.log", replace text
clear all
set more off

local test 0
local tp ""
if `test' == 1 local tp "test_"

glo data    "../data"
glo tus     "../data/uktus"
glo fig     "../figures"
glo tables  "../tables"

local cm "42 120 214"
local cw "27 160 90"

use serial pnum WorkSta DMSex using "$tus/uktus15_individual.dta", clear
replace WorkSta = . if WorkSta < 0
gen byte job    = (WorkSta <= 2)
gen byte female = (DMSex == 2)
keep serial pnum job female
tempfile ind
save `ind'

use serial pnum ddayw dia_wt_b eptime whatdoing WhereWhen using "$tus/uktus15_diary_ep_long.dta", clear
merge m:1 serial pnum using `ind', keep(master match)
tab _merge
drop _merge
keep if job == 1 & ddayw == 1
egen id = group(serial pnum)
gen byte work = inlist(whatdoing,1000,1100,1110,1120,1210,1220,1300,1310)
gen byte home = inlist(WhereWhen,11,12)
gen worktime = eptime*work
gen homework = eptime*work*home
collapse (sum) totwork=worktime workinghometime=homework (first) female dia_wt_b, by(id)
keep if totwork >= 240
gen byte wfh     = workinghometime > 0
gen byte wfh4h_ge4h = workinghometime >= 240

gen byte wfh4h   = (workinghometime == totwork) if workinghometime == totwork | totwork - workinghometime >= 240
gen byte wfhonly = workinghometime == totwork
gen byte period  = 0
gen wt = dia_wt_b
keep id period female wt wfh wfh4h wfh4h_ge4h wfhonly
tempfile tus
save `tus'

use "$data/OTUS_mainlong_final.dta", clear
keep if totwork >= 240
gen byte period = wave
gen wt = dia_wt_a
gen id = 100000 + newid
keep id period female wt wfh wfh4h wfh4h_ge4h wfhonly
append using `tus'
label define per 0 "2014/15" 1 "Apr 2020" 2 "Sep 2020" 3 "Mar 2021" 4 "Mar 2022" ///
                 5 "Nov 2022" 6 "Mar 2023" 7 "Sep 2023" 8 "Mar 2024" 9 "Mar 2025"
label values period per
tab period female

preserve

collapse (mean) wfh wfh4h_ge4h wfhonly [aw=wt] if period>0, by(period female)
rename (period wfh wfh4h_ge4h wfhonly) (wave n_wfh n_wfh4h n_wfhonly)
merge 1:1 wave female using "$data/data_for_comparison_diaries_4hrsw.dta", keepusing(wfh wfh4h wfhonly)
assert _merge == 3
foreach v in wfh wfh4h wfhonly {
    assert abs(n_`v' - `v') < 1e-6
}
restore

tempname pf
tempfile sh
postfile `pf' str10 var byte period byte female double(p lo hi) long n using `sh'
foreach v in wfh wfh4h wfh4h_ge4h wfhonly {
    forvalues t = 0/9 {
        forvalues g = 0/1 {
            qui reg `v' if period==`t' & female==`g' [pw=wt], vce(cluster id)
            post `pf' ("`v'") (`t') (`g') (100*_b[_cons]) (100*(_b[_cons]-1.96*_se[_cons])) ///
                      (100*(_b[_cons]+1.96*_se[_cons])) (e(N))
        }
    }
}
postclose `pf'
use `sh', clear
label values period per
format p lo hi %5.1f
list var period female p lo hi n, sepby(var period) noobs
if `test'==0 export excel using "$tables/fig2_wfh_share.xls", firstrow(variables) replace

gen double x = period + (female - 0.5)*0.36
local xl `"0 "2014/15" 1 "Apr 2020" 2 "Sep 2020" 3 "Mar 2021" 4 "Mar 2022" 5 "Nov 2022" 6 "Mar 2023" 7 "Sep 2023" 8 "Mar 2024" 9 "Mar 2025""'
local gopts graphregion(color(white)) plotregion(color(white))                 ///
            ylabel(0(10)60, format(%9.0f) angle(0) labsize(small) glcolor(gs14) glwidth(thin)) ///
            xlabel(`xl', angle(30) labsize(small) noticks) xscale(range(-0.6 9.6)) xtitle("") ///
            ytitle("% of diaries", size(small))                                ///
            legend(order(1 "Men" 2 "Women") rows(1) size(small) region(lcolor(white)) position(6))
local k 0
foreach v in wfh wfh4h wfh4h_ge4h wfhonly {
    local ++k
    local ttl : word `k' of "Any time working from home" "All paid work at home (vs at least 4 hours away)" "At least 4 hours working from home" "Working only from home"
    twoway (bar p x if var=="`v'" & female==0, barwidth(0.34) color("`cm'%75") lcolor(white)) ///
           (bar p x if var=="`v'" & female==1, barwidth(0.34) color("`cw'%75") lcolor(white)) ///
           (rcap lo hi x if var=="`v'", lcolor(gs4) lwidth(thin) msize(vsmall)),            ///
        `gopts' subtitle("`ttl'", size(medsmall)) name(f2_`v', replace)
}

graph display f2_wfh4h, xsize(6.5) ysize(3.8)
graph export "$fig/`tp'fig2_wfh_share.png", width(2400) replace
graph export "$fig/`tp'fig2_wfh_share.pdf", replace

graph display f2_wfh4h_ge4h, xsize(6.5) ysize(3.8)
graph export "$fig/`tp'figC3_wfh_ge4h.png", width(2400) replace
graph export "$fig/`tp'figC3_wfh_ge4h.pdf", replace
graph display f2_wfhonly, xsize(6.5) ysize(3.8)
graph export "$fig/`tp'figC3_wfh_only.png", width(2400) replace
graph export "$fig/`tp'figC3_wfh_only.pdf", replace

use "$data/OTUS_mainlong_final.dta", clear
if `test' == 1 {
    set seed 20261105
    sample 50
}
local covs "age1-age4 i.region mincome_1-mincome_11 single child1-child3 ed1-ed3 healthcond housetenure hhsize1-hhsize4 hhsize_missing workhours1-workhours3 spousewft-spousewno ethn1 i.soc2dig"
tempname pg
tempfile wv
postfile `pg' str5 smp str4 spec byte base byte wave byte female double(b se) long n using `wv'
foreach s in all grad {
    preserve
    if "`s'"=="grad" keep if ed1==1
    foreach bw in 4 5 6 {
        qui reg wfh4h i.female##ib`bw'.wave `covs' [aw=dia_wt_a], robust
        local n = e(N)
        forvalues k = 1/9 {
            if `k'==`bw' {
                post `pg' ("`s'") ("pool") (`bw') (`k') (0) (0) (0) (`n')
                post `pg' ("`s'") ("pool") (`bw') (`k') (1) (0) (0) (`n')
                continue
            }
            qui lincom `k'.wave
            post `pg' ("`s'") ("pool") (`bw') (`k') (0) (r(estimate)) (r(se)) (`n')
            qui lincom `k'.wave + 1.female#`k'.wave
            post `pg' ("`s'") ("pool") (`bw') (`k') (1) (r(estimate)) (r(se)) (`n')
        }
    }

    forvalues g = 0/1 {
        qui reg wfh4h ib6.wave `covs' if female==`g' [aw=dia_wt_a], robust
        local n = e(N)
        forvalues k = 1/9 {
            if `k'==6 post `pg' ("`s'") ("sep") (6) (`k') (`g') (0) (0) (`n')
            else      post `pg' ("`s'") ("sep") (6) (`k') (`g') (_b[`k'.wave]) (_se[`k'.wave]) (`n')
        }
    }
    restore
}
postclose `pg'
use `wv', clear
gen double lo = b - 1.96*se
gen double hi = b + 1.96*se
gen str3 star = cond(se==0,"",cond(abs(b/se)>=2.576,"***",cond(abs(b/se)>=1.96,"**",cond(abs(b/se)>=1.645,"*",""))))
format b se lo hi %6.3f
list smp spec base wave female b se star if base==6, sepby(smp spec) noobs
if `test'==0 export excel using "$tables/fig3_wfh_waves.xls", firstrow(variables) replace

keep if spec=="pool" & base==6
gen double y = 10 - wave + cond(female==1, -0.15, 0.15)
local yl `"9 "Apr 2020" 8 "Sep 2020" 7 "Mar 2021" 6 "Mar 2022" 5 "Nov 2022" 4 "Mar 2023" 3 "Sep 2023" 2 "Mar 2024" 1 "Mar 2025""'
foreach s in all grad {
    local ttl = cond("`s'"=="all", "All employees", "Graduates")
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
        name(f3_`s', replace)
}

graph display f3_all, xsize(6.5) ysize(5)
graph export "$fig/`tp'fig3_wfh_waves.png", width(2400) replace
graph export "$fig/`tp'fig3_wfh_waves.pdf", replace
graph display f3_grad, xsize(6.5) ysize(5)
graph export "$fig/`tp'figC4_wfh_waves_grad.png", width(2400) replace
graph export "$fig/`tp'figC4_wfh_waves_grad.pdf", replace

log close
