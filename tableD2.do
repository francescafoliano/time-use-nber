********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Table D2. Enjoyment of non-work activities on days spent working
*           from home and on days spent working away from home, November 2022
*           - March 2025, all employees and graduates.
* Input   : data/OTUS_W*_secenjlong_final.dta, data/OTUS_mainlong_final.dta,
*           data/groupsons.dta
* Output  : tables/tableD2.xls (WFH difference, SE, p, N, by sample,
*           activity group and sex)
* Assumptions:
*   - Episodes built as in fig5_figF3.do; sleep and personal care pooled.
*   - For each activity group, OLS of episode enjoyment (1-7) on WFH x men,
*     WFH x women, female, episode length and controls; diary weights
*     (aweights); several episodes per respondent, so SEs clustered by
*     respondent (one diary per respondent). Conventional p-values.
********************************************************************************

capture log close
log using "../log/tableD2.log", replace text
clear all
set more off

glo data   "../data"
glo tables "../tables"

use "$data/groupsons.dta", clear
keep m_ group
tempfile g
save `g'
use id wave act m_ enj using "$data/OTUS_W1_secenjlong_final.dta", clear
forvalues w = 2/9 {
    append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_ enj)
}
egen newid = group(id wave)
keep if wave >= 5
sort newid act
by newid: gen ep = sum(_n==1 | m_ != m_[_n-1])
collapse (mean) enj m_ (count) nslots=act, by(newid ep)
gen len = 5*nslots/60
merge m:1 m_ using `g', keep(master match) nogen
rename group group_m
merge m:1 newid using "$data/OTUS_mainlong_final.dta", keep(match)
tab _merge
drop _merge
keep if wfh4h < .
keep if inrange(group_m,1,10) & enj < .
drop if inlist(group_m, 3, 4)
gen byte g = group_m
replace g = 1 if g == 2
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
count

local covs "age1-age4 i.region mincome_1-mincome_11 single child1-child3 ed1-ed3 healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 spousewft spousewpt spousewno i.wave ethn1 i.soc2dig"
tempname pf
tempfile res
postfile `pf' str5 smp byte g byte sex double(b se p) long(n nc) using `res'
foreach s in all grad {
    local c = cond("`s'"=="grad", "& ed1==1", "")
    foreach k in 1 5 6 7 8 9 10 {
        qui reg enj wfh_m wfh_w female len `covs' if g==`k' `c' [aw=dia_wt_a], vce(cluster newid)
        foreach v in m w {
            local sx = cond("`v'"=="m", 0, 1)
            local t = _b[wfh_`v']/_se[wfh_`v']
            post `pf' ("`s'") (`k') (`sx') (_b[wfh_`v']) (_se[wfh_`v']) (2*ttail(e(df_r), abs(`t'))) (e(N)) (e(N_clust))
        }
    }
}
postclose `pf'
use `res', clear
label define g 1 "Sleep and personal care" 5 "Travelling" 6 "Unpaid work" 7 "Unpaid care" 8 "Watching TV" 9 "Leisure" 10 "Wellbeing/fitness"
label values g g
label define sx 0 "Men" 1 "Women"
label values sex sx
gen str3 star = cond(p<.01,"***",cond(p<.05,"**",cond(p<.10,"*","")))
format b se %6.3f
format p %5.3f
list, sepby(smp g) noobs
export excel using "$tables/tableD2.xls", firstrow(variables) replace
log close
