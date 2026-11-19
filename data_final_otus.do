********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Author  : F. Foliano, R. Riley, L. Brown
* Purpose : diary-level files by wave and pooled, and the files used for
*           the comparison of WFH over time (Figure 2).
*           -> data/OTUS_W*_final.dta, OTUS_final.dta, data_for_comparison_*.dta
* Run from the do/ folder (master.do). Paths are relative.
********************************************************************************

clear
clear matrix
clear mata
set maxvar 10000
glo data "../data"
glo figures "../figures"
glo tables "../tables"

foreach x in 1 2 3 4 5 6 7 8 9 {
use "$data/OTUS_W`x'.dta", clear
rename *, lower

gen wave=`x'
drop m_* s1_* s2_* s3_* s4_* s5_*

gen female=(sex==2)
drop sex

gen age1=agebands<=3
gen age2=agebands==4
gen age3=agebands==5
gen age4=agebands>5
drop agebands

tab rgn, g(region_)
drop rgn

if wave>8 {
replace monthlyallearnings_`x'=-99 if monthlyallearnings_`x'<0 | monthlyallearnings_`x'==. | monthlyallearnings_`x'==11
tab monthlyallearnings_`x', g(mincome_)
drop monthlyallearnings_`x'
}

else if wave<=8 {
replace monthlyearnings_`x'=-99 if monthlyearnings_`x'<0 | monthlyearnings_`x'==. | monthlyearnings_`x'==11
tab monthlyearnings_`x', g(mincome_)
drop monthlyearnings_`x'
}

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

if wave==1 {
gen empl=( workstatus_`x'==2 | workstatus_`x'==3)
}

else if wave==2  {
gen empl=(workstatus_`x'==2 | workstatus_`x'==3)
}

else if wave==8 | wave==3  {
gen empl=(workstatus_`x'>=1 & workstatus_`x'<=3)
}

else if wave>3 & wave<8 {
gen empl=( workstatus_`x'>=1 & workstatus_`x'<=2)
}

else if wave==9 {
	gen empl=(empstatagg==1)
}

if wave==1 {
gen totwork= workingtime+workingothertime
rename workingothertime workinghometime
sum workingtime workinghometime totwork
}

else if wave>1 {
gen totwork= workingtime+workinghometime+workingcafetime
sum workingtime workinghometime workingcafetime totwork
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

if wave>=8 {

egen workhours=rowtotal(workhoursmain_`x' workhourssecond_`x')
gen workhours1=workhours<30
gen workhours2=workhours>=30 & workhours<=40
gen workhours3=workhours>40 & workhours!=.
rename workhours Nworkhours
}

else if wave<8 {
gen workhours1=workhours_`x'<30
gen workhours2=workhours_`x'>=30 & workhours_`x'<=40
gen workhours3=workhours_`x'>40 & workhours_`x'!=.
rename workhours_`x' Nworkhours
}

if wave>=7 {
gen publicsector=publicprivate_`x'==2

gen supervise=supervise_`x'==1
}

gen spousewft=spousework_`x'==1
gen spousewpt=spousework_`x'==2
gen spousewno=spousework_`x'<0 | spousework_`x'>=3

label var happy "How happy did you feel yesterday"
label var worth "To what extent things you do worthwhile"
label var satis "Sat with: How diss/satisfied with life nowadays"
label var anxious "How anxious did you feel yesterday"
label var female "Female"
label var age1 "Age: less than 34"
label var age2 "Age: 35 to 44"
label var age3 "Age: 45 to 55"
label var age4 "Age: 55+"

label var single "Single"
label var Nhhsize "Household size"

label var child1	"N of Children age 0-4"
label var child2 "N of Children age 5-10"
label var child3 "N of Children age 11-15"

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

label var coab "whether couple lives together"
label var healthcond "Health problem"
label var healthcond_lim "Limiting health problem"
label var housetenure "Whether owns place where they live"
label var hhsize1 "HH size==1"
label var hhsize2 "HH size==2"
label var hhsize3 "HH size==3 or 4"
label var hhsize4 "HH size>4"
label var hhsize_missing "HH size missing"
label var workhours1 "Work hours<=30"
label var workhours2 "30< Work hours<=40 "
label var workhours3 "Work hours>40"
label var Nworkhours "N of work hours"

if wave>=7 {
label var publicsector "Job in public sector"
label var supervise "Whether supervise others at work"

}
label var spousewft "Whether spouse works full time"
label var spousewpt "Whether spouse works part time"
label var spousewno "Whether spouse doesn't work"
label var atleast4h "Whether paid work>=240 mins"

keep if empl==1
keep if wkorwkd==1
keep if totwork>0

foreach y in satis happy anxious worth {
	rename `y'_`x' `y'
	gen I`y'=(`y'>=8)
}

keep wave female age* region* child? single ed* mincome* satis happy anxious worth I* totwork workinghometime workingtime coab-spousewno atleast4h ///
dia_wt_a nrweight
save "$data/OTUS_W`x'_final.dta",  replace

}

use "$data/OTUS_W1_final.dta", clear
 foreach x in 2 3 4 5 6 7 8 9 {
 	append using "$data/OTUS_W`x'_final.dta"
 }

tab wave, g(wave_)
gen base=0
gen f_wave_1=female*wave_1
gen f_wave_2=female*wave_2
gen f_wave_3=female*wave_3
gen f_wave_4=female*wave_4
gen f_wave_5=female*wave_5
gen f_wave_6=female*wave_6
gen f_wave_7=female*wave_7
gen f_wave_8=female*wave_8
gen f_wave_9=female*wave_9

label var wave_1 "Mar/Apr20"
label var wave_2 "Sep/Oct20"
label var wave_3 "Mar21"
label var wave_4 "Mar22"
label var wave_5 "Nov22"
label var wave_6 "Mar23"
label var wave_7 "Sep/Oct23"
label var wave_8 "Mar24"
label var wave_9 "Mar25"

label var f_wave_1 "Mar/Apr 2020*Female"
label var f_wave_2 "Sep/Oct2020*Female"
label var f_wave_3 "Mar 2021*Female"
label var f_wave_4 "Mar 2022*Female"
label var f_wave_5 "Nov 2022*Female"
label var f_wave_6 "Mar 2023*Female"
label var f_wave_7 "Sep/Oct 2023*Female"
label var f_wave_8 "Mar 2024*Female"
label var f_wave_9 "Mar 2025*Female"

gen wfh= workinghometime>0
gen wfh4h= workinghometime>=240
replace wfh4h=. if totwork<240
gen wfhonly= workinghometime==totwork

save "$data/OTUS_final.dta",  replace

bys wave: sum totwork workinghometime if female==0
bys wave: sum totwork workinghometime if female==1
bys wave: tab female

use "$data/OTUS_final.dta", clear
preserve
drop if atleast4h==0
collapse totwork workinghometime, by(wave female)
save "$data/data_for_comparison_all", replace
restore

preserve
drop if atleast4h==0
collapse totwork workinghometime [aw=dia_wt_a], by(wave female)
save "$data/data_for_comparison_allw", replace
restore

preserve
drop if atleast4h==0
collapse totwork workinghometime, by(wave female wfh)
save "$data/data_for_comparison_intensive1_4hrs", replace
restore

preserve
drop if atleast4h==0
collapse totwork workinghometime [aw=dia_wt_a], by(wave female wfh)
save "$data/data_for_comparison_intensive1_4hrsw", replace
restore

preserve
drop if atleast4h==0
collapse totwork workinghometime, by(wave female wfh4h)
save "$data/data_for_comparison_intensive2_4hrs", replace
restore

preserve
drop if atleast4h==0
collapse totwork workinghometime [aw=dia_wt_a], by(wave female wfh4h)
save "$data/data_for_comparison_intensive2_4hrsw", replace
restore

preserve
drop if atleast4h==0
collapse totwork workinghometime, by(wave female wfhonly)
save "$data/data_for_comparison_intensive3_4hrs", replace
restore

preserve
drop if atleast4h==0
collapse totwork workinghometime [aw=dia_wt_a], by(wave female wfhonly)
save "$data/data_for_comparison_intensive3_4hrsw", replace
restore

preserve
drop if atleast4h==0
collapse wfh wfh4h wfhonly, by(wave female)
save "$data/data_for_comparison_diaries_4hrs", replace
restore

preserve
drop if atleast4h==0
collapse wfh wfh4h wfhonly [aw=dia_wt_a], by(wave female)
save "$data/data_for_comparison_diaries_4hrsw", replace
restore
