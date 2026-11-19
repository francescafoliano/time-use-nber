********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Author  : F. Foliano, R. Riley, L. Brown
* Purpose : APS columns of Table C3 (comparison of main summary statistics
*           between the Annual Population Survey and OTUS): weighted means
*           and SDs of age bands, female, single and higher education among
*           APS respondents in employment in 2019, 2022 and 2024.
*           The OTUS columns of Table C3 are produced by tableB_desc.do.
*   -> tables/aps.xls
* Assumptions: APS person weights (weight2) as aweights; input
*   data/aps/prediction.dta built by data_aps.do.
********************************************************************************

capture log close
log using "../log/tableC3_aps.log", replace text
clear all
set more off
glo dt1    "../data/aps"
glo tables "../tables"

use "$dt1/prediction", clear

drop age?
gen age1=age<=34
gen age2=age>=35 & age<=44
gen age3=age>=45 & age<=55
gen age4=age>55
label var age1 "Age: less than 34"
label var age2 "Age: 35 to 44"
label var age3 "Age: 45 to 55"
label var age4 "Age: 55+"

keep if year==2019 | year==2022 | year==2024

dtable age1 age2 age3 age4 female single hiqual1 soc_1-soc_10 [aw=weight2], by(year) export("$tables/aps.xls", replace)

log close
