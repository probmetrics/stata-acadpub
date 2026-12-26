*! run_stage4.do — Master runner for Stage 4 (AP-18 Subcommands + AP-19 Presets & Read-Only Check)
version 16.0
clear all
set more off

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "run_stage4 error: please run from the repository root containing f/figset.ado"
    exit 601
}

di as result _n "======================================================================"
di as result "ACADFIG STAGE 4 RUNNER — AP-18 + AP-19"
di as result "Stata `c(stata_version)' | OS `c(os)' | `c(current_date)' `c(current_time)'"
di as result "======================================================================"

do "tests/test_stage4_subcmd_check.do"

di as result _n "======================================================================"
di as result "STAGE 4 RUNNER COMPLETE: ALL SUITES PASSED"
di as result "======================================================================"
