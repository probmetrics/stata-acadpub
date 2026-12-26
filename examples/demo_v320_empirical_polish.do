* =============================================================================
* demo_v320_empirical_polish.do — acadfig v3.2.0 Empirical Showcase & Best Practices
*
* Demonstrates the v3.2.0 empirical workflow improvements with zero third-party
* packages (pure Stata 16.0+):
*   1. Unshaded capped-interval plot (default clean rcap using pstyle(ci)/pstyle(ci2)
*      with ZERO hand-coded RGBs) + opt-in shaded CI band variant.
*   2. 2x2 multi-row graph combine with automatic outer title/note hierarchy calibration.
*   3. Twoway bar bunching histogram using r(hist_baropt), r(shade), r(refline)
*      and figset polish ..., barbase (flush-zero baseline).
*   4. Chinese categorical bar with preset(journal_cn) (automatic fontscope(labels)),
*      native pstyle(p1)/pstyle(p2)/pstyle(p3) white-seam bars, and pci threshold divider.
* =============================================================================
version 16.0
clear all
set more off
set seed 20261226

capture confirm file "f/figset.ado"
if _rc == 0 {
    adopath ++ "f"
    adopath ++ "s"
}

local outdir "examples/out_v320"
capture mkdir "`outdir'"

* -----------------------------------------------------------------------------
* 1. Unshaded Capped-Interval Quantile Plot (Default Clean Form) vs. Opt-In Shaded Band
* -----------------------------------------------------------------------------
clear
input int N double(a_med a_lo a_hi b_med b_lo b_hi)
20 97.7 96.9 98.6 93.6 91.0 95.8
25 95.8 94.3 97.3 87.3 82.9 91.5
30 94.1 92.0 96.2 81.5 75.5 87.2
35 92.8 90.4 95.4 76.0 69.0 83.1
40 92.1 89.4 95.0 70.8 62.9 78.9
42 91.9 89.0 94.9 68.8 60.6 77.3
end
gen double N_a = N + 0.35

figset set, style(compact) palette(classic) font(simsun_times) mathitalic

* (a) Default clean form: unshaded rcap whiskers (pstyle(p1) & pstyle(p2)) + lines
twoway ///
    (rcap a_lo a_hi N_a, pstyle(p1)) ///
    (connected a_med N_a, sort pstyle(p1) msymbol(O)) ///
    (rcap b_lo b_hi N, pstyle(p2)) ///
    (connected b_med N, sort pstyle(p2) lpattern(dash) msymbol(T)), ///
    xlabel(20 25 30 35 40 42) ylabel(60(10)100) yscale(range(58 101)) xscale(range(19 43.4)) ///
    xtitle("缴费年限（年）") ytitle("15年价值占各年限价值比例 (%)") ///
    title("(a) 默认无底色区间（纯 rcap + pstyle(p1/p2)）") ///
    legend(order(2 "净APW占比（P10–P90）" 4 "待遇现值占比（P10–P90）") rows(1)) ///
    name(v32_q_clean, replace) nodraw
figset polish v32_q_clean, legendcols(2)

* (b) Optional shaded CI band: simply prepend (rarea ..., pstyle(ci/ci2)) when desired
twoway ///
    (rarea a_lo a_hi N_a, sort pstyle(ci)) ///
    (rcap a_lo a_hi N_a, pstyle(p1)) ///
    (connected a_med N_a, sort pstyle(p1) msymbol(O)) ///
    (rarea b_lo b_hi N, sort pstyle(ci2)) ///
    (rcap b_lo b_hi N, pstyle(p2)) ///
    (connected b_med N, sort pstyle(p2) lpattern(dash) msymbol(T)), ///
    xlabel(20 25 30 35 40 42) ylabel(60(10)100) yscale(range(58 101)) xscale(range(19 43.4)) ///
    xtitle("缴费年限（年）") ytitle("15年价值占各年限价值比例 (%)") ///
    title("(b) 可选雾带叠加（显式加 rarea）") ///
    legend(order(3 "净APW占比（P10–P90）" 6 "待遇现值占比（P10–P90）") rows(1)) ///
    name(v32_q_shade, replace) nodraw
figset polish v32_q_shade, legendcols(2)

graph combine v32_q_clean v32_q_shade, cols(2) xsize(8.6) ysize(3.9) iscale(0.88) imargin(small) ///
    title("v3.2.0 区间呈现：默认无底色同色细帽 vs. 可选雾带叠加") ///
    name(v32_fig1, replace)
figset polish v32_fig1
figset export v32_fig1 using "`outdir'/v32_fig1_ci_clean_vs_shade", formats(png pdf) dpi(320) replace

* -----------------------------------------------------------------------------
* 2. 2x2 Multi-Row Combine: Automatic Outer Title / Note Hierarchy Calibration
* -----------------------------------------------------------------------------
clear
input int q double(a_m a_se b_m b_se c_m c_se d_m d_se)
1  25.3 1.22  27.3 3.85  2.02 0.30  0.98 0.14
2   4.6 0.72  -0.5 1.58  1.42 0.28  0.60 0.12
3  -3.7 0.56   0.5 1.63 -0.92 0.13 -0.20 0.06
4 -10.4 0.46  -7.4 1.22 -1.52 0.10 -0.52 0.05
5 -15.3 0.51 -20.1 1.28 -1.03 0.11 -0.87 0.05
end
foreach v in a b c d {
    gen double `v'_lo = `v'_m - 1.96 * `v'_se
    gen double `v'_hi = `v'_m + 1.96 * `v'_se
}

quietly figset colors, palette(classic)
local rln "`r(refline)'"

figset set, style(compact) palette(classic) font(simsun_times) mathitalic
twoway (rcap a_lo a_hi q, pstyle(p1)) (connected a_m q, sort pstyle(p1)), ///
    yline(0, lcolor("`rln'") lpattern(dash) lwidth(0.20)) ///
    xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", noticks) xscale(range(0.75 5.25)) ///
    ylabel(-20(10)30) xtitle("") ytitle("去均值（元/月）") ///
    title("(a) 月基础养老金") legend(off) name(v32_22a, replace) nodraw
figset polish v32_22a

twoway (rcap b_lo b_hi q, pstyle(p1)) (connected b_m q, sort pstyle(p1)), ///
    yline(0, lcolor("`rln'") lpattern(dash) lwidth(0.20)) ///
    xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", noticks) xscale(range(0.75 5.25)) ///
    ylabel(-20(20)40) xtitle("") ytitle("去均值（元/年）") ///
    title("(b) 最低缴费档") legend(off) name(v32_22b, replace) nodraw
figset polish v32_22b

twoway (rcap c_lo c_hi q, pstyle(p2)) (connected c_m q, sort pstyle(p2) lpattern(solid) msymbol(T)), ///
    yline(0, lcolor("`rln'") lpattern(dash) lwidth(0.20)) ///
    xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", noticks) xscale(range(0.75 5.25)) ///
    ylabel(-2(1)3) xtitle("财政覆盖缺口五分位（低 → 高）") ytitle("去均值（百分点）") ///
    title("(c) 最低档补贴率") legend(off) name(v32_22c, replace) nodraw
figset polish v32_22c

twoway (rcap d_lo d_hi q, pstyle(p2)) (connected d_m q, sort pstyle(p2) lpattern(solid) msymbol(T)), ///
    yline(0, lcolor("`rln'") lpattern(dash) lwidth(0.20)) ///
    xlabel(1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5", noticks) xscale(range(0.75 5.25)) ///
    ylabel(-1(0.5)1.5, format(%3.1f)) xtitle("财政覆盖缺口五分位（低 → 高）") ytitle("去均值（百分点）") ///
    title("(d) 相邻档边际补贴率") legend(off) name(v32_22d, replace) nodraw
figset polish v32_22d

graph combine v32_22a v32_22b v32_22c v32_22d, cols(2) xsize(8.4) ysize(6.2) iscale(0.68) imargin(small) ///
    title("财政覆盖缺口五分位与制度参数（v3.2.0 无底色区间 + 外框字号校准）") ///
    note("注：纵轴与财政覆盖缺口均剔除省份—年份均值；误差棒为 95% 置信区间。") ///
    name(v32_fig2, replace)
figset polish v32_fig2
figset export v32_fig2 using "`outdir'/v32_fig2_combine22_calibrated", formats(png pdf) dpi(320) replace

* -----------------------------------------------------------------------------
* 3. Bunching Histogram via r(hist_baropt) + r(shade) + barbase
* -----------------------------------------------------------------------------
clear
set obs 121
gen double x = 4.0 + (_n - 1) * 0.1
gen double cf = 90 + 780 * exp(-0.26 * (x - 4))
gen double cnt = cf + rnormal(0, 12)
replace cnt = cf + 260 if abs(x - 9.8) < 0.05
replace cnt = cf + 480 if abs(x - 9.9) < 0.05
replace cnt = cf + 690 if abs(x - 10.0) < 0.05
replace cnt = cf * 0.55 if x > 10.04 & x <= 12.04
gen double sh_lo = 0    if x >= 9.9 & x <= 12.0
gen double sh_hi = 1080 if x >= 9.9 & x <= 12.0

figset set, preset(journal_cn)
quietly figset colors, palette(classic)
local hopt `"`r(hist_baropt)'"'
local shd  `"`r(shade)'"'
local rln  `"`r(refline)'"'
local c2   `"`r(c2)'"'

twoway ///
    (rarea sh_lo sh_hi x, sort fcolor("`shd'") lwidth(none)) ///
    (bar cnt x, barwidth(0.092) `hopt') ///
    (line cf x, sort pstyle(p2) lpattern(dash) lwidth(0.44)), ///
    xline(9.9 12.0, lcolor("`rln'") lpattern(shortdash) lwidth(0.18)) ///
    xline(10.0, lcolor("`c2'") lpattern(dash) lwidth(0.30)) ///
    xlabel(4(2)16) ylabel(0(250)1000) yscale(range(0 1090)) ///
    xtitle("应纳税所得额（万元）") ytitle("企业数量（个）") ///
    title("v3.2.0 群聚直方图（r(hist_baropt) + barbase 贴零轴）") ///
    legend(order(2 "实际分布" 3 "反事实分布" 1 "排除区间") rows(1)) ///
    name(v32_fig3, replace) nodraw
figset polish v32_fig3, xsize(6.2) ysize(4.1) legendcols(3) barbase
figset export v32_fig3 using "`outdir'/v32_fig3_bunching_barbase", formats(png pdf) dpi(320) replace

* -----------------------------------------------------------------------------
* 4. Chinese Categorical Stacked Bar with preset(journal_cn) Auto-fontscope(labels)
* -----------------------------------------------------------------------------
clear
input int g double(s1 s2 s3 p1 p2 p3)
1 1.932 0.069 0.079 92.9 3.3  3.8
2 1.936 0.116 0.216 85.3 5.1  9.5
3 1.934 0.161 0.373 78.3 6.5 15.1
4 1.939 0.211 0.663 69.0 7.5 23.6
5 1.938 0.283 1.546 51.4 7.5 41.0
end
gen double y0 = 0
gen double y1 = s1
gen double y2 = s1 + s2
gen double y3 = s1 + s2 + s3
gen double m1 = s1 / 2
gen double m2 = s1 + s2 / 2
gen double m3 = y2 + s3 / 2
gen str6 l1 = string(p1, "%4.1f") + "%"
gen str6 l2_in  = string(p2, "%4.1f") + "%" if g >= 3
gen str6 l2_out = string(p2, "%4.1f") + "%" if g <= 2
gen str6 l3_in  = string(p3, "%4.1f") + "%" if g >= 2
gen str6 l3_out = string(p3, "%4.1f") + "%" if g == 1
gen double gx_out = g + 0.32 if g <= 2

figset set, preset(journal_cn)
quietly figset colors, palette(classic)
local ink  `"`r(ink)'"'
local mut  `"`r(muted_text)'"'
local c2   `"`r(c2)'"'

* Notice: native pstyle(p1bar)/pstyle(p2bar)/pstyle(p3bar) inherit white-seam airy bars automatically!
twoway ///
    (rbar y0 y1 g, barwidth(0.54) pstyle(p1bar)) ///
    (rbar y1 y2 g, barwidth(0.54) pstyle(p2bar)) ///
    (rbar y2 y3 g, barwidth(0.54) pstyle(p3bar)) ///
    (scatter m1 g, msymbol(none) mlabel(l1) mlabpos(0) mlabsize(3.00) mlabcolor("`ink'")) ///
    (scatter m2 g if g >= 3, msymbol(none) mlabel(l2_in) mlabpos(0) mlabsize(2.90) mlabcolor("`ink'")) ///
    (scatter m2 gx_out if g <= 2, msymbol(none) mlabel(l2_out) mlabpos(3) mlabgap(0.4) mlabsize(2.85) mlabcolor("`c2'")) ///
    (scatter m3 g if g >= 2, msymbol(none) mlabel(l3_in) mlabpos(0) mlabsize(2.95) mlabcolor("`ink'")) ///
    (scatter y3 g if g == 1, msymbol(none) mlabel(l3_out) mlabpos(12) mlabgap(0.9) mlabsize(2.90) mlabcolor("`mut'")), ///
    xlabel(1 "最低档" 2 "25%档位" 3 "中间档" 4 "75%档位" 5 "最高档", noticks) ///
    ylabel(0(1)4) yscale(range(0 4.15)) xscale(range(0.45 5.55)) ///
    xtitle("") ytitle("精算财富构成（2023年不变价万元）") ///
    title("v3.2.0 堆叠柱（preset(journal_cn) 自动中文刻度 + pstyle 白缝 + barbase）") ///
    legend(order(1 "基础养老金财富" 2 "补贴财富" 3 "自缴精算净值") rows(1)) ///
    name(v32_fig4, replace) nodraw
figset polish v32_fig4, xsize(6.2) ysize(4.2) legendcols(3) barbase
figset export v32_fig4 using "`outdir'/v32_fig4_stack_jcn", formats(png pdf) dpi(320) replace

graph drop _all
figset restore
di as result "=== DEMO_V320_EMPIRICAL_POLISH_OK ==="
