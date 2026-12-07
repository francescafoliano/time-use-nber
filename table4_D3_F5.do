********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Enjoyment of the day on days spent working from home and
*           on-site, November 2022 - March 2025:
*             Table 4   all employees. Panel A: day-level enjoyment
*                       (regressions); Panel B: decomposition of the raw
*                       difference in the enjoyment of waking time into time
*                       allocation and enjoyment within activities
*             Table F5  the same for graduates
*             Table D3  contributions of each activity to the decomposition,
*                       all employees
*           Also the numbers in the notes: enjoyment of the 24 hours incl.
*           sleep, the women - men difference, the share of time with an
*           enjoyment rating.
* Input   : data/OTUS_W*_secenjlong_final.dta, data/OTUS_mainlong_final.dta,
*           data/groupsons.dta
* Output  : tables/table4_F5.xls (Panel A), tables/table4_D3_F5_decomp.xls
*           (Panel B and Table D3)
* Assumptions:
*   - Day-level measures from the 5-minute slots of each diary (a slot has
*     the enjoyment of its episode, so means over slots weight episodes by
*     their duration); slots without enjoyment are excluded. Waking time =
*     all activities except sleep; paid work = groups 3 and 4.
*   - Panel A: specification of Table 1, diary weights (pweights), robust
*     SEs; men's and women's WFH differences = coefficients on WFH x men
*     and WFH x women. Conventional p-values.
*   - Panel B (no controls): E^H - E^O = sum_a (s_a^H - s_a^O) e_a^O
*     [allocation] + sum_a s_a^H (e_a^H - e_a^O) [within], with s_a the
*     share of waking time in activity a (computed in each diary, averaged
*     with diary weights) and e_a its mean enjoyment (weights = diary weight
*     x share). Bootstrap SEs: diaries resampled, 999 replications.
*   - Table D3: allocation contribution (s_a^H - s_a^O)(e_a^O - E^O).
********************************************************************************

capture log close
log using "../log/table4_D3_F5.log", replace text
clear all
set more off
set maxvar 10000

glo data   "../data"
glo tables "../tables"

if "$BSREPS" == "" global BSREPS 999
local seed 20261113

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

use "$data/groupsons.dta", clear
keep m_ group
tempfile g
save `g'
use id wave act m_ enj using "$data/OTUS_W1_secenjlong_final.dta", clear
forvalues w = 2/9 {
    append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_ enj)
}
egen newid = group(id wave)
keep if wave >= 5
merge m:1 m_ using `g', keep(master match)
tab _merge
drop _merge

gen byte cat = group
replace cat = 3  if group == 4
replace cat = 11 if group == 12
replace cat = 1  if group == . & (act >= 241 | act < 36)
replace cat = 11 if group == . & cat == .
label define cat 1 "Sleep" 2 "Personal care" 3 "Paid work" 5 "Travel" 6 "Unpaid work" ///
    7 "Unpaid care" 8 "Watching TV" 9 "Leisure" 10 "Wellbeing/fitness" 11 "Other"
label values cat cat
gen byte wake = cat != 1
gen byte rated = enj < .
di as res "share of slots with enjoyment, waking time:"
sum rated if wake
preserve
keep newid cat wake rated
tempfile slots
save `slots'
restore

* day-level measures
preserve
gen double e_wake = enj if wake & rated
gen double e_work = enj if cat == 3 & rated
gen double e_nonw = enj if wake & cat != 3 & rated
gen double l_wake = 100*(enj <= 3) if wake & rated
gen double h_wake = 100*(enj >= 6) if wake & rated
gen double e_all  = enj if rated
collapse (mean) enj_wake=e_wake enj_work=e_work enj_nonw=e_nonw low_wake=l_wake high_wake=h_wake enj_all=e_all, by(newid)
label var enj_wake  "Mean enjoyment, waking time (1-7)"
label var enj_work  "Mean enjoyment, paid work (1-7)"
label var enj_nonw  "Mean enjoyment, waking time outside paid work (1-7)"
label var low_wake  "% of waking time rated 1-3"
label var high_wake "% of waking time rated 6-7"
label var enj_all   "Mean enjoyment, 24 hours incl. sleep (1-7)"
tempfile day
save `day'
restore

* minutes and enjoyment by diary and activity (for the decomposition)
keep if wake & rated
collapse (count) n=enj (sum) se=enj, by(newid cat)
tempfile dcat
save `dcat'

* Panel A: regressions
use "$data/OTUS_mainlong_final.dta", clear
keep if wave > 4 & wfh4h < .
merge 1:1 newid using `day', keep(master match)
tab _merge
assert _merge == 3
drop _merge
count
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female

tempname pf
tempfile res
postfile `pf' str5 smp str9 var byte sex double(base b se p) long n using `res'
foreach s in all grad {
    local c = cond("`s'"=="grad", "if ed1==1", "")
    foreach y in enj_wake enj_work enj_nonw low_wake high_wake enj_all {
        qui reg `y' wfh_m wfh_w female `X' `c' [pw=dia_wt_a], vce(robust)
        capture drop es
        gen byte es = e(sample)
        local n = e(N)
        foreach v in m w {
            local sx = cond("`v'"=="m", 0, 1)
            local b  = _b[wfh_`v']
            local se = _se[wfh_`v']
            local p  = 2*ttail(e(df_r), abs(`b'/`se'))
            qui sum `y' if es & wfh4h==0 & female==`sx' [aw=dia_wt_a]
            post `pf' ("`s'") ("`y'") (`sx') (r(mean)) (`b') (`se') (`p') (`n')
        }
    }
}
postclose `pf'

* table notes: difference between women and men in the WFH difference
foreach s in all grad {
    local c = cond("`s'"=="grad", "if ed1==1", "")
    foreach y in enj_wake enj_nonw {
        qui reg `y' wfh_m wfh_w female `X' `c' [pw=dia_wt_a], vce(robust)
        qui lincom wfh_w - wfh_m
        di as txt "Women - men, `s' `y': " as res %6.3f r(estimate) ///
           as txt " (" as res %5.3f r(se) as txt "), p = " as res %5.3f r(p)
    }
}

preserve
use `res', clear
gen double pct = 100*b/base
label define sx 0 "Men" 1 "Women"
label values sex sx
format base b se pct %9.3f
format p %6.4f
list smp var sex base b se p n, sepby(smp var) noobs
export excel using "$tables/table4_F5.xls", firstrow(variables) replace
restore

* table notes: share of waking time with an enjoyment rating, by activity and day
keep newid female wfh4h ed1 dia_wt_a
tempfile dchar
save `dchar'
use `slots', clear
merge m:1 newid using `dchar', keep(match)
tab _merge
drop _merge
table cat wfh4h if wake, statistic(mean rated) nformat(%5.3f)

* Panel B and Table D3: decomposition
use `dcat', clear
merge m:1 newid using `dchar', keep(match)
tab _merge
drop _merge
fillin newid cat
foreach v in female wfh4h ed1 dia_wt_a {
    bys newid (`v'): replace `v' = `v'[1]
}
replace n  = 0 if _fillin
replace se = 0 if _fillin
drop _fillin
bys newid: egen double T = total(n)
drop if T == 0
gen double sia  = n/T
gen double seia = se/T

capture program drop decomp
program define decomp, rclass
    syntax [if]
    preserve
    if `"`if'"' != "" keep `if'
    gen double ws  = dia_wt_a*sia
    gen double wse = dia_wt_a*seia
    collapse (sum) ws wse w=dia_wt_a, by(wfh4h cat)
    gen double s = ws/w
    gen double e = wse/ws
    keep wfh4h cat s e
    reshape wide s e, i(cat) j(wfh4h)
    gen double E0 = s0*e0
    gen double E1 = s1*e1
    qui sum E0
    local EO = r(sum)
    qui sum E1
    local EH = r(sum)
    replace e0 = e1 if e0 == .
    replace e1 = e0 if e1 == .
    gen double ta  = (s1 - s0)*e0
    gen double wa  = s1*(e1 - e0)
    gen double tac = (s1 - s0)*(e0 - `EO')
    foreach t in ta wa {
        qui sum `t'
        local `t' = r(sum)
    }
    return scalar E_O    = `EO'
    return scalar E_H    = `EH'
    return scalar total  = `EH' - `EO'
    return scalar alloc  = `ta'
    return scalar within = `wa'
    levelsof cat, local(cs)
    foreach k of local cs {
        foreach t in tac wa s0 s1 e0 e1 {
            qui sum `t' if cat == `k'
            return scalar `t'_`k' = r(sum)
        }
    }
    restore
end

tempname pd
tempfile dres
postfile `pd' str5 smp byte sex str10 term byte cat double(est bse) using `dres'
levelsof cat, local(cs)
local AG "E_O E_H total alloc within"
foreach s in all grad {
    forvalues f = 0/1 {
        local c "female==`f'"
        if "`s'"=="grad" local c "`c' & ed1==1"
        decomp if `c'
        foreach t of local AG {
            local `t' = r(`t')
        }
        foreach k of local cs {
            foreach t in tac wa s0 s1 e0 e1 {
                local `t'_`k' = r(`t'_`k')
            }
        }
        local bs ""
        foreach t of local AG {
            local bs "`bs' `t'=r(`t')"
        }
        qui bootstrap `bs', reps($BSREPS) seed(`seed') cluster(newid) idcluster(bid) nodots: decomp if `c'
        matrix SE = e(se)
        local j 0
        foreach t of local AG {
            local ++j
            post `pd' ("`s'") (`f') ("`t'") (.) (``t'') (SE[1,`j'])
        }
        foreach k of local cs {
            post `pd' ("`s'") (`f') ("alloc_a")  (`k') (`tac_`k'') (.)
            post `pd' ("`s'") (`f') ("within_a") (`k') (`wa_`k'')  (.)
            post `pd' ("`s'") (`f') ("share_O")  (`k') (`s0_`k'')  (.)
            post `pd' ("`s'") (`f') ("share_H")  (`k') (`s1_`k'')  (.)
            post `pd' ("`s'") (`f') ("enj_O")    (`k') (`e0_`k'')  (.)
            post `pd' ("`s'") (`f') ("enj_H")    (`k') (`e1_`k'')  (.)
        }
    }
}
postclose `pd'
use `dres', clear
label values cat cat
label define sx 0 "Men" 1 "Women"
label values sex sx
format est bse %9.4f
list smp sex term est bse if cat == ., sepby(smp sex) noobs

* checks: the components add up to the total difference
bys smp sex: egen double _t  = total(cond(term=="total", est, .))
bys smp sex: egen double _a  = total(cond(term=="alloc", est, .))
bys smp sex: egen double _w  = total(cond(term=="within", est, .))
bys smp sex: egen double _ac = total(cond(term=="alloc_a", est, .))
assert abs(_t - (_a + _w)) < 1e-9
assert abs(_a - _ac)       < 1e-9
drop _t _a _w _ac
export excel using "$tables/table4_D3_F5_decomp.xls", firstrow(variables) replace

log close
