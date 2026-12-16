*! audit_palettes.do — AP-09 reproducible color-audit script (pure Stata + Mata)
* Reads the 8 x 12 base RGBs from f/figset.ado AND audits actual generated
* scheme bar fills (%86/%88 over #FFFFFF) and CI fills (%35 over #FFFFFF).
* Zero external dependencies; restores session state cleanly on exit.

version 16.0
clear all
set more off

capture confirm file "f/figset.ado"
if _rc != 0 {
    di as error "audit_palettes error: run from repository root containing f/figset.ado"
    exit 601
}

* Use repo local f/ and s/ cleanly without altering global PLUS
adopath ++ "f"
adopath ++ "s"
discard

* Save pre-audit scheme so we leave the session clean
local _orig_scm "`c(scheme)'"

mata:
mata clear

real rowvector ap_srgb_to_lin(real rowvector rgb255)
{
    real rowvector c, lin
    real scalar k
    c = rgb255 :/ 255.0
    lin = J(1, 3, 0)
    for (k = 1; k <= 3; k++) {
        if (c[k] <= 0.04045) lin[k] = c[k] / 12.92
        else                 lin[k] = ((c[k] + 0.055) / 1.055) ^ 2.4
    }
    return(lin)
}

real rowvector ap_lin_to_srgb255(real rowvector lin)
{
    real rowvector out
    real scalar k, v, s
    out = J(1, 3, 0)
    for (k = 1; k <= 3; k++) {
        v = lin[k]
        if (v < 0) v = 0
        if (v > 1) v = 1
        if (v <= 0.0031308) s = 12.92 * v
        else                s = 1.055 * (v ^ (1.0 / 2.4)) - 0.055
        out[k] = round(s * 255.0)
        if (out[k] < 0)   out[k] = 0
        if (out[k] > 255) out[k] = 255
    }
    return(out)
}

real scalar ap_wcag_cr_white(real rowvector rgb255)
{
    real rowvector lin
    real scalar L
    lin = ap_srgb_to_lin(rgb255)
    L = 0.2126 * lin[1] + 0.7152 * lin[2] + 0.0722 * lin[3]
    return((1.0 + 0.05) / (L + 0.05))
}

real rowvector ap_rgb_to_lab(real rowvector rgb255)
{
    // Standard IEC 61966-2-1 sRGB -> XYZ (D65: 0.95047, 1.00000, 1.08883)
    real rowvector lin, xyz, f
    real scalar X, Y, Z, xn, yn, zn, t, k, eps, kap
    lin = ap_srgb_to_lin(rgb255)
    X = 0.4124 * lin[1] + 0.3576 * lin[2] + 0.1805 * lin[3]
    Y = 0.2126 * lin[1] + 0.7152 * lin[2] + 0.0722 * lin[3]
    Z = 0.0193 * lin[1] + 0.1192 * lin[2] + 0.9505 * lin[3]
    xn = 0.95047
    yn = 1.00000
    zn = 1.08883
    xyz = (X / xn, Y / yn, Z / zn)
    eps = 216.0 / 24389.0
    kap = 24389.0 / 27.0
    f = J(1, 3, 0)
    for (k = 1; k <= 3; k++) {
        t = xyz[k]
        if (t > eps) f[k] = t ^ (1.0 / 3.0)
        else         f[k] = (kap * t + 16.0) / 116.0
    }
    return((116.0 * f[2] - 16.0, 500.0 * (f[1] - f[2]), 200.0 * (f[2] - f[3])))
}

real matrix ap_machado_mat(string scalar kind)
{
    if (kind == "D") {
        return(( 0.367322,  0.860646, -0.227968 \
                 0.280085,  0.672501,  0.047413 \
                -0.011820,  0.042940,  0.968881 ))
    }
    if (kind == "P") {
        return(( 0.152286,  1.052583, -0.204868 \
                 0.114503,  0.786281,  0.099216 \
                -0.003882, -0.048116,  1.051998 ))
    }
    return(( 1.255528, -0.076749, -0.178779 \
            -0.078411,  0.930809,  0.147602 \
             0.004733,  0.691367,  0.303900 ))
}

real rowvector ap_sim_cvd_quant(real rowvector rgb255, real matrix M)
{
    real rowvector lin, sim_lin
    lin = ap_srgb_to_lin(rgb255)
    sim_lin = (M * lin')'
    return(ap_lin_to_srgb255(sim_lin))
}

real scalar ap_gray(real rowvector rgb255)
{
    return(0.299 * rgb255[1] + 0.587 * rgb255[2] + 0.114 * rgb255[3])
}

real rowvector ap_over_white(real rowvector rgb255, real scalar alpha)
{
    return(round(alpha * rgb255 + (1.0 - alpha) * J(1, 3, 255)))
}

void ap_parse_palettes(string scalar ado_path)
{
    real scalar fh, pidx, idx, i, j, k, cr, min_cr, min_cr_idx, dl, min_dl, dl_i, dl_j
    real scalar de, min_de, pi, pj
    string scalar line, cur_pal, tok, rgb_str
    string rowvector pals, parts, kinds, pr12
    real matrix rgbs, labs, sim_labs, M
    real rowvector rgb, sim_rgb, de4, de12

    pals = ("classic", "cblind", "forest", "arctic", "sienna", "scarlet", "burgundy", "mono")
    rgbs = J(96, 3, .)

    fh = fopen(ado_path, "r")
    cur_pal = ""
    while ((line = fget(fh)) != J(0, 0, "")) {
        line = strtrim(subinstr(line, char(13), "", .))
        if ((strpos(line, "if ") == 1 | strpos(line, "else if ") == 1) & strpos(line, "palette") > 0 & strpos(line, "==") > 0) {
            for (k = 1; k <= cols(pals); k++) {
                if (strpos(line, char(34) + pals[k] + char(34)) > 0) {
                    cur_pal = pals[k]
                }
            }
            continue
        }
        if (cur_pal != "" & strpos(line, "local c") == 1) {
            parts = tokens(line)
            if (cols(parts) >= 3) {
                tok = parts[2]
                if (substr(tok, 1, 1) == "c") {
                    idx = strtoreal(substr(tok, 2, .))
                    if (idx >= 1 & idx <= 12 & idx == floor(idx)) {
                        rgb_str = subinstr(parts[3], char(34), "", .)
                        if (cols(parts) >= 5) {
                            rgb_str = subinstr(parts[3] + " " + parts[4] + " " + parts[5], char(34), "", .)
                        }
                        pidx = 0
                        for (k = 1; k <= cols(pals); k++) {
                            if (pals[k] == cur_pal) pidx = k
                        }
                        if (pidx > 0) {
                            rgb = strtoreal(tokens(rgb_str))
                            if (cols(rgb) == 3) {
                                rgbs[(pidx - 1)*12 + idx, .] = rgb
                            }
                        }
                    }
                }
            }
        }
        if (strpos(line, "local lp1") == 1) cur_pal = ""
    }
    fclose(fh)

    if (missing(rgbs) > 0) {
        errprintf("audit_palettes error: missing parsed RGB entries (%g)\n", missing(rgbs))
        exit(198)
    }

    printf("\n========================================================================================================\n")
    printf("AP-09 BASE PALETTE AUDIT (source: f/figset.ado; WCAG 2.2 + IEC sRGB->D65 CIELAB + Machado sev=100)\n")
    printf("Pipeline: linear RGB -> Machado M -> clamp [0,1] -> sRGB -> round 8-bit -> D65 CIELAB -> Euclidean dE76\n")
    printf("========================================================================================================\n")
    printf("%-10s | %11s | %11s | %19s | %28s\n", ///
           "Palette", "minCR(1-12)", "min dL(1-4)", "CVD 1-4 (D / P / T)", "CVD 1-12 (D / P / T) [pairs]")
    printf("--------------------------------------------------------------------------------------------------------\n")

    kinds = ("D", "P", "T")
    for (pidx = 1; pidx <= 8; pidx++) {
        labs = J(12, 3, .)
        min_cr = 999
        min_cr_idx = 0
        for (i = 1; i <= 12; i++) {
            rgb = rgbs[(pidx - 1)*12 + i, .]
            cr = ap_wcag_cr_white(rgb)
            if (cr < min_cr) {
                min_cr = cr
                min_cr_idx = i
            }
            labs[i, .] = ap_rgb_to_lab(rgb)
        }

        min_dl = 999
        dl_i = 0; dl_j = 0
        for (i = 1; i <= 4; i++) {
            for (j = i + 1; j <= 4; j++) {
                dl = abs(labs[i, 1] - labs[j, 1])
                if (dl < min_dl) {
                    min_dl = dl
                    dl_i = i; dl_j = j
                }
            }
        }

        de4  = J(1, 3, 999)
        de12 = J(1, 3, 999)
        pr12 = J(1, 3, "")
        for (k = 1; k <= 3; k++) {
            M = ap_machado_mat(kinds[k])
            sim_labs = J(12, 3, .)
            for (i = 1; i <= 12; i++) {
                sim_rgb = ap_sim_cvd_quant(rgbs[(pidx - 1)*12 + i, .], M)
                sim_labs[i, .] = ap_rgb_to_lab(sim_rgb)
            }
            min_de = 999
            for (i = 1; i <= 4; i++) {
                for (j = i + 1; j <= 4; j++) {
                    de = sqrt(sum((sim_labs[i, .] - sim_labs[j, .]):^2))
                    if (de < min_de) min_de = de
                }
            }
            de4[k] = min_de

            min_de = 999
            pi = 0; pj = 0
            for (i = 1; i <= 12; i++) {
                for (j = i + 1; j <= 12; j++) {
                    de = sqrt(sum((sim_labs[i, .] - sim_labs[j, .]):^2))
                    if (de < min_de) {
                        min_de = de
                        pi = i; pj = j
                    }
                }
            }
            de12[k] = min_de
            pr12[k] = strofreal(pi) + "-" + strofreal(pj)
        }

        printf("%-10s | %6.3f (#%2.0f) | %6.2f(%1.0f-%1.0f) | %5.2f / %5.2f / %5.2f | %5.2f(%s) / %5.2f(%s) / %5.2f(%s)\n", ///
               pals[pidx], min_cr, min_cr_idx, min_dl, dl_i, dl_j, ///
               de4[1], de4[2], de4[3], ///
               de12[1], pr12[1], de12[2], pr12[2], de12[3], pr12[3])
    }
    printf("========================================================================================================\n")
}

void ap_audit_scheme_fills(string scalar pal, string scalar spath)
{
    real scalar fh, j, ppos, alpha, cr, ming
    string scalar line, spec, rgb_part, a_part, ci_spec
    string rowvector parts
    real matrix bars
    real rowvector raw, comp, alphas, grays

    bars   = J(4, 3, .)
    alphas = J(1, 4, 1)
    ci_spec = ""

    fh = fopen(spath, "r")
    while ((line = fget(fh)) != J(0, 0, "")) {
        line = strtrim(subinstr(line, char(13), "", .))
        if (strpos(line, "color ") == 1) {
            parts = tokens(line)
            if (cols(parts) >= 3) {
                for (j = 1; j <= 4; j++) {
                    if (parts[2] == "p" + strofreal(j) + "bar") {
                        spec = subinstr(substr(line, strpos(line, parts[3]), .), char(34), "", .)
                        ppos = strpos(spec, "%")
                        if (ppos > 0) {
                            rgb_part = substr(spec, 1, ppos - 1)
                            a_part   = substr(spec, ppos + 1, .)
                            alpha    = strtoreal(a_part) / 100.0
                        }
                        else {
                            rgb_part = spec
                            alpha    = 1.0
                        }
                        bars[j, .] = strtoreal(tokens(rgb_part))
                        alphas[j]  = alpha
                    }
                }
                if (parts[2] == "ci_area") {
                    ci_spec = subinstr(substr(line, strpos(line, parts[3]), .), char(34), "", .)
                }
            }
        }
    }
    fclose(fh)

    grays = J(1, 4, .)
    for (j = 1; j <= 4; j++) {
        comp = ap_over_white(bars[j, .], alphas[j])
        grays[j] = ap_gray(comp)
    }
    ming = min((abs(grays[1]-grays[2]), abs(grays[1]-grays[3]), abs(grays[2]-grays[3])))
    // CI fill over white
    ppos = strpos(ci_spec, "%")
    if (ppos > 0) {
        raw   = strtoreal(tokens(substr(ci_spec, 1, ppos - 1)))
        alpha = strtoreal(substr(ci_spec, ppos + 1, .)) / 100.0
        comp  = ap_over_white(raw, alpha)
        cr    = ap_wcag_cr_white(comp)
    }
    else {
        comp = J(1, 3, .)
        cr   = .
    }

    printf("%-10s | Bar1-3 Gray: %6.2f / %6.2f / %6.2f (min gap 1-3: %5.2f) | CI over white: (%3.0f,%3.0f,%3.0f) CR=%4.2f\n", ///
           pal, grays[1], grays[2], grays[3], ming, comp[1], comp[2], comp[3], cr)
}

void ap_audit_bar_triad_cvd(string scalar label, real matrix rendered_rgb3)
{
    real scalar k, i, j, de, min_de, ming
    real rowvector g, des
    real matrix M, sl
    string rowvector kinds

    g = J(1, 3, .)
    for (i = 1; i <= 3; i++) g[i] = ap_gray(rendered_rgb3[i, .])
    ming = min((abs(g[1]-g[2]), abs(g[1]-g[3]), abs(g[2]-g[3])))

    kinds = ("D", "P", "T")
    des = J(1, 3, 999)
    for (k = 1; k <= 3; k++) {
        M = ap_machado_mat(kinds[k])
        sl = J(3, 3, .)
        for (i = 1; i <= 3; i++) sl[i, .] = ap_rgb_to_lab(ap_sim_cvd_quant(rendered_rgb3[i, .], M))
        min_de = 999
        for (i = 1; i <= 3; i++) {
            for (j = i + 1; j <= 3; j++) {
                de = sqrt(sum((sl[i, .] - sl[j, .]):^2))
                if (de < min_de) min_de = de
            }
        }
        des[k] = min_de
    }
    printf("%-24s | Gray: %6.2f / %6.2f / %6.2f (minGap=%5.2f) | CVD dE76 (D/P/T): %5.2f / %5.2f / %5.2f\n", ///
           label, g[1], g[2], g[3], ming, des[1], des[2], des[3])
}

ap_parse_palettes("f/figset.ado")
end

di _n "========================================================================================================"
di "AP-09 RENDERED FILL AUDIT (read directly from generated schemes; bars @ %86/%88 & CI @ %35 over #FFFFFF)"
di "========================================================================================================"
foreach pal in classic cblind forest arctic sienna scarlet burgundy mono {
    if "`pal'" == "classic" {
        quietly figset, style(wide) palette(classic)
    }
    else {
        quietly figset, style(wide) palette(`pal')
    }
    local cur_scm "`c(scheme)'"
    quietly findfile "scheme-`cur_scm'.scheme"
    local sf `"`r(fn)'"'
    mata: ap_audit_scheme_fills("`pal'", st_local("sf"))
}
* Also audit barstyle(diverging) and barstyle(diverging_rev)
foreach bs in diverging diverging_rev {
    quietly figset, style(wide) palette(classic) barstyle(`bs')
    local cur_scm "`c(scheme)'"
    quietly findfile "scheme-`cur_scm'.scheme"
    local sf `"`r(fn)'"'
    mata: ap_audit_scheme_fills("`bs'", st_local("sf"))
}
di "--------------------------------------------------------------------------------------------------------"
di "AP-10 RENDERED BAR-3 TRIAD CVD & GRAYSCALE COMPARISON (composited @ %86 over #FFFFFF)"
mata:
ap_audit_bar_triad_cvd("cblind v2.3.0 (old)",    (92,175,233 \ 236,167,114 \ 81,231,191))
ap_audit_bar_triad_cvd("cblind Candidate 6A",     (92,175,233 \ 236,167,114 \ 40,133,114))
ap_audit_bar_triad_cvd("barstyle(diverging)",     (60,106,154 \ 197,204,213 \ 197,99,82))
end
di "========================================================================================================"

* Cleanly restore session state
quietly figset, restore
capture quietly adopath - "f"
capture quietly adopath - "s"
if "`_orig_scm'" != "" & "`c(scheme)'" != "`_orig_scm'" {
    capture set scheme `_orig_scm'
}
di as result _n "audit_palettes.do completed cleanly (session scheme restored to `c(scheme)')."
