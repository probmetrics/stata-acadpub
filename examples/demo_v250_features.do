*! demo_v250_features.do
* Self-contained v2.5.0 visual & workflow showcase for scheme-acadfig + figset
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
    title("acadfig 视觉深化示例：二维色条、盒箱层次与清晰数值标注") ///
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

* =============================================================================
* Optional Bonus Recipes (skipped cleanly if community coefplot is not installed):
* Publication-grade multi-model & faceted horizontal coefplot (nested 90%/95% CI,
* white-halo/white-core markers, compact offset, leading-zero vertical guide grid,
* and native cool-gray by() facet header strip with upright (a)/(b) tags)
* =============================================================================
capture which coefplot
if _rc == 0 {
    clear
    set seed 202504
    set obs 300
    forvalues k = 1/5 {
        gen x`k' = rnormal()
    }
    gen y1 = 0.45*x1 - 0.30*x2 + 0.55*x3 + 0.20*x4 - 0.15*x5 + rnormal()
    gen y2 = 0.25*x1 - 0.10*x2 + 0.35*x3 + 0.40*x4 - 0.05*x5 + rnormal()
    quietly reg y1 x1-x5
    estimates store v25_cp_east
    quietly reg y2 x1-x5
    estimates store v25_cp_west

    figset set, style(default) palette(classic) spines(open) font(simsun_times) mathitalic

    * Recipe A: Multi-model horizontal coefplot (nested 90%/95% CI + snug pairs)
    quietly figset colors, palette(classic)
    local _cp1 "`r(c1)'"
    local _cp2 "`r(c2)'"
    coefplot ///
        (v25_cp_east, label("东部地区高开放度样本") offset(0.14) ///
            msymbol(O) msize(1.65) mfcolor("`_cp1'") mlcolor(white) mlwidth(0.24) ///
            ciopts(lwidth(0.26 0.66) lcolor("`_cp1'%52" "`_cp1'%90"))) ///
        (v25_cp_west, label("中西部地区一般样本") offset(-0.14) ///
            msymbol(D) msize(1.55) mfcolor(white) mlcolor("`_cp2'") mlwidth(0.42) ///
            ciopts(lwidth(0.26 0.66) lcolor("`_cp2'%48" "`_cp2'%88"))), ///
        drop(_cons) levels(95 90) ///
        xline(0, lcolor("100 116 139%75") lwidth(0.28) lpattern(dash)) ///
        grid(between glcolor("235 238 243") glwidth(0.18)) ///
        xlabel(-0.4(0.2)0.6, format(%4.1f) grid glcolor("239 242 246") glwidth(0.16)) ///
        xscale(range(-0.44 0.68)) ylabel(, noticks) ///
        coeflabels( ///
            x1 = "跨境数字贸易便利化指数（核心项）" ///
            x2 = "地方政府财政透明度与信息公开度" ///
            x3 = "区域绿色低碳产业政策补贴强度" ///
            x4 = "企业研发费用加计扣除比例（2018–2023）" ///
            x5 = "供应链上下游数字化协同响应速度") ///
        title("政策异质性系数对比（多模型横向图）", span) ///
        subtitle("点估计与 90%（粗段）/ 95%（细段）置信区间", span size(2.85) color("71 85 105")) ///
        xtitle("回归系数估计值") xsize(6.6) ysize(4.0) ///
        name(v25_cp_multi, replace)
    figset polish v25_cp_multi, fontscope(labels)
    figset export v25_cp_multi using "demo_out/v250_coefplot_multi", formats(png pdf) dpi(320) replace

    * Recipe B: Faceted horizontal coefplot (|| _skip dual-color + point labels + default gray facet strip)
    coefplot ///
        (v25_cp_east, msymbol(O) msize(1.62) mfcolor("`_cp1'") mlcolor(white) mlwidth(0.24) ///
            ciopts(lwidth(0.26 0.64) lcolor("`_cp1'%52" "`_cp1'%90")) ///
            mlabel(string(@b, "%4.2f")) mlabpos(12) mlabgap(1.4) mlabsize(2.65) mlabcolor("`_cp1'")) ///
        || _skip ///
        (v25_cp_west, msymbol(D) msize(1.52) mfcolor(white) mlcolor("`_cp2'") mlwidth(0.42) ///
            ciopts(lwidth(0.26 0.64) lcolor("`_cp2'%48" "`_cp2'%88")) ///
            mlabel(string(@b, "%4.2f")) mlabpos(12) mlabgap(1.4) mlabsize(2.65) mlabcolor("`_cp2'")), ///
        bylabels("(a) 东部高开放样本（N=300）" "(b) 中西部一般样本（N=300）") ///
        drop(_cons) levels(95 90) ///
        xline(0, lcolor("100 116 139%75") lwidth(0.28) lpattern(dash)) ///
        grid(between glcolor("235 238 243") glwidth(0.18)) ///
        xlabel(-0.4(0.2)0.6, format(%4.1f) grid glcolor("239 242 246") glwidth(0.16)) ///
        xscale(range(-0.46 0.72)) ylabel(, tlength(0)) ///
        coeflabels(x1 = "数字贸易便利化" x2 = "财政透明度" x3 = "绿色补贴强度" x4 = "研发加计扣除" x5 = "供应链协同") ///
        byopts(title("分面系数对比图（90% / 95% 置信区间）", span) note("") legend(off) imargin(medium)) ///
        xtitle("回归系数估计值", margin(t=1.5)) xsize(7.2) ysize(3.9) ///
        name(v25_cp_by, replace)
    figset polish v25_cp_by, fontscope(labels)
    figset export v25_cp_by using "demo_out/v250_coefplot_by", formats(png pdf) dpi(320) replace
}

* =============================================================================
* Optional Bonus Recipe C (skipped cleanly if binscatter2 is not installed):
* Grouped binscatter2 with classic academic triad, clean legend (no "grp="),
* restored 3D jewel markers via figset colors r(mfill#)/r(mrim#), and distinct
* solid / dash / shortdash fitted line hierarchy
* =============================================================================
capture which binscatter2
if _rc == 0 {
    clear
    set seed 202509
    set obs 450
    gen grp = 1 + mod(_n - 1, 3)
    label define v25_bs2_gl 1 "东部样本" 2 "中部样本" 3 "西部样本"
    label values grp v25_bs2_gl
    gen x = rnormal()
    gen z = rnormal()
    gen y = 1.2*x + 0.5*z + (grp == 1)*0.8 - (grp == 3)*0.6 + rnormal(0, 1.0)

    figset set, style(wide) palette(classic) spines(open) font(simsun_times) mathitalic
    figset colors, palette(classic)
    local c1  "`r(c1)'"
    local c2  "`r(c2)'"
    local c3  "`r(c3)'"
    local mf1 "`r(mfill1)'"
    local mf2 "`r(mfill2)'"
    local mf3 "`r(mfill3)'"
    local mr1 "`r(mrim1)'"
    local mr2 "`r(mrim2)'"
    local mr3 "`r(mrim3)'"

    binscatter2 y x, by(grp) colors("`c1'" "`c2'" "`c3'") ///
        msymbols(O T S) ///
        xlabel(-2(1)2, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-2(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        legend(order(1 "东部样本" 2 "中部样本" 3 "西部样本") rows(1)) ///
        title("分组分箱散点与线性拟合（classic 配色与立体标记）") ///
        xtitle("解释变量 x") ytitle("结果变量 y") ///
        xsize(6.8) ysize(3.7) ///
        name(v25_bs2_jewel, replace)

    * Restore 3D jewel marker depth (r(mfill#) carries %74, r(mrim#) carries %96)
    gr_edit .plotregion1.plot1.style.editstyle marker(fillcolor("`mf1'") linestyle(color("`mr1'") width(0.42)) size(1.65)) editcopy
    gr_edit .plotregion1.plot2.style.editstyle marker(fillcolor("`mf2'") linestyle(color("`mr2'") width(0.42)) size(1.70)) editcopy
    gr_edit .plotregion1.plot3.style.editstyle marker(fillcolor("`mf3'") linestyle(color("`mr3'") width(0.42)) size(1.55)) editcopy
    gr_edit .plotregion1.plot4.style.editstyle line(pattern(solid)     width(0.56)) editcopy
    gr_edit .plotregion1.plot5.style.editstyle line(pattern(dash)      width(0.52)) editcopy
    gr_edit .plotregion1.plot6.style.editstyle line(pattern(shortdash) width(0.52)) editcopy

    figset polish v25_bs2_jewel
    figset export v25_bs2_jewel using "demo_out/v250_binscatter2_jewel", formats(png pdf) dpi(320) replace
}

* =============================================================================
* Optional Bonus Recipe D (skipped cleanly if grc1leg2 is not installed):
* Dual-panel shared-legend scatter + linear fit with strong light-vs-dark
* luminance contrast (luminous sky-blue circles vs deep burgundy triangles),
* enlarged 3D markers, and unified cool-gray full-width subplot header strips
* =============================================================================
capture which grc1leg2
if _rc == 0 {
    clear
    set seed 202509
    set obs 450
    gen grp = 1 + mod(_n - 1, 3)
    gen x = rnormal()
    gen z = rnormal()
    gen y = 1.2*x + 0.5*z + (grp == 1)*0.8 - (grp == 3)*0.6 + rnormal(0, 1.0)

    figset set, style(compact) palette(classic) spines(open) font(simsun_times) mathitalic

    twoway ///
        (scatter y x if grp==1, msymbol(O) msize(1.62) mfcolor("122 188 238%62") mlcolor("48 118 180%90") mlwidth(0.32)) ///
        (scatter y x if grp==2, msymbol(T) msize(1.58) mfcolor("148 38 30%76")   mlcolor("92 20 16%96")   mlwidth(0.32)) ///
        (lfit y x if grp==1, lcolor("38 110 176") lwidth(0.58) lpattern(solid)) ///
        (lfit y x if grp==2, lcolor("132 32 24")  lwidth(0.56) lpattern(dash)), ///
        yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
        xlabel(-2(1)3, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        title("(a) 核心解释变量与结果（2015–2018）", size(3.35) fcolor("244 246 249") lcolor("222 228 236") lwidth(0.18) box bexpand margin(t=1.2 b=1.2)) ///
        xtitle("解释变量 x") ytitle("结果变量 y") ///
        legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
        name(v25_grc_p1, replace) nodraw
    figset polish v25_grc_p1

    twoway ///
        (scatter y z if grp==1, msymbol(O) msize(1.62) mfcolor("122 188 238%62") mlcolor("48 118 180%90") mlwidth(0.32)) ///
        (scatter y z if grp==2, msymbol(T) msize(1.58) mfcolor("148 38 30%76")   mlcolor("92 20 16%96")   mlwidth(0.32)) ///
        (lfit y z if grp==1, lcolor("38 110 176") lwidth(0.58) lpattern(solid)) ///
        (lfit y z if grp==2, lcolor("132 32 24")  lwidth(0.56) lpattern(dash)), ///
        yline(0, lcolor("100 116 139%45") lwidth(0.22) lpattern(dot)) ///
        xlabel(-3(2)3, grid glcolor("239 242 246") glwidth(0.16)) ///
        ylabel(-4(2)4, grid glcolor("239 242 246") glwidth(0.16)) ///
        title("(b) 控制变量与结果（2019–2023）", size(3.35) fcolor("244 246 249") lcolor("222 228 236") lwidth(0.18) box bexpand margin(t=1.2 b=1.2)) ///
        xtitle("控制变量 z") ytitle("") ///
        legend(order(1 "东部样本" 3 "东部拟合" 2 "中部样本" 4 "中部拟合") rows(1)) ///
        name(v25_grc_p2, replace) nodraw
    figset polish v25_grc_p2

    grc1leg2 v25_grc_p1 v25_grc_p2, cols(2) legendfrom(v25_grc_p1) position(6) xsize(7.4) ysize(3.85) ///
        imargin(small) ///
        title("分组散点分布与线性拟合趋势（双面板共享图例）") ///
        name(v25_grc_comb, replace)
    figset polish v25_grc_comb, legendcols(4)
    figset export v25_grc_comb using "demo_out/v250_grc1leg2_scatter", formats(png pdf) dpi(320) replace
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
di as result "=== DEMO_V250_FEATURES_OK ==="
