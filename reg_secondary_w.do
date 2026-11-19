********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Author  : F. Foliano, R. Riley, L. Brown
* Purpose : full estimates of the secondary-activity regressions
*           (Tables D2 and G3 detail). -> tables/tablesec2_w*.xls
* Run from the do/ folder (master.do). Paths are relative.
********************************************************************************

clear
clear matrix
clear mata
set maxvar 10000

glo data "../data"
glo fig "../figures"
glo out "../tables"

use "$data/OTUS_seclong_final", clear
collapse (sum) eptime (mean) workinghometime female-spousewno wfh4h wave dia_wt_a iqflag ethn* soc2dig, by(newid group_s1_new)

reshape wide eptime, i(newid) j(group_s1_new)
foreach y of varlist eptime2-eptime6 {
	replace `y'=0 if `y'==.
}

gen f_wfh=wfh4h*female

reg eptime2 wfh4h f_wfh female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h f_wfh female ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary 2","All","Waves 1-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 3(1)6 {
reg eptime`t' wfh4h f_wfh female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_w.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary `t'","All","Waves 1-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

keep if wave>4
reg eptime2  wfh4h f_wfh female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_w2224.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h f_wfh female ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary 2","All","Waves 4-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 3(1)6 {
reg eptime`t' wfh4h f_wfh female i.wave  ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_w2224.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary `t'","All","Waves 4-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

keep if ed1==1
reg eptime2  wfh4h f_wfh female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
   keep(wfh4h f_wfh female ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary 2","All","Waves 4-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 3(1)6 {
reg eptime`t' wfh4h f_wfh female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_wgr.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h f_wfh female) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary `t'","All","Waves 4-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}

keep if ed1==1
keep if wave>4
reg eptime2  wfh4h f_wfh female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_wgr2224.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h f_wfh female) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary 2","All","Waves 4-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab replace

foreach t of numlist 3(1)6 {
reg eptime`t' wfh4h f_wfh female i.wave ed1-ed3 age1-age4 single healthcond housetenure hhsize1-hhsize_missing workhours1-workhours3 child1-child3 i.region mincome_1-mincome_11 ethn1  i.soc2dig [aw=dia_wt_a], robust

lincom wfh4h+f_wfh
local fwfh = r(estimate)
local pv_fwfh=r(p)
local se_fwfh=r(se)

 outreg2 using "$out/tablesec2_wgr2224.xls", cttop("`y'") depvar  ///
 adds(WFH Female,`fwfh', WFH Female Pv, `pv_fwfh', WFH Female s.e., `se_fwfh') ///
 keep(wfh4h female f_wfh ) sortvar(female wfh4h f_wfh) ///
    ctitle( "Secondary `t'","All","Waves 4-8") bdec(3) tdec(3) alpha(.01, .05, .10) excel lab append
}
