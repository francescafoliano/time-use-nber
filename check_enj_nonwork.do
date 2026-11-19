********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 9 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Enjoyment of non-work activities on days spent working from home
*           vs away from home (the sentence after Figure 5 in the results).
*           For each non-work activity group, episode-level enjoyment is
*           regressed on WFH (men), WFH (women), female, episode length and
*           the controls of the former Table 3 (reg_enj_episode_all_w.do),
*           with SEs clustered by respondent. All employees and graduates.
*   -> tables/check_enj_nonwork.xls
* Assumptions:
*   - Episodes built as in fig5_enjoyment.do (consecutive 5-minute slots
*     with the same activity code; enjoyment = mean over slots).
*   - Sample: weekday diaries of employees with >=4 hours of paid work,
*     waves 5-9 (Nov 2022 - Mar 2025).
*   - Diary weights as aweights; several episodes per respondent, hence
*     clustering by respondent (one diary per respondent).
*   - WFH x (1-female) and WFH x female give the men's and women's
*     differences directly (reparametrisation of wfh4h, wfh4h x female).
********************************************************************************

capture log close
log using "../log/check_enj_nonwork.log", replace text
clear all
set more off

glo data   "../data"
glo tables "../tables"

import delimited "$data/groupsons.csv", clear encoding(latin1)
keep m_ group
tempfile g
save `g'
local first 1
foreach w in 1 2 3 4 5 6 7 8 9 {
    if `first' use id wave act m_ enj using "$data/OTUS_W`w'_secenjlong_final.dta", clear
    else       append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_ enj)
    local first 0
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

local covs "age1-age4 i.region mincome_1-ed3 healthcond housetenure-spousewno i.wave ethn1 i.soc2dig"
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
export excel using "$tables/check_enj_nonwork.xls", firstrow(variables) replace
log close
