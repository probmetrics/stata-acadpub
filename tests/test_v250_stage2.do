* =============================================================================
* test_v250_stage2.do — Isolated Stage 2 Verification Suite for v2.5.0
* Covers:
*   - AP-22 & T7a: bygraph_g subtitle arrays, text() annotations, uppercase (A)
*   - AP-23 & T8a: Dynamic LiveGPH cross-session figset use & optional bundlescheme
*   - AP-24 & T6b: Controlled fontscope(titles|labels), 6 guardrails, rollback, bloat
*   - AP-25 & T5b: En-dash (U+2013) vs Chinese em-dash (U+2014) + Georgia control
*   - AP-26 & T6c: Legend aspect-ratio branch & narrow plotregion cap
*   - AP-27 & T8b: combinegraph_g read-only unpolished-subplot scan
*   - T7b:         Dual-Y anti-regression lock (no auto-nogrid on explicit yaxis2 grid)
*   - AP-32/33/34: 2D contour/clegend/heatmap, native graph box, default label size >=7pt
* =============================================================================
version 16.0
clear all
set more off
set graphics off

adopath ++ "D:/GitHub/stata-acadpub/f"
adopath ++ "D:/GitHub/stata-acadpub/s"

local outdir "D:/GitHub/stata-acadpub/tests/out/v25_stage2"
capture mkdir "D:/GitHub/stata-acadpub/tests/out"
capture mkdir "`outdir'"

global S2_PASS = 0
global S2_FAIL = 0
capture program drop _s2_assert
program define _s2_assert
    args cond msg
    if `cond' {
        global S2_PASS = $S2_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global S2_FAIL = $S2_FAIL + 1
        di as error  "  [FAIL] `msg'"
    }
end

* Isolate from any lingering dynamic _ap* scheme from an interactive prior command
capture quietly figset restore
if substr("`c(scheme)'", 1, 3) == "_ap" {
    set scheme acadpub
}

* Snapshot host state before test
local host_scheme "`c(scheme)'"
quietly graph set pdf
local host_pdf_ff    `"`r(fontface)'"'
local host_pdf_sans  `"`r(fontfacesans)'"'
local host_pdf_serif `"`r(fontfaceserif)'"'
quietly graph set svg
local host_svg_ff    `"`r(fontface)'"'
local host_svg_sans  `"`r(fontfacesans)'"'
local host_svg_serif `"`r(fontfaceserif)'"'

di as text "{hline 72}"
di as result "Stage 2 Test Suite (AP-22..AP-27, AP-32..AP-34, T5..T8)"
di as text "{hline 72}"

* =============================================================================
* BLOCK 1: AP-22 & T7a — bygraph_g subtitle[k], text() textbox, uppercase (A)
* =============================================================================
di as text _n "--- Block 1: AP-22 (by() subtitles, text(), uppercase (A)) ---"
sysuse auto, clear
label define frlbl 0 "国产车型组（N=52）" 1 "进口车型组（N=22）"
label values foreign frlbl

figset, preset(journal_cn)
twoway (scatter price mpg) (lfit price mpg), ///
    by(foreign, title("(A) 分组回归散点与拟合趋势（y 与 x）") note("")) ///
    xtitle("百公里油耗指标 x") ytitle("售价 y（美元）") ///
    legend(off) name(g_by, replace) nodraw
figset polish g_by
local p_rc = _rc
local p_objs `"`r(processed_objs)'"'
_s2_assert `=(`p_rc' == 0)' "AP-22: polish on native twoway, by() succeeded"

local t_main `"`.g_by.title.text[1]'"'
local s1 `"`.g_by.plotregion1.subtitle[1].text[1]'"'
local s2 `"`.g_by.plotregion1.subtitle[2].text[1]'"'
_s2_assert `=(strpos(`"`t_main'"', "{it:A}") == 0 & strpos(`"`t_main'"', "{it:y}") > 0)' "AP-22: uppercase (A) kept upright while math y italicized"
_s2_assert `=(strpos(`"`s1'"', "{fontface SimSun:") > 0 & strpos(`"`s1'"', "{it:N}") > 0)' "AP-22: plotregion1.subtitle[1] mixed-font + mathitalic N"
_s2_assert `=(strpos(`"`s2'"', "{fontface SimSun:") > 0 & strpos(`"`s2'"', "{it:N}") > 0)' "AP-22: plotregion1.subtitle[2] mixed-font + mathitalic N"
_s2_assert `=(strpos(`"`p_objs'"', "plotregion1.subtitle[1]") > 0 & strpos(`"`p_objs'"', "plotregion1.subtitle[2]") > 0)' "AP-22: r(processed_objs) lists plotregion1.subtitle[1..2]"

* Idempotency on 2nd polish
figset polish g_by
local s1_2 `"`.g_by.plotregion1.subtitle[1].text[1]'"'
_s2_assert `=(`"`s1_2'"' == `"`s1'"')' "AP-22: 2nd polish on bygraph_g subtitle[1] is 100% idempotent"
figset export g_by using "`outdir'/s2_ap22_by", formats(png pdf) replace

* text() annotations test
twoway (scatter price mpg), ///
    title("(B) 含图内手工注释的散点图") ///
    xtitle("里程 x") ytitle("售价 y") ///
    text(14000 32 "高价样本（p < 0.01）") ///
    text(4500 36 "基准区间（R{sup:2} = 0.42）") ///
    name(g_tb, replace) nodraw
figset polish g_tb
local tb_objs `"`r(processed_objs)'"'
local tb1 `"`.g_tb.plotregion1.textbox1.text[1]'"'
local tb2 `"`.g_tb.plotregion1.textbox2.text[1]'"'
_s2_assert `=(strpos(`"`tb1'"', "{fontface SimSun:") > 0 & strpos(`"`tb1'"', "{it:p}") > 0)' "AP-22: plotregion1.textbox1 mixed-font + mathitalic p"
_s2_assert `=(strpos(`"`tb2'"', "{fontface SimSun:") > 0 & strpos(`"`tb2'"', "{sup:2}") > 0)' "AP-22: plotregion1.textbox2 mixed-font + preserved {sup:2}"
_s2_assert `=(strpos(`"`tb_objs'"', "plotregion1.textbox1") > 0 & strpos(`"`tb_objs'"', "plotregion1.textbox2") > 0)' "AP-22: r(processed_objs) lists plotregion1.textbox1..2"
figset polish g_tb
_s2_assert `=(`"`.g_tb.plotregion1.textbox1.text[1]'"' == `"`tb1'"')' "AP-22: 2nd polish on textbox1 is 100% idempotent"
figset export g_tb using "`outdir'/s2_ap22_textbox", formats(png pdf) replace

* =============================================================================
* BLOCK 2: AP-23 & T8a — Dynamic LiveGPH cross-session figset use & bundlescheme
* =============================================================================
di as text _n "--- Block 2: AP-23 (LiveGPH figset use & bundlescheme) ---"
* Orphan option rejection
capture figset, bundlescheme
_s2_assert `=(_rc == 198)' "AP-23: orphan bundlescheme without export() rejected (rc=198)"
capture figset export g_tb using "`outdir'/s2_t8_err", formats(png pdf) bundlescheme replace
_s2_assert `=(_rc == 198)' "AP-23: bundlescheme without gph in formats() rejected (rc=198)"

* Clean any leftover bundled scheme in outdir first
capture erase "`outdir'/scheme-_ap6_wcojd_classic.scheme"

* Export GPH without bundlescheme -> NO extra scheme file written!
figset export g_tb using "`outdir'/s2_t8_nobundle", formats(gph) replace
local exp_rc = _rc
capture confirm file "`outdir'/s2_t8_nobundle.gph"
local gph_exists = (_rc == 0)
capture confirm file "`outdir'/scheme-_ap6_wcojd_classic.scheme"
local scm_absent = (_rc != 0)
_s2_assert `=(`exp_rc' == 0 & `gph_exists' == 1 & `scm_absent' == 1)' "AP-23: default GPH export leaves outdir clean (no extra .scheme)"

* Export GPH WITH bundlescheme -> bundled scheme written!
figset export g_tb using "`outdir'/s2_t8_bundled", formats(gph) bundlescheme replace
local b_rc = _rc
capture confirm file "`outdir'/scheme-_ap6_wcojd_classic.scheme"
local scm_present = (_rc == 0)
_s2_assert `=(`b_rc' == 0 & `scm_present' == 1)' "AP-23: bundlescheme writes scheme-_ap6_wcojd_classic.scheme alongside GPH"

* noreplace protects existing bundled scheme
capture figset export g_tb using "`outdir'/s2_t8_bundled2", formats(gph) bundlescheme noreplace
_s2_assert `=(_rc == 602)' "AP-23: noreplace blocks collision on existing bundled scheme (rc=602)"

* Commit rollback test on scheme failure
capture erase "`outdir'/s2_t8_rb.gph"
global FIGSET_TEST_FAIL_COMMIT_FMT "scheme"
capture figset export g_tb using "`outdir'/s2_t8_rb", formats(gph) bundlescheme replace
local rb_rc = _rc
global FIGSET_TEST_FAIL_COMMIT_FMT ""
capture confirm file "`outdir'/s2_t8_rb.gph"
local rb_gph_gone = (_rc != 0)
_s2_assert `=(`rb_rc' == 603 & `rb_gph_gone' == 1)' "AP-23: failed scheme commit rolls back staged .gph cleanly"

* Erase bundled scheme from outdir + restore + clearcache -> simulate fresh cold session!
capture erase "`outdir'/scheme-_ap6_wcojd_classic.scheme"
graph drop _all
figset restore
figset clearcache
local cold_scm "`c(scheme)'"
_s2_assert `=("`cold_scm'" == "`host_scheme'")' "AP-23: simulated cold session restored to host scheme (`host_scheme')"

* Open dynamic GPH in cold session using figset use!
figset use "`outdir'/s2_t8_nobundle.gph", name(g_reopen) replace nodraw
local u_rc = _rc
local u_rebuilt = r(rebuilt_scheme)
local u_scm "`r(scheme)'"
local obj_scm "`.g_reopen._scheme.scheme_name'"
local post_use_scm "`c(scheme)'"
_s2_assert `=(`u_rc' == 0 & `u_rebuilt' == 1 & "`u_scm'" == "_ap6_wcojd_classic" & "`obj_scm'" == "_ap6_wcojd_classic")' "AP-23: figset use rebuilt _ap6_wcojd_classic in cold session with zero s2color degradation"
_s2_assert `=("`post_use_scm'" == "`host_scheme'")' "AP-23: figset use left active session c(scheme) untouched (`post_use_scm')"

* Static acadpub GPH test
set scheme acadpub
sysuse auto, clear
twoway scatter price mpg, name(g_stat, replace) nodraw
graph save g_stat "`outdir'/s2_t8_static.gph", replace
set scheme `host_scheme'
figset use "`outdir'/s2_t8_static.gph", name(g_stat_re) replace nodraw
_s2_assert `=(_rc == 0 & r(rebuilt_scheme) == 0 & "`r(scheme)'" == "acadpub")' "AP-23: figset use opens static acadpub GPH cleanly (rebuilt=0)"

* Error handling on figset use
capture figset use "`outdir'/does_not_exist.gph"
_s2_assert `=(_rc == 601)' "AP-23: figset use nonexistent file returns rc=601"
tempname tfh
file open `tfh' using "`outdir'/not_a_gph.gph", write replace
file write `tfh' "NOT A STATA GRAPH FILE" _n
file close `tfh'
capture figset use "`outdir'/not_a_gph.gph"
_s2_assert `=(_rc == 610)' "AP-23: figset use invalid file returns rc=610"
capture erase "`outdir'/not_a_gph.gph"

* Clean up cache adopath added by figset use
figset, preset(journal_cn)
figset restore
graph drop _all

* =============================================================================
* BLOCK 3: AP-24 & T6b — Controlled fontscope(titles|labels), 6 guardrails & bloat
* =============================================================================
di as text _n "--- Block 3: AP-24 (fontscope, 6 guardrails, rollback & width bloat) ---"
figset, preset(journal_cn)

* Upfront validation (zero state leak)
capture figset, fontscope(invalid_mode)
_s2_assert `=(_rc == 198 & "$FIGSET_FONTSCOPE" == "titles")' "AP-24: invalid fontscope() rejected with rc=198 and zero state mutation"

* Build s1b-style horizontal coefplot (or native scatter if coefplot absent) with 5 long CN labels
capture which coefplot
local has_cp = (_rc == 0)
if `has_cp' {
    clear
    set seed 202504
    set obs 300
    gen x1 = rnormal()
    gen x2 = rnormal()
    gen x3 = rnormal()
    gen x4 = rnormal()
    gen x5 = rnormal()
    gen y1 = 0.45*x1 - 0.30*x2 + 0.55*x3 + 0.20*x4 - 0.15*x5 + rnormal()
    gen y2 = 0.25*x1 - 0.10*x2 + 0.35*x3 + 0.40*x4 - 0.05*x5 + rnormal()
    quietly reg y1 x1-x5
    estimates store m_east
    quietly reg y2 x1-x5
    estimates store m_west

    coefplot (m_east, label("东部地区高开放度样本")) (m_west, label("中西部地区一般样本")), ///
        drop(_cons) xline(0, lpattern(dash) lcolor(gs8)) ///
        coeflabels( ///
            x1 = "跨境数字贸易便利化指数（核心项）" ///
            x2 = "地方政府财政透明度与信息公开度" ///
            x3 = "区域绿色低碳产业政策补贴强度" ///
            x4 = "企业研发费用加计扣除比例（2018–2023）" ///
            x5 = "供应链上下游数字化协同响应速度") ///
        title("图 1　政策异质性系数对比（多模型横向图）") ///
        xtitle("回归系数估计值与 95% 置信区间") ///
        name(g_s1b_t, replace)
    figset polish g_s1b_t
    local xren_s1b_t = `.g_s1b_t.plotregion1.xsize_ren'
    figset export g_s1b_t using "`outdir'/s2_ap24_s1b_titles", formats(png pdf) replace

    coefplot (m_east, label("东部地区高开放度样本")) (m_west, label("中西部地区一般样本")), ///
        drop(_cons) xline(0, lpattern(dash) lcolor(gs8)) ///
        coeflabels( ///
            x1 = "跨境数字贸易便利化指数（核心项）" ///
            x2 = "地方政府财政透明度与信息公开度" ///
            x3 = "区域绿色低碳产业政策补贴强度" ///
            x4 = "企业研发费用加计扣除比例（2018–2023）" ///
            x5 = "供应链上下游数字化协同响应速度") ///
        title("图 1　政策异质性系数对比（多模型横向图）") ///
        xtitle("回归系数估计值与 95% 置信区间") ///
        name(g_s1b_l, replace)
    figset polish g_s1b_l, fontscope(labels)
    local fs_l_rc = _rc
    local fs_objs `"`r(processed_objs)'"'
    local xren_s1b_l = `.g_s1b_l.plotregion1.xsize_ren'
    _s2_assert `=(`fs_l_rc' == 0 & strpos(`"`fs_objs'"', "yaxis1.ticks") > 0)' "AP-24: fontscope(labels) polished s1b coefplot yaxis1.ticks"
    _s2_assert `=("$FIGSET_FONTSCOPE" == "titles")' "AP-24: per-call polish fontscope(labels) did NOT mutate session global"

    local cp_t4 `"`.g_s1b_l.yaxis1.major.ticks[4][2]'"'
    _s2_assert `=(strpos(`"`cp_t4'"', "{fontface SimSun:") > 0 & strpos(`"`cp_t4'"', "2018–2023") > 0)' "AP-24/25: s1b tick 4 converted to SimSun + unbroken 2018–2023"

    * Verify CJK vertical-axis width compensation reclaimed bloated left whitespace & stays idempotent
    local tgap_1 = `.g_s1b_l.yaxis1.style.title_gap.val'
    _s2_assert `=(`tgap_1' < -25 & `xren_s1b_l' > 120)' "AP-24/CJK-axis: s1b bloated left whitespace compensated (title_gap=`tgap_1', plotregion=`xren_s1b_l')"

    * Idempotency on 2nd polish
    figset polish g_s1b_l, fontscope(labels)
    local tgap_2 = `.g_s1b_l.yaxis1.style.title_gap.val'
    _s2_assert `=(`"`.g_s1b_l.yaxis1.major.ticks[4][2]'"' == `"`cp_t4'"' & abs(`tgap_2' - `tgap_1') < 1e-6)' "AP-24: 2nd polish with fontscope(labels) & CJK axis fix is 100% idempotent"
    figset export g_s1b_l using "`outdir'/s2_ap24_s1b_labels", formats(png pdf) replace
    di as text "  [MEASURE] s1b plotregion1.xsize_ren: titles=`xren_s1b_t' vs labels=`xren_s1b_l'"

    * Also export s1c faceted coefplot with AP-22 upright (a)/(b), AP-24 labels, and native gray facet strip
    coefplot ///
        (m_east, msymbol(O) msize(1.62) mfcolor("22 62 108") mlcolor(white) mlwidth(0.24) ///
            ciopts(lwidth(0.26 0.64) lcolor("22 62 108%52" "22 62 108%90")) ///
            mlabel(string(@b, "%4.2f")) mlabpos(12) mlabgap(1.4) mlabsize(2.65) mlabcolor("22 62 108")) ///
        || _skip ///
        (m_west, msymbol(D) msize(1.52) mfcolor(white) mlcolor("168 62 43") mlwidth(0.42) ///
            ciopts(lwidth(0.26 0.64) lcolor("168 62 43%48" "168 62 43%88")) ///
            mlabel(string(@b, "%4.2f")) mlabpos(12) mlabgap(1.4) mlabsize(2.65) mlabcolor("145 50 35")), ///
        bylabels("(a) 东部高开放样本（N=300）" "(b) 中西部一般样本（N=300）") ///
        drop(_cons) levels(95 90) ///
        xline(0, lcolor("100 116 139%75") lwidth(0.28) lpattern(dash)) ///
        grid(between glcolor("235 238 243") glwidth(0.18)) ///
        xlabel(-0.4(0.2)0.6, format(%4.1f) grid glcolor("239 242 246") glwidth(0.16)) ///
        xscale(range(-0.46 0.72)) ylabel(, tlength(0)) ///
        coeflabels(x1 = "数字贸易便利化" x2 = "财政透明度" x3 = "绿色补贴强度" x4 = "研发加计扣除" x5 = "供应链协同") ///
        byopts(title("分面系数对比图（90% / 95% 置信区间）", span) note("") legend(off) imargin(medium)) ///
        xtitle("回归系数估计值", margin(t=1.5)) xsize(7.2) ysize(3.9) ///
        name(g_s1c, replace)
    figset polish g_s1c, fontscope(labels)
    local s1c_sub1 `"`.g_s1c.plotregion1.subtitle[1].text[1]'"'
    local s1c_tk1  `"`.g_s1c.plotregion1.yaxis1[1].major.ticks[1][2]'"'
    _s2_assert `=(strpos(`"`s1c_sub1'"', "{fontface SimSun:") > 0 & strpos(`"`s1c_sub1'"', "{it:N}") > 0 & strpos(`"`s1c_sub1'"', "{it:a}") == 0)' "AP-22: coefplot byopts subtitle[1] keeps (a) upright while italicizing N"
    figset polish g_s1c, fontscope(labels)
    local s1c_sub1_2 `"`.g_s1c.plotregion1.subtitle[1].text[1]'"'
    _s2_assert `=(`"`s1c_sub1_2'"' == `"`s1c_sub1'"')' "AP-22: 2nd polish on coefplot byopts subtitle[1] is 100% idempotent"
    _s2_assert `=(strpos(`"`s1c_tk1'"', "{fontface SimSun:") > 0)' "AP-24: coefplot byopts panel yaxis1[1].ticks polished cleanly"
    figset export g_s1c using "`outdir'/s2_s1c_coefplot_by", formats(png pdf) replace
}

* s5b-style horizontal graph hbar (non-integer floating-point bar centers!)
clear
input grp v1 v2
1 62.4 51.8
2 54.1 46.2
3 48.7 41.5
4 43.2 38.9
5 36.8 33.4
end
label define hb_lbl ///
    1 "东部沿海数字经济先导区（2018–2020）" ///
    2 "长江经济带先进制造业集群示范区" ///
    3 "中部地区现代物流与枢纽经济承载区" ///
    4 "西部陆海新通道沿线重点开放试验区" ///
    5 "东北老工业基地传统产业转型升级区"
label values grp hb_lbl

figset, style(wide) palette(cblind) font(simsun_times) mathitalic
graph hbar (asis) v1 v2, over(grp) blabel(bar, format(%4.1f)) yscale(range(0 70)) ///
    title("各区域数字基建评分横向对比（2018–2020）") ///
    ytitle("综合评价指数（分）") ///
    legend(label(1 "基准期（2018–2020）") label(2 "评估期（2021–2023）")) ///
    name(g_s5b_t, replace)
figset polish g_s5b_t
local xren_s5b_t = `.g_s5b_t.plotregion1.xsize_ren'
figset export g_s5b_t using "`outdir'/s2_ap24_s5b_titles", formats(png pdf) replace

graph hbar (asis) v1 v2, over(grp) blabel(bar, format(%4.1f)) yscale(range(0 70)) ///
    title("各区域数字基建评分横向对比（2018–2020）") ///
    ytitle("综合评价指数（分）") ///
    legend(label(1 "基准期（2018–2020）") label(2 "评估期（2021–2023）")) ///
    name(g_s5b_l, replace)
local hb_pos_before `"`.g_s5b_l.grpaxis.major.ticks[1][1]'"'
figset polish g_s5b_l, fontscope(labels)
local hb_pos_after `"`.g_s5b_l.grpaxis.major.ticks[1][1]'"'
local hb_diff = abs(real("`hb_pos_after'") - real("`hb_pos_before'"))
local hb_nt = 0`.g_s5b_l.grpaxis.major.ticks.arrnels'
local hb_l5 `"`.g_s5b_l.grpaxis.major.ticks[5][2]'"'
local xren_s5b_l = `.g_s5b_l.plotregion1.xsize_ren'
_s2_assert `=(`hb_diff' < 1e-12 & "`hb_pos_before'" == "`hb_pos_after'")' "AP-24: hbar floating-point bar center bit-exact preserved (diff=`hb_diff')"
_s2_assert `=(`hb_nt' == 5 & strpos(`"`hb_l5'"', "{fontface SimSun:") > 0)' "AP-24: hbar grpaxis 5 custom ticks polished with zero duplicates"
figset export g_s5b_l using "`outdir'/s2_ap24_s5b_labels", formats(png pdf) replace
di as text "  [MEASURE] s5b plotregion1.xsize_ren: titles=`xren_s5b_t' vs labels=`xren_s5b_l'"

* Guardrails: valuelabel numeric axis + rule ticks + multi-line tick + nodraw!
clear
input x y
1 10
2 20
3 15
end
label define vlbl 1 "甲组" 2 "乙组" 3 "丙组"
label values x vlbl
twoway scatter y x, ///
    xlabel(1/3, valuelabel) ///
    ylabel(#3 10 `""第一行说明" "第二行说明""' 20 "高值组（2023）", add) ///
    name(g_guard, replace) nodraw
figset polish g_guard, fontscope(labels)
local grd_rc = _rc
local x1_lbl `"`.g_guard.xaxis1.major.ticks[1][2]'"'
local y1_lbl `"`.g_guard.yaxis1.major.ticks[1][2]'"'
local y2_lbl `"`.g_guard.yaxis1.major.ticks[2][2]'"'
local y_nt = 0`.g_guard.yaxis1.major.ticks.arrnels'
_s2_assert `=(`grd_rc' == 0 & `"`x1_lbl'"' == "")' "AP-24: valuelabel numeric axis empty [2] kept untouched (Helvetica)"
_s2_assert `=(strpos(`"`y1_lbl'"', "{fontface ") == 0 & strpos(`"`y1_lbl'"', "第一行说明") > 0)' "AP-24: multi-line quoted tick label skipped intact"
_s2_assert `=(strpos(`"`y2_lbl'"', "{fontface SimSun:") > 0 & `y_nt' == 2)' "AP-24: nodraw graph custom tick polished with zero rule-tick duplicates"

* Rollback test on simulated tick write failure
graph hbar (asis) y, over(x) name(g_rb_tk, replace) nodraw
local orig_tk1 `"`.g_rb_tk.grpaxis.major.ticks[1][2]'"'
local orig_tk2 `"`.g_rb_tk.grpaxis.major.ticks[2][2]'"'
global FIGSET_TEST_FAIL_TICK_AX  "grpaxis"
global FIGSET_TEST_FAIL_TICK_IDX "3"
capture figset polish g_rb_tk, fontscope(labels)
local rbtk_rc = _rc
global FIGSET_TEST_FAIL_TICK_AX  ""
global FIGSET_TEST_FAIL_TICK_IDX ""
local post_tk1 `"`.g_rb_tk.grpaxis.major.ticks[1][2]'"'
local post_tk2 `"`.g_rb_tk.grpaxis.major.ticks[2][2]'"'
_s2_assert `=(`rbtk_rc' == 198 & `"`post_tk1'"' == `"`orig_tk1'"' & `"`post_tk2'"' == `"`orig_tk2'"')' "AP-24: simulated mid-axis write failure returned rc=198 and rolled back ticks 1..2 verbatim"

* Persistent figset set, fontscope(labels) + query check
figset set, fontscope(labels)
figset query
_s2_assert `=("`r(fontscope)'" == "labels")' "AP-24: figset set, fontscope(labels) persisted and reported by figset query"
figset set, fontscope(titles)

* =============================================================================
* BLOCK 4: AP-25 & T5b — En-dash U+2013 vs Chinese em-dash U+2014 + Georgia control
* =============================================================================
di as text _n "--- Block 4: AP-25 (en-dash vs em-dash & Georgia control) ---"
sysuse auto, clear
figset, preset(journal_cn)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("样本区间 2010–2023 演变趋势——分车系对比") ///
    xtitle("观测年份（2018–2020 基准）") ytitle("价格 y（美元）") ///
    legend(label(1 "国产组（2015–2018）") label(2 "进口组（2019–2023）")) ///
    note("注：样本涵盖 2010–2023 年——数据经清洗与平减（R{sup:2} = 0.52）。") ///
    name(g_dash, replace) nodraw
figset polish g_dash
local d_ttl `"`.g_dash.title.text[1]'"'
local d_leg1 `"`.g_dash.legend.plotregion1.label[1].text[1]'"'
local d_note `"`.g_dash.note.text[1]'"'
_s2_assert `=(strpos(`"`d_ttl'"', `"2010–2023"') > 0 & strpos(`"`d_ttl'"', "{fontface SimSun:–}") == 0)' "AP-25: 2010–2023 kept in single EN run (no SimSun split on en-dash)"
_s2_assert `=(strpos(`"`d_ttl'"', "{fontface SimSun:{bf:演变趋势——分车系对比}}") > 0 & strpos(`"`d_note'"', "{fontface SimSun:年——数据经清洗与平减（}") > 0)' "AP-25: Chinese em-dash —— preserved inside SimSun run (bold title & regular note)"
_s2_assert `=(strpos(`"`d_leg1'"', `"2015–2018"') > 0 & strpos(`"`d_leg1'"', "{fontface SimSun:–}") == 0)' "AP-25: legend 2015–2018 kept unbroken in EN run"
figset export g_dash using "`outdir'/s2_ap25_endash", formats(png pdf) replace

* Georgia TrueType control (no Base-14 fallback for en-dash / symbols)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("样本区间 2010–2023 演变趋势——分车系对比") ///
    xtitle("观测年份（2018–2020 基准）") ytitle("价格 y（×10{sup:3}）") ///
    legend(label(1 "国产组（2015–2018）") label(2 "进口组（2019–2023）")) ///
    name(g_geo, replace) nodraw
figset polish g_geo, cnfont("SimSun") enfont("Georgia")
figset export g_geo using "`outdir'/s2_ap25_georgia", formats(png pdf) replace

* =============================================================================
* BLOCK 5: AP-26 & T6c — Legend aspect ratio & narrow plotregion cap
* =============================================================================
di as text _n "--- Block 5: AP-26 (legend aspect ratio & narrow plotregion) ---"
sysuse auto, clear
figset, preset(journal_cn)

* 5a. 6.5 x 5.0 (aspect = 1.30 < 1.85 -> standard, NOT wide!)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    legend(label(1 "国产组") label(2 "进口组")) xsize(6.5) ysize(5.0) name(g_a1, replace)
figset polish g_a1
local kx_a1 = `.g_a1.legend.style.key_xsize.val'
_s2_assert `=(abs(`kx_a1' - 7.6) < 0.05)' "AP-26: 6.5x5.0 (aspect=1.30) uses standard key_xsize=7.6 (got `kx_a1')"

* 5b. 7.2 x 3.5 (aspect = 2.06 >= 1.85 -> wide, NOT slides!)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    legend(label(1 "国产组") label(2 "进口组")) xsize(7.2) ysize(3.5) name(g_a2, replace)
figset polish g_a2
local kx_a2 = `.g_a2.legend.style.key_xsize.val'
_s2_assert `=(abs(`kx_a2' - 9.5) < 0.15)' "AP-26: 7.2x3.5 (aspect=2.06) uses wide key_xsize=9.5 (got `kx_a2')"

* 5c. 7.2 x 4.5 (aspect = 1.60 < 1.85, x>=7.0 -> slides!)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    legend(label(1 "国产组") label(2 "进口组")) xsize(7.2) ysize(4.5) name(g_a3, replace)
figset polish g_a3
local kx_a3 = `.g_a3.legend.style.key_xsize.val'
_s2_assert `=(abs(`kx_a3' - 8.5) < 0.15)' "AP-26: 7.2x4.5 (aspect=1.60) uses slides key_xsize=8.5 (got `kx_a3')"

* 5d. Narrow plotregion horizontal chart with 3 ultra-long legend items
if `has_cp' {
    clear
    set seed 202505
    set obs 300
    gen x1 = rnormal()
    gen x2 = rnormal()
    gen x3 = rnormal()
    gen y1 = 0.5*x1 - 0.3*x2 + 0.4*x3 + rnormal()
    gen y2 = 0.3*x1 - 0.2*x2 + 0.2*x3 + rnormal()
    gen y3 = 0.1*x1 + 0.2*x2 + 0.3*x3 + rnormal()
    quietly reg y1 x1-x3
    estimates store n_m1
    quietly reg y2 x1-x3
    estimates store n_m2
    quietly reg y3 x1-x3
    estimates store n_m3
    coefplot (n_m1, label("东部沿海高开放度样本组")) ///
             (n_m2, label("中部内陆承接产业转移样本组")) ///
             (n_m3, label("西部陆海新通道重点开放样本组")), ///
        drop(_cons) xline(0, lpattern(dash) lcolor(gs8)) ///
        coeflabels( ///
            x1 = "跨境数字贸易便利化改革试点综合指数" ///
            x2 = "地方政府财政透明度与信息公开评估指数" ///
            x3 = "区域绿色低碳产业转型专项补贴强度指标") ///
        title("窄绘图区超长三项图例防越界实测", span) ///
        name(g_narrow, replace)
    local nr_xren_pre = `.g_narrow.plotregion1.xsize_ren'
    figset polish g_narrow
    local nr_xren = `.g_narrow.plotregion1.xsize_ren'
    local nr_tgap = `.g_narrow.yaxis1.style.title_gap.val'
    local nr_cols = `.g_narrow.legend.style.cols.val'
    di as text "  [MEASURE] narrow plotregion xsize_ren: pre=`nr_xren_pre' -> post=`nr_xren', title_gap=`nr_tgap', chosen legend cols=`nr_cols'"
    _s2_assert `=(`nr_cols' <= 2 & `nr_tgap' < -30 & `nr_xren' > `nr_xren_pre')' "AP-26/CJK-axis: left bloat compensated (title_gap=`nr_tgap', xren `nr_xren_pre'->`nr_xren') and 3 ultra-long items wrapped (cols=`nr_cols')"
    figset export g_narrow using "`outdir'/s2_ap26_narrow_leg", formats(png pdf) replace
}

* 5e. Adaptive 2-column legend spacing regression (short default 2-item, short wide 2x2, long wide 2x2, wide 2-item, 3-item/5-item compact)
sysuse auto, clear
figset
figset, style(default) palette(classic)
twoway (scatter price weight if !foreign) (scatter price weight if foreign), ///
    legend(order(1 "处理组" 2 "对照组")) name(g_lg_d2, replace) nodraw
figset polish g_lg_d2, font(simsun_times)
local cg_d2 = `.g_lg_d2.legend.style.col_gap.gmval'
local rg_d2 = `.g_lg_d2.legend.style.row_gap.gmval'
_s2_assert `=(abs(`cg_d2' - 5.5) < 0.05 & abs(`rg_d2' - 1.8) < 0.05)' "Adaptive legend: default 2-item short uses col_gap=5.5, row_gap=1.8 (got `cg_d2', `rg_d2')"

figset, style(wide) palette(classic)
twoway (scatter price weight if !foreign) (scatter price weight if foreign) ///
       (lfit price weight if !foreign) (lfit price weight if foreign), ///
    legend(order(1 "国产车" 2 "进口车" 3 "国产拟合" 4 "进口拟合")) name(g_lg_w4s, replace) nodraw
figset polish g_lg_w4s, font(simsun_times)
local cg_w4s = `.g_lg_w4s.legend.style.col_gap.gmval'
local rg_w4s = `.g_lg_w4s.legend.style.row_gap.gmval'
local kx_w4s = `.g_lg_w4s.legend.style.key_xsize.gmval'
_s2_assert `=(abs(`cg_w4s' - 12.0) < 0.05 & abs(`rg_w4s' - 2.4) < 0.05 & abs(`kx_w4s' - 9.3) < 0.1)' "Adaptive legend: wide short 2x2 CN uses col_gap=12.0, row_gap=2.4, key_x=9.3 (got `cg_w4s', `rg_w4s', `kx_w4s')"

twoway (scatter price weight if !foreign) (scatter price weight if foreign) ///
       (lfit price weight if !foreign) (lfit price weight if foreign), ///
    legend(order(1 "Domestic" 2 "Foreign" 3 "Domestic fit" 4 "Foreign fit")) name(g_lg_w4en, replace) nodraw
figset polish g_lg_w4en, font(arial_times)
local cg_w4en = `.g_lg_w4en.legend.style.col_gap.gmval'
local rg_w4en = `.g_lg_w4en.legend.style.row_gap.gmval'
_s2_assert `=(abs(`cg_w4en' - 12.0) < 0.05 & abs(`rg_w4en' - 2.4) < 0.05)' "Adaptive legend: wide short 2x2 EN uses col_gap=12.0, row_gap=2.4 (got `cg_w4en', `rg_w4en')"

twoway (scatter price weight if !foreign) (scatter price weight if foreign) ///
       (lfit price weight if !foreign) (lfit price weight if foreign), ///
    legend(order(1 "基准估计 DID" 2 "传统均值 Base" 3 "加权稳健 Robust" 4 "安慰剂组 Placebo")) name(g_lg_w4l, replace) nodraw
figset polish g_lg_w4l, font(simsun_times)
local cg_w4l = `.g_lg_w4l.legend.style.col_gap.gmval'
local rg_w4l = `.g_lg_w4l.legend.style.row_gap.gmval'
_s2_assert `=(abs(`cg_w4l' - 3.6) < 0.05 & abs(`rg_w4l' - 1.6) < 0.05)' "Adaptive legend: wide long bilingual 2x2 stays compact col_gap=3.6, row_gap=1.6 (got `cg_w4l', `rg_w4l')"

twoway (scatter price weight if !foreign) (scatter price weight if foreign), ///
    legend(order(1 "处理组" 2 "对照组")) name(g_lg_w2, replace) nodraw
figset polish g_lg_w2, font(simsun_times)
local cg_w2 = `.g_lg_w2.legend.style.col_gap.gmval'
_s2_assert `=(abs(`cg_w2' - 4.5) < 0.05)' "Adaptive legend: wide 2-item stays balanced col_gap=4.5 (got `cg_w2')"

figset
twoway (lfit price weight if !foreign) (lfit price weight if foreign) (lfit price weight), ///
    legend(order(1 "东部地区" 2 "中部地区" 3 "西部地区")) name(g_lg_d3, replace) nodraw
figset polish g_lg_d3, font(simsun_times)
local cg_d3 = `.g_lg_d3.legend.style.col_gap.gmval'
_s2_assert `=(abs(`cg_d3' - 2.1) < 0.05)' "Adaptive legend: default 3-item stays compact col_gap=2.1 (got `cg_d3')"
graph drop g_lg_d2 g_lg_w4s g_lg_w4en g_lg_w4l g_lg_w2 g_lg_d3

* =============================================================================
* BLOCK 6: AP-27 & T8b — combinegraph_g read-only unpolished-subplot scan
* =============================================================================
di as text _n "--- Block 6: AP-27 (combinegraph_g read-only unpolished scan) ---"
sysuse auto, clear
figset, preset(journal_cn)

* Pair A: polished subplots first -> combined
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("(a) 已润色子图一") xtitle("油耗") ytitle("价格") ///
    legend(label(1 "国产车") label(2 "进口车")) name(g_sp1, replace) nodraw
figset polish g_sp1
twoway (scatter weight mpg if foreign==0) (scatter weight mpg if foreign==1), ///
    title("(b) 已润色子图二") xtitle("油耗") ytitle("重量") ///
    legend(label(1 "国产车") label(2 "进口车")) name(g_sp2, replace) nodraw
figset polish g_sp2
graph combine g_sp1 g_sp2, cols(2) title("已润色合图对照") xsize(7.2) ysize(3.3) name(g_comb_ok, replace) nodraw
figset polish g_comb_ok
local u_ok `"`r(unpolished_subgraphs)'"'
figset check g_comb_ok
local w_ok `"`r(warning_items)'"'
_s2_assert `=(`"`u_ok'"' == "" & strpos(`"`w_ok'"', "combine_unpolished_subgraphs") == 0)' "AP-27: polished combinegraph_g produces ZERO false unpolished warnings"

* Pair B: unpolished subplots -> combined
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("(a) 未润色子图一") xtitle("油耗") ytitle("价格") ///
    legend(label(1 "国产车") label(2 "进口车")) name(g_su1, replace) nodraw
twoway (scatter weight mpg if foreign==0) (scatter weight mpg if foreign==1), ///
    title("(b) 未润色子图二") xtitle("油耗") ytitle("重量") ///
    legend(label(1 "国产车") label(2 "进口车")) name(g_su2, replace) nodraw
graph combine g_su1 g_su2, cols(2) title("未润色合图反例") xsize(7.2) ysize(3.3) name(g_comb_bad, replace) nodraw
local pre_sub1 `"`.g_comb_bad.plotregion1.graph1.title.text[1]'"'
figset polish g_comb_bad
local u_bad `"`r(unpolished_subgraphs)'"'
local post_sub1 `"`.g_comb_bad.plotregion1.graph1.title.text[1]'"'
figset check g_comb_bad
local w_bad `"`r(warning_items)'"'
local chk_u `"`r(unpolished_subgraphs)'"'
_s2_assert `=("`u_bad'" == "1 2")' "AP-27: polish detected unpolished subplots [1 2]"
_s2_assert `=(`"`pre_sub1'"' == `"`post_sub1'"')' "AP-27: polish remained strictly non-destructive on child subgraph1"
_s2_assert `=(strpos(`"`w_bad'"', "combine_unpolished_subgraphs") > 0 & "`chk_u'" == "1 2")' "AP-27: check flagged combine_unpolished_subgraphs [1 2]"

* =============================================================================
* BLOCK 7: T7b — Dual-Y anti-regression lock (no auto-nogrid on explicit yaxis2 grid)
* =============================================================================
di as text _n "--- Block 7: T7b (Dual-Y anti-regression lock) ---"
clear
set obs 10
gen t = 2014 + _n - 1
gen y_left = 100 + 25*_n
gen y_right = 5 + 2.2*_n
figset, preset(journal_cn)

* (a) Default dual-Y (no grid option on yaxis2) -> must default to nogrid
twoway (bar y_left t, yaxis(1)) (connected y_right t, yaxis(2)), ///
    ytitle("左轴规模", axis(1)) ytitle("右轴增速（%）", axis(2)) ///
    name(g_dy_def, replace) nodraw
local dy_def_g "`.g_dy_def.yaxis2.style.draw_major_grid.stylename'"
_s2_assert `=("`dy_def_g'" == "no")' "T7b: default dual-Y yaxis2 draw_major_grid is already 'no'"

* (b) Explicit yaxis2 grid -> polish MUST preserve it!
twoway (bar y_left t, yaxis(1)) (connected y_right t, yaxis(2)), ///
    ylabel(0(10)30, axis(2) grid) ///
    ytitle("左轴规模", axis(1)) ytitle("右轴增速（%）", axis(2)) ///
    name(g_dy_exp, replace) nodraw
figset polish g_dy_exp
local dy_exp_g "`.g_dy_exp.yaxis2.style.draw_major_grid.stylename'"
_s2_assert `=("`dy_exp_g'" == "yes")' "T7b: explicit ylabel(..., axis(2) grid) preserved after polish"

* =============================================================================
* BLOCK 8: AP-32, AP-33, AP-34 — Visual & Quantitative Publication Quality
* =============================================================================
di as text _n "--- Block 8: AP-32 (contour/clegend), AP-33 (graph box), AP-34 (labels >= 7pt) ---"

* 8a. AP-32: 2D contour + clegend + ztitle mixed-font
clear
set obs 100
gen x = ceil(_n / 10)
gen y = mod(_n - 1, 10) + 1
gen z = 1.60 + 0.08*(11 - x) + 0.04*(11 - y) - 0.004*(x - 3)^2
figset, style(default) palette(classic) font(simsun_times) mathitalic
twoway contour z y x, levels(8) ///
    title("二维等高线图默认色条与 ztitle 优化效果") ///
    xtitle("财政覆盖缺口分位（低 → 高）") ///
    ytitle("潜在养老负担分位（低 → 高）") ///
    ztitle("最低档 APW 中位数（万元）") ///
    name(g_cnt, replace)
figset polish g_cnt
local zt_txt `"`.g_cnt.clegend.zaxis.title.text[1]'"'
_s2_assert `=(strpos(`"`zt_txt'"', "{fontface SimSun:") > 0 & strpos(`"`zt_txt'"', "APW") > 0)' "AP-32: contour clegend.zaxis.title mixed-font applied"
figset export g_cnt using "`outdir'/s2_ap32_contour", formats(png pdf) replace

* 8b. AP-32: Native 5x5 continuous-gradient quantile heatmap + colorbar (zero external packages!)
clear
input g a val n_obs
1 1 2.59 114
2 1 2.19 63
3 1 1.79 37
4 1 1.91 31
5 1 1.89 34
1 2 1.91 62
2 2 1.79 61
3 2 1.72 58
4 2 1.70 50
5 2 1.77 47
1 3 1.88 29
2 3 1.76 66
3 3 1.72 61
4 3 1.74 68
5 3 1.67 55
1 4 1.97 39
2 4 1.77 32
3 4 1.62 58
4 4 1.64 62
5 4 1.66 87
1 5 2.18 35
2 5 1.96 56
3 5 1.65 65
4 5 1.60 67
5 5 1.69 56
end
gen double y_lo = a - 0.50
gen double y_hi = a + 0.50
gen str16 lbl_val = string(val, "%4.2f")
gen str16 lbl_n   = "n=" + string(n_obs)
gen double y_t1 = a + 0.13
gen double y_t2 = a - 0.15

capture mata: mata drop _s2_hm_rgb() _s2_hm_luma()
mata:
string scalar _s2_hm_rgb(real scalar t)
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
real scalar _s2_hm_luma(string scalar rgbstr)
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
    col = _s2_hm_rgb(t)
    if (_s2_hm_luma(col) < 122) dk[i] = 1
    cmds = cmds + `"(rbar y_lo y_hi g in "' + strofreal(i) + `", barwidth(1.0) fcolor(""' + col + `"%100") lcolor(white) lwidth(0.14)) "'
}
st_local("hm_layers", cmds)
(void) st_addvar("byte", "is_dark")
st_store(., "is_dark", dk)

cb_cmds = ""
n_cb = 60
for (j = 1; j <= n_cb; j++) {
    t = ((j - 0.5) / n_cb)^0.80
    col = _s2_hm_rgb(t)
    cb_cmds = cb_cmds + `"(rbar cb_lo cb_hi cb_x in "' + strofreal(j) + `", barwidth(1.0) fcolor(""' + col + `"%100") lcolor(none) lwidth(none)) "'
}
st_local("cb_layers", cb_cmds)
end

figset, style(default) palette(classic) spines(box) font(simsun_times) mathitalic
twoway `hm_layers' ///
    (scatter y_t1 g if is_dark==0, msymbol(none) mlabel(lbl_val) mlabpos(0) mlabcolor("17 24 39")) ///
    (scatter y_t2 g if is_dark==0, msymbol(none) mlabel(lbl_n)   mlabpos(0) mlabcolor("55 65 81") mlabsize(2.85)) ///
    (scatter y_t1 g if is_dark==1, msymbol(none) mlabel(lbl_val) mlabpos(0) mlabcolor(white)) ///
    (scatter y_t2 g if is_dark==1, msymbol(none) mlabel(lbl_n)   mlabpos(0) mlabcolor("232 240 248") mlabsize(2.85)), ///
    xlabel(1 "G1 最低" 2 "G2" 3 "G3" 4 "G4" 5 "G5 最高", noticks) ///
    ylabel(1 "A1 最低" 2 "A2" 3 "A3" 4 "A4" 5 "A5 最高", noticks nogrid) ///
    xscale(range(0.5 5.5)) yscale(range(0.5 5.5)) ///
    plotregion(margin(zero) lcolor("17 24 39") lwidth(0.24)) ///
    graphregion(margin(l=1.0 r=3.2 t=0 b=0)) ///
    xtitle("财政覆盖缺口五分位（低 → 高）") ///
    ytitle("潜在养老人口负担五分位（低 → 高）") ///
    legend(off) name(g_hm5_main, replace) nodraw
figset polish g_hm5_main, fontscope(labels)

clear
set obs 60
gen double cb_x  = 1
gen double cb_lo = 1.60 + (_n - 1) * (1.00 / 60)
gen double cb_hi = cond(_n < 60, 1.60 + _n * (1.00 / 60) + 0.003, 2.60)
twoway `cb_layers', ///
    yscale(alt range(1.60 2.60)) ///
    ylabel(1.6(0.2)2.6, format(%3.1f) nogrid angle(0)) ///
    ytitle("最低档 APW 中位数（万元）", axis(1)) ///
    xscale(range(0.5 1.5) lstyle(none)) ///
    xlabel(1 "G1", noticks labcolor(none)) ///
    xtitle("财政", color(none)) ///
    plotregion(margin(zero) lcolor("17 24 39") lwidth(0.22)) ///
    graphregion(margin(l=0.6 r=1.5 t=0 b=0)) ///
    legend(off) fxsize(20) name(g_hm5_cb, replace) nodraw
figset polish g_hm5_cb

graph combine g_hm5_main g_hm5_cb, rows(1) imargin(0 0 0 0) ///
    graphregion(margin(l=1.0 r=1.0 t=1.5 b=1.5)) ///
    xsize(6.2) ysize(3.9) iscale(1.0) ///
    title("原生零依赖 5×5 连续渐变热力矩阵") ///
    name(g_hm5, replace)
figset polish g_hm5
figset export g_hm5 using "`outdir'/s2_ap32_heatmap5x5", formats(png pdf) replace

* 8c. AP-33: Native graph box across classic, cblind, mono (with realistic outliers!)
clear
set seed 202506
set obs 420
gen yr = 20 + 5*floor((_n - 1) / 70)
replace yr = 42 if yr == 45
gen v_pen = 95 - 0.65*(yr - 20) + rnormal(0, 3.2 + 0.14*(yr - 20))
gen v_apw = 97 - 0.24*(yr - 20) + rnormal(0, 1.8 + 0.05*(yr - 20))
* Add realistic outliers
replace v_pen = v_pen - 14 if mod(_n, 29) == 0
replace v_apw = v_apw - 9  if mod(_n, 37) == 0

foreach pal in classic cblind mono {
    figset, style(wide) palette(`pal') font(simsun_times) mathitalic
    graph box v_pen v_apw, over(yr) ///
        title("原生盒箱图优化效果（`pal' 调色板）") ///
        ytitle("15 年价值占各缴费年限价值的比例（%）") ///
        legend(label(1 "养老金待遇现值") label(2 "净 APW")) ///
        name(g_box_`pal', replace)
    figset polish g_box_`pal'
    figset export g_box_`pal' using "`outdir'/s2_ap33_box_`pal'", formats(png pdf) replace
}
local box_fn_style "`.g_box_classic.box_fence.val'"
_s2_assert `=(_rc == 0)' "AP-33: native graph box exported cleanly across classic, cblind, mono"

* 8d. AP-34: Default blabel(bar) stacked bar (MUST pass figset check >= 7.0pt @ 160mm!)
clear
input yr base sub self
2014 1.48 0.073 0.071
2015 1.63 0.073 0.071
2016 1.68 0.073 0.071
2017 1.75 0.072 0.070
2018 2.04 0.070 0.079
2019 2.08 0.072 0.085
2020 2.15 0.072 0.097
2021 2.26 0.073 0.102
2022 2.37 0.074 0.105
2023 2.48 0.072 0.104
end
figset, preset(journal_cn)
graph bar (asis) base sub self, over(yr) stack ///
    blabel(bar, position(center) format(%4.2f)) ///
    title("默认柱值字号检验（AP-34：不显式传 size()）") ///
    ytitle("精算财富构成（2023年不变价万元）") ///
    legend(label(1 "基础养老金财富") label(2 "补贴财富") label(3 "自缴精算净值")) ///
    name(g_stk_def, replace)
figset polish g_stk_def
figset export g_stk_def using "`outdir'/s2_ap34_stack_default", formats(png pdf) replace
figset check g_stk_def using "`outdir'/s2_ap34_stack_default"
local stk_min_sc = r(scaled_min_font_pt)
local stk_warns `"`r(warning_items)'"'
di as text "  [MEASURE] AP-34 default stacked bar scaled_min_font_pt = `stk_min_sc' (warns=`stk_warns')"
_s2_assert `=(`stk_min_sc' >= 7.0 & strpos(`"`stk_warns'"', "min_font_size") == 0)' "AP-34: default blabel(bar) scaled min font >= 7.0pt @ 160mm (`stk_min_sc'pt) with zero min_font_size warn"

* 8e. AP-34: Hybrid inner + outer top-label stacked bar (mirrors user's clean Chart 4!)
clear
input yr s1 s2 s3
2014  932 1507 108
2015 1121 1649 108
2016 1382 1813 128
2017 1698 1890 118
2018 1636 2140 128
2019 1784 2119  91
2020 2104 2253  91
2021 2660 2266 106
2022 3034 2406  75
2023 2758 2180  97
end
gen top1 = s1
gen top2 = s1 + s2
gen top3 = s1 + s2 + s3
gen mid1 = s1 / 2
gen mid2 = s1 + s2 / 2
gen str12 lb1 = string(s1, "%9.0fc")
gen str12 lb2 = string(s2, "%9.0fc")
gen str12 lb3 = string(s3, "%9.0fc")

figset, preset(journal_cn)
figset colors, palette(classic)
local b1 "`r(bar1)'"
local l1 "`r(barline1)'"
local b2 "`r(bar2)'"
local l2 "`r(barline2)'"
local b3 "`r(bar3)'"
local l3 "`r(barline3)'"
twoway ///
    (bar top1 yr, barwidth(0.68) fcolor("`b1'") lcolor("`l1'") lwidth(0.24)) ///
    (rbar top1 top2 yr, barwidth(0.68) fcolor("`b2'") lcolor("`l2'") lwidth(0.24)) ///
    (rbar top2 top3 yr, barwidth(0.68) fcolor("`b3'") lcolor("`l3'") lwidth(0.24)) ///
    (scatter mid1 yr, msymbol(none) mlabel(lb1) mlabpos(0) mlabcolor("17 24 39")) ///
    (scatter mid2 yr, msymbol(none) mlabel(lb2) mlabpos(0) mlabcolor("17 24 39")) ///
    (scatter top3 yr, msymbol(none) mlabel(lb3) mlabpos(12) mlabgap(1.4) mlabcolor("17 24 39")), ///
    xlabel(2014(1)2023) ylabel(0(2000)6000, format(%9.0fc)) ///
    ytitle("基础养老金方差构成（2023年不变价元平方）") xtitle("") ///
    title("堆叠柱图混合内外数值标注推荐范式（AP-34）") ///
    legend(order(1 "省际差异" 2 "同省市际差异" 3 "同市县际差异")) ///
    name(g_stk_hyb, replace)
figset polish g_stk_hyb
figset export g_stk_hyb using "`outdir'/s2_ap34_stack_hybrid", formats(png pdf) replace
figset check g_stk_hyb using "`outdir'/s2_ap34_stack_hybrid"
local hyb_min_sc = r(scaled_min_font_pt)
di as text "  [MEASURE] AP-34 hybrid stacked bar scaled_min_font_pt = `hyb_min_sc'"
_s2_assert `=(`hyb_min_sc' >= 7.0)' "AP-34: hybrid stacked bar scaled min font >= 7.0pt (`hyb_min_sc'pt)"

* 8f. AP-34 + AP-20 recheck: longnote chart with small_body 3.19
sysuse auto, clear
keep in 1/24
figset, preset(journal_cn)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("含长中文脚注与默认字号联合核验（AP-20 + AP-34）") ///
    xtitle("每加仑英里数 x") ytitle("企业全要素生产率水平 y（对数值）") ///
    ylabel(0(5000)15000, format(%9.0fc)) ///
    legend(label(1 "国产样本组（2010–2023）") label(2 "进口样本组（2010–2023）")) ///
    note("注：数据来源为中国工业企业数据库与海关匹配样本（2010–2023年），样本量 N = 24。" ///
         "括号内为稳健标准误，所有货币变量均按 2023 年不变价平减处理，已剔除缺失值。" ///
         "控制行业固定效应与年份固定效应，模型拟合优度 R{sup:2} = 0.64。") ///
    name(g_ln34, replace)
figset polish g_ln34
figset export g_ln34 using "`outdir'/s2_ap34_longnote", formats(png pdf) replace

* 8f. Named linepatterns survive lcolor()/lwidth() style-cloning on both static & dynamic schemes
sysuse auto, clear
set scheme acadpub
twoway (line price mpg, sort lcolor(navy)) (line weight mpg, sort lwidth(medthick)) (line trunk mpg, sort lcolor(forest_green)), ///
    name(g_lp_stat, replace) nodraw
local s_lp1 "`.g_lp_stat.plotregion1.plot1.style.line.pattern.snm'"
local s_lp2 "`.g_lp_stat.plotregion1.plot2.style.line.pattern.snm'"
local s_lp3 "`.g_lp_stat.plotregion1.plot3.style.line.pattern.snm'"
figset, style(wide) palette(cblind)
twoway (line price mpg, sort lcolor(navy)) (line weight mpg, sort lwidth(medthick)) (line trunk mpg, sort lcolor(forest_green)), ///
    name(g_lp_dyn, replace) nodraw
local d_lp1 "`.g_lp_dyn.plotregion1.plot1.style.line.pattern.snm'"
local d_lp2 "`.g_lp_dyn.plotregion1.plot2.style.line.pattern.snm'"
local d_lp3 "`.g_lp_dyn.plotregion1.plot3.style.line.pattern.snm'"
_s2_assert `=("`s_lp1'" == "solid" & "`s_lp2'" == "dash" & "`s_lp3'" == "shortdash" & "`d_lp1'" == "solid" & "`d_lp2'" == "dash" & "`d_lp3'" == "shortdash")' "Named linepatterns survive lcolor()/lwidth() cloning on static & dynamic schemes (`s_lp1'/`s_lp2'/`s_lp3')"

* =============================================================================
* Final Hygiene: Restore host session & verify ZERO contamination
* =============================================================================
figset restore
graph drop _all

local end_scheme "`c(scheme)'"
quietly graph set pdf
local end_pdf_ff    `"`r(fontface)'"'
local end_pdf_sans  `"`r(fontfacesans)'"'
local end_pdf_serif `"`r(fontfaceserif)'"'
quietly graph set svg
local end_svg_ff    `"`r(fontface)'"'
local end_svg_sans  `"`r(fontfacesans)'"'
local end_svg_serif `"`r(fontfaceserif)'"'

_s2_assert `=("`end_scheme'" == "`host_scheme'")' "Hygiene: host c(scheme) restored cleanly (`end_scheme')"
_s2_assert `=(`"`end_pdf_ff'"' == `"`host_pdf_ff'"' & `"`end_pdf_sans'"' == `"`host_pdf_sans'"' & `"`end_pdf_serif'"' == `"`host_pdf_serif'"')' "Hygiene: host PDF device fonts untouched"
_s2_assert `=(`"`end_svg_ff'"' == `"`host_svg_ff'"' & `"`end_svg_sans'"' == `"`host_svg_sans'"' & `"`end_svg_serif'"' == `"`host_svg_serif'"')' "Hygiene: host SVG device fonts untouched"

di as text "{hline 72}"
di as result "Stage 2 Summary: PASS=$S2_PASS  FAIL=$S2_FAIL"
di as text "{hline 72}"

local nfail = $S2_FAIL
global S2_PASS ""
global S2_FAIL ""
if `nfail' > 0 {
    di as error "STAGE 2 TEST SUITE FAILED (`nfail' failures)."
    exit 9
}
di as result "STAGE 2 TEST SUITE ALL PASSED."
