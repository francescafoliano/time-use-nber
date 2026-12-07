********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Self-perceived productivity and enjoyment of work episodes on days
*           spent working from home and on-site, March 2024 - March 2025:
*             Table 5   all employees (on-site mean, WFH difference)
*             Table F4  graduates
*             Table C3  full estimates, all employees and graduates
* Input   : data/data_prod.dta (data4_productivity.do)
* Output  : tables/table5_C3_F4.xls (coefficients, SEs, N, R2 and on-site
*           means, by sample and outcome)
* Assumptions:
*   - Productivity coded 5 = 100% productive ... 1 = less than 70%; binary
*     indicators: at least 80%, at least 90%, 100%. Enjoyment 1-7.
*     Episode means are rounded to integers.
*   - Columns 1 and 5: OLS; columns 2-4: probit average marginal effects.
*     Men: WFH; women: WFH + WFH x female.
*   - Diary weights (rounded) as pweights; SEs clustered by diary, since
*     each diary has about two work episodes. Diary = (newid, wave).
*   - Respondents without an occupation code are kept, with a separate
*     category for missing SOC.
********************************************************************************

capture log close
log using "../log/table5_C3_F4.log", replace text
clear all
set more off

glo data   "../data"
glo tables "../tables"

use "$data/data_prod.dta", clear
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

use `res', clear
format b se %9.3f
list, sepby(smp var) noobs
export excel using "$tables/table5_C3_F4.xls", firstrow(variables) replace

log close
