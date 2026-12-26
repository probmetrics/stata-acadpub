*! test_stage4_subcmd_check.do — Stage 4 Isolated Regression Suite (AP-18 + AP-19)
* Tests:
*   S4-A: AP-18 subcommand equivalence (set/polish/export/query/restore/reset/clearcache/colors)
*   S4-B: AP-18 strict rejection of ambiguous abbreviations & cross-phase mixing (zero state leak)
*   S4-C: AP-19 preset(journal|journal_cn|slides|print) expansion, override precedence & zero device-font write
*   S4-D: AP-19 read-only figset check (PNG/PDF/GPH readback, T3 small-font warning, AP-10 bar grayscale
*         collision warning, low-DPI warning, strict zero-mutation audit, and honest "unchecked" reporting)
*
* Zero third-party dependencies; 100% self-contained; run from repo root.

version 16.0
clear all
set more off
set seed 20261217

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "test_stage4 error: run from repository root containing f/figset.ado"
    exit 601
}

adopath ++ "f"
adopath ++ "s"
discard

local outdir "tests/out/stage4"
capture mkdir "tests/out"
capture mkdir "`outdir'"
local cjkdir "`outdir'/中文 目录"
capture mkdir "`cjkdir'"

* Clean previous Stage 4 test artifacts cleanly
foreach f in ///
    "`cjkdir'/fig new 1.png" "`cjkdir'/fig new 1.pdf" "`cjkdir'/fig new 1.gph" ///
    "`cjkdir'/fig old 1.png" "`cjkdir'/fig old 1.pdf" "`cjkdir'/fig old 1.gph" ///
    "`outdir'/exp_def.png" "`outdir'/exp_def.pdf" "`outdir'/exp_def.gph" ///
    "`outdir'/exp_ovr.png" "`outdir'/exp_ovr.pdf" "`outdir'/exp_ovr.gph" ///
    "`outdir'/chk_ok.png" "`outdir'/chk_ok.pdf" "`outdir'/chk_ok.gph" ///
    "`outdir'/chk_only_png.png" "`outdir'/chk_lowdpi.png" "`outdir'/chk_lowdpi.pdf" "`outdir'/chk_lowdpi.gph" ///
    "`outdir'/chk_small_comb.png" "`outdir'/chk_small_comb.pdf" "`outdir'/chk_small_comb.gph" ///
    "`outdir'/chk_cal_comb.png" "`outdir'/chk_cal_comb.pdf" "`outdir'/chk_cal_comb.gph" ///
    "`outdir'/chk_bar_old.png" "`outdir'/chk_bar_old.pdf" "`outdir'/chk_bar_old.gph" ///
    "`outdir'/chk_bar_6a.png" "`outdir'/chk_bar_6a.pdf" "`outdir'/chk_bar_6a.gph" ///
    "`outdir'/chk_bar_div.png" "`outdir'/chk_bar_div.pdf" "`outdir'/chk_bar_div.gph" {
    capture erase `"`f'"'
}

* Assertion harness
global S4_PASS = 0
global S4_FAIL = 0

mata:
real scalar _s4_fsize(string scalar p)
{
    real scalar fh, sz
    fh = _fopen(p, "r")
    if (fh < 0) return(-1)
    (void) _fseek(fh, 0, 1)
    sz = ftell(fh)
    fclose(fh)
    return(sz)
}
end

capture program drop _s4_assert
program define _s4_assert
    args cond msg
    if (`cond') {
        global S4_PASS = $S4_PASS + 1
        di as text "  [PASS] `msg'"
    }
    else {
        global S4_FAIL = $S4_FAIL + 1
        di as error "  [FAIL] `msg'"
    }
end

capture program drop _s4_expect_err
program define _s4_expect_err
    args expected_rc cmd label
    local pre_scm  "`c(scheme)'"
    local pre_st   "$FIGSET_STYLE"
    local pre_pal  "$FIGSET_PALETTE"
    local pre_bs   "$FIGSET_BARSTYLE"
    local pre_fn   "$FIGSET_FONT"
    local pre_ef   "$FIGSET_EXPORT_FORMATS"
    local pre_ed   "$FIGSET_EXPORT_DPI"
    local pre_eN   = e(N)
    local pre_ado  `"`c(adopath)'"'

    capture noisily `cmd'
    local got_rc = _rc

    local rc_ok = (`got_rc' == `expected_rc')
    if `expected_rc' == -1 local rc_ok = (`got_rc' != 0)
    local state_ok = ("`c(scheme)'" == "`pre_scm'" ///
        & "$FIGSET_STYLE" == "`pre_st'" ///
        & "$FIGSET_PALETTE" == "`pre_pal'" ///
        & "$FIGSET_BARSTYLE" == "`pre_bs'" ///
        & "$FIGSET_FONT" == "`pre_fn'" ///
        & "$FIGSET_EXPORT_FORMATS" == "`pre_ef'" ///
        & "$FIGSET_EXPORT_DPI" == "`pre_ed'" ///
        & e(N) == `pre_eN' ///
        & `"`c(adopath)'"' == `"`pre_ado'"')
    local _ok = (`rc_ok' & `state_ok')
    _s4_assert `_ok' "`label' (rc=`got_rc', expected=`expected_rc', zero_leak=`state_ok')"
end

* Save clean isolated baseline environment (independent of any prior session state)
macro drop FIGSET_*
capture set scheme stcolor
if _rc != 0 set scheme s2color
local orig_scm "`c(scheme)'"
quietly graph set pdf
local orig_pdf_ff    `"`r(fontface)'"'
local orig_pdf_sans  `"`r(fontfacesans)'"'
local orig_pdf_serif `"`r(fontfaceserif)'"'
quietly graph set svg
local orig_svg_ff    `"`r(fontface)'"'
local orig_svg_sans  `"`r(fontfacesans)'"'
local orig_svg_serif `"`r(fontfaceserif)'"'

di as result _n "======================================================================"
di as result "STAGE 4 REGRESSION SUITE (AP-18 Subcommands + AP-19 Presets & Check)"
di as result "Stata `c(stata_version)' | OS `c(os)' | Seed 20261217"
di as result "======================================================================"

* Populate e() to guard against accidental e() clearing
sysuse auto, clear
quietly regress price mpg weight
local base_eN = e(N)
local base_er2 = e(r2)

* =============================================================================
* S4-A: AP-18 Subcommand Equivalence (set/polish/export/query/restore/reset/clearcache/colors)
* =============================================================================
di as result _n "--- [S4-A] AP-18 Subcommand Equivalence & Shared Core ---"

* A1. figset set vs figset, ...
figset, style(wide) palette(cblind) barstyle(diverging) spines(box) markstyle(clean) histstyle(crisp) ///
    font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
local old_scm  "`c(scheme)'"
local old_st   "$FIGSET_STYLE"
local old_pal  "$FIGSET_PALETTE"
local old_bs   "$FIGSET_BARSTYLE"
local old_sp   "$FIGSET_SPINES"
local old_mk   "$FIGSET_MARKSTYLE"
local old_hi   "$FIGSET_HISTSTYLE"
local old_fn   "$FIGSET_FONT"
local old_cn   "$FIGSET_CNFONT"
local old_en   "$FIGSET_ENFONT"
local old_mx   "$FIGSET_MIXED"
local old_mi   "$FIGSET_MATHIT"
local old_ef   "$FIGSET_EXPORT_FORMATS"
local old_ed   "$FIGSET_EXPORT_DPI"
local old_rpal "`r(palette)'"
local old_rbs  "`r(barstyle)'"

figset restore
local _ok = ("`c(scheme)'" == "`orig_scm'" & "$FIGSET_STYLE" == "" & r(restored) == 1)
_s4_assert `_ok' "A1a: figset restore reverts pre-figset scheme and clears globals"

figset set, style(wide) palette(cblind) barstyle(diverging) spines(box) markstyle(clean) histstyle(crisp) ///
    font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
local _ok = ("`c(scheme)'" == "`old_scm'" & "$FIGSET_STYLE" == "`old_st'" & "$FIGSET_PALETTE" == "`old_pal'" & "$FIGSET_BARSTYLE" == "`old_bs'")
_s4_assert `_ok' "A1b: figset set matches legacy figset scheme/style/palette/barstyle"
local _ok = ("$FIGSET_SPINES" == "`old_sp'" & "$FIGSET_MARKSTYLE" == "`old_mk'" & "$FIGSET_HISTSTYLE" == "`old_hi'" & "$FIGSET_FONT" == "`old_fn'" & "$FIGSET_MATHIT" == "`old_mi'")
_s4_assert `_ok' "A1c: figset set matches legacy figset spines/mark/hist/font/mathitalic"
local _ok = ("$FIGSET_EXPORT_FORMATS" == "`old_ef'" & "$FIGSET_EXPORT_DPI" == "`old_ed'" & "`r(palette)'" == "`old_rpal'" & "`r(barstyle)'" == "`old_rbs'")
_s4_assert `_ok' "A1d: figset set matches legacy figset export defaults & r()"

* A2. figset query & figset colors zero-write check
local pre_q_scm "`c(scheme)'"
local pre_q_ado `"`c(adopath)'"'
figset query
local _ok = ("`r(mode)'" == "query" & "`r(palette)'" == "cblind" & "`r(barstyle)'" == "diverging" & "`r(export_formats)'" == "png pdf gph" & r(export_dpi) == 320)
_s4_assert `_ok' "A2a: figset query reports current state accurately"
local _ok_a2b = ("`c(scheme)'" == "`pre_q_scm'" & `"`c(adopath)'"' == `"`pre_q_ado'"' & e(N) == `base_eN')
_s4_assert `_ok_a2b' "A2b: figset query produces zero writes"

figset colors, palette(cblind) barstyle(categorical)
local _ok = ("`r(mode)'" == "colors" & "`r(bar3)'" == "5 113 91%86" & "`c(scheme)'" == "`pre_q_scm'" & "$FIGSET_PALETTE" == "cblind" & "$FIGSET_BARSTYLE" == "diverging" & e(N) == `base_eN')
_s4_assert `_ok' "A2c: figset colors returns canonical Candidate 6A with zero writes"

* A3. figset polish vs figset, polish (multi-line title, mathitalic, legendcols)
figset set, style(wide) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
twoway (scatter price mpg if foreign == 0) (scatter price mpg if foreign == 1), ///
    title("旧接口标题" "含公式 x 与 R{sup:2}") subtitle("(a) DID 基准") ///
    xtitle("里程 mpg") ytitle("价格 (USD)") ///
    legend(order(1 "国产车" 2 "进口车")) name(g_old, replace) nodraw
twoway (scatter price mpg if foreign == 0) (scatter price mpg if foreign == 1), ///
    title("旧接口标题" "含公式 x 与 R{sup:2}") subtitle("(a) DID 基准") ///
    xtitle("里程 mpg") ytitle("价格 (USD)") ///
    legend(order(1 "国产车" 2 "进口车")) name(g_new, replace) nodraw

figset, polish name(g_old) title("统一双行标题" "斜体变量 x 与 R{sup:2}") legendcols(2)
local old_np = r(n_processed)
figset polish g_new, title("统一双行标题" "斜体变量 x 与 R{sup:2}") legendcols(2)
local new_np = r(n_processed)

local t_old_1 `"`.g_old.title.text[1]'"'
local t_old_2 `"`.g_old.title.text[2]'"'
local t_new_1 `"`.g_new.title.text[1]'"'
local t_new_2 `"`.g_new.title.text[2]'"'
local s_old   `"`.g_old.subtitle.text[1]'"'
local s_new   `"`.g_new.subtitle.text[1]'"'
local l1_old  `"`.g_old.legend.plotregion1.label[1].text[1]'"'
local l1_new  `"`.g_new.legend.plotregion1.label[1].text[1]'"'
local _eq_txt = (strlen(`"`t_old_1'"') > 10 & strlen(`"`t_old_2'"') > 10 & `"`t_old_1'"' == `"`t_new_1'"' & `"`t_old_2'"' == `"`t_new_2'"' & `"`s_old'"' == `"`s_new'"' & `"`l1_old'"' == `"`l1_new'"')
_s4_assert `_eq_txt' "A3a: figset polish produces byte-identical multi-line SMCL text to legacy figset, polish"
local _lc_old = `.g_old.legend.style.cols.val'
local _lc_new = `.g_new.legend.style.cols.val'
local _eq_leg = (`_lc_old' == `_lc_new' & `_lc_old' == 2 & `old_np' == `new_np')
_s4_assert `_eq_leg' "A3b: figset polish matches legacy legendcols & n_processed (`new_np')"

* A4. figset export vs figset, export (with CJK/spaces path, session default inheritance & override, noreplace)
figset, name(g_old) export("`cjkdir'/fig old 1") formats(png pdf gph) dpi(320) replace
local old_pw = r(png_width)
local old_edpi = r(effective_dpi)

figset export g_new using "`cjkdir'/fig new 1", formats(png pdf gph) dpi(320) replace
local new_pw = r(png_width)
local new_edpi = r(effective_dpi)
* A4b/A4c/A4d/A4f/A5a/D2-D4 clean boolean evals
local _ok_a4a = (`old_pw' == `new_pw' & `new_pw' == 2176 & abs(`old_edpi' - `new_edpi') < 0.01)
_s4_assert `_ok_a4a' "A4a: figset export matches legacy PNG width (`new_pw') & effective DPI (`new_edpi')"
capture confirm file "`cjkdir'/fig new 1.png"
local e1 = (_rc == 0)
capture confirm file "`cjkdir'/fig new 1.pdf"
local e2 = (_rc == 0)
capture confirm file "`cjkdir'/fig new 1.gph"
local e3 = (_rc == 0)
local _ok_a4b = (`e1' & `e2' & `e3')
_s4_assert `_ok_a4b' "A4b: figset export writes PNG, PDF, GPH to CJK path with spaces"

* noreplace rejects existing file cleanly (rc=602)
_s4_expect_err 602 `"figset export g_new using "`cjkdir'/fig new 1", formats(png pdf gph) noreplace"' "A4c: figset export noreplace rejects existing targets with rc=602"

* Session default inheritance (formats="png pdf gph", dpi=320) + single-call override non-persistence
figset export g_new using "`outdir'/exp_def", replace
local _ok_a4d = (r(png_width) == 2176 & abs(r(effective_dpi) - 320) < 0.2)
_s4_assert `_ok_a4d' "A4d: figset export inherits session exportformats & exportdpi"
capture confirm file "`outdir'/exp_def.gph"
local _ok_a4e = (_rc == 0)
_s4_assert `_ok_a4e' "A4e: figset export inherited gph in session exportformats"

figset export g_new using "`outdir'/exp_ovr", formats(png) dpi(180) replace
local _ok_a4f = (r(png_width) == round(6.8 * 180) & "$FIGSET_EXPORT_FORMATS" == "png pdf gph" & "$FIGSET_EXPORT_DPI" == "320")
_s4_assert `_ok_a4f' "A4f: single-call override in figset export does not overwrite session defaults"
capture confirm file "`outdir'/exp_ovr.pdf"
local _ok_a4g = (_rc != 0)
_s4_assert `_ok_a4g' "A4g: single-call formats(png) did not create pdf"

* A5. figset reset & figset clearcache
figset reset
local _ok = ("`r(mode)'" == "reset" & "$FIGSET_STYLE" == "default" & "$FIGSET_PALETTE" == "classic" & "$FIGSET_EXPORT_FORMATS" == "" & "$FIGSET_EXPORT_DPI" == "")
_s4_assert `_ok' "A5a: figset reset resets to built-in Stata scheme and factory globals"

figset clearcache
local _ok = ("`r(mode)'" == "clearcache" & r(n_cleared) >= 0)
_s4_assert `_ok' "A5b: figset clearcache executes cleanly"

* Restore pre-figset state before S4-B
figset set, style(wide) palette(cblind)
figset restore
local _ok = ("`c(scheme)'" == "`orig_scm'")
_s4_assert `_ok' "A5c: restore returns to original scheme `orig_scm'"

* =============================================================================
* S4-B: AP-18 Strict Rejection of Ambiguous Abbreviations & Cross-Phase Mixing
* =============================================================================
di as result _n "--- [S4-B] AP-18 Ambiguous Abbreviations & Cross-Phase Rejection ---"
figset set, style(wide) palette(classic) exportformats("png pdf") exportdpi(320)

foreach bad in s se p po pol e ex q r res rest c cl col ch chk bogus_sub {
    _s4_expect_err 198 `"figset `bad'"' "B1: reject abbreviated/unknown subcommand 'figset `bad''"
}

_s4_expect_err 198 `"figset set, polish"'                                          "B2a: reject polish in figset set"
_s4_expect_err 198 `"figset set, export("`outdir'/bad")"'                          "B2b: reject export() in figset set"
_s4_expect_err 198 `"figset set, query"'                                           "B2c: reject query in figset set"
_s4_expect_err 198 `"figset set, formats(png)"'                                    "B2d: reject formats() in figset set"
_s4_expect_err 101 `"figset set unexpected_pos"'                                   "B2e: reject positional arg in figset set"
_s4_expect_err 198 `"figset polish g_new, style(wide)"'                            "B2f: reject style() in figset polish"
_s4_expect_err 198 `"figset polish g_new, palette(cblind)"'                        "B2g: reject palette() in figset polish"
_s4_expect_err 198 `"figset polish g_new, export("`outdir'/bad")"'                 "B2h: reject export() in figset polish"
_s4_expect_err 198 `"figset polish g_new, polish"'                                 "B2i: reject redundant polish option in figset polish"
_s4_expect_err 198 `"figset polish g_new, name(g_old)"'                            "B2j: reject positional + name() conflict in figset polish"
_s4_expect_err 198 `"figset polish g_new g_old"'                                   "B2k: reject multiple graph names in figset polish"
_s4_expect_err 198 `"figset export g_new using "`outdir'/bad", polish"'            "B2l: reject polish in figset export"
_s4_expect_err 198 `"figset export g_new using "`outdir'/bad", style(wide)"'       "B2m: reject style() in figset export"
_s4_expect_err 198 `"figset export g_new using "`outdir'/bad", name(g_old)"'       "B2n: reject positional + name() conflict in figset export"
_s4_expect_err -1  `"figset export g_new, formats(png)"'                           "B2o: reject missing using in figset export"
_s4_expect_err 101 `"figset query, palette(cblind)"'                               "B2p: reject options in figset query"
_s4_expect_err 101 `"figset query extra"'                                          "B2q: reject positional arg in figset query"
_s4_expect_err 101 `"figset restore, style(wide)"'                                 "B2r: reject options in figset restore"
_s4_expect_err 101 `"figset reset, palette(classic)"'                              "B2s: reject options in figset reset"
_s4_expect_err 101 `"figset clearcache, query"'                                    "B2t: reject options in figset clearcache"
_s4_expect_err 198 `"figset check g_new, name(g_old)"'                             "B2u: reject positional + name() conflict in figset check"
_s4_expect_err 198 `"figset check g_new, printwidth(-10)"'                         "B2v: reject negative printwidth() in figset check"
_s4_expect_err 198 `"figset check g_new, minfontsize(0)"'                          "B2w: reject zero minfontsize() in figset check"
_s4_expect_err 198 `"figset check no_such_graph_xyz"'                              "B2x: reject nonexistent graph in figset check"

* =============================================================================
* S4-C: AP-19 Presets (journal, journal_cn, slides, print), Overrides & Zero Device-Font Write
* =============================================================================
di as result _n "--- [S4-C] AP-19 Presets & Override Precedence ---"

figset set, preset(journal)
local _ok = ("`r(preset)'" == "journal" & "$FIGSET_STYLE" == "default" & "$FIGSET_PALETTE" == "classic" & "$FIGSET_FONT" == "arial_times" & "$FIGSET_MATHIT" == "1" & "$FIGSET_EXPORT_FORMATS" == "png pdf" & "$FIGSET_EXPORT_DPI" == "450")
_s4_assert `_ok' "C1: preset(journal) expands cleanly"

figset set, preset(journal_cn)
local _ok = ("`r(preset)'" == "journal_cn" & "$FIGSET_STYLE" == "wide" & "$FIGSET_PALETTE" == "classic" & "$FIGSET_FONT" == "simsun_times" & "$FIGSET_CNFONT" == "SimSun" & "$FIGSET_ENFONT" == "Times New Roman" & "$FIGSET_FONTSCOPE" == "labels" & "$FIGSET_MATHIT" == "1" & "$FIGSET_EXPORT_FORMATS" == "png pdf gph" & "$FIGSET_EXPORT_DPI" == "320")
_s4_assert `_ok' "C2: preset(journal_cn) expands cleanly (incl. fontscope=labels)"

figset, preset(slides)
local _ok = ("`r(preset)'" == "slides" & "$FIGSET_STYLE" == "slides" & "$FIGSET_PALETTE" == "classic" & "$FIGSET_FONT" == "arial_times" & "$FIGSET_MATHIT" == "0" & "$FIGSET_EXPORT_FORMATS" == "png pdf" & "$FIGSET_EXPORT_DPI" == "300")
_s4_assert `_ok' "C3: legacy figset, preset(slides) expands cleanly"

figset set, preset(print)
local _ok = ("`r(preset)'" == "print" & "$FIGSET_STYLE" == "default" & "$FIGSET_PALETTE" == "mono" & "$FIGSET_BARSTYLE" == "ladder" & "$FIGSET_MARKSTYLE" == "clean" & "$FIGSET_FONT" == "default" & "$FIGSET_MIXED" == "0" & "$FIGSET_MATHIT" == "0" & "$FIGSET_EXPORT_FORMATS" == "png pdf" & "$FIGSET_EXPORT_DPI" == "450")
_s4_assert `_ok' "C4: preset(print) expands cleanly"

* Explicit options always override preset; partial enfont() override preserves preset's cnfont!
figset set, preset(journal_cn) palette(cblind) exportdpi(450) nomathitalic enfont("Georgia")
local _ok = ("$FIGSET_STYLE" == "wide" & "$FIGSET_PALETTE" == "cblind" & "$FIGSET_CNFONT" == "SimSun" & "$FIGSET_ENFONT" == "Georgia" & "$FIGSET_MIXED" == "1" & "$FIGSET_MATHIT" == "0" & "$FIGSET_EXPORT_FORMATS" == "png pdf gph" & "$FIGSET_EXPORT_DPI" == "450")
_s4_assert `_ok' "C5: explicit options override preset(journal_cn) cleanly (including partial enfont)"

* Invalid preset rejected with zero state leak
_s4_expect_err 198 `"figset set, preset(nature_fake)"' "C6: reject invalid preset(nature_fake) with rc=198 and zero leak"

* Verify ZERO persistent device font modification across all presets!
quietly graph set pdf
local cur_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local cur_svg_ff `"`r(fontface)'"'
local _ok_c7 = ("$FIGSET_DEVFONT_TOUCHED" == "" & `"`cur_pdf_ff'"' == `"`orig_pdf_ff'"' & `"`cur_svg_ff'"' == `"`orig_svg_ff'"')
_s4_assert `_ok_c7' "C7: all 4 presets leave PDF/SVG persistent device fonts completely untouched"

* =============================================================================
* S4-D: AP-19 Strictly Read-Only `figset check` Diagnostics
* =============================================================================
di as result _n "--- [S4-D] AP-19 Read-Only figset check Diagnostics ---"

* D1. Healthy 6.8 x 3.3 bilingual single graph (strict read-only audit + full OK status)
figset set, preset(journal_cn)
twoway (scatter price mpg if foreign == 0) (scatter price mpg if foreign == 1), ///
    title("单图出版核查基准" "1978 年样本") subtitle("(a) DID 与变量 x") ///
    xtitle("燃油效率 (mpg)") ytitle("价格 (USD)") ///
    legend(order(1 "国产车" 2 "进口车")) name(g_chk_ok, replace) nodraw
figset polish g_chk_ok, legendcols(2)
figset export g_chk_ok using "`outdir'/chk_ok", replace

* Snapshot every piece of session, graph, e(), and disk file state BEFORE check
local chk_pre_scm  "`c(scheme)'"
local chk_pre_st   "$FIGSET_STYLE"
local chk_pre_pal  "$FIGSET_PALETTE"
local chk_pre_ado  `"`c(adopath)'"'
local chk_pre_t1   `"`.g_chk_ok.title.text[1]'"'
local chk_pre_xs   = `.g_chk_ok.style.declared_xsize.val'
local chk_pre_ys   = `.g_chk_ok.style.declared_ysize.val'
local chk_pre_lc   = `.g_chk_ok.legend.style.cols.val'
mata: st_local("pre_sz_png", strofreal(_s4_fsize("`outdir'/chk_ok.png")))
mata: st_local("pre_sz_pdf", strofreal(_s4_fsize("`outdir'/chk_ok.pdf")))
mata: st_local("pre_sz_gph", strofreal(_s4_fsize("`outdir'/chk_ok.gph")))

figset check g_chk_ok using "`outdir'/chk_ok", printwidth(160) minfontsize(7)

local chk_stat     "`r(status)'"
local chk_nw       = r(n_warnings)
local chk_nu       = r(n_unchecked)
local chk_pw       = r(png_width_px)
local chk_ph       = r(png_height_px)
local chk_phys     = r(png_phys_dpi)
local chk_edpi     = r(png_effective_dpi)
local chk_pdfw     = r(pdf_width_in)
local chk_pdfh     = r(pdf_height_in)
local chk_smin     = r(scaled_min_font_pt)
local chk_nemb     = r(n_pdf_fonts_embedded)
local chk_emb      "`r(pdf_fonts_embedded)'"
local chk_unemb    "`r(pdf_fonts_unembedded)'"
local chk_gphed    = r(gph_editable)
local chk_gphty    "`r(gph_type)'"
local chk_np       = r(n_processed)

local _ok_d1a = ("`chk_stat'" == "ok" & `chk_nw' == 0 & `chk_nu' == 0 & `chk_np' == 0)
_s4_assert `_ok_d1a' "D1a: healthy 6.8x3.3 graph returns status=ok, 0 warnings, 0 unchecked, 0 edits"
local _ok_d1b = (`chk_pw' == 2176 & `chk_ph' == 1056 & abs(`chk_phys' - 96.012) < 0.05 & abs(`chk_edpi' - 320.0) < 0.5)
_s4_assert `_ok_d1b' "D1b: pure-Mata PNG readback exact (2176x1056, pHYs=96.012, effDPI=320)"
local _ok_d1c = (abs(`chk_pdfw' - 6.80) < 0.02 & abs(`chk_pdfh' - 3.30) < 0.02 & `chk_nemb' >= 1 & strpos("`chk_emb'", "SimSun") > 0 & strpos("`chk_unemb'", "Helvetica") > 0)
_s4_assert `_ok_d1c' "D1c: pure-Mata PDF readback exact (MediaBox 6.80x3.30, SimSun embedded, Helvetica Base-14 listed)"
local _ok_d1d = (`chk_smin' >= 7.0 & `chk_smin' < 8.5 & `chk_gphed' == 1 & "`chk_gphty'" == "LiveGPH")
_s4_assert `_ok_d1d' "D1d: PDF scaled min font (`=string(`chk_smin',"%5.2f")' pt >= 7) & LiveGPH verified"

* Verify ZERO mutation after figset check
mata: st_local("post_sz_png", strofreal(_s4_fsize("`outdir'/chk_ok.png")))
mata: st_local("post_sz_pdf", strofreal(_s4_fsize("`outdir'/chk_ok.pdf")))
mata: st_local("post_sz_gph", strofreal(_s4_fsize("`outdir'/chk_ok.gph")))
local _ok_d1e = ("`c(scheme)'" == "`chk_pre_scm'" & "$FIGSET_STYLE" == "`chk_pre_st'" & "$FIGSET_PALETTE" == "`chk_pre_pal'" & `"`c(adopath)'"' == `"`chk_pre_ado'"' & e(N) == `base_eN' & abs(e(r2) - `base_er2') < 1e-12)
_s4_assert `_ok_d1e' "D1e: figset check left scheme, globals, adopath, and e() 100% unchanged"
local chk_post_t1 `"`.g_chk_ok.title.text[1]'"'
local _ok_d1f = (strlen(`"`chk_pre_t1'"') > 10 & `"`chk_post_t1'"' == `"`chk_pre_t1'"' & `.g_chk_ok.style.declared_xsize.val' == `chk_pre_xs' & `.g_chk_ok.style.declared_ysize.val' == `chk_pre_ys' & `.g_chk_ok.legend.style.cols.val' == `chk_pre_lc')
_s4_assert `_ok_d1f' "D1f: figset check left in-memory graph object 100% unchanged"
local _ok_d1g = ("`pre_sz_png'" == "`post_sz_png'" & "`pre_sz_pdf'" == "`post_sz_pdf'" & "`pre_sz_gph'" == "`post_sz_gph'" & real("`pre_sz_png'") > 1000)
_s4_assert `_ok_d1g' "D1g: figset check left exported PNG/PDF/GPH files untouched"

* D2. T3 small-font combine warning (9.6x3.9 iscale(.83) -> ~5.12 pt < 7 pt) vs calibrated (7.2x3.2 iscale(1.05) -> >= 7 pt)
figset set, style(compact) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(300)
twoway (scatter price mpg if foreign == 0) (scatter price mpg if foreign == 1), ///
    title("(a) 面板甲") xtitle("里程 (mpg)") ytitle("价格") ///
    legend(order(1 "国产" 2 "进口")) name(g_sub1, replace) nodraw
figset polish g_sub1, legendcols(2)
twoway (scatter weight mpg if foreign == 0) (scatter weight mpg if foreign == 1), ///
    title("(b) 面板乙") xtitle("里程 (mpg)") ytitle("车重") ///
    legend(order(1 "国产" 2 "进口")) name(g_sub2, replace) nodraw
figset polish g_sub2, legendcols(2)

graph combine g_sub1 g_sub2, cols(2) xsize(9.6) ysize(3.9) iscale(.83) name(g_small_comb, replace)
figset export g_small_comb using "`outdir'/chk_small_comb", formats(png pdf gph) dpi(300) replace

figset check g_small_comb using "`outdir'/chk_small_comb", printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "warn" & strpos("`r(warning_items)'", "min_font_size") > 0 & r(scaled_min_font_pt) < 6.0 & r(scaled_min_font_pt) > 4.5 & r(n_unchecked) == 0)
_s4_assert `_ok' "D2a: 9.6x3.9 combine triggers min_font_size warning (`=string(r(scaled_min_font_pt),"%5.2f")' pt @ 160mm)"

graph combine g_sub1 g_sub2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) name(g_cal_comb, replace)
figset export g_cal_comb using "`outdir'/chk_cal_comb", formats(png pdf gph) dpi(320) replace

figset check g_cal_comb using "`outdir'/chk_cal_comb", printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "ok" & r(n_warnings) == 0 & r(scaled_min_font_pt) >= 7.0 & r(n_unchecked) == 0)
_s4_assert `_ok' "D2b: calibrated 7.2x3.2 combine passes min_font_size (`=string(r(scaled_min_font_pt),"%5.2f")' pt @ 160mm)"

* D3. AP-10 bar grayscale collision warning (old v2.3.0 colliding cblind vs fixed Candidate 6A vs diverging)
clear
input str8 grp double(s1 s2 s3)
"组一" 87.7  1.4 11.0
"组二" 23.1 59.6 17.3
"组三" 27.4 16.9 55.7
end

figset set, style(wide) palette(cblind) barstyle(categorical) font(simsun_times) exportformats("png pdf gph") exportdpi(320)

* Old v2.3.0 colliding bar 3 fill ("56 227 181"%86 -> gray ~182.5 vs v3.1.0 cblind bar 2 ~192.7 -> gap 10.24 < 15)
graph bar (asis) s1 s2 s3, over(grp) bar(3, fcolor("56 227 181"%86) lcolor("56 227 181")) ///
    title("旧版 cblind 灰度重合样本") legend(order(1 "组1" 2 "组2" 3 "组3")) name(g_bar_old, replace) nodraw
figset polish g_bar_old, legendcols(3)
figset export g_bar_old using "`outdir'/chk_bar_old", replace

figset check g_bar_old using "`outdir'/chk_bar_old", printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "warn" & strpos("`r(warning_items)'", "bar_grayscale_collision") > 0 & r(bar_gray_min_gap) < 15.0 & "`r(bar_gray_pair)'" == "bar2-bar3")
_s4_assert `_ok' "D3a: old v2.3.0 colliding cblind bar triggers bar_grayscale_collision (gap=`=string(r(bar_gray_min_gap),"%5.2f")', pair=`r(bar_gray_pair)')"

* Fixed Candidate 6A cblind bar (min gap ~24.79 >= 15)
graph bar (asis) s1 s2 s3, over(grp) ///
    title("候选 6A cblind 柱图") legend(order(1 "组1" 2 "组2" 3 "组3")) name(g_bar_6a, replace) nodraw
figset polish g_bar_6a, legendcols(3) fontscope(labels)
figset export g_bar_6a using "`outdir'/chk_bar_6a", replace

figset check g_bar_6a using "`outdir'/chk_bar_6a", printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "ok" & r(n_warnings) == 0 & r(bar_gray_min_gap) > 24.0 & r(n_unchecked) == 0)
_s4_assert `_ok' "D3b: fixed Candidate 6A cblind bar passes grayscale check (gap=`=string(r(bar_gray_min_gap),"%5.2f")')"

* Diverging barstyle (min gap ~28.65 >= 15)
figset set, style(wide) palette(classic) barstyle(diverging) font(simsun_times) exportformats("png pdf gph") exportdpi(320)
graph bar (asis) s1 s2 s3, over(grp) ///
    title("双向发散柱图") legend(order(1 "负向" 2 "中性" 3 "正向")) name(g_bar_div, replace) nodraw
figset polish g_bar_div, legendcols(3) fontscope(labels)
figset export g_bar_div using "`outdir'/chk_bar_div", replace

figset check g_bar_div using "`outdir'/chk_bar_div", printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "ok" & r(n_warnings) == 0 & r(bar_gray_min_gap) > 28.0 & r(n_unchecked) == 0)
_s4_assert `_ok' "D3c: barstyle(diverging) passes grayscale check (gap=`=string(r(bar_gray_min_gap),"%5.2f")')"

* D4. Low-DPI warning & Honest "unchecked" when files/capabilities missing (NEVER fake "ok")
figset export g_chk_ok using "`outdir'/chk_lowdpi", formats(png pdf gph) dpi(100) replace
figset check g_chk_ok using "`outdir'/chk_lowdpi", printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "warn" & strpos("`r(warning_items)'", "png_low_print_dpi") > 0 & r(png_print_dpi) < 250)
_s4_assert `_ok' "D4a: low-DPI PNG triggers png_low_print_dpi warning (`=string(r(png_print_dpi),"%5.1f")' DPI @ 160mm)"

* No using() -> unchecked (NEVER ok)
figset check g_chk_ok, printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "unchecked" & r(n_unchecked) >= 4 & strpos("`r(unchecked_items)'", "png_metadata") > 0 & strpos("`r(unchecked_items)'", "pdf_min_font_size") > 0)
_s4_assert `_ok' "D4b: figset check without using() returns status=unchecked (never fake ok)"

* Partial files (only PNG exists, no PDF/GPH) -> unchecked
figset export g_chk_ok using "`outdir'/chk_only_png", formats(png) dpi(320) replace
figset check g_chk_ok using "`outdir'/chk_only_png", printwidth(160) minfontsize(7)
local _ok = ("`r(status)'" == "unchecked" & r(png_width_px) == 2176 & strpos("`r(unchecked_items)'", "pdf_metadata") > 0 & strpos("`r(unchecked_items)'", "gph_editable") > 0)
_s4_assert `_ok' "D4c: partial files (PNG only) reads PNG and marks PDF/GPH unchecked"

* Simulate non-Windows / missing PDF stream parser -> honest unchecked on pdf_min_font_size, pure-Mata metadata intact
global FIGSET_TEST_NO_PDF_STREAM "1"
figset check g_chk_ok using "`outdir'/chk_ok", printwidth(160) minfontsize(7)
global FIGSET_TEST_NO_PDF_STREAM ""
local _ok = ("`r(status)'" == "unchecked" & r(n_unchecked) == 1 & "`r(unchecked_items)'" == "pdf_min_font_size" & r(png_width_px) == 2176 & abs(r(pdf_width_in) - 6.80) < 0.02 & r(n_pdf_fonts_embedded) >= 1 & r(gph_editable) == 1)
_s4_assert `_ok' "D4d: unavailable PDF stream reader returns unchecked for pdf_min_font_size while pure-Mata PNG/PDF/GPH metadata still works"

* Cleanup session cleanly
figset restore
graph drop _all

di as result _n "======================================================================"
di as result "STAGE 4 SUMMARY: PASS = $S4_PASS | FAIL = $S4_FAIL"
di as result "======================================================================"
if $S4_FAIL > 0 {
    di as error "STAGE 4 FAILED ($S4_FAIL assertion(s) failed)."
    exit 9
}
di as result "STAGE 4 ALL PASSED (0 failures)."
