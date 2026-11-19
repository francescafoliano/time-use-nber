********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 5 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Table 3 (main text) and Table D3 (Appendix D): self-perceived
*           productivity and enjoyment of work episodes, WFH vs on-site,
*           March 2024 - March 2025, all employees and graduates. Replaces
*           Figure 6 (fig_prod_coefplot.do). Same specification and sample as
*           fig_prod_coefplot.do (no missing SOC; SOC, region and wave
*           dummies), but standard errors are now CLUSTERED BY DIARY, because
*           each diary contributes about two work episodes.
*           Also tests whether the WFH differences differ between graduates
*           and non-graduates (reported in the log only).
*   -> tables/table3_productivity.xls (all coefficients, both tables)
* Assumptions:
*   - Diary id: did = group(newid wave). newid in data_prod is numbered from
*     1 within each wave (data_prod_w8.do) and the two waves are appended,
*     so newid alone does not identify a diary.
*   - Diary weights dia_wt_a (rounded, as in reg_prod_episode_all_w.do) as
*     pweights; vce(cluster did).
*   - Columns 2-4: probit average marginal effects (margins, dydx) of
*     female, wfh4h and f_wfh, as in the paper; columns 1 and 5: OLS.
*   - Men: coefficient on wfh4h. Women: wfh4h + f_wfh (lincom).
*   - Baselines: weighted means (shares) among on-site (wfh4h==0) workers of
*     the same sex in the estimation sample.
********************************************************************************

capture log close
log using "../log/table3_productivity.log", replace text
clear all
set more off

glo data   "../data"
glo tables "../tables"

use "$data/data_prod", clear
drop if prod==.
replace prod=round(prod)
replace prod=6-prod
gen Iprod1=(prod>=3)
gen Iprod2=(prod>=4)
gen Iprod3=(prod==5)
gen f_wfh=female*wfh4h
replace enj=round(enj)
replace dia_wt_a=round(dia_wt_a)

egen did = group(newid wave)
bysort did: egen sdf = sd(female)
assert sdf==0 | sdf==.
drop sdf

local X "age1-age4 mincome_1-mincome_11 single child1-child3 ed1-ed3 workhours1 workhours3 healthcond hhsize1-hhsize_missing ethn1 publicsector supervise i.soc2dig i.wave i.region"
local Y "prod Iprod1 Iprod2 Iprod3 enj"

tempname pf
tempfile res
postfile `pf' str5 smp str6 var str8 term double(b se) using `res'
foreach s in all grad {
    preserve
    if "`s'"=="grad" keep if ed1==1
    foreach y of local Y {
        if inlist("`y'","prod","enj") qui reg `y' female wfh4h f_wfh `X' [pw=dia_wt_a], vce(cluster did)
        else                          qui probit `y' female wfh4h f_wfh `X' [pw=dia_wt_a], vce(cluster did)
        local N  = e(N)
        local NC = e(N_clust)
        local r2 = cond(inlist("`y'","prod","enj"), e(r2), e(r2_p))
        capture drop es
        gen byte es = e(sample)
        qui sum `y' if es & wfh4h==0 & female==0 [aw=dia_wt_a]
        local bm = r(mean)
        qui sum `y' if es & wfh4h==0 & female==1 [aw=dia_wt_a]
        local bw = r(mean)
        if !inlist("`y'","prod","enj") qui margins, dydx(female wfh4h f_wfh) post
        foreach t in wfh4h female f_wfh {
            post `pf' ("`s'") ("`y'") ("`t'") (_b[`t']) (_se[`t'])
        }
        qui lincom wfh4h + f_wfh
        post `pf' ("`s'") ("`y'") ("wfh_w") (r(estimate)) (r(se))
        post `pf' ("`s'") ("`y'") ("N") (`N') (.)
        post `pf' ("`s'") ("`y'") ("ndiary") (`NC') (.)
        post `pf' ("`s'") ("`y'") ("r2") (`r2') (.)
        post `pf' ("`s'") ("`y'") ("base_m") (`bm') (.)
        post `pf' ("`s'") ("`y'") ("base_w") (`bw') (.)
    }
    restore
}
postclose `pf'

gen byte wfh_m  = wfh4h*(1-female)
gen byte wfh_w  = wfh4h*female
gen byte gwfh_m = wfh_m*ed1
gen byte gwfh_w = wfh_w*ed1
foreach y of local Y {
    if inlist("`y'","prod","enj") qui reg `y' wfh_m wfh_w gwfh_m gwfh_w female `X' [pw=dia_wt_a], vce(cluster did)
    else                          qui probit `y' wfh_m wfh_w gwfh_m gwfh_w female `X' [pw=dia_wt_a], vce(cluster did)
    qui test gwfh_m gwfh_w
    local pj = r(p)
    di "`y': graduate x WFH, men " %7.3f _b[gwfh_m] " (p=" %5.3f 2*normal(-abs(_b[gwfh_m]/_se[gwfh_m])) ")" ///
       ", women " %7.3f _b[gwfh_w] " (p=" %5.3f 2*normal(-abs(_b[gwfh_w]/_se[gwfh_w])) "); joint p=" %5.3f `pj'
}

tempname pv
tempfile resv
postfile `pv' str5 smp str6 var double(bm se_m bw se_w N nd) using `resv'
foreach s in all grad {
    foreach y of local Y {
        local c "soc2dig > 0"
        if "`s'"=="grad" local c "`c' & ed1==1"
        if inlist("`y'","prod","enj") qui reg `y' female wfh4h f_wfh `X' if `c' [pw=dia_wt_a], vce(cluster did)
        else                          qui probit `y' female wfh4h f_wfh `X' if `c' [pw=dia_wt_a], vce(cluster did)
        local N = e(N)
        local nd = e(N_clust)
        if !inlist("`y'","prod","enj") qui margins, dydx(wfh4h f_wfh) post
        local bm = _b[wfh4h]
        local sm = _se[wfh4h]
        qui lincom wfh4h + f_wfh
        post `pv' ("`s'") ("`y'") (`bm') (`sm') (r(estimate)) (r(se)) (`N') (`nd')
    }
}
postclose `pv'
preserve
use `resv', clear
format bm se_m bw se_w %9.3f
di as res "Robustness: valid SOC only (men: WFH; women: WFH + WFH x Female)"
list, sepby(smp) noobs
export excel using "$tables/table3_productivity_validsoc.xls", firstrow(variables) replace
restore

use `res', clear
format b se %9.3f
list, sepby(smp var) noobs

export excel using "$tables/table3_productivity.xls", firstrow(variables) replace

log close
