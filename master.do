********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Purpose : master file. Rebuilds the analysis files from the raw ONS/UKDS
*           data and produces every table and figure of the paper.
* Usage   : set the working directory to the do/ folder of this repository
*           and run   do master.do
*           Raw data are NOT distributed with the code (see README.md for
*           where to obtain them and where to put them).
* Software: Stata 19 (dtable needs Stata 18 or later).
*           User-written commands: outreg2 (SSC) and grc1leg, see below.
* Occupation: the models control for the 2-digit SOC 2020 code supplied
*           with each OTUS wave (missing SOC = separate category). No
*           information from other waves of the same respondent is used.
* Runtime : the Romano-Wolf files (10,000 bootstrap replications) take
*           several hours; each has a local `test' switch at the top.
********************************************************************************

capture log close master
log using "../log/master.log", replace text name(master)
version 19
clear all
set more off
set maxvar 10000

capture mkdir "../tables"
capture mkdir "../figures"
capture mkdir "../log"

do "raw_data"
do "raw_data_occ"
do "data_final_otus"
do "data_long_final_otus"
do "data_final_enj_sec"
do "data_w8w9"
do "data_wfh_pv"

do "data_workhours_fix"

do "data_aps"

do "fig1_aps_wfh"
do "fig_wfh_waves"
do "reg_other_time_w"
do "fig_table1_coefplot"
do "appendix_timing_checks"

do "appendix_timing_tables"
do "robust_rwolf_fast"

do "fig_timing_bands"
do "table2_secondary"
do "reg_secondary_w"
do "enj_daily"
do "fig5_enjoyment"
do "table3_productivity"

do "tableB_desc"
do "tableC3_aps"
do "tableC_desc"
do "fig_prod_histograms"
do "check_enj_nonwork"
do "check_enj_nonwork_rw"
do "travel_split"

log close master
