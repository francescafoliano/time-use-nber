********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Date    : 12 November 2026
* Author  : F. Foliano (code prepared with Claude)
* Purpose : Main WFH definition of the paper from 12 November 2026, following
*           Pabilonia and Vernon (2022): a diary day is a WFH day if all paid
*           work is done at home, and an on-site day if at least 4 hours of
*           paid work are done away from home. Days with some paid work at
*           home and less than 4 hours away (mixed days) are set to missing,
*           so they leave every analysis that uses wfh4h (regressions,
*           shares, means "if wfh4h==0", "keep if wfh4h<.").
*           The variable keeps the name wfh4h so that the analysis do-files
*           run unchanged; the previous definition (>= 4 hours at home) is
*           kept as wfh4h_ge4h.
*           Run after the data do-files (raw_data ... data_prod_w8) and
*           before any analysis do-file. Idempotent: it rebuilds wfh4h from
*           totwork and workinghometime every time it runs.
* Assumptions:
*   - Sample: diaries with at least 4 hours of paid work (totwork >= 240),
*     as before; so an all-at-home day has at least 4 hours at home.
*   - away = totwork - workinghometime, i.e. workplace plus "other places"
*     (cafe etc., about 3% of away time). Waves 1-2 have no separate
*     "other place" code (totwork = workplace + home).
*   - Values are diary-level means in the episode-level files, so the
*     equality workinghometime == totwork is exact.
*   - Backup of the files before the change: data/backup_ge4h_12Nov26/.
********************************************************************************

capture log close
log using "../log/data_wfh_pv.log", replace text
clear all
set more off

glo data "../data"

foreach f in OTUS_final OTUS_mainlong_final OTUS_mainlonghour_final OTUS_seclong_final data_prod {
    use "$data/`f'.dta", clear
    di as res _n "=== `f' (N = " _N ")"
    capture confirm variable wfh4h_ge4h
    if _rc {
        rename wfh4h wfh4h_ge4h
        label var wfh4h_ge4h "WFH >= 4 hours at home (definition used until 11 Nov 2026)"
    }
    else drop wfh4h
    capture drop __0*
    gen byte wfh4h = (workinghometime == totwork) ///
        if totwork >= 240 & totwork < . & (workinghometime == totwork | totwork - workinghometime >= 240)
    label var wfh4h "WFH day: all paid work at home (1) vs >= 4 hours away (0); mixed days missing (Pabilonia-Vernon)"
    tab wfh4h_ge4h wfh4h if wave >= 5, m
    save "$data/`f'.dta", replace
}

log close
