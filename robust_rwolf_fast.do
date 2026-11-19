********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 9 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Romano-Wolf step-down adjusted p-values with 10,000 bootstrap
*           replications, and sup-t simultaneous 95% confidence bands for the
*           hourly profiles (Figures 4, F1, F2), for the time-use families:
*             table1  - Table 1, 10 daily activities x {men, women}
*             table2  - Table 2, 4 secondary activities x {men, women}
*             fig4    - Figure 4, paid work in 24 clock hours x {men, women}
*             figF1   - Figure F1, sleep in 24 clock hours x {men, women}
*             figF2   - Figure F2, travel in 24 clock hours x {men, women}
*             tableF1 - Table 2 (was F1), 10 measures of the working day x {men, women}
*             tableF2 - Table F2, 11 activities x 5 parts of the day x {men, women}
*           each for all employees and graduates (Table F2: all employees).
*           Replaces Part A of robust_multtest.do (rwolf2, 1,000 replications),
*           which is too slow for 10,000 replications (about 250 regressions
*           per replication). The algorithm is the one of rwolf2 (Clarke,
*           Romano and Wolf, 2020), coded in Mata so that all outcomes of a
*           family are estimated at once in each bootstrap sample.
*   -> tables/robust_rwolf10k.xls (b, se, Romano-Wolf p, by family/outcome/sex)
*      tables/robust_supt10k.xls  (sup-t critical values, hourly families)
* Assumptions:
*   - Models and samples are those of the paper: weighted OLS (diary weights
*     dia_wt_a as aweights), robust (HC1) SEs, Table 1 controls; the men's
*     and women's WFH differences are the coefficients on WFH x (1-female)
*     and WFH x female (a reparametrisation of wfh4h, wfh4h x female).
*   - Bootstrap: diaries are resampled with replacement from the whole data
*     set, and the graduate sample is then selected within each bootstrap
*     sample, exactly as rwolf2 does with an if condition. One diary per
*     respondent, so resampling diaries = resampling respondents.
*   - Bootstrap t-statistics are |b* - b| / se* (centred at the original
*     estimate). Step-down p-values: hypotheses ordered by |b/se|; p_j =
*     (#{r: max over remaining hypotheses of t*_r >= t_j} + 1) / (reps + 1),
*     made monotone. Identical to rwolf2's default (no plusone option).
*   - Sup-t band (Montiel Olea and Plagborg-Moller, 2019): b +/- c x se,
*     with c the 95th percentile of the bootstrap maximum of t* over all 48
*     hypotheses of the family (24 hours x 2 sexes), so that the band
*     covers all hourly differences of a figure jointly with 95% probability.
*   - Outcomes with a non-zero value in fewer than 10 diaries of the sample
*     (travel between 1:00 and 5:00 among graduates; work breaks between
*     6:00 and 9:00) are not tested: in many bootstrap samples they are zero
*     for every diary, so t* is undefined. Their p-value is missing and
*     they do not enter the family. Replications with an undefined t* for a
*     tested hypothesis are dropped, as rwolf2 does with option usevalid.
*   - Collinear dummies (e.g. education in the graduate sample, empty SOC
*     cells in a bootstrap sample) are dropped by invsym(); the WFH terms
*     come first in the design matrix, so they are never dropped. The
*     degrees-of-freedom correction uses the rank of X'WX, as regress does.
********************************************************************************

capture log close
log using "../log/robust_rwolf_fast.log", replace text
clear all
set more off

local test 0
local valid 0
local reps 10000
if `test'  == 1 local reps 200
if `valid' == 1 local reps 1000
local seed 20261109
local tp ""
if `test' == 1 | `valid' == 1 local tp "test_"

glo data   "../data"
glo tables "../tables"

local X "i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig"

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
    real matrix Y, X, Yb, Xb, b, se, bb, sb, T, R, Ms
    real colvector w, c, ok, idx, sel, t0, o, p, mx, srt, inc, hi, pp
    real rowvector nz
    real scalar Hi
    real scalar N, M, H, r, j, crit, nvalid

    Y = st_data(., tokens(ys))
    X = (st_data(., tokens(xs)), J(st_nobs(), 1, 1))
    w = st_data(., wv)
    c = (cv == "" ? J(st_nobs(), 1, 1) : (st_data(., cv) :== 1))

    ok = (rowmissing((Y, X, w)) :== 0)
    N  = st_nobs()
    M  = cols(Y)
    H  = 2*M

    sel = selectindex(ok :& c)
    olsfit(Y[sel, .], X[sel, .], w[sel], b, se)

    bb = vec(b)'
    sb = vec(se)'
    t0 = abs(bb :/ sb)'

    nz  = colsum(Y[sel, .] :!= 0)
    inc = vec(J(2, 1, nz :>= 10))
    hi  = selectindex(inc)

    rseed(seed)
    T = J(reps, H, .)
    for (r = 1; r <= reps; r++) {
        idx = ceil(N * runiform(N, 1))
        idx = select(idx, ok[idx] :& c[idx])
        olsfit(Y[idx, .], X[idx, .], w[idx], Yb, Xb)
        T[r, .] = abs((vec(Yb)' - bb) :/ vec(Xb)')
    }

    st_matrix("RWMISS", (colsum(T :== .) :* inc')')

    T  = T[., hi]
    Hi = cols(T)
    T  = select(T, rowmissing(T) :== 0)
    nvalid = rows(T)
    o  = order(-t0[hi], 1)
    Ms = T[., o]
    for (j = Hi - 1; j >= 1; j--) Ms[., j] = rowmax((Ms[., j], Ms[., j+1]))
    pp = J(Hi, 1, .)
    for (j = 1; j <= Hi; j++) {
        pp[o[j]] = (sum(Ms[., j] :>= t0[hi][o[j]]) + 1) / (nvalid + 1)
        if (j > 1) pp[o[j]] = max((pp[o[j]], pp[o[j-1]]))
    }
    p = J(H, 1, .)
    p[hi] = pp

    mx   = rowmax(T)
    srt  = sort(mx, 1)
    crit = srt[ceil(0.95 * nvalid)]

    R = (ceil((1::H) :/ 2), mod((0::H-1), 2), bb', sb', p)
    st_matrix("RWRES", R)
    st_numscalar("RWCRIT", crit)
    st_numscalar("RWVALID", nvalid)
    st_numscalar("RWN", rows(sel))
}
end

tempname pr pc
tempfile rw sc
postfile `pr' str8 fam str5 smp str16 var byte sex double(b se p_rw) long n using `rw'
postfile `pc' str8 fam str5 smp double crit long nvalid using `sc'
capture program drop runfam
program define runfam
    syntax, fam(string) smp(string) ys(string) xs(string) reps(integer) seed(integer) post(string) postc(string)
    local cv = cond("`smp'"=="grad", "ed1", "")
    mata: rwfast("`ys'", "`xs'", "dia_wt_a", "`cv'", `reps', `seed')
    matrix R = RWRES
    local nr = rowsof(R)
    forvalues i = 1/`nr' {
        local y : word `=R[`i',1]' of `ys'
        post `post' ("`fam'") ("`smp'") ("`y'") (R[`i',2]) (R[`i',3]) (R[`i',4]) (R[`i',5]) (RWN)
    }
    post `postc' ("`fam'") ("`smp'") (RWCRIT) (RWVALID)
    matrix MS = RWMISS
    forvalues i = 1/`nr' {
        if MS[`i',1] > 0 {
            local y : word `=R[`i',1]' of `ys'
            di as txt "  undefined t* in " as res MS[`i',1] as txt " replications: `y' sex " R[`i',2]
        }
    }
    di as txt "`fam' `smp': " as res RWVALID as txt " valid replications, N = " as res RWN ///
       as txt ", sup-t critical value = " as res %5.3f RWCRIT
end

use "$data/OTUS_mainlong_final.dta", clear
keep if wave > 4
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
local Y1 "eptime1 eptime2 eptime5 eptime6 eptime7 eptime8 eptime9 eptime10 eptime11 totwork"
foreach s in all grad {
    runfam, fam(table1) smp(`s') ys(`Y1') xs(`xs') reps(`reps') seed(`seed') post(`pr') postc(`pc')
}

use newid hrs min_work min_sleep min_travel using "$data/OTUS_houract.dta", clear
reshape wide min_work min_sleep min_travel, i(newid) j(hrs)
merge 1:1 newid using "$data/OTUS_daystruct.dta", keep(match)
tab _merge
drop _merge
count
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
foreach a in work sleep travel {
    local Y2`a' ""
    forvalues h = 0/23 {
        local Y2`a' "`Y2`a'' min_`a'`h'"
    }
}
foreach s in all grad {
    runfam, fam(fig4)  smp(`s') ys(`Y2work')   xs(`xs') reps(`reps') seed(`seed') post(`pr') postc(`pc')
    runfam, fam(figF1) smp(`s') ys(`Y2sleep')  xs(`xs') reps(`reps') seed(`seed') post(`pr') postc(`pc')
    runfam, fam(figF2) smp(`s') ys(`Y2travel') xs(`xs') reps(`reps') seed(`seed') post(`pr') postc(`pc')
}

use "$data/OTUS_seclong_final", clear
collapse (sum) eptime (mean) workinghometime female-spousewno wfh4h wave dia_wt_a iqflag ethn* soc2dig, by(newid group_s1_new)
reshape wide eptime, i(newid) j(group_s1_new)
foreach y of varlist eptime2-eptime6 {
    replace `y' = 0 if `y' == .
}
keep if wave > 4
count
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
local Y3 "eptime2 eptime4 eptime5 eptime6"
foreach s in all grad {
    runfam, fam(table2) smp(`s') ys(`Y3') xs(`xs') reps(`reps') seed(`seed') post(`pr') postc(`pc')
}

use "$data/OTUS_daystruct.dta", clear
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"

local Y5 "span nblk gap gunp gcare gpc gtrav gbrk gleis goth"
foreach s in all grad {
    runfam, fam(tableF1) smp(`s') ys(`Y5') xs(`xs') reps(`reps') seed(`seed') post(`pr') postc(`pc')
}

use "$data/OTUS_houract.dta", clear
gen byte win = .
replace win = 1 if inrange(hrs, 6, 8)
replace win = 2 if inrange(hrs, 9, 11)
replace win = 3 if inrange(hrs, 12, 13)
replace win = 4 if inrange(hrs, 14, 17)
replace win = 5 if inrange(hrs, 18, 21)
gen min_leisx = min_leis - min_brk
keep if win < .
collapse (sum) min_work min_sleep min_pcare min_travel min_unpaid min_care min_tv min_leisx min_brk min_well min_oth, by(newid win)
reshape wide min_*, i(newid) j(win)
merge 1:1 newid using "$data/OTUS_daystruct.dta", keep(match)
tab _merge
drop _merge
gen byte wfh_m = wfh4h*(1-female)
gen byte wfh_w = wfh4h*female
fvrevar `X'
local xs "wfh_m wfh_w female `r(varlist)'"
local Y6 ""
foreach a in work travel sleep pcare unpaid care leisx brk tv well oth {
    forvalues j = 1/5 {
        local Y6 "`Y6' min_`a'`j'"
    }
}
runfam, fam(tableF2) smp(all) ys(`Y6') xs(`xs') reps(`reps') seed(`seed') post(`pr') postc(`pc')
postclose `pr'
postclose `pc'

use `rw', clear
label define sx 0 "Men" 1 "Women"
label values sex sx
format b se %9.3f
format p_rw %6.4f

list fam smp var sex b se p_rw if inlist(fam,"table1","table2"), sepby(fam smp) noobs
export excel using "$tables/`tp'robust_rwolf10k.xls", firstrow(variables) replace

use `sc', clear
format crit %5.3f
list, noobs
export excel using "$tables/`tp'robust_supt10k.xls", firstrow(variables) replace

log close
