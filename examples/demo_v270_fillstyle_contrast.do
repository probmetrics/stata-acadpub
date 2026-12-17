*! demo_v270_fillstyle_contrast.do
* Self-contained v2.7.0 showcase for fillstyle(contrast) & preset(contrast):
*   (1) Grouped boxplots (graph box) across 4 palettes using one-line
*       `figset set, preset(contrast) palette(...)` — ZERO manual box RGBs!
*   (2) Solid-outline overlaid density areas (twoway area) + gentle-contrast
*       overlaid histograms (`figset colors, fillstyle(contrast)`), both with
*       Windows `bwcheck` B&W grayscale print proofs.
* Pure Stata 16.0+ & Mata; zero third-party packages required.

version 16.0
clear all
set more off
set seed 20261218

local _orig_scm "`c(scheme)'"
local _added_local = 0
capture confirm file "f/figset.ado"
if _rc == 0 {
    adopath ++ "f"
    adopath ++ "s"
    local _added_local = 1
}

capture mkdir "demo_out"

* Deterministic synthetic data (grouped micro outcomes + bimodal distributions)
set obs 1200
gen grp = 1 + mod(_n - 1, 2)
label define v27_grp 1 "处理组" 2 "对照组"
label values grp v27_grp

gen reg = 1 + mod(floor((_n - 1) / 2), 3)
label define v27_reg 1 "东部" 2 "中部" 3 "西部"
label values reg v27_reg

gen y_box = 46 + 11*(grp == 2) + 4.5*(reg == 1) - 3.0*(reg == 3) + rnormal(0, 8.2)
replace y_box = y_box + 26 if mod(_n, 47) == 0
replace y_box = y_box - 22 if mod(_n, 59) == 0

gen score = cond(grp == 1, rnormal(52, 9.5), rnormal(63, 10.5))

* Precompute smooth kernel densities for overlaid area plots
kdensity score if grp == 1, generate(kx1 kd1) n(160) nograph
kdensity score if grp == 2, generate(kx2 kd2) n(160) nograph

* =============================================================================
* 1. 4-Palette Grouped Boxplot Showcase — preset(contrast) + panelstrip
* =============================================================================
local bpals "classic burgundy forest mono"
local btits `""(a) classic（浅蓝 × 暖陶深盒）" "(b) burgundy（深酒红 × 浅银灰）" "(c) forest（深松绿 × 浅暖铜）" "(d) mono（深黑曜 × 浅银灰）""'
forvalues i = 1/4 {
    local pal : word `i' of `bpals'
    local tit : word `i' of `btits'
    figset set, preset(contrast) style(compact) palette(`pal') font(simsun_times)
    graph box y_box, over(grp) over(reg) asyvars ///
        box(1, lwidth(0.34)) box(2, lwidth(0.34)) ///
        ylabel(20(20)100, grid glcolor("239 242 246") glwidth(0.16)) ///
        ytitle("家庭净收入指数") title("`tit'") ///
        legend(order(1 "处理组" 2 "对照组") rows(1)) ///
        name(v27_bx`i', replace) nodraw
    figset polish v27_bx`i', legendcols(2)
}

graph combine v27_bx1 v27_bx2 v27_bx3 v27_bx4, cols(2) ///
    xsize(9.4) ysize(6.5) iscale(0.56) imargin(small) ///
    title("v2.7.0 分组盒箱图明暗对比（preset(contrast) + panelstrip，零手动调色）") ///
    name(v27_box_4pal, replace)
figset polish v27_box_4pal, panelstrip
figset export v27_box_4pal using "demo_out/v270_box_contrast_4palettes", formats(png pdf) dpi(280) bwcheck replace

* =============================================================================
* 2. Solid-Outline Overlaid Density Areas + Gentle Overlaid Histograms
* =============================================================================
* (a) classic overlaid density area (zero manual colors — pure scheme!)
figset set, preset(contrast) style(compact) palette(classic) font(simsun_times)
twoway ///
    (area kd1 kx1, sort) ///
    (area kd2 kx2, sort), ///
    xlabel(20(20)100, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(0(0.01)0.045, format(%4.2f) grid glcolor("239 242 246") glwidth(0.16)) ///
    xtitle("综合得分") ytitle("核密度") ///
    title("(a) classic 重叠核密度（全实线轮廓）") ///
    legend(order(1 "处理组" 2 "对照组") rows(1)) ///
    name(v27_ar1, replace) nodraw
figset polish v27_ar1, legendcols(2)

* (b) arctic overlaid density area (zero manual colors — pure scheme!)
figset set, preset(contrast) style(compact) palette(arctic) font(simsun_times)
twoway ///
    (area kd1 kx1, sort) ///
    (area kd2 kx2, sort), ///
    xlabel(20(20)100, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(0(0.01)0.045, format(%4.2f) grid glcolor("239 242 246") glwidth(0.16)) ///
    xtitle("综合得分") ytitle("核密度") ///
    title("(b) arctic 重叠核密度（全实线轮廓）") ///
    legend(order(1 "处理组" 2 "对照组") rows(1)) ///
    name(v27_ar2, replace) nodraw
figset polish v27_ar2, legendcols(2)

* (c) forest gentle overlaid histogram (via figset colors, fillstyle(contrast))
figset set, preset(contrast) style(compact) palette(forest) font(simsun_times)
quietly figset colors, palette(forest) fillstyle(contrast)
local f_h1 "`r(hist1)'"
local f_l1 "`r(histline1)'"
local f_h2 "`r(hist2)'"
local f_l2 "`r(histline2)'"
twoway ///
    (histogram score if grp == 1, density width(4) start(18) fcolor("`f_h1'") lcolor("`f_l1'") lwidth(0.24)) ///
    (histogram score if grp == 2, density width(4) start(18) fcolor("`f_h2'") lcolor("`f_l2'") lwidth(0.24)), ///
    xlabel(20(20)100, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(0(0.01)0.045, format(%4.2f) grid glcolor("239 242 246") glwidth(0.16)) ///
    xtitle("综合得分") ytitle("频率密度") ///
    title("(c) forest 柔对比叠加直方图") ///
    legend(order(1 "处理组" 2 "对照组") rows(1)) ///
    name(v27_hs1, replace) nodraw
figset polish v27_hs1, legendcols(2)

* (d) burgundy gentle overlaid histogram (via figset colors, fillstyle(contrast))
figset set, preset(contrast) style(compact) palette(burgundy) font(simsun_times)
quietly figset colors, palette(burgundy) fillstyle(contrast)
local b_h1 "`r(hist1)'"
local b_l1 "`r(histline1)'"
local b_h2 "`r(hist2)'"
local b_l2 "`r(histline2)'"
twoway ///
    (histogram score if grp == 1, density width(4) start(18) fcolor("`b_h1'") lcolor("`b_l1'") lwidth(0.24)) ///
    (histogram score if grp == 2, density width(4) start(18) fcolor("`b_h2'") lcolor("`b_l2'") lwidth(0.24)), ///
    xlabel(20(20)100, grid glcolor("239 242 246") glwidth(0.16)) ///
    ylabel(0(0.01)0.045, format(%4.2f) grid glcolor("239 242 246") glwidth(0.16)) ///
    xtitle("综合得分") ytitle("频率密度") ///
    title("(d) burgundy 柔对比叠加直方图") ///
    legend(order(1 "处理组" 2 "对照组") rows(1)) ///
    name(v27_hs2, replace) nodraw
figset polish v27_hs2, legendcols(2)

graph combine v27_ar1 v27_ar2 v27_hs1 v27_hs2, cols(2) ///
    xsize(9.4) ysize(6.5) iscale(0.56) imargin(small) ///
    title("v2.7.0 重叠密度面积图与柔对比叠加直方图（fillstyle(contrast)）") ///
    name(v27_area_hist, replace)
figset polish v27_area_hist, panelstrip
figset export v27_area_hist using "demo_out/v270_area_hist_contrast", formats(png pdf) dpi(280) bwcheck replace

* Clean restore
capture quietly figset restore
if "`c(scheme)'" != "`_orig_scm'" {
    capture set scheme `_orig_scm'
}
if `_added_local' {
    capture quietly adopath - "f"
    capture quietly adopath - "s"
}
di as result "demo_v270_fillstyle_contrast finished -> demo_out/v270_box_contrast_4palettes & v270_area_hist_contrast"
