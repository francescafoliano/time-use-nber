********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Respondent characteristics used as controls, built from one OTUS
*           wave in memory. Not run on its own: it is called with -include-
*           by data2_diaries.do, data3_secondary.do and data4_productivity.do
*           inside their loop over waves, with local x = wave number.
* Assumptions:
*   - Employees: work status codes differ across waves (see below); anyone
*     reporting paid work in the diary is also counted as employed.
*   - Paid work (totwork, minutes) = work at the workplace + at home + in
*     other places (wave 1 has no separate "other places" code).
*   - Weekly hours = main + second job (rowtotal: missing counts as 0) from
*     wave 8, when the question was split by job.
*   - Missing answers (negative codes) are a separate category for income,
*     household size and marital status; earnings band 11 is "missing".
********************************************************************************

gen female=(sex==2)
drop sex

gen age1=agebands<=3
gen age2=agebands==4
gen age3=agebands==5
gen age4=agebands>5
drop agebands

* region: same codes in all waves (from wave 4 the ONS order of the last three changes)
egen region=group(rgn)
drop rgn
if wave>=4 {
    recode region (10=12) (11=10) (12=11)
}

* monthly earnings bands (variable renamed in wave 9)
local earn = cond(`x'>8, "monthlyallearnings_`x'", "monthlyearnings_`x'")
replace `earn'=-99 if `earn'<0 | `earn'==. | `earn'==11
tab `earn', g(mincome_)
drop `earn'

gen married=(maritalstatus==2 | maritalstatus==8)
gen marstat_missing=(maritalstatus<0)
gen single=(married==0 & marstat_missing==0)

foreach var of varlist n0to4_`x' n5to10_`x' n11to15_`x' {
    replace `var'=0 if `var'==.
    replace `var'=1 if `var'>0
}
gen child1=(n0to4_`x'==1)
gen child2=(n5to10_`x'==1)
gen child3=(n11to15_`x'==1)
drop n0to4_`x' n5to10_`x' n11to15_`x'

gen ed1=highestqual==1 | highestqual==2
gen ed2=highestqual==3 | highestqual==4
gen ed3=highestqual==5 | highestqual==6 | highestqual<0
drop highestqual

* employees: work status codes by wave
if inlist(wave,1,2)      gen empl=(workstatus_`x'==2 | workstatus_`x'==3)
else if inlist(wave,3,8) gen empl=(workstatus_`x'>=1 & workstatus_`x'<=3)
else if wave==9          gen empl=(empstatagg==1)
else                     gen empl=(workstatus_`x'>=1 & workstatus_`x'<=2)

if wave==1 {
    gen totwork= workingtime+workingothertime
    rename workingothertime workinghometime
}
else {
    gen totwork= workingtime+workinghometime+workingcafetime
}
replace empl=1 if empl==0 & totwork>0
gen atleast4h=totwork>=240

gen coab=lv12w_`x'==1
gen healthcond=healthcond_`x'==1
gen healthcond_lim=(limact_`x'==1 | limact_`x'==2)
gen housetenure=(tenure_`x'==1 | tenure_`x'==2)

gen hhsize1=hhsize_`x'==1
gen hhsize2=hhsize_`x'==2
gen hhsize3=hhsize_`x'>2 & hhsize_`x'<=4
gen hhsize4=hhsize_`x'>4
gen hhsize_missing=hhsize_`x'<0
rename hhsize_`x' Nhhsize

* usual weekly hours: main + second job from wave 8
if wave>=8 {
    egen workhours=rowtotal(workhoursmain_`x' workhourssecond_`x')
    gen workhours1=workhours<30
    gen workhours2=workhours>=30 & workhours<=40
    gen workhours3=workhours>40 & workhours!=.
    rename workhours Nworkhours
}
else {
    gen workhours1=workhours_`x'<30
    gen workhours2=workhours_`x'>=30 & workhours_`x'<=40
    gen workhours3=workhours_`x'>40 & workhours_`x'!=.
    rename workhours_`x' Nworkhours
}

* public sector and supervisory duties: asked from wave 7
if wave>=7 {
    gen publicsector=publicprivate_`x'==2
    gen supervise=supervise_`x'==1
}

gen spousewft=spousework_`x'==1
gen spousewpt=spousework_`x'==2
gen spousewno=spousework_`x'<0 | spousework_`x'>=3

if wave<=3 {
    gen ethn1=ethnicgroup_`x'==1
    gen ethn2=ethnicgroup_`x'==2
    gen ethn3=ethnicgroup_`x'==3 | ethnicgroup_`x'==4
    gen ethn4=ethnicgroup_`x'==5
    gen ethn_missing=ethnicgroup_`x'<0
}
else {
    gen ethn1=ethnicityuk==1
    gen ethn2=ethnicityuk==2 | ethnicityuk==9
    gen ethn3=ethnicityuk==3 | ethnicityuk<=7
    gen ethn4=ethnicityuk==8
    gen ethn_missing=ethnicityuk<0
    drop ethnicityuk
}

label var female "Female"
label var age1 "Age: less than 34"
label var age2 "Age: 35 to 44"
label var age3 "Age: 45 to 55"
label var age4 "Age: 55+"
label var single "Single"
label var Nhhsize "Household size"
label var child1 "Child aged 0-4"
label var child2 "Child aged 5-10"
label var child3 "Child aged 11-15"
label var mincome_1 "Income missing"
label var mincome_2 "Less than £430"
label var mincome_3 "£430 to £780"
label var mincome_4 "£781 to £1,100"
label var mincome_5 "£1,101 to £1,300"
label var mincome_6 "£1,301 to £1,600"
label var mincome_7 "£1,601 to £1,800"
label var mincome_8 "£1,801 to £2,200"
label var mincome_9 "£2,201 to £2,700"
label var mincome_10 "£2,701 to £3,600"
label var mincome_11 "£3,601 or more"
label var ed1 "College degree"
label var ed2 "GCSE-A level"
label var ed3 "Other or no qual."
label var coab "Couple lives together"
label var healthcond "Health problem"
label var healthcond_lim "Limiting health problem"
label var housetenure "Owns the place where they live"
label var hhsize1 "HH size==1"
label var hhsize2 "HH size==2"
label var hhsize3 "HH size==3 or 4"
label var hhsize4 "HH size>4"
label var hhsize_missing "HH size missing"
label var workhours1 "Weekly work hours <30"
label var workhours2 "Weekly work hours 30-40"
label var workhours3 "Weekly work hours >40"
label var Nworkhours "Weekly work hours"
if wave>=7 {
    label var publicsector "Job in public sector"
    label var supervise "Supervises others at work"
}
label var spousewft "Spouse works full time"
label var spousewpt "Spouse works part time"
label var spousewno "Spouse does not work"
label var atleast4h "Paid work >= 240 minutes"

* sample: employees, weekday diaries, some paid work
keep if empl==1
keep if wkorwkd==1
keep if totwork>0
