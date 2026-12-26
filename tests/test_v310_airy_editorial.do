* =============================================================================
* test_v310_airy_editorial.do — Isolated Verification Suite for v3.1.0
* Verifies the Airy Editorial & Cross-Theme Unified Architecture:
*   (A) Layer 1 static + dynamic geometry tokens (slate axes/spines, ticks,
*       print-safe grid #E4E8EE 0.18, axis_title_gap, slim linewidths, complete
*       slides typography & projection lift, white 0.18 inside bar dividers,
*       mono wide-gamut Gray>190 slate edge protection, dynamic jewel pmark &
*       matrix/fp sync, borderless CI %20 / %24)
*   (B) Borderless CI pixel, vector & all-8-palette minimum ink proof (>=10% ink)
*   (C) All 8 palettes + diverging/diverging_rev pass BOTH Rec.601 >= 15 AND
*       CIE L* >= 8.0 bar separation with ZERO bar_grayscale_collision warnings
*       (plus 4-bar mono gamut check >= 15 / dL* >= 12)
*   (D) Cross-command bar parity across 6 Stata bar families
*   (E) polish + noautolegend CJK compaction AND multi-line CJK+longer-ASCII guard
*   (F) Cold LiveGPH figset use round-trip + cold-session fixmarkers recovery
*       (._scheme.scheme_name fix) + slides fixmarkers & panelstrip sizing + hygiene
*
* Pure Stata 16.0+ & Mata (+ optional Windows .NET Bitmap pixel readback);
* zero third-party packages; run from repository root.
* =============================================================================
version 16.0
clear all
set more off
set graphics off
set seed 20261226

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "test_v310 error: run from repository root containing f/figset.ado"
    exit 601
}

adopath ++ "f"
adopath ++ "s"
discard

local outdir "tests/out/v31"
capture mkdir "tests/out"
capture mkdir "`outdir'"

global V31_PASS = 0
global V31_FAIL = 0

capture program drop _v31_assert
program define _v31_assert
    args cond msg
    if (`cond') {
        global V31_PASS = $V31_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global V31_FAIL = $V31_FAIL + 1
        di as error  "  [FAIL] `msg'"
    }
end

mata:
real scalar _v31_scheme_has(string scalar fn, string scalar exact)
{
    real scalar fh
    string scalar ln
    fh = _fopen(fn, "r")
    if (fh < 0) return(0)
    while ((ln = fget(fh)) != J(0, 0, "")) {
        ln = stritrim(strtrim(subinstr(ln, char(13), "", .)))
        if (ln == exact) {
            fclose(fh)
            return(1)
        }
    }
    fclose(fh)
    return(0)
}

string scalar _v31_readall(string scalar fn)
{
    real scalar fh
    string scalar s, ln
    fh = _fopen(fn, "r")
    if (fh < 0) return("")
    s = ""
    while ((ln = fget(fh)) != J(0, 0, "")) s = s + ln + char(10)
    fclose(fh)
    return(s)
}

real scalar _v31_spec_ink_pct(string scalar spec)
{
    string scalar s, rgbp, opp
    real scalar p, op, g
    real rowvector rgb, eff
    s = strtrim(spec)
    p = strpos(s, "%")
    if (p > 0) {
        rgbp = strtrim(substr(s, 1, p - 1))
        opp  = strtrim(substr(s, p + 1, .))
        op   = strtoreal(opp) / 100.0
    }
    else {
        rgbp = s
        op   = 1.0
    }
    rgb = strtoreal(tokens(rgbp)[1..3])
    eff = round(op :* rgb :+ (1.0 - op) * 255.0)
    g   = 0.299 * eff[1] + 0.587 * eff[2] + 0.114 * eff[3]
    return(100.0 * (1.0 - g / 255.0))
}
end

* Snapshot clean host baseline
macro drop FIGSET_*
capture set scheme stcolor
if _rc != 0 set scheme s2color
local host_scheme "`c(scheme)'"
quietly graph set pdf
local host_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local host_svg_ff `"`r(fontface)'"'

di as text "{hline 74}"
di as result "v3.1.0 Airy Editorial & Cross-Theme Verification Suite"
di as result "Stata `c(stata_version)' | OS `c(os)'"
di as text "{hline 74}"

* =============================================================================
* PART A: Layer 1 Static + Dynamic Geometry, Slides Hierarchy & Mono Protection
* =============================================================================
di as text _n "--- Part A: Layer 1 Geometry, Slides Lift, Dynamic pmark & Mono Protection ---"

* A1. Static scheme-acadfig.scheme exact v3.1.0 tokens
quietly findfile "scheme-acadfig.scheme"
local s_stat `"`r(fn)'"'
local ok_a1 = 0
mata:
f = st_local("s_stat")
ok = 1
ok = ok & _v31_scheme_has(f, `"color axisline "75 85 99""')
ok = ok & _v31_scheme_has(f, "linewidth axisline 0.18")
ok = ok & _v31_scheme_has(f, "gsize tick 0.88")
ok = ok & _v31_scheme_has(f, "gsize axis_title_gap 1.45")
ok = ok & _v31_scheme_has(f, `"color grid "228 232 238""')
ok = ok & _v31_scheme_has(f, "linewidth grid 0.18")
ok = ok & _v31_scheme_has(f, "linewidth p1line 0.40")
ok = ok & _v31_scheme_has(f, "linewidth p2line 0.36")
ok = ok & _v31_scheme_has(f, "linepattern p1line solid")
ok = ok & _v31_scheme_has(f, "linepattern p2line dash")
ok = ok & _v31_scheme_has(f, `"color p1bar "84 132 164%88""')
ok = ok & _v31_scheme_has(f, `"color p1barline "255 255 255""')
ok = ok & _v31_scheme_has(f, "linewidth p1bar 0.18")
ok = ok & _v31_scheme_has(f, "alignstroke p1bar inside")
ok = ok & _v31_scheme_has(f, `"color ci_area "30 88 116%20""')
ok = ok & _v31_scheme_has(f, "linewidth ci_area none")
ok = ok & _v31_scheme_has(f, `"color ci2_area "176 82 54%20""')
ok = ok & _v31_scheme_has(f, "linewidth histogram 0.14")
st_local("ok_a1", strofreal(ok))
end
_v31_assert `=(`ok_a1' == 1)' "A1: static scheme-acadfig.scheme matches all v3.1.0 airy & print-safe tokens"

* A2. Dynamic wide + spines(box) slate frame & dynamic jewel pmark/matrix/fp sync on forest
figset set, style(wide) palette(forest) spines(box)
quietly findfile "scheme-`c(scheme)'.scheme"
local s_wbox `"`r(fn)'"'
local ok_a2 = 0
mata:
f = st_local("s_wbox")
ok = _v31_scheme_has(f, "gsize axis_title_gap 1.35") & ///
     _v31_scheme_has(f, `"color plotregion_line "75 85 99""') & ///
     _v31_scheme_has(f, "linewidth plotregion 0.18") & ///
     _v31_scheme_has(f, `"color pmarkfill "69 139 104%76""') & ///
     _v31_scheme_has(f, `"color pmarkline "12 83 48%94""') & ///
     _v31_scheme_has(f, `"color matrix "16 106 62""') & ///
     _v31_scheme_has(f, `"color fp "16 106 62""')
st_local("ok_a2", strofreal(ok))
end
_v31_assert `=(`ok_a2' == 1)' "A2: dynamic forest wide+box syncs slate frame, jewel pmarkfill/line, matrix & forestplot colors"

* A3. Slides full typography hierarchy & synchronized projection weight lift
figset set, style(slides) palette(classic) spines(open)
quietly findfile "scheme-`c(scheme)'.scheme"
local s_sld `"`r(fn)'"'
local ok_a3 = 0
mata:
f = st_local("s_sld")
ok = _v31_scheme_has(f, "gsize heading 4.30") & ///
     _v31_scheme_has(f, "gsize subheading 4.05") & ///
     _v31_scheme_has(f, "gsize axis_title 3.90") & ///
     _v31_scheme_has(f, "gsize tick_label 3.65") & ///
     _v31_scheme_has(f, "gsize pbarlabel 3.45") & ///
     _v31_scheme_has(f, `"color axisline "55 65 81""') & ///
     _v31_scheme_has(f, "linewidth axisline 0.24") & ///
     _v31_scheme_has(f, "linewidth tick 0.22") & ///
     _v31_scheme_has(f, `"color grid "218 224 232""') & ///
     _v31_scheme_has(f, "linewidth grid 0.22") & ///
     _v31_scheme_has(f, "linewidth p1line 0.50") & ///
     _v31_scheme_has(f, "linewidth p5line 0.46") & ///
     _v31_scheme_has(f, "linewidth pbox 0.28") & ///
     _v31_scheme_has(f, "linewidth p1area 0.46") & ///
     _v31_scheme_has(f, "linewidth xyline 0.28") & ///
     _v31_scheme_has(f, `"color ci_area "30 88 116%24""') & ///
     _v31_scheme_has(f, "linewidth ci_area none") & ///
     _v31_scheme_has(f, "linewidth p1mark 0.24") & ///
     _v31_scheme_has(f, "linewidth histogram 0.18")
st_local("ok_a3", strofreal(ok))
end
_v31_assert `=(`ok_a3' == 1)' "A3: slides preserves strict heading>subheading>axis_title>tick_label hierarchy & full projection lift"

* A4. Mono pale-bar edge protection applies strictly to bars with composited Gray601 > 190 (steps 3, 7, 9)
figset set, style(default) palette(mono)
quietly findfile "scheme-`c(scheme)'.scheme"
local s_mono `"`r(fn)'"'
local ok_a4 = 0
mata:
f = st_local("s_mono")
ok = _v31_scheme_has(f, `"color p1barline "255 255 255""') & ///
     _v31_scheme_has(f, `"color p2barline "255 255 255""') & ///
     _v31_scheme_has(f, `"color p3barline "148 156 166""') & ///
     _v31_scheme_has(f, `"color p4barline "255 255 255""') & ///
     _v31_scheme_has(f, `"color p7barline "148 156 166""') & ///
     _v31_scheme_has(f, `"color p9barline "148 156 166""')
st_local("ok_a4", strofreal(ok))
end
_v31_assert `=(`ok_a4' == 1)' "A4: mono wide-gamut protects only pale Gray>190 bars (3,7,9) with darker slate 148 156 166"

* =============================================================================
* PART B: Borderless CI Vector/Pixel Proof & All-8-Palette Minimum Ink (>=10%)
* =============================================================================
di as text _n "--- Part B: Borderless CI Ribbon Vector, Pixel & All-8 Minimum Ink Proof ---"

clear
set obs 40
gen double x = (_n - 1) / 39 * 10
gen double y = 2.0 + 0.65 * x + rnormal(0, 1.4)
gen double fit = 2.0 + 0.65 * x
gen double lo  = fit - 2.2
gen double hi  = fit + 2.2

figset set, style(default) palette(classic)
twoway (lfitci y x), title("Lfitci Borderless CI Proof") name(g_v31_ci, replace) nodraw
local ci_fc "`.g_v31_ci.plotregion1.plot1.style.area.shadestyle.color.rgb'"
local ci_op "`.g_v31_ci.plotregion1.plot1.style.area.shadestyle.color.opacity'"
local ci_lw "`.g_v31_ci.plotregion1.plot1.style.area.linestyle.width.stylename'"
_v31_assert `=("`ci_fc'" == "30 88 116" & "`ci_op'" == "20" & "`ci_lw'" == "none")' ///
    "B1: lfitci inherits ci_area (30 88 116%20) with linewidth=none"

figset export g_v31_ci using "`outdir'/v31_lfitci", formats(svg png) dpi(180) replace

local svg_ci_ok = 0
mata:
sv = _v31_readall("`outdir'/v31_lfitci.svg")
st_local("svg_ci_ok", strofreal(strpos(sv, "fill:#1E5874;fill-opacity:0.20") > 0))
end
_v31_assert `=(`svg_ci_ok' == 1)' "B2: exported SVG contains exact printable gossamer fill:#1E5874;fill-opacity:0.20 ribbon"

quietly figset colors, palette(classic)
local c_ci1 "`r(ci1)'"
twoway (rarea hi lo x, fcolor("`c_ci1'") lwidth(none)), ///
    yscale(range(0 12)) xscale(range(0 10)) ///
    ylabel(none) xlabel(none) ytitle("") xtitle("") legend(off) ///
    graphregion(margin(zero)) plotregion(margin(zero) lstyle(none)) ///
    name(g_v31_rarea, replace) nodraw
figset export g_v31_rarea using "`outdir'/v31_rarea_px", formats(png svg) dpi(150) replace

local svg_ra_ok = 0
mata:
sv2 = _v31_readall("`outdir'/v31_rarea_px.svg")
st_local("svg_ra_ok", strofreal(strpos(sv2, "fill:#1E5874;fill-opacity:0.20") > 0))
end
_v31_assert `=(`svg_ra_ok' == 1)' "B3: rarea + lwidth(none) SVG draws exact gossamer CI polygon"

if "`c(os)'" == "Windows" {
    local ps_px "`outdir'/_v31_px.ps1"
    local ps_out "`outdir'/_v31_px.txt"
    capture erase "`ps_px'"
    capture erase "`ps_out'"
    tempname pfh
    file open `pfh' using "`ps_px'", write replace
    file write `pfh' "Add-Type -AssemblyName System.Drawing" _n
    file write `pfh' `"\$bmp = [System.Drawing.Bitmap]::FromFile((Resolve-Path '`outdir'/v31_rarea_px.png').Path)"' _n
    file write `pfh' "\$n = 0" _n
    file write `pfh' "for (\$x = 40; \$x -lt \$bmp.Width - 40; \$x += 6) {" _n
    file write `pfh' "  for (\$y = 40; \$y -lt \$bmp.Height - 40; \$y += 6) {" _n
    file write `pfh' "    \$c = \$bmp.GetPixel(\$x, \$y)" _n
    file write `pfh' "    if (\$c.R -ge 195 -and \$c.R -le 228 -and \$c.G -ge 208 -and \$c.G -le 236 -and \$c.B -ge 214 -and \$c.B -le 240) { \$n++ }" _n
    file write `pfh' "  }" _n
    file write `pfh' "}" _n
    file write `pfh' "\$bmp.Dispose()" _n
    file write `pfh' `"Set-Content -Path '`ps_out'' -Value \$n -Encoding ASCII"' _n
    file close `pfh'
    quietly shell powershell -NoProfile -ExecutionPolicy Bypass -File "`ps_px'"
    local n_ci_px = 0
    capture {
        tempname rfh
        file open `rfh' using "`ps_out'", read
        file read `rfh' pxline
        file close `rfh'
        local n_ci_px = real(strtrim("`pxline'"))
    }
    capture erase "`ps_px'"
    capture erase "`ps_out'"
    _v31_assert `=(`n_ci_px' >= 200)' "B4: Windows PNG pixel readback confirms rendered gossamer ribbon (`n_ci_px' shaded pixels != white)"
}

* B5. All 8 palettes ci_area AND ci2_area achieve >= 10.0% effective print ink (never vanish!)
local all_ci_ink = 1
local min_ci_ink = 999
foreach pal in classic cblind forest arctic sienna scarlet burgundy mono {
    quietly figset colors, palette(`pal')
    local sp1 "`r(ci_area)'"
    local sp2 "`r(ci2_area)'"
    local ink1 = 0
    local ink2 = 0
    mata: st_local("ink1", strofreal(_v31_spec_ink_pct(st_local("sp1"))))
    mata: st_local("ink2", strofreal(_v31_spec_ink_pct(st_local("sp2"))))
    if `ink1' < `min_ci_ink' local min_ci_ink = `ink1'
    if `ink2' < `min_ci_ink' local min_ci_ink = `ink2'
    if `ink1' < 10.0 | `ink2' < 10.0 local all_ci_ink = 0
    di as text "    `pal': ci_area ink=" %4.1f `ink1' "% | ci2_area ink=" %4.1f `ink2' "%"
}
_v31_assert `=(`all_ci_ink' == 1)' "B5: all 16 CI bands (8 palettes x ci/ci2) achieve >= 10.0% print ink (min=`=string(`min_ci_ink',"%4.1f")'%)"

* =============================================================================
* PART C: All 8 Palettes + Diverging Dual Grayscale Gate (Rec.601 >=15 & L* >=8)
* =============================================================================
di as text _n "--- Part C: All 8 Palettes + Diverging Dual Grayscale Gate (Rec.601 & CIE L*) ---"

clear
input byte grp float(s1 s2 s3 s4)
1 42 26 18 14
2 28 34 22 16
3 18 28 36 18
end
label define v31gl 1 "组一" 2 "组二" 3 "组三"
label values grp v31gl

local all_pass_c = 1
local worst_g601 = 999
local worst_lstr = 999
foreach pal in classic cblind forest arctic sienna scarlet burgundy mono {
    local _bs = cond("`pal'" == "mono", "ladder", "categorical")
    quietly figset set, style(wide) palette(`pal') barstyle(`_bs')
    quietly graph bar (asis) s1 s2 s3, over(grp) stack name(g_c_`pal', replace) nodraw
    quietly figset check g_c_`pal'
    local g_gap = r(bar_gray_min_gap)
    local l_gap = r(bar_lstar_min_gap)
    local g_wrn "`r(warning_items)'"
    local has_col = (strpos("`g_wrn'", "bar_grayscale_collision") > 0)
    if `g_gap' < `worst_g601' local worst_g601 = `g_gap'
    if `l_gap' < `worst_lstr' local worst_lstr = `l_gap'
    if `g_gap' < 15.0 | `l_gap' < 8.0 | `has_col' == 1 local all_pass_c = 0
    di as text "    `pal' (`_bs'): Rec601=" %5.2f `g_gap' " | dL*=" %4.1f `l_gap' " | collision=`has_col'"
    graph drop g_c_`pal'
}
foreach bs in diverging diverging_rev {
    quietly figset set, style(wide) palette(classic) barstyle(`bs')
    quietly graph bar (asis) s1 s2 s3, over(grp) stack name(g_c_`bs', replace) nodraw
    quietly figset check g_c_`bs'
    local g_gap = r(bar_gray_min_gap)
    local l_gap = r(bar_lstar_min_gap)
    local g_wrn "`r(warning_items)'"
    local has_col = (strpos("`g_wrn'", "bar_grayscale_collision") > 0)
    if `g_gap' < `worst_g601' local worst_g601 = `g_gap'
    if `l_gap' < `worst_lstr' local worst_lstr = `l_gap'
    if `g_gap' < 15.0 | `l_gap' < 8.0 | `has_col' == 1 local all_pass_c = 0
    di as text "    classic (`bs'): Rec601=" %5.2f `g_gap' " | dL*=" %4.1f `l_gap' " | collision=`has_col'"
    graph drop g_c_`bs'
}
_v31_assert `=(`all_pass_c' == 1)' "C1: ALL 8 palettes + diverging clear Rec.601 >= 15 (min=`=string(`worst_g601',"%5.2f")') & CIE dL* >= 8 (min=`=string(`worst_lstr',"%4.1f")')"

* C2. 4-bar mono wide-gamut separation check
quietly figset set, style(wide) palette(mono)
quietly graph bar (asis) s1 s2 s3 s4, over(grp) stack name(g_c_mono4, replace) nodraw
quietly figset check g_c_mono4
local m4_g = r(bar_gray_min_gap)
local m4_l = r(bar_lstar_min_gap)
local m4_w "`r(warning_items)'"
graph drop g_c_mono4
_v31_assert `=(`m4_g' >= 35.0 & `m4_l' >= 14.0 & strpos("`m4_w'", "bar_grayscale_collision") == 0)' ///
    "C2: 4-bar mono achieves wide separation (Rec601=`=string(`m4_g',"%4.1f")', dL*=`=string(`m4_l',"%4.1f")')"

* =============================================================================
* PART D: Cross-Command Bar Color & White-Seam Parity (6 Stata Bar Families)
* =============================================================================
di as text _n "--- Part D: Cross-Command Bar Parity (6 Stata Bar Families) ---"

gen double b0 = 0
gen double b1 = s1
gen double b2 = s1 + s2
gen double b3 = s1 + s2 + s3
gen double g_l = grp - 0.25
gen double g_r = grp + 0.25

figset
graph bar  (asis) s1 s2 s3, over(grp)       name(g_d1, replace) nodraw
graph bar  (asis) s1 s2 s3, over(grp) stack name(g_d2, replace) nodraw
graph hbar (asis) s1 s2 s3, over(grp)       name(g_d3, replace) nodraw
graph hbar (asis) s1 s2 s3, over(grp) stack name(g_d4, replace) nodraw
twoway (bar s1 g_l, barwidth(0.22)) (bar s2 grp, barwidth(0.22)) (bar s3 g_r, barwidth(0.22)), name(g_d5, replace) nodraw
twoway (rbar b0 b1 grp, barwidth(0.55)) (rbar b1 b2 grp, barwidth(0.55)) (rbar b2 b3 grp, barwidth(0.55)), name(g_d6, replace) nodraw

local exp_f1 "84 132 164"
local exp_f2 "212 142 118"
local exp_f3 "172 208 204"
local exp_ln "255 255 255"

local ok_d = 1
foreach g in g_d1 g_d2 g_d3 g_d4 {
    forvalues k = 1/3 {
        local fk "`.`g'.barstyles[`k'].area.shadestyle.color.rgb'"
        local lk "`.`g'.barstyles[`k'].area.linestyle.color.rgb'"
        if "`fk'" != "`exp_f`k''" | "`lk'" != "`exp_ln'" local ok_d = 0
    }
}
foreach g in g_d5 g_d6 {
    forvalues k = 1/3 {
        local fk "`.`g'.plotregion1.plot`k'.style.area.shadestyle.color.rgb'"
        local lk "`.`g'.plotregion1.plot`k'.style.area.linestyle.color.rgb'"
        if "`fk'" != "`exp_f`k''" | "`lk'" != "`exp_ln'" local ok_d = 0
    }
}
_v31_assert `=(`ok_d' == 1)' "D1: all 6 bar families share exact airy RGBs & white 255 255 255 seams"
graph drop g_d1 g_d2 g_d3 g_d4 g_d5 g_d6

* =============================================================================
* PART E: polish + noautolegend CJK Compaction & Multi-Line ASCII Width Guard
* =============================================================================
di as text _n "--- Part E: polish + noautolegend CJK Compaction & Multi-Line ASCII Guard ---"

sysuse auto, clear
figset set, style(wide) palette(classic) font(simsun_times) mathitalic
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("手工图例布局 CJK 宽度压缩检验") ///
    legend(order(1 "基准政策处理组" 2 "合成控制对照组") cols(2)) ///
    name(g_noauto, replace) nodraw

figset polish g_noauto, noautolegend
local na_cols = `.g_noauto.legend.style.cols.val'
local na_w1   = `.g_noauto.legend.plotregion1.label[1].specified_textwidth16.val'
local na_w2   = `.g_noauto.legend.plotregion1.label[2].specified_textwidth16.val'
local na_l1   `"`.g_noauto.legend.plotregion1.label[1].text[1]'"'
_v31_assert `=(`na_cols' == 2 & `na_w1' > 5 & `na_w1' < 45 & `na_w2' > 5 & `na_w2' < 45)' ///
    "E1: polish + noautolegend preserves cols=2 while compacting CJK textwidth16 (`na_w1', `na_w2')"

figset polish g_noauto, noautolegend
local na_w1_b = `.g_noauto.legend.plotregion1.label[1].specified_textwidth16.val'
local na_l1_b `"`.g_noauto.legend.plotregion1.label[1].text[1]'"'
_v31_assert `=(abs(`na_w1_b' - `na_w1') < 1e-6 & `"`na_l1_b'"' == `"`na_l1'"')' ///
    "E2: 2nd polish + noautolegend is 100% idempotent"

* E3. Multi-line legend key with short CJK line 1 + longer pure-ASCII line 2 must NOT truncate ASCII!
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    legend(order(1 2) label(1 "处理组" "Treatment Group (2018-2023)") label(2 "对照组" "Control")) ///
    name(g_ml_asc, replace) nodraw
figset polish g_ml_asc, noautolegend
local ml_w1 = `.g_ml_asc.legend.plotregion1.label[1].specified_textwidth16.val'
local ml_w2 = `.g_ml_asc.legend.plotregion1.label[2].specified_textwidth16.val'
_v31_assert `=(`ml_w1' > 45 & `ml_w1' > `ml_w2' * 2)' ///
    "E3: multi-line CJK + longer pure-ASCII legend preserves full ASCII width (`ml_w1' vs `ml_w2')"

* =============================================================================
* PART F: Cold figset use + Cold fixmarkers Recovery + Slides Sizing + Hygiene
* =============================================================================
di as text _n "--- Part F: Cold figset use, Cold fixmarkers, Slides panelstrip & Hygiene ---"

sysuse auto, clear
figset set, style(slides) palette(forest) markstyle(contrast) font(simsun_times)
twoway (scatter price mpg if !foreign, msymbol(O) mcolor(navy) msize(small)) ///
       (scatter price mpg if foreign,  msymbol(T) mcolor(maroon) msize(small)), ///
       title("Slides 投影与冷重开恢复测试") name(g_v31_sld, replace) nodraw
figset export g_v31_sld using "`outdir'/v31_cold_slides_forest", formats(gph) replace

* Wipe cache & restore host session ($FIGSET_PALETTE == ""!)
graph drop _all
figset clearcache
figset restore
local cold_scm "`c(scheme)'"

* Cold reopen + cold fixmarkers + slides panelstrip (tests ._scheme.scheme_name fix!)
figset use "`outdir'/v31_cold_slides_forest.gph", name(g_v31_re, replace) nodraw
local re_reb = r(rebuilt_scheme)
figset polish g_v31_re, fixmarkers panelstrip
local fm_fc1 "`.g_v31_re.plotregion1.plot1.style.marker.fillcolor.rgb'"
local fm_lw1 = `.g_v31_re.plotregion1.plot1.style.marker.linestyle.width.val'
local fm_sz1 = `.g_v31_re.plotregion1.plot1.style.marker.size.val'
local ps_sz  = `.g_v31_re.title.style.size.val'
local ps_lw  = `.g_v31_re.title.style.linestyle.width.val'
_v31_assert `=(`re_reb' == 1 & "`c(scheme)'" == "`cold_scm'" & "`fm_fc1'" == "16 86 52" & abs(`fm_lw1' - 0.26) < 0.01 & `fm_sz1' >= 1.50)' ///
    "F1: cold figset use + fixmarkers recovers forest/contrast/slides (`fm_fc1', lw=`fm_lw1', sz=`fm_sz1')"
_v31_assert `=(abs(`ps_sz' - 4.05) < 0.05 & abs(`ps_lw' - 0.16) < 0.01)' ///
    "F2: slides panelstrip lifts title size to 4.05 (> axis_title 3.90) with 0.16 border (`ps_sz', `ps_lw')"

figset restore
graph drop _all
quietly graph set pdf
local end_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local end_svg_ff `"`r(fontface)'"'
_v31_assert `=("`c(scheme)'" == "`host_scheme'" & `"`end_pdf_ff'"' == `"`host_pdf_ff'"' & `"`end_svg_ff'"' == `"`host_svg_ff'"')' ///
    "F3: host scheme and PDF/SVG device fonts completely preserved"

di as text _n "{hline 74}"
di as result "v3.1.0 SUITE SUMMARY: PASS = $V31_PASS | FAIL = $V31_FAIL"
di as text "{hline 74}"

local nf = $V31_FAIL
global V31_PASS ""
global V31_FAIL ""
if `nf' > 0 {
    di as error "test_v310_airy_editorial FAILED (`nf' failure(s))."
    exit 9
}
di as result "ALL v3.1.0 AIRY EDITORIAL CHECKS PASSED!"
