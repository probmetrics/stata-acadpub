*! run_stage2.do — Master runner for Stage 2 regression (audit_palettes + T3)
* Run from repository root in Stata 16.0+. Zero external downloads.
* After this completes with rc=0, run tests/verify_t3_artifacts.ps1 on Windows
* to verify PNG pixel RGB/grayscale, PDF font embedding, legend center offsets,
* and 160 mm print-width font scaling.

version 16.0
clear all
set more off

di as text _n "################################################################"
di as result "acadfig-stata Stage 2 Regression Runner"
di as text "Stata " c(stata_version) " | OS: " c(os) " | Machine: " c(machine_type)
di as text "Date: " c(current_date) " " c(current_time)
di as text "################################################################"

do "tests/audit_palettes.do"
do "tests/test_t3_publication_quality.do"

di as result _n "################################################################"
di as result "STAGE 2 STATA SUITES PASSED (audit_palettes + T3)"
di as result "################################################################"
