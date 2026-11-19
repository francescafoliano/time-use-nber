********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Author  : F. Foliano, R. Riley, L. Brown
* Purpose : extract the SOC 2020 occupation code supplied with each OTUS
*           wave (.sav files). -> data/occ/OTUS_W1_occ.dta ... OTUS_W9_occ.dta
* Note    : only the SOC code supplied in each wave's file is used; no
*           information from other waves of the same respondent.
* Run from the do/ folder (master.do). Paths are relative.
********************************************************************************

clear
set maxvar 10000
glo data "../data/occ"
glo figures "../figures"
glo tables "../tables"

clear
import spss "$data/OTUS_W1_2020.sav"

ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}

keep Serial WkOrWkd SOC_2020
rename *, lower

save "$data/OTUS_W1_occ.dta", replace

clear
import spss "$data/OTUS_W2_2020.sav"

keep Serial WkOrWkd SOC_2020
rename *, lower

save "$data/OTUS_W2_occ.dta", replace

clear
import spss "$data/OTUS_W3_2021.sav"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}

keep Serial WkOrWkd SOC_2020
rename *, lower

save "$data/OTUS_W3_occ.dta", replace

clear
import spss "$data/OTUS_W4_2022.sav"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
keep Serial WkOrWkd SOC_2020
rename *, lower

save "$data/OTUS_W4_occ.dta", replace

clear
import spss "$data/OTUS_W5_2022.sav"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
keep Serial WkOrWkd SOC_2020
rename *, lower

save "$data/OTUS_W5_occ.dta", replace

clear
import spss "$data/OTUS_W6_2023.sav"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
keep Serial WkOrWkd SOC_2020
rename *, lower

save "$data/OTUS_W6_occ.dta", replace

clear
import spss "$data/OTUS_W7_2023.sav"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
keep Serial WkOrWkd SOC_2020

rename *, lower

save "$data/OTUS_W7_occ.dta", replace

clear
import spss "$data/OTUS_W8_2024.sav"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
keep Serial WkOrWkd SOC_2020

rename *, lower

save "$data/OTUS_W8_occ.dta", replace

clear
import spss "$data/OTUS_W9_2025.sav"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}

keep Serial WkOrWkd SOC_2020
rename *, lower

save "$data/OTUS_W9_occ.dta", replace
