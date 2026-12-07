********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Files for the timing of activities across the day, November 2022
*           - March 2025: minutes in each activity in each clock hour, and
*           the shape of the working day (start, end, span, blocks of paid
*           work, non-work minutes within the working day).
* Input   : data/OTUS_W5-W9_mainlong_final.dta, data/OTUS_mainlong_final.dta,
*           data/groupsons.dta, data/OTUSclock.dta
* Output  : data/OTUS_houract.dta (one row per diary and clock hour),
*           data/OTUS_daystruct.dta (one row per diary)
* Assumptions:
*   - Diaries start at 04:00; OTUSclock.dta maps the 288 slots to clock
*     hours. newid = group(id wave) over waves 1-9, as in data2_diaries.do.
*   - Activity categories as in Table 1: paid work = groups 3-4; sleep 1
*     (missing slots 00:00-06:55 counted as sleep); personal care 2; travel
*     5; unpaid work 6; care 7; TV 8; leisure 9 (incl. "on a work break",
*     code 59, also counted separately); wellbeing and fitness 10; other =
*     11, 12 and missing.
*   - Working day: from the start of the first to the end of the last slot
*     of paid work; a block is a run of consecutive slots of paid work.
*   - Diaries with a missing WFH indicator (mixed days) are dropped.
********************************************************************************

capture log close
log using "../log/data5_timing.log", replace text
clear all
set more off
set maxvar 10000

glo data "../data"

local C "wave female wfh4h totwork dia_wt_a soc2dig ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 region mincome_1-mincome_11 ethn1"

use "$data/groupsons.dta", clear
keep m_ group
tempfile groups
save `groups'
use "$data/OTUSclock.dta", clear
keep act hrs
tempfile clock
save `clock'

use id wave act m_ using "$data/OTUS_W1_mainlong_final.dta", clear
forvalues w = 2/9 {
    append using "$data/OTUS_W`w'_mainlong_final.dta", keep(id wave act m_)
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

* shape of the working day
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

* minutes in each activity in each clock hour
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

merge m:1 newid using "$data/OTUS_mainlong_final.dta", keepusing(`C' eptime*)
tab _merge
keep if _merge == 3
drop _merge
merge m:1 newid using `ds'
tab _merge
drop _merge

keep if wfh4h < .
gen f_wfh = female*wfh4h
label var f_wfh "WFH x Female"
save "$data/OTUS_houract.dta", replace

bys newid: keep if _n == 1
keep newid f_wfh `C' start end span nblk gap gbrk gtrav gpc gleis gunp gcare goth
order newid wave female wfh4h f_wfh
count
save "$data/OTUS_daystruct.dta", replace

log close
