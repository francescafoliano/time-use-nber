********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Time use by place of work and sex, waves 5-9 (Appendix B):
*             Table B4  main activities, all employees
*             Table B5  main activities, graduates
*             Table B6  secondary activities while working, all employees
*             Table B7  secondary activities while working, graduates
* Input   : data/OTUS_mainlong_final.dta, data/OTUS_seclong_final.dta
* Output  : tables/tableB4_B7.xls (mean, SD and N by table, variable, sex
*           and place of work)
* Assumptions:
*   - Weighted (diary weights, aweights) means and SDs; diaries with a
*     non-missing WFH indicator; graduates = ed1==1.
*   - Other activities and unrecorded time = 1,440 minutes minus the listed
*     activities, so that each column adds up to 24 hours.
*   - Secondary activities: diary-level file as in table3_C2_F3.do.
********************************************************************************

capture log close
log using "../log/tableB4_B7.log", replace text
clear all
set more off

glo data   "../data"
glo tables "../tables"

local P "eptime1 eptime2 totwork eptime5 eptime6 eptime7 eptime8 eptime9 eptime10 eptime11 eptime12 eptime3 eptime4 eptime_oth"
local S "eptime2 eptime3 eptime4 eptime5 eptime6"

tempname pf
tempfile out
postfile `pf' str3 tab str10 var byte sex byte wfh double(m sd) long n using `out'

use "$data/OTUS_mainlong_final.dta", clear
keep if wave >= 5
gen double eptime_oth = 1440 - (eptime1 + eptime2 + totwork + eptime5 + eptime6 + eptime7 + eptime8 + eptime9 + eptime10 + eptime11)
foreach s in all grad {
    local c = cond("`s'"=="grad", "& ed1==1", "")
    local t = cond("`s'"=="grad", "B5", "B4")
    forvalues g = 0/1 {
        forvalues h = 0/1 {
            foreach v of local P {
                qui sum `v' if female==`g' & wfh4h==`h' `c' [aw=dia_wt_a]
                post `pf' ("`t'") ("`v'") (`g') (`h') (r(mean)) (r(sd)) (r(N))
            }
        }
    }
}

use "$data/OTUS_seclong_final.dta", clear
collapse (sum) eptime (mean) female ed1 wfh4h wave dia_wt_a, by(newid group_s1_new)
reshape wide eptime, i(newid) j(group_s1_new)
foreach y of varlist eptime2-eptime6 {
    replace `y' = 0 if `y' == .
}
keep if wave > 4
foreach s in all grad {
    local c = cond("`s'"=="grad", "& ed1==1", "")
    local t = cond("`s'"=="grad", "B7", "B6")
    forvalues g = 0/1 {
        forvalues h = 0/1 {
            foreach v of local S {
                qui sum `v' if female==`g' & wfh4h==`h' `c' [aw=dia_wt_a]
                post `pf' ("`t'") ("`v'") (`g') (`h') (r(mean)) (r(sd)) (r(N))
            }
        }
    }
}
postclose `pf'

use `out', clear
label define sx 0 "Men" 1 "Women"
label values sex sx
label define wf 0 "On-site" 1 "WFH"
label values wfh wf
format m sd %9.3f
list if inlist(var, "eptime1", "totwork", "eptime2"), sepby(tab) noobs
export excel using "$tables/tableB4_B7.xls", firstrow(variables) replace

log close
