********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Author  : F. Foliano, R. Riley, L. Brown
* Purpose : import the OTUS wave 1-9 csv files (ONS/UKDS) and save them
*           as Stata files. -> data/OTUS_W1.dta ... OTUS_W9.dta
* Run from the do/ folder (master.do). Paths are relative.
********************************************************************************

clear
set maxvar 10000
glo data "../data"
glo figures "../figures"
glo tables "../tables"

clear
import delimited "$data/OTUS_W1_2020.csv"

ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W1.dta", replace

clear
import delimited "$data/OTUS_W2_2020.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W2.dta", replace

clear
import delimited "$data/OTUS_W3_2021.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W3.dta", replace

clear
import delimited "$data/OTUS_W4_2022.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W4.dta", replace

clear
import delimited "$data/OTUS_W5_2022.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W5.dta", replace

clear
import delimited "$data/OTUS_W6_2023.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W6.dta", replace

clear
import delimited "$data/OTUS_W7_2023.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W7.dta", replace

clear
import delimited "$data/OTUS_W8_2024.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W8.dta", replace

clear
import delimited "$data/OTUS_W9_2025.csv"
ds, has(type string)
local e=r(varlist)
foreach x of varlist `e'        {
	destring `x', replace
}
save "$data/OTUS_W9.dta", replace
