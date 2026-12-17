*! demo_v260_visual_globals.do
* Self-contained v2.6.0 showcase for the 3 globalized visual capabilities:
*   (1) markstyle(contrast): alternating bright-vs-dark enlarged 3D markers
*       across all 8 palettes (zero manual RGBs!)
*   (2) panelstrip: one-click cool-gray full-width subplot header strips on
*       single subplots or combined figures (graph combine / grc1leg2)
*   (3) fixmarkers: one-click 3D jewel/contrast marker restoration on flattened
*       scatters (binscatter2, binsreg, rdplot, or custom mcolor() plots)
* Pure Stata 16.0+ & Mata; core showcase requires zero third-party packages.

version 16.0
clear all
set more off
set seed 202509

local _orig_scm "`c(scheme)'"
local _added_local = 0
capture confirm file "f/figset.ado"
if _rc == 0 {
    adopath ++ "f"
    adopath ++ "s"
    local _added_local = 1
}

capture mkdir "demo_out"

* Deterministic synthetic data
set obs 450
gen grp = 1 + mod(_n - 1, 3)
label define v26_gl 1 "东部样本" 2 "中部样本" 3 "西部样本"
label values grp v26_gl
gen x = rnormal()
gen z = rnormal()
gen y = 1.2*x + 0.5*z + (grp == 1)*0.8 - (grp == 3)*0.6 + rnormal(0, 1.0)
tempfile sim
save "`sim'", replace

* =============================================================================
* 1. Zero-Dependency 4-Palette Showcase of markstyle(contrast) + panelstrip
* =============================================================================
local pnames "classic cblind forest mono"
local ptits  `""(a) classic（亮天蓝 × 暖陶红）" "(b) cblind（深钴蓝 × 亮朱橘）" "(c) forest（深松绿 × 亮浅铜）" "(d) mono（深黑曜 × 亮银灰）""'
local plab1  `""东部样本" "东部样本" "东部样本" "东部样本""'
local plab2  `""中部样本" "中部样本" "中部样本" "中部样本""'
forvalues i = 1/4 {
    local pal : word `i' of `pnames'
    local tit : word `i' of `ptits'
    figset set, style(compact) palette(`pal') markstyle(contrast) spines(open) font(simsun_times) mathitalic
    twoway ///
        (scatter y x if grp==1) ///
        (scatter y x if grp==2) ///
        (lfit y x if grp==1, pstyle(p1line)) ///
        (lfit y x if grp==2, pstyle(p2line)), ///
        yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
        xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        title("`tit'") xtitle("解释变量 x") ytitle("结果变量 y") ///
        legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
        name(v26_cp`i', replace) nodraw
    figset polish v26_cp`i', legendcols(4)
}

graph combine v26_cp1 v26_cp2 v26_cp3 v26_cp4, cols(2) ///
    xsize(9.4) ysize(6.5) iscale(0.56) imargin(small) ///
    title("v2.6.0 强明暗对比标记与一键子图灰条（markstyle(contrast) + panelstrip）") ///
    name(v26_contrast_4pal, replace)
figset polish v26_contrast_4pal, panelstrip
figset export v26_contrast_4pal using "demo_out/v260_contrast_4palettes", formats(png pdf) dpi(280) replace

local p2names "arctic sienna scarlet burgundy"
local p2tits  `""(e) arctic（亮冰青 × 深峡湾灰蓝）" "(f) sienna（焦赭棕 × 亮石灰岩）" "(g) scarlet（朱漆红 × 亮钢蓝）" "(h) burgundy（酒红 × 亮雾银灰）""'
forvalues i = 1/4 {
    local pal : word `i' of `p2names'
    local tit : word `i' of `p2tits'
    figset set, style(compact) palette(`pal') markstyle(contrast) spines(open) font(simsun_times) mathitalic
    twoway ///
        (scatter y x if grp==1) ///
        (scatter y x if grp==2) ///
        (lfit y x if grp==1, pstyle(p1line)) ///
        (lfit y x if grp==2, pstyle(p2line)), ///
        yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
        xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        title("`tit'") xtitle("解释变量 x") ytitle("结果变量 y") ///
        legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
        name(v26_c2_`i', replace) nodraw
    figset polish v26_c2_`i', legendcols(4)
}

graph combine v26_c2_1 v26_c2_2 v26_c2_3 v26_c2_4, cols(2) ///
    xsize(9.4) ysize(6.5) iscale(0.56) imargin(small) ///
    title("v2.6.0 其余四套调色板同色系明暗对比（arctic / sienna / scarlet / burgundy）") ///
    name(v26_contrast_other4, replace)
figset polish v26_contrast_other4, panelstrip
figset export v26_contrast_other4 using "demo_out/v260_contrast_other4", formats(png pdf) dpi(280) replace

* =============================================================================
* 2. Zero-Dependency Before/After Demo of fixmarkers on Flattened Scatters
* =============================================================================
figset set, style(compact) palette(classic) markstyle(jewel) spines(open) font(simsun_times) mathitalic
twoway ///
    (scatter y x if grp==1, msymbol(O) mcolor("22 62 108") msize(small)) ///
    (scatter y x if grp==2, msymbol(T) mcolor("168 62 43") msize(small)) ///
    (lfit y x if grp==1, pstyle(p1line)) ///
    (lfit y x if grp==2, pstyle(p2line)), ///
    xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
    title("(a) 外部包扁平单色点（修复前）") xtitle("解释变量 x") ytitle("结果变量 y") ///
    legend(order(1 "东部样本" 2 "中部样本") rows(1)) ///
    name(v26_fm_pre, replace) nodraw
figset polish v26_fm_pre, panelstrip

twoway ///
    (scatter y x if grp==1, msymbol(O) mcolor("22 62 108") msize(small)) ///
    (scatter y x if grp==2, msymbol(T) mcolor("168 62 43") msize(small)) ///
    (lfit y x if grp==1, pstyle(p1line)) ///
    (lfit y x if grp==2, pstyle(p2line)), ///
    xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
    title("(b) 一行 fixmarkers 恢复立体标记（修复后）") xtitle("解释变量 x") ytitle("") ///
    legend(order(1 "东部样本" 2 "中部样本") rows(1)) ///
    name(v26_fm_post, replace) nodraw
figset polish v26_fm_post, panelstrip fixmarkers

graph combine v26_fm_pre v26_fm_post, cols(2) ///
    xsize(7.4) ysize(3.85) imargin(small) ///
    title("v2.6.0 一键修复扁平散点标记（figset polish, fixmarkers）") ///
    name(v26_fm_compare, replace)
figset polish v26_fm_compare
figset export v26_fm_compare using "demo_out/v260_fixmarkers_compare", formats(png pdf) dpi(280) replace

* =============================================================================
* 3. Optional Community Interop One-Liners (skipped cleanly if not installed)
* =============================================================================
capture which grc1leg2
if _rc == 0 {
    use "`sim'", clear
    figset set, style(compact) palette(classic) markstyle(contrast) spines(open) font(simsun_times) mathitalic
    twoway ///
        (scatter y x if grp==1) (scatter y x if grp==2) ///
        (lfit y x if grp==1, pstyle(p1line)) (lfit y x if grp==2, pstyle(p2line)), ///
        yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
        xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        title("(a) 核心解释变量与结果（2015–2018）") xtitle("解释变量 x") ytitle("结果变量 y") ///
        legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
        name(v26_gr1, replace) nodraw
    figset polish v26_gr1

    twoway ///
        (scatter y z if grp==1) (scatter y z if grp==2) ///
        (lfit y z if grp==1, pstyle(p1line)) (lfit y z if grp==2, pstyle(p2line)), ///
        yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
        xlabel(-3(2)3, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        title("(b) 控制变量与结果（2019–2023）") xtitle("控制变量 z") ytitle("") ///
        legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
        name(v26_gr2, replace) nodraw
    figset polish v26_gr2

    grc1leg2 v26_gr1 v26_gr2, cols(2) legendfrom(v26_gr1) position(6) xsize(7.4) ysize(3.85) ///
        imargin(small) title("双面板共享图例散点拟合（markstyle(contrast) + panelstrip）") ///
        name(v26_grc, replace)
    figset polish v26_grc, panelstrip legendcols(4)
    figset export v26_grc using "demo_out/v260_grc1leg2_oneliner", formats(png pdf) dpi(300) replace
}

capture which binscatter2
if _rc == 0 {
    use "`sim'", clear
    figset set, style(wide) palette(classic) markstyle(jewel) spines(open) font(simsun_times) mathitalic
    figset colors, palette(classic)
    local c1 "`r(c1)'"
    local c2 "`r(c2)'"
    local c3 "`r(c3)'"
    binscatter2 y x, by(grp) colors("`c1'" "`c2'" "`c3'") msymbols(O T S) ///
        xlabel(-2(1)2, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-2(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        legend(order(1 "东部样本" 2 "中部样本" 3 "西部样本") rows(1)) ///
        title("分组分箱散点拟合（binscatter2 + fixmarkers 一键立体化）") ///
        xtitle("解释变量 x") ytitle("结果变量 y") xsize(6.8) ysize(3.7) ///
        name(v26_bs2, replace)
    figset polish v26_bs2, fixmarkers
    figset export v26_bs2 using "demo_out/v260_binscatter2_oneliner", formats(png pdf) dpi(300) replace
}

capture which binsreg
if _rc == 0 {
    use "`sim'", clear
    figset set, style(wide) palette(cblind) markstyle(jewel) spines(open) font(simsun_times) mathitalic
    figset colors, palette(cblind)
    local c1 "`r(c1)'"
    local c2 "`r(c2)'"
    local c3 "`r(c3)'"
    binsreg y x, by(grp) nbins(12) bycolors(`""`c1'""' `""`c2'""' `""`c3'""') ///
        legend(order(1 "东部样本" 2 "中部样本" 3 "西部样本") rows(1)) ///
        title("非参分箱散点图（binsreg + fixmarkers 一键立体化）") ///
        xtitle("解释变量 x") ytitle("结果变量 y") xsize(6.8) ysize(3.7) ///
        name(v26_br, replace)
    figset polish v26_br, fixmarkers
    figset export v26_br using "demo_out/v260_binsreg_oneliner", formats(png pdf) dpi(300) replace
}

graph drop _all
capture quietly figset restore
if "`_orig_scm'" != "" & "`c(scheme)'" != "`_orig_scm'" {
    capture set scheme `_orig_scm'
}
if `_added_local' == 1 {
    capture quietly adopath - "f"
    capture quietly adopath - "s"
}
di as result "=== DEMO_V260_VISUAL_GLOBALS_OK ==="
