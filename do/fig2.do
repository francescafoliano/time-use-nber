********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Figure 2. Percentage of weekday diaries with all paid work done at
*           home, by sex, UK Time Use Survey 2014/15 and OTUS waves 1-9, with
*           95% confidence intervals.
* Input   : data/uktus/uktus15_individual.dta, uktus15_diary_ep_long.dta;
*           data/OTUS_mainlong_final.dta
* Output  : figures/fig2.png/.pdf; tables/fig2.xls (plotted values)
* Assumptions:
*   - Diaries of people in employment with at least 4 hours of paid work;
*     WFH as in data2_diaries.do (all paid work at home vs at least 4 hours
*     away; mixed days excluded), for 2014/15 too.
*   - UK TUS 2014/15: in employment = WorkSta 1-2; weekday diaries; paid
*     work = activity codes 1000-1310; at home = WhereWhen 11 or 12 (home or
*     second home); diary weights dia_wt_b; respondents can complete two
*     diaries, so SEs are clustered by person.
*   - OTUS: diary weights dia_wt_a; one diary per respondent.
********************************************************************************

capture log close
log using "../log/fig2.log", replace text
clear all
set more off

glo data   "../data"
glo tus    "../data/uktus"
glo fig    "../figures"
glo tables "../tables"

local cm "42 120 214"
local cw "27 160 90"

* UK TUS 2014/15: diary-level paid work, total and at home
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
gen byte wfh4h = (workinghometime == totwork) if workinghometime == totwork | totwork - workinghometime >= 240
gen byte period = 0
gen wt = dia_wt_b
keep id period female wt wfh4h
tempfile tus
save `tus'

* OTUS
use "$data/OTUS_mainlong_final.dta", clear
keep if totwork >= 240
gen byte period = wave
gen wt = dia_wt_a
gen id = 100000 + newid
keep id period female wt wfh4h
append using `tus'
label define per 0 "2014/15" 1 "Apr 2020" 2 "Sep 2020" 3 "Mar 2021" 4 "Mar 2022" ///
                 5 "Nov 2022" 6 "Mar 2023" 7 "Sep 2023" 8 "Mar 2024" 9 "Mar 2025"
label values period per
tab period female

* weighted shares and 95% CIs (SEs clustered by person)
tempname pf
tempfile sh
postfile `pf' byte period byte female double(p lo hi) long n using `sh'
forvalues t = 0/9 {
    forvalues g = 0/1 {
        qui reg wfh4h if period==`t' & female==`g' [pw=wt], vce(cluster id)
        post `pf' (`t') (`g') (100*_b[_cons]) (100*(_b[_cons]-1.96*_se[_cons])) ///
                  (100*(_b[_cons]+1.96*_se[_cons])) (e(N))
    }
}
postclose `pf'
use `sh', clear
label values period per
format p lo hi %5.1f
list, sepby(period) noobs
export excel using "$tables/fig2.xls", firstrow(variables) replace

gen double x = period + (female - 0.5)*0.36
local xl `"0 "2014/15" 1 "Apr 2020" 2 "Sep 2020" 3 "Mar 2021" 4 "Mar 2022" 5 "Nov 2022" 6 "Mar 2023" 7 "Sep 2023" 8 "Mar 2024" 9 "Mar 2025""'
twoway (bar p x if female==0, barwidth(0.34) color("`cm'%75") lcolor(white)) ///
       (bar p x if female==1, barwidth(0.34) color("`cw'%75") lcolor(white)) ///
       (rcap lo hi x, lcolor(gs4) lwidth(thin) msize(vsmall)),             ///
    graphregion(color(white)) plotregion(color(white))                     ///
    ylabel(0(10)60, format(%9.0f) angle(0) labsize(small) glcolor(gs14) glwidth(thin)) ///
    xlabel(`xl', angle(30) labsize(small) noticks) xscale(range(-0.6 9.6)) xtitle("") ///
    ytitle("% of diaries", size(small))                                    ///
    legend(order(1 "Men" 2 "Women") rows(1) size(small) region(lcolor(white)) position(6)) ///
    subtitle("All paid work at home (vs at least 4 hours away)", size(medsmall)) ///
    xsize(6.5) ysize(3.8)
graph export "$fig/fig2.png", width(2400) replace
graph export "$fig/fig2.pdf", replace

log close
