*! version 2.3.0  figset: Academic & Social Science Publication Graphics Setup, Palettes, Polish & Dual Export
* Works seamlessly with scheme-acadpub.scheme (default) with zero external packages.
* Author: Generated for Stata 18 academic & social science publication workflow

program define figset
    version 16.0

    syntax [, ///
        STYLE(string) PALETTE(string) BARSTYLE(string) SPINES(string) ///
        MARKSTYLE(string) HISTSTYLE(string) ///
        FONT(string) CNFONT(string) ENFONT(string) MATHITALIC NOMATHITALIC ///
        POLISH AUTOLEGEND NOAUTOLEGEND LEGENDCOLS(integer 0) LEGENDPOS(string) ///
        XSIZE(real 0) YSIZE(real 0) ///
        TITLE(string asis) XTITLE(string asis) YTITLE(string asis) ///
        NAME(string) EXPORT(string) FORMATS(string) DPI(integer 450) ///
        BWCHECK RESET QUERY ///
    ]

    * -------------------------------------------------------------------------
    * 1. QUERY / RESET quick modes
    * -------------------------------------------------------------------------
    if "`reset'" != "" {
        local _rst_scm "s2color"
        if c(stata_version) >= 18 {
            capture set scheme stcolor
            if _rc == 0 {
                local _rst_scm "stcolor"
            }
            else {
                set scheme s2color
            }
        }
        else {
            set scheme s2color
        }
        _figset_apply_device_font "default"
        global FIGSET_STYLE     "default"
        global FIGSET_PALETTE   "classic"
        global FIGSET_BARSTYLE  "categorical"
        global FIGSET_SPINES    "open"
        global FIGSET_MARKSTYLE "jewel"
        global FIGSET_HISTSTYLE "default"
        global FIGSET_FONT      "default"
        global FIGSET_CNFONT    "SimSun"
        global FIGSET_ENFONT    "Times New Roman"
        global FIGSET_MIXED     "0"
        global FIGSET_MATHIT    "0"
        di as result "figset: restored Stata `_rst_scm' scheme and default device fonts."
        exit
    }

    if "`query'" != "" {
        local s_st  = cond("$FIGSET_STYLE"     != "", "$FIGSET_STYLE",     "default")
        local s_pa  = cond("$FIGSET_PALETTE"   != "", "$FIGSET_PALETTE",   "classic")
        local s_ba  = cond("$FIGSET_BARSTYLE"  != "", "$FIGSET_BARSTYLE",  "categorical")
        local s_sp  = cond("$FIGSET_SPINES"    != "", "$FIGSET_SPINES",    "open")
        local s_mk  = cond("$FIGSET_MARKSTYLE" != "", "$FIGSET_MARKSTYLE", "jewel")
        local s_hi  = cond("$FIGSET_HISTSTYLE" != "", "$FIGSET_HISTSTYLE", "default")
        local s_fn  = cond("$FIGSET_FONT"      != "", "$FIGSET_FONT",      "default")
        local s_cn  = cond("$FIGSET_CNFONT"    != "", "$FIGSET_CNFONT",    "SimSun")
        local s_en  = cond("$FIGSET_ENFONT"    != "", "$FIGSET_ENFONT",    "Times New Roman")
        local s_mx  = cond("$FIGSET_MIXED"     != "", "$FIGSET_MIXED",     "0")
        local s_mi  = cond("$FIGSET_MATHIT"    != "", "$FIGSET_MATHIT",    "0")
        di as text "{hline 64}"
        di as result "figset current configuration"
        di as text "  Active scheme : " as result "`c(scheme)'"
        di as text "  Style         : " as result "`s_st'" as text "  (default | compact | wide | square | slides)"
        di as text "  Palette       : " as result "`s_pa'" as text "  (classic | cblind | forest | arctic | sienna | scarlet | burgundy | mono)"
        di as text "  Barstyle      : " as result "`s_ba'" as text "  (ladder | categorical)"
        di as text "  Spines        : " as result "`s_sp'" as text "  (open | box)"
        di as text "  Markstyle     : " as result "`s_mk'" as text "  (jewel | clean)"
        di as text "  Histstyle     : " as result "`s_hi'" as text "  (default | crisp)"
        di as text "  Font          : " as result "`s_fn'" as text "  (CN=`s_cn', EN=`s_en', mixed=`s_mx', mathitalic=`s_mi')"
        di as text "{hline 64}"
        exit
    }

    * -------------------------------------------------------------------------
    * 2. Determine pre-plot configuration vs pure post-plot call
    * -------------------------------------------------------------------------
    local user_pal = (`"`palette'"' != "")
    local has_pre = (`"`style'`palette'`barstyle'`spines'`markstyle'`histstyle'"' != "")
    local has_post = (`"`polish'`autolegend'`noautolegend'`legendpos'`title'`xtitle'`ytitle'`export'`bwcheck'"' != "" ///
        | `legendcols' > 0 | `xsize' > 0 | `ysize' > 0)
    local pure_bare = (!`has_pre' & !`has_post' & `"`font'`cnfont'`enfont'`mathitalic'`nomathitalic'"' == "")

    if `legendcols' < 0 {
        di as error "figset error: legendcols() must be a positive integer"
        exit 198
    }
    if `xsize' < 0 | `ysize' < 0 {
        di as error "figset error: xsize() and ysize() must be positive numbers"
        exit 198
    }
    if `dpi' <= 0 {
        di as error "figset error: dpi() must be a positive integer"
        exit 198
    }

    local posnum = 0
    if `"`legendpos'"' != "" {
        local lp = lower(trim(`"`legendpos'"'))
        if "`lp'" == "bottom"      local posnum = 6
        else if "`lp'" == "top"    local posnum = 12
        else if "`lp'" == "right"  local posnum = 3
        else if "`lp'" == "left"   local posnum = 9
        else {
            local pr = real("`lp'")
            if `pr' == . | `pr' != floor(`pr') | `pr' < 1 | `pr' > 12 {
                di as error "figset error: legendpos() must be bottom, top, right, left, or integer 1-12"
                exit 198
            }
            local posnum = `pr'
        }
    }

    local fmt_clean ""
    if `"`export'"' != "" {
        local fmt_raw = cond(`"`formats'"' == "", "png pdf", `"`formats'"')
        local fmt_raw : subinstr local fmt_raw "," " ", all
        foreach fmt of local fmt_raw {
            local fmtl = lower(trim("`fmt'"))
            if "`fmtl'" == "" continue
            if !inlist("`fmtl'", "png", "pdf", "svg", "eps") {
                di as error "figset error: formats() may only include png, pdf, svg, eps"
                exit 198
            }
            local fmt_clean "`fmt_clean' `fmtl'"
        }
        local fmt_clean = strtrim("`fmt_clean'")
        if "`fmt_clean'" == "" {
            di as error "figset error: formats() resolved to empty format list"
            exit 198
        }
    }

    if `pure_bare' {
        local style     "default"
        local palette   "classic"
        local barstyle  "categorical"
        local spines    "open"
        local markstyle "jewel"
        local histstyle "default"
        local font      "default"
        local has_pre = 1
    }

    * Resolve globals cleanly
    if "`style'" == "" {
        local style = cond("$FIGSET_STYLE" != "", "$FIGSET_STYLE", "default")
    }
    if "`palette'" == "" {
        local palette = cond("$FIGSET_PALETTE" != "", "$FIGSET_PALETTE", "classic")
    }
    if "`barstyle'" == "" {
        if `user_pal' {
            local pl = lower(trim("`palette'"))
            if "`pl'" == "mono" local barstyle "ladder"
            else                local barstyle "categorical"
        }
        else {
            local barstyle = cond("$FIGSET_BARSTYLE" != "", "$FIGSET_BARSTYLE", "categorical")
        }
    }
    if "`spines'" == "" {
        local spines = cond("$FIGSET_SPINES" != "", "$FIGSET_SPINES", "open")
    }
    if "`markstyle'" == "" {
        local markstyle = cond("$FIGSET_MARKSTYLE" != "", "$FIGSET_MARKSTYLE", "jewel")
    }
    if "`histstyle'" == "" {
        local histstyle = cond("$FIGSET_HISTSTYLE" != "", "$FIGSET_HISTSTYLE", "default")
    }

    local style     = lower(trim("`style'"))
    local palette   = lower(trim("`palette'"))
    if "`palette'" == "oxford" local palette "forest"
    local barstyle  = lower(trim("`barstyle'"))
    local spines    = lower(trim("`spines'"))
    local markstyle = lower(trim("`markstyle'"))
    local histstyle = lower(trim("`histstyle'"))

    * Validate enums
    if !inlist("`style'", "default", "compact", "wide", "square", "slides") {
        di as error "figset error: style() must be one of: default, compact, wide, square, slides"
        exit 198
    }
    local valid_pals "classic cblind forest arctic sienna scarlet burgundy mono"
    local nw : word count `"`palette'"'
    local pal_ok : list palette in valid_pals
    if `nw' != 1 | !`pal_ok' {
        di as error "figset error: palette() must be one of: classic, cblind, forest, arctic, sienna, scarlet, burgundy, mono"
        exit 198
    }
    if !inlist("`barstyle'", "ladder", "categorical") {
        di as error "figset error: barstyle() must be one of: ladder, categorical"
        exit 198
    }
    if !inlist("`spines'", "open", "box") {
        di as error "figset error: spines() must be one of: open, box"
        exit 198
    }
    if !inlist("`markstyle'", "jewel", "clean") {
        di as error "figset error: markstyle() must be one of: jewel, clean"
        exit 198
    }
    if !inlist("`histstyle'", "default", "crisp") {
        di as error "figset error: histstyle() must be one of: default, crisp"
        exit 198
    }

    * Handle font arguments
    local req_mixed = 0
    local pre_fl ""
    if `"`font'"' != "" {
        local fl = lower(trim(`"`font'"'))
        local pre_fl "`fl'"
        if inlist("`fl'", "default", "stata") {
            global FIGSET_FONT   "default"
            global FIGSET_MIXED  "0"
            global FIGSET_MATHIT "0"
            _figset_apply_device_font "default"
        }
        else if inlist("`fl'", "dengxian", "yahei", "simsun") {
            global FIGSET_FONT  "`fl'"
            global FIGSET_MIXED "0"
            _figset_apply_device_font "`fl'"
        }
        else if inlist("`fl'", "simsun_times", "mixed", "cn_en") {
            global FIGSET_FONT   "simsun_times"
            global FIGSET_CNFONT = cond(`"`cnfont'"' != "", `"`cnfont'"', "SimSun")
            global FIGSET_ENFONT = cond(`"`enfont'"' != "", `"`enfont'"', "Times New Roman")
            global FIGSET_MIXED  "1"
            _figset_apply_device_font "default"
            local req_mixed = 1
        }
        else if inlist("`fl'", "arial_times", "sans_serif") {
            global FIGSET_FONT   "arial_times"
            global FIGSET_CNFONT = cond(`"`cnfont'"' != "", `"`cnfont'"', "Arial")
            global FIGSET_ENFONT = cond(`"`enfont'"' != "", `"`enfont'"', "Times New Roman")
            global FIGSET_MIXED  "1"
            _figset_apply_device_font "default"
            local req_mixed = 1
        }
        else {
            global FIGSET_FONT  `"`font'"'
            global FIGSET_MIXED "0"
            _figset_apply_device_font `"`font'"'
        }
    }
    if `"`cnfont'"' != "" | `"`enfont'"' != "" {
        if inlist("`pre_fl'", "dengxian", "yahei", "simsun") {
            di as text "figset note: cnfont()/enfont() switches from device font `pre_fl' to mixed-font splitting mode."
        }
        global FIGSET_CNFONT = cond(`"`cnfont'"' != "", `"`cnfont'"', cond("$FIGSET_CNFONT" != "", "$FIGSET_CNFONT", "SimSun"))
        global FIGSET_ENFONT = cond(`"`enfont'"' != "", `"`enfont'"', cond("$FIGSET_ENFONT" != "", "$FIGSET_ENFONT", "Times New Roman"))
        global FIGSET_MIXED  "1"
        if !inlist("`pre_fl'", "simsun_times", "mixed", "cn_en", "arial_times", "sans_serif") {
            global FIGSET_FONT "custom_mixed"
        }
        _figset_apply_device_font "default"
        local req_mixed = 1
    }
    if "`nomathitalic'" != "" {
        global FIGSET_MATHIT "0"
    }
    if "`mathitalic'" != "" {
        global FIGSET_MATHIT "1"
    }
    if "$FIGSET_FONT"   == "" global FIGSET_FONT   "default"
    if "$FIGSET_CNFONT" == "" global FIGSET_CNFONT "SimSun"
    if "$FIGSET_ENFONT" == "" global FIGSET_ENFONT "Times New Roman"
    if "$FIGSET_MIXED"  == "" global FIGSET_MIXED  "0"
    if "$FIGSET_MATHIT" == "" global FIGSET_MATHIT "0"

    if !`has_pre' & !`has_post' & "$FIGSET_STYLE" == "" {
        local has_pre = 1
    }

    * Apply scheme when pre-plot / bare / scheme-change option requested
    if `has_pre' {
        global FIGSET_STYLE     "`style'"
        global FIGSET_PALETTE   "`palette'"
        global FIGSET_BARSTYLE  "`barstyle'"
        global FIGSET_SPINES    "`spines'"
        global FIGSET_MARKSTYLE "`markstyle'"
        global FIGSET_HISTSTYLE "`histstyle'"

        if `pure_bare' {
            _figset_apply_device_font "default"
            global FIGSET_FONT   "default"
            global FIGSET_MIXED  "0"
            global FIGSET_MATHIT "0"
        }

        if "`style'" == "default" & "`palette'" == "classic" & "`barstyle'" == "categorical" & "`spines'" == "open" & "`markstyle'" == "jewel" & "`histstyle'" == "default" {
            capture set scheme acadpub
            if _rc != 0 {
                di as error "figset error: scheme-acadpub.scheme not found. Verify acadpub is installed (or placed in PLUS/s/)."
                exit 601
            }
        }
        else {
            _figset_build_apply_scheme "`style'" "`palette'" "`barstyle'" "`spines'" "`markstyle'" "`histstyle'"
        }

        if !`has_post' {
            di as result "figset: active scheme=`c(scheme)' [style=`style', palette=`palette', barstyle=`barstyle', spines=`spines', mark=`markstyle', hist=`histstyle', font=$FIGSET_FONT]"
        }
    }

    * -------------------------------------------------------------------------
    * 3. Post-plot Polish / Mixed Font / Smart Auto-Legend / Export
    * -------------------------------------------------------------------------
    if `has_post' {
        local grname "`name'"
        if "`grname'" == "" {
            capture local grname "`._Gr_Global.current_graph'"
        }
        if "`grname'" == "" {
            di as error "figset error: no active graph in memory; draw a graph first or specify name()."
            exit 198
        }
        capture quietly graph describe `grname'
        if _rc != 0 {
            di as error "figset error: graph `grname' not found in memory."
            exit 198
        }

        * Ensure target graph is current for gr_edit
        quietly graph display `grname'

        * Resize if requested
        if `xsize' > 0 {
            capture gr_edit .style.editstyle declared_xsize(`xsize') editcopy
        }
        if `ysize' > 0 {
            capture gr_edit .style.editstyle declared_ysize(`ysize') editcopy
        }

        * Apply optional title overrides first (stripping outer string-asis quotes cleanly)
        if `"`title'"' != "" {
            _figset_set_title title `"`title'"'
        }
        if `"`xtitle'"' != "" {
            _figset_set_title xaxis1.title `"`xtitle'"'
        }
        if `"`ytitle'"' != "" {
            _figset_set_title yaxis1.title `"`ytitle'"'
        }

        * Smart legend positioning & column adaptation (strictly BEFORE mixed-font text edit!)
        local do_autoleg = ("`polish'" != "" | "`autolegend'" != "" | `legendcols' > 0 | "`legendpos'" != "")
        if "`noautolegend'" != "" local do_autoleg = 0

        if `do_autoleg' {
            _figset_polish_legend "`grname'" `legendcols' `posnum'
        }
        if "`polish'" != "" {
            * Guarantee clean label-to-spine clearance on bar category axes AND twoway noticks axes
            foreach ax in grpaxis supaxis varaxis {
                capture {
                    if "`.`grname'.`ax'.classname'" == "axis" {
                        gr_edit .`ax'.style.editstyle majorstyle(tickstyle(textgap(1.65))) editcopy
                    }
                }
            }
            foreach ax in xaxis1 xaxis2 yaxis1 yaxis2 {
                capture {
                    if "`.`grname'.`ax'.classname'" == "axis" {
                        local stks "`.`grname'.`ax'.style.majorstyle.tickstyle.show_ticks.stylename'"
                        local tlen = `.`grname'.`ax'.style.majorstyle.tickstyle.length.val'
                        if "`stks'" == "no" | (`tlen' == 0) {
                            gr_edit .`ax'.style.editstyle majorstyle(tickstyle(textgap(1.65))) editcopy
                        }
                    }
                }
            }
        }

        * Apply mixed-font formatting if enabled
        local do_mixed = (`req_mixed' == 1 | ("`polish'" != "" & "$FIGSET_MIXED" == "1"))
        if `do_mixed' {
            local mathit = ("`mathitalic'" != "" | "$FIGSET_MATHIT" == "1")
            if "`nomathitalic'" != "" local mathit = 0
            _figset_apply_mixed "`grname'" "$FIGSET_CNFONT" "$FIGSET_ENFONT" `mathit'
        }
        else if "`polish'" != "" & "`mathitalic'" != "" {
            di as text "figset note: mathitalic applies with font(simsun_times), font(arial_times), cnfont(), or enfont()."
        }

        * Export unified formats + optional grayscale check
        if `"`export'"' != "" {
            _figset_export_graph "`grname'" `"`export'"' `"`fmt_clean'"' `dpi' "`bwcheck'"
        }
        else if "`bwcheck'" != "" {
            di as text "  (Note: bwcheck requires export() and png in formats())"
        }
    }
end

program define _figset_set_title
    args tpath rawstr
    local txt `"`rawstr'"'
    local len = strlen(`"`txt'"')
    if `len' >= 4 & substr(`"`txt'"', 1, 2) == char(96) + char(34) & substr(`"`txt'"', -2, 2) == char(34) + char(39) {
        local txt = substr(`"`txt'"', 3, `len' - 4)
    }
    else if `len' >= 2 & substr(`"`txt'"', 1, 1) == char(34) & substr(`"`txt'"', -1, 1) == char(34) {
        local txt = substr(`"`txt'"', 2, `len' - 2)
    }
    capture gr_edit .`tpath'.text = {}
    capture gr_edit .`tpath'.text.Arrpush `"`txt'"'
    capture gr_edit .`tpath'.draw_view.setstyle, style(yes)
end

* =============================================================================
* Helper 1: Configure Stata graphic device fonts cleanly
* =============================================================================
program define _figset_apply_device_font
    args fmode
    local fl = lower(trim(`"`fmode'"'))
    if "`fl'" == "default" | "`fl'" == "" {
        capture graph set window fontface default
        capture graph set window fontfacesans Helvetica
        capture graph set window fontfaceserif Times
        capture graph set pdf fontface default
        capture graph set pdf fontfacesans Helvetica
        capture graph set pdf fontfaceserif Times
        capture graph set svg fontface Helvetica
        capture graph set svg fontfacesans Helvetica
        capture graph set svg fontfaceserif Times
    }
    else if "`fl'" == "dengxian" {
        capture graph set window fontface "DengXian"
        capture graph set window fontfacesans "DengXian"
        capture graph set pdf fontface "DengXian"
        capture graph set pdf fontfacesans "DengXian"
        capture graph set svg fontface "DengXian"
        capture graph set svg fontfacesans "DengXian"
    }
    else if "`fl'" == "yahei" {
        capture graph set window fontface "Microsoft YaHei"
        capture graph set window fontfacesans "Microsoft YaHei"
        capture graph set pdf fontface "Microsoft YaHei"
        capture graph set pdf fontfacesans "Microsoft YaHei"
        capture graph set svg fontface "Microsoft YaHei"
        capture graph set svg fontfacesans "Microsoft YaHei"
    }
    else if "`fl'" == "simsun" {
        capture graph set window fontface "SimSun"
        capture graph set window fontfacesans Helvetica
        capture graph set pdf fontface "SimSun"
        capture graph set pdf fontfacesans Helvetica
        capture graph set svg fontface "SimSun"
        capture graph set svg fontfacesans Helvetica
    }
    else {
        capture graph set window fontface `"`fmode'"'
        capture graph set window fontfacesans Helvetica
        capture graph set pdf fontface `"`fmode'"'
        capture graph set pdf fontfacesans Helvetica
        capture graph set svg fontface `"`fmode'"'
        capture graph set svg fontfacesans Helvetica
    }
end

* =============================================================================
* Helper 2: Smart bottom legend sizing & non-clipping adaptation
* =============================================================================
program define _figset_polish_legend
    args grname forcecols posnum

    local ldraw ""
    capture local ldraw "`.`grname'.legend.draw_view.istrue'"
    if "`ldraw'" != "1" exit

    local nkeys = 0
    capture local nkeys = 0`.`grname'.legend.plotregion1.label.arrnels'
    if `nkeys' <= 0 exit

    local cur_pos = 6
    if `posnum' >= 1 & `posnum' <= 12 {
        capture gr_edit ._setstyle_xyz_position legend `posnum'
        local cur_pos = `posnum'
    }
    local is_side_pos = inlist(`cur_pos', 2, 3, 4, 8, 9, 10)

    local maxlen = 0
    local totlen = 0
    forvalues i = 1/`nkeys' {
        local raw ""
        capture local raw `"`.`grname'.legend.plotregion1.label[`i'].text[1]'"'
        local _fs_asc ""
        local _fs_nwide = 0
        mata: _figset_split_asc_wide(st_local("raw"))
        local n_asc = cond(`"`_fs_asc'"' == "", 0, ustrlen(`"`_fs_asc'"'))
        local w = ceil(0.65 * `n_asc') + 2 * `_fs_nwide'
        local totlen = `totlen' + `w'
        if `w' > `maxlen' local maxlen = `w'
    }

    local dxsz = 5.55
    capture local dxsz = `.`grname'.style.declared_xsize.val'
    if `dxsz' == . | `dxsz' <= 0 local dxsz = 5.55
    local is_compact = (`dxsz' < 4.9 | strpos("`c(scheme)'", "_ap5_c") == 1)
    local is_wide    = (`dxsz' >= 6.4 | strpos("`c(scheme)'", "_ap5_w") == 1 | strpos("`c(scheme)'", "_ap5_s") == 1)
    local is_slides  = (`dxsz' >= 7.0 | strpos("`c(scheme)'", "_ap5_s") == 1)
    local lim2 = cond(`is_compact', 36, cond(`is_wide', 60, 44))
    local lim3 = cond(`is_compact', 34, cond(`is_wide', 56, 46))

    local rows = 0
    local cols = 2
    local cgap = 2.3
    local ksize = 7.6
    local kysize = 3.05
    local kgap = 1.3

    if `forcecols' > 0 {
        local cols = `forcecols'
        if `cols' >= 4 {
            local cgap = 1.8
            local ksize = 6.6
            local kysize = 2.95
            local kgap = 1.2
        }
    }
    else if `is_side_pos' {
        local cols = 1
        local cgap = 2.0
        local ksize = 7.0
        local kysize = 3.00
        local kgap = 1.25
    }
    else {
        if `nkeys' == 1 {
            local cols = 1
        }
        else if `nkeys' == 2 {
            if `totlen' <= `lim2' & `maxlen' <= 25 {
                local rows = 1
                local cols = 2
            }
            else {
                local rows = 0
                local cols = 1
            }
            local cgap = 2.3
            local ksize = 7.6
            local kysize = 3.05
            local kgap = 1.3
        }
        else if `nkeys' == 3 {
            if `totlen' <= `lim3' {
                local rows = 1
                local cols = 3
                local cgap = 2.1
                local ksize = 7.4
                local kysize = 3.05
                local kgap = 1.3
            }
            else {
                local rows = 0
                local cols = 2
                local cgap = 2.3
                local ksize = 7.4
                local kysize = 3.05
                local kgap = 1.3
            }
        }
        else if `nkeys' == 4 {
            local rows = 0
            local cols = 2
            local cgap = 2.3
            local ksize = 7.4
            local kysize = 3.05
            local kgap = 1.3
        }
        else if `nkeys' == 5 {
            local rows = 0
            local cols = cond(`totlen' <= 28 & `maxlen' <= 8, 5, cond(`maxlen' > 16, 2, 3))
            local cgap = 2.0
            local ksize = 7.2
            local kysize = 3.00
            local kgap = 1.25
        }
        else if `nkeys' <= 8 {
            local rows = 0
            local cols = cond(`maxlen' <= 9, 4, cond(`maxlen' <= 13, 3, 2))
            local cgap = cond(`cols' == 2, 2.3, 1.9)
            local ksize = cond(`cols' == 2, 7.4, 7.0)
            local kysize = 3.00
            local kgap = 1.25
        }
        else if `nkeys' == 9 {
            local rows = 0
            local cols = cond(`maxlen' <= 13, 3, 2)
            local cgap = 2.0
            local ksize = 7.0
            local kysize = 3.00
            local kgap = 1.25
        }
        else {
            local rows = 0
            local cols = cond(`maxlen' <= 11, 4, 3)
            local cgap = 1.8
            local ksize = 6.6
            local kysize = 2.95
            local kgap = 1.2
        }
    }

    local _ep_w = (`is_wide' & !`is_slides')
    local _ep_s = `is_slides'
    if `_ep_w' {
        local ksize = round(`ksize' * 1.60, 0.1)
        local kysize = round(`kysize' + 0.25, 0.05)
        local cgap = round(`cgap' + 0.8, 0.1)
        local kgap = round(`kgap' + 0.25, 0.05)
    }
    else if `_ep_s' {
        local ksize = round(`ksize' * 1.12, 0.1)
        local kysize = round(`kysize' + 0.15, 0.05)
    }

    if `rows' > 0 {
        capture gr_edit .legend.style.editstyle rows(`rows') cols(0) editcopy
    }
    else {
        capture gr_edit .legend.style.editstyle rows(0) cols(`cols') editcopy
    }
    capture gr_edit .legend.style.editstyle col_gap(`cgap') key_xsize(`ksize') key_ysize(`kysize') key_gap(`kgap') editcopy
    capture gr_edit .legend.repositionkeys

    * Compensate Stata's UTF-8 byte-based CJK textwidth over-allocation per label
    * so CJK/mixed legends stay tightly spaced and centered on plotregion
    local nlbl = 0
    capture local nlbl = 0`.`grname'.legend.plotregion1.label.arrnels'
    local tsz = 0
    capture local tsz = `.`grname'.legend.plotregion1.label[1].style.size.gmval'
    if `nlbl' > 0 & `tsz' > 0 {
        forvalues li = 1/`nlbl' {
            local nlines = 1
            capture local nlines = `.`grname'.legend.plotregion1.label[`li'].text.arrnels'
            if `nlines' < 1 | `nlines' >= . local nlines = 1
            local maxw = 0
            local haswide = 0
            forvalues ln = 1/`nlines' {
                local ltxt ""
                capture local ltxt `"`.`grname'.legend.plotregion1.label[`li'].text[`ln']'"'
                local _fs_asc ""
                local _fs_nwide = 0
                mata: _figset_split_asc_wide(st_local("ltxt"))
                if `_fs_nwide' > 0 {
                    local haswide = 1
                    local lsz = `tsz'
                    capture local lsz = `.`grname'.legend.plotregion1.label[`li'].style.size.gmval'
                    if `lsz' <= 0 | `lsz' >= . local lsz = `tsz'
                    local lasc = 0
                    if `"`_fs_asc'"' != `""' {
                        local lasc : _length `"`_fs_asc'"'
                        if `lasc' == . local lasc = 0
                    }
                    local lw = `lsz' * (0.98 * `lasc' + `_fs_nwide' * 1.04 + 0.30)
                    if `lw' > `maxw' local maxw = `lw'
                }
            }
            if `haswide' == 1 & `maxw' > 0 {
                capture gr_edit .legend.plotregion1.label[`li'].specified_textwidth16.setstyle, style(`maxw')
            }
        }
    }
end

* =============================================================================
* Helper 3: Generate deterministic unique child scheme on demand (cache-safe)
* =============================================================================
program define _figset_build_apply_scheme
    args style palette barstyle spines markstyle histstyle

    if "`markstyle'" == "" local markstyle "jewel"
    if "`histstyle'" == "" local histstyle "default"

    local st1 = substr("`style'", 1, 1)
    if "`style'" == "square" local st1 "q"
    local b1  = substr("`barstyle'", 1, 1)
    local sp1 = substr("`spines'", 1, 1)
    local m1  = substr("`markstyle'", 1, 1)
    local h1  = substr("`histstyle'", 1, 1)
    local sname "_ap5_`st1'`b1'`sp1'`m1'`h1'_`palette'"

    local tmpdir "`c(tmpdir)'"
    local tmpdir : subinstr local tmpdir "\" "/" , all
    if substr("`tmpdir'", -1, 1) == "/" {
        local tmpdir = substr("`tmpdir'", 1, strlen("`tmpdir'") - 1)
    }
    local spath "`tmpdir'/scheme-`sname'.scheme"

    * Always write scheme file if missing (unique name guarantees zero stale memory cache!)
    capture confirm file "`spath'"
    if _rc != 0 {
        tempname fh
        quietly file open `fh' using "`spath'", write replace
        file write `fh' "* Auto-generated figset preset: `style' / `palette' / `barstyle' / `spines' / `markstyle' / `histstyle'" _n
        file write `fh' "#include acadpub" _n _n

        * --- Layout style overrides ---
        if "`style'" == "compact" {
            file write `fh' "graphsize x 4.45" _n
            file write `fh' "graphsize y 3.35" _n
            file write `fh' "gsize heading 4.00" _n
            file write `fh' "gsize axis_title 3.60" _n
            file write `fh' "gsize tick_label 3.35" _n
            file write `fh' "gsize key_label 3.45" _n
            file write `fh' "gsize legend_key_xsize 7.4" _n
            file write `fh' "gsize legend_key_ysize 3.00" _n
            file write `fh' "gsize axis_title_gap 0.95" _n
            file write `fh' "gsize notickgap 1.65" _n
            file write `fh' `"margin twoway "1.0 4.0 1.2 1.2""' _n
        }
        else if "`style'" == "wide" {
            file write `fh' "graphsize x 6.80" _n
            file write `fh' "graphsize y 3.30" _n
            file write `fh' "gsize key_label 3.48" _n
            file write `fh' "gsize legend_key_xsize 11.8" _n
            file write `fh' "gsize legend_key_ysize 3.30" _n
            file write `fh' "gsize legend_key_gap 1.55" _n
            file write `fh' "gsize legend_colgap 3.0" _n
            file write `fh' "gsize legend_col_gap 3.0" _n
            file write `fh' "gsize axis_title_gap 0.75" _n
        }
        else if "`style'" == "square" {
            file write `fh' "graphsize x 4.20" _n
            file write `fh' "graphsize y 4.20" _n
            file write `fh' "gsize axis_title_gap 0.72" _n
        }
        else if "`style'" == "slides" {
            file write `fh' "graphsize x 7.20" _n
            file write `fh' "graphsize y 4.50" _n
            file write `fh' "gsize heading 4.30" _n
            file write `fh' "gsize axis_title 3.90" _n
            file write `fh' "gsize tick_label 3.65" _n
            file write `fh' "gsize key_label 3.72" _n
            file write `fh' "gsize legend_key_xsize 8.2" _n
            file write `fh' "gsize legend_key_ysize 3.20" _n
            file write `fh' "linewidth p1line 0.65" _n
            file write `fh' "linewidth p2line 0.52" _n
            file write `fh' "linewidth p3line 0.52" _n
            file write `fh' "linewidth p4line 0.54" _n
            file write `fh' `"margin twoway "1.0 4.2 1.2 1.2""' _n
        }

        * --- Spine mode ---
        if "`spines'" == "box" {
            file write `fh' `"color plotregion_line "17 24 39""' _n
            file write `fh' "linestyle plotregion solid" _n
            file write `fh' "linewidth plotregion 0.24" _n
            file write `fh' "yesno draw_major_vgrid no" _n
            file write `fh' "yesno draw_major_hgrid no" _n
        }

        * --- Palette definitions (8 audited distinct palettes; minCR >= 3.17) ---
        local hist_idx = 3
        local hist_fill ""
        local hist_rim  ""
        local ci_anchor ""
        if "`palette'" == "classic" {
            local hist_idx = 3
            local hist_fill "74 138 192"
            local hist_rim  "48 94 134"
            local c1  "22 62 108"
            local c2  "168 62 43"
            local c3  "54 118 172"
            local c4  "126 138 152"
            local c5  "172 114 42"
            local c6  "46 102 108"
            local c7  "104 82 114"
            local c8  "74 108 88"
            local c9  "148 76 74"
            local c10 "148 124 82"
            local c11 "74 102 146"
            local c12 "56 70 88"
        }
        else if "`palette'" == "cblind" {
            local hist_idx = 5
            local hist_fill "136 114 178"
            local hist_rim  "90 72 126"
            local c1  "0 104 176"
            local c2  "213 94 0"
            local c3  "0 158 115"
            local c4  "48 58 70"
            local c5  "186 70 138"
            local c6  "178 120 0"
            local c7  "52 138 192"
            local c8  "42 54 118"
            local c9  "156 56 14"
            local c10 "114 126 140"
            local c11 "24 112 142"
            local c12 "126 44 86"
            local ci_anchor `"`c4'"'
        }
        else if "`palette'" == "forest" {
            local hist_idx = 1
            local hist_fill "92 142 112"
            local hist_rim  "58 96 74"
            local c1  "16 106 62"
            local c2  "174 96 20"
            local c3  "36 92 152"
            local c4  "124 134 144"
            local c5  "124 46 78"
            local c6  "32 124 102"
            local c7  "104 118 52"
            local c8  "158 84 62"
            local c9  "66 108 92"
            local c10 "146 118 54"
            local c11 "78 122 82"
            local c12 "42 62 56"
        }
        else if "`palette'" == "arctic" {
            local hist_idx = 1
            local hist_fill "64 162 192"
            local hist_rim  "40 110 134"
            local c1  "18 134 168"
            local c2  "66 78 98"
            local c3  "198 42 70"
            local c4  "132 146 164"
            local c5  "22 52 108"
            local c6  "88 130 126"
            local c7  "116 74 132"
            local c8  "58 108 146"
            local c9  "144 50 66"
            local c10 "146 126 88"
            local c11 "26 98 110"
            local c12 "44 82 106"
        }
        else if "`palette'" == "sienna" {
            local hist_idx = 3
            local hist_fill "62 134 144"
            local hist_rim  "38 90 98"
            local c1  "176 70 20"
            local c2  "132 124 116"
            local c3  "18 92 104"
            local c4  "74 48 36"
            local c5  "184 132 10"
            local c6  "108 118 46"
            local c7  "144 56 50"
            local c8  "46 108 112"
            local c9  "184 92 62"
            local c10 "136 92 42"
            local c11 "64 54 50"
            local c12 "114 58 44"
            local ci_anchor "196 156 88"
        }
        else if "`palette'" == "scarlet" {
            local hist_idx = 3
            local hist_fill "98 110 126"
            local hist_rim  "62 72 86"
            local c1  "204 24 48"
            local c2  "74 124 172"
            local c3  "26 32 42"
            local c4  "134 142 152"
            local c5  "66 132 184"
            local c6  "48 114 118"
            local c7  "206 86 58"
            local c8  "74 88 106"
            local c9  "132 32 48"
            local c10 "102 118 134"
            local c11 "46 72 104"
            local c12 "52 58 70"
            local ci_anchor `"`c4'"'
        }
        else if "`palette'" == "burgundy" {
            local hist_idx = 6
            local hist_fill "182 130 146"
            local hist_rim  "126 84 98"
            local c1  "122 42 68"
            local c2  "104 114 126"
            local c3  "114 80 142"
            local c4  "46 42 64"
            local c5  "174 132 84"
            local c6  "173 118 134"
            local c7  "52 114 126"
            local c8  "136 144 152"
            local c9  "156 132 114"
            local c10 "125 137 147"
            local c11 "140 96 120"
            local c12 "96 54 74"
            local ci_anchor `"`c3'"'
        }
        else if "`palette'" == "mono" {
            local hist_idx = 3
            local hist_fill "152 160 170"
            local hist_rim  "100 108 118"
            local c1  "17 24 39"
            local c2  "94 104 116"
            local c3  "122 132 144"
            local c4  "42 52 66"
            local c5  "68 78 92"
            local c6  "110 120 132"
            local c7  "30 40 54"
            local c8  "82 92 106"
            local c9  "54 64 78"
            local c10 "128 136 146"
            local c11 "36 46 60"
            local c12 "102 112 124"
        }

        local lp1  "solid"
        local lp2  "2.8 0.95 .65 0.95"
        local lp3  "2.2 1.25"
        local lp4  "1.20 0.90"
        local lp5  ".35 .95"
        local lp6  "2.6 1.05 .65 1.05 .65 1.05"
        local lp7  "3.6 1.25"
        local lp8  "0.85 0.85"
        local lp9  "3.4 1.05 .90 1.05"
        local lp10 "1.6 1.05"
        local lp11 "3.2 0.95 .70 0.95 .70 0.95"
        local lp12 "2.0 1.5"
        local lp13 "solid"
        local lp14 "2.8 0.95 .65 0.95"
        local lp15 "2.2 1.25"

        local lw1  "0.56"
        local lw2  "0.50"
        local lw3  "0.52"
        local lw4  "0.50"
        local lw5  "0.68"
        local lw6  "0.46"
        local lw7  "0.46"
        local lw8  "0.48"
        local lw9  "0.46"
        local lw10 "0.46"
        local lw11 "0.46"
        local lw12 "0.46"
        local lw13 "0.50"
        local lw14 "0.50"
        local lw15 "0.52"

        * Write all 15 series colors with crisp 3D translucent jewels & white pie dividers
        file write `fh' "linewidth pie 0.90" _n
        file write `fh' "linestyle pie_lines pie" _n
        file write `fh' "linepattern pie solid" _n
        file write `fh' "alignstroke pie center" _n
        file write `fh' `"color pieline "255 255 255""' _n
        file write `fh' `"color p "`c1'""' _n
        forvalues j = 1/15 {
            local idx = mod(`j' - 1, 12) + 1
            local cj `"`c`idx''"'
            _figset_mix_rgb mf "`cj'" 255 0.22
            _figset_mix_rgb mr "`cj'" 0   0.22
            _figset_hsl_rgb bx "`cj'" "`palette'" "bar"
            _figset_hsl_rgb pf "`cj'" "`palette'" "pie"
            _figset_hsl_rgb af "`cj'" "`palette'" "area"
            file write `fh' `"color p`j' "`cj'""' _n
            file write `fh' `"color p`j'line "`cj'""' _n
            file write `fh' `"color p`j'lineplot "`cj'""' _n
            if `"`lp`j''"' == "solid" {
                file write `fh' "linepattern p`j'line solid" _n
                file write `fh' "linepattern p`j'lineplot solid" _n
            }
            else {
                file write `fh' `"linepattern p`j'line "`lp`j''""' _n
                file write `fh' `"linepattern p`j'lineplot "`lp`j''""' _n
            }
            file write `fh' "linewidth p`j'line `lw`j''" _n
            file write `fh' "linewidth p`j'lineplot `lw`j''" _n
            if "`markstyle'" == "clean" {
                file write `fh' `"color p`j'markfill "255 255 255%96""' _n
                file write `fh' `"color p`j'markline "`cj'""' _n
                file write `fh' "linewidth p`j'mark 0.44" _n
                file write `fh' "symbolsize p`j' 1.24" _n
            }
            else {
                file write `fh' `"color p`j'markfill "`mf'%74""' _n
                file write `fh' `"color p`j'markline "`mr'%96""' _n
                file write `fh' "linewidth p`j'mark 0.35" _n
            }
            file write `fh' `"color p`j'box "`bx'%82""' _n
            file write `fh' `"color p`j'pie "`pf'""' _n
            file write `fh' `"color p`j'area "`af'%25""' _n
            file write `fh' `"color p`j'arealine "`cj'""' _n
            file write `fh' "linewidth p`j'area 0.46" _n
            file write `fh' "linepattern p`j'area solid" _n
        }
        if "`markstyle'" == "clean" {
            file write `fh' `"color pmarkfill "255 255 255%96""' _n
            file write `fh' `"color pmarkline "`c1'""' _n
            file write `fh' "linewidth pmark 0.44" _n
            file write `fh' "symbolsize p 1.24" _n
        }
        else {
            file write `fh' "linewidth pmark 0.35" _n
        }

        * Bar colors: continuous smooth mono ladder, crisp categorical default, or 1-4 chromatic ladder
        if "`barstyle'" == "categorical" {
            _figset_hsl_rgb bf1 "`c1'" "`palette'" "bar"
            _figset_mix_rgb br1 "`bf1'" 0 0.30
            file write `fh' `"color pbar "`bf1'%86""' _n
            file write `fh' `"color pbarline "`br1'%94""' _n
            forvalues j = 1/15 {
                local idx = mod(`j' - 1, 12) + 1
                local cj `"`c`idx''"'
                _figset_hsl_rgb bf "`cj'" "`palette'" "bar"
                _figset_mix_rgb br "`bf'" 0 0.30
                file write `fh' `"color p`j'bar "`bf'%86""' _n
                file write `fh' `"color p`j'barline "`br'%94""' _n
            }
        }
        else if "`palette'" == "mono" {
            forvalues j = 1/15 {
                _figset_ladder_rgb lbf "`c1'" "mono" `j'
                _figset_mix_rgb lbr "`lbf'" 0 0.45
                if `j' == 1 {
                    file write `fh' `"color pbar "`lbf'%88""' _n
                    file write `fh' `"color pbarline "`lbr'%95""' _n
                }
                file write `fh' `"color p`j'bar "`lbf'%88""' _n
                file write `fh' `"color p`j'barline "`lbr'%94""' _n
            }
        }
        else {
            local b_a1 = 95
            local b_a2 = 94
            local b_a3 = 92
            local b_a4 = 92
            forvalues j = 1/4 {
                _figset_ladder_rgb lbf "`c1'" "`palette'" `j'
                _figset_mix_rgb lbr "`lbf'" 0 0.45
                if `j' == 1 {
                    file write `fh' `"color pbar "`lbf'%86""' _n
                    file write `fh' `"color pbarline "`lbr'%95""' _n
                }
                file write `fh' `"color p`j'bar "`lbf'%86""' _n
                file write `fh' `"color p`j'barline "`lbr'%`b_a`j''""' _n
            }
            forvalues j = 5/15 {
                local idx = mod(`j' - 1, 12) + 1
                local cj `"`c`idx''"'
                _figset_hsl_rgb bf "`cj'" "`palette'" "bar"
                _figset_mix_rgb br "`bf'" 0 0.30
                file write `fh' `"color p`j'bar "`bf'%86""' _n
                file write `fh' `"color p`j'barline "`br'%94""' _n
            }
        }

        if `"`ci_anchor'"' == "" {
            local ci_anchor `"`c1'"'
        }
        if `"`hist_fill'"' != "" & `"`hist_rim'"' != "" {
            local hfill `"`hist_fill'"'
            local hline `"`hist_rim'"'
        }
        else {
            local chist `"`c`hist_idx''"'
            _figset_hsl_rgb hfill "`chist'" "`palette'" "hist"
            _figset_mix_rgb hline "`hfill'" 0 0.32
        }
        _figset_mix_rgb cbeg  "`c1'"    255 0.84
        _figset_mix_rgb cibg  "`ci_anchor'" 210 0.62
        _figset_mix_rgb cie   "`ci_anchor'" 195 0.55
        _figset_mix_rgb cibg2 "`c2'"    215 0.55
        _figset_mix_rgb cie2  "`c2'"    200 0.50
        file write `fh' `"intensity box full"' _n
        file write `fh' `"color pboxline "17 24 39""' _n
        file write `fh' `"linewidth pbox 0.30"' _n
        file write `fh' `"color ci_area "`cibg'%35""' _n
        file write `fh' `"color ci_arealine "`cie'%70""' _n
        file write `fh' "linewidth ci_area 0.24" _n
        file write `fh' "linepattern ci_area solid" _n
        file write `fh' `"color histogram "`hfill'%68""' _n
        file write `fh' `"color histogram_line "`hline'%94""' _n
        if "`histstyle'" == "crisp" {
            file write `fh' "linewidth histogram 0.12" _n
            file write `fh' "linewidth pbar 0.14" _n
            forvalues j = 1/15 {
                file write `fh' "linewidth p`j'bar 0.14" _n
            }
        }
        else {
            file write `fh' "linewidth histogram 0.40" _n
        }
        file write `fh' "alignstroke histogram inside" _n
        file write `fh' `"color ci2_area "`cibg2'%30""' _n
        file write `fh' `"color ci2_arealine "`cie2'%60""' _n
        file write `fh' "linewidth ci2_area 0.24" _n
        file write `fh' "linepattern ci2_area solid" _n
        file write `fh' `"color ci2_line "`c2'""' _n
        file write `fh' `"color ci2_symbol "`c2'""' _n
        file write `fh' `"color contour_begin "`cbeg'""' _n
        file write `fh' `"color contour_end "`c1'""' _n
        file close `fh'
    }

    * Ensure Stata actually resolves this generated scheme on adopath (immune to prefix substrings)
    capture findfile "scheme-`sname'.scheme"
    if _rc != 0 {
        quietly adopath ++ "`tmpdir'"
    }

    set scheme `sname'
end

program define _figset_mix_rgb
    args outmac rgb target frac
    tokenize "`rgb'"
    local r = round(`1' * (1 - `frac') + `target' * `frac')
    local g = round(`2' * (1 - `frac') + `target' * `frac')
    local b = round(`3' * (1 - `frac') + `target' * `frac')
    c_local `outmac' "`r' `g' `b'"
end

program define _figset_hsl_rgb
    args outmac rgb palname mode
    tokenize "`rgb'"
    local R = `1'
    local G = `2'
    local B = `3'
    local r = `R' / 255
    local g = `G' / 255
    local b = `B' / 255
    local cmax = max(`R', `G', `B')
    local cmin = min(`R', `G', `B')
    local chroma = `cmax' - `cmin'
    local vmax = `cmax' / 255
    local vmin = `cmin' / 255
    local d = `vmax' - `vmin'
    local l = (`vmax' + `vmin') / 2

    if `d' <= 1e-9 {
        local h = 0
        local s = 0
    }
    else {
        local s = cond(`l' <= 0.5, `d' / (`vmax' + `vmin'), `d' / (2 - `vmax' - `vmin'))
        if `cmax' == `R' {
            local h = (`g' - `b') / `d' + cond(`g' < `b', 6, 0)
        }
        else if `cmax' == `G' {
            local h = (`b' - `r') / `d' + 2
        }
        else {
            local h = (`r' - `g') / `d' + 4
        }
        local h = `h' / 6
    }

    if "`palname'" == "mono" {
        if "`mode'" == "area" {
            local l_new = 0.42 + 0.42 * `l'
            local s_new = min(0.11, `s')
        }
        else if "`mode'" == "hist" {
            local l_new = 0.56
            local s_new = min(0.12, `s')
        }
        else if "`mode'" == "bar" {
            local l_new = min(0.84, max(0.34, 0.26 + 0.96 * `l'))
            local s_new = min(0.11, `s' * 0.80)
        }
        else {
            local l_new = min(0.78, max(0.53, 0.46 + 0.60 * `l'))
            local s_new = min(0.11, `s' * 0.80)
        }
    }
    else if "`palname'" == "burgundy" {
        if `chroma' <= 32 {
            if "`mode'" == "area" {
                local l_new = min(0.79, max(0.58, 0.48 + 0.56 * `l'))
                local s_new = min(0.14, `s' * 0.85)
            }
            else if "`mode'" == "hist" {
                local l_new = 0.62
                local s_new = min(0.16, max(`s', 0.10))
            }
            else if "`mode'" == "bar" {
                local l_new = min(0.79, max(0.58, 0.48 + 0.52 * `l'))
                local s_new = min(0.14, `s' * 0.85)
            }
            else {
                local l_new = min(0.80, max(0.61, 0.52 + 0.48 * `l'))
                local s_new = min(0.14, `s' * 0.85)
            }
        }
        else {
            if "`mode'" == "area" {
                local l_new = min(0.76, max(0.46, 0.30 + 0.76 * `l'))
                local s_new = min(0.48, max(`s' * 1.04, 0.30))
            }
            else if "`mode'" == "hist" {
                local l_new = 0.61
                local s_new = min(0.40, max(`s' * 1.08, 0.30))
            }
            else if "`mode'" == "bar" {
                local l_new = min(0.77, max(0.42, 0.18 + 0.98 * `l'))
                local s_new = min(0.48, max(`s' * 1.05, 0.30))
            }
            else {
                local l_new = min(0.79, max(0.48, 0.25 + 0.90 * `l'))
                local s_new = min(0.48, max(`s' * 1.05, 0.30))
            }
        }
    }
    else if `chroma' <= 32 {
        if "`mode'" == "area" {
            local l_new = min(0.74, max(0.46, 0.36 + 0.65 * `l'))
            local s_new = min(0.16, `s' * 0.70)
        }
        else if "`mode'" == "hist" {
            local l_new = 0.54
            local s_new = min(0.18, `s' * 0.75)
        }
        else if "`mode'" == "bar" {
            local l_new = min(0.76, max(0.36, 0.26 + 0.85 * `l'))
            local s_new = min(0.16, `s' * 0.70)
        }
        else {
            local l_new = min(0.76, max(0.52, 0.42 + 0.62 * `l'))
            local s_new = min(0.16, `s' * 0.70)
        }
    }
    else if "`palname'" == "cblind" {
        if "`mode'" == "area" {
            local l_new = min(0.66, max(0.46, 0.42 + 0.45 * `l'))
            local s_new = min(0.82, max(`s' * 1.05, 0.58))
        }
        else if "`mode'" == "hist" {
            local l_new = 0.52
            local s_new = min(0.76, max(`s', 0.58))
        }
        else if "`mode'" == "bar" {
            local l_new = min(0.74, max(0.42, 0.30 + 0.80 * `l'))
            local s_new = min(0.76, max(`s' * 1.02, 0.54))
        }
        else {
            local l_new = min(0.75, max(0.52, 0.42 + 0.62 * `l'))
            local s_new = min(0.76, max(`s' * 1.02, 0.54))
        }
    }
    else if "`palname'" == "arctic" {
        if "`mode'" == "area" {
            local l_new = min(0.68, max(0.44, 0.36 + 0.60 * `l'))
            local s_new = min(0.62, max(`s', 0.44))
        }
        else if "`mode'" == "hist" {
            local l_new = 0.56
            local s_new = min(0.58, max(`s', 0.46))
        }
        else if "`mode'" == "bar" {
            local l_new = min(0.72, max(0.42, 0.32 + 0.75 * `l'))
            local s_new = min(0.64, max(`s' * 0.98, 0.40))
        }
        else {
            local l_new = min(0.74, max(0.52, 0.42 + 0.58 * `l'))
            local s_new = min(0.64, max(`s' * 0.98, 0.40))
        }
    }
    else if inlist("`palname'", "sienna", "scarlet") {
        if "`mode'" == "area" {
            local l_new = min(0.64, max(0.44, 0.38 + 0.50 * `l'))
            local s_new = min(0.68, max(`s', 0.46))
        }
        else if "`mode'" == "hist" {
            local l_new = 0.48
            local s_new = min(0.66, max(`s', 0.48))
        }
        else if "`mode'" == "bar" {
            local l_new = min(0.66, max(0.42, 0.36 + 0.56 * `l'))
            local s_new = min(0.66, max(`s' * 0.96, 0.44))
        }
        else {
            local l_new = min(0.72, max(0.52, 0.44 + 0.48 * `l'))
            local s_new = min(0.64, max(`s' * 0.96, 0.42))
        }
    }
    else {
        if "`mode'" == "area" {
            local l_new = min(0.64, max(0.44, 0.38 + 0.50 * `l'))
            local s_new = min(0.62, max(`s' * 0.95, 0.40))
        }
        else if "`mode'" == "hist" {
            local l_new = 0.50
            local s_new = min(0.62, max(`s', 0.46))
        }
        else if "`mode'" == "bar" {
            local l_new = min(0.68, max(0.44, 0.36 + 0.58 * `l'))
            local s_new = min(0.56, max(`s' * 0.92, 0.36))
        }
        else {
            local l_new = min(0.73, max(0.52, 0.44 + 0.52 * `l'))
            local s_new = min(0.54, max(`s' * 0.92, 0.36))
        }
    }
    local l_new = max(0.12, min(0.92, `l_new'))
    local s_new = max(0.00, min(0.95, `s_new'))

    _figset_hsl2rgb out_rgb `h' `s_new' `l_new'
    c_local `outmac' "`out_rgb'"
end

program define _figset_ladder_rgb
    args outmac c1 palname step
    tokenize "`c1'"
    local R = `1'
    local G = `2'
    local B = `3'
    local r = `R' / 255
    local g = `G' / 255
    local b = `B' / 255
    local cmax = max(`R', `G', `B')
    local cmin = min(`R', `G', `B')
    local chroma = `cmax' - `cmin'
    local vmax = `cmax' / 255
    local vmin = `cmin' / 255
    local d = `vmax' - `vmin'
    local l = (`vmax' + `vmin') / 2

    if `d' <= 1e-9 {
        local h = 0
        local s = 0
    }
    else {
        local s = cond(`l' <= 0.5, `d' / (`vmax' + `vmin'), `d' / (2 - `vmax' - `vmin'))
        if `cmax' == `R'      local h = (`g' - `b') / `d' + cond(`g' < `b', 6, 0)
        else if `cmax' == `G' local h = (`b' - `r') / `d' + 2
        else                  local h = (`r' - `g') / `d' + 4
        local h = `h' / 6
    }

    if "`palname'" == "mono" | `chroma' <= 26 {
        local mod9 = mod(`step' - 1, 9)
        local l_step = 0.34 + `mod9' * 0.056
        local s_step = min(0.11 - `mod9' * 0.006, `s')
    }
    else {
        local base_s = min(0.54, max(`s' * 0.86, 0.42))
        local l_step = 0.46 + (`step' - 1) * 0.095
        local mult = 1.0 - (`step' - 1) * 0.065
        local s_step = min(0.54, `base_s' * `mult')
    }

    _figset_hsl2rgb out_rgb `h' `s_step' `l_step'
    c_local `outmac' "`out_rgb'"
end

program define _figset_hsl2rgb
    args outmac h s_new l_new
    if `s_new' <= 1e-9 {
        local nr = `l_new'
        local ng = `l_new'
        local nb = `l_new'
    }
    else {
        local q = cond(`l_new' < 0.5, `l_new' * (1 + `s_new'), `l_new' + `s_new' - `l_new' * `s_new')
        local p = 2 * `l_new' - `q'
        foreach chan in r g b {
            if "`chan'" == "r"      local t = `h' + 1/3
            else if "`chan'" == "g" local t = `h'
            else                    local t = `h' - 1/3
            if `t' < 0 local t = `t' + 1
            if `t' > 1 local t = `t' - 1
            if `t' < 1/6      local n`chan' = `p' + (`q' - `p') * 6 * `t'
            else if `t' < 1/2 local n`chan' = `q'
            else if `t' < 2/3 local n`chan' = `p' + (`q' - `p') * (2/3 - `t') * 6
            else              local n`chan' = `p'
        }
    }
    local pr = round(`nr' * 255)
    local pg = round(`ng' * 255)
    local pb = round(`nb' * 255)
    c_local `outmac' "`pr' `pg' `pb'"
end

* =============================================================================
* Helper 4: Same-source multi-format export + DPI math + Windows B&W print check
* =============================================================================
program define _figset_export_graph
    args grname stem formats dpi bwcheck

    local xinch = 5.55
    capture local xinch = `.`grname'.style.declared_xsize.val'
    if `xinch' == . | `xinch' <= 0 local xinch = 5.55
    local px = round(`xinch' * `dpi')

    local stemclean : subinstr local stem "\" "/" , all
    local stemclean = ustrregexra(`"`stemclean'"', "(?i)\.(png|pdf|svg|eps)$", "", 1)

    local has_png = 0
    foreach fmt of local formats {
        local fmtl = lower(trim("`fmt'"))
        if "`fmtl'" == "png" {
            quietly graph export "`stemclean'.png", name(`grname') width(`px') replace
            local has_png = 1
            di as text "  -> Exported PNG (`px'px @ `dpi' DPI): " as result "`stemclean'.png"
        }
        else if inlist("`fmtl'", "pdf", "svg", "eps") {
            quietly graph export "`stemclean'.`fmtl'", name(`grname') replace
            di as text "  -> Exported " upper("`fmtl'") ": " as result "`stemclean'.`fmtl'"
        }
    }

    if "`bwcheck'" != "" {
        if `has_png' != 1 {
            di as text "  (Note: bwcheck skipped because png is not in formats())"
        }
        else if "`c(os)'" == "Windows" {
            local tmpd "`c(tmpdir)'"
            local tmpd : subinstr local tmpd "\" "/" , all
            if substr("`tmpd'", -1, 1) == "/" {
                local tmpd = substr("`tmpd'", 1, strlen("`tmpd'") - 1)
            }
            local ps1 "`tmpd'/_figset_bw.ps1"
            capture erase "`ps1'"
            capture erase "`stemclean'_bw.png"
            mata: _figset_write_bw_ps1(st_local("ps1"))
            capture quietly shell powershell -NonInteractive -InputFormat None -NoProfile -ExecutionPolicy Bypass -File "`ps1'" "`stemclean'.png" "`stemclean'_bw.png"
            capture confirm file "`stemclean'_bw.png"
            if _rc == 0 {
                di as text "  -> Exported B&W print check: " as result "`stemclean'_bw.png"
            }
            else {
                di as text "  (Note: bwcheck skipped or blocked by shell permissions)"
            }
        }
        else {
            di as text "  (Note: bwcheck grayscale helper requires Windows System.Drawing)"
        }
    }
end

* =============================================================================
* Helper 5: Pure Stata textbox enumerator calling Mata mixed-font splitter
* =============================================================================
program define _figset_apply_mixed
    args grname cnfont enfont mathit

    foreach p in title subtitle yaxis1.title yaxis2.title xaxis1.title xaxis2.title ///
        b1title l1title r1title t1title note caption plotregion1.title plotregion1.subtitle {
        local isbold = inlist("`p'", "title", "subtitle", "plotregion1.title", "plotregion1.subtitle")
        _figset_rewrite_tb "`grname'" "`p'" `"`cnfont'"' `"`enfont'"' `isbold' `mathit'
    }

    foreach byax in plotregion1.xaxis1 plotregion1.yaxis1 {
        local nby = 0
        capture local nby = 0`.`grname'.`byax'.arrnels'
        forvalues k = 1/`nby' {
            _figset_rewrite_tb "`grname'" "`byax'[`k'].title" `"`cnfont'"' `"`enfont'"' 0 `mathit'
        }
    }

    local ldraw ""
    capture local ldraw "`.`grname'.legend.draw_view.istrue'"
    if "`ldraw'" == "1" {
        local nkeys = 0
        capture local nkeys = 0`.`grname'.legend.plotregion1.label.arrnels'
        if `nkeys' >= 1 {
            forvalues i = 1/`nkeys' {
                _figset_rewrite_tb "`grname'" "legend.plotregion1.label[`i']" `"`cnfont'"' `"`enfont'"' 0 `mathit'
            }
        }
    }
end

program define _figset_rewrite_tb
    args grname gpath cnfont enfont isbold mathit
    local drawn ""
    capture local drawn "`.`grname'.`gpath'.draw_view.istrue'"
    if "`drawn'" != "1" exit
    local nlines = 0
    capture local nlines = 0`.`grname'.`gpath'.text.arrnels'
    if `nlines' < 1 exit
    local raw ""
    capture local raw `"`.`grname'.`gpath'.text[1]'"'
    if strtrim(`"`raw'"') == "" exit
    local rep ""
    mata: st_local("rep", _figset_split_mixed(st_local("raw"), st_local("cnfont"), st_local("enfont"), `isbold', `mathit'))
    if `"`rep'"' != "" {
        capture quietly gr_edit .`gpath'.text = {}
        capture quietly gr_edit .`gpath'.text.Arrpush `"`rep'"'
    }
end

* =============================================================================
* Mata Helpers: Mixed CJK + ASCII/Greek/Math Font Splitter
* =============================================================================
mata:

string scalar _figset_strip_smcl(string scalar s)
{
    string scalar out, ch, rest, tag
    real scalar n, i, col_pos, close_pos, top
    real rowvector keep_stack

    out = ""
    n = strlen(s)
    keep_stack = J(1, 0, 0)
    i = 1
    while (i <= n) {
        ch = substr(s, i, 1)
        if (ch == "{") {
            rest = substr(s, i + 1, .)
            if (substr(rest, 1, 1) == "&") {
                close_pos = strpos(rest, "}")
                if (close_pos > 1) {
                    out = out + "?"
                    i = i + 1 + close_pos
                    continue
                }
            }
            col_pos = strpos(rest, ":")
            if (col_pos > 1) {
                tag = substr(rest, 1, col_pos - 1)
                if (tag == "sup" | tag == "superscript" | tag == "sub" | tag == "subscript" | strpos(tag, "fontface") == 1 | tag == "bf" | tag == "it" | tag == "sf" | tag == "rm" | tag == "ul" | tag == "hline" | tag == "stSans" | tag == "stSerif" | tag == "stMono" | tag == "stSymbol") {
                    keep_stack = (keep_stack, 0)
                    i = i + 1 + col_pos
                    continue
                }
            }
            out = out + ch
            keep_stack = (keep_stack, 1)
            i = i + 1
        }
        else if (ch == "}" & cols(keep_stack) > 0) {
            top = keep_stack[cols(keep_stack)]
            keep_stack = (cols(keep_stack) > 1 ? keep_stack[1..(cols(keep_stack)-1)] : J(1, 0, 0))
            if (top == 1) out = out + "}"
            i = i + 1
        }
        else {
            out = out + ch
            i = i + 1
        }
    }
    return(out)
}

string scalar _figset_prep_mixed(string scalar s)
{
    string scalar out, ch, rest, tag, mapped
    real scalar n, i, col_pos, close_pos, top
    real rowvector keep_stack

    out = ""
    n = strlen(s)
    keep_stack = J(1, 0, 0)
    i = 1
    while (i <= n) {
        ch = substr(s, i, 1)
        if (ch == "{") {
            rest = substr(s, i + 1, .)
            if (substr(rest, 1, 1) == "&") {
                close_pos = strpos(rest, "}")
                if (close_pos > 1) {
                    out = out + substr(s, i, close_pos + 1)
                    i = i + 1 + close_pos
                    continue
                }
            }
            col_pos = strpos(rest, ":")
            if (col_pos > 1) {
                tag = substr(rest, 1, col_pos - 1)
                if (tag == "sup" | tag == "superscript" | tag == "sub" | tag == "subscript") {
                    mapped = (tag == "superscript" ? "sup" : (tag == "subscript" ? "sub" : tag))
                    out = out + "{" + mapped + ":"
                    keep_stack = (keep_stack, 1)
                    i = i + 1 + col_pos
                    continue
                }
                if (strpos(tag, "fontface") == 1 | tag == "bf" | tag == "it" | tag == "sf" | tag == "rm" | tag == "ul" | tag == "hline" | tag == "stSans" | tag == "stSerif" | tag == "stMono" | tag == "stSymbol") {
                    keep_stack = (keep_stack, 0)
                    i = i + 1 + col_pos
                    continue
                }
            }
            out = out + ch
            keep_stack = (keep_stack, 1)
            i = i + 1
        }
        else if (ch == "}" & cols(keep_stack) > 0) {
            top = keep_stack[cols(keep_stack)]
            keep_stack = (cols(keep_stack) > 1 ? keep_stack[1..(cols(keep_stack)-1)] : J(1, 0, 0))
            if (top == 1) out = out + "}"
            i = i + 1
        }
        else {
            out = out + ch
            i = i + 1
        }
    }
    return(out)
}

void _figset_split_asc_wide(string scalar raw)
{
    string scalar clean, asc
    real scalar nwide
    clean = _figset_strip_smcl(raw)
    asc = ustrregexra(clean, "[^\x00-\x7F]", "")
    nwide = ustrlen(clean) - ustrlen(asc)
    st_local("_fs_asc", asc)
    st_local("_fs_nwide", strofreal(nwide))
}

real scalar _figset_is_en_char(string scalar ch)
{
    real scalar blen, b1, b2, b3, cp
    blen = strlen(ch)
    if (blen == 1) return(1)
    if (blen == 2) {
        b1 = ascii(substr(ch, 1, 1))
        // Greek & Latin-1 math symbols (e.g. tau, alpha, beta, +-x)
        if (b1 >= 194 & b1 <= 207) return(1)
        return(0)
    }
    if (blen == 3) {
        b1 = ascii(substr(ch, 1, 1))
        b2 = ascii(substr(ch, 2, 1))
        b3 = ascii(substr(ch, 3, 1))
        cp = (b1 - 224)*4096 + (b2 - 128)*64 + (b3 - 128)
        // Minus, arrows, math operators (U+2190..U+22FF)
        if (cp >= 8592 & cp <= 9215) return(1)
        return(0)
    }
    return(0)
}

real scalar _figset_is_alpha_or_greek(string scalar ch)
{
    real scalar blen, b1
    blen = strlen(ch)
    if (blen == 1) {
        b1 = ascii(ch)
        if ((b1 >= 65 & b1 <= 90) | (b1 >= 97 & b1 <= 122)) return(1)
        return(0)
    }
    if (blen == 2) {
        b1 = ascii(substr(ch, 1, 1))
        if (b1 == 206 | b1 == 207) return(1)
    }
    return(0)
}

real scalar _figset_is_ascii_digit(string scalar ch)
{
    real scalar c
    if (strlen(ch) != 1) return(0)
    c = ascii(ch)
    return(c >= 48 & c <= 57)
}

string scalar _figset_apply_mathit(string scalar chunk, real scalar is_bold)
{
    string scalar res, ch, prevc, nextc
    real scalar i, n, is_al, prev_al, next_al, blen, is_pan
    res = ""
    n = ustrlen(chunk)
    for (i = 1; i <= n; i++) {
        ch = usubstr(chunk, i, 1)
        is_al = _figset_is_alpha_or_greek(ch)
        if (!is_al) {
            res = res + ch
        }
        else {
            blen = strlen(ch)
            if (blen == 2) {
                res = res + "{it:" + ch + "}"
            }
            else {
                prevc = (i > 1 ? usubstr(chunk, i - 1, 1) : "")
                nextc = (i < n ? usubstr(chunk, i + 1, 1) : "")
                is_pan = (is_bold == 1 & prevc == "(" & nextc == ")" & (ch == "a" | ch == "b" | ch == "c" | ch == "d" | ch == "e" | ch == "f" | ch == "g" | ch == "h"))
                prev_al = (prevc == "" ? 0 : (_figset_is_alpha_or_greek(prevc) | _figset_is_ascii_digit(prevc) | prevc == "%"))
                next_al = (nextc == "" ? 0 : (_figset_is_alpha_or_greek(nextc) | _figset_is_ascii_digit(nextc)))
                if (!is_pan & !prev_al & !next_al) {
                    res = res + "{it:" + ch + "}"
                }
                else {
                    res = res + ch
                }
            }
        }
    }
    return(res)
}

string scalar _figset_wrap_run(string scalar cur, real scalar cur_en, string scalar cnf_q, string scalar enf_q, real scalar is_bold, real scalar mathit)
{
    string scalar inner, ch
    real scalar j, m, depth, start, closep

    if (cur_en == 1) {
        if (mathit) {
            inner = ""
            m = ustrlen(cur)
            j = 1
            start = 1
            while (j <= m) {
                ch = usubstr(cur, j, 1)
                if (ch == "{") {
                    if (j > start) {
                        inner = inner + _figset_apply_mathit(usubstr(cur, start, j - start), is_bold)
                    }
                    depth = 1
                    closep = j + 1
                    while (closep <= m & depth > 0) {
                        if (usubstr(cur, closep, 1) == "{") depth = depth + 1
                        else if (usubstr(cur, closep, 1) == "}") depth = depth - 1
                        closep = closep + 1
                    }
                    inner = inner + usubstr(cur, j, closep - j)
                    j = closep
                    start = j
                    continue
                }
                j = j + 1
            }
            if (start <= m) {
                inner = inner + _figset_apply_mathit(usubstr(cur, start, m - start + 1), is_bold)
            }
        }
        else {
            inner = cur
        }
        if (is_bold) inner = "{bf:" + inner + "}"
        return("{fontface " + enf_q + ":" + inner + "}")
    }
    inner = (is_bold ? "{bf:" + cur + "}" : cur)
    return("{fontface " + cnf_q + ":" + inner + "}")
}

string scalar _figset_split_mixed(string scalar raw, string scalar cnfont, string scalar enfont, real scalar is_bold, real scalar mathit)
{
    string scalar clean, out, cur, ch, cnf_q, enf_q, tok
    real scalar i, n, cur_en, ch_en, depth, endp

    clean = _figset_prep_mixed(raw)
    if (strtrim(clean) == "") return(raw)

    cnf_q = (strpos(cnfont, " ") > 0 ? `"""' + cnfont + `"""' : cnfont)
    enf_q = (strpos(enfont, " ") > 0 ? `"""' + enfont + `"""' : enfont)

    out = ""
    cur = ""
    cur_en = -1
    n = ustrlen(clean)
    i = 1
    while (i <= n) {
        ch = usubstr(clean, i, 1)
        if (ch == "{") {
            depth = 1
            endp = i + 1
            while (endp <= n & depth > 0) {
                if (usubstr(clean, endp, 1) == "{") depth = depth + 1
                else if (usubstr(clean, endp, 1) == "}") depth = depth - 1
                endp = endp + 1
            }
            tok = usubstr(clean, i, endp - i)
            ch_en = 1
            if (cur_en == -1) {
                cur_en = ch_en
                cur = tok
            }
            else if (ch_en == cur_en) {
                cur = cur + tok
            }
            else {
                out = out + _figset_wrap_run(cur, cur_en, cnf_q, enf_q, is_bold, mathit)
                cur_en = ch_en
                cur = tok
            }
            i = endp
            continue
        }
        if (ch == " " & cur_en >= 0) {
            ch_en = cur_en
        }
        else {
            ch_en = _figset_is_en_char(ch)
        }
        if (cur_en == -1) {
            cur_en = ch_en
            cur = ch
        }
        else if (ch_en == cur_en) {
            cur = cur + ch
        }
        else {
            out = out + _figset_wrap_run(cur, cur_en, cnf_q, enf_q, is_bold, mathit)
            cur_en = ch_en
            cur = ch
        }
        i = i + 1
    }
    if (cur != "") {
        out = out + _figset_wrap_run(cur, cur_en, cnf_q, enf_q, is_bold, mathit)
    }
    return(out)
}

void _figset_write_bw_ps1(string scalar ps1)
{
    real scalar fh
    string scalar d
    d = char(36)
    fh = fopen(ps1, "w")
    fput(fh, "param([string]" + d + "s, [string]" + d + "d)")
    fput(fh, "if (-not [System.IO.Path]::IsPathRooted(" + d + "s)) { " + d + "s = Join-Path (Get-Location).Path " + d + "s }")
    fput(fh, "if (-not [System.IO.Path]::IsPathRooted(" + d + "d)) { " + d + "d = Join-Path (Get-Location).Path " + d + "d }")
    fput(fh, "Add-Type -AssemblyName System.Drawing")
    fput(fh, d + "i = [System.Drawing.Bitmap]::FromFile(" + d + "s)")
    fput(fh, d + "b = New-Object System.Drawing.Bitmap(" + d + "i.Width, " + d + "i.Height, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)")
    fput(fh, d + "g = [System.Drawing.Graphics]::FromImage(" + d + "b)")
    fput(fh, d + "m = New-Object System.Drawing.Imaging.ColorMatrix")
    fput(fh, d + "m.Matrix00=0.299; " + d + "m.Matrix01=0.299; " + d + "m.Matrix02=0.299")
    fput(fh, d + "m.Matrix10=0.587; " + d + "m.Matrix11=0.587; " + d + "m.Matrix12=0.587")
    fput(fh, d + "m.Matrix20=0.114; " + d + "m.Matrix21=0.114; " + d + "m.Matrix22=0.114")
    fput(fh, d + "a = New-Object System.Drawing.Imaging.ImageAttributes")
    fput(fh, d + "a.SetColorMatrix(" + d + "m)")
    fput(fh, d + "r = New-Object System.Drawing.Rectangle(0, 0, " + d + "i.Width, " + d + "i.Height)")
    fput(fh, d + "g.DrawImage(" + d + "i, " + d + "r, 0, 0, " + d + "i.Width, " + d + "i.Height, [System.Drawing.GraphicsUnit]::Pixel, " + d + "a)")
    fput(fh, d + "g.Dispose(); " + d + "a.Dispose(); " + d + "i.Dispose()")
    fput(fh, d + "b.Save(" + d + "d, [System.Drawing.Imaging.ImageFormat]::Png); " + d + "b.Dispose()")
    fclose(fh)
}

end
