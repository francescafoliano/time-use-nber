********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 4 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Appendix material on the timing of activities across the day,
*           Nov 2022 - March 2025, employees with >=4 hours of paid work.
*   CHECK A  Figure 4 with occupation-specific (and other) hourly profiles:
*            xtreg wrk i.wfh4h##i.hrs + i.soc2dig#i.hrs (+ region, wave, age
*            x hour), individual FE, SEs clustered by respondent.
*   CHECK B  What people do in each part of the day: minutes in each
*            activity in five windows of the day, WFH vs on-site (Table 1
*            specification).
*   CHECK C  Shape of the working day: start, end, span, number of work
*            blocks, non-work minutes inside the span (Table 1 specification).
*   PROFILES Hourly profiles of minutes in paid work, sleep, personal care,
*            travel, TV, leisure, wellbeing & fitness: for each clock hour h,
*            minutes in the activity in h regressed on the Table 1
*            specification; the 24 hourly WFH differences sum exactly to the
*            daily differences of Table 1 (checked below).
*   -> data/OTUS_houract.dta, data/OTUS_daystruct.dta
*      tables/app_timing_soc.xls, app_timing_windows.xls,
*      app_timing_daystruct.xls, app_timing_profiles.xls
*      figures/app_fig_timing_soc.png/.pdf,
*      figures/app_prof_<activity>_<all|grad>.png/.pdf
* Assumptions:
*   - Inputs: data/OTUS_W1-W9_mainlong_final.dta (5-minute slots; diaries
*     start at 04:00) and data/OTUS_mainlong_final.dta (diary-level file used
*     for Table 1: controls, soc2dig, eptime1-eptime12). newid is the same
*     in both (egen group(id wave) over waves 1-9).
*   - Activity categories from groupsons.csv groups, as in Table 1: work 3-4;
*     sleep 1 (incl. resting; missing slots 00:00-06:55 counted as sleep,
*     as in data_long_final_otus.do); personal care 2; travel 5; unpaid work
*     6; care 7; TV 8; leisure 9 (incl. "on a work break", code 59, which is
*     also reported separately in CHECK B); wellbeing & fitness 10; other
*     11, 12 and missing.
*   - Table 1 specification: OLS, wfh4h, female, wfh4h x female, controls
*     below (incl. 2-digit SOC with missing SOC as its own category, region
*     and wave dummies), diary weights dia_wt_a as aweights, robust SEs.
*     Men: wfh4h; women: wfh4h + f_wfh.
********************************************************************************

capture log close
log using "../log/appendix_timing_checks.log", replace text
clear all
set more off
set maxvar 10000

local test 0
local tp ""
if `test' == 1 local tp "test_"

glo data    "../data"
glo fig     "../figures"
glo tables  "../tables"

local waves "1 2 3 4 5 6 7 8 9"
if `test' == 1 local waves "9"

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

local cw "42 120 214"
local ca "240 120 30"
local cd "27 160 90"

import delimited "$data/groupsons.csv", clear encoding(latin1)
keep m_ group
tempfile groups
save `groups'
import excel "$data/OTUSclock.xlsx", sheet("Sheet1") firstrow clear
keep act hrs
tempfile clock
save `clock'

local first 1
foreach w of local waves {
    if `first' use id wave act m_ using "$data/OTUS_W`w'_mainlong_final.dta", clear
    else       append using "$data/OTUS_W`w'_mainlong_final.dta", keep(id wave act m_)
    local first 0
}
egen newid = group(id wave)
keep if wave >= 5
merge m:1 m_ using `groups', keep(master match)
tab _merge
drop _merge
replace group = 9999 if group == .
replace group = 1 if group == 9999 & (act >= 241 | act < 36)
merge m:1 act using `clock', keep(master match)
assert _merge == 3
drop _merge

gen byte cat = .
replace cat = 1  if inlist(group,3,4)
replace cat = 2  if group == 1
replace cat = 3  if group == 2
replace cat = 4  if group == 5
replace cat = 5  if group == 6
replace cat = 6  if group == 7
replace cat = 7  if group == 8
replace cat = 8  if group == 9
replace cat = 9  if group == 10
replace cat = 10 if inlist(group,11,12,9999)
label define cat 1 "Paid work" 2 "Sleep" 3 "Personal care" 4 "Travel" 5 "Unpaid work" ///
                 6 "Care" 7 "Watching TV" 8 "Leisure" 9 "Wellbeing & fitness" 10 "Other"
label values cat cat
gen byte brk = (m_ == 59)

sort newid act
gen byte w = (cat == 1)
by newid: egen f_act = min(cond(w, act, .))
by newid: egen l_act = max(cond(w, act, .))
by newid: gen byte newblk = w & (_n == 1 | w[_n-1] == 0)
gen byte inspan = act >= f_act & act <= l_act
preserve
gen gap   = 5*(inspan & !w)
gen gbrk  = 5*(inspan & brk)
gen gtrav = 5*(inspan & cat == 4)
gen gpc   = 5*(inspan & cat == 3)
gen gleis = 5*(inspan & cat == 8 & !brk)
gen gunp  = 5*(inspan & cat == 5)
gen gcare = 5*(inspan & cat == 6)
gen goth  = 5*(inspan & inlist(cat, 2, 7, 9, 10))
collapse (sum) nblk=newblk gap gbrk gtrav gpc gleis gunp gcare goth (min) f_act (max) l_act, by(newid)
gen start = 4 + (f_act - 1)/12
gen end   = 4 + l_act/12
gen span  = end - start
label var start  "Start of first work slot (clock hour)"
label var end    "End of last work slot (clock hour)"
label var span   "Hours between start and end of paid work"
label var nblk   "Number of separate blocks of paid work"
label var gap    "Minutes not in paid work between start and end"
label var gbrk   "...of which on a work break"
label var gtrav  "...of which travel"
label var gpc    "...of which personal care (incl. eating)"
label var gleis  "...of which leisure (excl. work breaks)"
label var gunp   "...of which unpaid work"
label var gcare  "...of which care"
label var goth   "...of which sleep, TV, wellbeing and other"
tempfile ds
save `ds'
restore

forvalues k = 1/10 {
    gen m`k' = 5*(cat == `k')
}
gen mbrk = 5*brk
collapse (sum) m1-m10 mbrk, by(newid hrs)
bys newid: gen nh = _N
assert nh == 24
drop nh
local k 1
foreach n in work sleep pcare travel unpaid care tv leis well oth {
    rename m`k' min_`n'
    label var min_`n' "Minutes in `: label cat `k'' in clock hour"
    local ++k
}
rename mbrk min_brk
label var min_brk "Minutes on a work break in clock hour"

merge m:1 newid using "$data/OTUS_mainlong_final.dta", ///
    keepusing(wave female wfh4h totwork dia_wt_a soc2dig ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 region mincome_1-mincome_11 ethn1 eptime*)
tab _merge
keep if _merge == 3
drop _merge
merge m:1 newid using `ds'
tab _merge
drop _merge

preserve
collapse (sum) min_* (first) eptime*, by(newid)
gen d_work  = min_work  - (eptime3 + eptime4)
gen d_sleep = min_sleep - eptime1
gen d_pcare = min_pcare - eptime2
gen d_tv    = min_tv    - eptime8
gen d_leis  = min_leis  - eptime9
gen d_well  = min_well  - eptime10
sum d_*
restore

keep if wfh4h < .
gen f_wfh = female*wfh4h
label var f_wfh "WFH x Female"
if `test' == 0 save "$data/OTUS_houract.dta", replace
preserve
bys newid: keep if _n == 1
keep newid wave female wfh4h f_wfh totwork dia_wt_a soc2dig ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 region mincome_1-mincome_11 ethn1 start end span nblk gap gbrk gtrav gpc gleis gunp gcare goth
tempfile dsf
save `dsf'
if `test' == 0 save "$data/OTUS_daystruct.dta", replace
restore

gen byte wrk = min_work >= 30
egen agegr = group(age1 age2 age3 age4), missing
xtset newid
tempname pa
tempfile resA
postfile `pa' str5 smp byte female str4 spec byte h double(b se) long ng using `resA'
foreach s in all grad {
    foreach g in 1 0 {
        local cond "female==`g'"
        if "`s'"=="grad" local cond "`cond' & ed1==1"
        local sp1 ""
        local sp2 "i.soc2dig#i.hrs"
        local sp3 "i.soc2dig#i.hrs i.region#i.hrs i.wave#i.hrs i.agegr#i.hrs"
        forvalues k = 1/3 {
            qui xtreg wrk i.wfh4h##i.hrs `sp`k'' [aw=dia_wt_a] if `cond', fe vce(cluster newid)
            local ng = e(N_g)
            forvalues h = 1/23 {
                post `pa' ("`s'") (`g') ("s`k'") (`h') (_b[1.wfh4h#`h'.hrs]) (_se[1.wfh4h#`h'.hrs]) (`ng')
            }
        }
    }
}
postclose `pa'

gen byte win = .
replace win = 1 if inrange(hrs, 6, 8)
replace win = 2 if inrange(hrs, 9, 11)
replace win = 3 if inrange(hrs, 12, 13)
replace win = 4 if inrange(hrs, 14, 17)
replace win = 5 if inrange(hrs, 18, 21)
gen min_leisx = min_leis - min_brk
preserve
keep if win < .
collapse (sum) min_work min_sleep min_pcare min_travel min_unpaid min_care min_tv min_leisx min_brk min_well min_oth, by(newid win)
reshape wide min_*, i(newid) j(win)
merge 1:1 newid using `dsf', nogen keep(match)
tempname pb
tempfile resB
postfile `pb' str5 smp byte win str6 act double(bm bw sm sw basem basew) long n using `resB'
foreach s in all grad {
    foreach a in work sleep pcare travel unpaid care tv leisx brk well oth {
        forvalues j = 1/5 {
            if "`s'"=="all" qui reg min_`a'`j' wfh4h f_wfh female `X' [aw=dia_wt_a], robust
            else            qui reg min_`a'`j' wfh4h f_wfh female `X' if ed1==1 [aw=dia_wt_a], robust
            local bm = _b[wfh4h]
            local sm = _se[wfh4h]
            qui lincom wfh4h + f_wfh
            local bw = r(estimate)
            local sw = r(se)
            local n = e(N)
            capture drop es
            gen byte es = e(sample)
            qui sum min_`a'`j' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
            local b0 = r(mean)
            qui sum min_`a'`j' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
            local b1 = r(mean)
            post `pb' ("`s'") (`j') ("`a'") (`bm') (`bw') (`sm') (`sw') (`b0') (`b1') (`n')
        }
    }
}
postclose `pb'
restore

preserve
use `dsf', clear
tempname pc
tempfile resC
postfile `pc' str5 smp str6 var double(bm bw sm sw basem basew) long n using `resC'
foreach s in all grad {
    foreach y in start end span nblk gap gbrk gtrav gpc gleis gunp gcare goth {
        if "`s'"=="all" qui reg `y' wfh4h f_wfh female `X' [aw=dia_wt_a], robust
        else            qui reg `y' wfh4h f_wfh female `X' if ed1==1 [aw=dia_wt_a], robust
        local bm = _b[wfh4h]
        local sm = _se[wfh4h]
        qui lincom wfh4h + f_wfh
        local bw = r(estimate)
        local sw = r(se)
        local n = e(N)
        capture drop es
        gen byte es = e(sample)
        qui sum `y' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
        local b0 = r(mean)
        qui sum `y' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
        local b1 = r(mean)
        post `pc' ("`s'") ("`y'") (`bm') (`bw') (`sm') (`sw') (`b0') (`b1') (`n')
    }
}
postclose `pc'
restore

preserve
keep newid hrs min_work min_sleep min_pcare min_travel min_tv min_leis min_well
reshape wide min_*, i(newid) j(hrs)
merge 1:1 newid using `dsf', nogen keep(match)
tempname pp
tempfile resP
postfile `pp' str5 smp str6 act byte h double(bm bw sm sw basem basew) long n using `resP'
foreach s in all grad {
    foreach a in work sleep pcare travel tv leis well {
        forvalues h = 0/23 {
            if "`s'"=="all" qui reg min_`a'`h' wfh4h f_wfh female `X' [aw=dia_wt_a], robust
            else            qui reg min_`a'`h' wfh4h f_wfh female `X' if ed1==1 [aw=dia_wt_a], robust
            local bm = _b[wfh4h]
            local sm = _se[wfh4h]
            qui lincom wfh4h + f_wfh
            local bw = r(estimate)
            local sw = r(se)
            local n = e(N)
            capture drop es
            gen byte es = e(sample)
            qui sum min_`a'`h' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
            local b0 = r(mean)
            qui sum min_`a'`h' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
            local b1 = r(mean)
            post `pp' ("`s'") ("`a'") (`h') (`bm') (`bw') (`sm') (`sw') (`b0') (`b1') (`n')
        }
    }
}
postclose `pp'

egen day_work  = rowtotal(min_work*)
egen day_sleep = rowtotal(min_sleep*)
egen day_leis  = rowtotal(min_leis*)
foreach a in work sleep leis {
    qui reg day_`a' wfh4h f_wfh female `X' [aw=dia_wt_a], robust
    di "Daily difference (men), `a': " %8.3f _b[wfh4h]
}
restore

use `resA', clear
gen str3 star = cond(missing(b/se),"",cond(abs(b/se)>=2.576,"***",cond(abs(b/se)>=1.96,"**",cond(abs(b/se)>=1.645,"*",""))))
format b se %9.3f
list smp female spec h b se star if inlist(h,6,7,8,10,13,16,17,19,20), sepby(smp female h) noobs
if `test'==0 export excel using "$tables/app_timing_soc.xls", firstrow(variables) replace
tempfile A
save `A'

use `resB', clear
foreach x in m w {
    gen str3 st`x' = cond(missing(b`x'/s`x'),"",cond(abs(b`x'/s`x')>=2.576,"***",cond(abs(b`x'/s`x')>=1.96,"**",cond(abs(b`x'/s`x')>=1.645,"*",""))))
}
format bm bw sm sw basem basew %9.1f
list smp act win basem bm stm basew bw stw n if smp=="all", sepby(act) noobs
if `test'==0 export excel using "$tables/app_timing_windows.xls", firstrow(variables) replace

use `resC', clear
foreach x in m w {
    gen str3 st`x' = cond(missing(b`x'/s`x'),"",cond(abs(b`x'/s`x')>=2.576,"***",cond(abs(b`x'/s`x')>=1.96,"**",cond(abs(b`x'/s`x')>=1.645,"*",""))))
}
format bm bw sm sw basem basew %9.2f
list smp var basem bm sm stm basew bw sw stw n, sepby(smp) noobs
if `test'==0 export excel using "$tables/app_timing_daystruct.xls", firstrow(variables) replace

use `resP', clear
if `test'==0 export excel using "$tables/app_timing_profiles.xls", firstrow(variables) replace

preserve
collapse (sum) bm bw, by(smp act)
list, noobs
restore
tempfile P
save `P'

use `A', clear
gen lo = b - 1.96*se
gen hi = b + 1.96*se
local gopts graphregion(color(white)) plotregion(color(white))                      ///
            ylabel(-.3(.1).3, format(%3.1f) angle(0) labsize(small) glcolor(gs14))  ///
            xlabel(0(2)22, labsize(small)) xscale(range(0 23))                     ///
            xtitle("Hour of the day", size(small)) ytitle("WFH difference", size(small)) ///
            yline(0, lcolor(gs8) lwidth(thin))
local gl ""
foreach s in all grad {
    foreach g in 1 0 {
        local sx = cond(`g'==1, "Women", "Men")
        local sl = cond("`s'"=="all", "All", "Graduates")
        twoway (rarea lo hi h if smp=="`s'" & female==`g' & spec=="s1", color("`cd'%35") lwidth(none)) ///
               (line b h if smp=="`s'" & female==`g' & spec=="s1", lcolor("`cd'") lwidth(medthick))     ///
               (line b h if smp=="`s'" & female==`g' & spec=="s2", lcolor(gs3) lpattern(dash))          ///
               (line b h if smp=="`s'" & female==`g' & spec=="s3", lcolor("`ca'") lpattern(shortdash)), ///
            `gopts' subtitle("`sl' - `sx'", size(medsmall))                                            ///
            legend(order(2 "Figure 4 (95% CI shaded)" 3 "+ occupation x hour"                           ///
                         4 "+ occupation, region, wave, age x hour") rows(1) size(vsmall)               ///
                   region(lcolor(white)) position(6))                                                   ///
            name(a_`s'_`g', replace)
        local gl "`gl' a_`s'_`g'"
    }
}
grc1leg `gl', cols(2) graphregion(color(white))
graph display, xsize(8) ysize(7)
graph export "$fig/`tp'app_fig_timing_soc.png", width(2400) replace
graph export "$fig/`tp'app_fig_timing_soc.pdf", replace

use `P', clear

expand 2
bys smp act h: gen byte female = _n - 1
gen base = cond(female==1, basew, basem)
gen b    = cond(female==1, bw, bm)
gen se   = cond(female==1, sw, sm)
gen wfh  = base + b
gen lo   = b - 1.96*se
gen hi   = b + 1.96*se
local an_work   "Paid work"
local an_sleep  "Sleep"
local an_pcare  "Personal care"
local an_travel "Travel"
local an_tv     "Watching TV"
local an_leis   "Leisure"
local an_well   "Wellbeing and fitness"
foreach a in work sleep pcare travel tv leis well {
    foreach s in all grad {
        local gl ""
        foreach g in 1 0 {
            local sx = cond(`g'==1, "Women", "Men")
            twoway (line wfh h if smp=="`s'" & act=="`a'" & female==`g', lcolor("`cw'") lwidth(medthick)) ///
                   (line base h if smp=="`s'" & act=="`a'" & female==`g', lcolor("`ca'") lwidth(medthick)) ///
                   (rarea lo hi h if smp=="`s'" & act=="`a'" & female==`g', color("`cd'%55") lwidth(none)), ///
                graphregion(color(white)) plotregion(color(white))                                       ///
                ylabel(, angle(0) labsize(small) glcolor(gs14)) yline(0, lcolor(gs8) lwidth(thin))       ///
                xlabel(0(2)22, labsize(small)) xscale(range(0 23))                                      ///
                xtitle("Hour of the day", size(small)) ytitle("Minutes in the hour", size(small))       ///
                subtitle("`sx'", size(medsmall))                                                         ///
                legend(order(1 "Working from home" 2 "Working away from home" 3 "Difference (95% CI)")   ///
                       rows(1) size(small) region(lcolor(white)) position(6))                           ///
                name(p_`g', replace)
            local gl "`gl' p_`g'"
        }
        grc1leg `gl', cols(2) ycommon graphregion(color(white))
        graph display, xsize(8) ysize(4)
        graph export "$fig/`tp'app_prof_`a'_`s'.png", width(2400) replace
        graph export "$fig/`tp'app_prof_`a'_`s'.pdf", replace
    }
}

log close
