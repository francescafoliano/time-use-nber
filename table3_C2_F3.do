********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Secondary activities while the main activity is paid work, on
*           days spent working from home and on-site, November 2022 - March
*           2025:
*             Table 3   all employees: on-site mean, WFH difference (robust
*                       SE, Romano-Wolf p), % of the on-site mean; split of
*                       TV, leisure and wellbeing into music/podcasts/radio,
*                       TV and other leisure (table notes)
*             Table F3  the same for graduates
*             Table C2  full estimates, all employees and graduates
* Input   : data/OTUS_seclong_final.dta, data/OTUS_W*_secenjlong_final.dta,
*           data/groupsons.dta
* Output  : tables/table3_F3.xls (Tables 3 and F3), tables/tableC2.xls
* Assumptions:
*   - Minutes of the first secondary activity in slots whose main activity
*     is paid work; groups: 2 rest, sleep and personal care; 3 travel;
*     4 unpaid work and care; 5 TV, leisure and wellbeing; 6 internet and
*     social media (data3_secondary.do). Diaries without a secondary
*     activity in a group have 0 minutes.
*   - Music/podcasts/radio = secondary activity code 60.
*   - Specification of Table 1; diary weights; robust SEs. Men: WFH; women:
*     WFH + WFH x female.
*   - Romano-Wolf p-values: 4 groups (2, 4, 5, 6) x 2 sexes, 10,000
*     bootstrap replications (rwolf.do).
********************************************************************************

capture log close
log using "../log/table3_C2_F3.log", replace text
clear all
set more off
set maxvar 10000

glo data   "../data"
glo tables "../tables"

if "$RWREPS" == "" global RWREPS 10000
local seed 20261109

local XC "ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"
local X  "female i.wave `XC'"

* split of TV, leisure and wellbeing (secondary code 60 = music, podcasts, radio)
use "$data/groupsons.dta", clear
keep m_ group
tempfile g
save `g'
rename (m_ group) (s1_ group_s1)
tempfile g1
save `g1'
use id wave act m_ s1_ using "$data/OTUS_W1_secenjlong_final.dta", clear
forvalues w = 2/9 {
    append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_ s1_)
}
egen newid = group(id wave)
keep if wave >= 5
merge m:1 m_ using `g', keep(master match) nogen
keep if inlist(group,3,4)
merge m:1 s1_ using `g1', keep(master match) nogen
gen music = 5*(s1_==60)
gen tv    = 5*(group_s1==8)
gen oleis = 5*(inlist(group_s1,9,10) & s1_!=60)
gen leis  = 5*inlist(group_s1,8,9,10)
collapse (sum) music tv oleis leis, by(newid)
tempfile dec
save `dec'

* diary-level minutes of secondary activities while working
use "$data/OTUS_seclong_final.dta", clear
collapse (sum) eptime (mean) workinghometime female-spousewno wfh4h wave dia_wt_a iqflag ethn* soc2dig, by(newid group_s1_new)
reshape wide eptime, i(newid) j(group_s1_new)
foreach y of varlist eptime2-eptime6 {
    replace `y' = 0 if `y' == .
}
keep if wave > 4
gen f_wfh = wfh4h*female
label var eptime2 "Secondary: rest, sleep and personal care"
label var eptime3 "Secondary: travel"
label var eptime4 "Secondary: unpaid work and care"
label var eptime5 "Secondary: TV, leisure and wellbeing"
label var eptime6 "Secondary: internet and social media"

* Romano-Wolf adjusted p-values
do rwolf.do
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar i.wave `XC'
local xs "wfh_m wfh_w female `r(varlist)'"
tempname pr pc
tempfile rw sc
postfile `pr' str8 fam str5 smp str8 var byte sex double(b_rw se_rw p_rw) long n_rw using `rw'
postfile `pc' str8 fam str5 smp double crit long nvalid using `sc'
foreach s in all grad {
    runfam, fam(table3) smp(`s') ys(eptime2 eptime4 eptime5 eptime6) xs(`xs') reps($RWREPS) seed(`seed') post(`pr') postc(`pc')
}
postclose `pr'
postclose `pc'

merge 1:1 newid using `dec', keep(master match)
tab _merge
drop _merge
foreach v in music tv oleis leis {
    replace `v' = 0 if `v' == .
}
assert leis == eptime5

* Tables 3 and F3
tempname pf
tempfile res
postfile `pf' str5 smp str8 var byte sex double(base b se) long n using `res'
foreach s in all grad {
    foreach y in eptime2 eptime4 eptime5 eptime6 music tv oleis {
        if "`s'"=="all" qui reg `y' wfh4h f_wfh `X' [aw=dia_wt_a], robust
        else            qui reg `y' wfh4h f_wfh `X' if ed1==1 [aw=dia_wt_a], robust
        local n = e(N)
        capture drop es
        gen byte es = e(sample)
        qui sum `y' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
        post `pf' ("`s'") ("`y'") (0) (r(mean)) (_b[wfh4h]) (_se[wfh4h]) (`n')
        qui sum `y' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
        local bw = r(mean)
        qui lincom wfh4h + f_wfh
        post `pf' ("`s'") ("`y'") (1) (`bw') (r(estimate)) (r(se)) (`n')
    }
}
postclose `pf'

* Table C2: full estimates, all employees then graduates
local opt "replace"
foreach s in all grad {
    local c = cond("`s'"=="grad", "if ed1==1", "")
    foreach y of varlist eptime2-eptime6 {
        qui reg `y' wfh4h f_wfh `X' `c' [aw=dia_wt_a], robust
        qui lincom wfh4h + f_wfh
        local fwfh = r(estimate)
        local pv_fwfh = r(p)
        local se_fwfh = r(se)
        outreg2 using "$tables/tableC2.xls", ctitle("`s'", "`y'") depvar ///
            adds(WFH Female, `fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
            keep(wfh4h female f_wfh) sortvar(female wfh4h f_wfh) ///
            bdec(3) tdec(3) alpha(.01, .05, .10) excel lab `opt'
        local opt "append"
    }
}

use `res', clear
merge 1:1 smp var sex using `rw', keepusing(p_rw)
tab _merge
drop _merge
gen double pct = 100*b/base
label define sx 0 "Men" 1 "Women"
label values sex sx
format base b se pct %9.2f
format p_rw %6.4f
list smp var sex base b se p_rw pct n, sepby(smp var) noobs
export excel using "$tables/table3_F3.xls", firstrow(variables) replace

log close
