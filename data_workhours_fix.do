********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 12 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Correct the weekly working hours dummies (workhours1-workhours3)
*           for waves 8 and 9. data_long_final_otus.do, data_final_enj_sec.do
*           and data_prod_w8.do built weekly hours as
*               egen workhours = rowtotal(workhoursmain_x workhoursmain_x)
*           i.e. main-job hours counted twice, so that 86% of respondents in
*           waves 8-9 fell in the >40 hours group (22% in waves 5-7).
*           Here weekly hours = main job + second job, as in
*           data_final_otus.do (rowtotal of workhoursmain_x workhourssecond_x;
*           missing counts as 0, as rowtotal does in the original code).
*           The source lines of the three do-files are corrected too, but
*           their per-wave blocks are commented out, so this do-file updates
*           the processed datasets directly. Run after data_wfh_pv.do.
* Assumptions:
*   - Link between raw and processed files: wave, diary weight dia_wt_a,
*     total paid work and paid work at home (unique among diaries with paid
*     work, except one pair in wave 9 with 35 and 40 hours, both in the
*     30-40 group, so the dummies are the same whichever is linked).
*   - Old dummies are kept as workhours1_old-workhours3_old.
*   - Backup of the files before the change: data/backup_workhours_12Nov26/.
********************************************************************************

capture log close
log using "../log/data_workhours_fix.log", replace text
clear all
set more off

glo data "../data"

tempfile h
foreach w in 8 9 {
    use "$data/OTUS_W`w'.dta", clear
    rename *, lower
    gen double totwork = workingtime + workinghometime + workingcafetime
    keep if totwork > 0
    egen double hweek = rowtotal(workhoursmain_`w' workhourssecond_`w')
    keep dia_wt_a totwork workinghometime hweek
    gen byte wave = `w'
    if `w' == 9 append using `h'
    save `h', replace
}

duplicates tag wave dia_wt_a totwork workinghometime, gen(dup)
assert inrange(hweek, 30, 40) if dup
bys wave dia_wt_a totwork workinghometime: keep if _n == 1
drop dup
gen byte n1 = hweek < 30
gen byte n2 = hweek >= 30 & hweek <= 40
gen byte n3 = hweek > 40 & hweek < .
save `h', replace

foreach f in OTUS_final OTUS_mainlong_final OTUS_mainlonghour_final OTUS_seclong_final OTUS_enjlong_final {
    use "$data/`f'.dta", clear
    di as res _n "=== `f' (N = " _N ")"
    capture confirm variable workhours1_old
    if _rc {
        forvalues k = 1/3 {
            clonevar workhours`k'_old = workhours`k'
        }
    }
    capture confirm variable totwork
    local tw = _rc
    if `tw' {

        merge m:1 newid using "$data/OTUS_mainlong_final.dta", keepusing(totwork) keep(master match) nogen
    }
    merge m:1 wave dia_wt_a totwork workinghometime using `h', keep(master match) keepusing(n1 n2 n3)
    tab wave _merge if wave >= 8
    assert _merge == 3 if wave >= 8 & totwork > 0 & totwork < .
    forvalues k = 1/3 {
        replace workhours`k' = n`k' if wave >= 8 & _merge == 3
    }
    drop n1 n2 n3 _merge
    if `tw' drop totwork
    tabstat workhours1 workhours2 workhours3 if wave >= 5, by(wave) format(%5.3f)
    save "$data/`f'.dta", replace
}

use "$data/data_prod.dta", clear
capture drop workhours1 workhours2 workhours3
merge m:1 wave dia_wt_a totwork workinghometime using `h', keep(master match) keepusing(n1 n2 n3)
tab wave _merge
assert _merge == 3
rename (n1 n2 n3) (workhours1 workhours2 workhours3)
drop _merge
label var workhours1 "Usual weekly hours (main + second job) <30"
label var workhours2 "Usual weekly hours 30-40"
label var workhours3 "Usual weekly hours >40"
tabstat workhours1 workhours2 workhours3, by(wave) format(%5.3f)
save "$data/data_prod.dta", replace

log close
