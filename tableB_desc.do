********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 12 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Appendix B descriptive tables rebuilt on documented samples
*           (referee report): Table B1 (socio-economic characteristics by
*           wave, unweighted) and the OTUS columns of Table B3 (weighted) on
*           the analysis sample (waves 5-9, >= 4 hours of paid work, mixed
*           days excluded: 4,238 diaries); Table B2 (time use by wave,
*           unweighted) on diaries with >= 4 hours of paid work, waves 1-9.
*   -> tables/tableB_desc.xls
* Assumptions: means and SDs from summarize (aweights dia_wt_a for B3); SOC
*   missing = soc2dig==0; weekly hours as corrected by data_workhours_fix.do.
********************************************************************************

capture log close
log using "../log/tableB_desc.log", replace text
clear all
set more off
glo data   "../data"
glo tables "../tables"

use "$data/OTUS_mainlong_final.dta", clear
gen byte socmiss = soc2dig == 0
levelsof soc2dig if soc2dig > 0 & wave >= 5 & wfh4h < ., local(socs)
foreach k of local socs {
    gen byte soc_`k' = soc2dig == `k'
}
local B1 "wfh4h female ed1 ed2 ed3 age1 age2 age3 age4 single healthcond housetenure hhsize1 hhsize2 hhsize3 hhsize4 workhours1 workhours2 workhours3 child1 child2 child3 mincome_1 mincome_2 mincome_3 mincome_4 mincome_5 mincome_6 mincome_7 mincome_8 mincome_9 mincome_10 mincome_11 ethn1 socmiss"
foreach k of local socs {
    local B1 "`B1' soc_`k'"
}
local B2 "eptime1 eptime2 totwork eptime5 eptime6 eptime7 eptime8 eptime9 eptime10 eptime11"
local B3 "age1 age2 age3 age4 female single ed1"
tempname pf
tempfile out
postfile `pf' str3 tab str14 var byte wave double(m sd) long n using `out'
forvalues q = 5/9 {
    foreach v of local B1 {
        qui sum `v' if wave == `q' & wfh4h < .
        post `pf' ("B1") ("`v'") (`q') (r(mean)) (r(sd)) (r(N))
    }
    foreach v of local B3 {
        qui sum `v' if wave == `q' & wfh4h < . [aw=dia_wt_a]
        post `pf' ("B3") ("`v'") (`q') (r(mean)) (r(sd)) (r(N))
    }
}
forvalues q = 1/9 {
    foreach v of local B2 {
        qui sum `v' if wave == `q' & totwork >= 240 & totwork < .
        post `pf' ("B2") ("`v'") (`q') (r(mean)) (r(sd)) (r(N))
    }
}
postclose `pf'
use `out', clear
export excel using "$tables/tableB_desc.xls", firstrow(variables) replace
table (var) (wave) if tab=="B1" & inlist(var,"wfh4h","workhours3","socmiss","female"), statistic(mean m) nformat(%5.3f)
table (wave) if tab=="B1" & var=="female", statistic(mean n)
table (wave) if tab=="B2" & var=="totwork", statistic(mean m n)
log close
