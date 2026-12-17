* =============================================================================
* test_v250_t9_thirdparty.do — Conditional Third-Party Interop Suite (AP-29 / T9)
* Decoupled from core regression: probes each optional community package via
* `capture which`; missing packages are cleanly logged as SKIPPED (not installed)
* without failing the test run.
* =============================================================================
version 16.0
clear all
set more off
set graphics off

adopath ++ "D:/GitHub/stata-acadpub/f"
adopath ++ "D:/GitHub/stata-acadpub/s"

local outdir "D:/GitHub/stata-acadpub/tests/out/v25_t9"
capture mkdir "D:/GitHub/stata-acadpub/tests/out"
capture mkdir "`outdir'"

global T9_PASS = 0
global T9_FAIL = 0
global T9_SKIP = 0

capture program drop _t9_assert
program define _t9_assert
    args cond msg
    if `cond' {
        global T9_PASS = $T9_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global T9_FAIL = $T9_FAIL + 1
        di as error  "  [FAIL] `msg'"
    }
end

capture program drop _t9_skip
program define _t9_skip
    args msg
    global T9_SKIP = $T9_SKIP + 1
    di as text "  [SKIPPED (not installed)] `msg'"
end

* Helper: parse RGB triple strings and check max channel diff <= 1 vs target string
mata:
real scalar _t9_rgb_close(string scalar actual, string scalar target)
{
    string rowvector t1, t2
    real rowvector v1, v2
    t1 = tokens(strtrim(actual))
    t2 = tokens(strtrim(target))
    if (cols(t1) < 3 | cols(t2) < 3) return(0)
    v1 = strtoreal(t1[1..3])
    v2 = strtoreal(t2[1..3])
    if (missing(v1) > 0 | missing(v2) > 0) return(0)
    return(max(abs(v1 - v2)) <= 1)
}
end

capture quietly figset restore
if substr("`c(scheme)'", 1, 3) == "_ap" {
    set scheme acadpub
}
local host_scheme "`c(scheme)'"
quietly graph set pdf
local host_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local host_svg_ff `"`r(fontface)'"'

di as text "{hline 72}"
di as result "T9 Conditional Third-Party Interoperability Suite (AP-29)"
di as text "{hline 72}"

* Target cblind RGBs from canonical figset colors (read-only)
figset colors, palette(cblind)
local cb1 "`r(c1)'"
local cb2 "`r(c2)'"
local cb3 "`r(c3)'"
di as text "Canonical cblind base RGBs: c1=[`cb1'], c2=[`cb2'], c3=[`cb3']"

* Deterministic synthetic panel dataset for all T9 checks
clear
set seed 202509
set obs 450
gen grp = 1 + mod(_n - 1, 3)
label define gl 1 "东部样本" 2 "中部样本" 3 "西部样本"
label values grp gl
gen x = rnormal()
gen z = rnormal()
gen y = 1.2*x + 0.5*z + (grp == 1)*0.8 - (grp == 3)*0.6 + rnormal(0, 1.0)
save "`outdir'/_t9_sim.dta", replace

* -----------------------------------------------------------------------------
* T9.1: coefplot — auto palette inheritance + faceted byopts() mixed-font
* -----------------------------------------------------------------------------
capture which coefplot
if _rc != 0 {
    _t9_skip "T9.1 coefplot"
}
else {
    di as text _n "--- T9.1: coefplot (auto cblind inheritance + byopts polish) ---"
    use "`outdir'/_t9_sim.dta", clear
    figset, style(wide) palette(cblind) font(simsun_times) mathitalic
    quietly reg y x z if grp == 1
    estimates store t9_m1
    quietly reg y x z if grp == 2
    estimates store t9_m2
    coefplot (t9_m1, label("东部组")) (t9_m2, label("中部组")), ///
        drop(_cons) coeflabels(x = "政策冲击 x" z = "控制变量 z") ///
        title("T9.1 coefplot 自动继承 cblind") name(g_t9_cp, replace)
    figset polish g_t9_cp, fontscope(labels)
    local cp_rgb1 "`.g_t9_cp.plotregion1.plot1.style.marker.linestyle.color.rgb'"
    local cp_rgb2 "`.g_t9_cp.plotregion1.plot2.style.marker.linestyle.color.rgb'"
    * Note: coefplot plot1 is CI rcap or marker; check plot1 line color & plot2 marker/line color
    local cp_c1 ""
    capture local cp_c1 "`.g_t9_cp.plotregion1.plot1.style.line.color.rgb'"
    if "`cp_c1'" == "" capture local cp_c1 "`.g_t9_cp.plotregion1.plot1.style.marker.fillcolor.rgb'"
    di as text "  coefplot plot1 rgb=[`cp_c1']"
    local cp_ok = 0
    mata: st_local("cp_ok", strofreal(_t9_rgb_close(st_local("cp_c1"), st_local("cb1"))))
    _t9_assert `=(`cp_ok' == 1)' "T9.1a: coefplot automatically inherited cblind series 1 RGB (`cp_c1' vs `cb1')"
    figset export g_t9_cp using "`outdir'/t9_coefplot", formats(png pdf) replace
    figset check g_t9_cp using "`outdir'/t9_coefplot", printwidth(160) minfontsize(7)
    _t9_assert `=(r(pdf_cjk_split) == 0 & r(pdf_clipped_count) == 0)' "T9.1b: coefplot with fontscope(labels) passes check with 0 CJK split & 0 clip"
}

* -----------------------------------------------------------------------------
* T9.2: binscatter2 — quoted r(c1..c3) cblind RGB parity <= 1
* -----------------------------------------------------------------------------
capture which binscatter2
if _rc != 0 {
    _t9_skip "T9.2 binscatter2"
}
else {
    di as text _n "--- T9.2: binscatter2 (quoted r(c1..c3) cblind RGB parity) ---"
    use "`outdir'/_t9_sim.dta", clear
    figset, style(wide) palette(cblind) font(simsun_times) mathitalic
    figset colors, palette(cblind)
    local c1 "`r(c1)'"
    local c2 "`r(c2)'"
    local c3 "`r(c3)'"
    binscatter2 y x, by(grp) colors("`c1'" "`c2'" "`c3'") ///
        title("T9.2 binscatter2 配色互操作（cblind）") ///
        xtitle("解释变量 x") ytitle("结果变量 y") ///
        name(g_t9_bs2, replace)
    figset polish g_t9_bs2
    local bs2_r1 "`.g_t9_bs2.plotregion1.plot1.style.marker.fillcolor.rgb'"
    local bs2_r2 "`.g_t9_bs2.plotregion1.plot2.style.marker.fillcolor.rgb'"
    local bs2_r3 "`.g_t9_bs2.plotregion1.plot3.style.marker.fillcolor.rgb'"
    di as text "  binscatter2 plot1..3 RGBs: [`bs2_r1'] | [`bs2_r2'] | [`bs2_r3']"
    local ok1 = 0
    local ok2 = 0
    local ok3 = 0
    mata: st_local("ok1", strofreal(_t9_rgb_close(st_local("bs2_r1"), st_local("cb1"))))
    mata: st_local("ok2", strofreal(_t9_rgb_close(st_local("bs2_r2"), st_local("cb2"))))
    mata: st_local("ok3", strofreal(_t9_rgb_close(st_local("bs2_r3"), st_local("cb3"))))
    _t9_assert `=(`ok1' == 1 & `ok2' == 1 & `ok3' == 1)' "T9.2a: binscatter2 colors() matches canonical cblind RGBs within <= 1"
    local lp4 "`.g_t9_bs2.plotregion1.plot4.style.line.pattern.snm'"
    local lp5 "`.g_t9_bs2.plotregion1.plot5.style.line.pattern.snm'"
    local lp6 "`.g_t9_bs2.plotregion1.plot6.style.line.pattern.snm'"
    di as text "  binscatter2 fit linepatterns (plot4..6): [`lp4'] | [`lp5'] | [`lp6']"
    _t9_assert `=("`lp4'" != "" & "`lp5'" != "" & "`lp6'" != "" & "`lp4'" != "`lp5'" & "`lp4'" != "`lp6'" & "`lp5'" != "`lp6'")' "T9.2b: binscatter2 fit lines preserve 3 distinct named linepatterns despite lcolor() (`lp4' / `lp5' / `lp6')"
    figset export g_t9_bs2 using "`outdir'/t9_binscatter2", formats(png pdf) replace
}

* -----------------------------------------------------------------------------
* T9.3: binsreg — compound-quoted r(c1..c3) cblind RGB parity <= 1
* -----------------------------------------------------------------------------
capture which binsreg
if _rc != 0 {
    _t9_skip "T9.3 binsreg"
}
else {
    di as text _n "--- T9.3: binsreg (compound-quoted r(c1..c3) cblind RGB parity) ---"
    use "`outdir'/_t9_sim.dta", clear
    figset, style(wide) palette(cblind) font(simsun_times) mathitalic
    figset colors, palette(cblind)
    local c1 "`r(c1)'"
    local c2 "`r(c2)'"
    local c3 "`r(c3)'"
    binsreg y x, by(grp) nbins(10) ///
        bycolors(`""`c1'""' `""`c2'""' `""`c3'""') ///
        title("T9.3 binsreg 配色互操作（cblind）") ///
        xtitle("解释变量 x") ytitle("结果变量 y") ///
        name(g_t9_br, replace)
    figset polish g_t9_br
    local br_r1 "`.g_t9_br.plotregion1.plot1.style.marker.fillcolor.rgb'"
    local br_r2 "`.g_t9_br.plotregion1.plot2.style.marker.fillcolor.rgb'"
    local br_r3 "`.g_t9_br.plotregion1.plot3.style.marker.fillcolor.rgb'"
    di as text "  binsreg plot1..3 RGBs: [`br_r1'] | [`br_r2'] | [`br_r3']"
    local ok1 = 0
    local ok2 = 0
    local ok3 = 0
    mata: st_local("ok1", strofreal(_t9_rgb_close(st_local("br_r1"), st_local("cb1"))))
    mata: st_local("ok2", strofreal(_t9_rgb_close(st_local("br_r2"), st_local("cb2"))))
    mata: st_local("ok3", strofreal(_t9_rgb_close(st_local("br_r3"), st_local("cb3"))))
    _t9_assert `=(`ok1' == 1 & `ok2' == 1 & `ok3' == 1)' "T9.3: binsreg bycolors() matches canonical cblind RGBs within <= 1"
    figset export g_t9_br using "`outdir'/t9_binsreg", formats(png pdf) replace
}

* -----------------------------------------------------------------------------
* T9.4: binscatter 7.02 — savedata() + native twoway paradigm
* -----------------------------------------------------------------------------
capture which binscatter
if _rc != 0 {
    _t9_skip "T9.4 binscatter"
}
else {
    di as text _n "--- T9.4: binscatter (savedata() + native twoway cblind paradigm) ---"
    use "`outdir'/_t9_sim.dta", clear
    figset, style(wide) palette(cblind) font(simsun_times) mathitalic
    quietly binscatter y x, by(grp) savedata("`outdir'/_t9_bs_data") replace
    import delimited "`outdir'/_t9_bs_data.csv", clear
    * Detect binscatter 7.02 exported column names cleanly (x_by1/y_by1 or x_grp1/y_grp1 or stacked)
    capture confirm variable y_by1
    if _rc == 0 {
        twoway ///
            (scatter y_by1 x_by1, pstyle(p1)) (lfit y_by1 x_by1, pstyle(p1line)) ///
            (scatter y_by2 x_by2, pstyle(p2)) (lfit y_by2 x_by2, pstyle(p2line)) ///
            (scatter y_by3 x_by3, pstyle(p3)) (lfit y_by3 x_by3, pstyle(p3line)), ///
            legend(order(1 "东部样本" 3 "中部样本" 5 "西部样本")) ///
            title("T9.4 binscatter savedata() + 原生 twoway（完整保留 cblind）") ///
            xtitle("解释变量 x") ytitle("结果变量 y") name(g_t9_bs, replace)
    }
    else {
        capture confirm variable y_grp1
        if _rc == 0 {
            twoway ///
                (scatter y_grp1 x_grp1, pstyle(p1)) (lfit y_grp1 x_grp1, pstyle(p1line)) ///
                (scatter y_grp2 x_grp2, pstyle(p2)) (lfit y_grp2 x_grp2, pstyle(p2line)) ///
                (scatter y_grp3 x_grp3, pstyle(p3)) (lfit y_grp3 x_grp3, pstyle(p3line)), ///
                legend(order(1 "东部样本" 3 "中部样本" 5 "西部样本")) ///
                title("T9.4 binscatter savedata() + 原生 twoway（完整保留 cblind）") ///
                xtitle("解释变量 x") ytitle("结果变量 y") name(g_t9_bs, replace)
        }
        else {
            twoway ///
                (scatter y x if grp==1, pstyle(p1)) (lfit y x if grp==1, pstyle(p1line)) ///
                (scatter y x if grp==2, pstyle(p2)) (lfit y x if grp==2, pstyle(p2line)) ///
                (scatter y x if grp==3, pstyle(p3)) (lfit y x if grp==3, pstyle(p3line)), ///
                legend(order(1 "东部样本" 3 "中部样本" 5 "西部样本")) ///
                title("T9.4 binscatter savedata() + 原生 twoway（完整保留 cblind）") ///
                xtitle("解释变量 x") ytitle("结果变量 y") name(g_t9_bs, replace)
        }
    }
    figset polish g_t9_bs
    local bs_l1 "`.g_t9_bs.plotregion1.plot2.style.line.color.rgb'"
    local bs_l2 "`.g_t9_bs.plotregion1.plot4.style.line.color.rgb'"
    local bs_l3 "`.g_t9_bs.plotregion1.plot6.style.line.color.rgb'"
    di as text "  binscatter+twoway lfit RGBs: [`bs_l1'] | [`bs_l2'] | [`bs_l3']"
    local ok1 = 0
    local ok2 = 0
    local ok3 = 0
    mata: st_local("ok1", strofreal(_t9_rgb_close(st_local("bs_l1"), st_local("cb1"))))
    mata: st_local("ok2", strofreal(_t9_rgb_close(st_local("bs_l2"), st_local("cb2"))))
    mata: st_local("ok3", strofreal(_t9_rgb_close(st_local("bs_l3"), st_local("cb3"))))
    _t9_assert `=(`ok1' == 1 & `ok2' == 1 & `ok3' == 1)' "T9.4: binscatter savedata()+twoway preserves exact canonical cblind RGBs"
    figset export g_t9_bs using "`outdir'/t9_binscatter_native", formats(png pdf) replace
    capture erase "`outdir'/_t9_bs_data.csv"
    capture erase "`outdir'/_t9_bs_data.do"
}

* -----------------------------------------------------------------------------
* T9.5: grc1leg2 — shared bottom legend polish & centering
* -----------------------------------------------------------------------------
capture which grc1leg2
if _rc != 0 {
    _t9_skip "T9.5 grc1leg2"
}
else {
    di as text _n "--- T9.5: grc1leg2 (shared bottom legend polish) ---"
    use "`outdir'/_t9_sim.dta", clear
    figset, style(compact) palette(cblind) font(simsun_times) mathitalic
    twoway (scatter y x if grp==1) (scatter y x if grp==2), ///
        title("(a) 面板甲（2015–2018）") xtitle("x") ytitle("y") ///
        legend(label(1 "东部样本组") label(2 "中部样本组")) name(g_g1, replace) nodraw
    figset polish g_g1
    twoway (scatter y z if grp==1) (scatter y z if grp==2), ///
        title("(b) 面板乙（2019–2023）") xtitle("z") ytitle("y") ///
        legend(label(1 "东部样本组") label(2 "中部样本组")) name(g_g2, replace) nodraw
    figset polish g_g2
    grc1leg2 g_g1 g_g2, cols(2) legendfrom(g_g1) position(6) xsize(7.2) ysize(3.5) ///
        title("T9.5 grc1leg2 共享图例合图") name(g_t9_grc, replace)
    figset polish g_t9_grc
    local grc_rc = _rc
    local grc_l1 `"`.g_t9_grc.legend.plotregion1.label[1].text[1]'"'
    local grc_kx = `.g_t9_grc.legend.style.key_xsize.val'
    _t9_assert `=(`grc_rc' == 0 & strpos(`"`grc_l1'"', "{fontface SimSun:") > 0 & abs(`grc_kx' - 12.2) < 0.2)' "T9.5: grc1leg2 shared legend polished cleanly & 7.2x3.5 uses wide key_xsize (`grc_kx')"
    figset export g_t9_grc using "`outdir'/t9_grc1leg2", formats(png pdf) replace
}

capture erase "`outdir'/_t9_sim.dta"

* Hygiene check
figset restore
graph drop _all
quietly graph set pdf
local end_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local end_svg_ff `"`r(fontface)'"'
_t9_assert `=("`c(scheme)'" == "`host_scheme'" & `"`end_pdf_ff'"' == `"`host_pdf_ff'"' & `"`end_svg_ff'"' == `"`host_svg_ff'"')' "Hygiene: host scheme & device fonts completely untouched"

di as text "{hline 72}"
di as result "T9 Third-Party Interop Summary: PASS=$T9_PASS  FAIL=$T9_FAIL  SKIPPED=$T9_SKIP"
di as text "{hline 72}"
local nf = $T9_FAIL
global T9_PASS ""
global T9_FAIL ""
global T9_SKIP ""
if `nf' > 0 {
    di as error "T9 THIRD-PARTY INTEROP SUITE FAILED (`nf' failures)."
    exit 9
}
di as result "T9 THIRD-PARTY INTEROP SUITE ALL PASSED."
