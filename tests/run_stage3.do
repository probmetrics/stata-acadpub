*! run_stage3.do — Master runner for Stage 3 regression & T4 performance benchmark
* Run from repository root in Stata 16.0+. Zero external downloads.

version 16.0
clear all
set more off

di as text _n "################################################################"
di as result "acadfig-stata Stage 3 Regression Runner (AP-14, AP-15, AP-16, T4)"
di as text "Stata " c(stata_version) " | OS: " c(os) " | Machine: " c(machine_type)
di as text "Date: " c(current_date) " " c(current_time)
di as text "################################################################"

do "tests/audit_palettes.do"
do "tests/test_stage3_perf_colors_export.do"
do "tests/bench_t4_performance.do" after

di as result _n "################################################################"
di as result "STAGE 3 SUITES PASSED (audit_palettes + AP-14/15/16 + T4 after)"
di as result "################################################################"
