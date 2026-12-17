*! demo_v250_features.do
* Self-contained v2.5.0 visual & workflow showcase for scheme-acadpub + figset
* Pure Stata 16.0+ & Mata; zero third-party dependencies; zero private data.
* Demonstrates:
*   (1) AP-32: Refined 2D contour & slim clegend colorbar + mixed-font ztitle,
*              plus zero-dependency native 5x5 quantile heatmap recipe
*   (2) AP-33: Upgraded native graph box (series rims, refined fences, airy
*              translucent outliers) + non-equidistant twoway boxplot pstyle()
*   (3) AP-34 / AP-24 / AP-25: Crisp >= 7pt default labels, hybrid inner/outer
*              stacked-bar annotation, en-dash range, and fontscope(labels)
*   (4) AP-23 / AP-28: Cross-session LiveGPH (`figset use`) + upgraded `figset check`
*
* Optional argument: do examples/demo_v250_features.do [preview_png_path]

args preview_png
version 16.0
clear all
set more off
set seed 20261217

local _orig_scm "`c(scheme)'"
local _added_local = 0
capture confirm file "f/figset.ado"
if _rc == 0 {
    adopath ++ "f"
    adopath ++ "s"
    local _added_local = 1
}

capture mkdir "demo_out"

* =============================================================================
* Panel (a): AP-32 — 2D Contour Surface with Slim Colorbar & Mixed-Font ztitle
* =============================================================================
clear
set obs 441
gen int ix = floor((_n - 1) / 21)
gen int iy = mod(_n - 1, 21)
gen double x = 1 + 4 * ix / 20
gen double y = 1 + 4 * iy / 20
gen double z = 1.60 + 0.95 * exp(-((x - 1.3)^2 + (y - 1.4)^2) / 3.2) + ///
               0.28 * exp(-((x - 4.4)^2 + (y - 4.2)^2) / 2.8)

figset set, style(default) palette(classic) spines(box) font(simsun_times) mathitalic
twoway contour z y x, ccuts(1.6(0.2)2.6) ///
    xlabel(1(1)5) ylabel(1(1)5) zlabel(1.6(0.2)2.6, format(%3.1f)) ///
    xtitle("财政缺口分位指数 G") ytitle("抚养负担分位指数 A") ///
    ztitle("均衡指标中位数（APW）") ///
    title("(a) 二维等高面与纤细色条") ///
    name(v25_p1_contour, replace)
figset polish v25_p1_contour

* Bonus standalone recipe: zero-dependency native 5x5 continuous-gradient heatmap + colorbar
clear
set obs 25
gen int gx = mod(_n - 1, 5) + 1
gen int ay = floor((_n - 1) / 5) + 1
gen double val = 1.60 + 0.96 * exp(-((gx - 1)^2 + (ay - 1)^2) / 3.8) + 0.04 * mod(gx*3 + ay, 3)
gen int nobs = 32 + 16 * (gx == 1 & ay == 1) + 9 * mod(gx*2 + ay*3, 5)
gen double ylo = ay - 0.50
gen double yhi = ay + 0.50
gen str16 lbl_v = string(val, "%4.2f")
gen str16 lbl_n = "n=" + string(nobs)
gen double yt1 = ay + 0.13
gen double yt2 = ay - 0.15

capture mata: mata drop _demo_hm_rgb() _demo_hm_luma()
mata:
string scalar _demo_hm_rgb(real scalar t)
{
    real matrix stops
    real rowvector pos, rgb
    real scalar k, frac
    pos = (0.00, 0.16, 0.34, 0.52, 0.70, 0.86, 1.00)
    stops = J(7, 3, 0)
    stops[1, .] = (245, 249, 232)
    stops[2, .] = (204, 235, 197)
    stops[3, .] = (142, 210, 192)
    stops[4, .] = ( 78, 178, 196)
    stops[5, .] = ( 42, 136, 182)
    stops[6, .] = ( 26,  86, 146)
    stops[7, .] = ( 14,  44,  92)
    if (t <= 0) rgb = stops[1, .]
    else if (t >= 1) rgb = stops[7, .]
    else {
        k = sum(pos :<= t)
        if (k < 1) k = 1
        if (k >= 7) k = 6
        frac = (t - pos[k]) / (pos[k + 1] - pos[k])
        rgb = round(stops[k, .] + frac :* (stops[k + 1, .] - stops[k, .]))
    }
    return(strofreal(rgb[1]) + " " + strofreal(rgb[2]) + " " + strofreal(rgb[3]))
}
real scalar _demo_hm_luma(string scalar rgbstr)
{
    real rowvector v
    v = strtoreal(tokens(rgbstr))
    return(0.299 * v[1] + 0.587 * v[2] + 0.114 * v[3])
}
vals = st_data(., "val")
vmin = 1.60; vmax = 2.60
cmds = ""
dk = J(rows(vals), 1, 0)
for (i = 1; i <= rows(vals); i++) {
    t = ((vals[i] - vmin) / (vmax - vmin))^0.80
    col = _demo_hm_rgb(t)
    if (_demo_hm_luma(col) < 122) dk[i] = 1
    cmds = cmds + `"(rbar ylo yhi gx in "' + strofreal(i) + `", barwidth(1.0) fcolor(""' + col + `"%100") lcolor(white) lwidth(0.14)) "'
}
st_local("hm_layers", cmds)
(void) st_addvar("byte", "is_dark")
st_store(., "is_dark", dk)

cb_cmds = ""
n_cb = 60
for (j = 1; j <= n_cb; j++) {
    t = ((j - 0.5) / n_cb)^0.80
    col = _demo_hm_rgb(t)
    cb_cmds = cb_cmds + `"(rbar cb_lo cb_hi cb_x in "' + strofreal(j) + `", barwidth(1.0) fcolor(""' + col + `"%100") lcolor(none) lwidth(none)) "'
}
st_local("cb_layers", cb_cmds)
end

figset set, style(default) palette(classic) spines(box) font(simsun_times) mathitalic
twoway `hm_layers' ///
    (scatter yt1 gx if is_dark==0, msymbol(none) mlabel(lbl_v) mlabpos(0) mlabcolor("17 24 39")) ///
    (scatter yt2 gx if is_dark==0, msymbol(none) mlabel(lbl_n) mlabpos(0) mlabcolor("55 65 81") mlabsize(2.85)) ///
    (scatter yt1 gx if is_dark==1, msymbol(none) mlabel(lbl_v) mlabpos(0) mlabcolor(white)) ///
    (scatter yt2 gx if is_dark==1, msymbol(none) mlabel(lbl_n) mlabpos(0) mlabcolor("232 240 248") mlabsize(2.85)), ///
    xlabel(1 "G1 最低" 2 "G2" 3 "G3" 4 "G4" 5 "G5 最高", noticks) ///
    ylabel(1 "A1 最低" 2 "A2" 3 "A3" 4 "A4" 5 "A5 最高", noticks nogrid) ///
    xscale(range(0.5 5.5)) yscale(range(0.5 5.5)) ///
    plotregion(margin(zero) lcolor("17 24 39") lwidth(0.24)) ///
    graphregion(margin(l=1.0 r=3.2 t=0 b=0)) ///
    xtitle("财政覆盖缺口五分位（低 → 高）") ///
    ytitle("潜在抚养负担五分位（低 → 高）") ///
    legend(off) name(v25_hm_main, replace) nodraw
figset polish v25_hm_main, fontscope(labels)

clear
set obs 60
gen double cb_x  = 1
gen double cb_lo = 1.60 + (_n - 1) * (1.00 / 60)
gen double cb_hi = cond(_n < 60, 1.60 + _n * (1.00 / 60) + 0.003, 2.60)
twoway `cb_layers', ///
    yscale(alt range(1.60 2.60)) ///
    ylabel(1.6(0.2)2.6, format(%3.1f) nogrid angle(0)) ///
    ytitle("均衡指标中位数（APW）", axis(1)) ///
    xscale(range(0.5 1.5) lstyle(none)) ///
    xlabel(1 "G1", noticks labcolor(none)) ///
    xtitle("财政", color(none)) ///
    plotregion(margin(zero) lcolor("17 24 39") lwidth(0.22)) ///
    graphregion(margin(l=0.6 r=1.5 t=0 b=0)) ///
    legend(off) fxsize(20) name(v25_hm_cb, replace) nodraw
figset polish v25_hm_cb

graph combine v25_hm_main v25_hm_cb, rows(1) imargin(0 0 0 0) ///
    graphregion(margin(l=1.0 r=1.0 t=1.5 b=1.5)) ///
    xsize(6.2) ysize(3.9) iscale(1.0) ///
    title("零依赖原生 5×5 连续渐变热力矩阵") ///
    name(v25_heatmap5x5, replace)
figset polish v25_heatmap5x5
figset export v25_heatmap5x5 using "demo_out/v250_heatmap5x5", formats(png pdf) dpi(320) replace

* =============================================================================
* Panel (b): AP-33 — Upgraded Native graph box (Series Rims & Airy Outliers)
* =============================================================================
clear
set obs 600
gen int grp = 1 + mod(_n - 1, 4)
label define gbox 1 "2014–2016" 2 "2017–2019" 3 "2020–2021" 4 "2022–2023"
label values grp gbox
gen double y_a = 88 - 3.8 * grp + rnormal(0, 4.2) + (runiform() < 0.05) * rnormal(-16, 4)
gen double y_b = 96 - 1.4 * grp + rnormal(0, 2.8) + (runiform() < 0.04) * rnormal(-10, 3)

figset set, style(default) palette(classic) spines(open) font(simsun_times) mathitalic
graph box y_a y_b, over(grp) ///
    ytitle("现值比例 (%)") ///
    title("(b) 原生盒箱图分层描边与离群点") ///
    legend(order(1 "基准待遇现值" 2 "净精算现值")) ///
    name(v25_p2_box, replace)
figset polish v25_p2_box

* =============================================================================
* Panel (c): AP-34 / AP-25 — Crisp >=7pt Stacked Bar with Hybrid Inner/Outer Labels
* =============================================================================
clear
input int yr double(s_base s_sub s_self)
2018 1.52 0.08 0.07
2019 1.72 0.08 0.07
2020 2.02 0.07 0.08
2021 2.16 0.07 0.10
2022 2.36 0.07 0.10
2023 2.48 0.07 0.11
end
gen double tot  = s_base + s_sub + s_self
gen double p1   = 100 * s_base / tot
gen double p2   = 100 * s_sub  / tot
gen double p3   = 100 * s_self / tot
gen double y1_t = s_base
gen double y2_t = s_base + s_sub
gen double y3_t = tot
gen double y1_m = s_base / 2
gen double y3_o = tot + 0.14
gen str16 l_in  = string(p1, "%4.1f") + "%"
gen str16 l_top = string(p2 + p3, "%3.1f") + "%"

figset set, style(default) palette(classic) spines(open) font(simsun_times) mathitalic
twoway ///
    (bar y1_t yr, barwidth(0.64) pstyle(p1bar)) ///
    (rbar y1_t y2_t yr, barwidth(0.64) pstyle(p2bar)) ///
    (rbar y2_t y3_t yr, barwidth(0.64) pstyle(p3bar)) ///
    (scatter y1_m yr, msymbol(none) mlabel(l_in) mlabpos(0) mlabcolor(white)) ///
    (scatter y3_o yr, msymbol(none) mlabel(l_top) mlabpos(0) mlabcolor("17 24 39")), ///
    xlabel(2018(1)2023) ylabel(0(0.5)3.0, format(%3.1f)) ///
    xscale(range(2017.4 2023.6)) yscale(range(0 3.05)) ///
    xtitle("观测年份（2018–2023）") ytitle("精算财富构成（万元）") ///
    title("(c) 默认清晰数值标注与窄段外置") ///
    legend(order(1 "基础部分" 2 "补贴部分" 3 "自缴部分") rows(1)) ///
    name(v25_p3_stack, replace)
figset polish v25_p3_stack

* =============================================================================
* Combine 3-panel showcase preview (optional export path)
* =============================================================================
graph combine v25_p1_contour v25_p2_box v25_p3_stack, cols(3) ///
    xsize(15.2) ysize(4.5) iscale(0.72) ///
    title("acadpub v2.5.0 视觉深化示例：二维色条、盒箱层次与清晰数值标注") ///
    name(v25_preview, replace)
figset polish v25_preview
if `"`preview_png'"' != "" {
    graph export `"`preview_png'"', width(3000) replace
}
else {
    figset export v25_preview using "demo_out/v250_visual_upgrades", formats(png pdf) dpi(220) replace
}

* Demonstrate AP-23 (export gph + cold figset use) & AP-28 (figset check)
figset export v25_p2_box using "demo_out/v250_box_check", formats(png pdf gph) dpi(320) replace
figset check v25_p2_box using "demo_out/v250_box_check", printwidth(160) minfontsize(7)
figset use "demo_out/v250_box_check.gph", name(v25_reopen) replace

graph drop _all
capture quietly figset restore
if "`_orig_scm'" != "" & "`c(scheme)'" != "`_orig_scm'" {
    capture set scheme `_orig_scm'
}
if `_added_local' == 1 {
    capture quietly adopath - "f"
    capture quietly adopath - "s"
}
di as result "=== DEMO_V250_FEATURES_OK ==="
