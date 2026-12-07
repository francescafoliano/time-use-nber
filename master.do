********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Master file. Builds the analysis files from the raw ONS/UKDS data
*           and produces every table and figure of the paper. Each exhibit
*           do-file is named after the exhibit(s) it produces.
* Usage   : set the working directory to the do/ folder and run
*               do master.do
*           Raw data are not distributed (see README.md).
* Software: Stata 19. User-written commands: outreg2 (SSC) and grc1leg.
* Runtime : the Romano-Wolf p-values and sup-t bands use 10,000 bootstrap
*           replications and take several hours. For a quick check, set
*           RWREPS (and BSREPS, the bootstrap of Table 4, Panel B) to a
*           small number below.
********************************************************************************
capture log close _all

* output folders (the repository holds do-files only)
capture mkdir "../log"
capture mkdir "../tables"
capture mkdir "../figures"
capture mkdir "../data"
capture mkdir "../data/occ"
capture mkdir "../data/aps"
capture mkdir "../data/uktus"

log using "../log/master.log", replace text name(master)
version 19
clear all
set more off
set maxvar 10000

global RWREPS 10000     // Romano-Wolf / sup-t bootstrap replications
global BSREPS 999       // bootstrap replications, Table 4 Panel B

* ---- 1. Analysis files ---------------------------------------------------
do data0_lookups         // activity groups and clock-hour lookups (built from code)
do data1_import          // OTUS diaries and occupation codes
do data2_diaries         // main activities: slot and diary files
do data3_secondary       // secondary activities and enjoyment
do data4_productivity    // work episodes with productivity, waves 8-9
do data5_timing          // activities by clock hour, shape of the working day
do data6_aps             // Annual Population Survey 2012-2024

* ---- 2. Main text --------------------------------------------------------
do fig1                  // Figure 1
do fig2                  // Figure 2
do fig3_figF1            // Figures 3, F1
do table1_C1_D1_F1       // Tables 1, C1a, C1b, D1, F1
do fig4_figE1_E2_F2      // Figures 4, E1, E2, F2
do table2_F2             // Tables 2, F2
do table3_C2_F3          // Tables 3, C2, F3
do table4_D3_F5          // Tables 4, D3, F5
do fig5_figF3            // Figures 5, F3
do table5_C3_F4          // Tables 5, C3, F4

* ---- 3. Appendices -------------------------------------------------------
do figB1_B2              // Figures B1, B2
do tableB1_B2_B3         // Tables B1, B2, B3
do tableB4_B7            // Tables B4-B7
do tableD2               // Table D2
do tableD4               // Table D4
do tableE1               // Table E1

log close master
