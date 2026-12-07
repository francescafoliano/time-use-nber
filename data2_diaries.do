********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Diary files with the main activity of each 5-minute slot, and the
*           diary-level file with minutes in each activity group, the WFH
*           indicator, controls and the 2-digit SOC code.
* Input   : data/OTUS_W*.dta, data/occ/OTUS_W*_occ.dta, data/groupsons.dta
* Output  : data/OTUS_W1_mainlong_final.dta ... OTUS_W9_mainlong_final.dta
*           (one row per diary and slot), data/OTUS_mainlong_final.dta (one
*           row per diary)
* Assumptions:
*   - Activity groups from groupsons.dta (1 sleep, 2 personal care, 3 paid
*     work away from home, 4 paid work at home, 5 travel, 6 unpaid work,
*     7 unpaid care, 8 TV, 9 leisure, 10 wellbeing/fitness, 11 internet and
*     social media, 12 other). Slots without an activity between 00:00 and
*     06:55 (slots 241-288 and 1-35) are counted as sleep.
*   - WFH (Pabilonia and Vernon, 2022): wfh4h = 1 if all paid work is done
*     at home, 0 if at least 4 hours of paid work are done away from home;
*     missing for mixed days and for diaries with less than 4 hours of paid
*     work.
*   - 2-digit SOC 2020: group 63 merged with 62; 0 = missing (kept as a
*     separate category in the models).
********************************************************************************

capture log close
log using "../log/data2_diaries.log", replace text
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
    drop s1_* s2_* s3_* s4_* s5_*

    merge 1:1 serial using "$data/occ/OTUS_W`x'_occ.dta"
    tab _merge
    drop if _merge==2
    drop _merge

    include data0_covariates.do

    keep wave female age* region child* single ed* mincome* totwork working*time coab-spousewno ethn* atleast4h soc_2020 iqflag dia_wt_a m_*

    * slots 1-288 = 04:00-04:05 ... 03:55-04:00
    local c = 1
    foreach var of varlist m_0400_0405-m_0355_0400 {
        rename `var' m_`c'
        local ++c
    }
    gen id=_n
    reshape long m_, i(id) j(act)
    save "$data/OTUS_W`x'_mainlong_final.dta", replace
}

use "$data/OTUS_W1_mainlong_final.dta", clear
forvalues x = 2/9 {
    append using "$data/OTUS_W`x'_mainlong_final.dta"
}
egen newid=group(id wave)

merge m:1 m_ using `groups'
tab _merge
drop if _merge==2
drop _merge s1_
rename group group_m
replace group_m=9999 if group_m==.
replace group_m=1 if (group_m==9999 & act>=241) | (group_m==9999 & act<36)

* minutes in each activity group per diary
gen eptime=5
collapse (sum) eptime (mean) workinghometime workingtime workingcafetime female-spousewno wave iqflag ethn* dia_wt_a soc_2020, by(newid group_m)

gen byte wfh4h = (workinghometime == totwork) ///
    if totwork >= 240 & totwork < . & (workinghometime == totwork | totwork - workinghometime >= 240)
label var wfh4h "WFH day: all paid work at home (1) vs >= 4 hours away (0); mixed days missing"

reshape wide eptime, i(newid) j(group_m)
foreach y of varlist eptime1-eptime12 {
    replace `y'=0 if `y'==.
}
label var eptime1  "Minutes: sleep"
label var eptime2  "Minutes: personal care"
label var eptime3  "Minutes: paid work away from home"
label var eptime4  "Minutes: paid work at home"
label var eptime5  "Minutes: travel"
label var eptime6  "Minutes: unpaid work"
label var eptime7  "Minutes: unpaid care"
label var eptime8  "Minutes: watching TV"
label var eptime9  "Minutes: leisure"
label var eptime10 "Minutes: wellbeing and fitness"
label var eptime11 "Minutes: internet and social media"
label var eptime12 "Minutes: other"
label var totwork  "Minutes: paid work"

tostring soc_2020, replace
gen soc2dig=substr(soc_2020,1,2)
destring soc2dig soc_2020, force replace
replace soc2dig=62 if soc2dig==63
replace soc2dig=0 if soc2dig==.
label var soc2dig "2-digit SOC 2020 (0 = missing)"

* row order: the bootstrap draws of the Romano-Wolf p-values depend on it;
* this is the order used for the paper
sort wave dia_wt_a totwork workinghometime newid
count
tab wave wfh4h, m
save "$data/OTUS_mainlong_final.dta", replace

log close
