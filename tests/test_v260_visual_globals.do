* =============================================================================
* test_v260_visual_globals.do — Isolated Verification Suite for v2.6.0
* Tests the 3 globalized visual capabilities:
*   (A) markstyle(contrast): alternating bright/dark enlarged 3D markers across
*       all 8 palettes, non-colliding _ap6_*k* scheme code, figset colors,
*       and cold LiveGPH `figset use` round-trip
*   (B) panelstrip: one-click cool-gray full-width subplot header strips on
*       single graphs, graph combine, grc1leg2, idempotency, skip, and fail-abort
*   (C) fixmarkers: one-click 3D jewel/contrast/clean restoration on flattened
*       scatters (incl. binscatter2 / binsreg), non-marker & msymbol(none) guards,
*       idempotency, skip, and fail-abort
*   (D) Option exclusivity & session hygiene
* =============================================================================
version 16.0
clear all
set more off
set graphics off

adopath ++ "D:/GitHub/stata-acadpub/f"
adopath ++ "D:/GitHub/stata-acadpub/s"

local outdir "D:/GitHub/stata-acadpub/tests/out/v26"
capture mkdir "D:/GitHub/stata-acadpub/tests/out"
capture mkdir "`outdir'"

global V26_PASS = 0
global V26_FAIL = 0

capture program drop _v26_assert
program define _v26_assert
    args cond msg
    if `cond' {
        global V26_PASS = $V26_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global V26_FAIL = $V26_FAIL + 1
        di as error  "  [FAIL] `msg'"
    }
end

* Pure Mata perceptual CIE L* helper (compositing RGB%opacity over white 255)
mata:
real scalar _v26_spec_lstar(string scalar spec)
{
    string scalar s, rgbpart, oppart
    real scalar p, opac, i, u, lin, Y
    string rowvector toks
    real rowvector rgb, comp
    s = strtrim(spec)
    p = strpos(s, "%")
    if (p > 0) {
        rgbpart = strtrim(substr(s, 1, p - 1))
        oppart  = strtrim(substr(s, p + 1, .))
        opac    = strtoreal(oppart) / 100.0
    }
    else {
        rgbpart = s
        opac    = 1.0
    }
    toks = tokens(rgbpart)
    if (cols(toks) < 3) return(.)
    rgb = strtoreal(toks[1..3])
    if (missing(rgb) > 0 | opac >= .) return(.)
    comp = opac :* rgb :+ (1.0 - opac) * 255.0
    // sRGB to relative luminance Y -> CIE L*
    Y = 0
    for (i = 1; i <= 3; i++) {
        u = comp[i] / 255.0
        lin = (u <= 0.04045 ? u / 12.92 : ((u + 0.055) / 1.055)^2.4)
        if (i == 1) Y = Y + 0.2126 * lin
        else if (i == 2) Y = Y + 0.7152 * lin
        else Y = Y + 0.0722 * lin
    }
    return(Y > 0.008856 ? 116.0 * (Y^(1/3)) - 16.0 : 903.3 * Y)
}
end

capture quietly figset restore
if substr("`c(scheme)'", 1, 3) == "_ap" {
    set scheme acadpub
}
local host_scheme "`c(scheme)'"
quietly graph set pdf
local host_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local host_svg_ff `"`r(fontface)'"'

di as text "{hline 72}"
di as result "v2.6.0 Global Visual Capabilities Verification Suite"
di as text "{hline 72}"

* =============================================================================
* Part A: markstyle(contrast) — Scheme Encoding, All-8-Palette ΔL*, LiveGPH
* =============================================================================
di as text _n "--- Part A: markstyle(contrast) ---"

figset set, style(default) palette(classic) markstyle(clean)
local scm_clean "`c(scheme)'"
figset set, style(default) palette(classic) markstyle(contrast)
local scm_contrast "`c(scheme)'"
_v26_assert `=("`scm_clean'" == "_ap6_dcocd_classic" & "`scm_contrast'" == "_ap6_dcokd_classic" & "`scm_clean'" != "`scm_contrast'")' ///
    "A1: markstyle(contrast) uses non-colliding code 'k' (`scm_contrast') vs clean 'c' (`scm_clean')"

figset, query
_v26_assert `=("`r(markstyle)'" == "contrast")' "A2: figset query reports markstyle=contrast"

* Invalid markstyle rejected cleanly with zero mutation
capture noisily figset set, markstyle(bogus_ms)
_v26_assert `=(_rc == 198 & "`c(scheme)'" == "`scm_contrast'")' "A3: invalid markstyle() returns rc=198 with zero state mutation"

* Read-only figset colors with markstyle(contrast) & default backward compatibility
figset colors, palette(classic)
local j_mf1 "`r(mfill1)'"
local j_mr1 "`r(mrim1)'"
_v26_assert `=("`j_mf1'" == "73 104 140%74" & "`j_mr1'" == "17 48 84%96" & "`r(markstyle)'" == "jewel")' ///
    "A4: figset colors, palette(classic) preserves jewel default (`j_mf1')"

figset colors, palette(classic) markstyle(contrast)
local k_mf1 "`r(mfill1)'"
local k_mr1 "`r(mrim1)'"
local k_mf2 "`r(mfill2)'"
local k_mr2 "`r(mrim2)'"
_v26_assert `=("`k_mf1'" == "136 190 236%64" & "`k_mr1'" == "64 122 178%90" & "`k_mf2'" == "162 52 38%82" & "`k_mr2'" == "106 28 18%96" & "`c(scheme)'" == "`scm_contrast'")' ///
    "A5: figset colors, markstyle(contrast) returns calibrated classic bright-sky & warm-terracotta specs"

* Quantitative CIE L* separation check across ALL 8 palettes (both fill dL* >= 35 AND area-weighted fill+rim dL*_vis >= 28)
local all_pal_ok = 1
local min_dl = 999
local min_dv = 999
foreach pal in classic cblind forest arctic sienna scarlet burgundy mono {
    quietly figset colors, palette(`pal') markstyle(contrast)
    local s1 "`r(mfill1)'"
    local r1 "`r(mrim1)'"
    local s2 "`r(mfill2)'"
    local r2 "`r(mrim2)'"
    local lf1 = .
    local lr1 = .
    local lf2 = .
    local lr2 = .
    mata: st_local("lf1", strofreal(_v26_spec_lstar(st_local("s1"))))
    mata: st_local("lr1", strofreal(_v26_spec_lstar(st_local("r1"))))
    mata: st_local("lf2", strofreal(_v26_spec_lstar(st_local("s2"))))
    mata: st_local("lr2", strofreal(_v26_spec_lstar(st_local("r2"))))
    local dl = abs(`lf1' - `lf2')
    local lv1 = 0.55 * `lf1' + 0.45 * `lr1'
    local lv2 = 0.55 * `lf2' + 0.45 * `lr2'
    local dv = abs(`lv1' - `lv2')
    di as text "  palette=`pal': fill1=[`s1'] (L*=" %4.1f `lf1' ") vs fill2=[`s2'] (L*=" %4.1f `lf2' ") -> dL*=" %4.1f `dl' " | dL*_vis=" %4.1f `dv'
    if `dl' < `min_dl' local min_dl = `dl'
    if `dv' < `min_dv' local min_dv = `dv'
    if `dl' < 35 | `dv' < 28 local all_pal_ok = 0
}
local min_dl_s : display %4.1f `min_dl'
local min_dv_s : display %4.1f `min_dv'
_v26_assert `=(`all_pal_ok' == 1)' "A6: ALL 8 palettes achieve strong fill dL* >= 35 (min=`=strtrim("`min_dl_s'")') & visual fill+rim dL*_vis >= 28 (min=`=strtrim("`min_dv_s'")')"

* Draw actual scatter + lfit under markstyle(contrast) and read back graph object
clear
set seed 202509
set obs 450
gen grp = 1 + mod(_n - 1, 3)
label define v26gl 1 "东部样本" 2 "中部样本" 3 "西部样本"
label values grp v26gl
gen x = rnormal()
gen z = rnormal()
gen y = 1.2*x + 0.5*z + (grp == 1)*0.8 - (grp == 3)*0.6 + rnormal(0, 1.0)
save "`outdir'/_v26_sim.dta", replace

figset set, style(compact) palette(classic) markstyle(contrast) font(simsun_times) mathitalic
twoway ///
    (scatter y x if grp==1) ///
    (scatter y x if grp==2) ///
    (lfit y x if grp==1, pstyle(p1line)) ///
    (lfit y x if grp==2, pstyle(p2line)), ///
    yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
    xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
    title("(a) 核心解释变量与结果（2015–2018）") ///
    xtitle("解释变量 x") ytitle("结果变量 y") ///
    legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
    name(g_con1, replace) nodraw

local c_fc1 "`.g_con1.plotregion1.plot1.style.marker.fillcolor.rgb'"
local c_lc1 "`.g_con1.plotregion1.plot1.style.marker.linestyle.color.rgb'"
local c_sz1 = `.g_con1.plotregion1.plot1.style.marker.size.val'
local c_fc2 "`.g_con1.plotregion1.plot2.style.marker.fillcolor.rgb'"
local c_lc2 "`.g_con1.plotregion1.plot2.style.marker.linestyle.color.rgb'"
local c_sz2 = `.g_con1.plotregion1.plot2.style.marker.size.val'
local c_ln1 "`.g_con1.plotregion1.plot3.style.line.color.rgb'"
local c_ln2 "`.g_con1.plotregion1.plot4.style.line.color.rgb'"
_v26_assert `=("`c_fc1'" == "136 190 236" & "`c_lc1'" == "64 122 178" & abs(`c_sz1' - 1.54) < 0.02 & "`c_fc2'" == "162 52 38" & "`c_lc2'" == "106 28 18" & abs(`c_sz2' - 1.50) < 0.02)' ///
    "A7: native scatter inherits exact contrast classic bright-sky (`c_fc1', sz=`c_sz1') & warm-terracotta (`c_fc2', sz=`c_sz2')"
_v26_assert `=("`c_ln1'" == "22 62 108" & "`c_ln2'" == "168 62 43")' ///
    "A8: markstyle(contrast) preserves palette line colors (`c_ln1' / `c_ln2')"

* Cold LiveGPH round-trip for _ap6_*k* scheme via figset use
figset export g_con1 using "`outdir'/v26_contrast_live", formats(gph) replace
figset clearcache
figset restore
local scm_before_use "`c(scheme)'"
figset use "`outdir'/v26_contrast_live.gph", name(g_con1_reopen) replace nodraw
local rc_use = _rc
local re_fc1 "`.g_con1_reopen.plotregion1.plot1.style.marker.fillcolor.rgb'"
_v26_assert `=(`rc_use' == 0 & "`c(scheme)'" == "`scm_before_use'" & "`re_fc1'" == "136 190 236")' ///
    "A9: cold figset use decodes _ap6_*k* contrast scheme without mutating c(scheme) (`re_fc1')"

* =============================================================================
* Part B: panelstrip — Single, Combined, grc1leg2, Idempotency, Skip & Failure
* =============================================================================
di as text _n "--- Part B: panelstrip ---"

use "`outdir'/_v26_sim.dta", clear
figset set, style(compact) palette(classic) markstyle(contrast) font(simsun_times) mathitalic
twoway ///
    (scatter y x if grp==1) ///
    (scatter y x if grp==2) ///
    (lfit y x if grp==1, pstyle(p1line)) ///
    (lfit y x if grp==2, pstyle(p2line)), ///
    yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
    xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
    title("(a) 核心解释变量与结果（2015–2018）") ///
    xtitle("解释变量 x") ytitle("结果变量 y") ///
    legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
    name(g_ps1, replace) nodraw
figset polish g_ps1, panelstrip
local ps1_tb "`.g_ps1.title.as_textbox.istrue'"
local ps1_db "`.g_ps1.title.style.drawbox.stylename'"
local ps1_fc "`.g_ps1.title.style.fillcolor.rgb'"
local ps1_lc "`.g_ps1.title.style.linestyle.color.rgb'"
local ps1_mt = `.g_ps1.title.style.margin.top'
local ps1_mb = `.g_ps1.title.style.margin.bottom'
local ps1_tx `"`.g_ps1.title.text[1]'"'
_v26_assert `=("`ps1_tb'" == "1" & "`ps1_db'" == "yes" & "`ps1_fc'" == "244 246 249" & "`ps1_lc'" == "222 228 236" & abs(`ps1_mt' - 1.2) < 0.05 & abs(`ps1_mb' - 1.2) < 0.05)' ///
    "B1: figset polish, panelstrip converts single subplot title to full-width centered gray strip"

* Idempotency on 2nd polish + panelstrip
figset polish g_ps1, panelstrip
local ps1_tx2 `"`.g_ps1.title.text[1]'"'
local ps1_fc2 "`.g_ps1.title.style.fillcolor.rgb'"
_v26_assert `=(`"`ps1_tx2'"' == `"`ps1_tx'"' & "`ps1_fc2'" == "244 246 249")' ///
    "B2: second figset polish, panelstrip is 100% idempotent"

* Build second panel WITHOUT panelstrip, combine, then apply panelstrip on combinegraph_g
twoway ///
    (scatter y z if grp==1) ///
    (scatter y z if grp==2) ///
    (lfit y z if grp==1, pstyle(p1line)) ///
    (lfit y z if grp==2, pstyle(p2line)), ///
    yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
    xlabel(-3(2)3, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
    title("(b) 控制变量与结果（2019–2023）") ///
    xtitle("控制变量 z") ytitle("") ///
    legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
    name(g_ps2, replace) nodraw
figset polish g_ps2
_v26_assert `=("`.g_ps2.title.style.drawbox.stylename'" == "no")' "B3: plain polish without panelstrip keeps normal title borderless"

graph combine g_ps1 g_ps2, cols(2) xsize(7.4) ysize(3.85) imargin(small) ///
    title("合图总标题保持白底无框（graph combine）") name(g_ps_comb, replace) nodraw
figset polish g_ps_comb, panelstrip
local cb_g2_tb "`.g_ps_comb.plotregion1.graph2.title.as_textbox.istrue'"
local cb_g2_db "`.g_ps_comb.plotregion1.graph2.title.style.drawbox.stylename'"
local cb_g2_fc "`.g_ps_comb.plotregion1.graph2.title.style.fillcolor.rgb'"
local cb_out_db "`.g_ps_comb.title.style.drawbox.stylename'"
_v26_assert `=("`cb_g2_tb'" == "1" & "`cb_g2_db'" == "yes" & "`cb_g2_fc'" == "244 246 249" & "`cb_out_db'" == "no")' ///
    "B4: panelstrip on combinegraph_g styles subplot titles while leaving outer title borderless"
figset export g_ps_comb using "`outdir'/v26_combine_contrast_panelstrip", formats(png) dpi(240) replace

* Conditional grc1leg2 end-to-end showcase (ZERO manual RGBs, ZERO manual box bexpand!)
capture which grc1leg2
if _rc == 0 {
    grc1leg2 g_ps1 g_ps2, cols(2) legendfrom(g_ps1) position(6) xsize(7.4) ysize(3.85) ///
        imargin(small) title("一键对比散点与通栏标题条（markstyle(contrast) + panelstrip）") ///
        name(g_v26_grc, replace)
    figset polish g_v26_grc, panelstrip legendcols(4)
    local grc_g2_db "`.g_v26_grc.plotregion1.graph2.title.style.drawbox.stylename'"
    local grc_out_db "`.g_v26_grc.title.style.drawbox.stylename'"
    _v26_assert `=("`grc_g2_db'" == "yes" & "`grc_out_db'" == "no")' ///
        "B5: grc1leg2 + markstyle(contrast) + panelstrip works cleanly with zero manual RGB/box opts"
    figset export g_v26_grc using "`outdir'/v26_contrast_grc1leg2", formats(png) dpi(280) replace
}

* Skip on empty-title graph
twoway (scatter y x if grp==1), name(g_notit, replace) nodraw
figset polish g_notit, panelstrip
_v26_assert `=(r(n_failed) == 0 & strpos("`r(skipped_objs)'", "title.panelstrip") > 0)' ///
    "B6: panelstrip cleanly skips graph with no drawn title"

* Fault injection stops export and exits 198
capture erase "`outdir'/v26_ps_fail.png"
global FIGSET_TEST_FAIL_OP "panelstrip"
capture noisily figset, panelstrip name(g_ps1) export("`outdir'/v26_ps_fail") formats(png) replace
local rc_psf = _rc
global FIGSET_TEST_FAIL_OP ""
capture confirm file "`outdir'/v26_ps_fail.png"
_v26_assert `=(`rc_psf' == 198 & _rc != 0)' "B7: panelstrip failure returns rc=198 and aborts export"

* =============================================================================
* Part C: fixmarkers — Flattened Scatters, Guards, binscatter2 & binsreg
* =============================================================================
di as text _n "--- Part C: fixmarkers ---"

use "`outdir'/_v26_sim.dta", clear
gen double ybar_lo = 0 in 1/5
gen double ybar_hi = 0.5 in 1/5
gen double xbar    = _n - 3 in 1/5
gen str4   txtlbl  = "T" in 1/3

figset set, style(wide) palette(classic) markstyle(jewel) font(simsun_times) mathitalic
twoway ///
    (scatter y x if grp==1, msymbol(O) mcolor(navy) msize(small)) ///
    (scatter y x if grp==2, msymbol(T) mcolor(maroon) msize(small)) ///
    (lfit y x if grp==1, lcolor("100 100 100") lpattern(dash)) ///
    (rbar ybar_lo ybar_hi xbar in 1/5, barwidth(0.3) fcolor("200 200 200")) ///
    (scatter y x in 1/3, msymbol(none) mlabel(txtlbl) mlabcolor(black)), ///
    title("混合图层 fixmarkers 安全守卫测试") name(g_fm_mix, replace) nodraw

* Verify plot1 & plot2 are initially flattened (fill == rim)
local pre_fc1 "`.g_fm_mix.plotregion1.plot1.style.marker.fillcolor.rgb'"
local pre_lc1 "`.g_fm_mix.plotregion1.plot1.style.marker.linestyle.color.rgb'"
local pre_ln3 "`.g_fm_mix.plotregion1.plot3.style.line.color.rgb'"
local pre_sym5 "`.g_fm_mix.plotregion1.plot5.style.marker.symbol.stylename'"
local pre_fc5 "`.g_fm_mix.plotregion1.plot5.style.marker.fillcolor.rgb'"

figset polish g_fm_mix, fixmarkers
local fm_p1_fc "`.g_fm_mix.plotregion1.plot1.style.marker.fillcolor.rgb'"
local fm_p1_lc "`.g_fm_mix.plotregion1.plot1.style.marker.linestyle.color.rgb'"
local fm_p1_sy "`.g_fm_mix.plotregion1.plot1.style.marker.symbol.stylename'"
local fm_p1_sz = `.g_fm_mix.plotregion1.plot1.style.marker.size.val'
local fm_p2_fc "`.g_fm_mix.plotregion1.plot2.style.marker.fillcolor.rgb'"
local fm_p2_lc "`.g_fm_mix.plotregion1.plot2.style.marker.linestyle.color.rgb'"
local fm_p2_sy "`.g_fm_mix.plotregion1.plot2.style.marker.symbol.stylename'"
local fm_ln3   "`.g_fm_mix.plotregion1.plot3.style.line.color.rgb'"
local fm_sym5  "`.g_fm_mix.plotregion1.plot5.style.marker.symbol.stylename'"
local fm_fc5   "`.g_fm_mix.plotregion1.plot5.style.marker.fillcolor.rgb'"
local fm_pobjs `"`r(processed_objs)'"'

_v26_assert `=("`pre_fc1'" == "`pre_lc1'" & "`fm_p1_fc'" == "73 104 140" & "`fm_p1_lc'" == "17 48 84" & "`fm_p2_fc'" == "187 104 90" & "`fm_p2_lc'" == "131 48 34")' ///
    "C1: fixmarkers restores 3D classic jewel fill/rim on flattened scatter layers"
_v26_assert `=("`fm_p1_sy'" == "circle" & "`fm_p2_sy'" == "triangle" & `fm_p1_sz' >= 1.60)' ///
    "C2: fixmarkers preserves original marker symbols (O/T) and lifts tiny sizes (`fm_p1_sz')"
_v26_assert `=("`fm_ln3'" == "`pre_ln3'" & "`fm_sym5'" == "none" & "`fm_fc5'" == "`pre_fc5'" & strpos("`fm_pobjs'", "plot3") == 0 & strpos("`fm_pobjs'", "plot4") == 0 & strpos("`fm_pobjs'", "plot5") == 0)' ///
    "C3: fixmarkers strictly skips lfit line (plot3), rbar (plot4), and msymbol(none) label layer (plot5)"

* Idempotency on 2nd fixmarkers
figset polish g_fm_mix, fixmarkers
_v26_assert `=("`.g_fm_mix.plotregion1.plot1.style.marker.fillcolor.rgb'" == "73 104 140" & abs(`.g_fm_mix.plotregion1.plot1.style.marker.size.val' - `fm_p1_sz') < 0.01)' ///
    "C4: second fixmarkers call is 100% idempotent (zero bleaching)"

* Upgrading existing graph to markstyle(contrast) via fixmarkers
figset set, palette(classic) markstyle(contrast)
figset polish g_fm_mix, fixmarkers
_v26_assert `=("`.g_fm_mix.plotregion1.plot1.style.marker.fillcolor.rgb'" == "136 190 236" & "`.g_fm_mix.plotregion1.plot2.style.marker.fillcolor.rgb'" == "162 52 38")' ///
    "C5: fixmarkers respects active markstyle(contrast) on existing graph"

* Clean skip on pure line-only graph
twoway (lfit y x if grp==1) (lfit y x if grp==2), name(g_lineonly, replace) nodraw
figset polish g_lineonly, fixmarkers
_v26_assert `=(r(n_failed) == 0 & strpos("`r(skipped_objs)'", "fixmarkers") > 0)' ///
    "C6: fixmarkers cleanly skips line-only graph with zero errors"

* Fault injection stops export
capture erase "`outdir'/v26_fm_fail.png"
global FIGSET_TEST_FAIL_OP "fixmarkers"
capture noisily figset, fixmarkers name(g_fm_mix) export("`outdir'/v26_fm_fail") formats(png) replace
local rc_fmf = _rc
global FIGSET_TEST_FAIL_OP ""
capture confirm file "`outdir'/v26_fm_fail.png"
_v26_assert `=(`rc_fmf' == 198 & _rc != 0)' "C7: fixmarkers failure returns rc=198 and aborts export"

* Conditional real binscatter2 one-liner test (ZERO manual gr_edit!)
capture which binscatter2
if _rc == 0 {
    use "`outdir'/_v26_sim.dta", clear
    figset set, style(wide) palette(classic) markstyle(jewel) font(simsun_times) mathitalic
    figset colors, palette(classic)
    local c1 "`r(c1)'"
    local c2 "`r(c2)'"
    local c3 "`r(c3)'"
    binscatter2 y x, by(grp) colors("`c1'" "`c2'" "`c3'") msymbols(O T S) ///
        xlabel(-2(1)2, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-2(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        legend(order(1 "东部样本" 2 "中部样本" 3 "西部样本") rows(1)) ///
        title("binscatter2 一键恢复立体宝石标记（fixmarkers）") ///
        xtitle("解释变量 x") ytitle("结果变量 y") ///
        xsize(6.8) ysize(3.7) name(g_v26_bs2, replace)
    local bs2_pre_eq = ("`.g_v26_bs2.plotregion1.plot1.style.marker.fillcolor.rgb'" == "`.g_v26_bs2.plotregion1.plot1.style.marker.linestyle.color.rgb'")
    figset polish g_v26_bs2, fixmarkers
    local bs2_fc1 "`.g_v26_bs2.plotregion1.plot1.style.marker.fillcolor.rgb'"
    local bs2_lc1 "`.g_v26_bs2.plotregion1.plot1.style.marker.linestyle.color.rgb'"
    local bs2_fc3 "`.g_v26_bs2.plotregion1.plot3.style.marker.fillcolor.rgb'"
    local bs2_lc3 "`.g_v26_bs2.plotregion1.plot3.style.marker.linestyle.color.rgb'"
    local bs2_lp4 "`.g_v26_bs2.plotregion1.plot4.style.line.pattern.snm'"
    local bs2_lp5 "`.g_v26_bs2.plotregion1.plot5.style.line.pattern.snm'"
    local bs2_lp6 "`.g_v26_bs2.plotregion1.plot6.style.line.pattern.snm'"
    _v26_assert `=(`bs2_pre_eq' == 1 & "`bs2_fc1'" == "73 104 140" & "`bs2_lc1'" == "17 48 84" & "`bs2_fc3'" == "98 148 190" & "`bs2_lc3'" == "42 92 134")' ///
        "C8: binscatter2 + figset polish, fixmarkers restores 3D classic jewel depth with zero manual gr_edit"
    _v26_assert `=("`bs2_lp4'" != "`bs2_lp5'" & "`bs2_lp5'" != "`bs2_lp6'" & "`bs2_lp4'" != "`bs2_lp6'")' ///
        "C9: binscatter2 fitted linepatterns intact after fixmarkers (`bs2_lp4' / `bs2_lp5' / `bs2_lp6')"
    figset export g_v26_bs2 using "`outdir'/v26_binscatter2_fixmarkers", formats(png) dpi(280) replace
}

* Conditional real binsreg one-liner test
capture which binsreg
if _rc == 0 {
    use "`outdir'/_v26_sim.dta", clear
    figset set, style(wide) palette(cblind) markstyle(jewel) font(simsun_times) mathitalic
    figset colors, palette(cblind)
    local c1 "`r(c1)'"
    local c2 "`r(c2)'"
    local c3 "`r(c3)'"
    binsreg y x, by(grp) nbins(12) bycolors(`""`c1'""' `""`c2'""' `""`c3'""') ///
        legend(order(1 "东部样本" 2 "中部样本" 3 "西部样本") rows(1)) ///
        title("binsreg 一键恢复立体宝石标记（cblind + fixmarkers）") ///
        xtitle("解释变量 x") ytitle("结果变量 y") name(g_v26_br, replace)
    figset polish g_v26_br, fixmarkers
    local br_fc1 "`.g_v26_br.plotregion1.plot1.style.marker.fillcolor.rgb'"
    local br_lc1 "`.g_v26_br.plotregion1.plot1.style.marker.linestyle.color.rgb'"
    local br_l1  `"`.g_v26_br.legend.plotregion1.label[1].text[1]'"'
    _v26_assert `=("`br_fc1'" != "`br_lc1'" & "`br_fc1'" != "" & strpos(`"`br_l1'"', "grp=") == 0)' ///
        "C10: binsreg + fixmarkers restores 3D jewel fill (`br_fc1') & rim (`br_lc1') and omits grp= prefix"
    figset export g_v26_br using "`outdir'/v26_binsreg_fixmarkers", formats(png) dpi(280) replace
}

* =============================================================================
* Part D: Option Exclusivity & Session Hygiene
* =============================================================================
di as text _n "--- Part D: Option Exclusivity & Session Hygiene ---"

capture noisily figset, query panelstrip
_v26_assert `=(_rc == 198)' "D1: query + panelstrip rejected with rc=198"

capture noisily figset, reset fixmarkers
_v26_assert `=(_rc == 198)' "D2: reset + fixmarkers rejected with rc=198"

capture erase "`outdir'/_v26_sim.dta"
capture erase "`outdir'/v26_contrast_live.gph"

figset restore
graph drop _all
quietly graph set pdf
local end_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local end_svg_ff `"`r(fontface)'"'
_v26_assert `=("`c(scheme)'" == "`host_scheme'" & `"`end_pdf_ff'"' == `"`host_pdf_ff'"' & `"`end_svg_ff'"' == `"`host_svg_ff'"')' ///
    "D3: host scheme & PDF/SVG device fonts completely untouched"

di as text "{hline 72}"
di as result "v2.6.0 Verification Summary: PASS=$V26_PASS  FAIL=$V26_FAIL"
di as text "{hline 72}"
local nf = $V26_FAIL
global V26_PASS ""
global V26_FAIL ""
if `nf' > 0 {
    di as error "v2.6.0 VERIFICATION SUITE FAILED (`nf' failures)."
    exit 9
}
di as result "v2.6.0 VERIFICATION SUITE ALL PASSED."
