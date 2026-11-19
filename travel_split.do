********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 13 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Split the difference in travel time between days spent working
*           from home and on-site (Table 1, column 3) into travel to or from
*           paid work (commuting, code 106) and other travel (codes 107-111),
*           to check whether the travel difference can be described as
*           commuting (ChatGPT review, 13 Nov 2026, section 6).
*   -> tables/travel_split.xls
* Assumptions:
*   - Detailed travel codes exist only from wave 7 (Sept-Oct 2023): waves 5
*     and 6 record all travel under code 18. Estimates use waves 7-9, with
*     total travel re-estimated on the same waves for comparison.
*   - Minutes = 5 x number of 5-minute slots with the code (primary activity),
*     from OTUS_W*_secenjlong_final.dta; total travel is checked against
*     eptime5 of OTUS_mainlong_final (Table 1).
*   - newid = group(id wave) over the appended waves 1-9, as in
*     fig5_enjoyment.do, so that it matches OTUS_mainlong_final.
*   - Specification, controls, weights and SEs as in Table 1
*     (robust_rwolf_fast.do); Romano-Wolf adjusted p-values (10,000
*     replications) over the 3 outcomes x 2 sexes, same algorithm.
*   - Code 106 includes travel to conferences and clients as well as
*     commuting; it is labelled "travel to or from paid work".
********************************************************************************

capture log close
log using "../log/travel_split.log", replace text
clear all
set more off

local reps 10000
local seed 20261113
glo data   "../data"
glo tables "../tables"

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

local first 1
foreach w in 1 2 3 4 5 6 7 8 9 {
    if `first' use id wave act m_ using "$data/OTUS_W`w'_secenjlong_final.dta", clear
    else       append using "$data/OTUS_W`w'_secenjlong_final.dta", keep(id wave act m_)
    local first 0
}
egen newid = group(id wave)
keep if wave >= 7
gen double tr_work  = 5*(m_ == 106)
gen double tr_other = 5*inrange(m_, 107, 111)
gen double tr_all   = 5*(m_ == 18 | inrange(m_, 106, 111))
collapse (sum) tr_work tr_other tr_all, by(newid)
label var tr_work  "Travel to or from paid work (minutes)"
label var tr_other "Other travel (minutes)"
label var tr_all   "All travel (minutes)"
tempfile tr
save `tr'

use "$data/OTUS_mainlong_final.dta", clear
keep if wave >= 7 & wfh4h < .
merge 1:1 newid using `tr', keep(master match)
tab _merge
assert _merge == 3
drop _merge
count

gen double dchk = abs(tr_all - eptime5)
sum dchk
assert dchk < 0.01
drop dchk
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female

local Y "tr_all tr_work tr_other"

table (female) (wfh4h) [aw=dia_wt_a], statistic(mean tr_all tr_work tr_other) nformat(%6.1f)
tempname pf
tempfile res
postfile `pf' str8 var byte sex double(base b se p) long n using `res'
foreach y of local Y {
    qui reg `y' wfh_m wfh_w female `X' [pw=dia_wt_a], vce(robust)
    capture drop es
    gen byte es = e(sample)
    local n = e(N)
    foreach v in m w {
        local sx = cond("`v'"=="m", 0, 1)
        local b  = _b[wfh_`v']
        local se = _se[wfh_`v']
        local p  = 2*ttail(e(df_r), abs(`b'/`se'))
        qui sum `y' if es & wfh4h==0 & female==`sx' [aw=dia_wt_a]
        post `pf' ("`y'") (`sx') (r(mean)) (`b') (`se') (`p') (`n')
    }
}
postclose `pf'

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

fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
mata: rwfast("`Y'", "`xs'", "dia_wt_a", "", `reps', `seed')
matrix R = RWRES
di as txt "RW: " as res RWVALID as txt " valid replications"
tempname pr
tempfile rw
postfile `pr' str8 var byte sex double p_rw using `rw'
forvalues i = 1/`=rowsof(R)' {
    local y : word `=R[`i',1]' of `Y'
    post `pr' ("`y'") (R[`i',2]) (R[`i',5])
}
postclose `pr'

use `res', clear
merge 1:1 var sex using `rw'
tab _merge
assert _merge == 3
drop _merge
gen double pct = 100*b/base
label define sx 0 "Men" 1 "Women"
label values sex sx
format base b se pct %9.2f
format p p_rw %6.4f
list var sex base b se pct p p_rw n, sepby(var) noobs
export excel using "$tables/travel_split.xls", firstrow(variables) replace

log close
