*! demo_stage2_quality.do
* Self-contained examples for Stage 2 publication-quality workflows:
*   1) palette(cblind) print-calibrated bar grayscale separation (bars 1-3 gray: 157 / 182 / 103)
*   2) barstyle(diverging) & barstyle(diverging_rev) semantic 3-class bars (improve / neutral / worsen)
*   3) Tiny shares (0%, 0.54%, 1.40%) & negative values: grouped bar with external blabel()
*      and explicit denominator note (never dropping small/zero classes silently)
*   4) Print-width-calibrated two-panel graph combine (horizontal 7.2x3.2 iscale(1.05) &
*      vertical 6.3x5.6 iscale(0.60); 160 mm / 7 pt is an illustrative example only)
* Pure Stata + Mata; zero external dependencies.

version 16.0
clear all
set more off
set seed 20261216

capture mkdir "demo_out"

* -----------------------------------------------------------------------------
* 1. cblind Grouped Bar (Candidate 6A grayscale separation) + bwcheck
* -----------------------------------------------------------------------------
clear
input byte grp float(s1 s2 s3)
1 87.7  1.4 11.0
2 23.1 59.6 17.3
3 27.4 16.9 55.7
end
label define grp_lbl 1 "低档位组" 2 "中档位组" 3 "高档位组"
label values grp grp_lbl

figset
figset, style(wide) palette(cblind)
graph bar (asis) s1 s2 s3, over(grp) ///
    blabel(bar, format(%4.1f) size(small)) ///
    ytitle("构成占比 (%)") title("分组柱状图示例（cblind 黑白打印校准）") ///
    legend(order(1 "类型一 (蓝)" 2 "类型二 (橙)" 3 "类型三 (深青绿)")) ///
    name(ex_cblind_bar, replace)
figset, polish name(ex_cblind_bar) font(simsun_times) ///
    export("demo_out/ex1_cblind_bar") formats("png pdf") dpi(320) bwcheck replace

* -----------------------------------------------------------------------------
* 2. barstyle(diverging) & barstyle(diverging_rev) (Improve / Neutral / Worsen)
* -----------------------------------------------------------------------------
figset, style(wide) palette(classic) barstyle(diverging)
graph bar (asis) s1 s2 s3, over(grp) ///
    blabel(bar, format(%4.1f) size(small)) ///
    ytitle("占比 (%)") title("三分类对比柱状图（barstyle(diverging)）") ///
    legend(order(1 "改善 (深蓝)" 2 "中间状态 (浅灰)" 3 "恶化 (陶红)")) ///
    name(ex_div_bar, replace)
figset, polish name(ex_div_bar) font(simsun_times) ///
    export("demo_out/ex2_diverging_bar") formats("png pdf") dpi(320) bwcheck replace

* -----------------------------------------------------------------------------
* 3. Tiny Shares (0%, 0.54%, 1.40%) & Negative Values: Explicit Labels + Note
*    Recommended over narrow stacked slices when tiny shares approach border width.
* -----------------------------------------------------------------------------
clear
input byte cat float(share_pct net_chg)
1 87.70  12.30
2  0.54  -4.20
3  1.40   0.00
4 10.36  -8.10
end
label define cat_lbl 1 "常规主类" 2 "极小占比 (0.54%)" 3 "低占比 (1.40%)" 4 "其余类别"
label values cat cat_lbl

figset, style(wide) palette(cblind) barstyle(categorical)
graph bar (asis) share_pct net_chg, over(cat) ///
    blabel(bar, format(%5.2f) size(vsmall)) ///
    yline(0, lcolor("17 24 39") lwidth(0.24)) ///
    ytitle("占比与变动幅度 (%)") ///
    title("极小占比 (0.54%、1.40%)、零值与负值外置标注示例") ///
    note("注：分母为全样本有效观测；零值及 0.54%、1.40% 极小类均保留原值并外置数值，配套正文数表核对。") ///
    legend(order(1 "构成占比 (%)" 2 "净变化率 (%)")) ///
    name(ex_tiny_bar, replace)
figset, polish name(ex_tiny_bar) font(simsun_times) ///
    export("demo_out/ex3_tiny_and_negative") formats("png pdf") dpi(320) replace

* -----------------------------------------------------------------------------
* 4. Print-Width-Calibrated Two-Panel graph combine (160 mm / 7 pt demo)
*    Always polish each subplot BEFORE graph combine!
* -----------------------------------------------------------------------------
sysuse auto, clear
figset, style(compact) palette(classic)

twoway (scatter price mpg if !foreign) (lfit price mpg if !foreign), ///
    title("(a) 国产样本") xtitle("燃油效率 mpg") ytitle("售价（美元）") ///
    legend(order(1 "观测值" 2 "线性拟合")) name(ex_sub1, replace)
figset, polish name(ex_sub1) font(simsun_times)

twoway (scatter price mpg if foreign) (lfit price mpg if foreign), ///
    title("(b) 进口样本") xtitle("燃油效率 mpg") ytitle("售价（美元）") ///
    legend(order(1 "观测值" 2 "线性拟合")) name(ex_sub2, replace)
figset, polish name(ex_sub2) font(simsun_times)

* 4a. Horizontal two-panel calibrated for ~160 mm column width (measured 7.09 pt @ 160 mm)
graph combine ex_sub1 ex_sub2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) ///
    title("双面板横排校准（7.2 × 3.2，iscale 1.05）") name(ex_comb_h, replace)
figset, polish name(ex_comb_h) font(simsun_times) ///
    export("demo_out/ex4a_combine_horiz") formats("png pdf") dpi(320) replace
quietly graph save ex_comb_h "demo_out/ex4a_combine_horiz.gph", replace

* 4b. Vertical two-panel calibrated for ~160 mm column width (measured 8.11 pt @ 160 mm)
graph combine ex_sub1 ex_sub2, cols(1) xsize(6.3) ysize(5.6) iscale(0.60) ///
    title("双面板竖排校准（6.3 × 5.6，iscale 0.60）") name(ex_comb_v, replace)
figset, polish name(ex_comb_v) font(simsun_times) ///
    export("demo_out/ex4b_combine_vert") formats("png pdf") dpi(320) replace
quietly graph save ex_comb_v "demo_out/ex4b_combine_vert.gph", replace

graph drop ex_cblind_bar ex_div_bar ex_tiny_bar ex_sub1 ex_sub2 ex_comb_h ex_comb_v
figset, restore
di as result "demo_stage2_quality.do completed cleanly!"
