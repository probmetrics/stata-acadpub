*! render_showcase_boards.do
* Self-contained 3-Part Showcase Gallery generator for acadpub (v2.3.0+)
* - Parts 1-2 (Panels 1-12): public stata-schemepack benchmark data (with Mata offline fallback)
* - Part 3 (Panels 13-20): 100% pure-Stata + Mata deterministic simulation (zero private files)
*
* Optional arguments: do render_showcase_boards.do [parts] [palettes] [outdir]
*   parts:    "all" (default) | "p3" | "p12"
*   palettes: "all" (default) | e.g. "classic" or "classic cblind"
*   outdir:   output directory path (default "showcase_out")

args req_parts req_pals outdir
if "`req_parts'" == "" local req_parts "all"
if "`req_pals'"  == "" local req_pals  "all"
if "`outdir'"    == "" local outdir    "showcase_out"
local outdir : subinstr local outdir "\" "/", all
if substr("`outdir'", -1, 1) == "/" local outdir = substr("`outdir'", 1, strlen("`outdir'") - 1)
capture mkdir "`outdir'"

clear
graph drop _all
discard
capture mata: mata drop _figset_apply_mathit() _figset_wrap_run() _figset_split_mixed() _figset_is_alpha_or_greek() _figset_is_en_char() _figset_split_asc_wide() _figset_strip_smcl() _figset_write_bw_ps1() _figset_is_ascii_digit()
capture mata: mata drop _sb_sim_schemepack() _sb_sim_p13() _sb_sim_p14() _sb_sim_p15() _sb_sim_p16() _sb_sim_p17() _sb_sim_p18() _sb_sim_p19() _sb_sim_p20()
set more off

local tmp "`c(tmpdir)'"
local tmp : subinstr local tmp "\" "/", all
if substr("`tmp'", -1, 1) == "/" local tmp = substr("`tmp'", 1, strlen("`tmp'") - 1)
local ddir "`tmp'/acadpub_cache"

capture confirm file "`tmp'/vat_proto/ado/f/figset.ado"
if _rc == 0 {
    adopath ++ "`tmp'/vat_proto/ado"
}

* -----------------------------------------------------------------------------
* Compiled Mata simulation helpers (zero private data, single-pass vectorized)
* -----------------------------------------------------------------------------
mata:
void _sb_sim_schemepack()
{
    real colvector grp, dt, v1, v2, v3, v4, v5, v6, v7, v8, v9
    real colvector d1x, d1d, d2x, d2d, d3x, d3d
    real scalar n, i

    n = 1080
    rseed(20261215)
    grp = ceil(range(1, n, 1) :/ 90)
    dt  = J(n, 1, 22281) :+ mod(range(0, n - 1, 1), 90)
    v1  = 60 :+ 35 :* grp :+ runiform(n, 1, 0, 260)
    v2  = 180 :+ 45 :* mod(grp, 5) :+ 0.35 :* v1 :+ rnormal(n, 1, 0, 80)
    v3  = 120 :+ 0.85 :* v2 :+ rnormal(n, 1, 0, 55)
    v4  = rowmax((J(n, 1, 30), rnormal(n, 1, 360, 145)))
    v5  = abs(rnormal(n, 1, 245, 70))
    v6  = abs(rnormal(n, 1, 990, 240))
    v7  = abs(rnormal(n, 1, 878, 220))
    v8  = abs(rnormal(n, 1, 1088, 120))
    v9  = 52 :+ 0.035 :* range(1, n, 1) :+ runiform(n, 1, -1, 1)

    d1x = J(n, 1, .); d1d = J(n, 1, .)
    d2x = J(n, 1, .); d2d = J(n, 1, .)
    d3x = J(n, 1, .); d3d = J(n, 1, .)
    for (i = 1; i <= 400; i++) {
        d1x[i] = (i - 1) * 7.5
        d1d[i] = 0.00085 * exp(-0.5 * ((d1x[i] - 450) / 420)^2)
        d2x[i] = 1200 + (i - 1) * 12
        d2d[i] = 0.00060 * exp(-0.5 * ((d2x[i] - 2100) / 620)^2)
        d3x[i] = 2850 + (i - 1) * 12
        d3d[i] = 0.00095 * exp(-0.5 * ((d3x[i] - 3300) / 460)^2)
    }

    stata("clear")
    st_addobs(n)
    (void) st_addvar("int", ("group", "date"))
    (void) st_addvar("double", ("var1","var2","var3","var4","var5","var6","var7","var8","var9","den1x","den1d","gen2x","gen2d","gen3x","gen3d"))
    st_store(., ("group", "date", "var1","var2","var3","var4","var5","var6","var7","var8","var9","den1x","den1d","gen2x","gen2d","gen3x","gen3d"), (grp, dt, v1, v2, v3, v4, v5, v6, v7, v8, v9, d1x, d1d, d2x, d2d, d3x, d3d))
    stata("format date %tdDD-Mon-YY")
}

void _sb_sim_p13()
{
    real colvector u, cf, exc, notch, cnt
    real scalar n, i

    n = 121
    rseed(20261215)
    u   = range(40, 160, 1)
    cf  = 122 :- 0.36 :* (u :- 40) :+ 0.00055 :* ((u :- 40) :^ 2)
    exc = J(n, 1, 0)
    notch = J(n, 1, 0)
    for (i = 1; i <= n; i++) {
        if (u[i] == 100) exc[i] = 27
        else if (u[i] == 99) exc[i] = 18
        else if (u[i] == 98) exc[i] = 10
        else if (u[i] == 97) exc[i] = 4
        if (u[i] > 100 & u[i] <= 114) notch[i] = -22 * exp(-0.18 * (u[i] - 101))
    }
    cnt = rowmax((J(n, 1, 62), round(cf :+ exc :+ notch :+ rnormal(n, 1, 0, 6.8))))

    stata("clear")
    st_addobs(n)
    (void) st_addvar("int", "u")
    (void) st_addvar("double", ("cf", "counts"))
    st_store(., ("u", "cf", "counts"), (u, cf, cnt))
}

void _sb_sim_p14()
{
    real colvector g1, g2, x1, x2, mids, d1, d2
    real scalar i, b, n1, n2, m1, m2

    rseed(20261216)
    g1 = rgamma(5000, 1, 3.2, 4.7)
    g2 = rgamma(5000, 1, 2.4, 10.2)
    x1 = sort(select(g1, g1 :< 60), 1)
    x2 = sort(select(g2, g2 :< 60), 1)
    n1 = rows(x1)
    n2 = rows(x2)
    m1 = 0.5 * (x1[floor((n1 + 1) / 2)] + x1[ceil((n1 + 1) / 2)])
    m2 = 0.5 * (x2[floor((n2 + 1) / 2)] + x2[ceil((n2 + 1) / 2)])

    mids = range(1, 59, 2)
    d1 = J(30, 1, 0)
    d2 = J(30, 1, 0)
    for (i = 1; i <= 5000; i++) {
        b = floor(g1[i] / 2) + 1
        if (b >= 1 & b <= 30) d1[b] = d1[b] + 1
        b = floor(g2[i] / 2) + 1
        if (b >= 1 & b <= 30) d2[b] = d2[b] + 1
    }
    d1 = 100 :* d1 :/ (n1 * 2)
    d2 = 100 :* d2 :/ (n2 * 2)

    stata("clear")
    st_addobs(30)
    (void) st_addvar("double", ("gm_mid", "d_g1", "d_g2"))
    st_store(., ("gm_mid", "d_g1", "d_g2"), (mids, d1, d2))
    st_local("m1", strofreal(m1))
    st_local("m2", strofreal(m2))
    st_local("med1", strofreal(m1, "%4.1f"))
    st_local("med2", strofreal(m2, "%4.1f"))
}

void _sb_sim_p15()
{
    real matrix M
    real colvector lo, hi, b1, b2, b3

    M  = (1, -3.6, 1.30 \ 2, -2.5, 1.80 \ 3, 21.4, 3.10)
    lo = M[., 2] :- 1.96 :* M[., 3]
    hi = M[., 2] :+ 1.96 :* M[., 3]
    b1 = (M[1, 2] \ . \ .)
    b2 = (. \ M[2, 2] \ .)
    b3 = (. \ . \ M[3, 2])

    stata("clear")
    st_addobs(3)
    (void) st_addvar("double", ("idx", "coef", "se", "lo", "hi", "b1", "b2", "b3"))
    st_store(., ("idx", "coef", "se", "lo", "hi", "b1", "b2", "b3"), (M, lo, hi, b1, b2, b3))
}

void _sb_sim_p16()
{
    real matrix M
    real colvector lo, hi, b_pre, b_oth, b_foc

    M  = (1, 0.1, 0.65 \ 2, 11.8, 1.05 \ 3, 10.1, 1.45 \ 4, 17.4, 2.25 \ 5, 7.2, 2.85)
    lo = M[., 2] :- 1.96 :* M[., 3]
    hi = M[., 2] :+ 1.96 :* M[., 3]
    b_pre = (M[1, 2] \ . \ . \ . \ .)
    b_oth = (. \ M[2::4, 2] \ .)
    b_foc = (. \ . \ . \ . \ M[5, 2])

    stata("clear")
    st_addobs(5)
    (void) st_addvar("double", ("idx", "coef", "se", "lo", "hi", "b_pre", "b_oth", "b_foc"))
    st_store(., ("idx", "coef", "se", "lo", "hi", "b_pre", "b_oth", "b_foc"), (M, lo, hi, b_pre, b_oth, b_foc))
}

void _sb_sim_p17()
{
    real colvector t, y1, y2, y3, y4
    real scalar n, i, ti

    n  = 17
    t  = range(-4, 12, 1)
    y1 = J(n, 1, 0); y2 = J(n, 1, 0); y3 = J(n, 1, 0); y4 = J(n, 1, 0)
    for (i = 1; i <= n; i++) {
        ti = t[i]
        y1[i] = (ti < 0 ?  0.03 * ti :  0.08 + 0.140 * ti - 0.008 * ti^2)
        y2[i] = (ti < 0 ? -0.02 * ti : -0.04 + 0.065 * ti)
        y3[i] = (ti < 0 ?  0.04      :  0.05 + 0.095 * ti - 0.006 * ti^2)
        y4[i] = (ti < 0 ? -0.03      : -0.01 + 0.030 * ti)
    }

    stata("clear")
    st_addobs(n)
    (void) st_addvar("int", "t")
    (void) st_addvar("double", ("y1", "y2", "y3", "y4"))
    st_store(., ("t", "y1", "y2", "y3", "y4"), (t, y1, y2, y3, y4))
}

void _sb_sim_p18()
{
    real matrix M
    real colvector lo_tr, hi_tr, lo_pl, hi_pl, idx_tr, idx_pl

    M = (1, 18.2,  3.2,  6.1,  3.9 \ ///
         2, 21.4,  9.1, 23.5, 19.8 \ ///
         3, 20.8, 11.2, 27.2, 21.1 \ ///
         4, 26.6, 14.2, 18.0, 19.5 \ ///
         5, 14.4,  9.4,  6.5, 14.2 \ ///
         6,  4.1,  4.8,  3.6,  7.5 \ ///
         7, -1.1,  0.9, -0.6,  1.3)
    lo_tr  = M[., 2] :- 1.96 :* M[., 3]
    hi_tr  = M[., 2] :+ 1.96 :* M[., 3]
    lo_pl  = M[., 4] :- 1.96 :* M[., 5]
    hi_pl  = M[., 4] :+ 1.96 :* M[., 5]
    idx_tr = M[., 1] :- 0.14
    idx_pl = M[., 1] :+ 0.14

    stata("clear")
    st_addobs(7)
    (void) st_addvar("double", ("idx","coef_tr","se_tr","coef_pl","se_pl","lo_tr","hi_tr","lo_pl","hi_pl","idx_tr","idx_pl"))
    st_store(., ("idx","coef_tr","se_tr","coef_pl","se_pl","lo_tr","hi_tr","lo_pl","hi_pl","idx_tr","idx_pl"), (M, lo_tr, hi_tr, lo_pl, hi_pl, idx_tr, idx_pl))
}

void _sb_sim_p19()
{
    real colvector m, b1, b2, b3, b4

    m  = (0 \ 5 \ 10 \ 14 \ 18 \ 20 \ 22 \ 25 \ 30 \ 35 \ 40 \ 45 \ 50)
    b1 = 440 :* exp(-0.049 :* m)
    b2 = 470 :- 15.2 :* m :+ 0.072 :* (m :^ 2)
    b3 = 435 :- 18.2 :* m :+ 0.092 :* (m :^ 2)
    b4 = 250 :- 13.6 :* m

    stata("clear")
    st_addobs(rows(m))
    (void) st_addvar("int", "o_bar")
    (void) st_addvar("double", ("b1", "b2", "b3", "b4"))
    st_store(., ("o_bar", "b1", "b2", "b3", "b4"), (m, b1, b2, b3, b4))
}

void _sb_sim_p20()
{
    real matrix M
    real colvector lo18, hi18, lo19, hi19

    M = (1, 5.18, 0.51, 7.42, 0.71 \ ///
         2, 4.76, 0.36, 7.54, 0.50 \ ///
         3, 4.45, 0.29, 5.68, 0.37 \ ///
         4, 3.20, 0.25, 4.86, 0.34 \ ///
         5, 3.14, 0.28, 4.58, 0.34 \ ///
         6, 2.52, 0.22, 3.38, 0.26 \ ///
         7, 2.08, 0.19, 2.92, 0.24)
    lo18 = M[., 2] :- 1.96 :* M[., 3]
    hi18 = M[., 2] :+ 1.96 :* M[., 3]
    lo19 = M[., 4] :- 1.96 :* M[., 5]
    hi19 = M[., 4] :+ 1.96 :* M[., 5]

    stata("clear")
    st_addobs(7)
    (void) st_addvar("double", ("idx","pct18","se18","pct19","se19","lo18","hi18","lo19","hi19"))
    st_store(., ("idx","pct18","se18","pct19","se19","lo18","hi18","lo19","hi19"), (M, lo18, hi18, lo19, hi19))
}
end

* -----------------------------------------------------------------------------
* Main per-theme renderer
* -----------------------------------------------------------------------------
capture program drop _render_showcase_theme
program define _render_showcase_theme
    args num pal desc ddir outdir req_parts

    if "`pal'" == "classic" {
        local c1 "22 62 108"
        local c2 "168 62 43"
        local c3 "54 118 172"
        local acc "`c2'"
        local accp "p2"
        local hfill "74 138 192"
        local hrim "48 94 134"
    }
    else if "`pal'" == "cblind" {
        local c1 "0 104 176"
        local c2 "213 94 0"
        local c3 "0 158 115"
        local acc "`c2'"
        local accp "p2"
        local hfill "136 114 178"
        local hrim "90 72 126"
    }
    else if "`pal'" == "forest" {
        local c1 "16 106 62"
        local c2 "174 96 20"
        local c3 "36 92 152"
        local acc "`c2'"
        local accp "p2"
        local hfill "92 142 112"
        local hrim "58 96 74"
    }
    else if "`pal'" == "arctic" {
        local c1 "18 134 168"
        local c2 "66 78 98"
        local c3 "198 42 70"
        local acc "`c3'"
        local accp "p3"
        local hfill "64 162 192"
        local hrim "40 110 134"
    }
    else if "`pal'" == "sienna" {
        local c1 "176 70 20"
        local c2 "132 124 116"
        local c3 "18 92 104"
        local acc "`c3'"
        local accp "p3"
        local hfill "62 134 144"
        local hrim "38 90 98"
    }
    else if "`pal'" == "scarlet" {
        local c1 "204 24 48"
        local c2 "74 124 172"
        local c3 "26 32 42"
        local acc "`c2'"
        local accp "p2"
        local hfill "98 110 126"
        local hrim "62 72 86"
    }
    else if "`pal'" == "burgundy" {
        local c1 "122 42 68"
        local c2 "104 114 126"
        local c3 "114 80 142"
        local acc "`c3'"
        local accp "p3"
        local hfill "182 130 146"
        local hrim "126 84 98"
    }
    else if "`pal'" == "mono" {
        local c1 "17 24 39"
        local c2 "94 104 116"
        local c3 "122 132 144"
        local acc "`c2'"
        local accp "p2"
        local hfill "152 160 170"
        local hrim "100 108 118"
    }

    graph drop _all
    figset, reset
    figset, palette(`pal')

    * =========================================================================
    * PARTS 1 & 2 (Panels 1-12)
    * =========================================================================
    if "`req_parts'" == "all" | "`req_parts'" == "p12" {
        local dta "`ddir'/scheme_test.dta"
        capture confirm file "`dta'"
        if _rc != 0 {
            capture mkdir "`ddir'"
            capture copy "https://github.com/asjadnaqvi/stata-schemepack/raw/main/data/scheme_test.dta" "`dta'", replace
        }
        capture use "`dta'", clear
        if _rc != 0 {
            di as text ">>> Note: scheme_test.dta unavailable; using Mata synthetic fallback."
            mata: _sb_sim_schemepack()
        }

        twoway (scatter var2 date if group==1) (scatter var2 date if group==2) (scatter var2 date if group==3) (scatter var2 date if group==4) ///
               (scatter var2 date if group==5) (scatter var2 date if group==6) (scatter var2 date if group==7) (scatter var2 date if group==8) ///
               (scatter var2 date if group==9) (scatter var2 date if group==10) (scatter var2 date if group==11) (scatter var2 date if group==12), ///
            legend(order(1 "g1" 2 "g2" 3 "g3" 4 "g4" 5 "g5" 6 "g6" 7 "g7" 8 "g8" 9 "g9" 10 "g10" 11 "g11" 12 "g12") cols(4) symxsize(4)) ///
            title("1. Scatter (12 groups, jewel default)") name(p1_1, replace)

        twoway (line var2 date if group==1, sort) (line var2 date if group==2, sort) (line var2 date if group==3, sort) (line var2 date if group==4, sort) ///
               (line var2 date if group==5, sort) (line var2 date if group==6, sort) (line var2 date if group==7, sort) (line var2 date if group==8, sort) ///
               (line var2 date if group==9, sort) (line var2 date if group==10, sort) (line var2 date if group==11, sort) (line var2 date if group==12, sort), ///
            legend(order(1 "g1" 2 "g2" 3 "g3" 4 "g4" 5 "g5" 6 "g6" 7 "g7" 8 "g8" 9 "g9" 10 "g10" 11 "g11" 12 "g12") cols(4) symxsize(5)) ///
            title("2. Line (12 groups)") name(p1_2, replace)

        twoway (scatter var2 var1 if date==22320 & group==1, mlabel(group) mlabpos(9)) ///
               (scatter var2 var1 if date==22320 & group!=1, pstyle(p1) mlabel(group) mlabpos(3)), ///
            legend(off) xscale(range(0 880)) xlabel(0(200)800) xtitle("var1") ytitle("var2") ///
            title("3. Scatter + Labels") name(p1_3, replace)

        twoway (scatter var2 var1) if group <= 4, xlabel(#3) ylabel(#3) ///
            by(group, cols(2) yrescale xrescale title("4. By Graphs (2x2)") note("")) name(p1_4, replace)

        twoway (lpolyci var1 var9) (lpolyci var2 var9) (lpolyci var3 var9), ///
            legend(order(1 "95% CI" 2 "var1" 3 "var2" 4 "var3") cols(4) symxsize(4.5)) ///
            title("5. Confidence Bands (lpolyci)") name(p1_5, replace)

        twoway (rcapsym var2 var3 date if group==1, sort) (rcapsym var2 var3 date if group==2, sort), ///
            legend(order(1 "Group 1" 2 "Group 2") cols(2)) title("6. Range Plot (rcapsym)") name(p1_6, replace)

        graph combine p1_1 p1_2 p1_3 p1_4 p1_5 p1_6, cols(3) xsize(15.6) ysize(9.4) iscale(0.42) ///
            title("`pal' (`desc') — Part 1/3: Scatter (jewel), Lines, Facets & CI") name(b_p1, replace)
        graph export "`outdir'/board_`num'_`pal'_p1.png", width(2800) replace

        histogram var4, percent title("7. Histogram (var4)") name(p2_1, replace)

        twoway (area den1d den1x) (area gen2d gen2x) (area gen3d gen3x), ///
            legend(order(1 "Density 1" 2 "Density 2" 3 "Density 3") cols(3)) title("8. Density Area") name(p2_2, replace)

        graph box var*, legend(cols(3)) title("9. Box (var1-var9)") name(p2_3, replace)
        graph bar var*, blabel(bar, format(%5.0f)) legend(cols(3)) title("10. Bar (var1-var9)") name(p2_4, replace)

        graph hbar (mean) var* if group <= 6, over(group) percentages stack ///
            legend(order(1 "v1" 2 "v2" 3 "v3" 4 "v4" 5 "v5" 6 "v6" 7 "v7" 8 "v8" 9 "v9") cols(5)) ///
            title("11. Hbar Stacked (%)") name(p2_5, replace)

        graph pie var2 if group <= 10, over(group) plabel(_all percent, format(%4.1f)) ///
            legend(cols(5)) title("12. Pie (10 groups)") name(p2_6, replace)

        graph combine p2_1 p2_2 p2_3 p2_4 p2_5 p2_6, cols(3) xsize(15.6) ysize(9.4) iscale(0.42) ///
            title("`pal' (`desc') — Part 2/3: Distributions, Box, Bars & Pie") name(b_p2, replace)
        graph export "`outdir'/board_`num'_`pal'_p2.png", width(2800) replace

        graph drop _all
    }

    * =========================================================================
    * PART 3 (Panels 13-20): Mata Deterministic Simulation
    * =========================================================================
    if "`req_parts'" == "all" | "`req_parts'" == "p3" {
        * 13. Bunching Histogram + Fit
        mata: _sb_sim_p13()
        twoway (bar counts u, barwidth(0.84) color("`hfill'%32") lcolor("`hrim'%88") lwidth(0.16)) ///
               (line cf u, lcolor("`acc'") lwidth(medthick)), ///
            xline(100, lcolor("`acc'") lpattern(dash)) ///
            xlabel(40(30)160) ylabel(60(20)140) yscale(range(58 148)) ///
            title("13. Bunching Histogram + Fit") xtitle("政策断点变量 X") ytitle("样本数量 (个)") ///
            legend(order(1 "实际频数" 2 "反事实拟合") rows(1)) name(p3_1, replace)
        figset, polish font(simsun_times) mathitalic

        * 14. Overlaid Histograms + Medians
        mata: _sb_sim_p14()
        twoway (bar d_g1 gm_mid, barwidth(1.82) color("`c1'%36") lcolor("`c1'%86") lwidth(0.24)) ///
               (bar d_g2 gm_mid, barwidth(1.82) color("`acc'%34") lcolor("`acc'%86") lwidth(0.24)), ///
            xline(`m1', lcolor("`c1'") lpattern(dash)) xline(`m2', lcolor("`acc'") lpattern(dash)) ///
            xlabel(0(20)60) ylabel(0(2)6) yscale(range(0 6.2)) ///
            title("14. Overlaid Histograms + Medians") xtitle("连续特征指标 Z (%)") ytitle("概率密度 (%)") ///
            legend(order(1 "处理组 (中位`med1'%)" 2 "对照组 (中位`med2'%)") rows(1)) name(p3_2, replace)
        figset, polish font(simsun_times) mathitalic

        * 15. Signed Bar + CI (rcap)
        mata: _sb_sim_p15()
        twoway (bar b1 idx, barwidth(0.48) color("`c1'%72") lcolor("`c1'") lwidth(medthin)) ///
               (bar b2 idx, barwidth(0.48) color("`c3'%72") lcolor("`c3'") lwidth(medthin)) ///
               (bar b3 idx, barwidth(0.48) color("`acc'%80") lcolor("`acc'") lwidth(medthin)) ///
               (rcap lo hi idx, lcolor("45 52 64") lwidth(medthin)), ///
            yline(0, lpattern(dash)) xlabel(1 "阶段 I" 2 "阶段 II" 3 "阶段 III", noticks) ///
            xscale(range(0.4 3.6)) ylabel(-10(5)30) ///
            title("15. Signed Bar + CI (rcap)") xtitle("政策过渡阶段") ytitle("估计变化 y (pp)") ///
            legend(off) name(p3_3, replace)
        figset, polish font(simsun_times) mathitalic

        * 16. Specification Bars + CI
        mata: _sb_sim_p16()
        twoway (bar b_pre idx, barwidth(0.55) color("150 158 168%65") lcolor("95 104 116") lwidth(medthin)) ///
               (bar b_oth idx, barwidth(0.55) color("`c1'%72") lcolor("`c1'") lwidth(medthin)) ///
               (bar b_foc idx, barwidth(0.55) color("`acc'%80") lcolor("`acc'") lwidth(medthin)) ///
               (rcap lo hi idx, lcolor("45 52 64") lwidth(medthin)), ///
            yline(0, lpattern(dash)) xlabel(1 "事前" 2 "全样本" 3 "分组A" 4 "分组B" 5 "交互项", noticks) ///
            xscale(range(0.4 5.6)) ylabel(0(5)20) ///
            title("16. Specification Bars + CI") xtitle("设定与子样本") ytitle("平均处理增量 (pp)") ///
            legend(off) name(p3_4, replace)
        figset, polish font(simsun_times) mathitalic

        * 17. Event Study (4 series)
        mata: _sb_sim_p17()
        twoway (connected y1 t) (connected y2 t) (connected y3 t) (connected y4 t), ///
            yline(0) title("17. Event Study (4 series)") xtitle("相对期数 t") ytitle("平均处理效应 τ(x)") ///
            legend(order(1 "基准 DID" 2 "均值 Base" 3 "稳健 Robust" 4 "安慰剂 Placebo") cols(2)) name(p3_5, replace)
        figset, polish font(simsun_times) mathitalic

        * 18. Paired Coefficient Error Bars
        mata: _sb_sim_p18()
        twoway (rcap lo_tr hi_tr idx_tr, lcolor("`c1'") lwidth(medthin)) ///
               (scatter coef_tr idx_tr, pstyle(p1) msize(1.5)) ///
               (rcap lo_pl hi_pl idx_pl, lcolor("`acc'") lwidth(medthin)) ///
               (scatter coef_pl idx_pl, pstyle(`accp') msize(1.5)), ///
            yline(0, lpattern(dash)) xlabel(1 "产出" 2 "投资" 3 "利润" 4 "成本" 5 "薪酬" 6 "雇佣" 7 "退出", noticks) ///
            xscale(range(0.5 7.5)) ylabel(-20(20)80) ///
            title("18. Paired Coefficient Error Bars") xtitle("结果变量维度") ytitle("估计系数 (pp)") ///
            legend(order(2 "处理组效应" 4 "对照组安慰剂") rows(1)) name(p3_6, replace)
        figset, polish font(simsun_times) mathitalic

        * 19. Sensitivity Bounds (4 lines)
        mata: _sb_sim_p19()
        twoway (connected b1 o_bar) (connected b2 o_bar) ///
               (connected b3 o_bar) (connected b4 o_bar), ///
            yline(0, lpattern(dash)) ylabel(-400(200)400) ///
            title("19. Sensitivity Bounds (4 lines)") xtitle("容忍上限 M (%)") ytitle("效应边界 B(M)") ///
            legend(order(1 "非负基准界" 2 "增强识别界" 3 "有符号边界" 4 "线性放松界") cols(2)) name(p3_7, replace)
        figset, polish font(simsun_times) mathitalic

        * 20. Grouped Line + CI
        mata: _sb_sim_p20()
        twoway (rcap lo18 hi18 idx, lcolor("`c1'") lwidth(medthin)) (connected pct18 idx, pstyle(p1)) ///
               (rcap lo19 hi19 idx, lcolor("`acc'") lwidth(medthin)) (connected pct19 idx, pstyle(`accp')), ///
            xlabel(1 "10-25" 2 "25-50" 3 "50-75" 4 "75-100" 5 "100-150" 6 "150-220" 7 "220-350", noticks labsize(*0.84)) ///
            xscale(range(0.6 7.4)) ylabel(2(2)10) ///
            title("20. Grouped Line + CI") xtitle("基期规模区间") ytitle("行为响应率 (%)") ///
            legend(order(2 "2018年" 4 "2019年") rows(1)) name(p3_8, replace)
        figset, polish font(simsun_times) mathitalic

        graph combine p3_1 p3_2 p3_3 p3_4 p3_5 p3_6 p3_7 p3_8, cols(4) xsize(16.6) ysize(9.4) iscale(0.42) ///
            title("`pal' (`desc') — Part 3/3: Empirical Research Gallery") name(b_p3, replace)
        graph export "`outdir'/board_`num'_`pal'_p3.png", width(3200) replace

        graph drop _all
    }
end

* -----------------------------------------------------------------------------
* Execute selected parts and palettes
* -----------------------------------------------------------------------------
foreach spec in ///
    "01|classic|Academic Navy x Terracotta" ///
    "02|cblind|Okabe-Ito Blue x Orange x Green" ///
    "03|forest|Forest Pine x Copper x Royal Slate" ///
    "04|arctic|Polar Cyan x Crimson x Deep Slate" ///
    "05|sienna|Burnt Sienna x Petrol Teal x Clay" ///
    "06|scarlet|Lacquer Crimson x Steel Blue x Ink" ///
    "07|burgundy|Burgundy Wine x Plum x Fog Slate" ///
    "08|mono|Obsidian-to-Silver Grayscale" {

    tokenize "`spec'", parse("|")
    local num  "`1'"
    local pal  "`3'"
    local desc "`5'"

    local run_it = ("`req_pals'" == "all")
    if !`run_it' {
        foreach wp of local req_pals {
            if "`wp'" == "`pal'" local run_it = 1
        }
    }
    if `run_it' {
        di as text ">>> Rendering `num' `pal' (parts=`req_parts') ..."
        _render_showcase_theme "`num'" "`pal'" "`desc'" "`ddir'" "`outdir'" "`req_parts'"
    }
}
di "=== SHOWCASE_RENDER_OK (parts=`req_parts', pals=`req_pals') ==="
