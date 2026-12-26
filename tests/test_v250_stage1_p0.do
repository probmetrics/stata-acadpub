*! test_v250_stage1_p0.do — Isolated Stage 1 (P0) Verification: AP-20 & AP-21
version 16.0
clear all
set more off
set seed 20261217

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "Run from repository root containing f/figset.ado"
    exit 601
}

* Snapshot host state
local _HOST_SCM "`c(scheme)'"
quietly graph set pdf
local _HOST_PDF_FF `"`r(fontface)'"'
quietly graph set svg
local _HOST_SVG_FF `"`r(fontface)'"'

adopath ++ "f"
adopath ++ "s"
discard

local outdir "tests/out/v25_stage1"
capture mkdir "tests/out"
capture mkdir "`outdir'"

global S1_PASS = 0
global S1_FAIL = 0
capture program drop _s1_assert
program define _s1_assert
    args ok msg
    if (`ok') {
        di as result `"  [PASS] `msg'"'
        global S1_PASS = $S1_PASS + 1
    }
    else {
        di as error `"  [FAIL] `msg'"'
        global S1_FAIL = $S1_FAIL + 1
    }
end

* =============================================================================
* PART A: AP-20 — Long Chinese note() / caption() & legend-to-note gap
* =============================================================================
di as result _n "=== [AP-20] Long Chinese note()/caption() & margin note ==="

sysuse auto, clear
keep if _n <= 24

* Clear any stale v250 cache first so newly generated schemes inherit updated acadfig
capture quietly figset clearcache

figset set, style(wide) palette(classic) font(simsun_times) mathitalic exportformats("png pdf") exportdpi(320)

* A1: Baseline WITHOUT note()
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("中国制造业企业绿色转型与全要素生产率动态演化" "基于 2010–2023 年全国税收调查平衡面板的准自然实验证据 (N=24)") ///
    subtitle("(a) 基准估计与异质性分析：检验 τ(x) 与 R{sup:2} 在多行标题中的表现") ///
    xtitle("企业能源利用效率指标 x（标准化得分）") ///
    ytitle("企业全要素生产率水平 y（对数值）") ///
    legend(order(1 "非试点常规制造企业（国产对照组）" 2 "绿色金融改革创新试验区企业（处理组）")) ///
    name(p0_nonote, replace)
figset polish p0_nonote
figset export p0_nonote using "`outdir'/p0_nonote", formats(png pdf) dpi(320) replace
_s1_assert `=(_rc == 0)' "A1 baseline without note exported cleanly"

* A2: Short 3-line note()
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("中国制造业企业绿色转型与全要素生产率动态演化" "基于 2010–2023 年全国税收调查平衡面板的准自然实验证据 (N=24)") ///
    subtitle("(a) 基准估计与异质性分析：检验 τ(x) 与 R{sup:2} 在多行标题中的表现") ///
    xtitle("企业能源利用效率指标 x（标准化得分）") ///
    ytitle("企业全要素生产率水平 y（对数值）") ///
    note("数据来源：第一行。" "模型设定：第二行。" "稳健性说明：第三行。") ///
    legend(order(1 "非试点常规制造企业（国产对照组）" 2 "绿色金融改革创新试验区企业（处理组）")) ///
    name(p0_shortnote, replace)
figset polish p0_shortnote
figset export p0_shortnote using "`outdir'/p0_shortnote", formats(png pdf) dpi(320) replace
_s1_assert `=(_rc == 0)' "A2 short 3-line note exported cleanly"

* A3: 52-char 3-line long Chinese note() (exact _probe_iso_longnote failure case!)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("中国制造业企业绿色转型与全要素生产率动态演化" "基于 2010–2023 年全国税收调查平衡面板的准自然实验证据 (N=24)") ///
    subtitle("(a) 基准估计与异质性分析：检验 τ(x) 与 R{sup:2} 在多行标题中的表现" "含负号 −5.2% / -3.1% 与手工 {bf:加粗强调} 及 {it:斜体保留}") ///
    xtitle("企业能源利用效率指标 x（标准化得分）") ///
    ytitle("企业全要素生产率水平 y（对数值）") ///
    note("数据来源：模拟测试面板数据集（2010–2023 年），样本剔除金融业及核心财务指标缺失观测。" ///
         "模型设定：控制企业固定效应与省份×年份交互固定效应，标准误在城市层面聚类；显著性水平 * p<0.1, ** p<0.05, *** p<0.01。" ///
         "稳健性说明：保留单字母斜体 x 与 R{sup:2}，同时保持 DID、TWFE、ATT 等缩写正体。") ///
    legend(order(1 "非试点常规制造企业（国产对照组）" 2 "绿色金融改革创新试验区企业（处理组）")) ///
    name(p0_longnote, replace)
figset polish p0_longnote
figset export p0_longnote using "`outdir'/p0_longnote", formats(png pdf) dpi(320) replace
_s1_assert `=(_rc == 0)' "A3 52-char 3-line academic Chinese note exported cleanly"

* A4: Extreme 65-char single-line note() boundary probe
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    xtitle("企业能源利用效率指标 x（标准化得分）") ///
    ytitle("企业全要素生产率水平 y（对数值）") ///
    note("极端边界测试：本行包含超过六十个中文字符的连续学术说明用于检验跨列脚注在无手动折行条件下的左轴稳定性与画布边界表现，控制企业与年份双向固定效应。") ///
    legend(order(1 "非试点常规制造企业（国产对照组）" 2 "绿色金融改革创新试验区企业（处理组）")) ///
    name(p0_extreme65, replace)
figset polish p0_extreme65
figset export p0_extreme65 using "`outdir'/p0_extreme65", formats(png pdf) dpi(320) replace
_s1_assert `=(_rc == 0)' "A4 65-char single-line note boundary exported cleanly"

* A5: Dual-Y with long 3-line Chinese note()
clear
set obs 10
gen int yr = 2014 + _n
gen double y1 = 1000 + 250*_n
gen double y2 = 10 + 2.5*_n
twoway (line y1 yr, yaxis(1)) (line y2 yr, yaxis(2)), ///
    ylabel(0(1000)4000, format(%6.0fc) axis(1)) ylabel(10(10)40, axis(2)) ///
    ytitle("财政专项支出规模（万元，左轴）", axis(1)) ///
    ytitle("企业研发投入强度（%，右轴）", axis(2)) ///
    xtitle("财政年度") ///
    note("数据来源：模拟双轴面板数据集（2015–2024 年），控制省份与年份双向固定效应并聚类标准误至地级市层面。" ///
         "稳健性说明：左轴为水平规模值，右轴为研发投入强度占比，未手写 axis(2) nogrid 以同步核验默认网格行为。") ///
    legend(order(1 "财政专项支出规模（左）" 2 "企业研发投入强度（右）")) ///
    name(p0_dualy_note, replace)
figset polish p0_dualy_note
figset export p0_dualy_note using "`outdir'/p0_dualy_note", formats(png pdf) dpi(320) replace
_s1_assert `=(_rc == 0)' "A5 dual-Y with long Chinese note exported cleanly"

* =============================================================================
* PART B: AP-21 — figset check detects hbargraph_g (standalone & inside combine)
* =============================================================================
di as result _n "=== [AP-21] figset check hbargraph_g grayscale verification ==="

clear
input byte cid float(v1 v2 v3)
1 42.8 36.5 28.4
2 56.3 48.9 35.1
3 38.4 31.2 24.7
4 49.7 44.1 33.8
end
label define cid_l 1 "长三角一体化高质量发展示范区" 2 "粤港澳大湾区科技创新协同试点" 3 "京津冀协同发展重点产业承接区" 4 "成渝地区双城经济圈先进制造业"
label values cid cid_l

* B1: 2-series cblind hbar -> must detect n_bar_series=2 & min_gap ~= 24.794 (no warning)
figset set, style(wide) palette(cblind) font(simsun_times) nomathitalic
graph hbar (asis) v1 v2, over(cid) ///
    ytitle("政策实施后全要素生产率增幅 (%)") ///
    note("数据来源：模拟测试数据，检验横向柱图附带长中文图注与 hbargraph_g 灰度检测。") ///
    legend(order(1 "2018–2020 年实施初期" 2 "2021–2023 年深化阶段")) ///
    name(p1_hbar_ok, replace)
figset polish p1_hbar_ok
figset export p1_hbar_ok using "`outdir'/p1_hbar_ok", formats(png pdf gph) dpi(320) replace
figset check p1_hbar_ok using "`outdir'/p1_hbar_ok", printwidth(160) minfontsize(7)
_s1_assert `=("`r(graph_class)'" == "hbargraph_g")' "B1 graph_class == hbargraph_g (got `r(graph_class)')"
_s1_assert `=(r(n_bar_series) == 2)' "B1 hbar n_bar_series == 2 (got `=r(n_bar_series)')"
_s1_assert `=(r(bar_gray_min_gap) >= 50.0 & r(bar_lstar_min_gap) >= 15.0)' "B1 hbar cblind 2-series gap >= 50 / dL* >= 15 (got gap=`=r(bar_gray_min_gap)', dL*=`=r(bar_lstar_min_gap)')"
_s1_assert `=(strpos("`r(warning_items)'", "bar_grayscale_collision") == 0)' "B1 no false grayscale collision warning"

* B2: 3-series hbar with intentional grayscale collision (bar1 gray~108.9 vs bar2 gray~118.2 -> gap ~9.3 < 15)
graph hbar (asis) v1 v2 v3, over(cid) ///
    bar(1, fcolor("60 120 180") lcolor("40 80 120")) ///
    bar(2, fcolor("190 95 75")  lcolor("130 60 50")) ///
    bar(3, fcolor("40 165 140") lcolor("25 110 95")) ///
    ytitle("碰撞测试指标 (%)") ///
    legend(order(1 "组一" 2 "组二" 3 "组三")) ///
    name(p1_hbar_col, replace)
figset polish p1_hbar_col
figset check p1_hbar_col
_s1_assert `=("`r(graph_class)'" == "hbargraph_g")' "B2 colliding hbar graph_class == hbargraph_g"
_s1_assert `=(r(n_bar_series) == 3)' "B2 colliding hbar n_bar_series == 3 (got `=r(n_bar_series)')"
_s1_assert `=(r(bar_gray_min_gap) < 15)' "B2 colliding hbar min_gap < 15 (got `=r(bar_gray_min_gap)')"
_s1_assert `=("`r(status)'" == "warn")' "B2 colliding hbar status == warn (got `r(status)')"
_s1_assert `=(strpos("`r(warning_items)'", "bar_grayscale_collision") > 0)' "B2 bar_grayscale_collision raised (`r(warning_items)')"

* B3: combinegraph_g containing scatter subplot + colliding hbargraph_g subplot
preserve
clear
set obs 20
gen x = _n
gen y = 2 + 0.5*x
twoway (scatter y x), title("(a) 散点子图") xtitle("x") ytitle("y") name(p1_sub_sc, replace)
figset polish p1_sub_sc
restore
graph combine p1_sub_sc p1_hbar_col, cols(2) xsize(7.2) ysize(3.5) iscale(0.85) ///
    title("含横向柱图子面板的合图灰度检查") name(p1_comb_hbar, replace)
figset polish p1_comb_hbar
figset check p1_comb_hbar
_s1_assert `=("`r(graph_class)'" == "combinegraph_g")' "B3 combine graph_class == combinegraph_g"
_s1_assert `=(r(n_bar_series) == 3)' "B3 combine detected child hbar n_bar_series == 3 (got `=r(n_bar_series)')"
_s1_assert `=(r(bar_gray_min_gap) < 15)' "B3 combine detected child hbar min_gap < 15 (got `=r(bar_gray_min_gap)')"
_s1_assert `=(strpos("`r(warning_items)'", "bar_grayscale_collision") > 0)' "B3 combine raised bar_grayscale_collision (`r(warning_items)')"

* Cleanup & verify zero host contamination
graph drop _all
capture quietly figset restore
if "`_HOST_SCM'" != "" & "`c(scheme)'" != "`_HOST_SCM'" {
    capture set scheme `_HOST_SCM'
}
capture quietly adopath - "f"
capture quietly adopath - "s"

quietly graph set pdf
local _POST_PDF_FF `"`r(fontface)'"'
quietly graph set svg
local _POST_SVG_FF `"`r(fontface)'"'
local _host_ok = (`"`_POST_PDF_FF'"' == `"`_HOST_PDF_FF'"' & `"`_POST_SVG_FF'"' == `"`_HOST_SVG_FF'"')
_s1_assert `_host_ok' "Host PDF/SVG device fonts completely intact"

local _np = $S1_PASS
local _nf = $S1_FAIL
global S1_PASS ""
global S1_FAIL ""

di as result _n "======================================================================"
di as result "STAGE 1 (P0) SUMMARY: PASS = `_np' | FAIL = `_nf'"
di as result "======================================================================"
if `_nf' > 0 {
    exit 9
}
