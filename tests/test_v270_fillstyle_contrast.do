* =============================================================================
* test_v270_fillstyle_contrast.do — Isolated Verification Suite for v2.7.0
* Tests:
*   (A) fillstyle(default | contrast): 6-char _af6_*k_* scheme encoding without
*       breaking 5-char legacy codes, query/reset/restore/inheritance, strict
*       validation & cross-phase rejection (zero state leak)
*   (B) preset(contrast): full expansion, legacy equivalence, explicit override
*       precedence, palette(mono)->ladder interaction, preset switch-back, and
*       zero persistent PDF/SVG device-font writes
*   (C) figset colors, fillstyle(contrast): read-only guarantees + quantitative
*       CIE Delta L* audit across ALL 8 palettes (box, solid area, gentle hist)
*   (D) Real rendered graph readback: graph box, twoway area (strictly solid
*       outline check!), and overlaid twoway histogram with bwcheck export
*   (E) Cold LiveGPH `figset use` round-trip & `bundlescheme` for BOTH 6-char
*       (`_af6_*k_*`) and 5-char (`_af6_*_*`) dynamic schemes
*   (F) Session hygiene & e() preservation
*
* Pure Stata 16.0+ & Mata; zero third-party packages; run from repo root.
* =============================================================================
version 16.0
clear all
set more off
set graphics off
set seed 20261218

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "test_v270 error: run from repository root containing f/figset.ado"
    exit 601
}

adopath ++ "f"
adopath ++ "s"
discard

local outdir "tests/out/v27"
capture mkdir "tests/out"
capture mkdir "`outdir'"

foreach f in ///
    "`outdir'/v27_hist_forest.png" "`outdir'/v27_hist_forest.pdf" "`outdir'/v27_hist_forest_bw.png" ///
    "`outdir'/v27_area_6char.gph" "`outdir'/v27_area_6char_bnd.gph" ///
    "`outdir'/scheme-_af6_dcokdk_classic.scheme" "`outdir'/v27_scat_5char.gph" {
    capture erase `"`f'"'
}

global V27_PASS = 0
global V27_FAIL = 0

capture program drop _v27_assert
program define _v27_assert
    args cond msg
    if (`cond') {
        global V27_PASS = $V27_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global V27_FAIL = $V27_FAIL + 1
        di as error  "  [FAIL] `msg'"
    }
end

* Pure Mata perceptual CIE L* helper (compositing RGB%opacity over white 255)
mata:
real scalar _v27_spec_lstar(string scalar spec)
{
    string scalar s, rgbpart, oppart
    real scalar p, opac, i, u, lin, Y
    string rowvector toks
    real rowvector rgb, comp
    s = strtrim(spec)
    p = strpos(s, "%")
    if (p > 0) {
        rgbpart = strtrim(substr(s, 1, p - 1))
        oppart  = strtrim(substr(s, p + 1, .))
        opac    = strtoreal(oppart) / 100.0
    }
    else {
        rgbpart = s
        opac    = 1.0
    }
    toks = tokens(rgbpart)
    if (cols(toks) < 3) return(.)
    rgb = strtoreal(toks[1..3])
    if (missing(rgb) > 0 | opac >= .) return(.)
    comp = opac :* rgb :+ (1.0 - opac) * 255.0
    Y = 0
    for (i = 1; i <= 3; i++) {
        u = comp[i] / 255.0
        lin = (u <= 0.04045 ? u / 12.92 : ((u + 0.055) / 1.055)^2.4)
        if (i == 1) Y = Y + 0.2126 * lin
        else if (i == 2) Y = Y + 0.7152 * lin
        else Y = Y + 0.0722 * lin
    }
    return(Y > 0.008856 ? 116.0 * (Y^(1/3)) - 16.0 : 903.3 * Y)
}
end

* Clean baseline session state + populate e() guard
macro drop FIGSET_*
capture set scheme stcolor
if _rc != 0 set scheme s2color
local orig_scm "`c(scheme)'"
quietly graph set pdf
local orig_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local orig_svg_ff `"`r(fontface)'"'

sysuse auto, clear
quietly regress price mpg weight
local base_eN = e(N)

di as text "{hline 74}"
di as result "v2.7.0 fillstyle(contrast) & preset(contrast) Verification Suite"
di as result "Stata `c(stata_version)' | OS `c(os)'"
di as text "{hline 74}"

* =============================================================================
* Part A: fillstyle(default | contrast) Scheme Encoding, Inheritance & Validation
* =============================================================================
di as text _n "--- Part A: fillstyle(default | contrast) ---"

figset
_v27_assert `=("`c(scheme)'" == "acadfig" & "$FIGSET_FILLSTYLE" == "default" & "`r(fillstyle)'" == "default")' ///
    "A1a: bare figset uses static acadfig baseline with fillstyle=default"

figset set, style(wide) palette(classic) markstyle(jewel) fillstyle(default)
local scm_5w "`c(scheme)'"
figset set, style(default) palette(classic) markstyle(contrast) fillstyle(default)
local scm_5k "`c(scheme)'"
_v27_assert `=("`scm_5w'" == "_af6_wcojd_classic" & "`scm_5k'" == "_af6_dcokd_classic")' ///
    "A1b: fillstyle(default) preserves exact 5-char _af6_* codes (`scm_5w', `scm_5k')"

figset set, style(default) palette(classic) markstyle(jewel) fillstyle(contrast)
local scm_6jk "`c(scheme)'"
figset set, style(default) palette(classic) markstyle(contrast) fillstyle(contrast)
local scm_6kk "`c(scheme)'"
figset set, style(default) palette(burgundy) markstyle(contrast) fillstyle(contrast)
local scm_6bg "`c(scheme)'"
_v27_assert `=("`scm_6jk'" == "_af6_dcojdk_classic" & "`scm_6kk'" == "_af6_dcokdk_classic" & "`scm_6bg'" == "_af6_dcokdk_burgundy" & strlen("`scm_6bg'") <= 22)' ///
    "A2: fillstyle(contrast) emits non-colliding 6-char codes (`scm_6jk', `scm_6kk', `scm_6bg')"

figset query
_v27_assert `=("`r(fillstyle)'" == "contrast" & "`r(markstyle)'" == "contrast" & "`r(palette)'" == "burgundy")' ///
    "A3a: figset query reports fillstyle=contrast accurately"

figset set, palette(forest)
_v27_assert `=("`c(scheme)'" == "_af6_dcokdk_forest" & "$FIGSET_FILLSTYLE" == "contrast" & "$FIGSET_MARKSTYLE" == "contrast")' ///
    "A3b: switching palette inherits active fillstyle(contrast) (`c(scheme)')"

* Upfront validation rejects invalid / empty / cross-phase fillstyle with zero mutation
local snap_scm "`c(scheme)'"
local snap_fl  "$FIGSET_FILLSTYLE"
local snap_ado `"`c(adopath)'"'

capture noisily figset set, fillstyle(bogus_fl)
_v27_assert `=(_rc == 198 & "`c(scheme)'" == "`snap_scm'" & "$FIGSET_FILLSTYLE" == "`snap_fl'" & `"`c(adopath)'"' == `"`snap_ado'"')' ///
    "A4: invalid fillstyle(bogus_fl) returns rc=198 with zero state leak"

capture noisily figset set, fillstyle("")
_v27_assert `=(_rc == 198 & "`c(scheme)'" == "`snap_scm'" & "$FIGSET_FILLSTYLE" == "`snap_fl'")' ///
    "A5: empty fillstyle() returns rc=198 with zero state leak"

twoway scatter price mpg, name(g_v27_phase, replace) nodraw
capture noisily figset polish g_v27_phase, fillstyle(contrast)
local rc_p = _rc
capture noisily figset export g_v27_phase using "`outdir'/bad_phase", fillstyle(contrast)
local rc_e = _rc
_v27_assert `=(`rc_p' == 198 & `rc_e' == 198 & "`c(scheme)'" == "`snap_scm'")' ///
    "A6: fillstyle() rejected in figset polish (rc=`rc_p') and figset export (rc=`rc_e')"

figset reset
_v27_assert `=("$FIGSET_FILLSTYLE" == "default" & "$FIGSET_MARKSTYLE" == "jewel")' ///
    "A7a: figset reset resets FIGSET_FILLSTYLE to default"

figset set, fillstyle(contrast)
figset restore
_v27_assert `=("`c(scheme)'" == "`orig_scm'" & "$FIGSET_FILLSTYLE" == "" & "$FIGSET_MARKSTYLE" == "")' ///
    "A7b: figset restore reverts host scheme and clears FIGSET_FILLSTYLE"

* =============================================================================
* Part B: preset(contrast) Expansion, Precedence & Zero Device-Font Writes
* =============================================================================
di as text _n "--- Part B: preset(contrast) ---"

figset set, preset(contrast)
local _ok_b1 = ("`r(preset)'" == "contrast" ///
    & "`c(scheme)'" == "_af6_dcokdk_classic" ///
    & "$FIGSET_STYLE" == "default" ///
    & "$FIGSET_PALETTE" == "classic" ///
    & "$FIGSET_BARSTYLE" == "categorical" ///
    & "$FIGSET_SPINES" == "open" ///
    & "$FIGSET_MARKSTYLE" == "contrast" ///
    & "$FIGSET_FILLSTYLE" == "contrast" ///
    & "$FIGSET_HISTSTYLE" == "default" ///
    & "$FIGSET_FONT" == "default" ///
    & "$FIGSET_MATHIT" == "0" ///
    & "$FIGSET_EXPORT_FORMATS" == "png pdf" ///
    & "$FIGSET_EXPORT_DPI" == "450")
_v27_assert `_ok_b1' "B1: figset set, preset(contrast) expands all fields & activates _af6_dcokdk_classic"

figset restore
figset, preset(contrast)
_v27_assert `=("`r(preset)'" == "contrast" & "`c(scheme)'" == "_af6_dcokdk_classic" & "$FIGSET_FILLSTYLE" == "contrast" & "$FIGSET_MARKSTYLE" == "contrast")' ///
    "B2: legacy figset, preset(contrast) matches figset set, preset(contrast)"

figset set, preset(contrast) palette(burgundy) style(wide) font(simsun_times) mathitalic exportdpi(320)
local _ok_b3 = ("`c(scheme)'" == "_af6_wcokdk_burgundy" ///
    & "$FIGSET_STYLE" == "wide" & "$FIGSET_PALETTE" == "burgundy" ///
    & "$FIGSET_MARKSTYLE" == "contrast" & "$FIGSET_FILLSTYLE" == "contrast" ///
    & "$FIGSET_FONT" == "simsun_times" & "$FIGSET_MATHIT" == "1" & "$FIGSET_EXPORT_DPI" == "320")
_v27_assert `_ok_b3' "B3: explicit options override preset(contrast) cleanly while preserving contrast"

figset set, preset(contrast) fillstyle(default)
local scm_b4a "`c(scheme)'"
figset set, preset(journal_cn) fillstyle(contrast)
local scm_b4b "`c(scheme)'"
_v27_assert `=("`scm_b4a'" == "_af6_dcokd_classic" & "`scm_b4b'" == "_af6_wcojdk_classic")' ///
    "B4: orthogonal overrides work both ways (`scm_b4a', `scm_b4b')"

figset set, preset(contrast)
figset set, preset(journal)
_v27_assert `=("`c(scheme)'" == "acadfig" & "$FIGSET_MARKSTYLE" == "jewel" & "$FIGSET_FILLSTYLE" == "default")' ///
    "B5: switching preset(contrast) -> preset(journal) resets both markstyle and fillstyle"

figset set, preset(contrast) palette(mono)
_v27_assert `=("`c(scheme)'" == "_af6_dlokdk_mono" & "$FIGSET_BARSTYLE" == "ladder" & "$FIGSET_FILLSTYLE" == "contrast")' ///
    "B6: preset(contrast) palette(mono) auto-selects barstyle(ladder) (`c(scheme)')"

quietly graph set pdf
local cur_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local cur_svg_ff `"`r(fontface)'"'
_v27_assert `=("$FIGSET_DEVFONT_TOUCHED" == "" & `"`cur_pdf_ff'"' == `"`orig_pdf_ff'"' & `"`cur_svg_ff'"' == `"`orig_svg_ff'"')' ///
    "B7: preset(contrast) leaves persistent PDF/SVG device fonts 100% untouched"

* =============================================================================
* Part C: Read-Only figset colors & All-8-Palette CIE Delta L* Audit
* =============================================================================
di as text _n "--- Part C: figset colors & All-8-Palette CIE Delta L* Audit ---"

local pre_c_scm "`c(scheme)'"
local pre_c_pal "$FIGSET_PALETTE"
local pre_c_fl  "$FIGSET_FILLSTYLE"
local pre_c_ado `"`c(adopath)'"'

figset colors, palette(classic)
local _ok_c1 = ("`r(fillstyle)'" == "default" ///
    & "`r(box1)'" == "84 155 189%72" & "`r(area1)'" == "83 156 191%20" ///
    & "`r(arealine1)'" == "30 88 116" & "`r(hist_fill)'" == "104 146 184%76" ///
    & "`r(hist1)'" != "" & "`r(histline1)'" != "" ///
    & "`c(scheme)'" == "`pre_c_scm'" & "$FIGSET_PALETTE" == "`pre_c_pal'" ///
    & "$FIGSET_FILLSTYLE" == "`pre_c_fl'" & `"`c(adopath)'"' == `"`pre_c_ado'"')
_v27_assert `_ok_c1' "C1: figset colors, palette(classic) preserves defaults & zero writes"

figset colors, palette(classic) fillstyle(contrast)
local _ok_c2 = ("`r(fillstyle)'" == "contrast" ///
    & "`r(box1)'" == "152 200 224%66" & "`r(box2)'" == "156 56 36%82" ///
    & "`r(boxline1)'" == "48 108 140" & "`r(boxline2)'" == "98 28 16" ///
    & "`r(area1)'" == "150 198 222%28" & "`r(area2)'" == "162 60 40%44" ///
    & "`r(arealine1)'" == "52 112 144" & "`r(arealine2)'" == "122 40 24" ///
    & "`r(hist1)'" == "150 198 222%54" & "`r(hist2)'" == "162 62 42%62" ///
    & "`c(scheme)'" == "`pre_c_scm'" & "$FIGSET_PALETTE" == "`pre_c_pal'")
_v27_assert `_ok_c2' "C2: figset colors, palette(classic) fillstyle(contrast) returns calibrated tokens with zero writes"

* Inherit active $FIGSET_FILLSTYLE when no palette/fillstyle given
figset set, preset(contrast) palette(forest)
figset colors
_v27_assert `=("`r(palette)'" == "forest" & "`r(fillstyle)'" == "contrast" & "`r(hist1)'" == "26 106 66%60" & "`r(hist2)'" == "230 176 122%54")' ///
    "C3: bare figset colors inherits active palette=forest & fillstyle=contrast"

capture noisily figset colors, palette(classic) fillstyle(bad_fl)
_v27_assert `=(_rc == 198 & "$FIGSET_PALETTE" == "forest" & "$FIGSET_FILLSTYLE" == "contrast")' ///
    "C4: invalid fillstyle() in figset colors rejected with rc=198 and zero leak"

* Quantitative CIE Delta L* verification across ALL 8 palettes
local all8 "classic cblind forest arctic sienna scarlet burgundy mono"
local n_pals_ok = 0
local min_dbox = 999
local min_darea = 999
local min_dhist = 999
local max_dhist = 0
local pol_ok_all = 1

foreach pal of local all8 {
    quietly figset colors, palette(`pal') markstyle(contrast) fillstyle(contrast)
    local b1 "`r(box1)'"
    local b2 "`r(box2)'"
    local a1 "`r(area1)'"
    local a2 "`r(area2)'"
    local h1 "`r(hist1)'"
    local h2 "`r(hist2)'"
    local m1 "`r(mfill1)'"
    local m2 "`r(mfill2)'"

    mata: st_local("lb1", strofreal(_v27_spec_lstar(st_local("b1"))))
    mata: st_local("lb2", strofreal(_v27_spec_lstar(st_local("b2"))))
    mata: st_local("la1", strofreal(_v27_spec_lstar(st_local("a1"))))
    mata: st_local("la2", strofreal(_v27_spec_lstar(st_local("a2"))))
    mata: st_local("lh1", strofreal(_v27_spec_lstar(st_local("h1"))))
    mata: st_local("lh2", strofreal(_v27_spec_lstar(st_local("h2"))))
    mata: st_local("lm1", strofreal(_v27_spec_lstar(st_local("m1"))))
    mata: st_local("lm2", strofreal(_v27_spec_lstar(st_local("m2"))))

    local db = abs(`lb1' - `lb2')
    local da = abs(`la1' - `la2')
    local dh = abs(`lh1' - `lh2')
    if `db' < `min_dbox'  local min_dbox  = `db'
    if `da' < `min_darea' local min_darea = `da'
    if `dh' < `min_dhist' local min_dhist = `dh'
    if `dh' > `max_dhist' local max_dhist = `dh'

    * Polarity agreement: box/area/hist must have IDENTICAL dark-vs-light polarity to markstyle(contrast)!
    local sgn_m = sign(`lm1' - `lm2')
    local pol_p = (sign(`lb1' - `lb2') == `sgn_m' & sign(`la1' - `la2') == `sgn_m' & sign(`lh1' - `lh2') == `sgn_m')
    if !`pol_p' local pol_ok_all = 0

    local pal_pass = (`db' >= 34.0 & `da' >= 18.0 & `dh' >= 18.0 & `dh' <= 34.0 & `pol_p' == 1)
    if `pal_pass' local ++n_pals_ok
    di as text "    `pal': box dL*=" %4.1f `db' " | area dL*=" %4.1f `da' " | hist dL*=" %4.1f `dh' " | polarity_sync=`pol_p'"
}
_v27_assert `=(`n_pals_ok' == 8 & `pol_ok_all' == 1)' ///
    "C5: all 8 palettes pass CIE dL* & polarity sync (min box=`=string(`min_dbox',"%4.1f")', min area=`=string(`min_darea',"%4.1f")', hist=`=string(`min_dhist',"%4.1f")'-`=string(`max_dhist',"%4.1f")')"

* =============================================================================
* Part D: Real Rendered Graph Readback (graph box, twoway area, twoway histogram)
* =============================================================================
di as text _n "--- Part D: Real Graph Object Readback ---"

preserve
clear
set obs 400
gen grp = 1 + mod(_n - 1, 2)
gen reg = 1 + mod(floor((_n - 1) / 2), 3)
gen val = 50 + 8*(grp == 2) + 4*reg + rnormal(0, 7)

* D1. Grouped boxplot under preset(contrast) -> read back rendered box fills
figset set, preset(contrast) palette(classic)
graph box val, over(grp) over(reg) asyvars ///
    title("分组盒箱图实测") name(g_v27_box, replace) nodraw
local box_scm "`.g_v27_box._scheme.scheme_name'"
local box_c1  "`.g_v27_box.barstyles[1].area.shadestyle.color.rgb'"
local box_c2  "`.g_v27_box.barstyles[2].area.shadestyle.color.rgb'"
local box_l1  "`.g_v27_box.barstyles[1].area.linestyle.color.rgb'"
local box_l2  "`.g_v27_box.barstyles[2].area.linestyle.color.rgb'"
local _ok_d1 = ("`box_scm'" == "_af6_dcokdk_classic" ///
    & "`box_c1'" == "152 200 224" & "`box_c2'" == "156 56 36" ///
    & "`box_l1'" == "48 108 140"  & "`box_l2'" == "98 28 16")
_v27_assert `_ok_d1' "D1: graph box renders exact contrast fills/lines (c1=`box_c1', c2=`box_c2', l1=`box_l1', l2=`box_l2')"

* D2. Overlaid density area plot under preset(contrast) -> strictly SOLID outlines + contrast fills!
kdensity val if grp == 1, generate(gx1 gd1) n(120) nograph
kdensity val if grp == 2, generate(gx2 gd2) n(120) nograph
twoway (area gd1 gx1, sort) (area gd2 gx2, sort), ///
    title("重叠核密度面积图实测") name(g_v27_area, replace) nodraw
local a_scm  "`.g_v27_area._scheme.scheme_name'"
local a_pat1 "`.g_v27_area.plotregion1.plot1.style.area.linestyle.pattern.stylename'"
local a_pat2 "`.g_v27_area.plotregion1.plot2.style.area.linestyle.pattern.stylename'"
local a_c1   "`.g_v27_area.plotregion1.plot1.style.area.shadestyle.color.rgb'"
local a_c2   "`.g_v27_area.plotregion1.plot2.style.area.shadestyle.color.rgb'"
local a_l1   "`.g_v27_area.plotregion1.plot1.style.area.linestyle.color.rgb'"
local a_l2   "`.g_v27_area.plotregion1.plot2.style.area.linestyle.color.rgb'"
local _ok_d2 = ("`a_scm'" == "_af6_dcokdk_classic" ///
    & "`a_pat1'" == "solid" & "`a_pat2'" == "solid" ///
    & "`a_c1'" == "150 198 222" & "`a_c2'" == "162 60 40" ///
    & "`a_l1'" == "52 112 144"  & "`a_l2'" == "122 40 24")
_v27_assert `_ok_d2' "D2: twoway area renders strictly solid outlines (`a_pat1'/`a_pat2') & contrast fills (`a_c1'/`a_c2')"

* D3. Gentle overlaid histogram via figset colors + bwcheck export
figset set, preset(contrast) palette(forest)
quietly figset colors, palette(forest) fillstyle(contrast)
local hf1 "`r(hist1)'"
local hl1 "`r(histline1)'"
local hf2 "`r(hist2)'"
local hl2 "`r(histline2)'"
twoway ///
    (histogram val if grp == 1, density fcolor("`hf1'") lcolor("`hl1'") lwidth(0.26)) ///
    (histogram val if grp == 2, density fcolor("`hf2'") lcolor("`hl2'") lwidth(0.26)), ///
    legend(order(1 "处理组" 2 "对照组") rows(1)) name(g_v27_hist, replace) nodraw
figset export g_v27_hist using "`outdir'/v27_hist_forest", formats(png pdf) dpi(220) bwcheck replace
capture confirm file "`outdir'/v27_hist_forest.png"
local e_png = (_rc == 0)
capture confirm file "`outdir'/v27_hist_forest.pdf"
local e_pdf = (_rc == 0)
local e_bw  = 1
if "`c(os)'" == "Windows" {
    capture confirm file "`outdir'/v27_hist_forest_bw.png"
    local e_bw = (_rc == 0)
}
_v27_assert `=(`e_png' == 1 & `e_pdf' == 1 & `e_bw' == 1)' ///
    "D3: gentle overlaid histogram exports PNG/PDF/bwcheck cleanly via figset colors"

* =============================================================================
* Part E: Cold LiveGPH `figset use` Round-Trip & `bundlescheme` (6-char & 5-char)
* =============================================================================
di as text _n "--- Part E: Cold LiveGPH Round-Trip & bundlescheme ---"

* E1. Export 6-char _af6_dcokdk_classic LiveGPH (plain + bundlescheme)
figset export g_v27_area using "`outdir'/v27_area_6char", formats(gph) replace
figset export g_v27_area using "`outdir'/v27_area_6char_bnd", formats(gph) bundlescheme replace
capture confirm file "`outdir'/scheme-_af6_dcokdk_classic.scheme"
local bnd_ok = (_rc == 0)
_v27_assert `=(`bnd_ok' == 1)' "E1: bundlescheme copies 6-char scheme-_af6_dcokdk_classic.scheme beside .gph"

* Export 5-char _af6_dcokd_classic LiveGPH for backward-compat check
figset set, style(default) palette(classic) markstyle(contrast) fillstyle(default)
twoway scatter val reg, name(g_v27_5c, replace) nodraw
figset export g_v27_5c using "`outdir'/v27_scat_5char", formats(gph) replace

* Wipe cache completely & revert active scheme to host baseline!
graph drop g_v27_area g_v27_5c
figset clearcache
figset restore
local cold_scm "`c(scheme)'"

* E2. Cold reopen 6-char LiveGPH via figset use
figset use "`outdir'/v27_area_6char.gph", name(g_v27_re6, replace) nodraw
local r6_reb = r(rebuilt_scheme)
local r6_gsc "`r(gph_scheme)'"
local r6_act "`r(scheme)'"
local r6_pat1 "`.g_v27_re6.plotregion1.plot1.style.area.linestyle.pattern.stylename'"
local r6_pat2 "`.g_v27_re6.plotregion1.plot2.style.area.linestyle.pattern.stylename'"
local _ok_e2 = (`r6_reb' == 1 & "`r6_gsc'" == "_af6_dcokdk_classic" & "`r6_act'" == "_af6_dcokdk_classic" ///
    & "`c(scheme)'" == "`cold_scm'" & "`r6_pat1'" == "solid" & "`r6_pat2'" == "solid")
_v27_assert `_ok_e2' "E2: cold figset use rebuilds 6-char _af6_dcokdk_classic without changing c(scheme) (solid=`r6_pat1'/`r6_pat2')"

* E3. Cold reopen 5-char LiveGPH via figset use (backward compatibility)
figset use "`outdir'/v27_scat_5char.gph", name(g_v27_re5, replace) nodraw
local _ok_e3 = (r(rebuilt_scheme) == 1 & "`r(gph_scheme)'" == "_af6_dcokd_classic" & "`r(scheme)'" == "_af6_dcokd_classic" & "`c(scheme)'" == "`cold_scm'")
_v27_assert `_ok_e3' "E3: cold figset use retains 100% compatibility with 5-char _af6_dcokd_classic"

restore

* =============================================================================
* Part F: Final Session Hygiene & e() Preservation
* =============================================================================
di as text _n "--- Part F: Session Hygiene & e() Preservation ---"

capture quietly figset restore
quietly graph set pdf
local end_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local end_svg_ff `"`r(fontface)'"'
_v27_assert `=(e(N) == `base_eN' & "`c(scheme)'" == "`orig_scm'" & `"`end_pdf_ff'"' == `"`orig_pdf_ff'"' & `"`end_svg_ff'"' == `"`orig_svg_ff'"')' ///
    "F1: e(N), host scheme, and PDF/SVG device fonts preserved cleanly"

di as text _n "{hline 74}"
di as result "v2.7.0 SUITE SUMMARY: PASS = $V27_PASS | FAIL = $V27_FAIL"
di as text "{hline 74}"

if $V27_FAIL > 0 {
    di as error "test_v270_fillstyle_contrast FAILED ($V27_FAIL failure(s))."
    exit 9
}
di as result "ALL v2.7.0 CHECKS PASSED!"
