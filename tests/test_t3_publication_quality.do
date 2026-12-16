*! test_t3_publication_quality.do — Stage 2 / T3 regression & publication-quality measurement suite
* Covers:
*   AP-10: cblind Candidate 6A bar grayscale separation, barstyle(diverging|diverging_rev),
*          tiny stacked segments (0%, 0.54%, 1.4%, negative values) with zero silent mutation
*   AP-11: Bilingual mixed-script object x format export (PNG, PDF, SVG, GPH) incl. tau(x), DID, (a),
*          minus, %, Chinese punctuation, category axis, blabel, text(), mlabel()
*   AP-12: Legend auto-cols, explicit cols, pre-placed side/inside legends, multi-line labels,
*          noautolegend, legend(off), wide->compact scheme-drift immunity
*   AP-13: Single 6.8x3.3 @ 320 DPI vs two-panel compact combine 9.6x3.9 iscale(.83) @ 300 DPI
*          vs print-width-calibrated combine recipes, plus GPH reopen & editability
* Pure Stata + Mata; zero external downloads.

version 16.0
clear all
set more off
set seed 20261216

capture mkdir "tests/out"
capture mkdir "tests/out/t3"
capture mkdir "tests/out/t3/cache"

adopath ++ "f"
adopath ++ "s"
discard

global FIGSET_CACHE_ROOT "tests/out/t3/cache"

program define _t3_assert
    args ok msg
    if "`ok'" != "1" {
        di as error `"  [FAIL] `msg'"'
        exit 9
    }
    di as result `"  [PASS] `msg'"'
end

di as text _n "================================================================"
di as result "T3: Publication Quality — Bar Grayscale, Fonts, Legends & Combine"
di as text "Stata " c(stata_version) " | OS=" c(os) " | Seed=20261216"
di as text "================================================================"

* =============================================================================
* T3.1 AP-10: cblind Grouped Bar Benchmark + barstyle(diverging|diverging_rev) + Tiny Segments
* =============================================================================
di as text _n "--- T3.1 AP-10: cblind Candidate 6A bars, diverging & tiny-segment showcase ---"

clear
input byte grp float(s1 s2 s3)
1 87.7  1.4 11.0
2 23.1 59.6 17.3
3 27.4 16.9 55.7
end
label define grp_lbl 1 "低档位组" 2 "中档位组" 3 "高档位组"
label values grp grp_lbl

* 0) Old v2.3.0 cblind bar baseline reference (pre-fix p3bar "56 227 181"%86 -> gray 181.59 collision)
figset, style(wide) palette(cblind)
graph bar (asis) s1 s2 s3, over(grp) ///
    bar(3, fcolor("56 227 181"%86) lcolor("56 227 181")) ///
    blabel(bar, format(%4.1f) size(small)) ///
    ytitle("占比 (%)") title("T3 修改前对照（v2.3.0 旧绿柱，灰度约 182 重合）") ///
    legend(order(1 "类型一 (蓝)" 2 "类型二 (橙)" 3 "类型三 (旧绿)")) ///
    name(t3_cblind_old, replace)
figset, polish name(t3_cblind_old) font(simsun_times) ///
    export("tests/out/t3/t3_cblind_bar_old_v230") formats("png pdf") dpi(320) bwcheck replace
_t3_assert `=(r(n_failed) == 0 & "`r(bwcheck_status)'" == "done")' "T3.1 pre-fix v2.3.0 cblind bar baseline exported for before/after comparison"
graph drop t3_cblind_old

* 1) cblind Candidate 6A grouped bar (PNG + PDF + GPH + Windows _bw.png)
figset, style(wide) palette(cblind)
graph bar (asis) s1 s2 s3, over(grp) ///
    blabel(bar, format(%4.1f) size(small)) ///
    ytitle("占比 (%)") title("T3 分组柱图基准（cblind 候选 6A）") ///
    legend(order(1 "类型一 (蓝)" 2 "类型二 (橙)" 3 "类型三 (深青绿)")) ///
    name(t3_cblind_bar, replace)
figset, polish name(t3_cblind_bar) font(simsun_times) ///
    export("tests/out/t3/t3_cblind_bar") formats("png pdf") dpi(320) bwcheck replace
_t3_assert `=(r(n_failed) == 0 & "`r(bwcheck_status)'" == "done")' "T3.1 cblind grouped bar + bwcheck exported cleanly"
quietly graph save t3_cblind_bar "tests/out/t3/t3_cblind_bar.gph", replace

* Verify cblind scheme p3bar is 5 113 91%86 while line c3 stays 0 158 115!
quietly findfile "scheme-`c(scheme)'.scheme"
local cb_sf `"`r(fn)'"'
mata:
fh = fopen(st_local("cb_sf"), "r")
has_p3bar = 0; has_p3line = 0
while ((ln = fget(fh)) != J(0,0,"")) {
    ln = strtrim(subinstr(ln, char(13), "", .))
    if (ln == `"color p3bar "5 113 91%86""') has_p3bar = 1
    if (ln == `"color p3line "0 158 115""')  has_p3line = 1
}
fclose(fh)
st_local("cb_ok", strofreal(has_p3bar == 1 & has_p3line == 1))
end
_t3_assert `=(`cb_ok' == 1)' "T3.1 cblind p3bar uses Candidate 6A (5 113 91%86) while p3line keeps (0 158 115)"

* 2) cblind stacked bar (verify same 3 series + legend swatches)
graph hbar (asis) s1 s2 s3, over(grp) stack ///
    ytitle("构成占比 (%)") title("T3 横向堆叠柱图（cblind 候选 6A）") ///
    legend(order(1 "类型一" 2 "类型二" 3 "类型三")) ///
    name(t3_cblind_stack, replace)
figset, polish name(t3_cblind_stack) font(simsun_times) ///
    export("tests/out/t3/t3_cblind_stack") formats("png pdf") dpi(320) bwcheck replace
_t3_assert `=(r(n_failed) == 0)' "T3.1 cblind stacked bar exported cleanly"

* 3) barstyle(diverging) & barstyle(diverging_rev)
figset, style(wide) palette(classic) barstyle(diverging)
_t3_assert `=("$FIGSET_BARSTYLE" == "diverging")' "T3.1 barstyle(diverging) accepted"
graph bar (asis) s1 s2 s3, over(grp) ///
    blabel(bar, format(%4.1f) size(small)) ///
    ytitle("占比 (%)") title("T3 分组柱图（barstyle(diverging)：改善/中间/恶化）") ///
    legend(order(1 "改善 (深蓝)" 2 "中间状态 (浅灰)" 3 "恶化 (陶红)")) ///
    name(t3_div_bar, replace)
figset, polish name(t3_div_bar) font(simsun_times) ///
    export("tests/out/t3/t3_div_bar") formats("png pdf") dpi(320) bwcheck replace
_t3_assert `=(r(n_failed) == 0 & "`r(bwcheck_status)'" == "done")' "T3.1 diverging bar + bwcheck exported"

figset, style(wide) palette(classic) barstyle(diverging_rev)
_t3_assert `=("$FIGSET_BARSTYLE" == "diverging_rev")' "T3.1 barstyle(diverging_rev) accepted"
graph bar (asis) s1 s2 s3, over(grp) ///
    blabel(bar, format(%4.1f) size(small)) ///
    ytitle("占比 (%)") title("T3 分组柱图（barstyle(diverging_rev)：反序）") ///
    legend(order(1 "恶化 (陶红)" 2 "中间状态 (浅灰)" 3 "改善 (深蓝)")) ///
    name(t3_divrev_bar, replace)
figset, polish name(t3_divrev_bar) font(simsun_times) ///
    export("tests/out/t3/t3_divrev_bar") formats("png pdf") dpi(320) bwcheck replace
_t3_assert `=(r(n_failed) == 0 & "`r(bwcheck_status)'" == "done")' "T3.1 diverging_rev bar + bwcheck exported"

* 4) Tiny segments (0%, 0.54%, 1.4%) & negative values — explicit external labels + note (zero auto-dropping!)
clear
input byte cat float(pct_pos pct_neg)
1 87.70   12.30
2  0.54   -4.20
3  1.40    0.00
4 10.36   -8.10
end
label define c_lbl 1 "常规主类" 2 "极小占比 (0.54%)" 3 "低占比 (1.40%)" 4 "其余类别"
label values cat c_lbl

figset, style(wide) palette(cblind) barstyle(categorical)
graph bar (asis) pct_pos pct_neg, over(cat) ///
    blabel(bar, format(%5.2f) size(vsmall)) yline(0, lcolor("17 24 39") lwidth(0.24)) ///
    ytitle("变动幅度 (%)") ///
    title("极小占比 (0.54%、1.40%)、零值与负值对照柱图") ///
    note("注：分母为全样本有效观测；零值与极小类均保留原值并外置精确数值，不自动删组或切换图型。") ///
    legend(order(1 "构成占比 (%)" 2 "净变化率 (%)")) ///
    name(t3_tiny_bar, replace)
figset, polish name(t3_tiny_bar) font(simsun_times) ///
    export("tests/out/t3/t3_tiny_bar") formats("png pdf") dpi(320) replace
_t3_assert `=(r(n_failed) == 0)' "T3.1 tiny/zero/negative values grouped bar exported cleanly"

graph drop t3_cblind_bar t3_cblind_stack t3_div_bar t3_divrev_bar t3_tiny_bar

* Reopen GPH & verify editability
quietly graph use "tests/out/t3/t3_cblind_bar.gph", name(t3_gph_chk, replace)
figset, name(t3_gph_chk) title("GPH 二次编辑验证成功") export("tests/out/t3/t3_gph_reedit") formats("png") dpi(150) replace
local re_t `"`.t3_gph_chk.title.text[1]'"'
_t3_assert `=(`"`re_t'"' == "GPH 二次编辑验证成功")' "T3.1 GPH reopened and re-edited cleanly"
graph drop t3_gph_chk

* =============================================================================
* T3.2 AP-11: Comprehensive Bilingual Font Matrix Graph (PNG, PDF, SVG, GPH)
* =============================================================================
di as text _n "--- T3.2 AP-11: Bilingual font coverage across objects & formats ---"

sysuse auto, clear
keep if inrange(_n, 1, 12) | inrange(_n, 53, 64)
gen str12 lbl_pt = ""
replace lbl_pt = "样本点A" in 1
replace lbl_pt = "DID(-5%)" in 5

figset, style(wide) palette(classic)
twoway (scatter price mpg if !foreign, mlabel(lbl_pt) mlabpos(12)) ///
       (scatter price mpg if foreign), ///
       title("(a) 双语字体与符号核查：DID 与 τ(x)") ///
       subtitle("负号 −5.2% / -3.1%，中文标点：全角括号（示例）。") ///
       xtitle("燃油效率 x（英里/加仑）") ///
       ytitle("售价 y（美元，−100% 至 +100%）") ///
       note("说明：检验标题、图例、刻度、text() 与 mlabel() 在各输出格式中的字体表现。") ///
       text(11500 28 "图内注释：τ(x) = −2.5%") ///
       legend(order(1 "国产车 (Domestic)" 2 "进口车 (Foreign)")) ///
       name(t3_font_tw, replace)

figset, polish name(t3_font_tw) font(simsun_times) mathitalic ///
    export("tests/out/t3/t3_font_tw") formats("png pdf svg") dpi(320) replace
_t3_assert `=(r(n_failed) == 0)' "T3.2 bilingual twoway exported to PNG, PDF, SVG"
quietly graph save t3_font_tw "tests/out/t3/t3_font_tw.gph", replace

local tw_t1 `"`.t3_font_tw.title.text[1]'"'
local tw_s1 `"`.t3_font_tw.subtitle.text[1]'"'
graph drop t3_font_tw
quietly graph use "tests/out/t3/t3_font_tw.gph", name(t3_font_tw_re, replace)
_t3_assert `=(`"`.t3_font_tw_re.title.text[1]'"' == `"`tw_t1'"' & `"`.t3_font_tw_re.subtitle.text[1]'"' == `"`tw_s1'"')' "T3.2 GPH reload preserves exact mixed SMCL tags"
graph drop t3_font_tw_re

* Bilingual bar chart with Chinese category axis + blabel()
clear
input byte c float v
1 42.5
2 58.3
3 31.7
end
label define cl_cn 1 "东部地区" 2 "中部地区" 3 "西部地区"
label values c cl_cn
figset, style(default) palette(classic)
graph bar (asis) v, over(c) blabel(bar, format(%4.1f)) ///
    title("分类轴与柱顶数值字体核查") ytitle("均值 (%)") ///
    name(t3_font_bar, replace)
figset, polish name(t3_font_bar) font(simsun_times) ///
    export("tests/out/t3/t3_font_bar") formats("png pdf svg") dpi(320) replace
_t3_assert `=(r(n_failed) == 0)' "T3.2 bilingual category bar exported to PNG, PDF, SVG"
graph drop t3_font_bar

* =============================================================================
* T3.3 AP-12: Legend Auto-Cols, Side/Inside Preservation, Wide->Compact Drift & PDF Offset
* =============================================================================
di as text _n "--- T3.3 AP-12: Legend 2/3/4/6 items, side/inside, multi-line & scheme immunity ---"

clear
set obs 20
gen x = _n
forvalues k = 1/6 {
    gen y`k' = `k' + 0.2 * x
}

* Pure-Chinese single-line benchmarks (2-item auto, 3-item auto, 3-item explicit cols)
figset, style(wide) palette(classic)
twoway (line y1 x) (line y2 x), ///
    title("2 项纯中文单行基准（自动分列）") ///
    legend(order(1 "基准政策处理组" 2 "合成控制对照组")) ///
    name(t3_leg2_cn, replace)
figset, polish name(t3_leg2_cn) font(simsun_times) ///
    export("tests/out/t3/t3_leg2_cn") formats("pdf png") dpi(320) replace
_t3_assert `=(`.t3_leg2_cn.legend.style.rows.val' == 1 | `.t3_leg2_cn.legend.style.cols.val' == 2)' "T3.3 pure-CN 2-item auto -> 1 row"

twoway (line y1 x) (line y2 x) (line y3 x), ///
    title("3 项纯中文单行基准（自动分列）") ///
    legend(order(1 "低档位组" 2 "中档位组" 3 "高档位组")) ///
    name(t3_leg3_cn, replace)
figset, polish name(t3_leg3_cn) font(simsun_times) ///
    export("tests/out/t3/t3_leg3_cn") formats("pdf png") dpi(320) replace
_t3_assert `=(`.t3_leg3_cn.legend.style.rows.val' == 1 | `.t3_leg3_cn.legend.style.cols.val' == 3)' "T3.3 pure-CN 3-item auto -> 1 row"

twoway (line y1 x) (line y2 x) (line y3 x), ///
    title("3 项纯中文单行基准（显式 3 列）") ///
    legend(order(1 "低档位组" 2 "中档位组" 3 "高档位组")) ///
    name(t3_leg3_cn_exp, replace)
figset, polish name(t3_leg3_cn_exp) font(simsun_times) legendcols(3) ///
    export("tests/out/t3/t3_leg3_cn_exp") formats("pdf png") dpi(320) replace
_t3_assert `=(`.t3_leg3_cn_exp.legend.style.cols.val' == 3)' "T3.3 pure-CN 3-item explicit legendcols(3)"

* Multi-line legend labels (must estimate width from longest visible line, not line 1 alone)
twoway (line y1 x) (line y2 x), ///
    title("多行图例标签布局核查") ///
    legend(order(1 2) label(1 "第一组" "基准固定效应估计") label(2 "第二组" "稳健标准误对照")) ///
    name(t3_leg_multi, replace)
figset, polish name(t3_leg_multi) font(simsun_times) ///
    export("tests/out/t3/t3_leg_multi") formats("pdf png") dpi(320) replace
local ml_lines = `.t3_leg_multi.legend.plotregion1.label[1].text.arrnels'
local ml_c     = `.t3_leg_multi.legend.style.cols.val'
local ml_r     = `.t3_leg_multi.legend.style.rows.val'
_t3_assert `=(r(n_failed) == 0 & `ml_lines' == 2 & (`ml_c' >= 1 | `ml_r' >= 1))' "T3.3 multi-line legend labels polished cleanly (lines=`ml_lines', rows=`ml_r', cols=`ml_c')"

* 2-item auto vs explicit (wide)
figset, style(wide) palette(classic)
twoway (line y1 x) (line y2 x), ///
    title("2 项中英混合图例（自动分列）") ///
    legend(order(1 "基准模型 DID 估计" 2 "稳健性检验 Robust")) ///
    name(t3_leg2_auto, replace)
figset, polish name(t3_leg2_auto) font(simsun_times) ///
    export("tests/out/t3/t3_leg2_auto") formats("pdf png") dpi(320) replace
local c2_auto = `.t3_leg2_auto.legend.style.cols.val'
local r2_auto = `.t3_leg2_auto.legend.style.rows.val'
_t3_assert `=(`r2_auto' == 1 | `c2_auto' == 2)' "T3.3 2-item auto wide -> 1 row / 2 cols (rows=`r2_auto', cols=`c2_auto')"

* 3-item auto (wide)
twoway (line y1 x) (line y2 x) (line y3 x), ///
    title("3 项中英混合图例（自动分列）") ///
    legend(order(1 "低收入组 Low" 2 "中收入组 Mid" 3 "高收入组 High")) ///
    name(t3_leg3_auto, replace)
figset, polish name(t3_leg3_auto) font(simsun_times) ///
    export("tests/out/t3/t3_leg3_auto") formats("pdf png") dpi(320) replace
local c3_auto = `.t3_leg3_auto.legend.style.cols.val'
local r3_auto = `.t3_leg3_auto.legend.style.rows.val'
_t3_assert `=(`r3_auto' == 1 | `c3_auto' == 3)' "T3.3 3-item auto wide -> 1 row / 3 cols (rows=`r3_auto', cols=`c3_auto')"

* 4-item auto (default 5.55x3.60)
figset
twoway (line y1 x) (line y2 x) (line y3 x) (line y4 x), ///
    title("4 项中英混合图例（自动分列）") ///
    legend(order(1 "基准估计 DID" 2 "传统均值 Base" 3 "加权稳健 Robust" 4 "安慰剂 Placebo")) ///
    name(t3_leg4_auto, replace)
figset, polish name(t3_leg4_auto) font(simsun_times) ///
    export("tests/out/t3/t3_leg4_auto") formats("pdf png") dpi(320) replace
local c4_auto = `.t3_leg4_auto.legend.style.cols.val'
_t3_assert `=(`c4_auto' == 2)' "T3.3 4-item auto default -> 2x2 cols (got `c4_auto')"

* 6-item auto (wide)
figset, style(wide) palette(classic)
twoway (line y1 x) (line y2 x) (line y3 x) (line y4 x) (line y5 x) (line y6 x), ///
    title("6 项中英混合图例（自动分列）") ///
    legend(order(1 "序列一 S1" 2 "序列二 S2" 3 "序列三 S3" 4 "序列四 S4" 5 "序列五 S5" 6 "序列六 S6")) ///
    name(t3_leg6_auto, replace)
figset, polish name(t3_leg6_auto) font(simsun_times) ///
    export("tests/out/t3/t3_leg6_auto") formats("pdf png") dpi(320) replace
local c6_auto = `.t3_leg6_auto.legend.style.cols.val'
_t3_assert `=(`c6_auto' == 3)' "T3.3 6-item auto wide -> 3 cols (got `c6_auto')"

* Pre-placed side legend (pos(3)) polished WITHOUT legendpos() MUST stay 1 column!
twoway (line y1 x) (line y2 x) (line y3 x), ///
    title("预设右侧图例（不传 legendpos）") ///
    legend(pos(3) order(1 "序列一" 2 "序列二" 3 "序列三")) ///
    name(t3_leg_side_pre, replace)
figset, polish name(t3_leg_side_pre) font(simsun_times) ///
    export("tests/out/t3/t3_leg_side_pre") formats("pdf png") dpi(320) replace
local c_side = `.t3_leg_side_pre.legend.style.cols.val'
local pr_c1  = `.t3_leg_side_pre.cells.plotregion1.maxcol'
local lg_c0  = `.t3_leg_side_pre.cells.legend.mincol'
_t3_assert `=(`c_side' == 1 & `lg_c0' > `pr_c1')' "T3.3 pre-placed pos(3) stays right-side 1-col without legendpos() (cols=`c_side')"

* Pre-placed inside ring(0) legend polished WITHOUT legendpos() stays 1 column!
twoway (line y1 x) (line y2 x), ///
    title("预设图内图例 ring(0)") ///
    legend(pos(11) ring(0) order(1 "实验组" 2 "对照组")) ///
    name(t3_leg_inside, replace)
figset, polish name(t3_leg_inside) font(simsun_times)
local c_in = `.t3_leg_inside.legend.style.cols.val'
_t3_assert `=(`c_in' == 1)' "T3.3 pre-placed ring(0) stays compact 1-col (cols=`c_in')"

* Very long labels in compact figure MUST wrap to fewer cols instead of overflowing!
figset, style(compact) palette(classic)
twoway (line y1 x) (line y2 x), ///
    title("紧凑画布超长标签自动换行") ///
    legend(order(1 "超长标签甲：包含多维固定效应与稳健标准误估计" 2 "超长标签乙：样本剔除异常值后的对照估计结果")) ///
    name(t3_leg_long, replace)
figset, polish name(t3_leg_long) font(simsun_times) ///
    export("tests/out/t3/t3_leg_long") formats("pdf png") dpi(320) replace
local c_long = `.t3_leg_long.legend.style.cols.val'
_t3_assert `=(`c_long' == 1)' "T3.3 ultra-long 2-item compact wraps to 1 col to prevent clipping (got `c_long')"

* Wide graph polished AFTER switching c(scheme) to compact: layout must NOT drift!
figset, style(wide) palette(classic)
twoway (line y1 x) (line y2 x) (line y3 x), ///
    title("宽图免疫无关主题漂移测试") ///
    legend(order(1 "低收入组 Low" 2 "中收入组 Mid" 3 "高收入组 High")) ///
    name(t3_wide_drift, replace)
figset, style(compact) palette(cblind)
figset, polish name(t3_wide_drift) font(simsun_times) ///
    export("tests/out/t3/t3_wide_drift") formats("pdf png") dpi(320) replace
local cd_cols = `.t3_wide_drift.legend.style.cols.val'
local cd_rows = `.t3_wide_drift.legend.style.rows.val'
local cd_kxs  = `.t3_wide_drift.legend.style.key_xsize.val'
local r3_kxs  = `.t3_leg3_auto.legend.style.key_xsize.val'
_t3_assert `=(`cd_cols' == `c3_auto' & `cd_rows' == `r3_auto' & abs(`cd_kxs' - `r3_kxs') < 1e-6)' "T3.3 wide graph polished under compact scheme matches wide baseline identically"

graph drop t3_leg2_cn t3_leg3_cn t3_leg3_cn_exp t3_leg_multi t3_leg2_auto t3_leg3_auto t3_leg4_auto t3_leg6_auto t3_leg_side_pre t3_leg_inside t3_leg_long t3_wide_drift

* =============================================================================
* T3.4 AP-13: Single 6.8x3.3 @ 320 vs Combine 9.6x3.9 iscale(.83) @ 300 vs Improved Combine
* =============================================================================
di as text _n "--- T3.4 AP-13: Single vs baseline combine vs print-width-calibrated combine ---"

sysuse auto, clear

* 1) Single wide 6.8 x 3.3 in @ 320 DPI
figset, style(wide) palette(classic)
twoway (scatter price mpg if !foreign) (lfit price mpg if !foreign) ///
       (scatter price mpg if foreign)  (lfit price mpg if foreign), ///
       title("宽幅单图基准（6.8 × 3.3 英寸）") ///
       xtitle("燃油效率 mpg") ytitle("汽车售价（美元）") ///
       legend(order(1 "国产散点" 2 "国产拟合" 3 "进口散点" 4 "进口拟合")) ///
       name(t3_single_w, replace)
figset, polish name(t3_single_w) font(simsun_times) ///
    export("tests/out/t3/t3_single_68x33") formats("png pdf") dpi(320) replace
quietly graph save t3_single_w "tests/out/t3/t3_single_68x33.gph", replace

* 2) Two compact subplots polished BEFORE graph combine
figset, style(compact) palette(classic)
twoway (scatter price mpg if !foreign) (lfit price mpg if !foreign), ///
    title("(a) 国产样本") xtitle("燃油效率 mpg") ytitle("售价（美元）") ///
    legend(order(1 "观测值" 2 "线性拟合")) name(t3_sub1, replace)
figset, polish name(t3_sub1) font(simsun_times)

twoway (scatter price mpg if foreign) (lfit price mpg if foreign), ///
    title("(b) 进口样本") xtitle("燃油效率 mpg") ytitle("售价（美元）") ///
    legend(order(1 "观测值" 2 "线性拟合")) name(t3_sub2, replace)
figset, polish name(t3_sub2) font(simsun_times)

* 2a) Audit baseline combine: xsize(9.6) ysize(3.9) iscale(.83) @ 300 DPI
graph combine t3_sub1 t3_sub2, cols(2) xsize(9.6) ysize(3.9) iscale(.83) ///
    title("双面板合图基线（9.6 × 3.9，iscale 0.83）") name(t3_comb_base, replace)
figset, polish name(t3_comb_base) font(simsun_times) ///
    export("tests/out/t3/t3_comb_96x39") formats("png pdf") dpi(300) replace
quietly graph save t3_comb_base "tests/out/t3/t3_comb_96x39.gph", replace

* 2b) Calibrated horizontal combine for ~160mm (6.30in) print width: xsize(7.2) ysize(3.2) iscale(1.05)
graph combine t3_sub1 t3_sub2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) ///
    title("双面板横排校准（7.2 × 3.2，iscale 1.05）") name(t3_comb_cal_h, replace)
figset, polish name(t3_comb_cal_h) font(simsun_times) ///
    export("tests/out/t3/t3_comb_cal_h") formats("png pdf") dpi(320) replace

* 2c) Calibrated stacked combine for ~160mm (6.30in) print width: cols(1) xsize(6.3) ysize(5.6) iscale(0.60)
graph combine t3_sub1 t3_sub2, cols(1) xsize(6.3) ysize(5.6) iscale(0.60) ///
    title("双面板竖排校准（6.3 × 5.6，iscale 0.60）") name(t3_comb_cal_v, replace)
figset, polish name(t3_comb_cal_v) font(simsun_times) ///
    export("tests/out/t3/t3_comb_cal_v") formats("png pdf") dpi(320) replace

* Verify disk files survive after closing/dropping all in-memory graphs (T3 item 4)
graph drop t3_single_w t3_sub1 t3_sub2 t3_comb_base t3_comb_cal_h t3_comb_cal_v
foreach f in "tests/out/t3/t3_single_68x33.png" "tests/out/t3/t3_single_68x33.pdf" "tests/out/t3/t3_single_68x33.gph" ///
             "tests/out/t3/t3_comb_96x39.png"   "tests/out/t3/t3_comb_96x39.pdf"   "tests/out/t3/t3_comb_96x39.gph" {
    confirm file "`f'"
}
_t3_assert `=(1)' "T3.4 all disk exports survive graph drop cleanly"

* Reopen combined GPH and verify editability
quietly graph use "tests/out/t3/t3_comb_96x39.gph", name(t3_comb_re, replace)
figset, name(t3_comb_re) title("合图 GPH 重开编辑验证")
_t3_assert `=(`"`.t3_comb_re.title.text[1]'"' == "合图 GPH 重开编辑验证")' "T3.4 combined GPH reopened and edited cleanly"
graph drop t3_comb_re

quietly figset, restore
global FIGSET_CACHE_ROOT ""
capture quietly adopath - "f"
capture quietly adopath - "s"

di as result _n "ALL T3 STATA-SIDE ASSERTIONS PASSED! Next: run tests/verify_t3_artifacts.ps1 for pixel/PDF measurements."
