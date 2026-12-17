* =============================================================================
* test_svg_eps_edges.do — Isolated SVG & EPS Edge-Case Verification Suite
* Verifies real Windows Stata 18.0 SVG XML and EPS PostScript outputs:
*   (A) SVG: mixed CJK/EN fonts ('SimSun'/'Times New Roman'/italic), UTF-8 CJK,
*       en-dash/em-dash/Greek, fontscope(labels), panelstrip (#F4F6F9),
*       segmented dashed lines, and true fill-opacity on preset(contrast)
*       overlaid twoway area (solid outlines) & grouped graph box
*   (B) EPS: exact %%HiResBoundingBox physical inches, pure-ASCII English
*       Times/Helvetica preservation, plus empirical boundary locks proving
*       Stata's PostScript EPS engine strips % opacity to opaque RGB and
*       substitutes '?' for CJK/non-WinAnsi glyphs (guiding users to PDF/SVG)
*   (C) Atomic export, CJK+space paths, noreplace (rc=602), rollback on commit
*       failure, bwcheck skip without PNG, and read-only figset check honesty
*   (D) Session & device-font hygiene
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
    di as error "test_svg_eps error: run from repository root containing f/figset.ado"
    exit 601
}

adopath ++ "f"
adopath ++ "s"
discard

local outdir "tests/out/svg_eps"
capture mkdir "tests/out"
capture mkdir "`outdir'"
local cjkdir "`outdir'/中文 目录"
capture mkdir "`cjkdir'"

foreach f in ///
    "`outdir'/se_mix.svg" "`outdir'/se_mix.eps" ///
    "`outdir'/se_area.svg" "`outdir'/se_area.eps" ///
    "`outdir'/se_box.svg" ///
    "`outdir'/se_en.eps" ///
    "`cjkdir'/fig svg eps.svg" "`cjkdir'/fig svg eps.eps" ///
    "`outdir'/se_rb.svg" "`outdir'/se_rb.eps" "`outdir'/se_rb_bw.png" {
    capture erase `"`f'"'
}

global SE_PASS = 0
global SE_FAIL = 0

capture program drop _se_assert
program define _se_assert
    args cond msg
    if (`cond') {
        global SE_PASS = $SE_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global SE_FAIL = $SE_FAIL + 1
        di as error  "  [FAIL] `msg'"
    }
end

mata:
string scalar _se_readall(string scalar fn)
{
    real scalar fh
    string scalar s, line
    fh = _fopen(fn, "r")
    if (fh < 0) return("")
    s = ""
    while ((line = fget(fh)) != J(0, 0, "")) {
        s = s + line + char(10)
    }
    fclose(fh)
    return(s)
}

real scalar _se_count_substr(string scalar hay, string scalar needle)
{
    real scalar cnt, pos, nlen
    string scalar rem
    nlen = strlen(needle)
    if (nlen == 0) return(0)
    cnt = 0
    rem = hay
    while ((pos = strpos(rem, needle)) > 0) {
        cnt++
        rem = substr(rem, pos + nlen, .)
    }
    return(cnt)
}
end

* Clean baseline session state + device-font snapshot
macro drop FIGSET_*
capture set scheme stcolor
if _rc != 0 set scheme s2color
local orig_scm "`c(scheme)'"
quietly graph set pdf
local orig_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local orig_svg_ff `"`r(fontface)'"'

di as text "{hline 74}"
di as result "SVG & EPS Edge-Case Verification Suite (Stata `c(stata_version)' | `c(os)')"
di as text "{hline 74}"

* =============================================================================
* Part A: SVG XML Export Verification
* =============================================================================
di as text _n "--- Part A: SVG Export & XML Readback ---"

sysuse auto, clear
figset set, style(wide) palette(classic) font(simsun_times) mathitalic
twoway ///
    (scatter price mpg if !foreign) ///
    (scatter price mpg if foreign) ///
    (lfit price mpg if !foreign, pstyle(p1line)) ///
    (lfit price mpg if foreign, pstyle(p2line)), ///
    title("(a) 价格与里程关系（2010–2023，样本 N=74）" "基准估计——含变量 x 与 τ") ///
    xtitle("燃油效率 x (mpg)") ytitle("价格 y (USD)") ///
    xlabel(15 "低档位" 25 "中档位" 35 "高档位") ///
    legend(order(1 "国产车" 2 "进口车" 3 "国产拟合" 4 "进口拟合")) ///
    name(g_se_mix, replace) nodraw
figset polish g_se_mix, fontscope(labels) panelstrip
figset export g_se_mix using "`outdir'/se_mix", formats(svg eps) replace

mata:
s = _se_readall("`outdir'/se_mix.svg")
st_local("a1_root",    strofreal(strpos(s, "<svg") > 0 & strpos(s, "</svg>") > 0 & strlen(s) > 2000))
st_local("a1_fonts",   strofreal(strpos(s, "SimSun") > 0 & strpos(s, "Times New Roman") > 0 & strpos(s, "italic") > 0))
st_local("a1_utf8",    strofreal(strpos(s, "国产车") > 0 & strpos(s, "低档位") > 0 & strpos(s, "2010" + uchar(8211) + "2023") > 0 & strpos(s, uchar(8212) + uchar(8212)) > 0 & strpos(s, uchar(964)) > 0))
st_local("a1_strip",   strofreal(strpos(s, "#F4F6F9") > 0))
st_local("a1_dashseg", strofreal(_se_count_substr(s, "stroke:#A83E2B;stroke-width:")))
end

_se_assert `=(`a1_root' == 1)' "A1a: SVG exports valid XML document (<svg>...</svg>)"
_se_assert `=(`a1_fonts' == 1)' "A1b: SVG writes explicit SimSun, Times New Roman, and italic styles"
_se_assert `=(`a1_utf8' == 1)' "A1c: SVG preserves UTF-8 CJK titles/labels, en-dash, em-dash, and Greek tau"
_se_assert `=(`a1_strip' == 1)' "A1d: SVG preserves panelstrip cool-gray header fill (#F4F6F9)"
_se_assert `=(`a1_dashseg' >= 5)' "A1e: SVG renders dashed p2line as distinct vector segments (`a1_dashseg' segments)"

* A2. preset(contrast) overlaid density area -> true fill-opacity & solid outlines
clear
set obs 320
gen grp = 1 + mod(_n - 1, 2)
gen reg = 1 + mod(floor((_n - 1) / 2), 3)
gen val = cond(grp == 1, rnormal(50, 8), rnormal(62, 9))
kdensity val if grp == 1, gen(x1 d1) n(80) nograph
kdensity val if grp == 2, gen(x2 d2) n(80) nograph

figset set, preset(contrast) palette(classic)
twoway (area d1 x1, sort) (area d2 x2, sort), ///
    title("Contrast Area Vector Proof") ///
    legend(order(1 "Group 1" 2 "Group 2")) name(g_se_area, replace) nodraw
figset export g_se_area using "`outdir'/se_area", formats(svg eps) replace

mata:
sa = _se_readall("`outdir'/se_area.svg")
st_local("a2_fill",  strofreal(strpos(sa, "fill:#94C6EE;fill-opacity:0.30") > 0 & strpos(sa, "fill:#AE4030;fill-opacity:0.46") > 0))
st_local("a2_line",  strofreal(strpos(sa, "stroke:#3C76B0") > 0 & strpos(sa, "stroke:#7E261A") > 0))
st_local("a2_solid", strofreal(strpos(sa, "stroke-dasharray") == 0))
end
_se_assert `=(`a2_fill' == 1 & `a2_line' == 1 & `a2_solid' == 1)' ///
    "A2: SVG preserves exact fill-opacity (0.30/0.46), contrast hex colors, and solid area outlines"

* A3. preset(contrast) grouped graph box -> exact contrast box fills & opacities in SVG
graph box val, over(grp) over(reg) asyvars title("Contrast Box Vector Proof") name(g_se_box, replace) nodraw
figset export g_se_box using "`outdir'/se_box", formats(svg) replace
mata:
sb = _se_readall("`outdir'/se_box.svg")
st_local("a3_box", strofreal(strpos(sb, "fill:#96C6EE;fill-opacity:0.68") > 0 & strpos(sb, "fill:#A6382A;fill-opacity:0.82") > 0))
end
_se_assert `=(`a3_box' == 1)' "A3: SVG preserves exact fillstyle(contrast) boxplot colors & opacities (0.68/0.82)"

* =============================================================================
* Part B: EPS PostScript Verification & Empirical Limitation Locks
* =============================================================================
di as text _n "--- Part B: EPS Export & PostScript Boundaries ---"

* B1. Pure ASCII English wide chart (6.80 x 3.30 in -> 489.6 x 237.6 pt)
sysuse auto, clear
figset set, style(wide) palette(classic) markstyle(clean) font(arial_times) mathitalic
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign) ///
       (lfit price mpg if !foreign, pstyle(p1line)) (lfit price mpg if foreign, pstyle(p2line)), ///
    title("(a) Price vs. Mileage (N=74)") ///
    xtitle("Fuel efficiency x (mpg)") ytitle("Price y (USD)") ///
    legend(order(1 "Domestic" 2 "Foreign" 3 "Domestic fit" 4 "Foreign fit")) ///
    name(g_se_en, replace) nodraw
figset polish g_se_en
figset export g_se_en using "`outdir'/se_en", formats(eps) replace

mata:
se = _se_readall("`outdir'/se_en.eps")
st_local("b1_ps",    strofreal(strpos(se, "%!PS-Adobe-") == 1 & strpos(se, "%%EOF") > 0))
st_local("b1_bbox",  strofreal(strpos(se, "%%HiResBoundingBox: 0.000 0.000 489.600 237.600") > 0))
st_local("b1_fonts", strofreal(strpos(se, "Times-Italic") > 0 & strpos(se, "Times-Bold") > 0))
st_local("b1_text",  strofreal(strpos(se, "(Domestic)") > 0 & strpos(se, "(Foreign)") > 0 & strpos(se, "(?)") == 0))
end
_se_assert `=(`b1_ps' == 1 & `b1_bbox' == 1)' "B1a: pure-ASCII EPS has valid PS header/EOF & exact HiResBoundingBox (489.6x237.6 pt)"
_se_assert `=(`b1_fonts' == 1 & `b1_text' == 1)' "B1b: pure-ASCII EPS preserves Times-Bold/Times-Italic & exact ASCII labels (zero '?')"

* B2. Empirical boundary lock: Stata EPS strips % opacity to raw opaque RGB (no alpha in PostScript)
mata:
sae = _se_readall("`outdir'/se_area.eps")
st_local("b2_bbox", strofreal(strpos(sae, "%%HiResBoundingBox: 0.000 0.000 399.600 259.200") > 0))
st_local("b2_opac", strofreal(strpos(sae, "/Ssrgb {0.580 0.776 0.933} def") > 0 & strpos(sae, "/Ssrgb {0.682 0.251 0.188} def") > 0))
end
_se_assert `=(`b2_bbox' == 1 & `b2_opac' == 1)' ///
    "B2: empirical EPS lock confirmed (exact 5.55x3.60 in BBox; PostScript strips %30/%46 opacity to opaque RGB)"

* B3. Empirical boundary lock: Stata EPS replaces CJK/non-WinAnsi glyphs with '?'
mata:
sme = _se_readall("`outdir'/se_mix.eps")
st_local("b3_ok", strofreal(strpos(sme, "%!PS-Adobe-") == 1 & strpos(sme, "SimSun") == 0 & strpos(sme, "(?)") > 0))
end
_se_assert `=(`b3_ok' == 1)' ///
    "B3: empirical EPS CJK boundary confirmed (container valid; Stata EPS drops SimSun & writes '?')"

* =============================================================================
* Part C: Atomic Export, CJK/Space Path, noreplace, Rollback & figset check
* =============================================================================
di as text _n "--- Part C: Atomic Export, Rollback & Check Honesty ---"

* C1. Chinese + space path export for both SVG and EPS
figset export g_se_en using "`cjkdir'/fig svg eps", formats(svg eps) replace
mata:
c1_s = _se_readall("`cjkdir'/fig svg eps.svg")
c1_e = _se_readall("`cjkdir'/fig svg eps.eps")
st_local("c1_ok", strofreal(strpos(c1_s, "<svg") > 0 & strpos(c1_e, "%!PS-Adobe-") == 1))
st_local("c1_slen", strofreal(strlen(c1_s)))
st_local("c1_elen", strofreal(strlen(c1_e)))
end
_se_assert `=(`c1_ok' == 1)' "C1: SVG & EPS export cleanly to Chinese + space path"

* C2. noreplace refuses overwrite (rc=602) & preserves exact file lengths
capture noisily figset export g_se_en using "`cjkdir'/fig svg eps", formats(svg eps) noreplace
local rc_nr = _rc
mata:
st_local("c2_slen", strofreal(strlen(_se_readall("`cjkdir'/fig svg eps.svg"))))
st_local("c2_elen", strofreal(strlen(_se_readall("`cjkdir'/fig svg eps.eps"))))
end
_se_assert `=(`rc_nr' == 602 & `c2_slen' == `c1_slen' & `c2_elen' == `c1_elen')' ///
    "C2: noreplace blocks overwriting SVG/EPS (rc=`rc_nr') and leaves targets untouched"

* C3. Commit failure on 2nd format (eps) rolls back 1st format (svg) with zero temp residue
global FIGSET_TEST_FAIL_COMMIT_FMT "eps"
capture noisily figset export g_se_en using "`outdir'/se_rb", formats(svg eps) replace
local rc_rb = _rc
global FIGSET_TEST_FAIL_COMMIT_FMT ""
capture confirm file "`outdir'/se_rb.svg"
local has_rb_svg = (_rc == 0)
capture confirm file "`outdir'/se_rb.eps"
local has_rb_eps = (_rc == 0)
local tmp_left : dir "`outdir'" files "_ap_*"
local n_tmp : word count `tmp_left'
_se_assert `=(`rc_rb' != 0 & `has_rb_svg' == 0 & `has_rb_eps' == 0 & `n_tmp' == 0)' ///
    "C3: EPS commit failure rolls back SVG cleanly with zero temp files (rc=`rc_rb')"

* C4. bwcheck with formats(svg eps) (no PNG) reports skipped & writes no _bw.png
figset export g_se_en using "`outdir'/se_rb", formats(svg eps) bwcheck replace
local bw_st "`r(bwcheck_status)'"
capture confirm file "`outdir'/se_rb_bw.png"
local has_bw = (_rc == 0)
_se_assert `=("`bw_st'" == "skipped" & `has_bw' == 0)' ///
    "C4: bwcheck with SVG/EPS only reports status=skipped and creates no _bw.png"

* C5. figset check on SVG/EPS-only stem honestly returns status=unchecked (never fake ok!)
figset check g_se_en using "`outdir'/se_rb", printwidth(160) minfontsize(7)
local chk_st "`r(status)'"
local chk_un "`r(unchecked_items)'"
local chk_nu = r(n_unchecked)
_se_assert `=("`chk_st'" == "unchecked" & `chk_nu' == 4 & strpos("`chk_un'", "png_metadata") > 0 & strpos("`chk_un'", "pdf_metadata") > 0 & strpos("`chk_un'", "gph_editable") > 0)' ///
    "C5: figset check on SVG/EPS-only stem reports honest status=unchecked (`chk_nu' items: `chk_un')"

* =============================================================================
* Part D: Session & Device-Font Hygiene
* =============================================================================
di as text _n "--- Part D: Hygiene ---"
figset restore
graph drop _all
quietly graph set pdf
local end_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local end_svg_ff `"`r(fontface)'"'
_se_assert `=("`c(scheme)'" == "`orig_scm'" & `"`end_pdf_ff'"' == `"`orig_pdf_ff'"' & `"`end_svg_ff'"' == `"`orig_svg_ff'"')' ///
    "D1: host scheme and PDF/SVG device fonts 100% preserved"

di as text _n "{hline 74}"
di as result "SVG & EPS SUITE SUMMARY: PASS = $SE_PASS | FAIL = $SE_FAIL"
di as text "{hline 74}"

local nf = $SE_FAIL
global SE_PASS ""
global SE_FAIL ""
if `nf' > 0 {
    di as error "test_svg_eps_edges FAILED (`nf' failure(s))."
    exit 9
}
di as result "ALL SVG & EPS EDGE-CASE TESTS PASSED!"
