********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Romano-Wolf step-down adjusted p-values and sup-t simultaneous
*           confidence bands for a family of WFH differences. Defines the
*           Mata function rwfast() and the program runfam; it is run by the
*           exhibit do-files that report adjusted p-values (Tables 1, 2, 3,
*           D4, E1, F1, F2, F3; Figures 4, E1, E2, F2). It estimates nothing
*           by itself.
* Usage   : runfam, fam(name) smp(all|grad) ys(outcomes) xs(regressors)
*                   reps(#) seed(#) post(postname) postc(postname)
*           posts (fam smp outcome sex b se p_rw n) to post() and
*           (fam smp crit nvalid) to postc().
* Assumptions:
*   - Model: weighted OLS (diary weights dia_wt_a as aweights) with robust
*     (HC1) standard errors. The first two regressors of xs are WFH x men
*     and WFH x women, so their coefficients are the men's and women's WFH
*     differences (a reparametrisation of WFH, WFH x Female).
*   - Algorithm of rwolf2 (Clarke, Romano and Wolf, 2020), coded in Mata so
*     that all outcomes of a family are estimated at once in each bootstrap
*     sample. Diaries are resampled with replacement from all diaries in
*     memory, and the graduate sample is selected within each bootstrap
*     sample, as rwolf2 does with an if condition. One diary per respondent.
*   - Bootstrap t-statistics |b* - b| / se*; step-down p-values with
*     hypotheses ordered by |b/se|, p_j = (#{max t* >= t_j} + 1)/(reps + 1),
*     made monotone (rwolf2 default).
*   - Sup-t band (Montiel Olea and Plagborg-Moller, 2019): critical value =
*     95th percentile of the bootstrap maximum of t* over the family.
*   - Outcomes non-zero in fewer than 10 diaries of the sample are not
*     tested (p missing). Replications with an undefined t* are dropped.
*   - Collinear dummies are dropped by invsym(); the WFH terms come first,
*     so they are never dropped. Degrees-of-freedom correction uses the rank
*     of X'WX, as regress does.
*   - The random-number seed is reset for each family, so the p-values of a
*     family do not depend on which other families are run.
********************************************************************************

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
    real matrix Y, X, Yb, Xb, b, se, T, R, Ms
    real colvector w, c, ok, idx, sel, t0, o, p, mx, srt, inc, hi, pp
    real rowvector nz, bb, sb
    real scalar Hi, N, M, H, r, j, crit, nvalid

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
    di as txt "`fam' `smp': " as res RWVALID as txt " valid replications, N = " as res RWN ///
       as txt ", sup-t critical value = " as res %5.3f RWCRIT
end
