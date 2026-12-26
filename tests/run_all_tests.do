* =============================================================================
* run_all_tests.do — Master Isolated Regression Runner for acadfig / figset
*
* Usage (run from repository root containing f/figset.ado):
*   do tests/run_all_tests.do          // Run all 15 Stata verification suites
*   do tests/run_all_tests.do core     // Zero-third-party core only (skips T9)
*   do tests/run_all_tests.do recent   // Fast check: v2.6.0 + v2.7.0 + SVG/EPS + v3.1.0 + v3.2.0
*
* Companion Windows PowerShell PDF/pixel audits (optional, run after tests):
*   powershell -ExecutionPolicy Bypass -File tests/verify_t3_artifacts.ps1
*   powershell -ExecutionPolicy Bypass -File tests/verify_v250_stage1.ps1
*   powershell -ExecutionPolicy Bypass -File tests/verify_v250_stage2.ps1
*
* Companion performance benchmark (run separately):
*   do tests/bench_t4_performance.do v310
* =============================================================================
version 16.0
args mode
local mode = lower(strtrim("`mode'"))
if "`mode'" == "" local mode "all"

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "run_all_tests error: run from repository root containing f/figset.ado"
    exit 601
}

if !inlist("`mode'", "all", "core", "recent") {
    di as error `"run_all_tests error: mode must be all, core, or recent (got "`mode'")."'
    exit 198
}

if "`mode'" == "recent" {
    local suites "test_v260_visual_globals.do test_v270_fillstyle_contrast.do test_svg_eps_edges.do test_v310_airy_editorial.do test_v320_empirical_polish.do"
}
else if "`mode'" == "core" {
    local suites "audit_palettes.do test_t1_text_integrity.do test_t2_env_options_export.do test_t3_publication_quality.do test_stage3_perf_colors_export.do test_stage4_subcmd_check.do test_v250_stage1_p0.do test_v250_stage2.do test_v250_stage3.do test_v260_visual_globals.do test_v270_fillstyle_contrast.do test_svg_eps_edges.do test_v310_airy_editorial.do test_v320_empirical_polish.do"
}
else {
    local suites "audit_palettes.do test_t1_text_integrity.do test_t2_env_options_export.do test_t3_publication_quality.do test_stage3_perf_colors_export.do test_stage4_subcmd_check.do test_v250_stage1_p0.do test_v250_stage2.do test_v250_stage3.do test_v250_t9_thirdparty.do test_v260_visual_globals.do test_v270_fillstyle_contrast.do test_svg_eps_edges.do test_v310_airy_editorial.do test_v320_empirical_polish.do"
}

local n_total : word count `suites'
local n_pass = 0
local n_fail = 0
local t_all_start = clock("`c(current_date)' `c(current_time)'", "DMYhms")

di as text _n "{hline 76}"
di as result "acadfig / figset MASTER TEST RUNNER (mode=`mode', suites=`n_total')"
di as result "Environment: Stata `c(stata_version)' | OS `c(os)' | `c(current_date)' `c(current_time)'"
di as text "{hline 76}"

* Ensure no stale acadfig_cache_* path from an earlier session shadows isolated suites
local _adop `"`c(adopath)'"'
local _adop : subinstr local _adop ";" " ", all
foreach _ap of local _adop {
    if strpos(lower(`"`_ap'"'), "acadfig_cache_") > 0 {
        capture quietly adopath - `"`_ap'"'
    }
}
global FIGSET_CACHE_ADOPATH ""
global FIGSET_CACHE_ROOT ""

local idx = 0
foreach s of local suites {
    local ++idx
    local t0 = clock("`c(current_date)' `c(current_time)'", "DMYhms")
    di as text _n ">>> [`idx'/`n_total'] Running tests/`s' ..."
    capture noisily quietly do "tests/`s'"
    local s_rc = _rc
    local _adop `"`c(adopath)'"'
    local _adop : subinstr local _adop ";" " ", all
    foreach _ap of local _adop {
        if strpos(lower(`"`_ap'"'), "acadfig_cache_") > 0 {
            capture quietly adopath - `"`_ap'"'
        }
    }
    global FIGSET_CACHE_ADOPATH ""
    global FIGSET_CACHE_ROOT ""
    local t1 = clock("`c(current_date)' `c(current_time)'", "DMYhms")
    local dt = round((`t1' - `t0') / 1000, 1)
    local res_name_`idx' "`s'"
    local res_rc_`idx'   = `s_rc'
    local res_dt_`idx'   = `dt'
    if `s_rc' == 0 {
        local ++n_pass
        di as result "    [PASS] `s' (`dt's)"
    }
    else {
        local ++n_fail
        di as error  "    [FAIL] `s' (rc=`s_rc', `dt's)"
    }
}

local t_all_end = clock("`c(current_date)' `c(current_time)'", "DMYhms")
local dt_all = round((`t_all_end' - `t_all_start') / 1000, 1)

di as text _n "{hline 76}"
di as result "MASTER REGRESSION SUMMARY (mode=`mode' | `dt_all's total)"
di as text "{hline 76}"
forvalues k = 1/`n_total' {
    local sn "`res_name_`k''"
    local rc = `res_rc_`k''
    local dt = `res_dt_`k''
    if `rc' == 0 {
        di as result "  [PASS] " as text %-38s "`sn'" " (" %3.0f `dt' "s)"
    }
    else {
        di as error  "  [FAIL] " as text %-38s "`sn'" " (rc=`rc', " %3.0f `dt' "s)"
    }
}
di as text "{hline 76}"
di as result "TOTAL: PASS = `n_pass' / `n_total' | FAIL = `n_fail'"
di as text "{hline 76}"

if `n_fail' > 0 {
    di as error "run_all_tests FAILED (`n_fail' suite(s) failed)."
    exit 9
}
di as result "ALL `n_total' SUITES PASSED!"
