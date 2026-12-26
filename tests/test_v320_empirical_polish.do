* =============================================================================
* test_v320_empirical_polish.do — Isolated Verification Suite for v3.2.0
*
* Covers all v3.2.0 empirical polish upgrades:
*   A. Unified same-color fine CI/CI2 whiskers (rcap pstyle(ci) & pstyle(ci2))
*      across static acadfig + all 8 dynamic palettes + compact/slides styles,
*      bypassing Stata base linestyle-ci2.style bug while keeping rarea opt-in.
*   B. Tall multi-row graph combine outer title/subtitle/note/caption calibration
*      (idempotency, custom size() preservation, 1x2 non-interference, PDF >=7pt).
*   C. preset(journal_cn) default fontscope(labels) + override precedence + 0 CJK split.
*   D. barbase flush-zero baseline (single + combine + failure rollback),
*      figset check r(bar_base_gap), and calibrated axis_title_gap.
*   E. figset colors semantic neutrals (shade, refline, baseline, ink, muted_text)
*      and ready macros (hist_baropt, ci_capopt, ci2_capopt).
*
* Run from repository root: do tests/test_v320_empirical_polish.do
* =============================================================================
version 16.0
clear all
set more off

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "test_v320 error: run from repository root containing f/figset.ado"
    exit 601
}

* Isolate from any prior acadfig_cache_* entry lingering on adopath
local _adop `"`c(adopath)'"'
local _adop : subinstr local _adop ";" " ", all
foreach _ap of local _adop {
    if strpos(lower(`"`_ap'"'), "acadfig_cache_") > 0 {
        capture quietly adopath - `"`_ap'"'
    }
}
adopath ++ "f"
adopath ++ "s"
discard

local outdir "tests/out/v320"
capture mkdir "tests/out"
capture mkdir "`outdir'"
capture mkdir "`outdir'/cache"
global FIGSET_CACHE_ROOT "`outdir'/cache"
global FIGSET_CACHE_ADOPATH ""
quietly figset clearcache

local _pass = 0
local _fail = 0
local _fmsgs ""

capture program drop _v32_assert
program define _v32_assert
    args cond msg
    if `cond' {
        global V32_PASS = $V32_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global V32_FAIL = $V32_FAIL + 1
        global V32_FMSGS `"$V32_FMSGS | `msg'"'
        di as error  "  [FAIL] `msg'"
    }
end
global V32_PASS 0
global V32_FAIL 0
global V32_FMSGS ""

mata:
real scalar _v32_scheme_has(string scalar fn, string scalar needle)
{
    real scalar fh, found
    string scalar line, norm_l, norm_n
    found = 0
    norm_n = stritrim(strtrim(needle))
    fh = _fopen(fn, "r")
    if (fh < 0) return(0)
    while ((line = fget(fh)) != J(0, 0, "")) {
        norm_l = stritrim(strtrim(line))
        if (norm_l == norm_n) {
            found = 1
            break
        }
    }
    fclose(fh)
    return(found)
}

real scalar _v32_check_ci_pal(string scalar fn, string scalar c1, string scalar c2)
{
    return(_v32_scheme_has(fn, `"color p1otherline ""' + c1 + `"%72""') & ///
           _v32_scheme_has(fn, `"color p2otherline ""' + c2 + `"%72""') & ///
           _v32_scheme_has(fn, "linepattern p1other solid") & ///
           _v32_scheme_has(fn, "linepattern p2other solid") & ///
           _v32_scheme_has(fn, "linewidth ci_area none"))
}
end

di as text _n "{hline 74}"
di as result "test_v320_empirical_polish.do — v3.2.0 Verification Suite"
di as text "{hline 74}"

* =============================================================================
* PART A: Unified Same-Color Fine CI / CI2 Whiskers (Stata linestyle-ci2 Fix)
* =============================================================================
di as text _n "--- Part A: Unified Same-Color Fine CI / CI2 Whiskers ---"

set scheme acadfig
clear
input int x double(y1 lo1 hi1 y2 lo2 hi2)
1 2.0 1.4 2.6 1.2 0.7 1.7
2 3.1 2.4 3.8 2.1 1.5 2.7
3 2.7 2.0 3.4 2.8 2.2 3.4
4 3.6 2.9 4.3 2.4 1.8 3.0
end

* A1. Static acadfig: unshaded rcap-only under pstyle(p1) and pstyle(p2) (rendered via area.linestyle = p#other!)
twoway ///
    (rcap lo1 hi1 x, pstyle(p1)) ///
    (connected y1 x, pstyle(p1)) ///
    (rcap lo2 hi2 x, pstyle(p2)) ///
    (connected y2 x, pstyle(p2)), ///
    title("Unshaded p1 & p2 Whiskers") name(g_ci_stat, replace) nodraw

local c1_rgb  "`.g_ci_stat.plotregion1.plot1.style.area.linestyle.color.rgb'"
local c1_op   "`.g_ci_stat.plotregion1.plot1.style.area.linestyle.color.opacity'"
local c1_lw   = `.g_ci_stat.plotregion1.plot1.style.area.linestyle.width.val'
local c1_pat  "`.g_ci_stat.plotregion1.plot1.style.area.linestyle.pattern.snm'"
local c2_rgb  "`.g_ci_stat.plotregion1.plot3.style.area.linestyle.color.rgb'"
local c2_op   "`.g_ci_stat.plotregion1.plot3.style.area.linestyle.color.opacity'"
local c2_lw   = `.g_ci_stat.plotregion1.plot3.style.area.linestyle.width.val'
local c2_pat  "`.g_ci_stat.plotregion1.plot3.style.area.linestyle.pattern.snm'"

_v32_assert `=("`c1_rgb'" == "30 88 116" & "`c1_op'" == "72" & abs(`c1_lw' - 0.22) < 1e-6 & "`c1_pat'" == "solid")' ///
    "A1a: static acadfig rcap pstyle(p1) draws visible Petrol 30 88 116%72, lw=0.22, solid (p1other)"
_v32_assert `=("`c2_rgb'" == "176 82 54" & "`c2_op'" == "72" & abs(`c2_lw' - 0.22) < 1e-6 & "`c2_pat'" == "solid")' ///
    "A1b: static acadfig rcap pstyle(p2) draws visible Terracotta 176 82 54%72, lw=0.22, solid (p2other)"

* A2. Dynamic forest/compact & burgundy/slides whisker scaling on p1..p3
figset set, style(compact) palette(forest)
twoway (rcap lo1 hi1 x, pstyle(p1)) (rcap lo2 hi2 x, pstyle(p2)), name(g_ci_fc, replace) nodraw
local fc1_rgb "`.g_ci_fc.plotregion1.plot1.style.area.linestyle.color.rgb'"
local fc1_lw  = `.g_ci_fc.plotregion1.plot1.style.area.linestyle.width.val'
local fc1_pat "`.g_ci_fc.plotregion1.plot1.style.area.linestyle.pattern.snm'"
local fc2_rgb "`.g_ci_fc.plotregion1.plot2.style.area.linestyle.color.rgb'"
local fc2_pat "`.g_ci_fc.plotregion1.plot2.style.area.linestyle.pattern.snm'"
_v32_assert `=("`fc1_rgb'" == "16 106 62" & abs(`fc1_lw' - 0.20) < 1e-6 & "`fc1_pat'" == "solid" & "`fc2_rgb'" == "174 96 20" & "`fc2_pat'" == "solid")' ///
    "A2a: dynamic forest/compact rcap p1 & p2 match palette c1/c2%72, lw=0.20, solid"

figset set, style(slides) palette(burgundy)
twoway (rcap lo1 hi1 x, pstyle(p1)) (rcap lo2 hi2 x, pstyle(p2)), name(g_ci_bs, replace) nodraw
local bs1_lw  = `.g_ci_bs.plotregion1.plot1.style.area.linestyle.width.val'
local bs2_rgb "`.g_ci_bs.plotregion1.plot2.style.area.linestyle.color.rgb'"
quietly figset colors, palette(burgundy)
local bg_c2 "`r(c2)'"
_v32_assert `=(abs(`bs1_lw' - 0.28) < 1e-6 & "`bs2_rgb'" == "`bg_c2'")' ///
    "A2b: dynamic burgundy/slides rcap p1 & p2 scale to lw=0.28 matching burgundy c2"

* A3. All 8 palettes emit matching p1otherline/p2otherline & borderless ci_area tokens
local all8_ok = 1
foreach pal in classic cblind forest arctic sienna scarlet burgundy mono {
    quietly figset colors, palette(`pal')
    local pc1 "`r(c1)'"
    local pc2 "`r(c2)'"
    quietly figset set, style(wide) palette(`pal')
    quietly findfile "scheme-`c(scheme)'.scheme"
    local sf `"`r(fn)'"'
    local tok_ok = 0
    mata: st_local("tok_ok", strofreal(_v32_check_ci_pal(st_local("sf"), st_local("pc1"), st_local("pc2"))))
    if `tok_ok' != 1 local all8_ok = 0
}
_v32_assert `=(`all8_ok' == 1)' "A3: all 8 palettes emit p1other/p2other solid %72 whiskers + borderless ci_area"

* A4. Opt-in rarea shading stays borderless %20 when requested, and absent when omitted
figset set, style(default) palette(classic)
twoway (rarea lo1 hi1 x, sort pstyle(ci)) (rarea lo2 hi2 x, sort pstyle(ci2)), name(g_ci_area, replace) nodraw
local a1_op "`.g_ci_area.plotregion1.plot1.style.area.shadestyle.color.opacity'"
local a1_lw "`.g_ci_area.plotregion1.plot1.style.area.linestyle.width.snm'"
local a2_op "`.g_ci_area.plotregion1.plot2.style.area.shadestyle.color.opacity'"
local a2_lw "`.g_ci_area.plotregion1.plot2.style.area.linestyle.width.snm'"
_v32_assert `=("`a1_op'" == "20" & "`a1_lw'" == "none" & "`a2_op'" == "20" & "`a2_lw'" == "none")' ///
    "A4: opt-in rarea pstyle(ci)/pstyle(ci2) preserves borderless %20 gossamer shading"

* =============================================================================
* PART B: Tall Multi-Row Combine Outer Text Calibration & Idempotency
* =============================================================================
di as text _n "--- Part B: Combine Outer Title/Note Calibration ---"

figset set, style(compact) palette(classic) font(simsun_times) mathitalic
twoway (rcap lo1 hi1 x, pstyle(p1)) (connected y1 x, pstyle(p1)), ///
    title("(a) 面板一") xtitle("分组") ytitle("去均值") legend(off) name(g_sub1, replace) nodraw
figset polish g_sub1
twoway (rcap lo2 hi2 x, pstyle(p2)) (connected y2 x, pstyle(p2)), ///
    title("(b) 面板二") xtitle("分组") ytitle("去均值") legend(off) name(g_sub2, replace) nodraw
figset polish g_sub2

* B1. 2x2 tall combine (8.4 x 6.2, min_dim=6.2 > 4.2) calibrates outer title & note
graph combine g_sub1 g_sub2 g_sub1 g_sub2, cols(2) xsize(8.4) ysize(6.2) iscale(0.68) ///
    title("四面板合图总标题") subtitle("副标题层次检验") ///
    note("注：样本期 2014–2023 年；误差线为 95% 置信区间。") name(g_comb22, replace)
local pre_t = `.g_comb22.title.style.size.val'
local pre_n = `.g_comb22.note.style.size.val'
figset polish g_comb22
local p1_t = `.g_comb22.title.style.size.val'
local p1_s = `.g_comb22.subtitle.style.size.val'
local p1_n = `.g_comb22.note.style.size.val'
local pobjs `"`r(processed_objs)'"'

* 2nd polish must be bit-exact idempotent
figset polish g_comb22
local p2_t = `.g_comb22.title.style.size.val'
local p2_s = `.g_comb22.subtitle.style.size.val'
local p2_n = `.g_comb22.note.style.size.val'

_v32_assert `=(abs(`pre_t' - 4.00) < 0.02 & abs(`pre_n' - 3.19) < 0.02 & abs(`p1_t' - 2.91) < 0.02 & abs(`p1_s' - 2.58) < 0.02 & abs(`p1_n' - 2.20) < 0.02 & `p1_t' > `p1_s' & `p1_s' > `p1_n')' ///
    "B1a: 2x2 combine (compact 8.4x6.2) calibrates outer title(4.00->2.91) > subtitle(2.58) > note(3.19->2.20)"
_v32_assert `=(abs(`p2_t' - `p1_t') < 1e-6 & abs(`p2_s' - `p1_s') < 1e-6 & abs(`p2_n' - `p1_n') < 1e-6 & strpos(`"`pobjs'"', "combine_outer_title") > 0 & strpos(`"`pobjs'"', "combine_outer_note") > 0)' ///
    "B1b: 2nd polish on 2x2 combine is 100% idempotent (zero double-shrinking)"

* B2. Exported 2x2 PDF passes figset check @ 160mm (>= 7.0pt scaled body text)
figset export g_comb22 using "`outdir'/v32_comb22", formats(png pdf gph) dpi(320) replace
figset check g_comb22 using "`outdir'/v32_comb22", printwidth(160) minfontsize(7)
local c22_sc = r(scaled_min_font_pt)
local c22_nw = r(n_warnings)
_v32_assert `=(`c22_sc' >= 7.0 & `c22_nw' == 0)' ///
    "B2: calibrated 2x2 combine PDF passes figset check @ 160mm (`c22_sc' pt >= 7.0pt, 0 warnings)"

* B3. Explicit custom note(..., size(vsmall)) is respected (NOT overwritten)
graph combine g_sub1 g_sub2 g_sub1 g_sub2, cols(2) xsize(8.4) ysize(6.2) iscale(0.68) ///
    title("总标题") note("自定义小字注释", size(1.50)) name(g_comb_cust, replace)
figset polish g_comb_cust
local cust_n = `.g_comb_cust.note.style.size.val'
local cust_t = `.g_comb_cust.title.style.size.val'
_v32_assert `=(abs(`cust_n' - 1.50) < 0.02 & abs(`cust_t' - 2.91) < 0.02)' ///
    "B3: explicit custom note size(1.50) preserved while default title calibrated to 2.91"

* B4. 1x2 combine (8.4 x 3.7, min_dim=3.7 <= 4.2) untouched
graph combine g_sub1 g_sub2, cols(2) xsize(8.4) ysize(3.7) iscale(0.92) ///
    title("双图并排总标题") note("注：双图注释。") name(g_comb12, replace)
figset polish g_comb12
local c12_t = `.g_comb12.title.style.size.val'
local c12_n = `.g_comb12.note.style.size.val'
_v32_assert `=(abs(`c12_t' - 4.00) < 0.02 & abs(`c12_n' - 3.19) < 0.02)' ///
    "B4: 1x2 combine (compact 8.4x3.7, min_dim<=4.2) leaves outer title(4.00) & note(3.19) untouched"

* =============================================================================
* PART C: preset(journal_cn) Default fontscope(labels) & Precedence
* =============================================================================
di as text _n "--- Part C: preset(journal_cn) Default fontscope(labels) ---"

figset set, preset(journal_cn)
local fs_jcn "$FIGSET_FONTSCOPE"
local r_fs   "`r(fontscope)'"
_v32_assert `=("`fs_jcn'" == "labels" & "`r_fs'" == "labels")' ///
    "C1: preset(journal_cn) defaults to fontscope(labels) in both global and r(fontscope)"

twoway (bar y1 x, pstyle(p1)), ///
    xlabel(1 "上海" 2 "北京" 3 "江苏" 4 "浙江", noticks) ///
    title("中文分类柱图默认混排测试") ytitle("数值") name(g_jcn_bar, replace) nodraw
* Bare figset polish (NO explicit fontscope(labels)!) must still convert Chinese ticks
figset polish g_jcn_bar, barbase
local tk1 `"`.g_jcn_bar.xaxis1.major.ticks[1][2]'"'
figset export g_jcn_bar using "`outdir'/v32_jcn_bar", formats(png pdf) replace
figset check g_jcn_bar using "`outdir'/v32_jcn_bar", printwidth(160) minfontsize(7)
_v32_assert `=(strpos(`"`tk1'"', "{fontface SimSun:上海}") > 0 & r(pdf_cjk_split) == 0 & r(bar_base_gap) == 0)' ///
    "C2: bare figset polish under preset(journal_cn) auto-polishes CN x-ticks (0 CJK split, barbase=0)"

* Explicit override wins, and switching to preset(journal) resets fontscope to titles
figset set, preset(journal_cn) fontscope(titles)
local fs_ovr "$FIGSET_FONTSCOPE"
figset set, preset(journal_cn)
figset set, preset(journal)
local fs_jrn "$FIGSET_FONTSCOPE"
_v32_assert `=("`fs_ovr'" == "titles" & "`fs_jrn'" == "titles")' ///
    "C3: explicit fontscope(titles) overrides journal_cn; preset(journal) resets to titles"

* =============================================================================
* PART D: barbase Option, figset check bar_base_gap & axis_title_gap
* =============================================================================
di as text _n "--- Part D: barbase, bar_base_gap & axis_title_gap ---"

figset set, style(default) palette(classic)
twoway (bar y1 x, pstyle(p1)), title("Hovering Bar") name(g_bb_one, replace) nodraw
figset check g_bb_one
local gap_pre = r(bar_base_gap)
local top_pre = real("`.g_bb_one.plotregion1.style.margin.top'")

figset polish g_bb_one, barbase
local bm_p1   = real("`.g_bb_one.plotregion1.style.margin.bottom'")
local top_p1  = real("`.g_bb_one.plotregion1.style.margin.top'")
figset polish g_bb_one, barbase
local bm_p2   = real("`.g_bb_one.plotregion1.style.margin.bottom'")
figset check g_bb_one
local gap_post = r(bar_base_gap)

_v32_assert `=(`gap_pre' == 1 & `gap_post' == 0 & `bm_p1' == 0 & `bm_p2' == 0 & abs(`top_p1' - `top_pre') < 1e-6)' ///
    "D1: barbase zeroes bottom margin (gap 1->0), stays idempotent, preserves top margin (`top_pre')"

* D2. barbase on combinegraph_g zeroes ONLY bar subplot and skips line subplot
twoway (bar y1 x, pstyle(p1)), title("(a) Bar Panel") name(g_cb_bar, replace) nodraw
twoway (line y1 x, pstyle(p1)), title("(b) Line Panel") name(g_cb_ln, replace) nodraw
graph combine g_cb_bar g_cb_ln, cols(2) name(g_cb_mix, replace)
figset polish g_cb_mix, barbase
local cb_bm1 = real("`.g_cb_mix.plotregion1.graph1.plotregion1.style.margin.bottom'")
local cb_bm2 = real("`.g_cb_mix.plotregion1.graph2.plotregion1.style.margin.bottom'")
_v32_assert `=(`cb_bm1' == 0 & `cb_bm2' > 0.5)' ///
    "D2: barbase on combine zeroes bar subplot bottom margin (`cb_bm1') while skipping line subplot (`cb_bm2')"

* D3. barbase failure injection returns rc=198 and aborts export
global FIGSET_TEST_FAIL_OP "barbase"
capture erase "`outdir'/v32_bb_fail.png"
capture figset, polish barbase name(g_bb_one) export("`outdir'/v32_bb_fail") formats(png) replace
local bb_frc = _rc
global FIGSET_TEST_FAIL_OP ""
capture confirm file "`outdir'/v32_bb_fail.png"
local bb_nofile = (_rc != 0)
_v32_assert `=(`bb_frc' == 198 & `bb_nofile' == 1)' ///
    "D3: barbase failure returns rc=198 and aborts export (no file written)"

* D4. Calibrated axis_title_gap across static + dynamic styles
quietly findfile "scheme-acadfig.scheme"
local sf_stat `"`r(fn)'"'
figset set, style(compact) palette(classic)
quietly findfile "scheme-`c(scheme)'.scheme"
local sf_cmp `"`r(fn)'"'
figset set, style(slides) palette(classic)
quietly findfile "scheme-`c(scheme)'.scheme"
local sf_sld `"`r(fn)'"'
local gap_ok = 0
mata:
ok = _v32_scheme_has(st_local("sf_stat"), "gsize axis_title_gap 1.80") & ///
     _v32_scheme_has(st_local("sf_cmp"),  "gsize axis_title_gap 1.70") & ///
     _v32_scheme_has(st_local("sf_sld"),  "gsize axis_title_gap 1.90")
st_local("gap_ok", strofreal(ok))
end
_v32_assert `=(`gap_ok' == 1)' "D4: calibrated axis_title_gap verified (default=1.80, compact=1.70, slides=1.90)"

* =============================================================================
* PART E: figset colors Semantic Neutrals & Ready-to-Use Macros
* =============================================================================
di as text _n "--- Part E: figset colors Semantic Neutrals & Ready Macros ---"

figset set, style(default) palette(classic)
local scm_before "`c(scheme)'"
local col_ok = 1
foreach pal in classic cblind forest arctic sienna scarlet burgundy mono {
    quietly figset colors, palette(`pal')
    if `"`r(shade)'"' != "226 232 240%42" | `"`r(refline)'"' != "148 163 184" ///
        | `"`r(baseline)'"' != "75 85 99" | `"`r(ink)'"' != "17 24 39" ///
        | `"`r(muted_text)'"' != "51 65 85" ///
        | strpos(`"`r(hist_baropt)'"', "lwidth(0.10)") == 0 ///
        | strpos(`"`r(ci_capopt)'"', "lwidth(0.22)") == 0 ///
        | strpos(`"`r(ci2_capopt)'"', "lwidth(0.22)") == 0 {
        local col_ok = 0
    }
}
_v32_assert `=(`col_ok' == 1 & "`c(scheme)'" == "`scm_before'")' ///
    "E1: all 8 palettes return complete semantic neutrals + hist_baropt/ci_capopt/ci2_capopt (read-only)"

* E2. Functional draw test using r(hist_baropt), r(shade), r(refline) + barbase
quietly figset colors, palette(classic)
local hopt `"`r(hist_baropt)'"'
local shd  `"`r(shade)'"'
local rln  `"`r(refline)'"'
gen double s_lo = 0   if x >= 2 & x <= 3
gen double s_hi = 4.2 if x >= 2 & x <= 3
twoway ///
    (rarea s_lo s_hi x, sort fcolor("`shd'") lwidth(none)) ///
    (bar y1 x, barwidth(0.55) `hopt'), ///
    yline(2.5, lcolor("`rln'") lpattern(dash) lwidth(0.20)) ///
    title("Ready-Macro Bunching Test") name(g_hmacro, replace) nodraw
figset polish g_hmacro, barbase
figset check g_hmacro
_v32_assert `=(r(bar_base_gap) == 0)' ///
    "E2: twoway bar using r(hist_baropt) + r(shade) + r(refline) + barbase renders cleanly (gap=0)"

* Cleanup
graph drop _all
figset restore
global FIGSET_CACHE_ROOT ""

di as text _n "{hline 74}"
di as result "test_v320_empirical_polish SUMMARY: PASS = $V32_PASS | FAIL = $V32_FAIL"
di as text "{hline 74}"
if $V32_FAIL > 0 {
    di as error `"FAILED: $V32_FMSGS"'
    exit 9
}
di as result "=== TEST_V320_EMPIRICAL_POLISH PASS ==="
