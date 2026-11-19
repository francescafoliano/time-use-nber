********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 12 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Romano-Wolf adjusted p-values for the enjoyment of non-work
*           activities on days spent working from home vs away from home
*           (check_enj_nonwork.do): 7 activity groups x 2 sexes = 14
*           differences per family; families: all employees, graduates.
*   -> tables/check_enj_nonwork_rw.xls
* Assumptions:
*   - Model as in check_enj_nonwork.do: for each activity group, OLS of
*     episode enjoyment on WFH x men, WFH x women, female, episode length and
*     controls, diary weights (aweights), SEs clustered by respondent.
*   - Bootstrap: respondents (clusters) resampled with replacement, all their
*     episodes kept; each drawn copy is a separate cluster; the 7 regressions
*     are re-estimated on the same bootstrap sample, so the correlation
*     between outcomes is preserved. Studentised step-down as in
*     robust_rwolf_fast.do (rwolf2 algorithm); 10,000 replications, same seed.
*   - Cluster-robust SE with Stata's small-sample factor
*     G/(G-1) x (N-1)/(N-K); checked against check_enj_nonwork.xls.
********************************************************************************

capture log close
log using "../log/check_enj_nonwork_rw.log", replace text
clear all
set more off

local test 0
local reps 10000
if `test' == 1 local reps 50
local seed 20261109

glo data   "../data"
glo tables "../tables"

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
sort newid act
by newid: gen ep = sum(_n==1 | m_ != m_[_n-1])
collapse (mean) enj m_ (count) nslots=act, by(newid ep)
gen len = 5*nslots/60
merge m:1 m_ using `g', keep(master match) nogen
rename group group_m
merge m:1 newid using "$data/OTUS_mainlong_final.dta", keep(match) nogen
keep if wfh4h < .
keep if inrange(group_m,1,10) & enj < .
drop if inlist(group_m, 3, 4)
gen byte g = group_m
replace g = 1 if g == 2
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
local covs "age1-age4 i.region mincome_1-ed3 healthcond housetenure-spousewno i.wave ethn1 i.soc2dig"
fvrevar `covs'
local X "wfh_m wfh_w female len `r(varlist)'"
keep enj g newid ed1 dia_wt_a `X'

egen byte miss = rowmiss(enj `X' dia_wt_a)
drop if miss
sort newid g
count

mata:
mata clear

void clfit(real colvector y, real matrix X, real colvector w, real colvector cl,
           real rowvector b, real rowvector se)
{
    real matrix Ai, Z, U, info
    real colvector B, e
    real scalar n, K, G
    n  = rows(X)
    w  = w :/ mean(w)
    Ai = invsym(cross(X, w, X))
    K  = sum(diagonal(Ai) :!= 0)
    B  = Ai * cross(X, w, y)
    e  = y - X*B
    Z  = (Ai[(1,2), .] * X') :* w'
    U  = (Z :* e')'
    info = panelsetup(cl, 1)
    U  = panelsum(U, info)
    G  = rows(info)
    b  = B[(1,2)]'
    se = sqrt(colsum(U:^2) * (G/(G-1)) * ((n-1)/(n-K)))
}

void rwenj(string scalar xs, string scalar cv, real scalar reps, real scalar seed)
{
    real colvector y, w, g, cl, c, gl, ucl, idx, t0, o, pp, nc, sel, rows_r, sel_r
    real matrix X, T, Ms, info, R
    real rowvector b, se, bb, sb
    real scalar k, r, j, G, H, nvalid, m, pos
    real colvector d
    y  = st_data(., "enj"); X = (st_data(., tokens(xs)), J(st_nobs(), 1, 1))
    w  = st_data(., "dia_wt_a"); g = st_data(., "g"); cl = st_data(., "newid")
    c  = (cv == "" ? J(st_nobs(), 1, 1) : (st_data(., cv) :== 1))
    gl = (1 \ 5 \ 6 \ 7 \ 8 \ 9 \ 10)
    H  = 2*rows(gl)

    sel = selectindex(c)
    y = y[sel]; X = X[sel, .]; w = w[sel]; g = g[sel]; cl = cl[sel]
    info = panelsetup(cl, 1)
    G = rows(info)

    bb = J(1, H, .); sb = J(1, H, .)
    for (k = 1; k <= rows(gl); k++) {
        sel_r = selectindex(g :== gl[k])
        clfit(y[sel_r], X[sel_r, .], w[sel_r], cl[sel_r], b, se)
        bb[(2*k-1, 2*k)] = b; sb[(2*k-1, 2*k)] = se
    }
    t0 = abs(bb :/ sb)'

    rseed(seed)
    T = J(reps, H, .)
    for (r = 1; r <= reps; r++) {
        d = ceil(G * runiform(G, 1))
        rows_r = J(sum(info[d, 2] - info[d, 1] :+ 1), 1, .); nc = rows_r
        pos = 1
        for (j = 1; j <= G; j++) {
            m = info[d[j], 2] - info[d[j], 1] + 1
            rows_r[|pos \ pos+m-1|] = (info[d[j], 1]::info[d[j], 2])
            nc[|pos \ pos+m-1|] = J(m, 1, j)
            pos = pos + m
        }
        for (k = 1; k <= rows(gl); k++) {
            sel_r = selectindex(g[rows_r] :== gl[k])
            idx = rows_r[sel_r]
            clfit(y[idx], X[idx, .], w[idx], nc[sel_r], b, se)
            T[r, (2*k-1, 2*k)] = abs((b - bb[(2*k-1, 2*k)]) :/ se)
        }
    }
    T = select(T, rowmissing(T) :== 0)
    nvalid = rows(T)
    o  = order(-t0, 1)
    Ms = T[., o]
    for (j = H - 1; j >= 1; j--) Ms[., j] = rowmax((Ms[., j], Ms[., j+1]))
    pp = J(H, 1, .)
    for (j = 1; j <= H; j++) {
        pp[o[j]] = (sum(Ms[., j] :>= t0[o[j]]) + 1) / (nvalid + 1)
        if (j > 1) pp[o[j]] = max((pp[o[j]], pp[o[j-1]]))
    }
    R = (gl # J(2, 1, 1), J(rows(gl), 1, (0 \ 1)), bb', sb', pp)
    st_matrix("RWRES", R)
    st_numscalar("RWVALID", nvalid)
    st_numscalar("RWG", G)
}
end

tempname pf
tempfile res
postfile `pf' str5 smp byte g byte sex double(b se p_rw) long(nvalid nclust) using `res'
foreach s in all grad {
    local cv = cond("`s'"=="grad", "ed1", "")
    timer clear 1
    timer on 1
    mata: rwenj("`X'", "`cv'", `reps', `seed')
    timer off 1
    timer list 1
    matrix R = RWRES
    forvalues i = 1/14 {
        post `pf' ("`s'") (R[`i',1]) (R[`i',2]) (R[`i',3]) (R[`i',4]) (R[`i',5]) (RWVALID) (RWG)
    }
}
postclose `pf'
use `res', clear
label define g 1 "Sleep and personal care" 5 "Travelling" 6 "Unpaid work" 7 "Unpaid care" 8 "Watching TV" 9 "Leisure" 10 "Wellbeing/fitness"
label values g g
label define sx 0 "Men" 1 "Women"
label values sex sx
format b se %6.3f
format p_rw %5.3f
list, sepby(smp) noobs
if `test' == 0 export excel using "$tables/check_enj_nonwork_rw.xls", firstrow(variables) replace
log close
