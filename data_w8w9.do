********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Author  : F. Foliano, R. Riley, L. Brown
* Purpose : work episodes with self-perceived productivity and enjoyment,
*           waves 8-9 (March 2024, March 2025). -> data/data_prod.dta
* Run from the do/ folder (master.do). Paths are relative.
********************************************************************************

clear
clear matrix
clear mata
set maxvar 10000
glo data "../data"
glo datao "../data/occ"
glo data "../data"
glo figures "../figures"
glo out "../tables"

import delimited "../data/groupsons.csv", clear

tempfile groups
save "`groups'"

foreach d in OTUS_W8_2024 OTUS_W9_2025 {
import delimited "../data/`d'_prod.csv", clear

local i=substr("`d'",7,1)
gen wave=substr("`d'",7,1)
destring wave, force replace
drop s2_* s3_* s4_* s5_* *_s?

ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}

merge 1:1 serial using "$datao/OTUS_W`i'_occ.dta"
drop if _merge==2
drop _merge

gen female=(sex==2)
drop sex

gen age1=agebands<=3
gen age2=agebands==4
gen age3=agebands==5
gen age4=agebands>5
drop agebands

egen region=group(rgn)
drop rgn
if wave>=4{
	recode region (10=12) (11=10) (12=11)
	}

if wave>8 {
replace monthlyallearnings_`i'=-99 if monthlyallearnings_`i'<0 | monthlyallearnings_`i'==. | monthlyallearnings_`i'==11
tab monthlyallearnings_`i', g(mincome_)
drop monthlyallearnings_`i'
}

else if wave<=8 {
replace monthlyearnings_`i'=-99 if monthlyearnings_`i'<0 | monthlyearnings_`i'==. | monthlyearnings_`i'==11
tab monthlyearnings_`i', g(mincome_)
drop monthlyearnings_`i'
}

gen married=(maritalstatus==2 | maritalstatus==8)
gen marstat_missing=(maritalstatus<0)
gen single=(married==0 & marstat_missing==0)

foreach var of varlist n0to4_`i' n5to10_`i' n11to15_`i' {

	replace `var'=0 if `var'==.
	replace `var'=1 if `var'>0
}

gen child1=(n0to4_`i'==1)
gen child2=(n5to10_`i'==1)
gen child3=(n11to15_`i'==1)
drop n0to4_`i' n5to10_`i' n11to15_`i'

gen ed1=highestqual==1 | highestqual==2
gen ed2=highestqual==3 | highestqual==4
gen ed3=highestqual==5 | highestqual==6 | highestqual<0
drop highestqual

if wave==1 {
gen empl=( workstatus_`i'==2 | workstatus_`i'==3)
}

else if wave==2  {
gen empl=(workstatus_`i'==2 | workstatus_`i'==3)
}

else if wave==8 | wave==3  {
gen empl=(workstatus_`i'>=1 & workstatus_`i'<=3)
}

else if wave>3 & wave<8 {
gen empl=( workstatus_`i'>=1 & workstatus_`i'<=2)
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

gen coab=lv12w_`i'==1

gen healthcond=healthcond_`i'==1

gen healthcond_lim=(limact_`i'==1 | limact_`i'==2)

gen housetenure=(tenure_`i'==1 | tenure_`i'==2)

gen hhsize1=hhsize_`i'==1
gen hhsize2=hhsize_`i'==2
gen hhsize3=hhsize_`i'>2 & hhsize_`i'<=4
gen hhsize4=hhsize_`i'>4
gen hhsize_missing=hhsize_`i'<0
rename hhsize_`i' Nhhsize

if wave>=8 {

egen workhours=rowtotal(workhoursmain_`i' workhourssecond_`i')
gen workhours1=workhours<30
gen workhours2=workhours>=30 & workhours<=40
gen workhours3=workhours>40 & workhours!=.
rename workhours Nworkhours
}

else if wave<8 {
gen workhours1=workhours_`i'<30
gen workhours2=workhours_`i'>=30 & workhours_`i'<=40
gen workhours3=workhours_`i'>40 & workhours_`i'!=.
rename workhours_`i' Nworkhours
}

if wave>=7 {

gen publicsector=publicprivate_`i'==2

gen supervise=supervise_`i'==1
}

gen spousewft=spousework_`i'==1
gen spousewpt=spousework_`i'==2
gen spousewno=spousework_`i'<0 | spousework_`i'>=3

if wave<=3 {
gen ethn1=ethnicgroup_`i'==1
gen ethn2=ethnicgroup_`i'==2
gen ethn3=ethnicgroup_`i'==3 | ethnicgroup_`i'==4
gen ethn4=ethnicgroup_`i'==5
gen ethn_missing=ethnicgroup_`i'<0
}

else if wave>=4 {
gen ethn1=ethnicityuk==1
gen ethn2=ethnicityuk==2 | ethnicityuk==9
gen ethn3=ethnicityuk==3 | ethnicityuk<=7
gen ethn4=ethnicityuk==8
gen ethn_missing=ethnicityuk<0
drop ethnicityuk
}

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

keep wave female age* region* child* single ed* mincome* satis happy anxious worth  totwork workinghometime coab-spousewno atleast4h ethn* publicsector supervise soc_2020  ///
iqflag dia_wt_a nrweight  m_* enj* prod*

local c=1

foreach var of varlist m_0400_0405-m_0355_0400 {
	rename `var' m_`c'
	local  c= `c'+1
}

local c=1

gen id=_n

reshape long m_ enj prod, i(id) j(act)

egen newid=group(id wave)

merge m:1 m_ using "`groups'"
drop if _merge==2
drop _merge
rename group group_m
replace group_m=9999 if group_m==.

gen wfh= workinghometime>0
gen wfh4h= workinghometime>=240
replace wfh4h=. if atleast4h==0

sort newid act
bys newid: gen newid_group = 1 if _n==1

forval x=1(1)100 {
bys newid: replace newid_group = newid_group[_n-1] if m_[_n]==m_[_n-1] & _n>1 & `i'>0
bys newid: replace newid_group = newid_group[_n-1]+1 if m_[_n]!=m_[_n-1] & _n>1 &  `i'>0
}

keep if group_m==3 | group_m==4
gen eptime=5

collapse (sum) eptime (mean) enj prod (mean) wfh4h m_ wave group_m workinghometime totwork female-ed3 healthcond housetenure-hhsize_missing dia_wt_a nrweight iqflag ethn* publicsector supervise soc_2020, by(newid newid_group )

save "$data/data_prod`i'", replace
}

clear
use "$data/data_prod8"

append using "$data/data_prod9"
tostring soc_2020, replace
gen soc2dig=substr(soc_2020,1,2)
gen soc1dig=substr(soc_2020,1,1)
destring soc2dig soc_2020 soc1dig, force replace

replace soc2dig=62 if soc2dig==63
replace soc2dig=0 if soc2dig==.
replace soc1dig=0 if soc1dig==.
save "$data/data_prod", replace
