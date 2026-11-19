********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 12 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Descriptive statistics of Appendix C that depend on the WFH
*           definition: WFH row of Table C1 (by wave) and Tables C4-C7
*           (primary and secondary time use by place of work, sex, and for
*           graduates), under the main definition (wfh4h, Pabilonia-Vernon,
*           see data_wfh_pv.do) and, as a check that reproduces the tables
*           of the draft, under the previous one (wfh4h_ge4h).
*   -> tables/tableC_desc.xls
* Assumptions:
*   - Table C1: unweighted means and SDs, all weekday diaries of waves 5-9
*     (as in the draft, N = 4,869); WFH is missing for diaries with less
*     than 4 hours of paid work and, under the main definition, for mixed days.
*   - Tables C4-C7: weighted (dia_wt_a, aweights) means and SDs, waves 5-9,
*     diaries with a non-missing WFH indicator; C5 and C7 graduates (ed1==1).
*   - Secondary time use (C6-C7): diary-level file as in table2_secondary.do.
********************************************************************************

capture log close
log using "../log/tableC_desc.log", replace text
clear all
set more off

glo data   "../data"
glo tables "../tables"

local P "eptime1 eptime2 totwork eptime5 eptime6 eptime7 eptime8 eptime9 eptime10 eptime11 eptime12 eptime3 eptime4 eptime_oth"
local S "eptime2 eptime3 eptime4 eptime5 eptime6"

tempname pf
tempfile out
postfile `pf' str10 def str6 tab str5 smp str10 var byte sex byte wfh int wave double(m sd) long n using `out'

use "$data/OTUS_mainlong_final.dta", clear
keep if wave >= 5
foreach d in wfh4h wfh4h_ge4h {
    forvalues q = 5/9 {
        qui sum `d' if wave == `q'
        post `pf' ("`d'") ("C1") ("all") ("wfh") (.) (.) (`q') (r(mean)) (r(sd)) (r(N))
    }
}

gen double eptime_oth = 1440 - (eptime1 + eptime2 + totwork + eptime5 + eptime6 + eptime7 + eptime8 + eptime9 + eptime10 + eptime11)
foreach d in wfh4h wfh4h_ge4h {
    foreach s in all grad {
        local c = cond("`s'"=="grad", "& ed1==1", "")
        local t = cond("`s'"=="grad", "C5", "C4")
        forvalues g = 0/1 {
            forvalues h = 0/1 {
                foreach v of local P {
                    qui sum `v' if female==`g' & `d'==`h' `c' [aw=dia_wt_a]
                    post `pf' ("`d'") ("`t'") ("`s'") ("`v'") (`g') (`h') (.) (r(mean)) (r(sd)) (r(N))
                }
            }
        }
    }
}

use "$data/OTUS_seclong_final", clear
collapse (sum) eptime (mean) female ed1 wfh4h wfh4h_ge4h wave dia_wt_a, by(newid group_s1_new)
reshape wide eptime, i(newid) j(group_s1_new)
foreach y of varlist eptime2-eptime6 {
    replace `y' = 0 if `y' == .
}
keep if wave > 4
foreach d in wfh4h wfh4h_ge4h {
    foreach s in all grad {
        local c = cond("`s'"=="grad", "& ed1==1", "")
        local t = cond("`s'"=="grad", "C7", "C6")
        forvalues g = 0/1 {
            forvalues h = 0/1 {
                foreach v of local S {
                    qui sum `v' if female==`g' & `d'==`h' `c' [aw=dia_wt_a]
                    post `pf' ("`d'") ("`t'") ("`s'") ("`v'") (`g') (`h') (.) (r(mean)) (r(sd)) (r(N))
                }
            }
        }
    }
}
postclose `pf'

use `out', clear
format m sd %9.3f
list if def=="wfh4h" & (tab=="C1" | var=="eptime1" | var=="eptime2"), sepby(tab) noobs
export excel using "$tables/tableC_desc.xls", firstrow(variables) replace

log close
