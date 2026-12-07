********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Descriptive statistics of Appendix B:
*             Table B1  socio-economic characteristics by wave (unweighted),
*                       analysis sample, waves 5-9
*             Table B2  time use by wave (unweighted), diaries with at least
*                       4 hours of paid work, waves 1-9
*             Table B3  APS (2019, 2022, 2024) and OTUS (waves 5-9)
*                       compared (weighted)
* Input   : data/OTUS_mainlong_final.dta, data/aps/aps_wfh.dta
* Output  : tables/tableB1_B2_B3.xls (mean, SD and N by table, variable and
*           wave or APS year)
* Assumptions:
*   - Analysis sample: waves 5-9, wfh4h non-missing (4,238 diaries).
*   - SOC missing = soc2dig==0. OTUS weights for B3: diary weights; APS:
*     person weights (aweights). APS: people in work aged 18-69; N counts
*     all respondents, including 4 with zero weight in 2022.
********************************************************************************

capture log close
log using "../log/tableB1_B2_B3.log", replace text
clear all
set more off

glo data   "../data"
glo aps    "../data/aps"
glo tables "../tables"

local B1 "wfh4h female ed1 ed2 ed3 age1 age2 age3 age4 single healthcond housetenure hhsize1 hhsize2 hhsize3 hhsize4 workhours1 workhours2 workhours3 child1 child2 child3 mincome_1 mincome_2 mincome_3 mincome_4 mincome_5 mincome_6 mincome_7 mincome_8 mincome_9 mincome_10 mincome_11 ethn1 socmiss"
local B2 "eptime1 eptime2 totwork eptime5 eptime6 eptime7 eptime8 eptime9 eptime10 eptime11"
local B3 "age1 age2 age3 age4 female single ed1"

use "$data/OTUS_mainlong_final.dta", clear
gen byte socmiss = soc2dig == 0
levelsof soc2dig if soc2dig > 0 & wave >= 5 & wfh4h < ., local(socs)
foreach k of local socs {
    gen byte soc_`k' = soc2dig == `k'
    local B1 "`B1' soc_`k'"
}

tempname pf
tempfile out
postfile `pf' str3 tab str14 var int wave double(m sd) long n using `out'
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

* APS columns of Table B3 (wave = APS year); ed1 = degree
use year age female single hiqual1 weight2 using "$aps/aps_wfh.dta", clear
keep if inlist(year, 2019, 2022, 2024)
gen age1 = age<=34
gen age2 = age>=35 & age<=44
gen age3 = age>=45 & age<=55
gen age4 = age>55
rename hiqual1 ed1
foreach y in 2019 2022 2024 {
    foreach v of local B3 {
        qui sum `v' if year == `y' [aw=weight2]
        local m = r(mean)
        local sd = r(sd)
        qui count if year == `y'
        post `pf' ("B3") ("`v'") (`y') (`m') (`sd') (r(N))
    }
}
postclose `pf'

use `out', clear
format m sd %9.3f
table (var) (wave) if tab=="B3", statistic(mean m) nformat(%5.3f)
table (wave) if tab=="B1" & var=="female", statistic(mean n)
export excel using "$tables/tableB1_B2_B3.xls", firstrow(variables) replace

log close
