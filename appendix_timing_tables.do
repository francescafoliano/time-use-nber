********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 4 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Paper-ready appendix tables from appendix_timing_checks.do:
*           Table F1 shape of the working day (all employees and graduates),
*           Table F2 minutes in each activity by part of the day (all
*           employees; graduates in a second sheet).
*           Cells: on-site mean; WFH difference with stars; robust SE in
*           parentheses. Men: wfh4h; women: wfh4h + f_wfh.
*   -> tables/app_table_F1_daystruct.xls, tables/app_table_F2_windows.xls
* Assumptions: none beyond appendix_timing_checks.do (reads its .xls output).
********************************************************************************

capture log close
log using "../log/appendix_timing_tables.log", replace text
clear all
set more off
glo tables "../tables"

capture program drop stars
program define stars
    args b s out
    gen str3 `out' = cond(missing(`b'/`s'),"",cond(abs(`b'/`s')>=2.576,"***", ///
        cond(abs(`b'/`s')>=1.96,"**",cond(abs(`b'/`s')>=1.645,"*",""))))
end

import excel using "$tables/app_timing_daystruct.xls", firstrow clear
gen byte ord = .
local k 1
foreach v in start end span nblk gap gunp gcare gpc gtrav gbrk gleis goth {
    replace ord = `k' if var=="`v'"
    local ++k
}
gen str60 lab = ""
replace lab = "Start of paid work (clock hour)"                 if var=="start"
replace lab = "End of paid work (clock hour)"                   if var=="end"
replace lab = "Length of the working day (hours)"               if var=="span"
replace lab = "Number of separate blocks of paid work"          if var=="nblk"
replace lab = "Non-work minutes within the working day"         if var=="gap"
replace lab = "  of which: unpaid work"                         if var=="gunp"
replace lab = "  of which: care"                                if var=="gcare"
replace lab = "  of which: personal care (incl. eating)"        if var=="gpc"
replace lab = "  of which: travel"                              if var=="gtrav"
replace lab = "  of which: on a work break"                     if var=="gbrk"
replace lab = "  of which: other leisure"                       if var=="gleis"
replace lab = "  of which: sleep, TV, wellbeing and other"      if var=="goth"
capture drop stm stw
stars bm sm stm
stars bw sw stw
local f = "%9.2f"
gen str12 c1 = string(basem,"`f'")
gen str14 c2 = string(bm,"`f'") + stm
gen str12 c3 = string(basew,"`f'")
gen str14 c4 = string(bw,"`f'") + stw
gen str12 s2 = "(" + string(sm,"`f'") + ")"
gen str12 s4 = "(" + string(sw,"`f'") + ")"

expand 2
bys smp ord: gen byte r = _n
replace lab = "" if r==2
replace c1 = "" if r==2
replace c3 = "" if r==2
replace c2 = s2 if r==2
replace c4 = s4 if r==2
sort smp ord r
gen str20 panel = cond(smp=="all","All employees","Graduates")
keep panel lab c1 c2 c3 c4 n smp ord r
tostring n, replace
replace n = "" if !(ord==1 & r==1)
rename (lab c1 c2 c3 c4 n) (Variable Men_onsite_mean Men_WFH_diff Women_onsite_mean Women_WFH_diff N)
list panel Variable Men_onsite_mean Men_WFH_diff Women_onsite_mean Women_WFH_diff N, noobs sepby(panel) abbrev(20)
drop smp ord r
export excel using "$tables/app_table_F1_daystruct.xls", firstrow(variables) replace

import excel using "$tables/app_timing_windows.xls", firstrow clear
gen byte ord = .
local k 1
foreach a in work travel sleep pcare unpaid care leisx brk tv well oth {
    replace ord = `k' if act=="`a'"
    local ++k
}
gen str40 lab = ""
replace lab = "Paid work"                  if act=="work"
replace lab = "Travel"                     if act=="travel"
replace lab = "Sleep"                      if act=="sleep"
replace lab = "Personal care (incl. eating)" if act=="pcare"
replace lab = "Unpaid work"                if act=="unpaid"
replace lab = "Care"                       if act=="care"
replace lab = "Leisure (excl. work breaks)" if act=="leisx"
replace lab = "On a work break"            if act=="brk"
replace lab = "Watching TV"                if act=="tv"
replace lab = "Wellbeing and fitness"      if act=="well"
replace lab = "Other"                      if act=="oth"
capture drop stm stw
stars bm sm stm
stars bw sw stw
local f = "%9.1f"
foreach sx in m w {
    gen str12 e`sx' = string(b`sx',"`f'") + st`sx'
    gen str12 q`sx' = "(" + string(s`sx',"`f'") + ")"
    gen str12 o`sx' = "[" + string(base`sx',"`f'") + "]"
}
keep smp act ord lab win em qm om ew qw ow n
reshape wide em qm om ew qw ow n, i(smp act) j(win)

expand 3
bys smp ord: gen byte r = _n
foreach sx in m w {
    forvalues j = 1/5 {
        gen str12 `sx'`j' = cond(r==1, o`sx'`j', cond(r==2, e`sx'`j', q`sx'`j'))
    }
}
replace lab = "" if r>1
replace lab = lab + "  [on-site mean]" if r==1
gen str20 sample = cond(smp=="all","All employees","Graduates")
sort smp ord r
local wl `""06:00-09:00" "09:00-12:00" "12:00-14:00" "14:00-18:00" "18:00-22:00""'
forvalues j = 1/5 {
    local t : word `j' of `wl'
    label var m`j' "Men `t'"
    label var w`j' "Women `t'"
}
gen str8 N = string(n1) if ord==1 & r==1
list lab m1-m5 if smp=="all", noobs sep(3) abbrev(12)
list lab w1-w5 if smp=="all", noobs sep(3) abbrev(12)
foreach s in all grad {
    preserve
    keep if smp=="`s'"
    keep lab m1-m5 w1-w5 N
    rename lab Activity
    export excel using "$tables/app_table_F2_windows.xls", sheet("`s'", replace) firstrow(varlabels)
    restore
}

log close
