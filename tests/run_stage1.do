*! run_stage1.do — Master Stage 1 isolated regression runner (AP-01..AP-09, T1, T2)
* Run from repository root: do "tests/run_stage1.do"

version 16.0
clear all
set more off

di as text _n "################################################################"
di as result "ACADPUB STAGE 1 REGRESSION SUITE (AP-01..AP-09 / T1 + T2)"
di as text "Date/Time : " c(current_date) " " c(current_time)
di as text "Stata     : " c(stata_version) " (" c(flavor) ") | OS: " c(os) " " c(osdtl)
di as text "CWD       : " c(pwd)
di as text "################################################################"

local _failed ""

di as result _n ">>> [1/3] Running tests/audit_palettes.do (AP-09)..."
capture noisily do "tests/audit_palettes.do"
if _rc != 0 local _failed "`_failed' audit_palettes(rc=`=_rc')"

di as result _n ">>> [2/3] Running tests/test_t1_text_integrity.do (T1 / AP-01)..."
capture noisily do "tests/test_t1_text_integrity.do"
if _rc != 0 local _failed "`_failed' test_t1(rc=`=_rc')"

di as result _n ">>> [3/3] Running tests/test_t2_env_options_export.do (T2 / AP-02..AP-08)..."
capture noisily do "tests/test_t2_env_options_export.do"
if _rc != 0 local _failed "`_failed' test_t2(rc=`=_rc')"

di as text _n "################################################################"
if strtrim("`_failed'") != "" {
    di as error "STAGE 1 REGRESSION FAILED: `_failed'"
    di as text "################################################################"
    exit 9
}
di as result "STAGE 1 REGRESSION SUMMARY: ALL 3 SUITES PASSED (0 failures)"
di as text "################################################################"
