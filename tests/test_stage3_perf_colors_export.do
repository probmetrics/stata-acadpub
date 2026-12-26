*! test_stage3_perf_colors_export.do — Stage 3 regression suite (AP-14, AP-15, AP-16)
* Covers:
*   AP-14: Active/non-active graph display skipping, same-name redraws, multi-graph
*          switching isolation, nodraw handling, and pure-export target accuracy
*   AP-15: Unified palette sync check (static s/scheme-acadfig.scheme vs dynamic classic),
*          all 8 palettes + oxford alias + diverging/ladder item-by-item parity,
*          read-only `figset colors` guarantee (zero mutation to scheme/globals/e()/graphs),
*          real CI band + point estimate + reference line plot using r(ci1)/r(c1)/r(c2)
*   AP-16: Explicit session export defaults (`exportformats()`, `exportdpi()`),
*          single-call override without write-back, `formats(png pdf gph)` atomic save
*          with AP-07 noreplace/rollback/Chinese-path/extension-stripping & GPH re-editability
* Pure Stata + Mata; zero external downloads.

version 16.0
clear all
set more off
set seed 20261216

capture mkdir "tests/out"
capture mkdir "tests/out/s3"
capture mkdir "tests/out/s3/cache"
capture mkdir "tests/out/s3/中文 导出"

adopath ++ "f"
adopath ++ "s"
discard

local _HOST_SCM "`c(scheme)'"
global FIGSET_CACHE_ROOT "tests/out/s3/cache"
capture quietly figset, clearcache

program define _s3_assert
    args ok msg
    if "`ok'" != "1" {
        di as error `"  [FAIL] `msg'"'
        exit 9
    }
    di as result `"  [PASS] `msg'"'
end

mata:
mata clear

// Parse all `color <key> "<val>"` lines from a .scheme file into associative arrays (key->val)
void s3_compare_schemes(string scalar static_path, string scalar dyn_path)
{
    real scalar fh, i, n_checked, n_diff
    string scalar ln, k, v, dv
    string rowvector parts
    transmorphic scalar smap, dmap
    string colvector dkeys

    smap = asarray_create("string", 1)
    dmap = asarray_create("string", 1)

    fh = fopen(static_path, "r")
    while ((ln = fget(fh)) != J(0,0,"")) {
        ln = strtrim(subinstr(ln, char(13), "", .))
        if (strpos(ln, "color ") == 1) {
            parts = tokens(ln)
            if (cols(parts) >= 3) {
                k = parts[2]
                v = strtrim(subinstr(substr(ln, strpos(ln, k) + strlen(k), .), char(34), "", .))
                asarray(smap, k, v)
            }
        }
    }
    fclose(fh)

    fh = fopen(dyn_path, "r")
    while ((ln = fget(fh)) != J(0,0,"")) {
        ln = strtrim(subinstr(ln, char(13), "", .))
        if (strpos(ln, "color ") == 1) {
            parts = tokens(ln)
            if (cols(parts) >= 3) {
                k = parts[2]
                v = strtrim(subinstr(substr(ln, strpos(ln, k) + strlen(k), .), char(34), "", .))
                asarray(dmap, k, v)
            }
        }
    }
    fclose(fh)

    dkeys = asarray_keys(dmap)
    n_checked = 0
    n_diff = 0
    for (i = 1; i <= rows(dkeys); i++) {
        k = dkeys[i]
        if (asarray_contains(smap, k)) {
            n_checked = n_checked + 1
            v  = asarray(smap, k)
            dv = asarray(dmap, k)
            if (v != dv) {
                n_diff = n_diff + 1
                errprintf("  SCHEME MISMATCH on color %s: static=[%s] vs dynamic=[%s]\n", k, v, dv)
            }
        }
    }
    st_local("s3_nchk",  strofreal(n_checked))
    st_local("s3_ndiff", strofreal(n_diff))
}

real scalar s3_scheme_has_color(string scalar spath, string scalar key, string scalar expected_val)
{
    real scalar fh, found
    string scalar ln, k, v
    string rowvector parts
    found = 0
    fh = fopen(spath, "r")
    while ((ln = fget(fh)) != J(0,0,"")) {
        ln = strtrim(subinstr(ln, char(13), "", .))
        if (strpos(ln, "color ") == 1) {
            parts = tokens(ln)
            if (cols(parts) >= 3) {
                k = parts[2]
                if (k == key) {
                    v = strtrim(subinstr(substr(ln, strpos(ln, k) + strlen(k), .), char(34), "", .))
                    if (v == expected_val) found = 1
                }
            }
        }
    }
    fclose(fh)
    return(found)
}

real scalar s3_file_contains(string scalar fpath, string scalar needle)
{
    real scalar fh
    string scalar ln, buf
    buf = ""
    fh = fopen(fpath, "r")
    while ((ln = fget(fh)) != J(0,0,"")) buf = buf + ln
    fclose(fh)
    return(strpos(buf, needle) > 0)
}

void s3_png_size(string scalar fpath)
{
    real scalar fh, w, h
    string scalar head
    fh = fopen(fpath, "r")
    head = fread(fh, 24)
    fclose(fh)
    w = ascii(substr(head,17,1))*16777216 + ascii(substr(head,18,1))*65536 + ascii(substr(head,19,1))*256 + ascii(substr(head,20,1))
    h = ascii(substr(head,21,1))*16777216 + ascii(substr(head,22,1))*65536 + ascii(substr(head,23,1))*256 + ascii(substr(head,24,1))
    st_local("s3_pw", strofreal(w))
    st_local("s3_ph", strofreal(h))
}
end

di as text _n "================================================================"
di as result "STAGE 3 REGRESSION: AP-14 (Equiv), AP-15 (Colors), AP-16 (Export)"
di as text "Stata " c(stata_version) " | OS=" c(os) " | Seed=20261216"
di as text "================================================================"

* =============================================================================
* PART 1 (AP-14): Target-Graph Safety & Redraw/Switching/NoDraw Equivalence
* =============================================================================
di as text _n "--- Part 1 (AP-14): Active skip, non-active switch, redraw & nodraw safety ---"

sysuse auto, clear
figset
figset, style(wide) palette(classic)

* 1a. Multi-graph switching: draw gA then gB (gB active), polish gA -> gB must be untouched
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("Target Graph Alpha") legend(order(1 "国产甲" 2 "进口甲")) name(s3_gA, replace)
twoway (scatter weight mpg if !foreign) (scatter weight mpg if foreign), ///
    title("Untouched Graph Beta") legend(order(1 "国产乙" 2 "进口乙")) name(s3_gB, replace)
_s3_assert `=("`._Gr_Global.current_graph'" == "s3_gB")' "AP-14 s3_gB is active before polishing s3_gA"

figset, polish font(simsun_times) mathitalic name(s3_gA) ///
    export("tests/out/s3/ap14_gA") formats("svg gph") replace
_s3_assert `=(r(n_failed) == 0)' "AP-14 non-active s3_gA polished & exported cleanly"
local b_t `"`.s3_gB.title.text[1]'"'
_s3_assert `=(`"`b_t'"' == "Untouched Graph Beta")' "AP-14 s3_gB title untouched when polishing s3_gA"
local a_has = 0
mata: st_local("a_has", strofreal(s3_file_contains("tests/out/s3/ap14_gA.svg", "Alpha") & !s3_file_contains("tests/out/s3/ap14_gA.svg", "Beta")))
_s3_assert `=(`a_has' == 1)' "AP-14 exported SVG belongs strictly to s3_gA (not s3_gB)"

* 1b. Pure export of NON-ACTIVE s3_gB (while s3_gA is now active!) across gph + svg + png
_s3_assert `=("`._Gr_Global.current_graph'" == "s3_gA")' "AP-14 s3_gA is currently active"
figset, name(s3_gB) export("tests/out/s3/ap14_gB_pure") formats("gph svg png") dpi(150) replace
_s3_assert `=(r(n_failed) == 0)' "AP-14 pure export of non-active s3_gB succeeded (gph+svg+png)"
local b_has = 0
mata: st_local("b_has", strofreal(s3_file_contains("tests/out/s3/ap14_gB_pure.svg", "Beta") & !s3_file_contains("tests/out/s3/ap14_gB_pure.svg", "Alpha")))
_s3_assert `=(`b_has' == 1)' "AP-14 pure exported SVG belongs strictly to s3_gB (not s3_gA)"
quietly graph use "tests/out/s3/ap14_gB_pure.gph", name(s3_gB_chk, replace)
_s3_assert `=(`"`.s3_gB_chk.title.text[1]'"' == "Untouched Graph Beta")' "AP-14 non-active GPH saved exact s3_gB"
graph drop s3_gB_chk

* 1c. Repeated same-name redraw + active polish without graph display
twoway scatter price weight, title("SameName v1") name(s3_dup, replace)
figset, polish name(s3_dup) title("SameName v1 Edited")
twoway scatter mpg weight, title("SameName v2 Fresh") name(s3_dup, replace)
figset, polish name(s3_dup) export("tests/out/s3/ap14_dup_v2") formats("svg") replace
local d_ok = 0
mata: st_local("d_ok", strofreal(s3_file_contains("tests/out/s3/ap14_dup_v2.svg", "v2 Fresh") & !s3_file_contains("tests/out/s3/ap14_dup_v2.svg", "v1")))
_s3_assert `=(`d_ok' == 1)' "AP-14 same-name redraw edited & exported v2 (never stale v1)"

* 1d. nodraw graph polished & exported cleanly without manual display
twoway scatter price mpg, title("NoDraw Original") name(s3_nd, replace) nodraw
figset, polish name(s3_nd) title("NoDraw Polished") export("tests/out/s3/ap14_nodraw") formats("svg pdf") replace
local nd_ok = 0
mata: st_local("nd_ok", strofreal(s3_file_contains("tests/out/s3/ap14_nodraw.svg", "NoDraw Polished")))
_s3_assert `=(r(n_failed) == 0 & `nd_ok' == 1)' "AP-14 nodraw graph polished & exported cleanly"

graph drop s3_gA s3_gB s3_dup s3_nd

* =============================================================================
* PART 2 (AP-15): Unified Palette Source Sync & Read-Only `figset colors`
* =============================================================================
di as text _n "--- Part 2 (AP-15): Static vs dynamic parity, 8 palettes & read-only figset colors ---"

* 2a. Static s/scheme-acadfig.scheme vs dynamically generated classic/categorical scheme
quietly figset, style(wide) palette(classic) barstyle(categorical)
quietly findfile "scheme-`c(scheme)'.scheme"
local dyn_classic `"`r(fn)'"'
quietly findfile "scheme-acadfig.scheme"
local sta_classic `"`r(fn)'"'
local s3_nchk = 0
local s3_ndiff = 0
mata: s3_compare_schemes(st_local("sta_classic"), st_local("dyn_classic"))
_s3_assert `=(`s3_nchk' >= 150 & `s3_ndiff' == 0)' "AP-15 static scheme-acadfig.scheme matches dynamic classic on all `s3_nchk' overlapping color keys (0 diffs)"

* 2b. All 8 palettes + oxford alias + diverging/ladder item-by-item check against generated schemes
foreach pal in classic cblind forest arctic sienna scarlet burgundy mono {
    local bs = cond("`pal'" == "mono", "ladder", "categorical")
    quietly figset, style(wide) palette(`pal') barstyle(`bs')
    quietly findfile "scheme-`c(scheme)'.scheme"
    local sp `"`r(fn)'"'

    quietly figset colors, palette(`pal') barstyle(`bs')
    _s3_assert `=("`r(mode)'" == "colors" & "`r(palette)'" == "`pal'" & "`r(barstyle)'" == "`bs'" & r(n_colors) == 12)' ///
        "AP-15 figset colors returns metadata for `pal'/`bs'"

    local all_ok = 1
    forvalues j = 1/12 {
        local vc  "`r(c`j')'"
        local vb  "`r(bar`j')'"
        local vbl "`r(barline`j')'"
        local vmf "`r(mfill`j')'"
        local vmr "`r(mrim`j')'"
        local va  "`r(area`j')'"
        local ok1 = 0
        local ok2 = 0
        local ok3 = 0
        local ok4 = 0
        local ok5 = 0
        local ok6 = 0
        mata: st_local("ok1", strofreal(s3_scheme_has_color(st_local("sp"), "p`j'",         st_local("vc"))))
        mata: st_local("ok2", strofreal(s3_scheme_has_color(st_local("sp"), "p`j'bar",      st_local("vb"))))
        mata: st_local("ok3", strofreal(s3_scheme_has_color(st_local("sp"), "p`j'barline",  st_local("vbl"))))
        mata: st_local("ok4", strofreal(s3_scheme_has_color(st_local("sp"), "p`j'markfill", st_local("vmf"))))
        mata: st_local("ok5", strofreal(s3_scheme_has_color(st_local("sp"), "p`j'markline", st_local("vmr"))))
        mata: st_local("ok6", strofreal(s3_scheme_has_color(st_local("sp"), "p`j'area",     st_local("va"))))
        if !(`ok1' & `ok2' & `ok3' & `ok4' & `ok5' & `ok6') local all_ok = 0
    }
    local vci "`r(ci_area)'"
    local vhf "`r(hist_fill)'"
    local okci = 0
    local okhf = 0
    mata: st_local("okci", strofreal(s3_scheme_has_color(st_local("sp"), "ci_area",   st_local("vci"))))
    mata: st_local("okhf", strofreal(s3_scheme_has_color(st_local("sp"), "histogram", st_local("vhf"))))
    if !(`okci' & `okhf') local all_ok = 0
    _s3_assert `=(`all_ok' == 1)' "AP-15 `pal' (`bs'): all 12 series + bar/mark/area/ci/hist match generated scheme 100%"
}

* Alias oxford -> forest & barstyle(diverging|diverging_rev)
quietly figset colors, palette(oxford)
_s3_assert `=("`r(palette)'" == "forest" & "`r(c1)'" == "16 106 62")' "AP-15 figset colors resolves oxford -> forest"
quietly figset colors, palette(classic) barstyle(diverging)
_s3_assert `=("`r(bar1)'" == "54 104 134%88" & "`r(bar2)'" == "192 198 206%88" & "`r(bar3)'" == "198 108 86%88")' ///
    "AP-15 figset colors returns diverging bar triad"
quietly figset colors, palette(classic) barstyle(diverging_rev)
_s3_assert `=("`r(bar1)'" == "198 108 86%88" & "`r(bar3)'" == "54 104 134%88")' ///
    "AP-15 figset colors returns diverging_rev bar triad"

* 2c. Strict read-only check (must NOT alter c(scheme), $FIGSET_*, e(), active graph, or adopath!)
sysuse auto, clear
quietly regress price mpg weight
local e_n_pre = e(N)
local e_b_pre = _b[mpg]
twoway scatter price mpg, title("RO Graph") name(s3_ro, replace)
set scheme s1mono
global FIGSET_PALETTE "classic"
local pre_ado `"`c(adopath)'"'

figset colors, palette(cblind)
_s3_assert `=("`c(scheme)'" == "s1mono")' "AP-15 figset colors does NOT modify c(scheme)"
_s3_assert `=("$FIGSET_PALETTE" == "classic")' "AP-15 figset colors does NOT modify $FIGSET_PALETTE"
_s3_assert `=(e(N) == `e_n_pre' & abs(_b[mpg] - `e_b_pre') < 1e-12)' "AP-15 figset colors preserves e() estimation results"
_s3_assert `=(`"`c(adopath)'"' == `"`pre_ado'"')' "AP-15 figset colors does NOT alter adopath"
_s3_assert `=(`"`.s3_ro.title.text[1]'"' == "RO Graph")' "AP-15 figset colors does NOT modify active graph"
graph drop s3_ro

* 2d. Negative validation on figset colors
capture quietly figset colors, palette(nope)
_s3_assert `=(_rc == 198)' "AP-15 invalid palette in figset colors -> r(198)"
capture quietly figset colors, barstyle(bad)
_s3_assert `=(_rc == 198)' "AP-15 invalid barstyle in figset colors -> r(198)"
capture quietly figset colors, palette("")
_s3_assert `=(_rc == 198)' "AP-15 empty palette() in figset colors -> r(198)"
capture quietly figset colors, bogusopt
_s3_assert `=(_rc == 198)' "AP-15 unknown option in figset colors -> r(198)"

* 2e. Real CI band + point estimate + reference line built strictly from `figset colors` returns!
clear
set obs 12
gen t = _n - 4
gen est = cond(t < 0, 0.02*t, 0.15 + 0.08*t)
gen lo  = est - 0.12
gen hi  = est + 0.12

figset
figset, style(wide) palette(classic)
quietly figset colors, palette(classic)
local col_ci1  "`r(ci1)'"
local col_c1   "`r(c1)'"
local col_c2   "`r(c2)'"

twoway (rarea hi lo t, fcolor("`col_ci1'") lwidth(none)) ///
       (connected est t, lcolor("`col_c1'") mcolor("`col_c1'")), ///
       yline(0, lcolor("`col_c2'") lpattern(dash)) ///
       title("使用 figset colors 返回值绘制置信带与点估计") ///
       xtitle("相对期数 t") ytitle("估计值") ///
       legend(order(2 "点估计 r(c1)" 1 "95% 置信带 r(ci1)")) ///
       name(s3_ci_demo, replace)
figset, polish font(simsun_times) mathitalic name(s3_ci_demo) ///
    export("tests/out/s3/ap15_ci_reuse") formats("png pdf svg") dpi(320) replace
_s3_assert `=(r(n_failed) == 0)' "AP-15 CI band + point estimate + refline using figset colors exported cleanly"
local p1_cls "`.s3_ci_demo.plotregion1.plot1.classname'"
local p2_cls "`.s3_ci_demo.plotregion1.plot2.classname'"
local n_leg  = `.s3_ci_demo.legend.plotregion1.label.arrnels'
_s3_assert `=("`p1_cls'" != "" & "`p2_cls'" != "" & `n_leg' == 2)' "AP-15 plot layers (`p1_cls', `p2_cls') and legend entries (`n_leg') verified"
graph drop s3_ci_demo

* =============================================================================
* PART 3 (AP-16): Session Export Defaults & Atomic `formats(png pdf gph)`
* =============================================================================
di as text _n "--- Part 3 (AP-16): exportformats()/exportdpi(), override isolation & atomic GPH ---"

* 3a. Negative checks on exportformats()/exportdpi() & preserved AP-05 orphan rules
figset
capture quietly figset, exportformats("png bmp")
_s3_assert `=(_rc == 198 & "$FIGSET_EXPORT_FORMATS" == "")' "AP-16 invalid exportformats() -> r(198), zero state leak"
capture quietly figset, exportformats("")
_s3_assert `=(_rc == 198)' "AP-16 empty exportformats() -> r(198)"
capture quietly figset, exportdpi(0)
_s3_assert `=(_rc == 198 & "$FIGSET_EXPORT_DPI" == "")' "AP-16 non-positive exportdpi(0) -> r(198), zero state leak"
capture quietly figset, exportdpi(12.5)
_s3_assert `=(_rc == 198)' "AP-16 non-integer exportdpi(12.5) -> r(198)"
capture quietly figset, formats("png pdf gph")
_s3_assert `=(_rc == 198)' "AP-16 preserves AP-05: orphan formats() without export() -> r(198)"
capture quietly figset, dpi(320)
_s3_assert `=(_rc == 198)' "AP-16 preserves AP-05: orphan dpi() without export() -> r(198)"
capture quietly figset, query exportformats("png")
_s3_assert `=(_rc == 198)' "AP-16 exportformats() mutually exclusive with query -> r(198)"

* 3b. Default behavior when exportformats/exportdpi omitted -> still "png pdf" @ 450 DPI
sysuse auto, clear
figset
figset, style(default) palette(classic)
twoway scatter price mpg, title("Default Export Check") name(s3_def, replace)
capture erase "tests/out/s3/ap16_default.png"
capture erase "tests/out/s3/ap16_default.pdf"
capture erase "tests/out/s3/ap16_default.gph"
figset, name(s3_def) export("tests/out/s3/ap16_default") replace
confirm file "tests/out/s3/ap16_default.png"
confirm file "tests/out/s3/ap16_default.pdf"
capture confirm file "tests/out/s3/ap16_default.gph"
_s3_assert `=(_rc != 0 & r(dpi) == 450)' "AP-16 omitted defaults still output png + pdf @ 450 DPI (no unexpected gph)"
graph drop s3_def

* 3c. Set session defaults: exportformats("png pdf gph") exportdpi(320) + query check
figset, style(wide) palette(classic) exportformats("png, pdf, gph, png") exportdpi(320)
_s3_assert `=("$FIGSET_EXPORT_FORMATS" == "png pdf gph" & "$FIGSET_EXPORT_DPI" == "320")' ///
    "AP-16 session export defaults deduplicated and stored"
figset, query
_s3_assert `=("`r(export_formats)'" == "png pdf gph" & r(export_dpi) == 320)' ///
    "AP-16 figset, query returns export_formats & export_dpi"

* 3d. Batch export inheriting session defaults (png + pdf + gph @ 320 DPI)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("批量导出图一") legend(order(1 "国产" 2 "进口")) name(s3_b1, replace)
twoway (scatter weight mpg if !foreign) (scatter weight mpg if foreign), ///
    title("批量导出图二") legend(order(1 "国产重" 2 "进口重")) name(s3_b2, replace)

figset, polish font(simsun_times) name(s3_b1) export("tests/out/s3/ap16_b1") replace
_s3_assert `=(r(n_failed) == 0 & r(dpi) == 320 & r(png_width) == 2176)' "AP-16 b1 inherited png pdf gph @ 320 DPI (2176 px)"
confirm file "tests/out/s3/ap16_b1.png"
confirm file "tests/out/s3/ap16_b1.pdf"
confirm file "tests/out/s3/ap16_b1.gph"
mata: s3_png_size("tests/out/s3/ap16_b1.png")
_s3_assert `=(`s3_pw' == 2176 & `s3_ph' == 1056)' "AP-16 b1 PNG IHDR matches 2176x1056"

* 3e. Per-call override (formats("png") dpi(200)) must NOT write back to session defaults!
capture erase "tests/out/s3/ap16_b2_ovr.pdf"
capture erase "tests/out/s3/ap16_b2_ovr.gph"
figset, polish font(simsun_times) name(s3_b2) export("tests/out/s3/ap16_b2_ovr") formats("png") dpi(200) replace
_s3_assert `=(r(dpi) == 200 & r(png_width) == 1360)' "AP-16 per-call override exported PNG @ 200 DPI (1360 px)"
capture confirm file "tests/out/s3/ap16_b2_ovr.pdf"
local no_pdf = (_rc != 0)
capture confirm file "tests/out/s3/ap16_b2_ovr.gph"
local no_gph = (_rc != 0)
_s3_assert `=(`no_pdf' & `no_gph' & "$FIGSET_EXPORT_FORMATS" == "png pdf gph" & "$FIGSET_EXPORT_DPI" == "320")' ///
    "AP-16 per-call override did NOT write back to session export defaults"

* 3f. Subsequent export with Chinese path, spaces, and trailing .gph extension still uses session defaults!
figset, name(s3_b2) export("tests/out/s3/中文 导出/测试 图形 02.gph") replace
confirm file "tests/out/s3/中文 导出/测试 图形 02.png"
confirm file "tests/out/s3/中文 导出/测试 图形 02.pdf"
confirm file "tests/out/s3/中文 导出/测试 图形 02.gph"
_s3_assert `=(r(dpi) == 320 & r(png_width) == 1360*320/200)' "AP-16 Chinese/space path + .gph strip + inherited 320 DPI passed"

* 3g. Alternating multi-graph export + GPH reopen & editability verification
figset, name(s3_b1) export("tests/out/s3/ap16_alt_1") replace
figset, name(s3_b2) export("tests/out/s3/ap16_alt_2") replace
graph drop s3_b1 s3_b2

quietly graph use "tests/out/s3/ap16_alt_1.gph", name(s3_re1, replace)
quietly graph use "tests/out/s3/ap16_alt_2.gph", name(s3_re2, replace)
local re1_t `"`.s3_re1.title.text[1]'"'
local re2_t `"`.s3_re2.title.text[1]'"'
local re1_w = `.s3_re1.style.declared_xsize.val'
local re1_l = `.s3_re1.legend.plotregion1.label.arrnels'
_s3_assert `=(strpos(`"`re1_t'"', "图一") > 0 & strpos(`"`re2_t'"', "图二") > 0 & abs(`re1_w' - 6.8) < 0.01 & `re1_l' == 2)' ///
    "AP-16 reopened GPHs match exact titles, legends, and 6.8in declared width"
figset, name(s3_re1) title("GPH 重开二次修改成功")
_s3_assert `=(`"`.s3_re1.title.text[1]'"' == "GPH 重开二次修改成功")' "AP-16 GPH reopened & re-edited cleanly"

* 3h. AP-07 parity on gph: noreplace protection + staging/commit rollback leaving zero temp files
capture quietly figset, name(s3_re1) export("tests/out/s3/ap16_alt_1") noreplace
_s3_assert `=(_rc == 602)' "AP-16 noreplace blocks overwriting existing .gph/.png/.pdf with r(602)"

* Fault injection: gph staging failure -> existing png/pdf/gph untouched, zero _ap_* left
global FIGSET_TEST_FAIL_EXPORT_FMT "gph"
capture quietly figset, name(s3_re2) export("tests/out/s3/ap16_alt_1") replace
local rc_gf = _rc
global FIGSET_TEST_FAIL_EXPORT_FMT ""
_s3_assert `=(`rc_gf' != 0)' "AP-16 gph staging failure returns non-zero (rc=`rc_gf')"
quietly graph use "tests/out/s3/ap16_alt_1.gph", name(s3_chk_roll, replace)
_s3_assert `=(strpos(`"`.s3_chk_roll.title.text[1]'"', "图一") > 0)' "AP-16 gph staging failure left original ap16_alt_1.gph intact"
graph drop s3_chk_roll

* Fault injection: gph commit failure -> previously committed png/pdf rolled back, zero temp files!
global FIGSET_TEST_FAIL_COMMIT_FMT "gph"
capture quietly figset, name(s3_re2) export("tests/out/s3/ap16_alt_1") replace
local rc_gc = _rc
global FIGSET_TEST_FAIL_COMMIT_FMT ""
_s3_assert `=(`rc_gc' != 0)' "AP-16 gph commit failure returns non-zero (rc=`rc_gc')"
quietly graph use "tests/out/s3/ap16_alt_1.gph", name(s3_chk_roll2, replace)
_s3_assert `=(strpos(`"`.s3_chk_roll2.title.text[1]'"', "图一") > 0)' "AP-16 gph commit failure rolled back all targets cleanly"
local tmps : dir "tests/out/s3" files "_ap_*"
_s3_assert `=(strtrim(`"`tmps'"') == "")' "AP-16 zero temporary _ap_* files left after rollback"

* 3i. Bare figset & reset clear export defaults cleanly
figset
_s3_assert `=("$FIGSET_EXPORT_FORMATS" == "" & "$FIGSET_EXPORT_DPI" == "")' "AP-16 bare figset clears export defaults"
figset, exportformats("gph") exportdpi(200)
figset, reset
_s3_assert `=("$FIGSET_EXPORT_FORMATS" == "" & "$FIGSET_EXPORT_DPI" == "")' "AP-16 figset, reset clears export defaults"

graph drop s3_re1 s3_re2 s3_chk_roll2

* Cleanly restore session
quietly figset, restore
global FIGSET_CACHE_ROOT ""
capture quietly adopath - "f"
capture quietly adopath - "s"
if "`_HOST_SCM'" != "" & "`c(scheme)'" != "`_HOST_SCM'" {
    capture set scheme `_HOST_SCM'
}

di as result _n "ALL STAGE 3 (AP-14 / AP-15 / AP-16) REGRESSION TESTS PASSED!"
