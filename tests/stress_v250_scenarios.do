*! stress_v250_scenarios.do — Empirical Stress-Test Suite for acadpub v2.4.0 -> v2.5.0 Audit
* Covers 5 high-frequency applied-economics scenarios across 19 real figures:
*   S1: coefplot 1.8.8 (event study, multi-model horizontal long CN labels, faceted byopts)
*   S2: binscatter 7.02 (basic, 3-group long CN labels, RD discontinuity vs savedata+figset colors)
*   S3: Dual-Y axes (histogram+lpoly, 2x2 cblind time series, bar+connected with bwcheck)
*   S4: Multi-panel graph combine & grc1leg2 (2x2 mixed, grc1leg2 shared legend, 1x3 wide, unpolished-subplot probe)
*   S5: Long Chinese labels (long category bar vs hbar, ultra-long 2/3/4-item legend stress, multi-line academic notes)
*
* Writes all outputs to gitignored tests/out/v25_stress/ (PNG, PDF, GPH + structured CSV log).
* Restores host Stata session state cleanly on exit.

version 16.0
clear all
set more off
set seed 20261217

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "stress_v250 error: run from repository root containing f/figset.ado"
    exit 601
}

* Snapshot host state for clean restoration
local _HOST_SCM "`c(scheme)'"
quietly graph set pdf
local _HOST_PDF_FF `"`r(fontface)'"'
quietly graph set svg
local _HOST_SVG_FF `"`r(fontface)'"'

adopath ++ "f"
adopath ++ "s"
discard

local outdir "tests/out/v25_stress"
capture mkdir "tests/out"
capture mkdir "`outdir'"

* Structured run log CSV
local logcsv "`outdir'/stress_run_summary.csv"
capture erase "`logcsv'"
file open fh_log using "`logcsv'", write replace
file write fh_log "case_id,module,plot_rc,polish_rc,export_rc,check_rc,check_status,n_warn,n_unch,warn_items,unch_items,decl_x,decl_y,chk_pdf_min_pt,chk_scaled160_pt,chk_bar_gap,n_proc,n_skip,n_fail,notes" _n
file close fh_log

capture program drop _s25_log
program define _s25_log
    args cid mod prc porc erc crc cstat nw nu witems uitems dx dy fmin s160 bgap np ns nf note
    local outdir "tests/out/v25_stress"
    file open fh_log using "`outdir'/stress_run_summary.csv", write append
    file write fh_log `"`cid',`mod',`prc',`porc',`erc',`crc',`cstat',`nw',`nu',"`witems'","`uitems'",`dx',`dy',`fmin',`s160',`bgap',`np',`ns',`nf',"`note'""' _n
    file close fh_log
end

capture program drop _s25_run_tail
program define _s25_run_tail
    args cid mod grname do_bw note
    local outdir "tests/out/v25_stress"
    local stem "`outdir'/`cid'"

    capture noisily figset polish `grname'
    local porc = _rc
    local np = cond(`porc' == 0, r(n_processed), -1)
    local ns = cond(`porc' == 0, r(n_skipped),   -1)
    local nf = cond(`porc' == 0, r(n_failed),    -1)

    local bwopt = cond("`do_bw'" == "1", "bwcheck", "")
    capture noisily figset export `grname' using "`stem'", formats(png pdf gph) dpi(320) `bwopt' replace
    local erc = _rc

    local crc = -1
    local cstat "err"
    local nw = -1
    local nu = -1
    local witems ""
    local uitems ""
    local dx = .
    local dy = .
    local fmin = .
    local s160 = .
    local bgap = .
    if `erc' == 0 {
        capture noisily figset check `grname' using "`stem'", printwidth(160) minfontsize(7)
        local crc = _rc
        if `crc' == 0 {
            local cstat  "`r(status)'"
            local nw     = r(n_warnings)
            local nu     = r(n_unchecked)
            local witems "`r(warning_items)'"
            local uitems "`r(unchecked_items)'"
            capture local dx   = r(declared_xsize)
            capture local dy   = r(declared_ysize)
            capture local fmin = r(pdf_min_font_pt)
            capture local s160 = r(scaled_min_font_pt)
            capture local bgap = r(bar_gray_min_gap)
        }
    }
    _s25_log "`cid'" "`mod'" "0" "`porc'" "`erc'" "`crc'" "`cstat'" "`nw'" "`nu'" "`witems'" "`uitems'" "`dx'" "`dy'" "`fmin'" "`s160'" "`bgap'" "`np'" "`ns'" "`nf'" "`note'"
end

di as result _n "======================================================================"
di as result "ACADPUB v2.4.0 -> v2.5.0 EMPIRICAL STRESS TEST (19 SCENARIOS)"
di as result "Stata `c(stata_version)' | OS `c(os)' | `c(current_date)' `c(current_time)'"
di as result "======================================================================"

* =============================================================================
* Synthetic Empirical Panel Dataset (Deterministic, Zero External Data)
* =============================================================================
clear
set obs 2400
gen int id = ceil(_n / 8)
bysort id: gen int t = _n - 4
gen byte region = mod(id, 3) + 1
label define reg_lbl ///
    1 "数字经济核心产业重点扶持示范区" ///
    2 "传统制造业转型升级试点城市" ///
    3 "一般非试点对照组地区"
label values region reg_lbl

gen byte treated = (region == 1)
gen double x_rd = runiform(-25, 25)
gen double cov1 = rnormal(10, 3)
gen double cov2 = rnormal(0, 1)
gen double y_event = 2.0 + 0.35*cov1 - 0.25*cov2 ///
    + cond(treated==1 & t>=0, 0.18 + 0.11*t - 0.008*t^2, 0) ///
    + cond(treated==1 & t<0, 0.015*t, 0) + rnormal(0, 0.9)
gen double y_bin = 12 + 0.45*x_rd - 0.008*x_rd^2 + 3.2*(x_rd>=0) ///
    + 2.5*(region==1) - 1.4*(region==2) + 0.6*cov1 + rnormal(0, 3.0)

* Event-time indicators (base t = -1 -> k = 3)
gen int k = t + 4
forvalues j = 1/8 {
    gen byte tr_k`j' = (treated == 1 & k == `j')
}
label var tr_k1 "t = -3"
label var tr_k2 "t = -2"
label var tr_k3 "t = -1 (基期)"
label var tr_k4 "t = 0"
label var tr_k5 "t = +1"
label var tr_k6 "t = +2"
label var tr_k7 "t = +3"
label var tr_k8 "t = +4"

* Policy/firm covariates with long Chinese labels for multi-model horizontal coefplot
gen double pol_rd   = rnormal(0, 1)
gen double pol_env  = rnormal(0, 1)
gen double pol_tfp  = rnormal(0, 1)
gen double pol_fin  = rnormal(0, 1)
gen double pol_dig  = rnormal(0, 1)
label var pol_rd  "高新技术企业研发费用加计扣除政策冲击"
label var pol_env "营商环境综合指数（省级面板标准化得分）"
label var pol_tfp "制造业全要素生产率对数 ln(TFP)"
label var pol_fin "数字普惠金融县域覆盖广度指数"
label var pol_dig "工业互联网与智能制造示范项目虚拟变量"

gen double y_firm = 1.5 + 0.42*pol_rd + 0.28*pol_env + 0.55*pol_tfp - 0.19*pol_fin + 0.34*pol_dig + 0.2*cov1 + rnormal(0, 1.2)
gen double y_firm_sub = y_firm + 0.12*pol_rd - 0.08*pol_fin + rnormal(0, 0.4)
gen double y_firm_rob = y_firm - 0.05*pol_tfp + 0.10*pol_dig + rnormal(0, 0.5)

tempfile panel_dta
save "`panel_dta'", replace

* =============================================================================
* MODULE S1: coefplot 1.8.8 Stress Scenarios
* =============================================================================
di as result _n "--- [S1] coefplot 1.8.8 Scenarios ---"

* S1a: DID Event Study (vertical, rcap CI, omitted base, preset(journal_cn))
figset set, preset(journal_cn)
eststo clear
quietly regress y_event tr_k1 tr_k2 tr_k4 tr_k5 tr_k6 tr_k7 tr_k8 cov1 cov2 i.k
eststo m_ev1
quietly regress y_event tr_k1 tr_k2 tr_k4 tr_k5 tr_k6 tr_k7 tr_k8 cov1 cov2 i.k if region != 2
eststo m_ev2

coefplot (m_ev1, label("全样本双向固定效应 (TWFE)")) ///
         (m_ev2, label("剔除过渡试点子样本对照")), ///
    keep(tr_k1 tr_k2 tr_k4 tr_k5 tr_k6 tr_k7 tr_k8) ///
    vertical yline(0, lpattern(dash)) ///
    xline(2.5, lpattern(shortdash)) ///
    ciopts(recast(rcap)) ///
    coeflabels(tr_k1="-3" tr_k2="-2" tr_k4="0" tr_k5="+1" tr_k6="+2" tr_k7="+3" tr_k8="+4") ///
    title("(a) coefplot 动态事件研究与平行趋势检验 (N=2,400)") ///
    xtitle("政策冲击相对期数 t（基期 t = −1）") ///
    ytitle("平均处理效应估计值 τ(t)") ///
    name(s1a_ev, replace)
_s25_run_tail "s1a_coefplot_event" "S1_coefplot" "s1a_ev" "0" "coefplot vertical 2-model event study"

* S1b: Multi-model horizontal coefplot with long Chinese coef labels & dual 90/95 CI
eststo clear
quietly regress y_firm     pol_rd pol_env pol_tfp pol_fin pol_dig cov1
eststo m_h1
quietly regress y_firm_sub pol_rd pol_env pol_tfp pol_fin pol_dig cov1 cov2
eststo m_h2
quietly regress y_firm_rob pol_rd pol_env pol_tfp pol_fin pol_dig cov1 cov2 i.region
eststo m_h3

figset set, style(wide) palette(cblind) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
coefplot (m_h1, label("基准双向固定效应模型 (TWFE)")) ///
         (m_h2, label("控制省份-年份交互趋势项")) ///
         (m_h3, label("剔除直辖市与极端值稳健性")), ///
    keep(pol_rd pol_env pol_tfp pol_fin pol_dig) ///
    xline(0, lpattern(dash)) ///
    levels(95 90) ciopts(recast(rcap rspike)) ///
    title("(b) coefplot 多模型横向系数对比与中文长变量标签") ///
    xtitle("标准化回归系数估计值与 90%/95% 置信区间") ///
    name(s1b_hz, replace)
_s25_run_tail "s1b_coefplot_multi_horiz" "S1_coefplot" "s1b_hz" "0" "coefplot horizontal 3-model long CN labels + dual CI"

* S1c: Faceted coefplot via byopts(cols(2))
figset set, style(wide) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
coefplot (m_h1, label("基准估计")) , bylabel("东部发达省份子样本 (N=1,200)") ///
      || (m_h2, label("稳健估计")) , bylabel("中西部欠发达省份子样本 (N=1,200)") ///
      || , keep(pol_rd pol_env pol_tfp pol_fin pol_dig) ///
           coeflabels(pol_rd="研发加计扣除" pol_env="营商环境得分" pol_tfp="全要素生产率" pol_fin="数字普惠金融" pol_dig="智能制造示范") ///
           xline(0, lpattern(dash)) ciopts(recast(rcap)) ///
           byopts(cols(2) title("(c) coefplot 分面子样本异质性检验") note("注：误差棒表示 95% 置信区间，标准误聚类至企业层面。")) ///
           name(s1c_by, replace)
_s25_run_tail "s1c_coefplot_byopts" "S1_coefplot" "s1c_by" "0" "coefplot byopts(cols(2)) faceted"

* =============================================================================
* MODULE S2: binscatter 7.02 Stress Scenarios
* =============================================================================
di as result _n "--- [S2] binscatter 7.02 Scenarios ---"
use "`panel_dta'", clear

* S2a: Basic binscatter with controls & lfit
figset set, preset(journal_cn)
binscatter y_bin x_rd, controls(cov1 cov2) nquantiles(20) linetype(lfit) ///
    title("(a) binscatter 基础分箱散点图（控制协变量）") ///
    xtitle("政策门槛驱动变量 x") ytitle("结果变量条件均值 y") ///
    name(s2a_bs, replace)
_s25_run_tail "s2a_binscatter_basic" "S2_binscatter" "s2a_bs" "0" "binscatter basic lfit under acadpub"

* S2b: Grouped binscatter by(region) with 3 long Chinese value labels + qfit
figset set, style(wide) palette(cblind) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
binscatter y_bin x_rd, by(region) controls(cov1) nquantiles(18) linetype(qfit) ///
    title("(b) binscatter 分组二次拟合与中文长图例标签") ///
    xtitle("政策门槛驱动变量 x") ytitle("企业绩效指标 y") ///
    name(s2b_by, replace)
_s25_run_tail "s2b_binscatter_by_longcn" "S2_binscatter" "s2b_by" "0" "binscatter by(region) 3 long CN labels"

* S2c: RD binscatter (rd(0))
figset set, style(wide) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
binscatter y_bin x_rd, rd(0) nquantiles(24) linetype(qfit) ///
    title("(c) binscatter 断点回归图 rd(0)（默认内部配色）") ///
    xtitle("相对断点距离 x（阈值 x = 0）") ytitle("条件期望产出 y") ///
    name(s2c_rd, replace)
_s25_run_tail "s2c_binscatter_rd" "S2_binscatter" "s2c_rd" "0" "binscatter rd(0) native colors check"

* S2d: binscatter2 0.91 with absorb() + by(region) 3 long CN labels
figset set, style(wide) palette(cblind) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
capture noisily binscatter2 y_bin x_rd, by(region) absorb(t) nquantiles(18) linetype(qfit) ///
    title("(d) binscatter2 分组固定效应拟合与中文长图例") ///
    xtitle("政策门槛驱动变量 x") ytitle("残差化产出 y") ///
    name(s2d_bs2, replace)
local bs2_rc = _rc
if `bs2_rc' == 0 {
    _s25_run_tail "s2d_binscatter2_by" "S2_binscatter" "s2d_bs2" "0" "binscatter2 0.91 by(region) absorb(t)"
}
else {
    _s25_log "s2d_binscatter2_by" "S2_binscatter" "`bs2_rc'" "-1" "-1" "-1" "plot_err" "-1" "-1" "" "" "." "." "." "." "." "-1" "-1" "-1" "binscatter2 failed"
}

* S2e: binsreg 2.2 (Cattaneo et al. AER) with cb(3 3) ci(3 3) line(3 3) by(region)
figset set, style(wide) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
capture noisily binsreg y_bin x_rd cov1, by(region) ci(3 3) cb(3 3) line(3 3) ///
    plotxrange(-24 24) ///
    title("(e) binsreg 分组条件期望、置信区间与一致置信带") ///
    xtitle("政策门槛驱动变量 x") ytitle("条件期望估计 E[y|x]") ///
    name(s2e_breg, replace)
local breg_rc = _rc
if `breg_rc' == 0 {
    _s25_run_tail "s2e_binsreg_cb_ci" "S2_binscatter" "s2e_breg" "0" "binsreg 2.2 by(region) ci+cb+line"
}
else {
    _s25_log "s2e_binsreg_cb_ci" "S2_binscatter" "`breg_rc'" "-1" "-1" "-1" "plot_err" "-1" "-1" "" "" "." "." "." "." "." "-1" "-1" "-1" "binsreg failed"
}

* =============================================================================
* MODULE S3: Dual-Y Axis (yaxis(1 2)) Stress Scenarios
* =============================================================================
di as result _n "--- [S3] Dual-Y Axis Scenarios ---"
use "`panel_dta'", clear

* S3a: Histogram (yaxis 1) + lpoly (yaxis 2) with long Chinese titles on BOTH Y axes
figset set, preset(journal_cn) histstyle(crisp)
twoway ///
    (histogram x_rd, width(2) fraction yaxis(1)) ///
    (lpoly y_bin x_rd, bwidth(4.5) pstyle(p2) lpattern(solid) lwidth(0.55) yaxis(2)), ///
    xlabel(-25(5)25) ylabel(0(0.02)0.08, format(%4.2f) axis(1)) ylabel(0(5)25, axis(2) nogrid) ///
    ytitle("样本企业有效观测分布密度占比（%）", axis(1)) ///
    ytitle("政策冲击后全要素生产率核拟合均值 τ(x)", axis(2)) ///
    xtitle("政策门槛驱动变量 x") ///
    title("(a) 双 Y 轴：细边框直方图与核回归拟合（中文长双轴标题）") ///
    legend(order(1 "样本分布直方图（左轴）" 2 "局部多项式核拟合均值（右轴）")) ///
    name(s3a_dy1, replace)
_s25_run_tail "s3a_dualy_hist_line" "S3_dualy" "s3a_dy1" "0" "dual-Y histogram + lpoly long CN titles"

* S3b: Dual-Y multi-line (2 left + 2 right, palette(cblind), right axis WITHOUT nogrid to stress-test grid clash)
clear
set obs 16
gen int yr = 2009 + _n
gen double gdp_tr = 6.2 + 0.35*_n + 0.4*sin(_n)
gen double gdp_ct = 5.8 + 0.22*_n + 0.3*cos(_n)
gen double shr_tr = 18 + 2.4*_n - 0.05*_n^2
gen double shr_ct = 16 + 1.1*_n

figset set, style(wide) palette(cblind) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
twoway ///
    (connected gdp_tr yr, yaxis(1)) ///
    (connected gdp_ct yr, yaxis(1)) ///
    (connected shr_tr yr, yaxis(2)) ///
    (connected shr_ct yr, yaxis(2)), ///
    xlabel(2010(2)2024) ///
    ylabel(6(2)14, axis(1)) ylabel(15(10)45, axis(2) nogrid) ///
    ytitle("人均产出水平（万元，左轴）", axis(1)) ///
    ytitle("数字经济核心产业占比（%，右轴）", axis(2)) ///
    xtitle("年份 t") ///
    title("(b) 双 Y 轴四曲线趋势对照（左轴水平值 × 右轴占比）") ///
    legend(order(1 "示范区人均产出（左）" 2 "对照组人均产出（左）" 3 "示范区产业占比（右）" 4 "对照组产业占比（右）")) ///
    name(s3b_dy2, replace)
_s25_run_tail "s3b_dualy_lines_cblind" "S3_dualy" "s3b_dy2" "0" "dual-Y 4-line cblind with long CN titles & legend"

* S3c: Dual-Y bar (yaxis 1) + connected line (yaxis 2) with bwcheck
clear
set obs 8
gen int yr = 2016 + _n
gen double vol1 = 35 + 6*_n
gen double vol2 = 22 + 3*_n
gen double rate = 4.2 + 0.55*_n - 0.03*_n^2

figset set, style(wide) palette(cblind) barstyle(categorical) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
gen double yr_l = yr - 0.18
gen double yr_r = yr + 0.18
twoway ///
    (bar vol1 yr_l, barwidth(0.34) yaxis(1)) ///
    (bar vol2 yr_r, barwidth(0.34) yaxis(1)) ///
    (connected rate yr, pstyle(p3) yaxis(2)), ///
    xlabel(2017(1)2024) ylabel(0(20)100, axis(1)) ylabel(3(1)8, axis(2) nogrid) ///
    ytitle("财政专项补贴支出规模（亿元，左轴）", axis(1)) ///
    ytitle("企业平均研发投入强度（%，右轴）", axis(2)) ///
    xtitle("财政年度") ///
    title("(c) 双 Y 轴柱线组合图与黑白灰度核验") ///
    legend(order(1 "中央财政直达资金（左）" 2 "地方配套补贴资金（左）" 3 "企业研发投入强度（右）")) ///
    name(s3c_dy3, replace)
_s25_run_tail "s3c_dualy_bar_line" "S3_dualy" "s3c_dy3" "1" "dual-Y twoway bar + connected + bwcheck"

* =============================================================================
* MODULE S4: Multi-Panel graph combine & grc1leg2 Stress Scenarios
* =============================================================================
di as result _n "--- [S4] Multi-Panel graph combine & grc1leg2 Scenarios ---"
use "`panel_dta'", clear

* Re-store event study estimates for Sub A (S1b cleared earlier eststo slots)
eststo clear
quietly regress y_event tr_k1 tr_k2 tr_k4 tr_k5 tr_k6 tr_k7 tr_k8 cov1 cov2 i.k
eststo m_ev1
quietly regress y_event tr_k1 tr_k2 tr_k4 tr_k5 tr_k6 tr_k7 tr_k8 cov1 cov2 i.k if region != 2
eststo m_ev2

* Build 4 compact pre-polished heterogeneous subplots
figset set, style(compact) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)

* Sub A: coefplot event study
coefplot (m_ev1, label("全样本 TWFE")) (m_ev2, label("稳健子样本")), ///
    keep(tr_k1 tr_k2 tr_k4 tr_k5 tr_k6 tr_k7 tr_k8) vertical yline(0, lpattern(dash)) ///
    ciopts(recast(rcap)) ///
    coeflabels(tr_k1="-3" tr_k2="-2" tr_k4="0" tr_k5="+1" tr_k6="+2" tr_k7="+3" tr_k8="+4") ///
    title("(a) 动态事件研究") xtitle("相对期数 t") ytitle("处理效应 τ(t)") ///
    name(sub4_a, replace)
figset polish sub4_a, legendcols(2)

* Sub B: binscatter
binscatter y_bin x_rd, rd(0) nquantiles(18) linetype(qfit) ///
    title("(b) 断点分箱散点") xtitle("驱动变量 x") ytitle("条件均值 y") ///
    name(sub4_b, replace)
figset polish sub4_b

* Sub C: dual-Y
twoway (histogram x_rd, width(3) fraction yaxis(1)) ///
       (lpoly y_bin x_rd, bwidth(5) pstyle(p2) lpattern(solid) lwidth(0.55) yaxis(2)), ///
    ylabel(0(0.03)0.12, format(%4.2f) axis(1)) ylabel(0(8)24, axis(2) nogrid) ///
    ytitle("样本占比", axis(1)) ytitle("拟合均值", axis(2)) xtitle("变量 x") ///
    title("(c) 双 Y 轴分布与拟合") legend(order(1 "分布" 2 "拟合")) ///
    name(sub4_c, replace)
figset polish sub4_c, legendcols(2)

* Sub D: barstyle(diverging) grouped bar
preserve
clear
input byte g float(v1 v2 v3)
1 68.4 14.2 17.4
2 24.5 52.1 23.4
3 19.2 18.6 62.2
end
label define gl4 1 "低档" 2 "中档" 3 "高档"
label values g gl4
figset set, style(compact) palette(classic) barstyle(diverging) font(simsun_times) mathitalic
graph bar (asis) v1 v2 v3, over(g) blabel(bar, format(%4.1f) size(vsmall)) ///
    ytitle("占比 (%)") title("(d) 三分类语义分歧柱图") ///
    legend(order(1 "改善" 2 "中性" 3 "恶化")) name(sub4_d, replace)
figset polish sub4_d, legendcols(3)
restore

* S4a: 2x2 heterogeneous combine (7.2 x 5.4 in, iscale 0.68)
figset set, style(wide) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
graph combine sub4_a sub4_b sub4_c sub4_d, cols(2) xsize(7.2) ysize(5.4) iscale(0.68) ///
    title("多图型 2×2 组合面板：事件研究、断点散点、双 Y 轴与分歧柱图") ///
    note("注：四幅子图均在拼图前执行 figset polish；版心示范宽 160 mm。") ///
    name(s4a_2x2, replace)
_s25_run_tail "s4a_combine_2x2_mixed" "S4_combine" "s4a_2x2" "0" "2x2 mixed combine (coefplot+binscatter+dualY+diverging bar)"

* S4b: grc1leg2 shared legend (1x2 horizontal)
figset set, style(compact) palette(cblind) font(simsun_times) mathitalic
twoway (scatter y_bin x_rd if region==1 & _n<=180) (lfit y_bin x_rd if region==1 & _n<=180) ///
       (scatter y_bin x_rd if region==3 & _n<=180) (lfit y_bin x_rd if region==3 & _n<=180), ///
    title("(a) 基准样本期 (2015–2018)") xtitle("驱动变量 x") ytitle("产出 y") ///
    legend(order(1 "重点扶持示范区观测" 2 "示范区拟合线" 3 "一般对照组观测" 4 "对照组拟合线") cols(2)) ///
    name(sub4_l1, replace)
figset polish sub4_l1, legendcols(2)

twoway (scatter y_bin x_rd if region==1 & _n>180 & _n<=360) (lfit y_bin x_rd if region==1 & _n>180 & _n<=360) ///
       (scatter y_bin x_rd if region==3 & _n>180 & _n<=360) (lfit y_bin x_rd if region==3 & _n>180 & _n<=360), ///
    title("(b) 政策深化期 (2019–2022)") xtitle("驱动变量 x") ytitle("产出 y") ///
    legend(order(1 "重点扶持示范区观测" 2 "示范区拟合线" 3 "一般对照组观测" 4 "对照组拟合线") cols(2)) ///
    name(sub4_l2, replace)
figset polish sub4_l2, legendcols(2)

capture noisily grc1leg2 sub4_l1 sub4_l2, legendfrom(sub4_l1) cols(2) xsize(7.2) ysize(3.5) iscale(0.95) ///
    title("grc1leg2 共享底端图例双面板合图") name(s4b_grc, replace)
local grc_rc = _rc
if `grc_rc' == 0 {
    _s25_run_tail "s4b_grc1leg2_shared" "S4_combine" "s4b_grc" "0" "grc1leg2 1x2 shared legend"
}
else {
    _s25_log "s4b_grc1leg2_shared" "S4_combine" "`grc_rc'" "-1" "-1" "-1" "plot_err" "-1" "-1" "" "" "." "." "." "." "." "-1" "-1" "-1" "grc1leg2 failed"
}

* S4c: 1x3 horizontal 3-panel combine (classic Chinese journal 3-outcome panel)
twoway (connected y_event t if id==1) (connected y_event t if id==2), ///
    title("(a) 产出增长") xtitle("期数 t") ytitle("效应") legend(order(1 "处理" 2 "对照")) name(sub4_3a, replace)
figset polish sub4_3a, legendcols(2)
twoway (connected y_event t if id==3) (connected y_event t if id==4), ///
    title("(b) 研发投入") xtitle("期数 t") ytitle("效应") legend(order(1 "处理" 2 "对照")) name(sub4_3b, replace)
figset polish sub4_3b, legendcols(2)
twoway (connected y_event t if id==5) (connected y_event t if id==6), ///
    title("(c) 就业吸纳") xtitle("期数 t") ytitle("效应") legend(order(1 "处理" 2 "对照")) name(sub4_3c, replace)
figset polish sub4_3c, legendcols(2)

graph combine sub4_3a sub4_3b sub4_3c, cols(3) xsize(8.4) ysize(3.0) iscale(0.95) ///
    title("三面板横排合图（8.4 × 3.0，160 mm 版宽压缩风险测试）") name(s4c_1x3, replace)
_s25_run_tail "s4c_combine_1x3_wide" "S4_combine" "s4c_1x3" "0" "1x3 horizontal combine font-shrink stress"

* S4d: Deliberately UNPOLISHED subplots combined, then polished ONLY on outer combinegraph_g
twoway (scatter y_bin x_rd if region==1 & _n<=150) (scatter y_bin x_rd if region==3 & _n<=150), ///
    title("(a) 未预先润色子图一") xtitle("变量 x") ytitle("指标 y") ///
    legend(order(1 "重点扶持示范区" 2 "一般对照组地区")) name(sub4_raw1, replace)
twoway (scatter y_bin x_rd if region==2 & _n<=150) (scatter y_bin x_rd if region==3 & _n<=150), ///
    title("(b) 未预先润色子图二") xtitle("变量 x") ytitle("指标 y") ///
    legend(order(1 "传统转型试点城市" 2 "一般对照组地区")) name(sub4_raw2, replace)
graph combine sub4_raw1 sub4_raw2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) ///
    title("反例：未先润色子图而仅对外层合图调用 polish") name(s4d_unpol, replace)
_s25_run_tail "s4d_combine_unpolished_sub" "S4_combine" "s4d_unpol" "0" "unpolished subplots combined -> check if outer polish warns"

* =============================================================================
* MODULE S5: Long Chinese Labels Extreme Stress Scenarios
* =============================================================================
di as result _n "--- [S5] Long Chinese Labels Extreme Stress ---"

* S5a: Vertical bar (45-deg rotated long CN category labels) vs Horizontal hbar
clear
input byte cid float(val1 val2)
1 42.8 36.5
2 56.3 48.9
3 38.4 31.2
4 49.7 44.1
5 33.6 29.8
end
label define clong ///
    1 "长三角一体化高质量发展示范区" ///
    2 "粤港澳大湾区科技创新协同试点" ///
    3 "京津冀协同发展重点产业承接区" ///
    4 "成渝地区双城经济圈先进制造业" ///
    5 "中西部国家中心城市综合改革区"
label values cid clong

figset set, style(wide) palette(cblind) font(simsun_times) nomathitalic exportformats("png pdf gph") exportdpi(320)
graph bar (asis) val1 val2, over(cid, label(angle(25) labsize(small))) ///
    blabel(bar, format(%4.1f) size(vsmall)) ///
    ytitle("政策实施后全要素生产率增幅 (%)") ///
    title("(a) 竖柱长中文分类标签（斜排 25° 边界与字体一致性测试）") ///
    legend(order(1 "2018–2020 年实施初期" 2 "2021–2023 年深化阶段")) ///
    name(s5a_vbar, replace)
_s25_run_tail "s5a_longcn_vbar_angle" "S5_longcn" "s5a_vbar" "0" "vertical bar 14-char CN category labels angle(25)"

graph hbar (asis) val1 val2, over(cid) ///
    blabel(bar, format(%4.1f) size(vsmall)) ///
    ytitle("政策实施后全要素生产率增幅 (%)") ///
    title("(b) 横柱长中文分类标签（推荐替代竖柱斜排）") ///
    legend(order(1 "2018–2020 年实施初期" 2 "2021–2023 年深化阶段")) ///
    name(s5a_hbar, replace)
_s25_run_tail "s5b_longcn_hbar" "S5_longcn" "s5a_hbar" "0" "horizontal hbar 14-char CN category labels"

* S5c: Ultra-long 4-item bilingual legend on compact (4.45x3.35) AND default (5.55x3.60)
clear
set obs 20
gen int x = _n
forvalues j = 1/4 {
    gen double y`j' = `j' + 0.15*x + 0.01*`j'*x^2
}
figset set, style(compact) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
twoway (line y1 x) (line y2 x) (line y3 x) (line y4 x), ///
    title("紧凑画布 (4.45×3.35) 超长四项中英图例极限测试") ///
    xtitle("政策期数 t") ytitle("估计值 τ(t)") ///
    legend(order( ///
        1 "基准双向固定效应估计量 TWFE（含省份时间趋势）" ///
        2 "交错双重差分异质性稳健估计量 Sun & Abraham (2021)" ///
        3 "工具变量两阶段最小二乘估计量 2SLS（一阶段 F=42.8）" ///
        4 "合成控制法加权安慰剂对照组均值（N=1,280）")) ///
    name(s5c_leg, replace)
_s25_run_tail "s5c_longcn_legend_compact" "S5_longcn" "s5c_leg" "0" "compact 4.45in + 4 ultra-long 25-char CN/EN legend labels"

* S5d: Multi-line long Chinese academic title + subtitle + 3-line footnote + text() + mlabel()
sysuse auto, clear
keep if _n <= 24
gen str20 mlbl = ""
replace mlbl = "典型高价样本点 (A)" in 1
replace mlbl = "政策阈值对照 τ=−5.2%" in 12

figset set, style(wide) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)
twoway (scatter price mpg if !foreign, mlabel(mlbl) mlabpos(12)) ///
       (scatter price mpg if foreign), ///
    title("中国制造业企业绿色转型与全要素生产率动态演化" "基于 2010–2023 年全国税收调查平衡面板的准自然实验证据 (N=24)") ///
    subtitle("(a) 基准估计与异质性分析：检验 τ(x) 与 R{sup:2} 在多行标题中的表现" "含负号 −5.2% / -3.1% 与手工 {bf:加粗强调} 及 {it:斜体保留}") ///
    xtitle("企业能源利用效率指标 x（标准化得分）") ///
    ytitle("企业全要素生产率水平 y（对数值）") ///
    text(13500 28 "图内手工注释：阈值处跳跃 Δ = −2.45 (p < 0.01)") ///
    note("数据来源：模拟测试面板数据集（2010–2023 年），样本剔除金融业及核心财务指标缺失观测。" ///
         "模型设定：控制企业固定效应与省份×年份交互固定效应，标准误在城市层面聚类；显著性水平 * p<0.1, ** p<0.05, *** p<0.01。" ///
         "稳健性说明：保留单字母斜体 x 与 R{sup:2}，同时保持 DID、TWFE、ATT 等缩写正体。") ///
    legend(order(1 "非试点常规制造企业（国产对照组）" 2 "绿色金融改革创新试验区企业（处理组）")) ///
    name(s5d_multi, replace)
_s25_run_tail "s5d_longcn_multiline_notes" "S5_longcn" "s5d_multi" "0" "2-line title + 2-line subtitle + 3-line academic note + text() + mlabel()"

* Clean up graphs & restore host environment cleanly
graph drop _all
capture quietly figset restore
if "`_HOST_SCM'" != "" & "`c(scheme)'" != "`_HOST_SCM'" {
    capture set scheme `_HOST_SCM'
}
capture quietly adopath - "f"
capture quietly adopath - "s"

* Verify zero device-font contamination
quietly graph set pdf
local _POST_PDF_FF `"`r(fontface)'"'
quietly graph set svg
local _POST_SVG_FF `"`r(fontface)'"'
di as result _n "======================================================================"
di as result "STRESS SUITE COMPLETE -> `outdir'/stress_run_summary.csv"
di as text   "  Host scheme restored : `c(scheme)' (orig=`_HOST_SCM')"
di as text   "  Device fonts intact  : PDF=" (`"`_POST_PDF_FF'"' == `"`_HOST_PDF_FF'"') " SVG=" (`"`_POST_SVG_FF'"' == `"`_HOST_SVG_FF'"')
di as result "======================================================================"
