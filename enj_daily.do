********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 13 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Overall (day-level) experienced enjoyment on days spent working from
*           home vs away from home, Nov 2022 - Mar 2025 (reviewer suggestion,
*           13 Nov 2026). For each diary:
*             enj_wake - mean enjoyment over waking time (duration-weighted)
*             enj_work - mean enjoyment during paid work
*             enj_nonw - mean enjoyment during waking time outside paid work
*             low_wake - % of waking time in activities rated 1-3 (low)
*             high_wake - % of waking time in activities rated 6-7 (high;
*                        added 14 Nov 2026, conventional p only, not in
*                        the Romano-Wolf family)
*             enj_all  - mean enjoyment over the 24 hours, incl. sleep
*           (a) regressions as in equation (1) / Table 1, with Romano-Wolf
*               adjusted p-values (10,000 replications) for the 4 waking-time
*               outcomes x 2 sexes;
*           (a2) women - men difference in the WFH association for enj_wake
*               and enj_nonw (lincom, 16 Nov 2026);
*           (b) descriptive decomposition of the raw WFH - on-site difference
*               in mean waking enjoyment into a time-allocation component and
*               an enjoyment-within-activities component, by sex, with
*               bootstrap SEs (diaries resampled, 999 replications).
*   -> tables/enj_daily.xls (regressions), tables/enj_daily_decomp.xls
* Assumptions:
*   - Diary slots from OTUS_W*_secenjlong_final.dta (288 5-minute slots per
*     diary); enjoyment (1-7) is reported for 99% of slots. A slot's
*     enjoyment is that of its episode, so means over slots are duration-
*     weighted means over episodes. Slots without enjoyment are excluded.
*   - newid = group(id wave) over the appended waves 1-9, as in
*     fig5_enjoyment.do, so that it matches OTUS_mainlong_final.
*   - Activity groups from groupsons.csv; waking time = all groups except
*     sleep (group 1). Paid work = groups 3 and 4 (away from home, at home).
*   - Sample, controls, weights and SEs as in Table 1 (robust_rwolf_fast.do):
*     waves 5-9, wfh4h non-missing (N = 4,238), diary weights, robust SEs;
*     men's and women's WFH differences = coefficients on WFH x (1-female)
*     and WFH x female. enj_work is missing for diaries with no rated paid
*     work slot (none expected, since paid work >= 4 hours).
*   - Decomposition (diary-level estimand, 13 Nov 2026: shares computed in
*     each diary and averaged with diary weights, so that it adds up to the
*     raw difference in the Panel A outcome; see STEP 5):
*     E^r = sum_a s_a^r e_a^r, with s_a^r the share of rated waking time in
*     activity a and e_a^r its mean enjoyment. E^H - E^O =
*     sum_a (s_a^H - s_a^O) e_a^O  [time allocation, on-site enjoyment]
*     + sum_a s_a^H (e_a^H - e_a^O) [enjoyment within activities].
*     Paid work is one activity (both locations), so the lower enjoyment of
*     work at home enters the second component. Unadjusted (no controls).
*     Robustness: symmetric decomposition (average of the two reference
*     days). Coverage of enjoyment ratings by activity and day type: STEP 4.
********************************************************************************

capture log close
log using "../log/enj_daily.log", replace text
clear all
set more off

local reps 10000
local breps 999
local seed 20261113

glo data   "../data"
glo tables "../tables"

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

import delimited "$data/groupsons.csv", clear encoding(latin1)
keep m_ group
tempfile g
save `g'
local first 1
foreach w in 1 2 3 4 5 6 7 8 9 {
    if `first' use id wave act m_ enj using "$data/OTUS_W`w'_secenjlong_final.dta", clear
    else       append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_ enj)
    local first 0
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

preserve
gen double e_wake = enj if wake & rated
gen double e_work = enj if cat == 3 & rated
gen double e_nonw = enj if wake & cat != 3 & rated
gen double l_wake = 100*(enj <= 3) if wake & rated
gen double h_wake = 100*(enj >= 6) if wake & rated
gen double e_all  = enj if rated
gen byte   r_wake = wake & rated
collapse (mean) enj_wake=e_wake enj_work=e_work enj_nonw=e_nonw low_wake=l_wake high_wake=h_wake enj_all=e_all ///
         (sum) nwake=wake nrated=r_wake, by(newid)
gen double cover = 100*nrated/nwake
label var enj_wake "Mean enjoyment, waking time (1-7)"
label var enj_work "Mean enjoyment, paid work (1-7)"
label var enj_nonw "Mean enjoyment, waking time outside paid work (1-7)"
label var low_wake "% of waking time rated 1-3"
label var high_wake "% of waking time rated 6-7"
label var enj_all  "Mean enjoyment, 24 hours incl. sleep (1-7)"
label var cover    "% of waking slots with enjoyment"
tempfile day
save `day'
restore

keep if wake & rated
collapse (count) n=enj (sum) se=enj, by(newid cat)
tempfile dcat
save `dcat'

use "$data/OTUS_mainlong_final.dta", clear
keep if wave > 4 & wfh4h < .
merge 1:1 newid using `day', keep(master match)
tab _merge
assert _merge == 3
drop _merge
count
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
tab wfh4h female, sum(cover)
sum enj_wake enj_work enj_nonw low_wake high_wake enj_all

local Y "enj_wake enj_work enj_nonw low_wake high_wake enj_all"
tempname pf
tempfile res
postfile `pf' str5 smp str9 var byte sex double(base b se p lo hi) long n using `res'
foreach s in all grad {
    local c = cond("`s'"=="grad", "if ed1==1", "")
    foreach y of local Y {
        qui reg `y' wfh_m wfh_w female `X' `c' [pw=dia_wt_a], vce(robust)
        capture drop es
        gen byte es = e(sample)
        local n = e(N)
        foreach v in m w {
            local sx = cond("`v'"=="m", 0, 1)
            local b  = _b[wfh_`v']
            local se = _se[wfh_`v']
            local p  = 2*ttail(e(df_r), abs(`b'/`se'))

            local lo = `b' - invttail(e(df_r), .025)*`se'
            local hi = `b' + invttail(e(df_r), .025)*`se'
            qui sum `y' if es & wfh4h==0 & female==`sx' [aw=dia_wt_a]
            post `pf' ("`s'") ("`y'") (`sx') (r(mean)) (`b') (`se') (`p') (`lo') (`hi') (`n')
        }
    }
}
postclose `pf'

foreach s in all grad {
    local c = cond("`s'"=="grad", "if ed1==1", "")
    foreach y in enj_wake enj_nonw {
        qui reg `y' wfh_m wfh_w female `X' `c' [pw=dia_wt_a], vce(robust)
        qui lincom wfh_w - wfh_m
        di as txt "Gender gap `s' `y' (women - men): " as res %6.3f r(estimate) ///
           as txt " (" as res %5.3f r(se) as txt "), p = " as res %5.3f r(p)
    }
}

mata:
mata clear
void olsfit(real matrix Y, real matrix X, real colvector w, real matrix b, real matrix se)
{
    real matrix Ai, B, E, Z
    real scalar n, K
    n  = rows(X)
    w  = w :/ mean(w)
    Ai = invsym(cross(X, w, X))
    K  = sum(diagonal(Ai) :!= 0)
    B  = Ai * cross(X, w, Y)
    E  = Y - X*B
    Z  = (Ai[(1,2), .] * X') :* w'
    b  = B[(1,2), .]
    se = sqrt(((Z:^2) * (E:^2)) * (n/(n-K)))
}
void rwfast(string scalar ys, string scalar xs, string scalar wv, string scalar cv,
            real scalar reps, real scalar seed)
{
    real matrix Y, X, Yb, Xb, b, se, T, Ms
    real colvector w, c, ok, idx, sel, t0, o, pp
    real rowvector bb, sb
    real scalar N, H, r, j, nvalid
    Y = st_data(., tokens(ys))
    X = (st_data(., tokens(xs)), J(st_nobs(), 1, 1))
    w = st_data(., wv)
    c = (cv == "" ? J(st_nobs(), 1, 1) : (st_data(., cv) :== 1))
    ok = (rowmissing((Y, X, w)) :== 0)
    N  = st_nobs()
    H  = 2*cols(Y)
    sel = selectindex(ok :& c)
    olsfit(Y[sel, .], X[sel, .], w[sel], b, se)
    bb = vec(b)'
    sb = vec(se)'
    t0 = abs(bb :/ sb)'
    rseed(seed)
    T = J(reps, H, .)
    for (r = 1; r <= reps; r++) {
        idx = ceil(N * runiform(N, 1))
        idx = select(idx, ok[idx] :& c[idx])
        olsfit(Y[idx, .], X[idx, .], w[idx], Yb, Xb)
        T[r, .] = abs((vec(Yb)' - bb) :/ vec(Xb)')
    }
    T  = select(T, rowmissing(T) :== 0)
    nvalid = rows(T)
    o  = order(-t0, 1)
    Ms = T[., o]
    for (j = H - 1; j >= 1; j--) Ms[., j] = rowmax((Ms[., j], Ms[., j+1]))
    pp = J(H, 1, .)
    for (j = 1; j <= H; j++) {
        pp[o[j]] = (sum(Ms[., j] :>= t0[o[j]]) + 1) / (nvalid + 1)
        if (j > 1) pp[o[j]] = max((pp[o[j]], pp[o[j-1]]))
    }
    st_matrix("RWRES", (ceil((1::H) :/ 2), mod((0::H-1), 2), bb', sb', pp))
    st_numscalar("RWVALID", nvalid)
}
end

local YRW "enj_wake enj_work enj_nonw low_wake"
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
tempname pr
tempfile rw
postfile `pr' str5 smp str9 var byte sex double p_rw using `rw'
foreach s in all grad {
    local cv = cond("`s'"=="grad", "ed1", "")
    mata: rwfast("`YRW'", "`xs'", "dia_wt_a", "`cv'", `reps', `seed')
    matrix R = RWRES
    forvalues i = 1/`=rowsof(R)' {
        local y : word `=R[`i',1]' of `YRW'
        post `pr' ("`s'") ("`y'") (R[`i',2]) (R[`i',5])
    }
    di as txt "RW `s': " as res RWVALID as txt " valid replications"
}
postclose `pr'

preserve
use `res', clear
merge 1:1 smp var sex using `rw', keep(master match)
tab _merge
drop _merge
gen double pct = 100*b/base
label define sx 0 "Men" 1 "Women"
label values sex sx
format base b se pct lo hi %9.3f
format p p_rw %6.4f
list smp var sex base b se lo hi p p_rw n, sepby(smp var) noobs
export excel using "$tables/enj_daily.xls", firstrow(variables) replace
restore

keep newid female wfh4h ed1 dia_wt_a
tempfile dchar
save `dchar'

use `slots', clear
merge m:1 newid using `dchar', keep(match)
tab _merge
drop _merge
di as res "% of slots with an enjoyment rating, by activity and type of day (waking time)"
table cat wfh4h if wake, statistic(mean rated) nformat(%5.3f)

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
save `dcat', replace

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
    gen double tas = (s1 - s0)*(e1 + e0)/2
    gen double was = (e1 - e0)*(s1 + s0)/2
    foreach t in ta wa tas was {
        qui sum `t'
        local `t' = r(sum)
    }
    return scalar E_O = `EO'
    return scalar E_H = `EH'
    return scalar total      = `EH' - `EO'
    return scalar alloc      = `ta'
    return scalar within     = `wa'
    return scalar alloc_sym  = `tas'
    return scalar within_sym = `was'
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
local AG "E_O E_H total alloc within alloc_sym within_sym"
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
        qui bootstrap `bs', reps(`breps') seed(`seed') cluster(newid) idcluster(bid) nodots: decomp if `c'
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
list smp sex term cat est if cat < . & inlist(term, "alloc_a", "within_a"), sepby(smp sex term) noobs

bys smp sex: egen double _t  = total(cond(term=="total", est, .))
bys smp sex: egen double _a  = total(cond(term=="alloc", est, .))
bys smp sex: egen double _w  = total(cond(term=="within", est, .))
bys smp sex: egen double _as = total(cond(term=="alloc_sym", est, .))
bys smp sex: egen double _ws = total(cond(term=="within_sym", est, .))
bys smp sex: egen double _ac = total(cond(term=="alloc_a", est, .))
assert abs(_t - (_a + _w))   < 1e-9
assert abs(_t - (_as + _ws)) < 1e-9
assert abs(_a - _ac)         < 1e-9
drop _t _a _w _as _ws _ac
export excel using "$tables/enj_daily_decomp.xls", firstrow(variables) replace

log close
