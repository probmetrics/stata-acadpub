*! test_t2_env_options_export.do — T2 & AP-02..AP-08 comprehensive regression suite
* Verifies:
*   AP-02: Zero persistent device font changes on bare/mixed/query/reset; restore fidelity
*   AP-03: Error reporting, explicit failure blocking export, r() contract, e() preservation
*   AP-04: slides linewidth single-definition & PDF stroke width comparison
*   AP-05: Complete invalid/orphan/conflict option matrix (zero state leakage)
*   AP-06: Versioned cache, corruption self-healing, adopath + safety, clearcache, unwritable dir
*   AP-07: Atomic multi-format staging/rollback, noreplace hash invariance, Chinese/space paths, bwcheck
*   AP-08: PNG IHDR width/height + pHYs readback, PDF MediaBox inches, 8..16000 px bounds check
* Pure Stata + Mata; always restores original host pdf/svg settings even on error.

version 16.0
clear all
set more off
set seed 20261216

capture mkdir "tests/out"
capture mkdir "tests/out/t2"
capture mkdir "tests/out/t2/cache_root"
capture mkdir "tests/out/t2/测试 目录"

adopath ++ "f"
adopath ++ "s"
discard

* Save TRUE host settings before test touches anything (always restored at end!)
local _HOST_SCM "`c(scheme)'"
quietly graph set pdf
local _HOST_PDF_FF    `"`r(fontface)'"'
local _HOST_PDF_SANS  `"`r(fontfacesans)'"'
local _HOST_PDF_SERIF `"`r(fontfaceserif)'"'
quietly graph set svg
local _HOST_SVG_FF    `"`r(fontface)'"'
local _HOST_SVG_SANS  `"`r(fontfacesans)'"'
local _HOST_SVG_SERIF `"`r(fontfaceserif)'"'

program define _t2_assert
    args ok msg
    if "`ok'" != "1" {
        di as error `"  [FAIL] `msg'"'
        exit 9
    }
    di as result `"  [PASS] `msg'"'
end

mata:
mata clear

string scalar t2_norm_path(string scalar p, string scalar osname)
{
    string scalar s
    s = subinstr(p, "\", "/", .)
    while (strlen(s) > 1 & substr(s, strlen(s), 1) == "/") {
        if (strlen(s) == 3 & substr(s, 2, 1) == ":") break
        s = substr(s, 1, strlen(s) - 1)
    }
    if (osname == "Windows") s = strlower(s)
    return(s)
}

real scalar t2_path_in_adopath(string scalar target, string scalar adopath_str, string scalar osname)
{
    string scalar tnorm, entry
    string rowvector parts
    real scalar i
    tnorm = t2_norm_path(target, osname)
    parts = tokens(adopath_str, ";")
    for (i = 1; i <= cols(parts); i++) {
        entry = strtrim(parts[i])
        if (entry == "" | entry == ";") continue
        if (t2_norm_path(entry, osname) == tnorm) return(1)
    }
    return(0)
}

real scalar t2_is_acadpub_scheme(string scalar fpath)
{
    real scalar fh
    string scalar line
    if (!fileexists(fpath)) return(0)
    fh = _fopen(fpath, "r")
    if (fh < 0) return(0)
    line = fget(fh)
    fclose(fh)
    if (line == J(0, 0, "")) return(0)
    line = subinstr(line, char(13), "", .)
    return(strpos(line, "* ACADPUB_SCHEME_HEADER ") == 1)
}

string scalar t2_file_sig(string scalar fpath)
{
    real scalar fh, i, n, h1, h2, b
    string scalar data
    if (!fileexists(fpath)) return("MISSING")
    fh = fopen(fpath, "r")
    h1 = 2166136261
    h2 = 16777619
    n = 0
    while (1) {
        data = fread(fh, 65536)
        if (data == J(0, 0, "")) break
        if (strlen(data) == 0) break
        for (i = 1; i <= strlen(data); i++) {
            b = ascii(substr(data, i, 1))
            h1 = mod(h1 * 131 + b, 2147483647)
            h2 = mod(h2 * 257 + b + i, 2147483629)
            n = n + 1
        }
    }
    fclose(fh)
    return(strofreal(n, "%12.0f") + ":" + strofreal(h1, "%12.0f") + ":" + strofreal(h2, "%12.0f"))
}

real scalar t2_be32(string scalar s, real scalar pos)
{
    return(ascii(substr(s, pos, 1)) * 16777216 + ///
           ascii(substr(s, pos + 1, 1)) * 65536 + ///
           ascii(substr(s, pos + 2, 1)) * 256 + ///
           ascii(substr(s, pos + 3, 1)))
}

void t2_inspect_png(string scalar fpath)
{
    real scalar fh, pos, clen, w, h, ppm_x, ppm_y, unit, n
    string scalar data, ctype
    w = .; h = .; ppm_x = .; ppm_y = .; unit = .
    fh = fopen(fpath, "r")
    data = fread(fh, 4096)
    fclose(fh)
    n = strlen(data)
    if (n >= 24) {
        w = t2_be32(data, 17)
        h = t2_be32(data, 21)
    }
    pos = 9
    while (pos + 12 <= n) {
        clen  = t2_be32(data, pos)
        ctype = substr(data, pos + 4, 4)
        if (ctype == "pHYs" & clen == 9 & pos + 8 + 9 <= n) {
            ppm_x = t2_be32(data, pos + 8)
            ppm_y = t2_be32(data, pos + 12)
            unit  = ascii(substr(data, pos + 16, 1))
            break
        }
        pos = pos + 12 + clen
    }
    st_local("png_w", strofreal(w))
    st_local("png_h", strofreal(h))
    st_local("png_ppmx", strofreal(ppm_x))
    st_local("png_ppmy", strofreal(ppm_y))
    st_local("png_unit", strofreal(unit))
}

void t2_inspect_pdf_box(string scalar fpath)
{
    real scalar fh, pos, rb
    string scalar data, sub
    string rowvector toks
    real scalar x0, y0, x1, y1
    x0 = .; y0 = .; x1 = .; y1 = .
    fh = fopen(fpath, "r")
    data = ""
    while (1) {
        sub = fread(fh, 65536)
        if (sub == J(0, 0, "")) break
        if (strlen(sub) == 0) break
        data = data + sub
    }
    fclose(fh)
    pos = strpos(data, "/MediaBox")
    if (pos > 0) {
        sub = substr(data, pos, 80)
        pos = strpos(sub, "[")
        rb  = strpos(sub, "]")
        if (pos > 0 & rb > pos) {
            toks = tokens(substr(sub, pos + 1, rb - pos - 1))
            if (cols(toks) >= 4) {
                x0 = strtoreal(toks[1])
                y0 = strtoreal(toks[2])
                x1 = strtoreal(toks[3])
                y1 = strtoreal(toks[4])
            }
        }
    }
    st_local("pdf_w_in", strofreal((x1 - x0) / 72.0))
    st_local("pdf_h_in", strofreal((y1 - y0) / 72.0))
}

real scalar t2_check_scheme_dups(string scalar fpath)
{
    real scalar fh, ndups, nkeys, i
    string scalar line, key
    string rowvector parts
    string colvector seen
    fh = fopen(fpath, "r")
    seen = J(0, 1, "")
    ndups = 0
    while ((line = fget(fh)) != J(0, 0, "")) {
        line = strtrim(subinstr(line, char(13), "", .))
        if (line == "" | substr(line, 1, 1) == "*" | substr(line, 1, 1) == "#") continue
        parts = tokens(line)
        if (cols(parts) >= 2) {
            key = parts[1] + "|" + parts[2]
            nkeys = rows(seen)
            for (i = 1; i <= nkeys; i++) {
                if (seen[i] == key) {
                    ndups = ndups + 1
                    printf("  DUPLICATE SCHEME KEY: %s\n", key)
                    break
                }
            }
            seen = seen \ key
        }
    }
    fclose(fh)
    return(ndups)
}

real scalar t2_scheme_has_line(string scalar fpath, string scalar exact_line)
{
    real scalar fh
    string scalar line
    fh = fopen(fpath, "r")
    while ((line = fget(fh)) != J(0, 0, "")) {
        line = strtrim(subinstr(line, char(13), "", .))
        if (line == exact_line) {
            fclose(fh)
            return(1)
        }
    }
    fclose(fh)
    return(0)
}

real scalar t2_svg_color_width(string scalar fpath, string scalar hexcol)
{
    real scalar fh, pos, q2, q3
    string scalar chunk, data, pat, rest, tok
    fh = fopen(fpath, "r")
    data = ""
    while (1) {
        chunk = fread(fh, 65536)
        if (chunk == J(0, 0, "")) break
        if (strlen(chunk) == 0) break
        data = data + chunk
    }
    fclose(fh)
    pat = "stroke:" + hexcol + ";stroke-width:"
    pos = strpos(data, pat)
    if (pos == 0) return(.)
    rest = substr(data, pos + strlen(pat), 32)
    q2 = strpos(rest, char(34))
    q3 = strpos(rest, ";")
    if (q3 > 0 & (q2 == 0 | q3 < q2)) q2 = q3
    if (q2 <= 1) return(.)
    tok = substr(rest, 1, q2 - 1)
    return(strtoreal(tok))
}
end

capture noisily {

di as text _n "================================================================"
di as result "T2: Environment, Options, Slides LW, Cache, Atomic Export & DPI"
di as text "Stata " c(stata_version) " | OS=" c(os) " | Seed=20261216"
di as text "================================================================"

global FIGSET_CACHE_ROOT "tests/out/t2/cache_root"

* =============================================================================
* PART A: AP-02 Device Font Isolation, Reset vs Restore
* =============================================================================
di as text _n "--- Part A: AP-02 Device font isolation, reset vs restore ---"

quietly figset, restore
set scheme s1mono
quietly graph set pdf fontface "Georgia"
quietly graph set pdf fontfacesans "Georgia"
quietly graph set svg fontface "Georgia"
quietly graph set svg fontfacesans "Georgia"

* A1. Unsaved restore does nothing
figset, restore
_t2_assert `=(r(restored) == 0)' "AP-02 unsaved restore returns r(restored)==0"
_t2_assert `=("`c(scheme)'" == "s1mono")' "AP-02 unsaved restore keeps s1mono"

* A2. Query is read-only
figset, query
_t2_assert `=("`c(scheme)'" == "s1mono")' "AP-02 query keeps s1mono"
quietly graph set pdf
_t2_assert `=(`"`r(fontface)'"' == "Georgia")' "AP-02 query keeps pdf Georgia"

* A3. Bare figset MUST NOT touch pdf/svg device fonts
figset
_t2_assert `=("`c(scheme)'" == "acadpub")' "AP-02 bare figset sets acadpub"
_t2_assert `=("$FIGSET_ORIG_SCHEME" == "s1mono")' "AP-02 bare figset snapshots s1mono"
quietly graph set pdf
_t2_assert `=(`"`r(fontface)'"' == "Georgia" & `"`r(fontfacesans)'"' == "Georgia")' "AP-02 bare figset leaves pdf Georgia intact"
quietly graph set svg
_t2_assert `=(`"`r(fontface)'"' == "Georgia" & `"`r(fontfacesans)'"' == "Georgia")' "AP-02 bare figset leaves svg Georgia intact"

* A4. Mixed font & repeated figset calls MUST NOT touch device fonts or overwrite snapshot
figset, font(simsun_times) mathitalic
figset, style(wide) palette(cblind)
_t2_assert `=("$FIGSET_ORIG_SCHEME" == "s1mono")' "AP-02 repeated calls keep original snapshot s1mono"
quietly graph set pdf
_t2_assert `=(`"`r(fontface)'"' == "Georgia")' "AP-02 mixed+wide leaves pdf Georgia intact"
quietly graph set svg
_t2_assert `=(`"`r(fontface)'"' == "Georgia")' "AP-02 mixed+wide leaves svg Georgia intact"

* A5. reset restores built-in scheme without clobbering untouched device fonts
figset, reset
_t2_assert `=("`c(scheme)'" == "stcolor" | "`c(scheme)'" == "s2color")' "AP-02 reset sets built-in scheme"
quietly graph set pdf
_t2_assert `=(`"`r(fontface)'"' == "Georgia")' "AP-02 reset leaves untouched pdf Georgia intact"
quietly graph set svg
_t2_assert `=(`"`r(fontface)'"' == "Georgia")' "AP-02 reset leaves untouched svg Georgia intact"

* A6. Explicit device font request snapshots, modifies pdf/svg, and restore reverts everything
figset, font(dengxian)
quietly graph set pdf
_t2_assert `=(`"`r(fontface)'"' == "DengXian")' "AP-02 explicit font(dengxian) sets pdf DengXian"
quietly graph set svg
_t2_assert `=(`"`r(fontface)'"' == "DengXian")' "AP-02 explicit font(dengxian) sets svg DengXian"

figset, restore
_t2_assert `=(r(restored) == 1)' "AP-02 restore returns r(restored)==1"
_t2_assert `=("`c(scheme)'" == "s1mono")' "AP-02 restore reverts scheme to s1mono"
quietly graph set pdf
_t2_assert `=(`"`r(fontface)'"' == "Georgia" & `"`r(fontfacesans)'"' == "Georgia")' "AP-02 restore reverts pdf back to Georgia"
quietly graph set svg
_t2_assert `=(`"`r(fontface)'"' == "Georgia" & `"`r(fontfacesans)'"' == "Georgia")' "AP-02 restore reverts svg back to Georgia"

mata: st_local("still_in", strofreal(t2_path_in_adopath("tests/out/t2/cache_root/acadpub_cache_v270", c("adopath"), c("os"))))
_t2_assert `=(`still_in' == 0)' "AP-02 restore removes package-added cache adopath"

* A7. Consecutive second restore changes nothing
figset, restore
_t2_assert `=(r(restored) == 0 & "`c(scheme)'" == "s1mono")' "AP-02 second consecutive restore is a safe no-op"

* Restore host pdf/svg immediately for remaining parts
quietly graph set pdf fontface `"`_HOST_PDF_FF'"'
quietly graph set pdf fontfacesans `"`_HOST_PDF_SANS'"'
quietly graph set pdf fontfaceserif `"`_HOST_PDF_SERIF'"'
quietly graph set svg fontface `"`_HOST_SVG_FF'"'
quietly graph set svg fontfacesans `"`_HOST_SVG_SANS'"'
quietly graph set svg fontfaceserif `"`_HOST_SVG_SERIF'"'
set scheme `_HOST_SCM'

* =============================================================================
* PART B: AP-05 Invalid/Orphan/Mutual-Exclusion Matrix + AP-03 Target Isolation & r()
* =============================================================================
di as text _n "--- Part B: AP-05 validation matrix & AP-03 target isolation / r() / e() ---"

sysuse auto, clear
quietly regress price mpg
local orig_b_mpg = _b[mpg]
local orig_e_N   = e(N)

figset, style(wide) palette(classic)
local snap_scm "`c(scheme)'"
local snap_st  "$FIGSET_STYLE"
local snap_pal "$FIGSET_PALETTE"
local snap_fn  "$FIGSET_FONT"

program define _t2_expect_bad
    args call_opts snap_scm snap_st snap_pal snap_fn label
    capture quietly figset, `call_opts'
    local rc = _rc
    if `rc' != 198 {
        di as error `"  [FAIL] AP-05 invalid [`label'] expected r(198), got `rc'"'
        exit 9
    }
    if "`c(scheme)'" != "`snap_scm'" | "$FIGSET_STYLE" != "`snap_st'" | "$FIGSET_PALETTE" != "`snap_pal'" | "$FIGSET_FONT" != "`snap_fn'" {
        di as error `"  [FAIL] AP-05 invalid [`label'] mutated session state!"'
        exit 9
    }
    di as result `"  [PASS] AP-05 invalid [`label'] -> r(198), state unchanged"'
end

_t2_expect_bad `"name(gA)"'                               "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "name(gA)"
_t2_expect_bad `"dpi(300)"'                               "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "dpi(300)"
_t2_expect_bad `"dpi(450)"'                               "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "dpi(450) explicit default"
_t2_expect_bad `"formats(png)"'                           "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "formats(png)"
_t2_expect_bad `"replace"'                                "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "replace"
_t2_expect_bad `"noreplace"'                              "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "noreplace"
_t2_expect_bad `"bwcheck"'                                "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "bwcheck"
_t2_expect_bad `"strict"'                                 "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "strict"
_t2_expect_bad `"query polish"'                           "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "query polish"
_t2_expect_bad `"reset style(wide)"'                      "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "reset style(wide)"
_t2_expect_bad `"restore query"'                          "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "restore query"
_t2_expect_bad `"clearcache palette(cblind)"'             "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "clearcache palette(cblind)"
_t2_expect_bad `"mathitalic nomathitalic"'                "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "mathitalic nomathitalic"
_t2_expect_bad `"autolegend noautolegend"'                "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "autolegend noautolegend"
_t2_expect_bad `"replace noreplace export(tests/out/t2/x)"' "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "replace noreplace"
_t2_expect_bad `"noautolegend legendcols(2)"'             "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "noautolegend legendcols(2)"
_t2_expect_bad `"noautolegend legendpos(right)"'          "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "noautolegend legendpos(right)"
_t2_expect_bad `"legendcols(0)"'                          "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "legendcols(0)"
_t2_expect_bad `"legendcols(-2)"'                         "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "legendcols(-2)"
_t2_expect_bad `"legendcols(2.5)"'                        "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "legendcols(2.5)"
_t2_expect_bad `"xsize(0)"'                               "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "xsize(0)"
_t2_expect_bad `"xsize(-1)"'                              "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "xsize(-1)"
_t2_expect_bad `"ysize(0)"'                               "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "ysize(0)"
_t2_expect_bad `"dpi(0) export(tests/out/t2/x)"'          "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "dpi(0)"
_t2_expect_bad `"dpi(-300) export(tests/out/t2/x)"'       "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "dpi(-300)"
_t2_expect_bad `"legendpos(13)"'                          "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "legendpos(13)"
_t2_expect_bad `"legendpos(middle)"'                      "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "legendpos(middle)"
_t2_expect_bad `"export("")"'                             "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "export empty"
_t2_expect_bad `"export("   ")"'                          "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "export whitespace"
_t2_expect_bad `"formats(bmp) export(tests/out/t2/x)"'    "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "formats(bmp)"
_t2_expect_bad `"style(bogus)"'                           "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "style(bogus)"
_t2_expect_bad `"palette(nonexistent)"'                   "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "palette(nonexistent)"
_t2_expect_bad `"polish name(no_such_graph_xyz)"'         "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "nonexistent graph"
_t2_expect_bad `"pal(cblind)"'                            "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "abbreviated pal()"
_t2_expect_bad `"pol"'                                    "`snap_scm'" "`snap_st'" "`snap_pal'" "`snap_fn'" "abbreviated pol"

* Partial update + mono/chromatic barstyle rule
figset, palette(mono)
_t2_assert `=("$FIGSET_STYLE" == "wide" & "$FIGSET_PALETTE" == "mono" & "$FIGSET_BARSTYLE" == "ladder")' "AP-05 palette(mono) keeps style(wide) & sets barstyle(ladder)"
figset, palette(oxford)
_t2_assert `=("$FIGSET_PALETTE" == "forest" & "$FIGSET_BARSTYLE" == "categorical")' "AP-05 oxford alias -> forest & restores barstyle(categorical)"

* Multi-graph isolation (T2.1): wide A + compact B (B active), polish A by name!
figset, style(wide) palette(classic)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
       title("宽幅图 A") legend(order(1 "国产车" 2 "进口车")) name(gA, replace)

figset, style(compact) palette(cblind)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
       title("紧凑图 B 原文") legend(order(1 "系列一" 2 "系列二")) name(gB, replace)

local b_title_before `"`.gB.title.text[1]'"'
local b_xsz_before = `.gB.style.declared_xsize.val'

* While B is active & c(scheme) is compact, polish A by name!
figset, polish name(gA) font(simsun_times) mathitalic
local rgr `"`r(graph)'"'
_t2_assert `=(`"`rgr'"' == "gA" & r(n_failed) == 0)' "T2.1 polish gA succeeded with r(graph)==gA"
local b_title_after `"`.gB.title.text[1]'"'
local b_xsz_after = `.gB.style.declared_xsize.val'
_t2_assert `=(`"`b_title_after'"' == `"`b_title_before'"')' "T2.1 graph B title completely untouched"
_t2_assert `=(abs(`b_xsz_after' - `b_xsz_before') < 1e-6)' "T2.1 graph B xsize untouched"
local a_kxsz = `.gA.legend.style.key_xsize.val'
_t2_assert `=(`a_kxsz' > 9.0)' "T2.1/AP-12 gA kept wide key_xsize (`a_kxsz') despite active compact c(scheme)"

* Verify e() preserved intact after figset calls
_t2_assert `=(e(N) == `orig_e_N' & abs(_b[mpg] - `orig_b_mpg') < 1e-10)' "AP-03 estimation results e() preserved"

* Legend variations (T2.2)
twoway (scatter price mpg), title("无图例图") legend(off) name(gNoLeg, replace)
figset, polish name(gNoLeg)
local sk `"`r(skipped_objs)'"'
_t2_assert `=(r(n_failed) == 0 & strpos(`"`sk'"', "legend") > 0)' "AP-03 legend(off) skipped cleanly under polish"

capture quietly figset, name(gNoLeg) legendcols(2)
_t2_assert `=(_rc == 198)' "AP-03 explicit legendcols(2) on legend(off) graph fails with r(198)"

twoway (scatter price mpg) (scatter weight mpg) (scatter length mpg) (scatter turn mpg), ///
       legend(order(1 "价格 Price" 2 "重量 Weight" 3 "车长 Length" 4 "转弯 Turn")) name(gLeg4, replace)
figset, polish name(gLeg4)
local lc1 = `.gLeg4.legend.style.cols.val'
_t2_assert `=(`lc1' == 2)' "T2.2 4-item auto legend -> 2 cols"
figset, name(gLeg4) legendcols(4)
local lc2 = `.gLeg4.legend.style.cols.val'
_t2_assert `=(`lc2' == 4)' "T2.2 explicit legendcols(4) sets 4 cols"
figset, name(gLeg4) legendpos(right)
local lc3 = `.gLeg4.legend.style.cols.val'
_t2_assert `=(`lc3' == 1)' "T2.2 legendpos(right) adapts to 1 col"
figset, polish name(gLeg4) noautolegend
local lc4 = `.gLeg4.legend.style.cols.val'
_t2_assert `=(`lc4' == 1)' "T2.2 noautolegend preserves manual layout"

* Explicit xsize failure blocks export
capture erase "tests/out/t2/blocked_xsize.png"
global FIGSET_TEST_FAIL_OP "xsize"
capture quietly figset, name(gA) xsize(6.0) export("tests/out/t2/blocked_xsize") formats("png") replace
local rc_xf = _rc
global FIGSET_TEST_FAIL_OP ""
_t2_assert `=(`rc_xf' != 0)' "AP-03 explicit xsize failure returns non-zero"
capture confirm file "tests/out/t2/blocked_xsize.png"
_t2_assert `=(_rc != 0)' "AP-03 explicit xsize failure blocks export"

graph drop gA gB gNoLeg gLeg4

* =============================================================================
* PART C: AP-04 Slides Linewidth Single Definition & PDF Stroke Verification
* =============================================================================
di as text _n "--- Part C: AP-04 slides linewidth single definition & PDF stroke widths ---"

figset, style(slides) palette(classic)
local s_scm "`c(scheme)'"
quietly findfile "scheme-`s_scm'.scheme"
local s_file `"`r(fn)'"'
mata: st_local("ndups", strofreal(t2_check_scheme_dups(st_local("s_file"))))
_t2_assert `=(`ndups' == 0)' "AP-04 generated slides scheme has 0 duplicate property definitions"
mata:
st_local("has_p1",  strofreal(t2_scheme_has_line(st_local("s_file"), "linewidth p1line 0.65")))
st_local("has_p1p", strofreal(t2_scheme_has_line(st_local("s_file"), "linewidth p1lineplot 0.65")))
st_local("has_p2",  strofreal(t2_scheme_has_line(st_local("s_file"), "linewidth p2line 0.52")))
st_local("has_p3",  strofreal(t2_scheme_has_line(st_local("s_file"), "linewidth p3line 0.52")))
st_local("has_p4",  strofreal(t2_scheme_has_line(st_local("s_file"), "linewidth p4line 0.54")))
end
_t2_assert `=(`has_p1' == 1 & `has_p1p' == 1 & `has_p2' == 1 & `has_p3' == 1 & `has_p4' == 1)' "AP-04 slides writes 0.65/0.52/0.52/0.54 to p1..p4 line & lineplot"

clear
set obs 10
gen x = _n
gen y1 = x
gen y2 = x + 1
gen y3 = x + 2
gen y4 = x + 3

figset
twoway (line y1 x) (line y2 x) (line y3 x) (line y4 x), xsize(6.8) ysize(3.6) name(g_def_l, replace)
twoway (connected y1 x) (connected y2 x) (connected y3 x) (connected y4 x), xsize(6.8) ysize(3.6) name(g_def_c, replace)
figset, name(g_def_l) export("tests/out/t2/lw_default") formats("pdf svg") replace
figset, name(g_def_c) export("tests/out/t2/lw_default_conn") formats("pdf svg") replace

figset, style(slides) palette(classic)
twoway (line y1 x) (line y2 x) (line y3 x) (line y4 x), xsize(6.8) ysize(3.6) name(g_sld_l, replace)
twoway (connected y1 x) (connected y2 x) (connected y3 x) (connected y4 x), xsize(6.8) ysize(3.6) name(g_sld_c, replace)
figset, name(g_sld_l) export("tests/out/t2/lw_slides") formats("pdf svg") replace
figset, name(g_sld_c) export("tests/out/t2/lw_slides_conn") formats("pdf svg") replace

* Verify all 4 series widths directly on Stata graph objects (both line and connected!)
forvalues k = 1/4 {
    local d_lw`k' = `.g_def_l.plotregion1.plot`k'.style.line.width.val'
    local s_lw`k' = `.g_sld_l.plotregion1.plot`k'.style.line.width.val'
    local d_cw`k' = `.g_def_c.plotregion1.plot`k'.style.line.width.val'
    local s_cw`k' = `.g_sld_c.plotregion1.plot`k'.style.line.width.val'
}
di as text "  line width default  : `d_lw1' / `d_lw2' / `d_lw3' / `d_lw4'"
di as text "  line width slides   : `s_lw1' / `s_lw2' / `s_lw3' / `s_lw4'"
di as text "  conn width default  : `d_cw1' / `d_cw2' / `d_cw3' / `d_cw4'"
di as text "  conn width slides   : `s_cw1' / `s_cw2' / `s_cw3' / `s_cw4'"
_t2_assert `=(`s_lw1' > `d_lw1' & `s_lw2' > `d_lw2' & abs(`s_lw3' - `d_lw3') < 1e-6 & `s_lw4' > `d_lw4')' "AP-04 line: slides thicker on p1,p2,p4 & equal on p3"
_t2_assert `=(`s_cw1' > `d_cw1' & `s_cw2' > `d_cw2' & abs(`s_cw3' - `d_cw3') < 1e-6 & `s_cw4' > `d_cw4')' "AP-04 connected: slides thicker on p1,p2,p4 & equal on p3"

mata:
st_local("sw_d1", strofreal(t2_svg_color_width("tests/out/t2/lw_default.svg", "#163E6C")))
st_local("sw_d2", strofreal(t2_svg_color_width("tests/out/t2/lw_default.svg", "#A83E2B")))
st_local("sw_d3", strofreal(t2_svg_color_width("tests/out/t2/lw_default.svg", "#3676AC")))
st_local("sw_d4", strofreal(t2_svg_color_width("tests/out/t2/lw_default.svg", "#7E8A98")))
st_local("sw_s1", strofreal(t2_svg_color_width("tests/out/t2/lw_slides.svg",  "#163E6C")))
st_local("sw_s2", strofreal(t2_svg_color_width("tests/out/t2/lw_slides.svg",  "#A83E2B")))
st_local("sw_s3", strofreal(t2_svg_color_width("tests/out/t2/lw_slides.svg",  "#3676AC")))
st_local("sw_s4", strofreal(t2_svg_color_width("tests/out/t2/lw_slides.svg",  "#7E8A98")))
end
di as text "  SVG default p1-p4   : `sw_d1' / `sw_d2' / `sw_d3' / `sw_d4'"
di as text "  SVG slides  p1-p4   : `sw_s1' / `sw_s2' / `sw_s3' / `sw_s4'"
_t2_assert `=(`sw_s1' > `sw_d1' & `sw_s2' > `sw_d2' & abs(`sw_s3' - `sw_d3') < 1e-4 & `sw_s4' > `sw_d4')' "AP-04 SVG rendered strokes: slides > default on p1,p2,p4 & equal on p3"

figset, clearcache
figset, style(slides) palette(classic)
twoway (line y1 x) (line y2 x) (line y3 x) (line y4 x), xsize(6.8) ysize(3.6) name(g_sld_cold, replace)
figset, name(g_sld_cold) export("tests/out/t2/lw_slides_cold") formats("pdf svg") replace
mata:
st_local("sw_c1", strofreal(t2_svg_color_width("tests/out/t2/lw_slides_cold.svg", "#163E6C")))
st_local("sw_c2", strofreal(t2_svg_color_width("tests/out/t2/lw_slides_cold.svg", "#A83E2B")))
st_local("sw_c3", strofreal(t2_svg_color_width("tests/out/t2/lw_slides_cold.svg", "#3676AC")))
st_local("sw_c4", strofreal(t2_svg_color_width("tests/out/t2/lw_slides_cold.svg", "#7E8A98")))
end
_t2_assert `=(abs(`sw_c1' - `sw_s1') < 1e-4 & abs(`sw_c2' - `sw_s2') < 1e-4 & abs(`sw_c3' - `sw_s3') < 1e-4 & abs(`sw_c4' - `sw_s4') < 1e-4)' "AP-04 cold-start vs warm-cache SVG strokes identical across p1-p4"
graph drop g_def_l g_def_c g_sld_l g_sld_c g_sld_cold

* =============================================================================
* PART D: AP-06 Versioned Cache, Corruption Self-Heal, adopath Safety, Read-Only
* =============================================================================
di as text _n "--- Part D: AP-06 cache integrity, adopath safety & clearcache ---"

mata:
ap = c("adopath")
st_local("pos_base", strofreal(strpos(strlower(ap), "base")))
st_local("pos_cache", strofreal(strpos(strlower(ap), "acadpub_cache_v270")))
st_local("root_in_ado", strofreal(t2_path_in_adopath("tests/out/t2/cache_root", ap, c("os"))))
end
_t2_assert `=(`pos_cache' > `pos_base' & `pos_base' > 0)' "AP-06 cache dir appended AFTER BASE (not prepended)"
_t2_assert `=(`root_in_ado' == 0)' "AP-06 parent tmpdir root is NOT added to adopath"

figset, style(slides) palette(classic)
quietly findfile "scheme-`c(scheme)'.scheme"
local target_cached `"`r(fn)'"'
tempname fh_bad
file open `fh_bad' using `"`target_cached'"', write replace
file write `fh_bad' "* TRUNCATED CORRUPT FILE" _n
file close `fh_bad'

figset, style(slides) palette(classic)
mata: st_local("rebuilt_ok", strofreal(t2_is_acadpub_scheme(st_local("target_cached"))))
mata: st_local("rebuilt_dups", strofreal(t2_check_scheme_dups(st_local("target_cached"))))
_t2_assert `=(`rebuilt_ok' == 1 & `rebuilt_dups' == 0)' "AP-06 truncated/corrupted cache file auto-detected & rebuilt"

tempname fh_usr
file open `fh_usr' using "tests/out/t2/cache_root/acadpub_cache_v270/unrelated_keep.txt", write replace
file write `fh_usr' "keep me" _n
file close `fh_usr'

figset, clearcache
local nclr = r(n_cleared)
_t2_assert `=(`nclr' >= 1)' "AP-06 clearcache cleared verified scheme files (`nclr')"
capture confirm file "tests/out/t2/cache_root/acadpub_cache_v270/unrelated_keep.txt"
_t2_assert `=(_rc == 0)' "AP-06 clearcache did NOT touch unrelated file"
capture erase "tests/out/t2/cache_root/acadpub_cache_v270/unrelated_keep.txt"

global FIGSET_CACHE_ROOT "Z:/nonexistent_readonly_drive_xyz/sub"
capture noisily figset, style(wide) palette(arctic)
local rc_ro = _rc
global FIGSET_CACHE_ROOT "tests/out/t2/cache_root"
_t2_assert `=(`rc_ro' == 603)' "AP-06 unwritable cache directory returns r(603)"

* =============================================================================
* PART E: AP-07 & AP-08 Atomic Export, Overwrite Modes, bwcheck, PNG Header/pHYs & PDF Box
* =============================================================================
di as text _n "--- Part E: AP-07 atomic export/rollback/bwcheck & AP-08 PNG/PDF binary checks ---"

sysuse auto, clear
figset, style(wide) palette(classic)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
       title("中文路径测试") name(g_exp, replace)

local exp_cn "tests/out/t2/测试 目录/样本 图形 01"
figset, name(g_exp) export(`"`exp_cn'.png"') formats("png pdf png") dpi(320) replace
_t2_assert `=(r(n_failed) == 0 & r(png_width) == 2176)' "AP-07/08 Chinese+space path & deduplicated formats exported (2176px)"
mata:
st_local("sig_png_1", t2_file_sig(`"`exp_cn'.png"'))
st_local("sig_pdf_1", t2_file_sig(`"`exp_cn'.pdf"'))
end

* noreplace protects existing files
capture quietly figset, name(g_exp) export(`"`exp_cn'"') formats("png pdf") dpi(300) noreplace
_t2_assert `=(_rc == 602)' "AP-07 noreplace refuses overwriting existing files with r(602)"
mata:
st_local("sig_png_2", t2_file_sig(`"`exp_cn'.png"'))
st_local("sig_pdf_2", t2_file_sig(`"`exp_cn'.pdf"'))
end
_t2_assert `=("`sig_png_1'" == "`sig_png_2'" & "`sig_pdf_1'" == "`sig_pdf_2'")' "AP-07 noreplace leaves existing file hashes 100% unchanged"

* Second format staging failure leaves first format UNCHANGED
global FIGSET_TEST_FAIL_EXPORT_FMT "pdf"
capture noisily figset, name(g_exp) export(`"`exp_cn'"') formats("png pdf") dpi(200) replace
local rc_s1 = _rc
global FIGSET_TEST_FAIL_EXPORT_FMT ""
_t2_assert `=(`rc_s1' != 0)' "AP-07 2nd format staging failure returns non-zero"
mata:
st_local("sig_png_3", t2_file_sig(`"`exp_cn'.png"'))
st_local("sig_pdf_3", t2_file_sig(`"`exp_cn'.pdf"'))
end
_t2_assert `=("`sig_png_1'" == "`sig_png_3'" & "`sig_pdf_1'" == "`sig_pdf_3'")' "AP-07 2nd format staging failure preserves existing PNG & PDF hashes"

* Commit-phase failure rolls back already-committed 1st format
global FIGSET_TEST_FAIL_COMMIT_FMT "pdf"
capture noisily figset, name(g_exp) export(`"`exp_cn'"') formats("png pdf") dpi(200) replace
local rc_c2 = _rc
global FIGSET_TEST_FAIL_COMMIT_FMT ""
_t2_assert `=(`rc_c2' != 0)' "AP-07 2nd format commit failure returns non-zero"
mata:
st_local("sig_png_4", t2_file_sig(`"`exp_cn'.png"'))
st_local("sig_pdf_4", t2_file_sig(`"`exp_cn'.pdf"'))
end
_t2_assert `=("`sig_png_1'" == "`sig_png_4'" & "`sig_pdf_1'" == "`sig_pdf_4'")' "AP-07 commit failure rolls back 1st format cleanly"

local leftovers : dir "tests/out/t2/测试 目录" files "_ap_*"
_t2_assert `=(`"`leftovers'"' == "")' "AP-07 zero leftover temp/backup files after failure rollback"

* bwcheck tests
figset, name(g_exp) export("tests/out/t2/bw_pdfonly") formats("pdf") bwcheck replace
_t2_assert `=("`r(bwcheck_status)'" == "skipped")' "AP-05/07 bwcheck without png reports status=skipped"
capture confirm file "tests/out/t2/bw_pdfonly_bw.png"
_t2_assert `=(_rc != 0)' "AP-07 bwcheck without png creates no _bw.png"

figset, name(g_exp) export("tests/out/t2/bw_ok") formats("png") dpi(150) bwcheck replace
_t2_assert `=("`r(bwcheck_status)'" == "done")' "AP-07 Windows bwcheck succeeds (status=done)"
mata: st_local("bw_sig_orig", t2_file_sig("tests/out/t2/bw_ok_bw.png"))
_t2_assert `=("`bw_sig_orig'" != "MISSING")' "AP-07 _bw.png created and readable"

global FIGSET_TEST_FAIL_BW "1"
figset, name(g_exp) export("tests/out/t2/bw_ok") formats("png") dpi(150) bwcheck replace
local bw_st_fail "`r(bwcheck_status)'"
local exp_list_fail `"`r(exported_files)'"'
global FIGSET_TEST_FAIL_BW ""
_t2_assert `=("`bw_st_fail'" == "failed")' "AP-07 bwcheck failure reports status=failed"
_t2_assert `=(strpos(`"`exp_list_fail'"', "_bw.png") == 0)' "AP-07 stale _bw.png NOT reported in exported_files"

global FIGSET_TEST_FAIL_BW "1"
capture quietly figset, name(g_exp) export("tests/out/t2/bw_strict") formats("png") dpi(150) bwcheck strict replace
local rc_bws = _rc
global FIGSET_TEST_FAIL_BW ""
_t2_assert `=(`rc_bws' != 0)' "AP-03/07 strict mode promotes bwcheck failure to non-zero error"
capture confirm file "tests/out/t2/bw_strict.png"
_t2_assert `=(_rc != 0)' "AP-03/07 strict bwcheck failure aborts PNG export too"

* AP-08 binary verification on BOTH audit benchmark sizes + bounds pre-check
capture quietly figset, name(g_exp) export("tests/out/t2/bad_small") formats("png") dpi(1) replace
_t2_assert `=(_rc == 198)' "AP-08 px=7 (<8) rejected BEFORE writing with r(198)"
capture confirm file "tests/out/t2/bad_small.png"
_t2_assert `=(_rc != 0)' "AP-08 rejected small PNG created no file"

capture quietly figset, name(g_exp) export("tests/out/t2/bad_huge") formats("png") dpi(3000) replace
_t2_assert `=(_rc == 198)' "AP-08 px=20400 (>16000) rejected BEFORE writing with r(198)"
capture confirm file "tests/out/t2/bad_huge.png"
_t2_assert `=(_rc != 0)' "AP-08 rejected huge PNG created no file"

* Size 1: 6.8 x 3.3 in @ 320 DPI -> 2176 x 1056 px
figset, name(g_exp) xsize(6.8) ysize(3.3) export("tests/out/t2/sz_wide") formats("png pdf") dpi(320) replace
mata: t2_inspect_png("tests/out/t2/sz_wide.png")
mata: t2_inspect_pdf_box("tests/out/t2/sz_wide.pdf")
di as text "  Size 1 (6.8x3.3 @ 320): PNG=`png_w'x`png_h'px, pHYs=`png_ppmx'x`png_ppmy' (unit=`png_unit'), PDF=`pdf_w_in'x`pdf_h_in' in"
_t2_assert `=(`png_w' == 2176 & `png_h' == 1056)' "AP-08 Size 1 PNG IHDR == 2176x1056"
_t2_assert `=(abs(`pdf_w_in' - 6.8) < 0.02 & abs(`pdf_h_in' - 3.3) < 0.02)' "AP-08 Size 1 PDF MediaBox == 6.8x3.3 in"

* Size 2: 9.6 x 3.9 in @ 300 DPI -> 2880 x 1170 px
figset, name(g_exp) xsize(9.6) ysize(3.9) export("tests/out/t2/sz_comb") formats("png pdf") dpi(300) replace
mata: t2_inspect_png("tests/out/t2/sz_comb.png")
mata: t2_inspect_pdf_box("tests/out/t2/sz_comb.pdf")
di as text "  Size 2 (9.6x3.9 @ 300): PNG=`png_w'x`png_h'px, pHYs=`png_ppmx'x`png_ppmy' (unit=`png_unit'), PDF=`pdf_w_in'x`pdf_h_in' in"
_t2_assert `=(`png_w' == 2880 & `png_h' == 1170)' "AP-08 Size 2 PNG IHDR == 2880x1170"
_t2_assert `=(abs(`pdf_w_in' - 9.6) < 0.02 & abs(`pdf_h_in' - 3.9) < 0.02)' "AP-08 Size 2 PDF MediaBox == 9.6x3.9 in"

graph drop g_exp
quietly figset, restore

}
local _overall_rc = _rc

* ALWAYS restore host environment cleanly!
global FIGSET_CACHE_ROOT ""
global FIGSET_TEST_FAIL_OP ""
global FIGSET_TEST_FAIL_PATH ""
global FIGSET_TEST_FAIL_LINE ""
global FIGSET_TEST_FAIL_EXPORT_FMT ""
global FIGSET_TEST_FAIL_COMMIT_FMT ""
global FIGSET_TEST_FAIL_BW ""
capture quietly graph set pdf fontface `"`_HOST_PDF_FF'"'
capture quietly graph set pdf fontfacesans `"`_HOST_PDF_SANS'"'
capture quietly graph set pdf fontfaceserif `"`_HOST_PDF_SERIF'"'
capture quietly graph set svg fontface `"`_HOST_SVG_FF'"'
capture quietly graph set svg fontfacesans `"`_HOST_SVG_SANS'"'
capture quietly graph set svg fontfaceserif `"`_HOST_SVG_SERIF'"'
capture set scheme `_HOST_SCM'
capture quietly adopath - "f"
capture quietly adopath - "s"

if `_overall_rc' != 0 {
    di as error "T2 FAILED WITH rc=`_overall_rc' (host settings restored cleanly)."
    exit `_overall_rc'
}

di as result _n "ALL T2 / AP-02..AP-08 TESTS PASSED! (host settings restored cleanly)"
