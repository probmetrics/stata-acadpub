*! demo_v310_editorial.do
* Self-contained v3.1.0 showcase for two high-frequency empirical research charts:
*   (1) Vertical 100% white-seam stacked bar chart with crisp centered labels
*       (pure acadfig v3.1.0 classic scheme — zero manual bar RGB overrides).
*   (2) Dual-panel dynamic event study contrasting two journal CI conventions:
*       (a) Borderless %20 Petrol Blue cloud (pstyle(ci)) + fine rcap error bars
*       (b) Borderless %20 Terracotta pure cloud (pstyle(ci2)) without error caps
* Pure Stata 16.0+ & Mata; zero third-party packages required.

version 16.0
clear all
set more off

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
* 1. Vertical 100% White-Seam Stacked Bar Chart (Pure v3.1.0 classic defaults)
* =============================================================================
clear
input int yr double(s1 s2 s3)
2018 52.4 30.2 17.4
2019 46.8 33.1 20.1
2020 40.5 36.4 23.1
2021 34.2 38.6 27.2
2022 28.6 40.2 31.2
2023 23.5 41.8 34.7
end

figset set, style(default) palette(classic) font(simsun_times) mathitalic
graph bar (asis) s1 s2 s3, over(yr, gap(85)) stack ///
    blabel(bar, position(center) format(%4.1f) size(small)) ///
    ylabel(0(25)100) yscale(range(0 103)) ///
    ytitle("构成占比 (%)") ///
    title("纵向白缝堆叠柱图：结构占比演变 (2018–2023)") ///
    legend(order(1 "基础项" 2 "调节项" 3 "边际项") rows(1)) ///
    name(v31_stack, replace) nodraw
figset polish v31_stack, xsize(5.8) ysize(4.5) legendcols(3)
figset export v31_stack using "demo_out/preview_v310_stacked_bar", ///
    formats(png pdf) dpi(320) bwcheck replace

* =============================================================================
* 2. Dual-Panel Dynamic Event Study (Borderless %20 CI Cloud + Fine Error Caps)
* =============================================================================
clear
input int t double(b1 se1 b2 se2)
-4  0.008 0.013  0.006 0.012
-3  0.011 0.012 -0.004 0.011
-2 -0.003 0.010  0.005 0.010
-1  0.000 0.000  0.000 0.000
 0  0.022 0.011  0.019 0.010
 1  0.036 0.012  0.031 0.012
 2  0.054 0.014  0.049 0.013
 3  0.068 0.015  0.061 0.014
 4  0.075 0.016  0.069 0.015
end

gen double lo1 = b1 - 1.96 * se1
gen double hi1 = b1 + 1.96 * se1
gen double lo2 = b2 - 1.96 * se2
gen double hi2 = b2 + 1.96 * se2

quietly figset colors, palette(classic)
local c1 "`r(c1)'"
local c2 "`r(c2)'"

figset set, style(compact) palette(classic) font(simsun_times) mathitalic

* Panel (a): Petrol Blue borderless %20 CI cloud + fine rcap error bars
* Note: pstyle(ci) uses linewidth(none) — never pass lcolor(none) to rarea!
twoway ///
    (rarea lo1 hi1 t, sort pstyle(ci)) ///
    (rcap lo1 hi1 t, lcolor("`c1'%72") lwidth(0.22) msize(small)) ///
    (connected b1 t, sort pstyle(p1)), ///
    yline(0, lcolor("148 163 184") lpattern(solid) lwidth(0.20)) ///
    xline(-1, lcolor("`c1'%60") lpattern(shortdash) lwidth(0.22)) ///
    xlabel(-4(1)4) ylabel(-0.04(0.04)0.12, format(%4.2f)) ///
    ytitle("对数产出响应") xtitle("") ///
    title("(a) 无框雾带 + 细帽误差线（北欧石油蓝，pstyle(ci)）") ///
    legend(order(3 "政策效应估计" 1 "95% 置信区间") rows(1)) ///
    name(v31_es_a, replace) nodraw
figset polish v31_es_a, legendcols(2)

* Panel (b): Warm Terracotta pure borderless %20 CI cloud (no error caps)
twoway ///
    (rarea lo2 hi2 t, sort pstyle(ci2)) ///
    (connected b2 t, sort pstyle(p2) lpattern(solid)), ///
    yline(0, lcolor("148 163 184") lpattern(solid) lwidth(0.20)) ///
    xline(-1, lcolor("`c2'%60") lpattern(shortdash) lwidth(0.22)) ///
    xlabel(-4(1)4) ylabel(-0.04(0.04)0.12, format(%4.2f)) ///
    ytitle("对数利润响应") xtitle("相对政策实施期数 t") ///
    title("(b) 纯无框置信雾带风格（暖陶红，pstyle(ci2)）") ///
    legend(order(2 "政策效应估计" 1 "95% 置信区间") rows(1)) ///
    name(v31_es_b, replace) nodraw
figset polish v31_es_b, legendcols(2)

graph combine v31_es_a v31_es_b, cols(1) ///
    xsize(5.8) ysize(5.2) iscale(0.74) imargin(tiny) ///
    title("动态事件研究图：无框置信雾带双风格对照") ///
    name(v31_es_comb, replace)
figset polish v31_es_comb, panelstrip
figset export v31_es_comb using "demo_out/preview_v310_event_study", ///
    formats(png pdf) dpi(320) bwcheck replace

graph drop _all
capture quietly figset restore
if "`_orig_scm'" != "" & "`c(scheme)'" != "`_orig_scm'" {
    capture set scheme `_orig_scm'
}
if `_added_local' == 1 {
    capture quietly adopath - "f"
    capture quietly adopath - "s"
}
di as result "=== DEMO_V310_EDITORIAL_OK ==="
