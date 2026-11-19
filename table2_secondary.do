********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 5 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Table 2 (secondary activities while working), Nov 2022 - Mar 2025,
*           all employees and graduates: on-site mean, WFH difference in
*           minutes (robust SE) and as % of the on-site mean, for men and
*           women; plus the decomposition of TV, leisure and wellbeing into
*           listening to music/podcasts/radio (code 60), TV and other leisure,
*           reported in the table notes. Same regressions as reg_secondary_w.do
*           (tablesec2_w2224 / tablesec2_wgr2224), which this file checks.
*   -> tables/table2_secondary.xls
* Assumptions:
*   - Secondary activity = first secondary activity (s1_) reported in each
*     5-minute slot in which the main activity is paid work (groups 3-4).
*   - Groups (group_s1_new, data_final_enj_sec.do): 2 rest/sleep + personal
*     care (incl. eating, drinking); 4 unpaid work + care; 5 TV + leisure +
*     wellbeing; 6 internet, social media and communication (group 11).
*   - Specification of Table 1: OLS, wfh4h, female, wfh4h x female, controls
*     incl. 2-digit SOC, region and wave dummies; diary weights dia_wt_a as
*     aweights; robust SEs. Men: wfh4h; women: wfh4h + f_wfh. Baselines are
*     weighted means among on-site workers in the estimation sample.
********************************************************************************

capture log close
log using "../log/table2_secondary.log", replace text
clear all
set more off

glo data   "../data"
glo tables "../tables"

local X "female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

import delimited "$data/groupsons.csv", clear encoding(latin1)
keep m_ group
tempfile g
save `g'
rename (m_ group) (s1_ group_s1)
tempfile g1
save `g1'
local first 1
foreach w in 1 2 3 4 5 6 7 8 9 {
    if `first' use id wave act m_ s1_ using "$data/OTUS_W`w'_secenjlong_final.dta", clear
    else       append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_ s1_)
    local first 0
}
egen newid = group(id wave)
keep if wave >= 5
merge m:1 m_ using `g', keep(master match) nogen
keep if inlist(group,3,4)
merge m:1 s1_ using `g1', keep(master match) nogen
gen music = 5*(s1_==60)
gen tv    = 5*(group_s1==8)
gen oleis = 5*(inlist(group_s1,9,10) & s1_!=60)
gen leis  = 5*inlist(group_s1,8,9,10)
collapse (sum) music tv oleis leis, by(newid)
tempfile dec
save `dec'

use "$data/OTUS_seclong_final", clear
collapse (sum) eptime (mean) workinghometime female-spousewno wfh4h wave dia_wt_a iqflag ethn* soc2dig, by(newid group_s1_new)
reshape wide eptime, i(newid) j(group_s1_new)
foreach y of varlist eptime2-eptime6 {
    replace `y' = 0 if `y' == .
}
keep if wave > 4
merge 1:1 newid using `dec', keep(master match)
tab _merge
drop _merge
foreach v in music tv oleis leis {
    replace `v' = 0 if `v' == .
}
assert leis == eptime5
gen f_wfh = wfh4h*female

tempname pf
tempfile res
postfile `pf' str5 smp str8 var byte sex double(b se base) long n using `res'
foreach s in all grad {
    foreach y in eptime2 eptime4 eptime5 eptime6 music tv oleis {
        if "`s'"=="all" qui reg `y' wfh4h f_wfh `X' [aw=dia_wt_a], robust
        else            qui reg `y' wfh4h f_wfh `X' if ed1==1 [aw=dia_wt_a], robust
        local n = e(N)
        capture drop es
        gen byte es = e(sample)
        qui sum `y' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
        local b0 = r(mean)
        qui sum `y' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
        local b1 = r(mean)
        post `pf' ("`s'") ("`y'") (0) (_b[wfh4h]) (_se[wfh4h]) (`b0') (`n')
        qui lincom wfh4h + f_wfh
        post `pf' ("`s'") ("`y'") (1) (r(estimate)) (r(se)) (`b1') (`n')
    }
}
postclose `pf'
use `res', clear
gen double pct = 100*b/base
gen str3 star = cond(abs(b/se)>=2.576,"***",cond(abs(b/se)>=1.96,"**",cond(abs(b/se)>=1.645,"*","")))
format b se base pct %9.2f
list smp var sex base b se star pct n, sepby(smp var) noobs

export excel using "$tables/table2_secondary.xls", firstrow(variables) replace

log close
