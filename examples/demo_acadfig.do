*! demo_acadfig.do
* Self-contained quick showcase of scheme-acadfig + figset v3.1.0
clear all
set more off
set seed 20261217

capture mkdir "demo_out"

* -----------------------------------------------------------------------------
* 1. Default classic baseline + Wide layout + Mixed SimSun & Times Export
* -----------------------------------------------------------------------------
figset
figset, style(wide)

set obs 17
gen t = (_n - 1) - 4
gen y1 = cond(t < 0, 0.03*t, 0.08 + 0.14*t - 0.008*t^2)
gen y2 = cond(t < 0, -0.02*t, -0.04 + 0.065*t)
gen y3 = cond(t < 0, 0.04, 0.05 + 0.095*t - 0.006*t^2)
gen y4 = cond(t < 0, -0.03, -0.01 + 0.030*t)

twoway (connected y1 t) (connected y2 t) (connected y3 t) (connected y4 t), ///
    yline(0) ///
    title("(a) 动态处理效应与平行趋势检验 (ATT, N=500)") ///
    xtitle("政策冲击相对期数 t") ///
    ytitle("平均处理效应 τ(x)") ///
    legend(order(1 "基准估计 DID" 2 "传统均值 Base" 3 "加权稳健 Robust" 4 "安慰剂组 Placebo")) ///
    name(g_event, replace)

figset, polish font(simsun_times) mathitalic name(g_event) ///
    export("demo_out/fig1_event_study") formats("png pdf") dpi(450) bwcheck replace

* -----------------------------------------------------------------------------
* 2. Dense Histogram (histstyle(crisp)) + Dual-Y Kernel Fit
* -----------------------------------------------------------------------------
figset
figset, histstyle(crisp)
clear
set obs 240
gen double x = rnormal(0, 1.15)
gen double y = 2.4 + 0.75*x - 0.18*x^2 + rnormal(0, 0.45)

twoway ///
    (histogram x, width(0.38) fraction yaxis(1)) ///
    (lpoly y x, bwidth(0.75) pstyle(p2) lpattern(solid) lwidth(0.55) yaxis(2)), ///
    xlabel(-3(1)3) ylabel(0(0.05)0.20, format(%4.2f) axis(1)) ylabel(0(1)4, axis(2) nogrid) ///
    ytitle("样本分布占比", axis(1)) ytitle("核拟合均值", axis(2)) ///
    xtitle("标准化协变量得分") ///
    title("(b) 半透明直方图与核回归拟合") ///
    legend(order(1 "分布直方图" 2 "局部多项式拟合")) ///
    name(g_hist, replace)

figset, polish name(g_hist) export("demo_out/fig2_hist_fit") formats("png") dpi(300) replace

* -----------------------------------------------------------------------------
* 3. Multi-Panel graph combine Pairing Workflow (Polish subplots BEFORE combining)
* -----------------------------------------------------------------------------
sysuse auto, clear
figset, style(compact) palette(cblind)

twoway (scatter price weight if foreign==0) (lfit price weight if foreign==0), ///
    title("(a) 国产样本") xtitle("整车重量 w") ytitle("售价 p") ///
    legend(order(1 "观测散点" 2 "线性拟合")) name(sub_dom, replace)
figset, polish font(simsun_times) mathitalic name(sub_dom)

twoway (scatter price weight if foreign==1) (lfit price weight if foreign==1), ///
    title("(b) 进口样本") xtitle("整车重量 w") ytitle("售价 p") ///
    legend(order(1 "观测散点" 2 "线性拟合")) name(sub_for, replace)
figset, polish font(simsun_times) mathitalic name(sub_for)

* Calibrated to ~160mm print width (measured min PDF text 7.09 pt @ 160mm)
graph combine sub_dom sub_for, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) ///
    title("分样本散点与线性拟合对比 (N=74)") name(g_combine, replace)
figset, polish font(simsun_times) mathitalic name(g_combine) ///
    export("demo_out/fig3_cblind_combine") formats("png pdf gph") dpi(320) replace
figset check g_combine using "demo_out/fig3_cblind_combine", printwidth(160) minfontsize(7)

* -----------------------------------------------------------------------------
* 4. Reset back to factory classic baseline and inspect status
* -----------------------------------------------------------------------------
figset
figset, query
di as result "demo_acadfig completed cleanly!"
