********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Diary files with the main activity, the first secondary activity
*           and the instantaneous enjoyment of each 5-minute slot, and the
*           file of secondary activities while working.
* Input   : data/OTUS_W*.dta, data/occ/OTUS_W*_occ.dta, data/groupsons.dta
* Output  : data/OTUS_W1_secenjlong_final.dta ... OTUS_W9_secenjlong_final.dta
*           (one row per diary and slot), data/OTUS_seclong_final.dta (minutes
*           of each secondary activity group while the main activity is paid
*           work, one row per diary, main and secondary activity group)
* Assumptions:
*   - Secondary activity = first secondary activity (s1_) of the slot.
*   - Secondary groups (group_s1_new): 1 none/other, 2 rest, sleep and
*     personal care (incl. eating and drinking), 3 travel, 4 unpaid work and
*     care, 5 TV, leisure and wellbeing, 6 internet and social media,
*     7 other (groupsons.dta group 12).
*   - WFH and SOC defined as in data2_diaries.do.
********************************************************************************

capture log close
log using "../log/data3_secondary.log", replace text
clear all
set more off
set maxvar 10000

glo data "../data"

use "$data/groupsons.dta", clear
tempfile groups
save `groups'

forvalues x = 1/9 {
    use "$data/OTUS_W`x'.dta", clear
    rename *, lower
    gen wave=`x'
    drop s2_* s3_* s4_* s5_*

    merge 1:1 serial using "$data/occ/OTUS_W`x'_occ.dta"
    tab _merge
    drop if _merge==2
    drop _merge

    include data0_covariates.do

    keep wave female age* region child? single ed* mincome* totwork workinghometime coab-spousewno atleast4h ethn* soc_2020 iqflag dia_wt_a m_* s1_* enj*

    * slots 1-288 = 04:00-04:05 ... 03:55-04:00
    local c = 1
    foreach var of varlist m_0400_0405-m_0355_0400 {
        rename `var' m_`c'
        local ++c
    }
    local c = 1
    foreach var of varlist s1_0400_0405-s1_0355_0400 {
        rename `var' s1_`c'
        local ++c
    }
    gen id=_n
    reshape long m_ s1_ enj, i(id) j(act)
    save "$data/OTUS_W`x'_secenjlong_final.dta", replace
}

use "$data/OTUS_W1_secenjlong_final.dta", clear
forvalues x = 2/9 {
    append using "$data/OTUS_W`x'_secenjlong_final.dta"
}
egen newid=group(id wave)

merge m:1 m_ using `groups'
tab _merge
drop if _merge==2
drop _merge
rename group group_m
replace group_m=9999 if group_m==.

merge m:1 s1_ using `groups'
tab _merge
drop if _merge==2
drop _merge
rename group group_s1
replace group_s1=9999 if group_s1==.

* slots in which the main activity is paid work
gen eptime=5
keep if group_m==3 | group_m==4
collapse (sum) eptime (mean) workinghometime female-spousewno wave dia_wt_a iqflag ethn* soc_2020, by(newid group_m group_s1)

gen byte wfh4h = (workinghometime == totwork) ///
    if totwork >= 240 & totwork < . & (workinghometime == totwork | totwork - workinghometime >= 240)
label var wfh4h "WFH day: all paid work at home (1) vs >= 4 hours away (0); mixed days missing"

gen group_s1_new=1 if group_s1==9999
replace group_s1_new=2 if group_s1==1 | group_s1==2
replace group_s1_new=1 if group_s1==3 | group_s1==4
replace group_s1_new=3 if group_s1==5
replace group_s1_new=4 if group_s1==6 | group_s1==7
replace group_s1_new=5 if group_s1==8 | group_s1==9 | group_s1==10
replace group_s1_new=6 if group_s1==11
replace group_s1_new=7 if group_s1==12
label var group_s1_new "Secondary activity group while working"

tostring soc_2020, replace format(%12.0g)
gen soc2dig=substr(soc_2020,1,2)
destring soc2dig soc_2020, force replace
replace soc2dig=62 if soc2dig==63
replace soc2dig=0 if soc2dig==.
label var soc2dig "2-digit SOC 2020 (0 = missing)"

* row order used for the paper (see data2_diaries.do)
sort wave dia_wt_a totwork workinghometime newid group_m group_s1
save "$data/OTUS_seclong_final.dta", replace

log close
