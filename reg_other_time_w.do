********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : original 2025; revised 4 November 2026 (with Claude)
* Author  : F. Foliano
* Purpose : Table 1 regressions: minutes in each activity group on WFH (>=4h),
*           female and WFH x female, Table 1 controls, diary weights, robust SEs.
*           All waves and Nov 2022-Mar 2025 (wave>4), all employees and graduates.
*   -> tables/tableact_w, tableact2224_w, tableact_wgr, tableact2224_wgr,
*      tableact2224_wnomiss (.xls/.txt)
* Revision 4 Nov 2026: relative paths; log added; the graduate Nov22-Mar25
*   sleep regression (eptime1) now uses the diary weights [aw=dia_wt_a] like
*   all other regressions (it was unweighted). Backup of the previous version:
*   reg_other_time_w_pre_weightfix_04Nov26.do
********************************************************************************

capture log close
log using "../log/reg_other_time_w.log", replace text

clear
clear matrix
clear mata
set maxvar 10000
glo data "../data"
glo figures "../figures"
glo out "../tables"

use "$data/OTUS_mainlong_final.dta", clear
gen f_wfh=wfh4h*female

reg eptime1 wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","1") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 2(1)12 {
reg eptime`t' wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","`t'") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

reg totwork wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","Tot work") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append

preserve
keep if wave>4
reg eptime1 wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","1") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 2(1)12 {
reg eptime`t' wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","`t'") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

reg totwork wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","Tot work") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append

restore

preserve
keep if ed1==1
reg eptime1 wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","1") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 2(1)12 {
reg eptime`t' wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","`t'") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

reg totwork wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","Tot work") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append

keep if wave>4
reg eptime1 wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 i.soc2dig ethn1 [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","1") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 2(1)12 {
reg eptime`t' wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","`t'") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

reg totwork wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","Tot work") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append

restore

use "$data/OTUS_mainlong_final.dta", clear
gen f_wfh=wfh4h*female
mdesc soc2dig

drop if soc2dig==0

keep if wave>4
reg eptime1 wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_wnomiss.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","1") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 2(1)12 {
reg eptime`t' wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_wnomiss.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","`t'") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

reg totwork wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tableact2224_wnomiss.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","Tot work") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append

foreach g in 0 1 {
preserve
	keep if female==`g'

reg eptime1 wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

 outreg2 using "$out/tableact2224_wnomiss`g'.xls", cttop("`y'") depvar  ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","1") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 2(1)12 {
reg eptime`t' wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

 outreg2 using "$out/tableact2224_wnomiss`g'.xls", cttop("`y'") depvar  ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","`t'") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

reg totwork wfh4h f_wfh i.wave female ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1 i.soc2dig [aw=dia_wt_a], robust

 outreg2 using "$out/tableact2224_wnomiss`g'.xls", cttop("`y'") depvar  ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Group","Tot work") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
restore
}

capture log close
