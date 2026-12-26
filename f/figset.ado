*! version 3.2.0  figset: Academic & Social Science Publication Graphics Setup, Palettes, Polish, Subcommands & Diagnostics
* Works seamlessly with scheme-acadfig.scheme (default, AcadPub Suite) with zero external packages.
* Author: probmetrics (Stata 16.0+ pure Stata + Mata)

program define figset, rclass
    version 16.0

    * AP-15 / AP-18 / AP-19: Exact-spelling subcommand dispatcher (rejects ambiguous abbreviations!)
    gettoken _sub _subrest : 0, parse(" ,")
    if `"`_sub'"' != "" & `"`_sub'"' != "," {
        if `"`_sub'"' == "colors" {
            _figset_cmd_colors `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "set" {
            _figset_cmd_set `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "polish" {
            _figset_cmd_polish `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "export" {
            _figset_cmd_export `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "use" {
            _figset_cmd_use `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "query" {
            _figset_cmd_simple query `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "restore" {
            _figset_cmd_simple restore `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "reset" {
            _figset_cmd_simple reset `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "clearcache" {
            _figset_cmd_simple clearcache `_subrest'
            return add
            exit
        }
        else if `"`_sub'"' == "check" {
            _figset_cmd_check `_subrest'
            return add
            exit
        }
        else {
            di as error `"figset error: unrecognized or ambiguous subcommand "`_sub'"."'
            di as text  "  Valid subcommands (full spelling required): set, polish, export, use, query, restore, reset, clearcache, colors, check."
            exit 198
        }
    }

    syntax [, ///
        PRESET(string asis) ///
        STYLE(string asis) PALETTE(string asis) BARSTYLE(string asis) SPINES(string asis) ///
        MARKSTYLE(string asis) FILLSTYLE(string asis) HISTSTYLE(string asis) ///
        FONT(string asis) CNFONT(string asis) ENFONT(string asis) FONTSCOPE(string asis) ///
        EXPORTFORMATS(string asis) EXPORTDPI(string asis) ///
        POLISH PANELSTRIP FIXMARKERS BARBASE LEGENDCOLS(string asis) LEGENDPOS(string asis) ///
        XSIZE(string asis) YSIZE(string asis) ///
        TITLE(string asis) XTITLE(string asis) YTITLE(string asis) ///
        NAME(string asis) EXPORT(string asis) FORMATS(string asis) DPI(string asis) ///
        BWCHECK BUNDLESCHEME STRICT ///
        RESET RESTORE QUERY CLEARCACHE ///
        * ///
    ]

    * Parse paired on/off toggles explicitly from `options' so Stata's syntax
    * does not silently swallow no* forms into empty locals!
    local mathitalic   ""
    local nomathitalic ""
    local autolegend   ""
    local noautolegend ""
    local replace      ""
    local noreplace    ""
    if `"`options'"' != "" {
        local _rest `"`options'"'
        while strtrim(`"`_rest'"') != "" {
            gettoken _tok _rest : _rest
            if `"`_tok'"' == "mathitalic"        local mathitalic   "mathitalic"
            else if `"`_tok'"' == "nomathitalic" local nomathitalic "nomathitalic"
            else if `"`_tok'"' == "autolegend"   local autolegend   "autolegend"
            else if `"`_tok'"' == "noautolegend" local noautolegend "noautolegend"
            else if `"`_tok'"' == "replace"      local replace      "replace"
            else if `"`_tok'"' == "noreplace"    local noreplace    "noreplace"
            else {
                di as error `"option `_tok' not allowed"'
                exit 198
            }
        }
    }

    * =========================================================================
    * 1. Detect explicit option presence (distinguish omitted vs empty "")
    * =========================================================================
    local sup_preset     = (strlen(`"`preset'"') > 0)
    local sup_style      = (strlen(`"`style'"') > 0)
    local sup_palette    = (strlen(`"`palette'"') > 0)
    local sup_barstyle   = (strlen(`"`barstyle'"') > 0)
    local sup_spines     = (strlen(`"`spines'"') > 0)
    local sup_markstyle  = (strlen(`"`markstyle'"') > 0)
    local sup_fillstyle  = (strlen(`"`fillstyle'"') > 0)
    local sup_histstyle  = (strlen(`"`histstyle'"') > 0)
    local sup_font       = (strlen(`"`font'"') > 0)
    local sup_cnfont     = (strlen(`"`cnfont'"') > 0)
    local sup_enfont     = (strlen(`"`enfont'"') > 0)
    local sup_fontscope  = (strlen(`"`fontscope'"') > 0)
    local sup_legendcols = (strlen(`"`legendcols'"') > 0)
    local sup_legendpos  = (strlen(`"`legendpos'"') > 0)
    local sup_xsize      = (strlen(`"`xsize'"') > 0)
    local sup_ysize      = (strlen(`"`ysize'"') > 0)
    local sup_title      = (strlen(`"`title'"') > 0)
    local sup_xtitle     = (strlen(`"`xtitle'"') > 0)
    local sup_ytitle     = (strlen(`"`ytitle'"') > 0)
    local sup_name       = (strlen(`"`name'"') > 0)
    local sup_export     = (strlen(`"`export'"') > 0)
    local sup_formats    = (strlen(`"`formats'"') > 0)
    local sup_dpi        = (strlen(`"`dpi'"') > 0)
    local sup_expfmts    = (strlen(`"`exportformats'"') > 0)
    local sup_expdpi     = (strlen(`"`exportdpi'"') > 0)

    * Strip single outer quotes cleanly for scalar string options (NOT title/xtitle/ytitle)
    foreach opt in preset style palette barstyle spines markstyle fillstyle histstyle ///
                   font cnfont enfont fontscope exportformats exportdpi ///
                   legendcols legendpos xsize ysize ///
                   name export formats dpi {
        if `sup_`=cond("`opt'"=="exportformats","expfmts",cond("`opt'"=="exportdpi","expdpi","`opt'"))'' {
            _figset_strip_outer `opt' `"`opt'"' `"``opt''"'
        }
    }

    * Reject explicitly supplied empty/blank scalar options before any mutation
    foreach opt in preset style palette barstyle spines markstyle fillstyle histstyle ///
                   font cnfont enfont fontscope exportformats exportdpi ///
                   legendcols legendpos xsize ysize ///
                   name export formats dpi {
        local _sflag = `sup_`=cond("`opt'"=="exportformats","expfmts",cond("`opt'"=="exportdpi","expdpi","`opt'"))''
        if `_sflag' & strtrim(`"``opt''"') == "" {
            di as error "figset error: `opt'() cannot be empty."
            exit 198
        }
    }

    local has_query      = ("`query'" != "")
    local has_reset      = ("`reset'" != "")
    local has_restore    = ("`restore'" != "")
    local has_clearcache = ("`clearcache'" != "")
    local n_session      = `has_query' + `has_reset' + `has_restore' + `has_clearcache'

    local has_pre = (`sup_preset' | `sup_style' | `sup_palette' | `sup_barstyle' | `sup_spines' | `sup_markstyle' | `sup_fillstyle' | `sup_histstyle')
    local has_font_opt = (`sup_font' | `sup_cnfont' | `sup_enfont' | `sup_fontscope' | "`mathitalic'" != "" | "`nomathitalic'" != "")
    local has_exp_def  = (`sup_expfmts' | `sup_expdpi')
    local has_post_primary = ("`polish'" != "" | "`panelstrip'" != "" | "`fixmarkers'" != "" | "`barbase'" != "" ///
        | "`autolegend'" != "" | "`noautolegend'" != "" ///
        | `sup_legendcols' | `sup_legendpos' | `sup_xsize' | `sup_ysize' ///
        | `sup_title' | `sup_xtitle' | `sup_ytitle' | `sup_export')
    local has_post_mod = (`sup_name' | `sup_formats' | `sup_dpi' | "`replace'" != "" | "`noreplace'" != "" | "`bwcheck'" != "" | "`bundlescheme'" != "" | "`strict'" != "")

    * =========================================================================
    * 2. Upfront option exclusivity & value validation (ZERO state mutation!)
    * =========================================================================
    if `n_session' > 1 {
        di as error "figset error: query, reset, restore, and clearcache are mutually exclusive."
        exit 198
    }
    if `n_session' == 1 {
        if `has_pre' | `has_font_opt' | `has_exp_def' | `has_post_primary' | `has_post_mod' {
            di as error "figset error: query, reset, restore, and clearcache cannot be combined with other options."
            exit 198
        }
    }

    if "`mathitalic'" != "" & "`nomathitalic'" != "" {
        di as error "figset error: mathitalic and nomathitalic cannot be specified together."
        exit 198
    }
    if "`autolegend'" != "" & "`noautolegend'" != "" {
        di as error "figset error: autolegend and noautolegend cannot be specified together."
        exit 198
    }
    if "`replace'" != "" & "`noreplace'" != "" {
        di as error "figset error: replace and noreplace cannot be specified together."
        exit 198
    }
    if "`noautolegend'" != "" & (`sup_legendcols' | `sup_legendpos') {
        di as error "figset error: noautolegend conflicts with legendcols()/legendpos(); choose either to preserve manual layout or re-layout."
        exit 198
    }

    * Reject orphan post-plot modifiers without their governing action
    if !`sup_export' {
        if `sup_dpi' {
            di as error "figset error: dpi() requires export()."
            exit 198
        }
        if `sup_formats' {
            di as error "figset error: formats() requires export()."
            exit 198
        }
        if "`replace'" != "" | "`noreplace'" != "" {
            di as error "figset error: replace/noreplace requires export()."
            exit 198
        }
        if "`bundlescheme'" != "" {
            di as error "figset error: bundlescheme requires export() with gph in formats()."
            exit 198
        }
    }
    if `sup_name' & !`has_post_primary' {
        di as error "figset error: name() requires a post-plot action (e.g., polish, export(), title(), legendcols(), xsize())."
        exit 198
    }
    if "`strict'" != "" & !`has_post_primary' {
        di as error "figset error: strict requires a post-plot action."
        exit 198
    }
    if "`bwcheck'" != "" & !`sup_export' & !`has_post_primary' {
        di as error "figset error: bwcheck requires export() (with png in formats())."
        exit 198
    }

    * =========================================================================
    * 3. Session / utility modes (query, reset, restore, clearcache)
    * =========================================================================
    if `has_query' {
        local s_st  = cond("$FIGSET_STYLE"     != "", "$FIGSET_STYLE",     "default")
        local s_pa  = cond("$FIGSET_PALETTE"   != "", "$FIGSET_PALETTE",   "classic")
        local s_ba  = cond("$FIGSET_BARSTYLE"  != "", "$FIGSET_BARSTYLE",  "categorical")
        local s_sp  = cond("$FIGSET_SPINES"    != "", "$FIGSET_SPINES",    "open")
        local s_mk  = cond("$FIGSET_MARKSTYLE" != "", "$FIGSET_MARKSTYLE", "jewel")
        local s_fl  = cond("$FIGSET_FILLSTYLE" != "", "$FIGSET_FILLSTYLE", "default")
        local s_hi  = cond("$FIGSET_HISTSTYLE" != "", "$FIGSET_HISTSTYLE", "default")
        local s_fn  = cond("$FIGSET_FONT"      != "", "$FIGSET_FONT",      "default")
        local s_cn  = cond("$FIGSET_CNFONT"    != "", "$FIGSET_CNFONT",    "SimSun")
        local s_en  = cond("$FIGSET_ENFONT"    != "", "$FIGSET_ENFONT",    "Times New Roman")
        local s_mx  = cond("$FIGSET_MIXED"          != "", "$FIGSET_MIXED",          "0")
        local s_mi  = cond("$FIGSET_MATHIT"         != "", "$FIGSET_MATHIT",         "0")
        local s_fs  = cond("$FIGSET_FONTSCOPE"      != "", "$FIGSET_FONTSCOPE",      "titles")
        local s_ef  = cond("$FIGSET_EXPORT_FORMATS" != "", "$FIGSET_EXPORT_FORMATS", "png pdf")
        local s_ed  = cond("$FIGSET_EXPORT_DPI"     != "", "$FIGSET_EXPORT_DPI",     "450")
        local s_sv  = cond("$FIGSET_ORIG_SAVED" == "1", "yes (orig scheme=$FIGSET_ORIG_SCHEME)", "no")
        di as text "{hline 66}"
        di as result "figset current configuration"
        di as text "  Active scheme : " as result "`c(scheme)'"
        di as text "  Style         : " as result "`s_st'" as text "  (default | compact | wide | square | slides)"
        di as text "  Palette       : " as result "`s_pa'" as text "  (classic | cblind | forest | arctic | sienna | scarlet | burgundy | mono)"
        di as text "  Barstyle      : " as result "`s_ba'" as text "  (categorical | ladder | diverging | diverging_rev)"
        di as text "  Spines        : " as result "`s_sp'" as text "  (open | box)"
        di as text "  Markstyle     : " as result "`s_mk'" as text "  (jewel | clean | contrast)"
        di as text "  Fillstyle     : " as result "`s_fl'" as text "  (default | contrast)"
        di as text "  Histstyle     : " as result "`s_hi'" as text "  (default | crisp)"
        di as text "  Font          : " as result "`s_fn'" as text "  (CN=`s_cn', EN=`s_en', mixed=`s_mx', mathitalic=`s_mi', fontscope=`s_fs')"
        di as text "  Export default: " as result "formats(`s_ef') dpi(`s_ed')"
        di as text "  Restore state : " as result "`s_sv'"
        di as text "{hline 66}"
        return local mode           "query"
        return local scheme         "`c(scheme)'"
        return local style          "`s_st'"
        return local palette        "`s_pa'"
        return local barstyle       "`s_ba'"
        return local spines         "`s_sp'"
        return local markstyle      "`s_mk'"
        return local fillstyle      "`s_fl'"
        return local histstyle      "`s_hi'"
        return local font           "`s_fn'"
        return local fontscope      "`s_fs'"
        return local export_formats "`s_ef'"
        return scalar export_dpi    = real("`s_ed'")
        return scalar n_processed   = 0
        return scalar n_skipped     = 0
        return scalar n_failed      = 0
        exit
    }

    if `has_reset' {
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
        local dev_note "user device fonts untouched"
        if "$FIGSET_DEVFONT_TOUCHED" == "1" {
            _figset_restore_device_fonts
            local dev_note "session-modified device fonts restored"
        }
        global FIGSET_STYLE          "default"
        global FIGSET_PALETTE        "classic"
        global FIGSET_BARSTYLE       "categorical"
        global FIGSET_SPINES         "open"
        global FIGSET_MARKSTYLE      "jewel"
        global FIGSET_FILLSTYLE      "default"
        global FIGSET_HISTSTYLE      "default"
        global FIGSET_FONT           "default"
        global FIGSET_CNFONT         "SimSun"
        global FIGSET_ENFONT         "Times New Roman"
        global FIGSET_MIXED          "0"
        global FIGSET_MATHIT         "0"
        global FIGSET_FONTSCOPE      "titles"
        global FIGSET_EXPORT_FORMATS ""
        global FIGSET_EXPORT_DPI     ""
        di as result "figset: reset to built-in Stata `_rst_scm' scheme and factory globals (`dev_note')."
        return local mode    "reset"
        return local scheme  "`c(scheme)'"
        return local style   "default"
        return local palette "classic"
        return scalar n_processed = 0
        return scalar n_skipped   = 0
        return scalar n_failed    = 0
        exit
    }

    if `has_restore' {
        if "$FIGSET_ORIG_SAVED" != "1" {
            di as text "figset note: no saved pre-figset state found; nothing was changed."
            return local mode    "restore"
            return local scheme  "`c(scheme)'"
            return scalar restored    = 0
            return scalar n_processed = 0
            return scalar n_skipped   = 0
            return scalar n_failed    = 0
            exit
        }
        local orig_scm "$FIGSET_ORIG_SCHEME"
        local scm_restored = 0
        if "`orig_scm'" != "" {
            capture set scheme `orig_scm'
            if _rc == 0 {
                local scm_restored = 1
            }
            else {
                di as text "figset warning: could not restore original scheme `orig_scm' (rc=" _rc "); keeping `c(scheme)'."
            }
        }
        local dev_restored = 0
        if "$FIGSET_DEVFONT_TOUCHED" == "1" {
            _figset_restore_device_fonts
            local dev_restored = 1
        }
        local ado_removed = 0
        if "$FIGSET_CACHE_ADOPATH" != "" {
            capture quietly adopath - "$FIGSET_CACHE_ADOPATH"
            if _rc == 0 local ado_removed = 1
        }
        _figset_clear_globals
        di as result "figset: restored pre-figset session state (scheme=`c(scheme)', device_fonts_restored=`dev_restored', cache_adopath_removed=`ado_removed')."
        return local mode    "restore"
        return local scheme  "`c(scheme)'"
        return scalar restored              = 1
        return scalar scheme_restored       = `scm_restored'
        return scalar device_fonts_restored = `dev_restored'
        return scalar adopath_removed       = `ado_removed'
        return scalar n_processed           = 0
        return scalar n_skipped             = 0
        return scalar n_failed              = 0
        exit
    }

    if `has_clearcache' {
        _figset_clear_cache
        local nclr = r(n_cleared)
        local cdir `"`r(cache_dir)'"'
        di as result `"figset: cleared `nclr' verified cache file(s) in `cdir'."'
        return local mode      "clearcache"
        return local cache_dir `"`cdir'"'
        return local scheme    "`c(scheme)'"
        return scalar n_cleared   = `nclr'
        return scalar n_processed = `nclr'
        return scalar n_skipped   = 0
        return scalar n_failed    = 0
        exit
    }

    * =========================================================================
    * 4. Parse & validate numeric, enum, format, export & target options
    * =========================================================================
    local pure_bare = (!`has_pre' & !`has_post_primary' & !`has_font_opt' & !`has_exp_def' & !`has_post_mod')

    * AP-19: Validate preset() upfront and prepare expansion (explicit options always win!)
    local eff_preset ""
    local pr_style ""
    local pr_palette ""
    local pr_barstyle ""
    local pr_spines ""
    local pr_markstyle ""
    local pr_fillstyle ""
    local pr_histstyle ""
    local pr_font ""
    local pr_fontscope ""
    local pr_mathit ""
    local pr_expfmts ""
    local pr_expdpi ""
    if `sup_preset' {
        local eff_preset = lower(strtrim(`"`preset'"'))
        if "`eff_preset'" == "journal" {
            local pr_style     "default"
            local pr_palette   "classic"
            local pr_barstyle  "categorical"
            local pr_spines    "open"
            local pr_markstyle "jewel"
            local pr_fillstyle "default"
            local pr_histstyle "default"
            local pr_font      "arial_times"
            local pr_fontscope "titles"
            local pr_mathit    "1"
            local pr_expfmts   "png pdf"
            local pr_expdpi    "450"
        }
        else if "`eff_preset'" == "journal_cn" {
            local pr_style     "wide"
            local pr_palette   "classic"
            local pr_barstyle  "categorical"
            local pr_spines    "open"
            local pr_markstyle "jewel"
            local pr_fillstyle "default"
            local pr_histstyle "default"
            local pr_font      "simsun_times"
            local pr_fontscope "labels"
            local pr_mathit    "1"
            local pr_expfmts   "png pdf gph"
            local pr_expdpi    "320"
        }
        else if "`eff_preset'" == "slides" {
            local pr_style     "slides"
            local pr_palette   "classic"
            local pr_barstyle  "categorical"
            local pr_spines    "open"
            local pr_markstyle "jewel"
            local pr_fillstyle "default"
            local pr_histstyle "default"
            local pr_font      "arial_times"
            local pr_fontscope "titles"
            local pr_mathit    "0"
            local pr_expfmts   "png pdf"
            local pr_expdpi    "300"
        }
        else if "`eff_preset'" == "print" {
            local pr_style     "default"
            local pr_palette   "mono"
            local pr_barstyle  "ladder"
            local pr_spines    "open"
            local pr_markstyle "clean"
            local pr_fillstyle "default"
            local pr_histstyle "default"
            local pr_font      "default"
            local pr_fontscope "titles"
            local pr_mathit    "0"
            local pr_expfmts   "png pdf"
            local pr_expdpi    "450"
        }
        else if "`eff_preset'" == "contrast" {
            local pr_style     "default"
            local pr_palette   "classic"
            local pr_barstyle  "categorical"
            local pr_spines    "open"
            local pr_markstyle "contrast"
            local pr_fillstyle "contrast"
            local pr_histstyle "default"
            local pr_font      "default"
            local pr_fontscope "titles"
            local pr_mathit    "0"
            local pr_expfmts   "png pdf"
            local pr_expdpi    "450"
        }
        else {
            di as error "figset error: preset() must be one of: journal, journal_cn, slides, print, contrast."
            exit 198
        }
    }

    * AP-16: Validate explicit session export defaults upfront (zero state leak!)
    local expdef_fmts_clean ""
    if `sup_expfmts' {
        local _ef_raw `"`exportformats'"'
        local _ef_raw : subinstr local _ef_raw "," " ", all
        foreach fmt of local _ef_raw {
            local fmtl = lower(strtrim("`fmt'"))
            if "`fmtl'" == "" continue
            if !inlist("`fmtl'", "png", "pdf", "svg", "eps", "gph") {
                di as error "figset error: exportformats() may only include png, pdf, svg, eps, gph."
                exit 198
            }
            local already : list fmtl in expdef_fmts_clean
            if !`already' local expdef_fmts_clean "`expdef_fmts_clean' `fmtl'"
        }
        local expdef_fmts_clean = strtrim("`expdef_fmts_clean'")
        if "`expdef_fmts_clean'" == "" {
            di as error "figset error: exportformats() resolved to empty format list."
            exit 198
        }
    }
    local expdef_dpi_val = 0
    if `sup_expdpi' {
        local _edp = real(`"`exportdpi'"')
        if `_edp' == . | `_edp' != floor(`_edp') | `_edp' <= 0 {
            di as error "figset error: exportdpi() must be a positive integer."
            exit 198
        }
        local expdef_dpi_val = `_edp'
    }

    * Numeric post-plot options (parsed strictly from explicit string)
    local lcols_val = 0
    if `sup_legendcols' {
        local _lc = real(`"`legendcols'"')
        if `_lc' == . | `_lc' != floor(`_lc') | `_lc' <= 0 {
            di as error "figset error: legendcols() must be a positive integer."
            exit 198
        }
        local lcols_val = `_lc'
    }

    local xsz_val = 0
    if `sup_xsize' {
        local _xs = real(`"`xsize'"')
        if `_xs' == . | `_xs' <= 0 {
            di as error "figset error: xsize() must be a positive number."
            exit 198
        }
        local xsz_val = `_xs'
    }

    local ysz_val = 0
    if `sup_ysize' {
        local _ys = real(`"`ysize'"')
        if `_ys' == . | `_ys' <= 0 {
            di as error "figset error: ysize() must be a positive number."
            exit 198
        }
        local ysz_val = `_ys'
    }

    local sess_dpi_def = cond(`sup_expdpi', `expdef_dpi_val', cond(`sup_preset', real("`pr_expdpi'"), cond("$FIGSET_EXPORT_DPI" != "", real("$FIGSET_EXPORT_DPI"), 450)))
    if `sess_dpi_def' == . | `sess_dpi_def' <= 0 local sess_dpi_def = 450
    local dpi_val = `sess_dpi_def'
    if `sup_dpi' {
        local _dp = real(`"`dpi'"')
        if `_dp' == . | `_dp' != floor(`_dp') | `_dp' <= 0 {
            di as error "figset error: dpi() must be a positive integer."
            exit 198
        }
        local dpi_val = `_dp'
    }

    local posnum = 0
    if `sup_legendpos' {
        local lp = lower(strtrim(`"`legendpos'"'))
        if "`lp'" == "bottom"      local posnum = 6
        else if "`lp'" == "top"    local posnum = 12
        else if "`lp'" == "right"  local posnum = 3
        else if "`lp'" == "left"   local posnum = 9
        else {
            local pr = real("`lp'")
            if `pr' == . | `pr' != floor(`pr') | `pr' < 1 | `pr' > 12 {
                di as error "figset error: legendpos() must be bottom, top, right, left, or integer 1-12."
                exit 198
            }
            local posnum = `pr'
        }
    }

    * Validate & deduplicate formats() when export() is given (inherits explicit session default if omitted)
    local fmt_clean ""
    if `sup_export' {
        local sess_fmts_def = cond(`sup_expfmts', "`expdef_fmts_clean'", cond(`sup_preset', "`pr_expfmts'", cond("$FIGSET_EXPORT_FORMATS" != "", "$FIGSET_EXPORT_FORMATS", "png pdf")))
        local fmt_raw = cond(!`sup_formats', "`sess_fmts_def'", `"`formats'"')
        local fmt_raw : subinstr local fmt_raw "," " ", all
        foreach fmt of local fmt_raw {
            local fmtl = lower(strtrim("`fmt'"))
            if "`fmtl'" == "" continue
            if !inlist("`fmtl'", "png", "pdf", "svg", "eps", "gph") {
                di as error "figset error: formats() may only include png, pdf, svg, eps, gph."
                exit 198
            }
            local already : list fmtl in fmt_clean
            if !`already' {
                local fmt_clean "`fmt_clean' `fmtl'"
            }
        }
        local fmt_clean = strtrim("`fmt_clean'")
        if "`fmt_clean'" == "" {
            di as error "figset error: formats() resolved to empty format list."
            exit 198
        }
        if "`bundlescheme'" != "" {
            local _has_gph_opt : list posof "gph" in fmt_clean
            if `_has_gph_opt' == 0 {
                di as error "figset error: bundlescheme requires gph in formats()."
                exit 198
            }
        }
    }

    * Resolve pre-plot effective values in locals ONLY (no global write yet!)
    if `pure_bare' {
        local eff_style     "default"
        local eff_palette   "classic"
        local eff_barstyle  "categorical"
        local eff_spines    "open"
        local eff_markstyle "jewel"
        local eff_fillstyle "default"
        local eff_histstyle "default"
        local has_pre = 1
    }
    else {
        local eff_style = cond(`sup_style', `"`style'"', cond(`sup_preset', "`pr_style'", cond("$FIGSET_STYLE" != "", "$FIGSET_STYLE", "default")))
        local eff_palette = cond(`sup_palette', `"`palette'"', cond(`sup_preset', "`pr_palette'", cond("$FIGSET_PALETTE" != "", "$FIGSET_PALETTE", "classic")))
        if `sup_barstyle' {
            local eff_barstyle `"`barstyle'"'
        }
        else if `sup_palette' {
            local _pl_tmp = lower(strtrim(`"`eff_palette'"'))
            if "`_pl_tmp'" == "mono" local eff_barstyle "ladder"
            else                     local eff_barstyle "categorical"
        }
        else if `sup_preset' {
            local eff_barstyle "`pr_barstyle'"
        }
        else {
            local eff_barstyle = cond("$FIGSET_BARSTYLE" != "", "$FIGSET_BARSTYLE", "categorical")
        }
        local eff_spines    = cond(`sup_spines', `"`spines'"', cond(`sup_preset', "`pr_spines'", cond("$FIGSET_SPINES" != "", "$FIGSET_SPINES", "open")))
        local eff_markstyle = cond(`sup_markstyle', `"`markstyle'"', cond(`sup_preset', "`pr_markstyle'", cond("$FIGSET_MARKSTYLE" != "", "$FIGSET_MARKSTYLE", "jewel")))
        local eff_fillstyle = cond(`sup_fillstyle', `"`fillstyle'"', cond(`sup_preset', "`pr_fillstyle'", cond("$FIGSET_FILLSTYLE" != "", "$FIGSET_FILLSTYLE", "default")))
        local eff_histstyle = cond(`sup_histstyle', `"`histstyle'"', cond(`sup_preset', "`pr_histstyle'", cond("$FIGSET_HISTSTYLE" != "", "$FIGSET_HISTSTYLE", "default")))
    }

    local eff_style     = lower(strtrim(`"`eff_style'"'))
    local eff_palette   = lower(strtrim(`"`eff_palette'"'))
    if "`eff_palette'" == "oxford" local eff_palette "forest"
    local eff_barstyle  = lower(strtrim(`"`eff_barstyle'"'))
    local eff_spines    = lower(strtrim(`"`eff_spines'"'))
    local eff_markstyle = lower(strtrim(`"`eff_markstyle'"'))
    local eff_fillstyle = lower(strtrim(`"`eff_fillstyle'"'))
    local eff_histstyle = lower(strtrim(`"`eff_histstyle'"'))

    * Validate enums BEFORE any mutation
    if !inlist("`eff_style'", "default", "compact", "wide", "square", "slides") {
        di as error "figset error: style() must be one of: default, compact, wide, square, slides."
        exit 198
    }
    local valid_pals "classic cblind forest arctic sienna scarlet burgundy mono"
    local nw : word count `"`eff_palette'"'
    local pal_ok : list eff_palette in valid_pals
    if `nw' != 1 | !`pal_ok' {
        di as error "figset error: palette() must be one of: classic, cblind, forest, arctic, sienna, scarlet, burgundy, mono."
        exit 198
    }
    if !inlist("`eff_barstyle'", "ladder", "categorical", "diverging", "diverging_rev") {
        di as error "figset error: barstyle() must be one of: categorical, ladder, diverging, diverging_rev."
        exit 198
    }
    if !inlist("`eff_spines'", "open", "box") {
        di as error "figset error: spines() must be one of: open, box."
        exit 198
    }
    if !inlist("`eff_markstyle'", "jewel", "clean", "contrast") {
        di as error "figset error: markstyle() must be one of: jewel, clean, contrast."
        exit 198
    }
    if !inlist("`eff_fillstyle'", "default", "contrast") {
        di as error "figset error: fillstyle() must be one of: default, contrast."
        exit 198
    }
    if !inlist("`eff_histstyle'", "default", "crisp") {
        di as error "figset error: histstyle() must be one of: default, crisp."
        exit 198
    }

    * AP-24 / v3.2.0: Validate fontscope() upfront (explicit > preset > session > titles)
    local eff_fontscope = cond(`pure_bare', "titles", cond(`sup_fontscope', lower(strtrim(`"`fontscope'"')), cond(`sup_preset' & "`pr_fontscope'" != "", "`pr_fontscope'", cond("$FIGSET_FONTSCOPE" != "", "$FIGSET_FONTSCOPE", "titles"))))
    if !inlist("`eff_fontscope'", "titles", "labels") {
        di as error "figset error: fontscope() must be titles or labels."
        exit 198
    }

    * Pre-validate target graph & export preconditions BEFORE mutating globals/scheme!
    local grname ""
    local exp_stemclean ""
    local exp_pdir ""
    local exp_bname ""
    local exp_replace_mode "compat"
    if "`replace'" != ""   local exp_replace_mode "replace"
    if "`noreplace'" != "" local exp_replace_mode "noreplace"
    local exp_xinch = 0
    local exp_yinch = 0
    local exp_px    = 0
    local exp_do_bw = 0
    local bw_status "off"

    if `has_post_primary' {
        local grname `"`name'"'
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

        if `sup_export' {
            _figset_prepare_export_plan "`grname'" `"`export'"' `"`fmt_clean'"' `dpi_val' `xsz_val' `ysz_val' "`bwcheck'" "`exp_replace_mode'" "`bundlescheme'"
            local exp_stemclean `"`r(stemclean)'"'
            local exp_pdir      `"`r(pdir)'"'
            local exp_bname     `"`r(bname)'"'
            local exp_xinch     = r(xinch)
            local exp_yinch     = r(yinch)
            local exp_px        = r(px)
            local exp_do_bw     = r(do_bw)
            local bw_status     `"`r(bw_status)'"'
            local exp_g_scm     `"`r(g_scheme)'"'
            local exp_bundle_src `"`r(bundle_src)'"'
            local exp_bundle_tgt `"`r(bundle_tgt)'"'
        }
        else if "`bwcheck'" != "" {
            local bw_status "skipped"
        }
    }

    * =========================================================================
    * 5. Validation passed -> snapshot session, update font & pre-plot scheme
    * =========================================================================
    local prev_cn "$FIGSET_CNFONT"
    local prev_en "$FIGSET_ENFONT"

    local need_scheme_init = (!`has_pre' & !`has_post_primary' & !`has_exp_def' & "$FIGSET_STYLE" == "")
    if `need_scheme_init' local has_pre = 1

    if `has_pre' | `has_font_opt' | `has_exp_def' {
        _figset_snapshot_session
    }

    * Process font options (AP-02: NO device font writes for bare / mixed / default!)
    local req_mixed = 0
    local pre_fl ""
    if `pure_bare' {
        if "$FIGSET_DEVFONT_TOUCHED" == "1" {
            _figset_restore_device_fonts
        }
        global FIGSET_FONT           "default"
        global FIGSET_CNFONT         "SimSun"
        global FIGSET_ENFONT         "Times New Roman"
        global FIGSET_MIXED          "0"
        global FIGSET_MATHIT         "0"
        global FIGSET_FONTSCOPE      "titles"
        global FIGSET_EXPORT_FORMATS ""
        global FIGSET_EXPORT_DPI     ""
    }
    else {
        * Apply preset font & mathitalic defaults first (explicit font/cnfont/enfont/mathitalic override!)
        if `sup_preset' & !`sup_font' {
            if "`pr_font'" == "default" {
                if "$FIGSET_DEVFONT_TOUCHED" == "1" {
                    _figset_restore_device_fonts
                }
                global FIGSET_FONT   "default"
                global FIGSET_MIXED  "0"
                global FIGSET_MATHIT "0"
            }
            else if "`pr_font'" == "simsun_times" {
                global FIGSET_FONT   "simsun_times"
                global FIGSET_CNFONT "SimSun"
                global FIGSET_ENFONT "Times New Roman"
                global FIGSET_MIXED  "1"
            }
            else if "`pr_font'" == "arial_times" {
                global FIGSET_FONT   "arial_times"
                global FIGSET_CNFONT "Arial"
                global FIGSET_ENFONT "Times New Roman"
                global FIGSET_MIXED  "1"
            }
        }
        if `sup_preset' & "`mathitalic'" == "" & "`nomathitalic'" == "" {
            global FIGSET_MATHIT "`pr_mathit'"
        }
        if `sup_font' {
            local fl = lower(strtrim(`"`font'"'))
            local pre_fl "`fl'"
            if inlist("`fl'", "default", "stata") {
                if "$FIGSET_DEVFONT_TOUCHED" == "1" {
                    _figset_restore_device_fonts
                }
                global FIGSET_FONT   "default"
                global FIGSET_MIXED  "0"
                global FIGSET_MATHIT "0"
            }
            else if inlist("`fl'", "simsun_times", "mixed", "cn_en") {
                global FIGSET_FONT   "simsun_times"
                global FIGSET_CNFONT = cond(`sup_cnfont', `"`cnfont'"', "SimSun")
                global FIGSET_ENFONT = cond(`sup_enfont', `"`enfont'"', "Times New Roman")
                global FIGSET_MIXED  "1"
                local req_mixed = 1
            }
            else if inlist("`fl'", "arial_times", "sans_serif") {
                global FIGSET_FONT   "arial_times"
                global FIGSET_CNFONT = cond(`sup_cnfont', `"`cnfont'"', "Arial")
                global FIGSET_ENFONT = cond(`sup_enfont', `"`enfont'"', "Times New Roman")
                global FIGSET_MIXED  "1"
                local req_mixed = 1
            }
            else {
                * Explicit device font request (dengxian / yahei / simsun / custom OS font)
                global FIGSET_FONT  `"`font'"'
                global FIGSET_MIXED "0"
                _figset_apply_device_font `"`font'"'
            }
        }
        if `sup_cnfont' | `sup_enfont' {
            if `sup_font' & !inlist("`pre_fl'", "default", "stata", "simsun_times", "mixed", "cn_en", "arial_times", "sans_serif") {
                di as text "figset note: cnfont()/enfont() switches from device font `pre_fl' to mixed-font splitting mode."
            }
            global FIGSET_CNFONT = cond(`sup_cnfont', `"`cnfont'"', cond("$FIGSET_CNFONT" != "", "$FIGSET_CNFONT", "SimSun"))
            global FIGSET_ENFONT = cond(`sup_enfont', `"`enfont'"', cond("$FIGSET_ENFONT" != "", "$FIGSET_ENFONT", "Times New Roman"))
            global FIGSET_MIXED  "1"
            if !inlist("`pre_fl'", "simsun_times", "mixed", "cn_en", "arial_times", "sans_serif") {
                global FIGSET_FONT "custom_mixed"
            }
            local req_mixed = 1
        }
        if "`nomathitalic'" != "" global FIGSET_MATHIT "0"
        if "`mathitalic'"   != "" global FIGSET_MATHIT "1"
        if `sup_preset' & !`sup_fontscope' & "`pr_fontscope'" != "" {
            global FIGSET_FONTSCOPE "`pr_fontscope'"
        }
        if `sup_fontscope' & (!`has_post_primary' | `has_pre') {
            global FIGSET_FONTSCOPE "`eff_fontscope'"
        }
    }

    if "$FIGSET_FONT"      == "" global FIGSET_FONT      "default"
    if "$FIGSET_CNFONT"    == "" global FIGSET_CNFONT    "SimSun"
    if "$FIGSET_ENFONT"    == "" global FIGSET_ENFONT    "Times New Roman"
    if "$FIGSET_MIXED"     == "" global FIGSET_MIXED     "0"
    if "$FIGSET_MATHIT"    == "" global FIGSET_MATHIT    "0"
    if "$FIGSET_FONTSCOPE" == "" global FIGSET_FONTSCOPE "titles"

    * AP-16 / AP-19: Persist explicit session export defaults (or preset export defaults unless overridden)
    if `sup_preset' & !`sup_expfmts' global FIGSET_EXPORT_FORMATS "`pr_expfmts'"
    if `sup_preset' & !`sup_expdpi'  global FIGSET_EXPORT_DPI     "`pr_expdpi'"
    if `sup_expfmts' global FIGSET_EXPORT_FORMATS "`expdef_fmts_clean'"
    if `sup_expdpi'  global FIGSET_EXPORT_DPI     "`expdef_dpi_val'"

    * Apply scheme for pre-plot / bare call
    if `has_pre' {
        if "`eff_style'" == "default" & "`eff_palette'" == "classic" & "`eff_barstyle'" == "categorical" ///
            & "`eff_spines'" == "open" & "`eff_markstyle'" == "jewel" & "`eff_fillstyle'" == "default" ///
            & "`eff_histstyle'" == "default" {
            capture set scheme acadfig
            if _rc != 0 {
                di as error "figset error: scheme-acadfig.scheme not found. Verify acadfig is installed (or placed in PLUS/s/)."
                exit 601
            }
        }
        else {
            _figset_build_apply_scheme "`eff_style'" "`eff_palette'" "`eff_barstyle'" "`eff_spines'" "`eff_markstyle'" "`eff_histstyle'" "`eff_fillstyle'"
        }

        global FIGSET_STYLE     "`eff_style'"
        global FIGSET_PALETTE   "`eff_palette'"
        global FIGSET_BARSTYLE  "`eff_barstyle'"
        global FIGSET_SPINES    "`eff_spines'"
        global FIGSET_MARKSTYLE "`eff_markstyle'"
        global FIGSET_FILLSTYLE "`eff_fillstyle'"
        global FIGSET_HISTSTYLE "`eff_histstyle'"

        if `sup_preset' {
            local _pr_ef_disp = cond("$FIGSET_EXPORT_FORMATS" != "", "$FIGSET_EXPORT_FORMATS", "png pdf")
            local _pr_ed_disp = cond("$FIGSET_EXPORT_DPI"     != "", "$FIGSET_EXPORT_DPI",     "450")
            di as text "figset preset(`eff_preset') expanded -> " as result "style=`eff_style', palette=`eff_palette', barstyle=`eff_barstyle', spines=`eff_spines', markstyle=`eff_markstyle', fillstyle=`eff_fillstyle', histstyle=`eff_histstyle', font=$FIGSET_FONT (CN=$FIGSET_CNFONT, EN=$FIGSET_ENFONT), fontscope=$FIGSET_FONTSCOPE, mathitalic=$FIGSET_MATHIT, exportformats(`_pr_ef_disp'), exportdpi(`_pr_ed_disp')"
        }
        if !`has_post_primary' {
            local _ef_msg = cond("$FIGSET_EXPORT_FORMATS" != "", ", export_formats=$FIGSET_EXPORT_FORMATS", "")
            local _ed_msg = cond("$FIGSET_EXPORT_DPI"     != "", ", export_dpi=$FIGSET_EXPORT_DPI", "")
            di as result "figset: active scheme=`c(scheme)' [style=`eff_style', palette=`eff_palette', barstyle=`eff_barstyle', spines=`eff_spines', mark=`eff_markstyle', fill=`eff_fillstyle', hist=`eff_histstyle', font=$FIGSET_FONT`_ef_msg'`_ed_msg']"
        }
    }
    else if (`has_font_opt' | `has_exp_def') & !`has_post_primary' {
        if `has_font_opt' {
            di as result "figset: updated font settings [font=$FIGSET_FONT, CN=$FIGSET_CNFONT, EN=$FIGSET_ENFONT, mixed=$FIGSET_MIXED, mathitalic=$FIGSET_MATHIT, fontscope=$FIGSET_FONTSCOPE]"
        }
        if `has_exp_def' {
            local _ef_show = cond("$FIGSET_EXPORT_FORMATS" != "", "$FIGSET_EXPORT_FORMATS", "png pdf")
            local _ed_show = cond("$FIGSET_EXPORT_DPI"     != "", "$FIGSET_EXPORT_DPI",     "450")
            di as result "figset: updated export defaults [formats(`_ef_show'), dpi(`_ed_show')]"
        }
    }

    * =========================================================================
    * 6. Post-plot Polish / Titles / Legend / Mixed Font / Atomic Export
    * =========================================================================
    local n_processed    = 0
    local n_skipped      = 0
    local n_failed       = 0
    local processed_objs ""
    local skipped_objs   ""
    local failed_objs    ""
    local exported_files ""
    local final_xsize    = .
    local final_ysize    = .
    local final_png_w    = .
    local final_dpi      = .
    local final_eff_dpi  = .

    if `has_post_primary' {
        * AP-14: Determine whether in-memory gr_edit actions are needed; skip redundant
        * graph display when target graph is already active (or for pure export).
        local exp_leg_req = (`sup_legendcols' | `sup_legendpos' | "`autolegend'" != "")
        local do_autoleg  = ("`polish'" != "" | `exp_leg_req')
        if "`noautolegend'" != "" local do_autoleg = 0
        local do_mixed = (`req_mixed' == 1 | ("`polish'" != "" & "$FIGSET_MIXED" == "1"))
        local has_edit = (`sup_xsize' | `sup_ysize' | `sup_title' | `sup_xtitle' | `sup_ytitle' ///
            | `do_autoleg' | "`polish'" != "" | "`panelstrip'" != "" | "`fixmarkers'" != "" | "`barbase'" != "" | `do_mixed')

        if `has_edit' {
            local _cur_gr ""
            capture local _cur_gr "`._Gr_Global.current_graph'"
            if `"`_cur_gr'"' != "`grname'" {
                capture quietly graph display `grname'
                if _rc != 0 {
                    di as error "figset error: failed to activate graph `grname' for editing (rc=" _rc ")."
                    exit _rc
                }
            }
        }

        * 6a. Explicit resize (must succeed; failure stops export)
        if `sup_xsize' {
            if "$FIGSET_TEST_FAIL_OP" == "xsize" {
                local _erc = 998
            }
            else {
                capture gr_edit .style.editstyle declared_xsize(`xsz_val') editcopy
                local _erc = _rc
            }
            if `_erc' != 0 {
                di as error "figset error: failed to set xsize(`xsz_val') on graph `grname' (rc=`_erc'); export aborted."
                exit `_erc'
            }
            local ++n_processed
            local processed_objs "`processed_objs' xsize"
        }
        if `sup_ysize' {
            if "$FIGSET_TEST_FAIL_OP" == "ysize" {
                local _erc = 998
            }
            else {
                capture gr_edit .style.editstyle declared_ysize(`ysz_val') editcopy
                local _erc = _rc
            }
            if `_erc' != 0 {
                di as error "figset error: failed to set ysize(`ysz_val') on graph `grname' (rc=`_erc'); export aborted."
                exit `_erc'
            }
            local ++n_processed
            local processed_objs "`processed_objs' ysize"
        }

        * 6b. Explicit title/axis-title overrides (supports multi-line + rollback; failure stops export)
        if `sup_title' {
            _figset_set_title "`grname'" title `"`title'"'
            local _erc = r(rc)
            if `_erc' != 0 {
                di as error "figset error: failed to set title on graph `grname' (rc=`_erc'); original text restored and export aborted."
                exit `_erc'
            }
            local ++n_processed
            local processed_objs "`processed_objs' title"
        }
        if `sup_xtitle' {
            _figset_set_title "`grname'" xaxis1.title `"`xtitle'"'
            local _erc = r(rc)
            if `_erc' != 0 {
                di as error "figset error: failed to set xaxis1.title on graph `grname' (rc=`_erc'); original text restored and export aborted."
                exit `_erc'
            }
            local ++n_processed
            local processed_objs "`processed_objs' xaxis1.title"
        }
        if `sup_ytitle' {
            _figset_set_title "`grname'" yaxis1.title `"`ytitle'"'
            local _erc = r(rc)
            if `_erc' != 0 {
                di as error "figset error: failed to set yaxis1.title on graph `grname' (rc=`_erc'); original text restored and export aborted."
                exit `_erc'
            }
            local ++n_processed
            local processed_objs "`processed_objs' yaxis1.title"
        }

        * 6b2. Compensate Stata's UTF-8 :_length over-allocation on CJK vertical axes
        *      Runs before legend layout so narrow-plot width reads true plot width.
        if "`polish'" != "" {
            _figset_fix_cjk_axis_width "`grname'"
            local _cjk_ax_n = r(n_adjusted)
            if `_cjk_ax_n' > 0 & `do_autoleg' {
                capture quietly graph display `grname'
            }
        }

        * 6c. Legend layout & CJK centering (strictly BEFORE mixed-font text edit)
        if `do_autoleg' {
            _figset_polish_legend "`grname'" `lcols_val' `posnum' `exp_leg_req'
            local _lrc   = r(rc)
            local _lstat `"`r(status)'"'
            if "`_lstat'" == "processed" {
                local ++n_processed
                local processed_objs "`processed_objs' legend"
            }
            else if "`_lstat'" == "skipped" {
                local ++n_skipped
                local skipped_objs "`skipped_objs' legend"
            }
            else {
                local ++n_failed
                local failed_objs "`failed_objs' legend"
                if `exp_leg_req' | "`strict'" != "" | `sup_export' {
                    di as error `"figset error: legend edit failed on `grname' (`r(reason)', rc=`_lrc'); export aborted."'
                    exit `=cond(`_lrc'!=0, `_lrc', 198)'
                }
                else {
                    di as text `"figset warning: legend optimization failed on `grname' (`r(reason)', rc=`_lrc')."'
                }
            }
        }
        else if "`polish'" != "" & "`noautolegend'" != "" {
            * v3.1.0: Even when noautolegend preserves user rows()/cols()/colgap(),
            * still compact Stata's 3x UTF-8 CJK label textwidth so Chinese legends stay centered.
            _figset_compact_cjk_legend "`grname'"
            if r(n_compacted) > 0 {
                local ++n_processed
                local processed_objs "`processed_objs' legend_cjk"
            }
        }

        * 6d. Category / noticks axis gap protection under polish
        if "`polish'" != "" {
            foreach ax in grpaxis supaxis varaxis {
                local axcls ""
                capture local axcls "`.`grname'.`ax'.classname'"
                if "`axcls'" == "axis" {
                    capture gr_edit .`ax'.style.editstyle majorstyle(tickstyle(textgap(1.65))) editcopy
                    local _arc = _rc
                    if `_arc' == 0 {
                        local ++n_processed
                        local processed_objs "`processed_objs' `ax'"
                    }
                    else {
                        local ++n_failed
                        local failed_objs "`failed_objs' `ax'"
                        if "`strict'" != "" {
                            di as error "figset error: failed to set textgap on `grname'.`ax' (rc=`_arc')."
                            exit `_arc'
                        }
                        di as text "figset warning: failed to set textgap on `grname'.`ax' (rc=`_arc')."
                    }
                }
                else {
                    local ++n_skipped
                    local skipped_objs "`skipped_objs' `ax'"
                }
            }
            foreach ax in xaxis1 xaxis2 yaxis1 yaxis2 {
                local axcls ""
                capture local axcls "`.`grname'.`ax'.classname'"
                if "`axcls'" == "axis" {
                    local stks ""
                    local tlen = .
                    capture local stks "`.`grname'.`ax'.style.majorstyle.tickstyle.show_ticks.stylename'"
                    capture local tlen = `.`grname'.`ax'.style.majorstyle.tickstyle.length.val'
                    if "`stks'" == "no" | (`tlen' == 0) {
                        capture gr_edit .`ax'.style.editstyle majorstyle(tickstyle(textgap(1.65))) editcopy
                        local _arc = _rc
                        if `_arc' == 0 {
                            local ++n_processed
                            local processed_objs "`processed_objs' `ax'"
                        }
                        else {
                            local ++n_failed
                            local failed_objs "`failed_objs' `ax'"
                            if "`strict'" != "" {
                                di as error "figset error: failed to set textgap on `grname'.`ax' (rc=`_arc')."
                                exit `_arc'
                            }
                            di as text "figset warning: failed to set textgap on `grname'.`ax' (rc=`_arc')."
                        }
                    }
                    else {
                        local ++n_skipped
                        local skipped_objs "`skipped_objs' `ax'"
                    }
                }
                else {
                    local ++n_skipped
                    local skipped_objs "`skipped_objs' `ax'"
                }
            }
        }

        * 6d2. Optional cool-gray full-width subplot header strip (panelstrip)
        if "`panelstrip'" != "" {
            _figset_apply_panelstrip "`grname'"
            local _psp = r(n_processed)
            local _pss = r(n_skipped)
            local _psf = r(n_failed)
            local n_processed = `n_processed' + `_psp'
            local n_skipped   = `n_skipped'   + `_pss'
            local n_failed    = `n_failed'    + `_psf'
            if `"`r(processed_objs)'"' != "" local processed_objs "`processed_objs' `r(processed_objs)'"
            if `"`r(skipped_objs)'"'   != "" local skipped_objs   "`skipped_objs' `r(skipped_objs)'"
            if `"`r(failed_objs)'"'    != "" local failed_objs    "`failed_objs' `r(failed_objs)'"
            if `_psf' > 0 {
                di as error `"figset error: panelstrip failed on `grname' (`r(failed_objs)'); export aborted."'
                exit 198
            }
        }

        * 6d3. Optional 3D jewel / contrast / clean marker restoration (fixmarkers)
        if "`fixmarkers'" != "" {
            _figset_fix_markers "`grname'" "`eff_palette'" "`eff_markstyle'"
            local _fmp = r(n_processed)
            local _fms = r(n_skipped)
            local _fmf = r(n_failed)
            local n_processed = `n_processed' + `_fmp'
            local n_skipped   = `n_skipped'   + `_fms'
            local n_failed    = `n_failed'    + `_fmf'
            if `"`r(processed_objs)'"' != "" local processed_objs "`processed_objs' `r(processed_objs)'"
            if `"`r(skipped_objs)'"'   != "" local skipped_objs   "`skipped_objs' `r(skipped_objs)'"
            if `"`r(failed_objs)'"'    != "" local failed_objs    "`failed_objs' `r(failed_objs)'"
            if `_fmf' > 0 {
                di as error `"figset error: fixmarkers failed on `grname' (`r(failed_objs)'); export aborted."'
                exit 198
            }
        }

        * 6d4. Optional flush-zero bar baseline (v3.2.0 barbase: removes plotregion bottom hover gap)
        if "`barbase'" != "" {
            _figset_apply_barbase "`grname'"
            local _bbp = r(n_processed)
            local _bbs = r(n_skipped)
            local _bbf = r(n_failed)
            local n_processed = `n_processed' + `_bbp'
            local n_skipped   = `n_skipped'   + `_bbs'
            local n_failed    = `n_failed'    + `_bbf'
            if `"`r(processed_objs)'"' != "" local processed_objs "`processed_objs' `r(processed_objs)'"
            if `"`r(skipped_objs)'"'   != "" local skipped_objs   "`skipped_objs' `r(skipped_objs)'"
            if `"`r(failed_objs)'"'    != "" local failed_objs    "`failed_objs' `r(failed_objs)'"
            if `_bbf' > 0 {
                di as error `"figset error: barbase failed on `grname' (`r(failed_objs)'); export aborted."'
                exit 198
            }
        }

        * 6d5. Calibrate oversized outer title/subtitle/note/caption on tall multi-row combine graphs (v3.2.0)
        if "`polish'" != "" {
            _figset_scale_combine_outer "`grname'"
            local _cop = r(n_processed)
            if `_cop' > 0 {
                local n_processed = `n_processed' + `_cop'
                if `"`r(processed_objs)'"' != "" local processed_objs "`processed_objs' `r(processed_objs)'"
            }
        }

        * 6e. Multi-line safe mixed-font splitting with rollback (AP-01)
        if `do_mixed' {
            local mathit = ("`mathitalic'" != "" | "$FIGSET_MATHIT" == "1")
            if "`nomathitalic'" != "" local mathit = 0
            _figset_apply_mixed "`grname'" "$FIGSET_CNFONT" "$FIGSET_ENFONT" `mathit' `"`prev_cn'"' `"`prev_en'"'
            local _mp = r(n_processed)
            local _ms = r(n_skipped)
            local _mf = r(n_failed)
            local n_processed = `n_processed' + `_mp'
            local n_skipped   = `n_skipped'   + `_ms'
            local n_failed    = `n_failed'    + `_mf'
            if `"`r(processed_objs)'"' != "" local processed_objs "`processed_objs' `r(processed_objs)'"
            if `"`r(skipped_objs)'"'   != "" local skipped_objs   "`skipped_objs' `r(skipped_objs)'"
            if `"`r(failed_objs)'"'    != "" local failed_objs    "`failed_objs' `r(failed_objs)'"
            if `_mf' > 0 {
                if `req_mixed' == 1 | "`strict'" != "" | `sup_export' {
                    di as error `"figset error: mixed-font write-back failed on `grname' (`r(failed_objs)'); original text restored and export aborted."'
                    exit 198
                }
                else {
                    di as text `"figset warning: mixed-font write-back failed on `grname' (`r(failed_objs)'); original text restored."'
                }
            }

            * AP-24: Controlled custom axis-label mixed font (opt-in fontscope(labels))
            if "`eff_fontscope'" == "labels" {
                _figset_polish_axis_labels "`grname'" "$FIGSET_CNFONT" "$FIGSET_ENFONT" `mathit' `"`prev_cn'"' `"`prev_en'"'
                local _ap = r(n_processed)
                local _as = r(n_skipped)
                local _af = r(n_failed)
                local n_processed = `n_processed' + `_ap'
                local n_skipped   = `n_skipped'   + `_as'
                local n_failed    = `n_failed'    + `_af'
                if `"`r(processed_objs)'"' != "" local processed_objs "`processed_objs' `r(processed_objs)'"
                if `"`r(skipped_objs)'"'   != "" local skipped_objs   "`skipped_objs' `r(skipped_objs)'"
                if `"`r(failed_objs)'"'    != "" local failed_objs    "`failed_objs' `r(failed_objs)'"
                if `_af' > 0 {
                    if `req_mixed' == 1 | `sup_fontscope' | "`strict'" != "" | `sup_export' {
                        di as error `"figset error: axis-label mixed-font write-back failed on `grname' (`r(failed_objs)'); original labels restored and export aborted."'
                        exit 198
                    }
                    else {
                        di as text `"figset warning: axis-label mixed-font write-back failed on `grname' (`r(failed_objs)'); original labels restored."'
                    }
                }
            }
        }
        else if "`polish'" != "" & ("`mathitalic'" != "" | "`eff_fontscope'" == "labels") {
            if "`mathitalic'" != "" {
                di as text "figset note: mathitalic applies with font(simsun_times), font(arial_times), cnfont(), or enfont()."
            }
            if "`eff_fontscope'" == "labels" {
                di as text "figset note: fontscope(labels) applies with font(simsun_times), font(arial_times), cnfont(), or enfont()."
            }
        }

        * 6e-bis. Read-only combinegraph_g unpolished subplot check (AP-27; never mutates subplots)
        local unpol_subs ""
        if "`polish'" != "" | `do_mixed' {
            local _gcls_p ""
            capture local _gcls_p "`.`grname'.classname'"
            if "`_gcls_p'" == "combinegraph_g" {
                _figset_scan_combine_unpol "`grname'" `do_mixed'
                local unpol_subs `"`r(unpolished_subgraphs)'"'
                if `"`unpol_subs'"' != "" {
                    di as text "figset note: combined graph `grname' contains unpolished subplot(s) [`unpol_subs'] (unpolished CJK text or uncompacted CJK legend); run {cmd:figset polish} on each subplot BEFORE {cmd:graph combine}."
                }
            }
        }

        * Capture post-edit dimensions
        capture local final_xsize = `.`grname'.style.declared_xsize.val'
        capture local final_ysize = `.`grname'.style.declared_ysize.val'

        * 6f. Atomic multi-format export + isolated bwcheck (AP-07 & AP-08)
        if `sup_export' {
            _figset_export_graph "`grname'" `"`exp_stemclean'"' `"`exp_pdir'"' `"`exp_bname'"' ///
                `"`fmt_clean'"' `dpi_val' `exp_xinch' `exp_yinch' `exp_px' `exp_do_bw' "`bw_status'" "`exp_replace_mode'" "`strict'" ///
                "`bundlescheme'" `"`exp_g_scm'"' `"`exp_bundle_src'"' `"`exp_bundle_tgt'"'
            local exported_files `"`r(exported_files)'"'
            local bw_status      `"`r(bwcheck_status)'"'
            local final_png_w    = r(png_width)
            local final_dpi      = r(dpi)
            local final_eff_dpi  = r(effective_dpi)
            local final_xsize    = r(xsize)
            local final_ysize    = r(ysize)
            local _ep = r(n_processed)
            local _ef = r(n_failed)
            local n_processed = `n_processed' + `_ep'
            local n_failed    = `n_failed'    + `_ef'
            if `"`r(processed_objs)'"' != "" local processed_objs "`processed_objs' `r(processed_objs)'"
            if `"`r(failed_objs)'"'    != "" local failed_objs    "`failed_objs' `r(failed_objs)'"
        }
        else if "`bwcheck'" != "" {
            di as text "  (Note: bwcheck skipped because export() was not specified.)"
        }
    }

    * =========================================================================
    * 7. Populate structured r() results (AP-03)
    * =========================================================================
    local mode_str "pre"
    if (`has_pre' | `has_exp_def') & `has_post_primary'       local mode_str "mixed"
    else if !`has_pre' & !`has_exp_def' & `has_post_primary'  local mode_str "post"

    local processed_objs = strtrim(stritrim(`"`processed_objs'"'))
    local skipped_objs   = strtrim(stritrim(`"`skipped_objs'"'))
    local failed_objs    = strtrim(stritrim(`"`failed_objs'"'))
    local exported_files = strtrim(stritrim(`"`exported_files'"'))
    local _ret_ef = cond("$FIGSET_EXPORT_FORMATS" != "", "$FIGSET_EXPORT_FORMATS", "png pdf")
    local _ret_ed = cond("$FIGSET_EXPORT_DPI"     != "", real("$FIGSET_EXPORT_DPI"), 450)

    return local mode           "`mode_str'"
    return local graph          "`grname'"
    return local scheme         "`c(scheme)'"
    return local style          "`eff_style'"
    return local palette        "`eff_palette'"
    return local barstyle       "`eff_barstyle'"
    return local spines         "`eff_spines'"
    return local markstyle      "`eff_markstyle'"
    return local fillstyle      "`eff_fillstyle'"
    return local histstyle      "`eff_histstyle'"
    return local font           "$FIGSET_FONT"
    return local fontscope      "`eff_fontscope'"
    if `sup_preset' return local preset "`eff_preset'"
    return local export_formats "`_ret_ef'"
    return local processed_objs `"`processed_objs'"'
    return local skipped_objs   `"`skipped_objs'"'
    return local failed_objs    `"`failed_objs'"'
    return local exported_files `"`exported_files'"'
    return local bwcheck_status "`bw_status'"
    if `"`unpol_subs'"' != "" return local unpolished_subgraphs `"`unpol_subs'"'

    return scalar export_dpi    = `_ret_ed'
    return scalar n_processed   = `n_processed'
    return scalar n_skipped     = `n_skipped'
    return scalar n_failed      = `n_failed'
    if `final_dpi'     < . return scalar dpi           = `final_dpi'
    if `final_eff_dpi' < . return scalar effective_dpi = `final_eff_dpi'
    if `final_png_w'   < . return scalar png_width     = `final_png_w'
    if `final_xsize'   < . return scalar xsize         = `final_xsize'
    if `final_ysize'   < . return scalar ysize         = `final_ysize'
end

* =============================================================================
* Utility: Strip single pair of outer quotes from string-asis option
* =============================================================================
program define _figset_strip_outer
    args outmac optname raw
    local val `"`raw'"'
    local len = strlen(`"`val'"')
    if `len' >= 4 & substr(`"`val'"', 1, 2) == char(96) + char(34) & substr(`"`val'"', -2, 2) == char(34) + char(39) {
        local val = substr(`"`val'"', 3, `len' - 4)
    }
    else if `len' >= 2 & substr(`"`val'"', 1, 1) == char(34) & substr(`"`val'"', -1, 1) == char(34) {
        local val = substr(`"`val'"', 2, `len' - 2)
    }
    c_local `outmac' `"`val'"'
end

* =============================================================================
* Session Snapshot & Safe Restore Helpers (AP-02)
* =============================================================================
program define _figset_snapshot_session
    if "$FIGSET_ORIG_SAVED" != "1" {
        global FIGSET_ORIG_SAVED  "1"
        global FIGSET_ORIG_SCHEME "`c(scheme)'"
    }
end

program define _figset_clear_globals
    foreach g in STYLE PALETTE BARSTYLE SPINES MARKSTYLE FILLSTYLE HISTSTYLE ///
                 FONT CNFONT ENFONT MIXED MATHIT FONTSCOPE ///
                 EXPORT_FORMATS EXPORT_DPI ///
                 ORIG_SAVED ORIG_SCHEME CACHE_ADOPATH DEVFONT_TOUCHED ///
                 ORIG_PDF_SAVED ORIG_PDF_FF ORIG_PDF_SANS ORIG_PDF_SERIF ///
                 ORIG_SVG_SAVED ORIG_SVG_FF ORIG_SVG_SANS ORIG_SVG_SERIF ///
                 ORIG_WIN_SAVED ORIG_WIN_FF ORIG_WIN_SANS ORIG_WIN_SERIF {
        global FIGSET_`g' ""
    }
end

program define _figset_snapshot_device_fonts
    if "$FIGSET_DEVFONT_TOUCHED" == "1" exit

    * Query PDF device settings via r()
    capture quietly graph set pdf
    if _rc == 0 & `"`r(fontface)'"' != "" {
        global FIGSET_ORIG_PDF_SAVED "1"
        global FIGSET_ORIG_PDF_FF    `"`r(fontface)'"'
        global FIGSET_ORIG_PDF_SANS  `"`r(fontfacesans)'"'
        global FIGSET_ORIG_PDF_SERIF `"`r(fontfaceserif)'"'
    }
    else {
        global FIGSET_ORIG_PDF_SAVED "0"
    }

    * Query SVG device settings via r()
    capture quietly graph set svg
    if _rc == 0 & `"`r(fontface)'"' != "" {
        global FIGSET_ORIG_SVG_SAVED "1"
        global FIGSET_ORIG_SVG_FF    `"`r(fontface)'"'
        global FIGSET_ORIG_SVG_SANS  `"`r(fontfacesans)'"'
        global FIGSET_ORIG_SVG_SERIF `"`r(fontfaceserif)'"'
    }
    else {
        global FIGSET_ORIG_SVG_SAVED "0"
    }

    * Graph window has no r() readback in Stata; only attempt log capture in non-console GUI mode
    global FIGSET_ORIG_WIN_SAVED "0"
    if "`c(console)'" != "console" {
        tempfile wlog
        local _log_ok = 0
        capture quietly log using "`wlog'", text name(_figset_wprobe) replace
        if _rc == 0 {
            capture noisily graph set window
            capture quietly log close _figset_wprobe
            local _wff ""
            local _wsans ""
            local _wserif ""
            mata: _figset_parse_win_log(st_local("wlog"))
            if `"`_wff'"' != "" & `"`_wsans'"' != "" & `"`_wserif'"' != "" {
                global FIGSET_ORIG_WIN_SAVED "1"
                global FIGSET_ORIG_WIN_FF    `"`_wff'"'
                global FIGSET_ORIG_WIN_SANS  `"`_wsans'"'
                global FIGSET_ORIG_WIN_SERIF `"`_wserif'"'
            }
        }
        capture erase "`wlog'"
    }

    global FIGSET_DEVFONT_TOUCHED "1"
end

program define _figset_apply_device_font
    args fmode
    _figset_snapshot_device_fonts

    local fl = lower(strtrim(`"`fmode'"'))
    local target_ff ""
    local target_sans "Helvetica"
    if "`fl'" == "dengxian" {
        local target_ff   "DengXian"
        local target_sans "DengXian"
    }
    else if "`fl'" == "yahei" {
        local target_ff   "Microsoft YaHei"
        local target_sans "Microsoft YaHei"
    }
    else if "`fl'" == "simsun" {
        local target_ff   "SimSun"
        local target_sans "Helvetica"
    }
    else {
        local target_ff   `"`fmode'"'
        local target_sans "Helvetica"
    }

    local applied ""
    if "$FIGSET_ORIG_PDF_SAVED" == "1" {
        capture graph set pdf fontface `"`target_ff'"'
        capture graph set pdf fontfacesans `"`target_sans'"'
        local applied "`applied' pdf"
    }
    if "$FIGSET_ORIG_SVG_SAVED" == "1" {
        capture graph set svg fontface `"`target_ff'"'
        capture graph set svg fontfacesans `"`target_sans'"'
        local applied "`applied' svg"
    }
    if "$FIGSET_ORIG_WIN_SAVED" == "1" {
        capture graph set window fontface `"`target_ff'"'
        capture graph set window fontfacesans `"`target_sans'"'
        local applied "`applied' window"
    }

    local applied = strtrim("`applied'")
    di as text `"figset note: explicit device font "`target_ff'" applied to [`applied']. Stata graph set changes persist across sessions; run {cmd:figset, restore} to revert saved devices."'
    if "$FIGSET_ORIG_WIN_SAVED" != "1" {
        di as text "figset note: graph set window was left unchanged because Stata cannot reliably read back its original setting in this environment."
    }
end

program define _figset_restore_device_fonts
    if "$FIGSET_ORIG_PDF_SAVED" == "1" {
        if `"$FIGSET_ORIG_PDF_FF"'    != "" capture graph set pdf fontface `"$FIGSET_ORIG_PDF_FF"'
        if `"$FIGSET_ORIG_PDF_SANS"'  != "" capture graph set pdf fontfacesans `"$FIGSET_ORIG_PDF_SANS"'
        if `"$FIGSET_ORIG_PDF_SERIF"' != "" capture graph set pdf fontfaceserif `"$FIGSET_ORIG_PDF_SERIF"'
    }
    if "$FIGSET_ORIG_SVG_SAVED" == "1" {
        if `"$FIGSET_ORIG_SVG_FF"'    != "" capture graph set svg fontface `"$FIGSET_ORIG_SVG_FF"'
        if `"$FIGSET_ORIG_SVG_SANS"'  != "" capture graph set svg fontfacesans `"$FIGSET_ORIG_SVG_SANS"'
        if `"$FIGSET_ORIG_SVG_SERIF"' != "" capture graph set svg fontfaceserif `"$FIGSET_ORIG_SVG_SERIF"'
    }
    if "$FIGSET_ORIG_WIN_SAVED" == "1" {
        if `"$FIGSET_ORIG_WIN_FF"'    != "" capture graph set window fontface `"$FIGSET_ORIG_WIN_FF"'
        if `"$FIGSET_ORIG_WIN_SANS"'  != "" capture graph set window fontfacesans `"$FIGSET_ORIG_WIN_SANS"'
        if `"$FIGSET_ORIG_WIN_SERIF"' != "" capture graph set window fontfaceserif `"$FIGSET_ORIG_WIN_SERIF"'
    }
    global FIGSET_DEVFONT_TOUCHED ""
    global FIGSET_ORIG_PDF_SAVED  ""
    global FIGSET_ORIG_SVG_SAVED  ""
    global FIGSET_ORIG_WIN_SAVED  ""
end

* =============================================================================
* Explicit Title / Axis-Title Override with Multi-Line & Rollback (AP-01/AP-03)
* =============================================================================
program define _figset_set_title, rclass
    args grname tpath rawstr

    * Verify textbox exists on target graph
    local cls ""
    capture local cls "`.`grname'.`tpath'.classname'"
    if "`cls'" == "" {
        return scalar rc = 111
        exit
    }

    * Snapshot existing lines and draw_view for rollback
    local orig_n = 0
    capture local orig_n = 0`.`grname'.`tpath'.text.arrnels'
    forvalues i = 1/`orig_n' {
        capture local orig_`i' `"`.`grname'.`tpath'.text[`i']'"'
    }
    local orig_dv ""
    capture local orig_dv "`.`grname'.`tpath'.draw_view.stylename'"

    * Parse single-line or multi-quote multi-line input via gettoken
    local rest `"`rawstr'"'
    local new_n = 0
    local first_ch = substr(strltrim(`"`rest'"'), 1, 1)
    local first_2  = substr(strltrim(`"`rest'"'), 1, 2)
    if `"`first_ch'"' == char(34) | `"`first_2'"' == char(96) + char(34) {
        while strtrim(`"`rest'"') != "" {
            gettoken tok rest : rest
            local ++new_n
            local new_`new_n' `"`tok'"'
        }
    }
    else {
        local new_n = 1
        local new_1 `"`rawstr'"'
    }

    * Atomic write with rollback on failure
    local wrc = 0
    if "$FIGSET_TEST_FAIL_OP" == "title_`tpath'" {
        local wrc = 997
    }
    else {
        capture quietly gr_edit .`tpath'.text = {}
        local wrc = _rc
    }
    if `wrc' == 0 {
        forvalues i = 1/`new_n' {
            if "$FIGSET_TEST_FAIL_PATH" == "`tpath'" & "$FIGSET_TEST_FAIL_LINE" == "`i'" {
                local wrc = 999
            }
            else {
                capture quietly gr_edit .`tpath'.text.Arrpush `"`new_`i''"'
                local wrc = _rc
            }
            if `wrc' != 0 continue, break
        }
    }
    if `wrc' == 0 {
        capture quietly gr_edit .`tpath'.draw_view.setstyle, style(yes)
        local wrc = _rc
    }

    if `wrc' != 0 {
        capture quietly gr_edit .`tpath'.text = {}
        forvalues i = 1/`orig_n' {
            capture quietly gr_edit .`tpath'.text.Arrpush `"`orig_`i''"'
        }
        if "`orig_dv'" != "" {
            capture quietly gr_edit .`tpath'.draw_view.setstyle, style(`orig_dv')
        }
        return scalar rc = `wrc'
        exit
    }

    return scalar rc = 0
end

* =============================================================================
* Helper 2: Smart Legend Sizing & CJK Centering (AP-03 status tracking)
* =============================================================================
program define _figset_polish_legend, rclass
    args grname forcecols posnum is_explicit

    local ldraw ""
    capture local ldraw "`.`grname'.legend.draw_view.istrue'"
    if "`ldraw'" != "1" {
        if `is_explicit' & (`forcecols' > 0 | `posnum' > 0) {
            return local status "failed"
            return local reason "legend is hidden or absent on target graph"
            return scalar rc = 198
            exit
        }
        return local status "skipped"
        return local reason "no visible legend"
        return scalar rc = 0
        exit
    }

    local nkeys = 0
    capture local nkeys = 0`.`grname'.legend.plotregion1.label.arrnels'
    if `nkeys' <= 0 {
        if `is_explicit' & (`forcecols' > 0 | `posnum' > 0) {
            return local status "failed"
            return local reason "legend has zero keys"
            return scalar rc = 198
            exit
        }
        return local status "skipped"
        return local reason "legend has zero keys"
        return scalar rc = 0
        exit
    }

    local is_side_pos   = 0
    local is_inside_pos = 0
    if `posnum' >= 1 & `posnum' <= 12 {
        capture gr_edit ._setstyle_xyz_position legend `posnum'
        local _prc = _rc
        if `_prc' != 0 {
            return local status "failed"
            return local reason "could not move legend position to `posnum'"
            return scalar rc = `_prc'
            exit
        }
        local is_side_pos = inlist(`posnum', 2, 3, 4, 8, 9, 10)
    }
    else {
        * AP-12: Inspect target graph's existing legend grid position relative to plotregion1
        local pr_c0 = .
        local pr_c1 = .
        local pr_r0 = .
        local pr_r1 = .
        local lg_c0 = .
        local lg_c1 = .
        local lg_r0 = .
        local lg_r1 = .
        capture local pr_c0 = `.`grname'.cells.plotregion1.mincol'
        capture local pr_c1 = `.`grname'.cells.plotregion1.maxcol'
        capture local pr_r0 = `.`grname'.cells.plotregion1.minrow'
        capture local pr_r1 = `.`grname'.cells.plotregion1.maxrow'
        capture local lg_c0 = `.`grname'.cells.legend.mincol'
        capture local lg_c1 = `.`grname'.cells.legend.maxcol'
        capture local lg_r0 = `.`grname'.cells.legend.minrow'
        capture local lg_r1 = `.`grname'.cells.legend.maxrow'
        if `pr_c0' < . & `pr_c1' < . & `lg_c0' < . & `lg_c1' < . {
            if `lg_c0' > `pr_c1' | `lg_c1' < `pr_c0' {
                local is_side_pos = 1
            }
            else if `pr_r0' < . & `pr_r1' < . & `lg_r0' < . & `lg_r1' < . {
                if `lg_r0' >= `pr_r0' & `lg_r1' <= `pr_r1' & `lg_c0' >= `pr_c0' & `lg_c1' <= `pr_c1' {
                    local is_inside_pos = 1
                }
            }
        }
    }

    * Read target graph's own physical dimensions and legend label text size
    local dxsz = 5.55
    local dysz = 3.60
    capture local dxsz = `.`grname'.style.declared_xsize.val'
    capture local dysz = `.`grname'.style.declared_ysize.val'
    if `dxsz' == . | `dxsz' <= 0 local dxsz = 5.55
    if `dysz' == . | `dysz' <= 0 local dysz = 3.60
    local gmin = min(`dxsz', `dysz')
    local avail_gm = 100 * (0.84 * `dxsz' / `gmin')

    * AP-26: Respect narrow plotregion width when legend_span is off (e.g., horizontal coefplot / hbar)
    if !`is_side_pos' & !`is_inside_pos' {
        local _lspan ""
        capture local _lspan "`.`grname'.legend.style.span.stylename'"
        if "`_lspan'" != "yes" {
            local _pr_xren = .
            capture local _pr_xren = `.`grname'.plotregion1.xsize_ren'
            if `_pr_xren' < . & `_pr_xren' > 0 & `_pr_xren' < 0.72 * `avail_gm' {
                local _pr_cap = max(`_pr_xren' * 1.12, `_pr_xren' + 12)
                if `_pr_cap' < `avail_gm' local avail_gm = `_pr_cap'
            }
        }
    }

    * AP-26: Align aspect-ratio rule with figset.sthlp (wide: xsize>=6.4 & aspect>=1.85; slides: xsize>=7.0 & aspect<1.85)
    local aspect    = `dxsz' / `dysz'
    local is_wide   = (`dxsz' >= 6.4 & `aspect' >= 1.85)
    local is_slides = (`dxsz' >= 7.0 & `aspect' < 1.85)
    local _ep_w = `is_wide'
    local _ep_s = `is_slides'

    local tsz = 3.35
    capture local tsz = `.`grname'.legend.plotregion1.label[1].style.size.gmval'
    if `tsz' <= 0 | `tsz' >= . local tsz = 3.35

    * Compute exact longest visible line gm-width AND wide-char flag ONCE per key (AP-14: reused below!)
    local key_gms ""
    forvalues i = 1/`nkeys' {
        local nl = 1
        capture local nl = `.`grname'.legend.plotregion1.label[`i'].text.arrnels'
        if `nl' < 1 | `nl' >= . local nl = 1
        local lsz = `tsz'
        capture local lsz = `.`grname'.legend.plotregion1.label[`i'].style.size.gmval'
        if `lsz' <= 0 | `lsz' >= . local lsz = `tsz'
        local key_maxgm   = 0
        local key_haswide = 0
        forvalues ln = 1/`nl' {
            local raw ""
            capture local raw `"`.`grname'.legend.plotregion1.label[`i'].text[`ln']'"'
            local _fs_asc ""
            local _fs_nwide = 0
            mata: _figset_split_asc_wide(st_local("raw"))
            local lasc = 0
            if `"`_fs_asc'"' != `""' {
                local lasc : _length `"`_fs_asc'"'
                if `lasc' == . local lasc = 0
            }
            local lgm = `lsz' * (0.98 * `lasc' + 1.04 * `_fs_nwide' + 0.30)
            if `lgm' > `key_maxgm' local key_maxgm = `lgm'
            if `_fs_nwide' > 0 local key_haswide = 1
        }
        local key_gms "`key_gms' `key_maxgm'"
        local key_hw_`i' = `key_haswide'
        local key_ww_`i' = `key_maxgm'
    }
    local key_gms = strtrim("`key_gms'")

    * Compute 2-column label width summary (c1_max + c2_max) for content-aware 2-col gap scaling
    local _c1_max = 0
    local _c2_max = 0
    local _ki = 0
    foreach _kg of local key_gms {
        local ++_ki
        if mod(`_ki', 2) == 1 {
            if `_kg' > `_c1_max' local _c1_max = `_kg'
        }
        else {
            if `_kg' > `_c2_max' local _c2_max = `_kg'
        }
    }

    * Base key & gap geometry before wide/slides scaling
    local rows   = 0
    local cols   = 2
    local cgap   = 5.5
    local rgap   = 1.8
    local ksize  = 7.6
    local kysize = 3.05
    local kgap   = 1.35

    if `forcecols' > 0 {
        local cols = `forcecols'
        if `cols' >= 4 {
            local cgap   = 1.8
            local rgap   = 1.5
            local ksize  = 6.6
            local kysize = 2.95
            local kgap   = 1.2
        }
        else if `cols' == 3 {
            local cgap   = cond(`nkeys' >= 5, 2.0, 2.1)
            local rgap   = 1.5
            local ksize  = cond(`nkeys' >= 5, 7.0, 7.4)
            local kysize = cond(`nkeys' >= 5, 3.00, 3.05)
            local kgap   = cond(`nkeys' >= 5, 1.25, 1.3)
        }
        else if `cols' == 2 & `nkeys' >= 3 {
            local ksize  = 7.4
        }
    }
    else if `is_side_pos' | `is_inside_pos' {
        local cols   = 1
        local cgap   = 2.0
        local rgap   = 1.4
        local ksize  = 7.0
        local kysize = 3.00
        local kgap   = 1.25
    }
    else {
        * Choose optimal horizontal column count using actual target-graph available gm-width & key/gap geometry
        local k_eff_base = cond(`_ep_w', round(7.4 * 1.25, 0.1), cond(`_ep_s', round(7.4 * 1.12, 0.1), 7.4))
        local kg_eff     = cond(`_ep_w', 1.45, 1.35)
        local cg_eff     = cond(`_ep_w', 4.50, 3.00)
        local _auto_cols = 1
        local _auto_rows = 0
        mata: _figset_choose_legend_cols(`nkeys', st_local("key_gms"), `avail_gm', `k_eff_base', `kg_eff', `cg_eff')
        local cols = `_auto_cols'
        local rows = `_auto_rows'
        if `cols' >= 4 {
            local cgap   = 1.8
            local rgap   = 1.5
            local ksize  = 6.6
            local kysize = 2.95
            local kgap   = 1.2
        }
        else if `nkeys' == 3 & `cols' == 3 {
            local cgap   = 2.1
            local rgap   = 1.5
            local ksize  = 7.4
            local kysize = 3.05
            local kgap   = 1.3
        }
        else if `nkeys' >= 5 {
            local cgap   = cond(`cols' == 2, 5.5, 2.0)
            local rgap   = cond(`cols' == 2, 1.8, 1.5)
            local ksize  = cond(`cols' == 2, 7.4, 7.0)
            local kysize = 3.00
            local kgap   = cond(`cols' == 2, 1.35, 1.25)
        }
        else if `nkeys' >= 3 {
            local cgap   = 5.5
            local rgap   = 1.8
            local ksize  = 7.4
            local kysize = 3.05
            local kgap   = 1.35
        }
    }

    if `_ep_w' & !`is_side_pos' & !`is_inside_pos' {
        local ksize  = round(`ksize' * 1.25, 0.1)
        local kysize = round(`kysize' + 0.20, 0.05)
        local kgap   = round(`kgap' + 0.10, 0.05)
        if `cols' >= 3 {
            local cgap = round(`cgap' + 0.8, 0.1)
        }
    }
    else if `_ep_s' & !`is_side_pos' & !`is_inside_pos' {
        local ksize  = round(`ksize' * 1.12, 0.1)
        local kysize = round(`kysize' + 0.15, 0.05)
    }

    * Content-aware 2-column gap calibration (short 2-col gets breathing room; long 2-col stays cohesive)
    if `cols' == 2 & `nkeys' >= 2 & !`is_side_pos' & !`is_inside_pos' {
        local _w2_base   = `_c1_max' + `_c2_max' + 2 * (`ksize' + `kgap')
        local _used_frac = `_w2_base' / max(`avail_gm', 1)
        local _slack2    = max(0, `avail_gm' - `_w2_base')
        if `_ep_w' {
            if `nkeys' == 2 {
                if `_used_frac' <= 0.50 {
                    local cgap = 4.5
                }
                else if `_used_frac' >= 0.68 {
                    local cgap = 2.8
                }
                else {
                    local cgap = round(4.5 - (4.5 - 2.8) * (`_used_frac' - 0.50) / 0.18, 0.1)
                }
                local rgap = 1.8
            }
            else {
                if `_used_frac' <= 0.36 {
                    local cgap = 12.0
                    local rgap = 2.4
                }
                else if `_used_frac' >= 0.43 {
                    local cgap = 3.6
                    local rgap = 1.6
                }
                else {
                    local _t   = (`_used_frac' - 0.36) / 0.07
                    local cgap = round(12.0 - (12.0 - 3.6) * `_t', 0.1)
                    local rgap = round(2.4 - (2.4 - 1.6) * `_t', 0.1)
                }
            }
            local cgap = min(`cgap', max(2.6, round(`_slack2' * 0.35, 0.1)))
        }
        else {
            if `_used_frac' <= 0.55 {
                local cgap = 5.5
            }
            else if `_used_frac' >= 0.72 {
                local cgap = 2.6
            }
            else {
                local cgap = round(5.5 - (5.5 - 2.6) * (`_used_frac' - 0.55) / 0.17, 0.1)
            }
            local rgap = 1.8
            local cgap = min(`cgap', max(2.0, round(`_slack2' * 0.45, 0.1)))
        }
    }

    if `rows' > 0 {
        capture gr_edit .legend.style.editstyle rows(`rows') cols(0) editcopy
    }
    else {
        capture gr_edit .legend.style.editstyle rows(0) cols(`cols') editcopy
    }
    local _rc1 = _rc
    if `_rc1' != 0 {
        return local status "failed"
        return local reason "failed to set legend rows/cols"
        return scalar rc = `_rc1'
        exit
    }

    capture gr_edit .legend.style.editstyle col_gap(`cgap') row_gap(`rgap') key_xsize(`ksize') key_ysize(`kysize') key_gap(`kgap') editcopy
    local _rc2 = _rc
    if `_rc2' != 0 {
        return local status "failed"
        return local reason "failed to set legend spacing/key sizes"
        return scalar rc = `_rc2'
        exit
    }

    capture gr_edit .legend.repositionkeys
    local _rc3 = _rc
    if `_rc3' != 0 {
        return local status "failed"
        return local reason "failed to reposition legend keys"
        return scalar rc = `_rc3'
        exit
    }

    * Compensate Stata's UTF-8 byte-based CJK textwidth over-allocation per label (reuses Loop 1 widths)
    forvalues li = 1/`nkeys' {
        if `key_hw_`li'' == 1 & `key_ww_`li'' > 0 {
            capture gr_edit .legend.plotregion1.label[`li'].specified_textwidth16.setstyle, style(`key_ww_`li'')
        }
    }

    return local status "processed"
    return local reason ""
    return scalar rc = 0
end

program define _figset_compact_cjk_legend, rclass
    args grname

    local n_comp = 0
    local ldraw ""
    capture local ldraw "`.`grname'.legend.draw_view.istrue'"
    if "`ldraw'" != "1" {
        return scalar n_compacted = 0
        exit
    }
    local nkeys = 0
    capture local nkeys = 0`.`grname'.legend.plotregion1.label.arrnels'
    if `nkeys' <= 0 {
        return scalar n_compacted = 0
        exit
    }
    local tsz = 3.35
    capture local tsz = `.`grname'.legend.plotregion1.label[1].style.size.gmval'
    if `tsz' <= 0 | `tsz' >= . local tsz = 3.35

    forvalues i = 1/`nkeys' {
        local nl = 1
        capture local nl = `.`grname'.legend.plotregion1.label[`i'].text.arrnels'
        if `nl' < 1 | `nl' >= . local nl = 1
        local lsz = `tsz'
        capture local lsz = `.`grname'.legend.plotregion1.label[`i'].style.size.gmval'
        if `lsz' <= 0 | `lsz' >= . local lsz = `tsz'
        local key_maxgm   = 0
        local key_haswide = 0
        forvalues ln = 1/`nl' {
            local raw ""
            capture local raw `"`.`grname'.legend.plotregion1.label[`i'].text[`ln']'"'
            local _fs_asc ""
            local _fs_nwide = 0
            mata: _figset_split_asc_wide(st_local("raw"))
            local lasc = 0
            if `"`_fs_asc'"' != `""' {
                local lasc : _length `"`_fs_asc'"'
                if `lasc' == . local lasc = 0
            }
            local lgm = `lsz' * (0.98 * `lasc' + 1.04 * `_fs_nwide' + 0.30)
            if `lgm' > `key_maxgm' local key_maxgm = `lgm'
            if `_fs_nwide' > 0 local key_haswide = 1
        }
        if `key_haswide' == 1 & `key_maxgm' > 0 {
            capture gr_edit .legend.plotregion1.label[`i'].specified_textwidth16.setstyle, style(`key_maxgm')
            if _rc == 0 local ++n_comp
        }
    }
    return scalar n_compacted = `n_comp'
end

* =============================================================================
* Helper 3: Versioned Cache Directory, Atomic Scheme Write & Safe adopath (AP-04/AP-06)
* =============================================================================
program define _figset_get_cache_dir, rclass
    local root `"`c(tmpdir)'"'
    if `"$FIGSET_CACHE_ROOT"' != "" {
        local root `"$FIGSET_CACHE_ROOT"'
    }
    local root : subinstr local root "\" "/" , all
    while strlen(`"`root'"') > 1 & substr(`"`root'"', -1, 1) == "/" {
        if strlen(`"`root'"') == 3 & substr(`"`root'"', 2, 1) == ":" continue, break
        local root = substr(`"`root'"', 1, strlen(`"`root'"') - 1)
    }
    local cache_ver "v320"
    local cdir `"`root'/acadfig_cache_`cache_ver'"'
    return local cache_dir `"`cdir'"'
    return local cache_ver "`cache_ver'"
end

program define _figset_clear_cache, rclass
    _figset_get_cache_dir
    local cdir `"`r(cache_dir)'"'
    local cache_ver "`r(cache_ver)'"
    local nclr = 0

    * Verify directory name belongs strictly to this package before touching files
    if substr(`"`cdir'"', -strlen("/acadfig_cache_`cache_ver'"), .) != "/acadfig_cache_`cache_ver'" {
        di as error "figset error: cache directory safety check failed."
        exit 198
    }

    local cdir_exists = 0
    mata: st_local("cdir_exists", strofreal(direxists(st_local("cdir"))))
    if `cdir_exists' != 1 {
        return scalar n_cleared = 0
        return local cache_dir `"`cdir'"'
        exit
    }

    local flist : dir `"`cdir'"' files "scheme-_af6_*.scheme", respectcase
    foreach f of local flist {
        local fpath `"`cdir'/`f'"'
        local is_ours = 0
        mata: st_local("is_ours", strofreal(_figset_is_acadfig_scheme(st_local("fpath"))))
        if `is_ours' == 1 {
            capture erase `"`fpath'"'
            if _rc == 0 local ++nclr
        }
    }
    local tlist : dir `"`cdir'"' files "_tmp__af6_*.tmp", respectcase
    foreach f of local tlist {
        capture erase `"`cdir'/`f'"'
        if _rc == 0 local ++nclr
    }
    return scalar n_cleared = `nclr'
    return local cache_dir `"`cdir'"'
end

program define _figset_build_apply_scheme
    args style palette barstyle spines markstyle histstyle fillstyle noapply

    if "`markstyle'" == "" local markstyle "jewel"
    if "`histstyle'" == "" local histstyle "default"
    if "`fillstyle'" == "noapply" & "`noapply'" == "" {
        local noapply "noapply"
        local fillstyle "default"
    }
    if "`fillstyle'" == "" local fillstyle "default"

    local st1 = substr("`style'", 1, 1)
    if "`style'" == "square" local st1 "q"
    local b1  = substr("`barstyle'", 1, 1)
    if "`barstyle'" == "diverging_rev" local b1 "r"
    local sp1 = substr("`spines'", 1, 1)
    local m1  = substr("`markstyle'", 1, 1)
    if "`markstyle'" == "contrast" local m1 "k"
    local h1  = substr("`histstyle'", 1, 1)
    local fl1 ""
    if "`fillstyle'" == "contrast" local fl1 "k"
    local sname "_af6_`st1'`b1'`sp1'`m1'`h1'`fl1'_`palette'"

    _figset_get_cache_dir
    local cachedir  `"`r(cache_dir)'"'
    local cache_ver "`r(cache_ver)'"
    local cfg_sig   "`style'|`palette'|`barstyle'|`spines'|`markstyle'|`histstyle'|`fillstyle'"
    local hdr_line  "* ACADFIG_SCHEME_HEADER ver=`cache_ver' name=`sname' cfg=`cfg_sig' lp=v320"
    local end_line  "* ACADFIG_SCHEME_END ver=`cache_ver' name=`sname'"
    local spath     `"`cachedir'/scheme-`sname'.scheme"'

    * Ensure dedicated cache directory exists
    capture mkdir `"`cachedir'"'

    * Validate existing cached scheme (rejects old versions, truncated, or corrupted files)
    local cache_ok = 0
    mata: st_local("cache_ok", strofreal(_figset_verify_scheme_file(st_local("spath"), st_local("hdr_line"), st_local("end_line"))))

    if `cache_ok' != 1 {
        * Generate unique temp path inside dedicated cache directory
        local uid ""
        mata: st_local("uid", _figset_uid())
        local tmp_spath `"`cachedir'/_tmp_`sname'_`uid'.tmp"'

        tempname fh
        capture quietly file open `fh' using `"`tmp_spath'"', write replace
        if _rc != 0 {
            di as error `"figset error: cannot write generated scheme cache to `cachedir' (rc="' _rc `")."'
            di as text  "  Fallback: check directory permissions, set a writable TMPDIR, or use the static baseline directly via {cmd:set scheme acadfig}."
            exit 603
        }

        file write `fh' `"`hdr_line'"' _n
        file write `fh' "* Auto-generated figset preset: `style' / `palette' / `barstyle' / `spines' / `markstyle' / `fillstyle' / `histstyle'" _n
        file write `fh' "#include acadfig" _n _n

        * --- Layout style overrides (AP-04: NO duplicate linewidth writes here!) ---
        if "`style'" == "compact" {
            file write `fh' "graphsize x 4.45" _n
            file write `fh' "graphsize y 3.35" _n
            file write `fh' "gsize heading 4.00" _n
            file write `fh' "gsize axis_title 3.60" _n
            file write `fh' "gsize tick_label 3.35" _n
            file write `fh' "gsize key_label 3.45" _n
            file write `fh' "gsize legend_key_xsize 7.4" _n
            file write `fh' "gsize legend_key_ysize 3.00" _n
            file write `fh' "gsize axis_title_gap 1.70" _n
            file write `fh' "gsize notickgap 1.65" _n
            file write `fh' `"margin twoway "1.0 4.0 1.2 1.2""' _n
        }
        else if "`style'" == "wide" {
            file write `fh' "graphsize x 6.80" _n
            file write `fh' "graphsize y 3.30" _n
            file write `fh' "gsize key_label 3.48" _n
            file write `fh' "gsize legend_key_xsize 9.3" _n
            file write `fh' "gsize legend_key_ysize 3.25" _n
            file write `fh' "gsize legend_key_gap 1.45" _n
            file write `fh' "gsize legend_colgap 5.5" _n
            file write `fh' "gsize legend_col_gap 5.5" _n
            file write `fh' "gsize legend_row_gap 1.8" _n
            file write `fh' "gsize axis_title_gap 1.70" _n
        }
        else if "`style'" == "square" {
            file write `fh' "graphsize x 4.20" _n
            file write `fh' "graphsize y 4.20" _n
            file write `fh' "gsize axis_title_gap 1.70" _n
        }
        else if "`style'" == "slides" {
            file write `fh' "graphsize x 7.20" _n
            file write `fh' "graphsize y 4.50" _n
            file write `fh' "gsize heading 4.30" _n
            file write `fh' "gsize subheading 4.05" _n
            file write `fh' "gsize axis_title 3.90" _n
            file write `fh' "gsize tick_label 3.65" _n
            file write `fh' "gsize key_label 3.72" _n
            file write `fh' "gsize pbarlabel 3.45" _n
            file write `fh' "gsize plabel 3.45" _n
            file write `fh' "gsize note 3.35" _n
            file write `fh' "gsize legend_key_xsize 8.2" _n
            file write `fh' "gsize legend_key_ysize 3.20" _n
            file write `fh' "gsize axis_title_gap 1.90" _n
            file write `fh' `"color axisline "55 65 81""' _n
            file write `fh' `"color tick "55 65 81""' _n
            file write `fh' "linewidth axisline 0.24" _n
            file write `fh' "linewidth tick 0.22" _n
            file write `fh' "gsize tick 1.00" _n
            file write `fh' `"color grid "218 224 232""' _n
            file write `fh' `"color major_grid "218 224 232""' _n
            file write `fh' "linewidth grid 0.22" _n
            file write `fh' "linewidth major_grid 0.22" _n
            file write `fh' `"color xyline "100 116 139""' _n
            file write `fh' "linewidth xyline 0.28" _n
            file write `fh' "linewidth refline 0.30" _n
            file write `fh' "linewidth p 0.46" _n
            file write `fh' "linewidth pline 0.46" _n
            file write `fh' `"margin twoway "1.0 4.2 1.2 1.2""' _n
        }

        * --- Spine mode ---
        if "`spines'" == "box" {
            local _box_col = cond("`style'" == "slides", "55 65 81", "75 85 99")
            local _box_lw  = cond("`style'" == "slides", "0.22", "0.18")
            file write `fh' `"color plotregion_line "`_box_col'""' _n
            file write `fh' "linestyle plotregion solid" _n
            file write `fh' "linewidth plotregion `_box_lw'" _n
            file write `fh' "yesno draw_major_vgrid no" _n
            file write `fh' "yesno draw_major_hgrid no" _n
        }

        * --- Unified canonical palette & color derivation in ONE Mata call (AP-14 & AP-15) ---
        * Computes at most 36 unique (series 1..12 x bar/pie/area) HSL transforms and reuses 1..3 for 13..15.
        mata: _figset_palette_derive("`palette'", "`barstyle'")

        * Named built-in Stata 16+ linepatterns survive lcolor()/lwidth()/.editcopy cloning
        local lp1  "solid"
        local lp2  "dash"
        local lp3  "shortdash"
        local lp4  "dash_dot"
        local lp5  "vshortdash"
        local lp6  "longdash"
        local lp7  "longdash_dot"
        local lp8  "shortdash_dot"
        local lp9  "dash_dot_dot"
        local lp10 "longdash_shortdash"
        local lp11 "longdash_dot_dot"
        local lp12 "dot"
        local lp13 "solid"
        local lp14 "dash"
        local lp15 "shortdash"

        * AP-04 / v3.1.0: Airy editorial default linewidth table; slides scales up once for projection
        local lw1  "0.40"
        local lw2  "0.36"
        local lw3  "0.38"
        local lw4  "0.36"
        local lw5  "0.38"
        local lw6  "0.36"
        local lw7  "0.34"
        local lw8  "0.36"
        local lw9  "0.34"
        local lw10 "0.34"
        local lw11 "0.34"
        local lw12 "0.44"
        local lw13 "0.38"
        local lw14 "0.36"
        local lw15 "0.38"
        if "`style'" == "slides" {
            local lw1  "0.50"
            local lw2  "0.46"
            local lw3  "0.48"
            local lw4  "0.46"
            local lw5  "0.46"
            local lw6  "0.44"
            local lw7  "0.42"
            local lw8  "0.44"
            local lw9  "0.42"
            local lw10 "0.42"
            local lw11 "0.42"
            local lw12 "0.52"
            local lw13 "0.46"
            local lw14 "0.44"
            local lw15 "0.46"
        }

        local _mk_lw_j = cond("`style'" == "slides", "0.24", "0.20")
        local _mk_lw_c = cond("`style'" == "slides", "0.40", "0.36")
        local _mk_lw_k = cond("`style'" == "slides", "0.26", "0.22")
        local _rcap_lw = cond("`style'" == "slides", "0.28", cond("`style'" == "compact", "0.20", "0.22"))

        * Write all 15 series colors with airy editorial markers, white pie/bar dividers & gossamer fills
        file write `fh' "linewidth pie 0.90" _n
        file write `fh' "linestyle pie_lines pie" _n
        file write `fh' "linepattern pie solid" _n
        file write `fh' "alignstroke pie center" _n
        file write `fh' `"color pieline "255 255 255""' _n
        file write `fh' `"color p "`c1'""' _n
        forvalues j = 1/15 {
            local idx = mod(`j' - 1, 12) + 1
            local cj `"`c`idx''"'
            file write `fh' `"color p`j' "`cj'""' _n
            file write `fh' `"color p`j'line "`cj'""' _n
            file write `fh' `"color p`j'lineplot "`cj'""' _n
            file write `fh' "linepattern p`j'line `lp`j''" _n
            file write `fh' "linepattern p`j'lineplot `lp`j''" _n
            file write `fh' "linewidth p`j' `lw`j''" _n
            file write `fh' "linewidth p`j'line `lw`j''" _n
            file write `fh' "linewidth p`j'lineplot `lw`j''" _n
            file write `fh' `"color p`j'otherline "`cj'%72""' _n
            file write `fh' "linewidth p`j'other `_rcap_lw'" _n
            file write `fh' "linepattern p`j'other solid" _n
            if "`markstyle'" == "clean" {
                local _csz_cl = cond("`style'" == "slides", "1.32", "1.18")
                file write `fh' `"color p`j'markfill "255 255 255%96""' _n
                file write `fh' `"color p`j'markline "`cj'""' _n
                file write `fh' "linewidth p`j'mark `_mk_lw_c'" _n
                file write `fh' "symbolsize p`j' `_csz_cl'" _n
            }
            else if "`markstyle'" == "contrast" {
                local csz = cond(`j' == 1, 1.38, cond(`j' == 2, 1.36, cond(`j' == 3, 1.32, cond(`j' == 4, 1.38, cond(`j' <= 10, 1.32, 1.26)))))
                if "`style'" == "slides" local csz = round(`csz' + 0.14, 0.02)
                file write `fh' `"color p`j'markfill "`mcf_spec_`idx''""' _n
                file write `fh' `"color p`j'markline "`mcr_spec_`idx''""' _n
                file write `fh' "linewidth p`j'mark `_mk_lw_k'" _n
                file write `fh' "symbolsize p`j' `csz'" _n
            }
            else {
                file write `fh' `"color p`j'markfill "`mf`idx''%76""' _n
                file write `fh' `"color p`j'markline "`mr`idx''%94""' _n
                file write `fh' "linewidth p`j'mark `_mk_lw_j'" _n
                if "`style'" == "slides" {
                    local _jsz = cond(`j' == 1, 1.36, cond(`j' == 2, 1.38, cond(`j' == 3, 1.32, cond(`j' == 4, 1.38, 1.32))))
                    file write `fh' "symbolsize p`j' `_jsz'" _n
                }
            }
            if "`fillstyle'" == "contrast" {
                file write `fh' `"color p`j'box "`bxc_f_`idx''""' _n
                file write `fh' `"color p`j'boxline "`bxc_l_`idx''""' _n
                file write `fh' `"color p`j'boxmarkfill "`mcf_spec_`idx''""' _n
                file write `fh' `"color p`j'boxmarkline "`mcr_spec_`idx''""' _n
                file write `fh' "symbolsize p`j'box 0.88" _n
                file write `fh' `"color p`j'pie "`pf`idx''""' _n
                file write `fh' `"color p`j'area "`afc_f_`idx''""' _n
                file write `fh' `"color p`j'arealine "`afc_l_`idx''""' _n
                local _alw_c = cond("`style'" == "slides", "0.48", "0.40")
                file write `fh' "linewidth p`j'area `_alw_c'" _n
                file write `fh' "linepattern p`j'area solid" _n
            }
            else {
                file write `fh' `"color p`j'box "`bx`idx''%72""' _n
                file write `fh' `"color p`j'boxline "`mr`idx''""' _n
                file write `fh' `"color p`j'boxmarkfill "`mf`idx''%58""' _n
                file write `fh' `"color p`j'boxmarkline "`mr`idx''%88""' _n
                file write `fh' "symbolsize p`j'box 0.84" _n
                file write `fh' `"color p`j'pie "`pf`idx''""' _n
                file write `fh' `"color p`j'area "`af`idx''%20""' _n
                file write `fh' `"color p`j'arealine "`cj'""' _n
                local _alw_d = cond("`style'" == "slides", "0.46", "0.36")
                file write `fh' "linewidth p`j'area `_alw_d'" _n
                file write `fh' "linepattern p`j'area solid" _n
            }
        }
        if "`markstyle'" == "clean" {
            local _csz_cl = cond("`style'" == "slides", "1.32", "1.18")
            file write `fh' `"color pmarkfill "255 255 255%96""' _n
            file write `fh' `"color pmarkline "`c1'""' _n
            file write `fh' "linewidth pmark `_mk_lw_c'" _n
            file write `fh' "symbolsize p `_csz_cl'" _n
        }
        else if "`markstyle'" == "contrast" {
            local _csz_kp = cond("`style'" == "slides", "1.50", "1.36")
            file write `fh' `"color pmarkfill "`mcf_spec_1'""' _n
            file write `fh' `"color pmarkline "`mcr_spec_1'""' _n
            file write `fh' "linewidth pmark `_mk_lw_k'" _n
            file write `fh' "symbolsize p `_csz_kp'" _n
        }
        else {
            file write `fh' `"color pmarkfill "`mf1'%76""' _n
            file write `fh' `"color pmarkline "`mr1'%94""' _n
            file write `fh' "linewidth pmark `_mk_lw_j'" _n
            if "`style'" == "slides" file write `fh' "symbolsize p 1.36" _n
        }

        * Bar colors & airy white-seam borders emitted directly from unified Mata derivation
        local _bar_lw = cond("`style'" == "slides", "0.20", "0.18")
        if "`histstyle'" == "crisp" local _bar_lw "0.14"
        file write `fh' "linewidth pbar `_bar_lw'" _n
        file write `fh' `"color pbar "`pbar_spec'""' _n
        file write `fh' `"color pbarline "`pbarline_spec'""' _n
        forvalues j = 1/15 {
            file write `fh' "linewidth p`j'bar `_bar_lw'" _n
            file write `fh' `"color p`j'bar "`bf_spec_`j''""' _n
            file write `fh' `"color p`j'barline "`br_spec_`j''""' _n
        }

        file write `fh' `"intensity box full"' _n
        if "`fillstyle'" == "contrast" {
            file write `fh' `"color pbox "`bxc_f_1'""' _n
            file write `fh' `"color pboxline "`bxc_l_1'""' _n
            local _blw_c = cond("`style'" == "slides", "0.32", "0.28")
            file write `fh' "linewidth pbox `_blw_c'" _n
            file write `fh' `"linewidth pboxmark 0.22"' _n
        }
        else {
            file write `fh' `"color pboxline "`mr1'""' _n
            local _blw_d = cond("`style'" == "slides", "0.28", "0.24")
            file write `fh' "linewidth pbox `_blw_d'" _n
            file write `fh' `"linewidth pboxmark 0.20"' _n
        }
        local _ci_op  = cond("`style'" == "slides", "24", "20")
        local _ci2_op = cond("`style'" == "slides", "24", "20")
        local _ci_lw  = cond("`style'" == "slides", "0.28", cond("`style'" == "compact", "0.20", "0.22"))
        local _ci2_lw = "`_ci_lw'"
        local _ci_cap = cond("`style'" == "slides", "medsmall", cond("`style'" == "compact", "vsmall", "small"))
        file write `fh' `"color ci_area "`cibg'%`_ci_op'""' _n
        file write `fh' `"color ci_arealine "`cibg'%`_ci_op'""' _n
        file write `fh' `"color ci_line "`c1'%72""' _n
        file write `fh' `"color ci_symbol "`c1'%72""' _n
        file write `fh' "linewidth ci_area none" _n
        file write `fh' "linewidth ci `_ci_lw'" _n
        file write `fh' "linepattern ci solid" _n
        file write `fh' "linepattern ci_area solid" _n
        file write `fh' "symbolsize ci `_ci_cap'" _n
        file write `fh' `"color histogram "`hfill'%76""' _n
        file write `fh' `"color histogram_line "`hline'%56""' _n
        if "`histstyle'" == "crisp" {
            file write `fh' "linewidth histogram 0.10" _n
        }
        else if "`style'" == "slides" {
            file write `fh' "linewidth histogram 0.18" _n
        }
        else {
            file write `fh' "linewidth histogram 0.14" _n
        }
        file write `fh' "alignstroke histogram inside" _n
        file write `fh' `"color ci2_area "`cibg2'%`_ci2_op'""' _n
        file write `fh' `"color ci2_arealine "`cibg2'%`_ci2_op'""' _n
        file write `fh' `"color ci2_line "`c2'%72""' _n
        file write `fh' `"color ci2_symbol "`c2'%72""' _n
        file write `fh' "linewidth ci2_area none" _n
        file write `fh' "linewidth ci2 `_ci2_lw'" _n
        file write `fh' "linepattern ci2 solid" _n
        file write `fh' "linepattern ci2_area solid" _n
        file write `fh' "symbolsize ci2 `_ci_cap'" _n
        file write `fh' `"color contour_begin "`cbeg'""' _n
        file write `fh' `"color contour_end "`c1'""' _n
        file write `fh' `"color matrix "`c1'""' _n
        file write `fh' `"color matrixmarkline "`c1'""' _n
        file write `fh' `"color fp "`c1'""' _n
        file write `fh' `"color fp_line "`c1'""' _n
        file write `fh' `"color fp_symbol "`c1'""' _n
        file write `fh' `"color fpgrp "`c2'""' _n
        file write `fh' `"color fpgrp_arealine "`c2'""' _n
        file write `fh' `"color fpgrp_area "`c2'""' _n
        file write `fh' `"color fpgrp_line "`c2'""' _n
        file write `fh' `"color fpgrp_symbol "`c2'""' _n
        file write `fh' `"color fpall "`c3'""' _n
        file write `fh' `"color fpall_arealine "`c3'""' _n
        file write `fh' `"color fpall_area "`c3'""' _n
        file write `fh' `"color fpall_line "`c3'""' _n
        file write `fh' `"color fpall_symbol "`c3'""' _n
        file write `fh' `"color fpesinside_symbol "`c4'""' _n
        file write `fh' `"color fpesinside_line "`c4'""' _n
        file write `fh' `"`end_line'"' _n
        file close `fh'

        * Verify temp file integrity before publishing
        local tmp_ok = 0
        mata: st_local("tmp_ok", strofreal(_figset_verify_scheme_file(st_local("tmp_spath"), st_local("hdr_line"), st_local("end_line"))))
        if `tmp_ok' != 1 {
            capture erase `"`tmp_spath'"'
            di as error `"figset error: generated scheme file failed integrity verification (`tmp_spath')."'
            exit 603
        }

        * Publish to final cache filename (concurrency-safe: verify target after copy)
        capture copy `"`tmp_spath'"' `"`spath'"', replace
        local _crc = _rc
        capture erase `"`tmp_spath'"'
        local pub_ok = 0
        mata: st_local("pub_ok", strofreal(_figset_verify_scheme_file(st_local("spath"), st_local("hdr_line"), st_local("end_line"))))
        if `pub_ok' != 1 {
            di as error `"figset error: failed to publish verified scheme cache to `spath' (rc=`_crc')."'
            di as text  "  Fallback: check write permissions or use {cmd:set scheme acadfig}."
            exit 603
        }
    }

    * Safely append dedicated cache directory to end of adopath (NEVER prepend c(tmpdir)!)
    local in_ado = 0
    mata: st_local("in_ado", strofreal(_figset_path_in_adopath(st_local("cachedir"), c("adopath"), c("os"))))
    if `in_ado' != 1 {
        quietly adopath + `"`cachedir'"'
        if `"$FIGSET_CACHE_ADOPATH"' == "" {
            global FIGSET_CACHE_ADOPATH `"`cachedir'"'
        }
    }

    * Verify findfile resolves to our exact expected cache file
    capture findfile "scheme-`sname'.scheme"
    if _rc != 0 {
        di as error `"figset error: scheme-`sname'.scheme could not be located via findfile after caching in `cachedir'."'
        exit 601
    }
    local resolved `"`r(fn)'"'
    local same_path = 0
    mata: st_local("same_path", strofreal(_figset_same_path(st_local("resolved"), st_local("spath"), c("os"))))
    if `same_path' != 1 {
        di as error `"figset error: scheme-`sname'.scheme resolved to unexpected shadowing path `resolved' instead of `spath'."'
        di as text  "  Remove or rename the conflicting file on your adopath, then re-run figset."
        exit 602
    }

    if "`noapply'" != "noapply" {
        set scheme `sname'
    }
end

* =============================================================================
* Helper 3b: Read-Only Palette Color Query Subcommand (AP-15)
*   figset colors [, palette(name) barstyle(mode)]
* Never mutates c(scheme), globals, device fonts, adopath, cache, or graphs.
* =============================================================================
program define _figset_cmd_colors, rclass
    version 16.0
    syntax [, PALETTE(string asis) BARSTYLE(string asis) MARKSTYLE(string asis) FILLSTYLE(string asis)]

    local sup_pal = (strlen(`"`palette'"') > 0)
    local sup_bs  = (strlen(`"`barstyle'"') > 0)
    local sup_mk  = (strlen(`"`markstyle'"') > 0)
    local sup_fl  = (strlen(`"`fillstyle'"') > 0)
    if `sup_pal' {
        _figset_strip_outer palette "palette" `"`palette'"'
        if strtrim(`"`palette'"') == "" {
            di as error "figset error: palette() cannot be empty."
            exit 198
        }
    }
    if `sup_bs' {
        _figset_strip_outer barstyle "barstyle" `"`barstyle'"'
        if strtrim(`"`barstyle'"') == "" {
            di as error "figset error: barstyle() cannot be empty."
            exit 198
        }
    }
    if `sup_mk' {
        _figset_strip_outer markstyle "markstyle" `"`markstyle'"'
        if strtrim(`"`markstyle'"') == "" {
            di as error "figset error: markstyle() cannot be empty."
            exit 198
        }
    }
    if `sup_fl' {
        _figset_strip_outer fillstyle "fillstyle" `"`fillstyle'"'
        if strtrim(`"`fillstyle'"') == "" {
            di as error "figset error: fillstyle() cannot be empty."
            exit 198
        }
    }

    local eff_pal = cond(`sup_pal', `"`palette'"', cond("$FIGSET_PALETTE" != "", "$FIGSET_PALETTE", "classic"))
    local eff_pal = lower(strtrim(`"`eff_pal'"'))
    if "`eff_pal'" == "oxford" local eff_pal "forest"

    local valid_pals "classic cblind forest arctic sienna scarlet burgundy mono"
    local nw : word count `"`eff_pal'"'
    local pal_ok : list eff_pal in valid_pals
    if `nw' != 1 | !`pal_ok' {
        di as error "figset error: palette() must be one of: classic, cblind, forest, arctic, sienna, scarlet, burgundy, mono."
        exit 198
    }

    if `sup_bs' {
        local eff_bs = lower(strtrim(`"`barstyle'"'))
    }
    else if `sup_pal' {
        local eff_bs = cond("`eff_pal'" == "mono", "ladder", "categorical")
    }
    else {
        local eff_bs = cond("$FIGSET_BARSTYLE" != "", "$FIGSET_BARSTYLE", cond("`eff_pal'" == "mono", "ladder", "categorical"))
    }
    if !inlist("`eff_bs'", "categorical", "ladder", "diverging", "diverging_rev") {
        di as error "figset error: barstyle() must be one of: categorical, ladder, diverging, diverging_rev."
        exit 198
    }

    if `sup_mk' {
        local eff_mk = lower(strtrim(`"`markstyle'"'))
    }
    else if `sup_pal' {
        local eff_mk "jewel"
    }
    else {
        local eff_mk = cond("$FIGSET_MARKSTYLE" != "", "$FIGSET_MARKSTYLE", "jewel")
    }
    if !inlist("`eff_mk'", "jewel", "clean", "contrast") {
        di as error "figset error: markstyle() must be one of: jewel, clean, contrast."
        exit 198
    }

    if `sup_fl' {
        local eff_fl = lower(strtrim(`"`fillstyle'"'))
    }
    else if `sup_pal' {
        local eff_fl "default"
    }
    else {
        local eff_fl = cond("$FIGSET_FILLSTYLE" != "", "$FIGSET_FILLSTYLE", "default")
    }
    if !inlist("`eff_fl'", "default", "contrast") {
        di as error "figset error: fillstyle() must be one of: default, contrast."
        exit 198
    }

    * Derive all 12 series & scheme fills in ONE read-only Mata call
    mata: _figset_palette_derive("`eff_pal'", "`eff_bs'")

    di as text "{hline 78}"
    di as result "figset colors — palette=`eff_pal' | barstyle=`eff_bs' | markstyle=`eff_mk' | fillstyle=`eff_fl' (read-only; scheme unchanged)"
    di as text "  Base c#   : opaque RGB for lines, markers & outlines"
    di as text "  Bar bar#  : airy bar fill (%88 default / %86 cblind; white 0.18 divider)"
    di as text "  CI  ci#   : gossamer borderless confidence-band fill (%20; use lwidth(none) on rarea)"
    di as text "{hline 78}"
    di as text %4s "Idx" " | " %-15s "Base r(c#)" " | " %-18s "Bar r(bar#)" " | " %-18s "CI r(ci#)"
    di as text "{hline 78}"
    forvalues j = 1/12 {
        di as text %4.0f `j' " | " as result %-15s "`c`j''" as text " | " as result %-18s "`bf_spec_`j''" as text " | " as result %-18s "`ci`j''%20"
    }
    di as text "{hline 78}"
    di as text "  Scheme fills : ci_area=" as result `""`cibg'%20""' as text "  ci2_area=" as result `""`cibg2'%20""' as text "  hist=" as result `""`hfill'%76""'
    di as text "  Neutrals     : shade=" as result `""226 232 240%42""' as text "  refline=" as result `""148 163 184""' as text "  baseline=" as result `""75 85 99""' as text "  muted_text=" as result `""51 65 85""'
    di as text "  Ready macros : r(hist_baropt) | r(ci_capopt) | r(ci2_capopt)"
    di as text "{hline 78}"

    forvalues j = 1/12 {
        return local c`j'        "`c`j''"
        return local bar`j'      "`bf_spec_`j''"
        return local barline`j'  "`br_spec_`j''"
        if "`eff_fl'" == "contrast" {
            return local box`j'      "`bxc_f_`j''"
            return local boxline`j'  "`bxc_l_`j''"
            return local area`j'     "`afc_f_`j''"
            return local arealine`j' "`afc_l_`j''"
            return local hist`j'     "`hfc_f_`j''"
            return local histline`j' "`hfc_l_`j''"
        }
        else {
            return local box`j'      "`bx`j''%72"
            return local boxline`j'  "`mr`j''"
            return local area`j'     "`af`j''%20"
            return local arealine`j' "`c`j''"
            return local hist`j'     "`bx`j''%62"
            return local histline`j' "`mr`j''%58"
        }
        return local pie`j'      "`pf`j''"
        return local ci`j'       "`ci`j''%20"
        if "`eff_mk'" == "contrast" {
            return local mfill`j' "`mcf_spec_`j''"
            return local mrim`j'  "`mcr_spec_`j''"
        }
        else if "`eff_mk'" == "clean" {
            return local mfill`j' "255 255 255%96"
            return local mrim`j'  "`c`j''"
        }
        else {
            return local mfill`j' "`mf`j''%76"
            return local mrim`j'  "`mr`j''%94"
        }
    }
    return local mode          "colors"
    return local palette       "`eff_pal'"
    return local barstyle      "`eff_bs'"
    return local markstyle     "`eff_mk'"
    return local fillstyle     "`eff_fl'"
    return local ci_area       "`cibg'%20"
    return local ci_arealine   "`cibg'%20"
    return local ci2_area      "`cibg2'%20"
    return local ci2_arealine  "`cibg2'%20"
    return local hist_fill     "`hfill'%76"
    return local hist_rim      "`hline'%56"
    return local hist_fill_rgb "`hfill'"
    return local hist_rim_rgb  "`hline'"
    return local hist_baropt   `"fcolor("`hfill'%76") lcolor("`hline'%56") lwidth(0.10)"'
    return local ci_capopt     `"lcolor("`c1'%72") lwidth(0.22) msize(small)"'
    return local ci2_capopt    `"lcolor("`c2'%72") lwidth(0.22) msize(small)"'
    return local shade         "226 232 240%42"
    return local refline       "148 163 184"
    return local baseline      "75 85 99"
    return local ink           "17 24 39"
    return local muted_text    "51 65 85"
    return local contour_begin "`cbeg'"
    return local contour_end   "`c1'"
    return scalar n_colors    = 12
    return scalar n_processed = 0
    return scalar n_skipped   = 0
    return scalar n_failed    = 0
end

* =============================================================================
* Helper 3c: Subcommand Wrappers Sharing Single `figset` Core (AP-18)
* Exact spelling enforced at top-level dispatcher; strict phase boundaries.
* =============================================================================
program define _figset_cmd_simple, rclass
    version 16.0
    gettoken _mode 0 : 0
    syntax
    figset, `_mode'
    return add
end

program define _figset_cmd_set, rclass
    version 16.0
    local _raw_in `"`0'"'
    syntax [, ///
        PRESET(string asis) ///
        STYLE(string asis) PALETTE(string asis) BARSTYLE(string asis) SPINES(string asis) ///
        MARKSTYLE(string asis) FILLSTYLE(string asis) HISTSTYLE(string asis) ///
        FONT(string asis) CNFONT(string asis) ENFONT(string asis) FONTSCOPE(string asis) ///
        EXPORTFORMATS(string asis) EXPORTDPI(string asis) ///
        * ///
    ]
    if `"`options'"' != "" {
        local _rest `"`options'"'
        while strtrim(`"`_rest'"') != "" {
            gettoken _tok _rest : _rest
            if !inlist(`"`_tok'"', "mathitalic", "nomathitalic") {
                di as error `"option `_tok' not allowed in figset set"'
                exit 198
            }
        }
    }
    figset `_raw_in'
    return add
end

program define _figset_cmd_polish, rclass
    version 16.0
    local _raw_in `"`0'"'
    syntax [anything(name=grpos id="graph name")] [, ///
        LEGENDCOLS(string asis) LEGENDPOS(string asis) ///
        XSIZE(string asis) YSIZE(string asis) ///
        TITLE(string asis) XTITLE(string asis) YTITLE(string asis) ///
        FONT(string asis) CNFONT(string asis) ENFONT(string asis) FONTSCOPE(string asis) ///
        PANELSTRIP FIXMARKERS BARBASE ///
        NAME(string asis) STRICT ///
        * ///
    ]
    if `"`options'"' != "" {
        local _rest `"`options'"'
        while strtrim(`"`_rest'"') != "" {
            gettoken _tok _rest : _rest
            if !inlist(`"`_tok'"', "autolegend", "noautolegend", "mathitalic", "nomathitalic") {
                di as error `"option `_tok' not allowed in figset polish"'
                exit 198
            }
        }
    }

    local grpos = strtrim(`"`grpos'"')
    if `"`grpos'"' != "" {
        local _nw : word count `"`grpos'"'
        if `_nw' > 1 {
            di as error "figset polish error: specify at most one graph name."
            exit 198
        }
        capture confirm name `grpos'
        if _rc != 0 {
            di as error `"figset polish error: invalid graph name "`grpos'"."'
            exit 198
        }
        if strlen(`"`name'"') > 0 {
            di as error "figset polish error: specify graph name either positionally or via name(), not both."
            exit 198
        }
    }

    * Extract raw options after the first comma verbatim (preserves multi-line title() quotes)
    local _rawopts ""
    gettoken _before _after : _raw_in, parse(",")
    if `"`_before'"' == "," {
        local _rawopts `"`_after'"'
    }
    else if `"`_after'"' != "" {
        gettoken _comma _rawopts : _after, parse(",")
    }

    local _nameopt = cond(`"`grpos'"' != "", "name(`grpos')", "")
    figset, polish `_nameopt' `_rawopts'
    return add
end

program define _figset_cmd_export, rclass
    version 16.0
    syntax [anything(name=grpos id="graph name")] using/ [, ///
        FORMATS(string asis) DPI(string asis) ///
        XSIZE(string asis) YSIZE(string asis) ///
        NAME(string asis) BWCHECK BUNDLESCHEME STRICT ///
        * ///
    ]
    local replace   ""
    local noreplace ""
    if `"`options'"' != "" {
        local _rest `"`options'"'
        while strtrim(`"`_rest'"') != "" {
            gettoken _tok _rest : _rest
            if `"`_tok'"' == "replace"        local replace   "replace"
            else if `"`_tok'"' == "noreplace" local noreplace "noreplace"
            else {
                di as error `"option `_tok' not allowed in figset export"'
                exit 198
            }
        }
    }

    local grpos = strtrim(`"`grpos'"')
    if `"`grpos'"' != "" {
        local _nw : word count `"`grpos'"'
        if `_nw' > 1 {
            di as error "figset export error: specify at most one graph name."
            exit 198
        }
        capture confirm name `grpos'
        if _rc != 0 {
            di as error `"figset export error: invalid graph name "`grpos'"."'
            exit 198
        }
        if strlen(`"`name'"') > 0 {
            di as error "figset export error: specify graph name either positionally or via name(), not both."
            exit 198
        }
    }

    if strtrim(`"`using'"') == "" {
        di as error "figset export error: using file path stem cannot be empty."
        exit 198
    }

    local eff_name `"`grpos'"'
    if strlen(`"`name'"') > 0 {
        _figset_strip_outer name "name" `"`name'"'
        if strtrim(`"`name'"') == "" {
            di as error "figset error: name() cannot be empty."
            exit 198
        }
        local eff_name `"`name'"'
    }

    local _fwd `""'
    if `"`eff_name'"' != "" local _fwd `"`_fwd' name(`"`eff_name'"')"'
    local _fwd `"`_fwd' export(`"`using'"')"'
    foreach opt in formats dpi xsize ysize {
        if strlen(`"``opt''"') > 0 {
            _figset_strip_outer `opt' "`opt'" `"``opt''"'
            if strtrim(`"``opt''"') == "" {
                di as error "figset error: `opt'() cannot be empty."
                exit 198
            }
            local _fwd `"`_fwd' `opt'(`"``opt''"')"'
        }
    }
    if "`bwcheck'"      != "" local _fwd `"`_fwd' bwcheck"'
    if "`bundlescheme'" != "" local _fwd `"`_fwd' bundlescheme"'
    if "`strict'"       != "" local _fwd `"`_fwd' strict"'
    if "`replace'"      != "" local _fwd `"`_fwd' replace"'
    if "`noreplace'"    != "" local _fwd `"`_fwd' noreplace"'

    figset, `_fwd'
    return add
end

* =============================================================================
* Helper 3c-bis: Cross-Session Dynamic LiveGPH Opener (AP-23)
*   figset use "file.gph" [, name(grname) replace nodraw]
* Reads the LiveGPH header, rebuilds any self-describing _af6_* scheme in
* the isolated cache dir without changing active c(scheme), then opens via
* native `graph use`.
* =============================================================================
program define _figset_decode_af6_scheme, rclass
    args sname
    return scalar valid = 0
    if substr("`sname'", 1, 5) != "_af6_" exit

    local rest = substr("`sname'", 6, .)
    local upos = strpos("`rest'", "_")
    if !inlist(`upos', 6, 7) exit

    local clen = `upos' - 1
    local code = substr("`rest'", 1, `clen')
    local pal  = substr("`rest'", `upos' + 1, .)

    local st1 = substr("`code'", 1, 1)
    local b1  = substr("`code'", 2, 1)
    local sp1 = substr("`code'", 3, 1)
    local m1  = substr("`code'", 4, 1)
    local h1  = substr("`code'", 5, 1)
    local fl1 = cond(`clen' == 6, substr("`code'", 6, 1), "")

    local d_st ""
    if "`st1'" == "d"      local d_st "default"
    else if "`st1'" == "c" local d_st "compact"
    else if "`st1'" == "w" local d_st "wide"
    else if "`st1'" == "q" local d_st "square"
    else if "`st1'" == "s" local d_st "slides"
    if "`d_st'" == "" exit

    local d_bs ""
    if "`b1'" == "c"      local d_bs "categorical"
    else if "`b1'" == "l" local d_bs "ladder"
    else if "`b1'" == "d" local d_bs "diverging"
    else if "`b1'" == "r" local d_bs "diverging_rev"
    if "`d_bs'" == "" exit

    local d_sp ""
    if "`sp1'" == "o"      local d_sp "open"
    else if "`sp1'" == "b" local d_sp "box"
    if "`d_sp'" == "" exit

    local d_mk ""
    if "`m1'" == "j"      local d_mk "jewel"
    else if "`m1'" == "c" local d_mk "clean"
    else if "`m1'" == "k" local d_mk "contrast"
    if "`d_mk'" == "" exit

    local d_hi ""
    if "`h1'" == "d"      local d_hi "default"
    else if "`h1'" == "c" local d_hi "crisp"
    if "`d_hi'" == "" exit

    local d_fl ""
    if "`fl1'" == ""       local d_fl "default"
    else if "`fl1'" == "k" local d_fl "contrast"
    else if "`fl1'" == "d" local d_fl "default"
    if "`d_fl'" == "" exit

    local valid_pals "classic cblind forest arctic sienna scarlet burgundy mono"
    local nw : word count `"`pal'"'
    local pal_ok : list pal in valid_pals
    if `nw' != 1 | !`pal_ok' exit

    * Exact round-trip check
    local check "_af6_`st1'`b1'`sp1'`m1'`h1'`fl1'_`pal'"
    if "`check'" != "`sname'" exit

    return scalar valid     = 1
    return local style      "`d_st'"
    return local palette    "`pal'"
    return local barstyle   "`d_bs'"
    return local spines     "`d_sp'"
    return local markstyle  "`d_mk'"
    return local histstyle  "`d_hi'"
    return local fillstyle  "`d_fl'"
end

program define _figset_cmd_use, rclass
    version 16.0
    syntax anything(name=rawfile id="gph file") [, NAME(string asis) REPLACE NODRAW]

    * 1. Upfront argument validation (ZERO side effects)
    local fclean `"`rawfile'"'
    _figset_strip_outer fclean "file" `"`fclean'"'
    local fclean = strtrim(`"`fclean'"')
    if `"`fclean'"' == "" {
        di as error "figset use error: .gph file path cannot be empty."
        exit 198
    }

    local eff_name ""
    if strlen(`"`name'"') > 0 {
        _figset_strip_outer name "name" `"`name'"'
        local eff_name = strtrim(`"`name'"')
        local _cmpos = strpos(`"`eff_name'"', ",")
        if `_cmpos' > 0 {
            local _nm_sub = strtrim(substr(`"`eff_name'"', `_cmpos' + 1, .))
            local eff_name = strtrim(substr(`"`eff_name'"', 1, `_cmpos' - 1))
            if "`_nm_sub'" == "replace" {
                local replace "replace"
            }
            else if "`_nm_sub'" != "" {
                di as error `"figset use error: invalid suboption "`_nm_sub'" inside name()."'
                exit 198
            }
        }
        if `"`eff_name'"' == "" {
            di as error "figset use error: name() cannot be empty."
            exit 198
        }
        capture confirm name `eff_name'
        if _rc != 0 {
            di as error `"figset use error: invalid graph name "`eff_name'"."'
            exit 198
        }
    }

    * Resolve file path (auto-append .gph if omitted and file.gph exists)
    local fpath : subinstr local fclean "\" "/", all
    capture confirm file `"`fpath'"'
    if _rc != 0 {
        if lower(substr(`"`fpath'"', -4, 4)) != ".gph" {
            capture confirm file `"`fpath'.gph"'
            if _rc == 0 local fpath `"`fpath'.gph"'
        }
    }
    capture confirm file `"`fpath'"'
    if _rc != 0 {
        di as error `"figset use error: file not found: `fpath'."'
        exit 601
    }

    * 2. Inspect LiveGPH header in pure Mata
    local gph_valid = 0
    local gph_type ""
    local gph_scm ""
    mata: _figset_read_gph_scheme(st_local("fpath"))
    if `gph_valid' != 1 {
        di as error `"figset use error: `fpath' is not a valid Stata .gph file."'
        exit 610
    }

    * 3. Rebuild self-describing _af6_* scheme if needed WITHOUT changing active c(scheme)
    local rebuilt = 0
    if substr("`gph_scm'", 1, 5) == "_af6_" {
        _figset_decode_af6_scheme "`gph_scm'"
        if r(valid) == 1 {
            local d_st  "`r(style)'"
            local d_pal "`r(palette)'"
            local d_bs  "`r(barstyle)'"
            local d_sp  "`r(spines)'"
            local d_mk  "`r(markstyle)'"
            local d_hi  "`r(histstyle)'"
            local d_fl  "`r(fillstyle)'"
            _figset_build_apply_scheme "`d_st'" "`d_pal'" "`d_bs'" "`d_sp'" "`d_mk'" "`d_hi'" "`d_fl'" "noapply"
            local rebuilt = 1
        }
        else {
            di as text "figset use warning: unrecognized dynamic scheme name `gph_scm'; opening with native graph use."
        }
    }
    else if substr("`gph_scm'", 1, 5) == "_ap5_" {
        di as text "figset use note: legacy scheme `gph_scm' predates self-describing recovery and cannot be rebuilt automatically; opening with native graph use."
    }

    * 4. Open LiveGPH via native graph use
    local _use_opts ""
    if `"`eff_name'"' != "" {
        if "`replace'" != "" local _use_opts `"name(`eff_name', replace)"'
        else                 local _use_opts `"name(`eff_name')"'
    }
    else if "`replace'" != "" {
        local _use_opts "name(Graph, replace)"
    }
    if "`nodraw'" != "" local _use_opts `"`_use_opts' nodraw"'
    local _use_opts = strtrim(`"`_use_opts'"')

    if `"`_use_opts'"' != "" {
        graph use `"`fpath'"', `_use_opts'
    }
    else {
        graph use `"`fpath'"'
    }

    local opened_gr `"`eff_name'"'
    if `"`opened_gr'"' == "" {
        capture local opened_gr "`._Gr_Global.current_graph'"
    }
    if `"`opened_gr'"' == "" local opened_gr "Graph"
    local actual_scm ""
    capture local actual_scm "`.`opened_gr'._scheme.scheme_name'"

    if `rebuilt' == 1 {
        di as result `"figset use: restored dynamic scheme `gph_scm' in cache and opened `fpath' as `opened_gr' (active session scheme unchanged: `c(scheme)')."'
    }
    else {
        di as result `"figset use: opened `fpath' as `opened_gr' (scheme=`actual_scm')."'
    }

    return local mode       "use"
    return local file       `"`fpath'"'
    return local graph      "`opened_gr'"
    return local gph_scheme "`gph_scm'"
    return local scheme     "`actual_scm'"
    return scalar rebuilt_scheme = `rebuilt'
    return scalar n_processed    = 1
    return scalar n_skipped      = 0
    return scalar n_failed       = 0
end

* =============================================================================
* Helper 3d: Strictly Read-Only Publication Diagnostics (AP-19)
*   figset check [grname] [using "file_stem"] [, printwidth(160) minfontsize(7) name(grname)]
* NEVER modifies graphs, c(scheme), $FIGSET_* globals, device fonts, adopath,
* e(), or any target file on disk.
* =============================================================================
program define _figset_cmd_check, rclass
    version 16.0
    syntax [anything(name=grpos id="graph name")] [using/] [, ///
        PRINTWIDTH(string asis) MINFONTSIZE(string asis) NAME(string asis) ///
    ]

    * 1. Upfront argument validation (ZERO side effects)
    local grpos = strtrim(`"`grpos'"')
    local sup_name = (strlen(`"`name'"') > 0)
    if `sup_name' {
        _figset_strip_outer name "name" `"`name'"'
        if strtrim(`"`name'"') == "" {
            di as error "figset check error: name() cannot be empty."
            exit 198
        }
    }
    if `"`grpos'"' != "" {
        local _nw : word count `"`grpos'"'
        if `_nw' > 1 {
            di as error "figset check error: specify at most one graph name."
            exit 198
        }
        capture confirm name `grpos'
        if _rc != 0 {
            di as error `"figset check error: invalid graph name "`grpos'"."'
            exit 198
        }
        if `sup_name' {
            di as error "figset check error: specify graph name either positionally or via name(), not both."
            exit 198
        }
    }

    local pw_mm = 160
    if strlen(`"`printwidth'"') > 0 {
        _figset_strip_outer printwidth "printwidth" `"`printwidth'"'
        local _pw = real(`"`printwidth'"')
        if `_pw' == . | `_pw' <= 0 {
            di as error "figset check error: printwidth() must be a positive number (millimeters)."
            exit 198
        }
        local pw_mm = `_pw'
    }

    local min_pt = 7
    if strlen(`"`minfontsize'"') > 0 {
        _figset_strip_outer minfontsize "minfontsize" `"`minfontsize'"'
        local _mp = real(`"`minfontsize'"')
        if `_mp' == . | `_mp' <= 0 {
            di as error "figset check error: minfontsize() must be a positive number (points)."
            exit 198
        }
        local min_pt = `_mp'
    }

    local has_using = (strlen(`"`using'"') > 0)
    local stemclean ""
    if `has_using' {
        if strtrim(`"`using'"') == "" {
            di as error "figset check error: using file path stem cannot be empty."
            exit 198
        }
        local stemclean : subinstr local using "\" "/", all
        local stemclean = ustrregexra(`"`stemclean'"', "(?i)\.(png|pdf|svg|eps|gph)$", "", 1)
        if strtrim(`"`stemclean'"') == "" {
            di as error "figset check error: using path stem is empty after stripping extension."
            exit 198
        }
    }

    * Resolve optional target graph in memory
    local gr_explicit = (`"`grpos'"' != "" | `sup_name')
    local grname = cond(`"`grpos'"' != "", `"`grpos'"', `"`name'"')
    local has_graph = 0
    if `gr_explicit' {
        capture quietly graph describe `grname'
        if _rc != 0 {
            di as error "figset check error: graph `grname' not found in memory."
            exit 198
        }
        local has_graph = 1
    }
    else {
        capture local _act "`._Gr_Global.current_graph'"
        if "`_act'" != "" {
            capture quietly graph describe `_act'
            if _rc == 0 {
                local grname "`_act'"
                local has_graph = 1
            }
        }
        if `has_graph' == 0 & `has_using' == 0 {
            di as error "figset check error: no active graph in memory and no using file stem specified."
            exit 198
        }
    }

    local warning_items   ""
    local unchecked_items ""
    local warn_msgs       ""
    local unchk_msgs      ""

    * =========================================================================
    * 2. Section 1: Declared Graph Properties & Actual Bar Fill Grayscale
    * =========================================================================
    local g_class ""
    local g_scheme ""
    local decl_x = .
    local decl_y = .
    local leg_drawn = .
    local leg_cols = .
    local leg_rows = .
    local leg_nkeys = 0
    local n_bar_series = 0
    local bar_gray_1 = .
    local bar_gray_2 = .
    local bar_gray_3 = .
    local bar_gray_min_gap = .
    local bar_gray_pair ""
    local bar_gray_list ""
    local bar_lstar_min_gap = .
    local bar_lstar_pair ""
    local bar_check_scope ""
    local bar_base_gap = .

    if `has_graph' == 1 {
        capture local g_class  "`.`grname'.classname'"
        capture local g_scheme "`.`grname'._scheme.scheme_name'"
        if "`g_scheme'" == "" local g_scheme "`c(scheme)'"
        capture local decl_x   = `.`grname'.style.declared_xsize.val'
        capture local decl_y   = `.`grname'.style.declared_ysize.val'
        capture local leg_drawn = `.`grname'.legend.draw_view.istrue'
        if "`leg_drawn'" == "1" {
            capture local leg_cols  = `.`grname'.legend.style.cols.val'
            capture local leg_rows  = `.`grname'.legend.style.rows.val'
            capture local leg_nkeys = 0`.`grname'.legend.plotregion1.label.arrnels'
        }

        * Collect ACTUAL rendered bar fills (RGB + intensity + opacity) from graph object
        local bar_specs ""
        if inlist("`g_class'", "bargraph_g", "hbargraph_g") {
            forvalues i = 1/15 {
                local _rgb ""
                capture local _rgb "`.`grname'.barstyles[`i'].area.shadestyle.color.rgb'"
                if `"`_rgb'"' == "" continue, break
                local _op "100"
                local _in "100"
                capture local _op "`.`grname'.barstyles[`i'].area.shadestyle.color.opacity'"
                capture local _in "`.`grname'.barstyles[`i'].area.shadestyle.intensity.val'"
                if "`_op'" == "" | real("`_op'") == . local _op "100"
                if "`_in'" == "" | real("`_in'") == . local _in "100"
                local ++n_bar_series
                local bar_specs `"`bar_specs'|`_rgb';`_in';`_op'"'
            }
            local _bkind = cond("`g_class'" == "hbargraph_g", "graph hbar", "graph bar")
            local bar_check_scope "`_bkind' (`n_bar_series' series)"
        }
        else if "`g_class'" == "twowaygraph_g" {
            forvalues i = 1/30 {
                local _pt ""
                capture local _pt "`.`grname'.plotregion1.plot`i'.type.stylename'"
                if "`_pt'" == "" continue, break
                if inlist("`_pt'", "bar", "rbar", "histogram") {
                    local _rgb ""
                    capture local _rgb "`.`grname'.plotregion1.plot`i'.style.area.shadestyle.color.rgb'"
                    if `"`_rgb'"' != "" {
                        local _op "100"
                        local _in "100"
                        capture local _op "`.`grname'.plotregion1.plot`i'.style.area.shadestyle.color.opacity'"
                        capture local _in "`.`grname'.plotregion1.plot`i'.style.area.shadestyle.intensity.val'"
                        if "`_op'" == "" | real("`_op'") == . local _op "100"
                        if "`_in'" == "" | real("`_in'") == . local _in "100"
                        local ++n_bar_series
                        local bar_specs `"`bar_specs'|`_rgb';`_in';`_op'"'
                    }
                }
            }
            if `n_bar_series' > 0 {
                local bar_check_scope "twoway bar (`n_bar_series' series)"
                local _bm_raw ""
                capture local _bm_raw "`.`grname'.plotregion1.style.margin.bottom'"
                local _bm_val = real("`_bm_raw'")
                if `_bm_val' < . {
                    local bar_base_gap = (`_bm_val' > 0.05)
                }
            }
        }
        else if "`g_class'" == "combinegraph_g" {
            * Inspect child subgraphs if any child is a multi-series bargraph_g
            local _worst_gap = 9999
            forvalues sg = 1/12 {
                local _sgc ""
                capture local _sgc "`.`grname'.plotregion1.graph`sg'.classname'"
                if "`_sgc'" == "" continue, break
                if inlist("`_sgc'", "bargraph_g", "hbargraph_g") {
                    local _sg_specs ""
                    local _sg_nb = 0
                    forvalues i = 1/15 {
                        local _rgb ""
                        capture local _rgb "`.`grname'.plotregion1.graph`sg'.barstyles[`i'].area.shadestyle.color.rgb'"
                        if `"`_rgb'"' == "" continue, break
                        local _op "100"
                        local _in "100"
                        capture local _op "`.`grname'.plotregion1.graph`sg'.barstyles[`i'].area.shadestyle.color.opacity'"
                        capture local _in "`.`grname'.plotregion1.graph`sg'.barstyles[`i'].area.shadestyle.intensity.val'"
                        if "`_op'" == "" | real("`_op'") == . local _op "100"
                        if "`_in'" == "" | real("`_in'") == . local _in "100"
                        local ++_sg_nb
                        local _sg_specs `"`_sg_specs'|`_rgb';`_in';`_op'"'
                    }
                    if `_sg_nb' >= 2 {
                        local _t_gap  = .
                        local _t_lgap = .
                        mata: _figset_check_bar_grays(st_local("_sg_specs"), "_t")
                        local _t_score = min(`_t_gap' / 15.0, `_t_lgap' / 8.0)
                        if `_t_score' < `_worst_gap' {
                            local _worst_gap = `_t_score'
                            local n_bar_series = `_sg_nb'
                            local bar_specs `"`_sg_specs'"'
                            local _sgkind = cond("`_sgc'" == "hbargraph_g", "hbar", "bar")
                            local bar_check_scope "combined subplot `sg' (`_sg_nb' `_sgkind' series)"
                        }
                    }
                }
            }
            * AP-27: Read-only scan for unpolished CJK subplots inside combinegraph_g
            local _chk_unpol ""
            _figset_scan_combine_unpol "`grname'" 0
            local _chk_unpol `"`r(unpolished_subgraphs)'"'
            if `"`_chk_unpol'"' != "" {
                local warning_items "`warning_items' combine_unpolished_subgraphs"
                local warn_msgs `"`warn_msgs' | [combine_unpolished_subgraphs] combinegraph_g subplot(s) [`_chk_unpol'] appear unpolished (raw CJK text or uncompacted CJK legend); run figset polish on each subplot BEFORE graph combine."'
            }
        }

        if `n_bar_series' >= 2 {
            mata: _figset_check_bar_grays(st_local("bar_specs"), "bar")
            if `bar_gray_min_gap' < 15.0 | `bar_lstar_min_gap' < 8.0 {
                local warning_items "`warning_items' bar_grayscale_collision"
                local _gf : display %5.2f `bar_gray_min_gap'
                local _gf = strtrim("`_gf'")
                local _lf : display %4.1f `bar_lstar_min_gap'
                local _lf = strtrim("`_lf'")
                local warn_msgs `"`warn_msgs' | [bar_grayscale_collision] `bar_check_scope' min grayscale gap = `_gf' (Rec.601, pair `bar_gray_pair') / min dL* = `_lf' (CIE L*, pair `bar_lstar_pair'); switch to palette(cblind), barstyle(ladder), or barstyle(diverging) for B&W print."'
            }
        }
    }
    else {
        local unchecked_items "`unchecked_items' graph_memory"
        local unchk_msgs `"`unchk_msgs' | [graph_memory] No in-memory graph specified/active; declared dimensions & live bar styles not checked."'
    }

    * =========================================================================
    * 3. Section 2: Exported File Readback (PNG, PDF, GPH — Pure Mata + Win .NET)
    * =========================================================================
    local png_exists = 0
    local png_ok     = 0
    local png_w      = .
    local png_h      = .
    local png_phys   = .
    local png_effdpi = .
    local png_prtdpi = .

    local pdf_exists    = 0
    local pdf_ok        = 0
    local pdf_w_pt      = .
    local pdf_h_pt      = .
    local pdf_w_in      = .
    local pdf_h_in      = .
    local pdf_w_mm      = .
    local pdf_h_mm      = .
    local pdf_emb       ""
    local pdf_unemb     ""
    local pdf_nonb14    ""
    local n_pdf_emb     = .
    local n_pdf_unemb   = .
    local n_pdf_nonb14  = 0
    local pdf_fs_ok        = 0
    local pdf_min_pt       = .
    local pdf_raw_min_pt   = .
    local pdf_max_pt       = .
    local pdf_nspans       = 0
    local pdf_min_font     ""
    local pdf_min_text     ""
    local pdf_script_pt    = .
    local pdf_script_text  ""
    local pdf_cjk_split    = .
    local pdf_cjk_fonts    ""
    local pdf_cjk_samples  ""
    local pdf_clip_cnt     = .
    local pdf_clip_samples ""
    local pdf_fs_reason    ""

    local gph_exists   = 0
    local gph_ok       = 0
    local gph_type     ""
    local gph_editable = .

    local bw_exists    = 0

    if `has_using' == 1 {
        * 3a. PNG metadata readback (pure Mata bufio)
        local png_path `"`stemclean'.png"'
        capture confirm file `"`png_path'"'
        if _rc == 0 {
            local png_exists = 1
            mata: _figset_check_png_meta(st_local("png_path"))
            if `png_ok' != 1 {
                local warning_items "`warning_items' png_invalid"
                local warn_msgs `"`warn_msgs' | [png_invalid] `png_path' failed PNG signature/IHDR verification."'
            }
        }
        else {
            local unchecked_items "`unchecked_items' png_metadata"
            local unchk_msgs `"`unchk_msgs' | [png_metadata] File not found: `png_path'."'
        }

        * 3b. PDF metadata readback (pure Mata) + optional Windows .NET stream min font size
        local pdf_path `"`stemclean'.pdf"'
        capture confirm file `"`pdf_path'"'
        if _rc == 0 {
            local pdf_exists = 1
            mata: _figset_check_pdf_meta(st_local("pdf_path"))
            if `pdf_ok' != 1 {
                local warning_items "`warning_items' pdf_invalid"
                local warn_msgs `"`warn_msgs' | [pdf_invalid] `pdf_path' failed PDF header/MediaBox verification."'
            }
            else {
                local pdf_w_in = `pdf_w_pt' / 72.0
                local pdf_h_in = `pdf_h_pt' / 72.0
                local pdf_w_mm = `pdf_w_in' * 25.4
                local pdf_h_mm = `pdf_h_in' * 25.4
                if `n_pdf_nonb14' > 0 {
                    local warning_items "`warning_items' pdf_nonbase14_unembedded"
                    local warn_msgs `"`warn_msgs' | [pdf_nonbase14_unembedded] Non-Base-14 PDF font(s) not embedded: `pdf_nonb14'."'
                }

                * Windows-only optional .NET DeflateStream content-stream font size reader
                if "`c(os)'" == "Windows" & "$FIGSET_TEST_NO_PDF_STREAM" != "1" {
                    local uid ""
                    mata: st_local("uid", _figset_uid())
                    local tmpd "`c(tmpdir)'"
                    local tmpd : subinstr local tmpd "\" "/", all
                    if substr("`tmpd'", -1, 1) == "/" local tmpd = substr("`tmpd'", 1, strlen("`tmpd'") - 1)
                    local ps1 `"`tmpd'/_ap_pdffs_`uid'.ps1"'
                    local out `"`tmpd'/_ap_pdffs_`uid'.txt"'
                    capture erase `"`ps1'"'
                    capture erase `"`out'"'
                    mata: _figset_write_pdf_fs_ps1(st_local("ps1"))
                    capture quietly shell powershell -NonInteractive -InputFormat None -NoProfile -ExecutionPolicy Bypass -File "`ps1'" "`pdf_path'" "`out'"
                    capture erase `"`ps1'"'
                    mata: _figset_read_pdf_fs_out(st_local("out"))
                    capture erase `"`out'"'
                    if `pdf_fs_ok' != 1 {
                        if `"`pdf_fs_reason'"' == "" local pdf_fs_reason "PDF content stream diagnostics unavailable"
                        local unchecked_items "`unchecked_items' pdf_min_font_size"
                        local unchk_msgs `"`unchk_msgs' | [pdf_min_font_size] `pdf_fs_reason' (min font size, CJK ideograph split & edge clipping unchecked)."'
                    }
                    else {
                        if `pdf_cjk_split' == 1 {
                            local warning_items "`warning_items' pdf_cjk_font_split"
                            local warn_msgs `"`warn_msgs' | [pdf_cjk_font_split] CJK ideographs split across fonts (`pdf_cjk_fonts'; fallback samples: `pdf_cjk_samples'); pass fontscope(labels) in figset polish for custom Chinese axis labels."'
                        }
                        if `pdf_clip_cnt' > 0 & `pdf_clip_cnt' < . {
                            local warning_items "`warning_items' pdf_text_clipped"
                            local warn_msgs `"`warn_msgs' | [pdf_text_clipped] `pdf_clip_cnt' PDF text span(s) extend > 0.5 pt outside MediaBox (`pdf_clip_samples'); widen margins, shorten labels, or adjust text() coordinates."'
                        }
                    }
                }
                else {
                    if "$FIGSET_TEST_NO_PDF_STREAM" == "1" local pdf_fs_reason "PDF stream reader disabled (test mode)"
                    else                                   local pdf_fs_reason "PDF FlateDecode stream checks (min font size, CJK split, edge clipping) require Windows .NET (current OS: `c(os)')"
                    local unchecked_items "`unchecked_items' pdf_min_font_size"
                    local unchk_msgs `"`unchk_msgs' | [pdf_min_font_size] `pdf_fs_reason'."'
                }
            }
        }
        else {
            local unchecked_items "`unchecked_items' pdf_metadata pdf_min_font_size"
            local unchk_msgs `"`unchk_msgs' | [pdf_metadata] File not found: `pdf_path' (PDF MediaBox, font embedding & min font size unchecked)."'
        }

        * 3c. GPH readback (pure Mata magic header)
        local gph_path `"`stemclean'.gph"'
        capture confirm file `"`gph_path'"'
        if _rc == 0 {
            local gph_exists = 1
            mata: _figset_check_gph_meta(st_local("gph_path"))
            if `gph_ok' != 1 {
                local warning_items "`warning_items' gph_invalid"
                local warn_msgs `"`warn_msgs' | [gph_invalid] `gph_path' failed StataFileTM header check."'
            }
        }
        else {
            local unchecked_items "`unchecked_items' gph_editable"
            local unchk_msgs `"`unchk_msgs' | [gph_editable] File not found: `gph_path'."'
        }

        * 3d. Optional _bw.png presence note
        capture confirm file `"`stemclean'_bw.png"'
        if _rc == 0 local bw_exists = 1
    }
    else {
        local unchecked_items "`unchecked_items' png_metadata pdf_metadata pdf_min_font_size gph_editable"
        local unchk_msgs `"`unchk_msgs' | [exported_files] No using "file_stem" supplied; exported PNG/PDF/GPH metadata, font embedding, and scaled PDF font size not checked."'
    }

    * =========================================================================
    * 4. Section 3: Scenario Scaling Estimates (at user printwidth / minfontsize)
    * =========================================================================
    local src_w_in = .
    local src_w_src ""
    if `pdf_ok' == 1 & `pdf_w_in' < . & `pdf_w_in' > 0 {
        local src_w_in = `pdf_w_in'
        local src_w_src "PDF MediaBox"
    }
    else if `has_graph' == 1 & `decl_x' < . & `decl_x' > 0 {
        local src_w_in = `decl_x'
        local src_w_src "declared xsize"
    }

    local scale_factor      = .
    local scaled_min_pt     = .
    local scaled_script_pt  = .
    local is_upscaling      = .
    if `src_w_in' < . & `src_w_in' > 0 {
        local src_w_mm = `src_w_in' * 25.4
        local scale_factor = `pw_mm' / `src_w_mm'
        local is_upscaling = (`scale_factor' > 1.02)
        if `png_ok' == 1 & `png_w' < . {
            local png_effdpi = `png_w' / `src_w_in'
            local png_prtdpi = `png_w' / (`pw_mm' / 25.4)
            if `png_prtdpi' < 250 {
                local warning_items "`warning_items' png_low_print_dpi"
                local _pd : display %5.1f `png_prtdpi'
                local _pd = strtrim("`_pd'")
                local _up_hint = cond(`is_upscaling' == 1, " (note: figure is upscaled " + strtrim(string(`scale_factor', "%5.3f")) + "x to " + "`pw_mm'" + "mm; pass actual column printwidth() for compact/square figures)", "")
                local warn_msgs `"`warn_msgs' | [png_low_print_dpi] PNG effective DPI at `pw_mm'mm is `_pd' (< 250 DPI)`_up_hint'; increase dpi() or export vector PDF."'
            }
        }
        if `pdf_fs_ok' == 1 & `pdf_min_pt' < . {
            local scaled_min_pt = `pdf_min_pt' * `scale_factor'
            if `pdf_script_pt' < . local scaled_script_pt = `pdf_script_pt' * `scale_factor'
            if `scaled_min_pt' < `min_pt' {
                local warning_items "`warning_items' min_font_size"
                local _rm : display %5.2f `pdf_min_pt'
                local _sm : display %5.2f `scaled_min_pt'
                local _sf : display %5.3f `scale_factor'
                local _rm = strtrim("`_rm'")
                local _sm = strtrim("`_sm'")
                local _sf = strtrim("`_sf'")
                local _attr = cond(`"`pdf_min_font'"' != "", `" [source: `pdf_min_font' '`pdf_min_text'']"', "")
                local warn_msgs `"`warn_msgs' | [min_font_size] Scaled PDF min body font size = `_sm' pt (raw `_rm' pt * scale `_sf' at `pw_mm' mm)`_attr' < target `min_pt' pt; narrow canvas xsize() or raise graph combine iscale()."'
            }
        }
    }

    * Deduplicate lists and compute strict overall status
    local warning_items   = strtrim(stritrim("`warning_items'"))
    local unchecked_items = strtrim(stritrim("`unchecked_items'"))
    local n_warn : word count `warning_items'
    local n_unch : word count `unchecked_items'

    local status "ok"
    if `n_warn' > 0      local status "warn"
    else if `n_unch' > 0 local status "unchecked"

    * =========================================================================
    * 5. Structured Read-Only Diagnostic Report (4 Separate Sections)
    * =========================================================================
    di as text "{hline 78}"
    di as result "figset check — Read-Only Publication Diagnostics (status: `status')"
    di as text "{hline 78}"

    * --- Section 1: Declared Graph Properties ---
    di as result "[1] Declared Graph Properties (in-memory graph; read-only)"
    if `has_graph' == 1 {
        local _dx : display %5.2f `decl_x'
        local _dy : display %5.2f `decl_y'
        local _dx = strtrim("`_dx'")
        local _dy = strtrim("`_dy'")
        di as text "    Graph / Class : " as result "`grname' (`g_class')" as text "  |  Scheme: " as result "`g_scheme'"
        di as text "    Declared size : " as result "`_dx' x `_dy' in" as text "  (" as result %5.1f `=`decl_x'*25.4' as text " x " as result %5.1f `=`decl_y'*25.4' as text " mm)"
        if "`leg_drawn'" == "1" {
            di as text "    Legend        : " as result "drawn (`leg_nkeys' keys, cols=`leg_cols', rows=`leg_rows')"
        }
        else {
            di as text "    Legend        : " as result "off / not drawn"
        }
        if `n_bar_series' >= 2 {
            local _mg : display %5.2f `bar_gray_min_gap'
            local _mg = strtrim("`_mg'")
            local _bst = cond(`bar_gray_min_gap' < 15.0, "WARN (< 15)", "OK (>= 15)")
            di as text "    Bar grayscale : " as result "`bar_check_scope' -> grays=[`bar_gray_list'], min gap=`_mg' (`bar_gray_pair') [`_bst']"
        }
        else {
            di as text "    Bar grayscale : " as result "N/A (not a multi-series bar graph; `n_bar_series' bar series)"
        }
        if `bar_base_gap' == 1 {
            di as text "    Bar baseline  : " as result "plotregion bottom margin > 0 (bars hover above x-axis; use plotregion(margin(b=0)) or figset polish ..., barbase)"
        }
        else if `bar_base_gap' == 0 {
            di as text "    Bar baseline  : " as result "flush on x-axis (plotregion bottom margin = 0)"
        }
    }
    else {
        di as text "    (Not checked — no in-memory graph specified/active)"
    }

    * --- Section 2: Exported File Readback ---
    di as result "[2] Exported File Readback (disk files; read-only)"
    if `has_using' == 1 {
        di as text "    File stem     : " as result `"`stemclean'"'
        if `png_exists' == 1 & `png_ok' == 1 {
            local _ph = cond(`png_phys' < ., strtrim(string(`png_phys', "%7.3f")) + " DPI", "no pHYs chunk")
            local _ed = cond(`png_effdpi' < ., strtrim(string(`png_effdpi', "%6.1f")) + " DPI (vs `src_w_src')", "N/A")
            di as text "    PNG readback  : " as result "`png_w' x `png_h' px" as text " | pHYs=" as result "`_ph'" as text " | eff DPI=" as result "`_ed'"
        }
        else if `png_exists' == 1 {
            di as error "    PNG readback  : INVALID PNG file"
        }
        else {
            di as text "    PNG readback  : [UNCHECKED — .png not found]"
        }

        if `pdf_exists' == 1 & `pdf_ok' == 1 {
            local _pw1 : display %5.2f `pdf_w_in'
            local _ph1 : display %5.2f `pdf_h_in'
            local _pwm : display %5.1f `pdf_w_mm'
            local _phm : display %5.1f `pdf_h_mm'
            local _pw1 = strtrim("`_pw1'")
            local _ph1 = strtrim("`_ph1'")
            local _pwm = strtrim("`_pwm'")
            local _phm = strtrim("`_phm'")
            di as text "    PDF MediaBox  : " as result "`_pw1' x `_ph1' in (`_pwm' x `_phm' mm)"
            local _emb_s   = cond("`pdf_emb'"   != "", "`pdf_emb'",   "(none)")
            local _unemb_s = cond("`pdf_unemb'" != "", "`pdf_unemb'", "(none)")
            di as text "    PDF fonts     : " as result "embedded(`n_pdf_emb'): `_emb_s'"
            di as text "                    " as result "unembedded(`n_pdf_unemb', incl. Base-14 Type1): `_unemb_s'"
            if `pdf_fs_ok' == 1 {
                local _fmin : display %5.2f `pdf_min_pt'
                local _fmax : display %5.2f `pdf_max_pt'
                local _fmin = strtrim("`_fmin'")
                local _fmax = strtrim("`_fmax'")
                local _fsrc = cond(`"`pdf_min_font'"' != "", `" (`pdf_min_font': '`pdf_min_text'')"', "")
                di as text "    PDF text size : " as result "body min=`_fmin' pt`_fsrc', max=`_fmax' pt (`pdf_nspans' spans; Windows .NET stream)"
                if `pdf_script_pt' < . {
                    local _fscr : display %5.2f `pdf_script_pt'
                    local _fscr = strtrim("`_fscr'")
                    di as text "    PDF super/sub : " as result "script min=`_fscr' pt ('`pdf_script_text''; excluded from body min_font_size)"
                }
                if `pdf_cjk_split' == 1 {
                    di as error "    PDF CJK split : " as result "DETECTED (`pdf_cjk_fonts' | fallback: `pdf_cjk_samples')"
                }
                else {
                    di as text "    PDF CJK split : " as result "none (ideograph-level check; Base-14 symbol fallbacks separated)"
                }
                if `pdf_clip_cnt' > 0 & `pdf_clip_cnt' < . {
                    di as error "    PDF edge clip : " as result "`pdf_clip_cnt' clipped span(s) (`pdf_clip_samples')"
                }
                else {
                    di as text "    PDF edge clip : " as result "none (within MediaBox +/- 0.5 pt)"
                }
            }
            else {
                di as text "    PDF text size : [UNCHECKED — `pdf_fs_reason']"
                * Non-Windows / no-stream fallback informational notice (never fakes ok; notes symbol fallback not separated)
                local _has_cjk_ser = (strpos("`pdf_emb'", "SimSun") > 0 | strpos("`pdf_emb'", "Song") > 0 | strpos("`pdf_emb'", "FangSong") > 0 | strpos("`pdf_emb'", "KaiTi") > 0)
                local _has_cjk_fb  = (strpos("`pdf_emb'", "DengXian") > 0 | strpos("`pdf_emb'", "YaHei") > 0 | strpos("`pdf_emb'", "SimHei") > 0)
                if `_has_cjk_ser' & `_has_cjk_fb' {
                    di as text "    PDF CJK split : [UNCHECKED — stream unavailable; multiple CJK fonts embedded (symbol fallback not separated)]"
                }
            }
        }
        else if `pdf_exists' == 1 {
            di as error "    PDF readback  : INVALID PDF file"
        }
        else {
            di as text "    PDF readback  : [UNCHECKED — .pdf not found]"
        }

        if `gph_exists' == 1 & `gph_ok' == 1 {
            local _ge = cond(`gph_editable' == 1, "LiveGPH (re-editable)", "`gph_type' (non-editable/asis)")
            di as text "    GPH readback  : " as result "`_ge'"
        }
        else if `gph_exists' == 1 {
            di as error "    GPH readback  : INVALID GPH file"
        }
        else {
            di as text "    GPH readback  : [UNCHECKED — .gph not found]"
        }
        if `bw_exists' == 1 {
            di as text "    B&W proof     : " as result `"`stemclean'_bw.png (present)"'
        }
    }
    else {
        di as text `"    (Not checked — pass using "file_stem" to inspect exported PNG/PDF/GPH files)"'
    }

    * --- Section 3: Scenario Scaling Estimates ---
    di as result "[3] Scenario Scaling Estimates (user target: `pw_mm' mm / `min_pt' pt; demo benchmark, NOT a universal journal rule)"
    if `scale_factor' < . {
        local _sf : display %5.3f `scale_factor'
        local _sf = strtrim("`_sf'")
        if `is_upscaling' == 1 {
            di as text "    Scale factor  : " as result "`_sf'x [UPSCALING]" as text " (from `src_w_src' -> `pw_mm' mm; for compact/square figures, pass actual column printwidth())"
        }
        else {
            di as text "    Scale factor  : " as result "`_sf'" as text " (from `src_w_src' -> `pw_mm' mm)"
        }
        if `png_prtdpi' < . {
            local _pd : display %5.1f `png_prtdpi'
            local _pd = strtrim("`_pd'")
            local _pds = cond(`png_prtdpi' < 250, "WARN (< 250)", "OK (>= 250)")
            di as text "    PNG @ `pw_mm'mm   : " as result "`_pd' effective DPI [`_pds']"
        }
        if `scaled_min_pt' < . {
            local _sm : display %5.2f `scaled_min_pt'
            local _sm = strtrim("`_sm'")
            local _sms = cond(`scaled_min_pt' < `min_pt', "WARN (< `min_pt' pt)", "OK (>= `min_pt' pt)")
            local _scr_note ""
            if `scaled_script_pt' < . {
                local _ssc : display %5.2f `scaled_script_pt'
                local _ssc = strtrim("`_ssc'")
                local _scr_note " | script @ `pw_mm'mm: `_ssc' pt"
            }
            di as text "    Font @ `pw_mm'mm  : " as result "`_sm' pt min body text [`_sms']`_scr_note'"
        }
        else {
            di as text "    Font @ `pw_mm'mm  : [UNCHECKED — PDF content stream font size unavailable]"
        }
    }
    else {
        di as text "    (Not computable — neither graph width nor PDF MediaBox available)"
    }

    * --- Section 4: Warnings, Unchecked Items & Summary ---
    di as result "[4] Diagnostics Summary & Unchecked Items"
    if `n_warn' > 0 {
        di as error "    Warnings (`n_warn')  : `warning_items'"
        di as text  `"   `warn_msgs'"'
    }
    else {
        di as text  "    Warnings (0)  : none"
    }
    if `n_unch' > 0 {
        di as text  "    Unchecked (`n_unch') : `unchecked_items'"
        di as text  `"   `unchk_msgs'"'
    }
    else {
        di as text  "    Unchecked (0) : none"
    }
    di as text "{hline 78}"

    * 6. Structured r() returns (strictly read-only; n_processed = 0)
    return local mode                  "check"
    return local status                "`status'"
    return local graph                 "`grname'"
    return local graph_class           "`g_class'"
    return local scheme                "`g_scheme'"
    return local using_stem            `"`stemclean'"'
    return local warning_items         "`warning_items'"
    return local unchecked_items       "`unchecked_items'"
    return local bar_gray_pair         "`bar_gray_pair'"
    return local bar_lstar_pair        "`bar_lstar_pair'"
    return local pdf_fonts_embedded    "`pdf_emb'"
    return local pdf_fonts_unembedded  "`pdf_unemb'"
    return local pdf_nonbase14_unemb   "`pdf_nonb14'"
    return local gph_type              "`gph_type'"
    if `"`_chk_unpol'"' != ""      return local unpolished_subgraphs  `"`_chk_unpol'"'
    if `"`pdf_min_font'"' != ""    return local pdf_min_font_name     `"`pdf_min_font'"'
    if `"`pdf_min_text'"' != ""    return local pdf_min_font_text     `"`pdf_min_text'"'
    if `"`pdf_script_text'"' != "" return local pdf_script_min_text   `"`pdf_script_text'"'
    if `"`pdf_cjk_fonts'"' != ""   return local pdf_cjk_split_fonts   `"`pdf_cjk_fonts'"'
    if `"`pdf_cjk_samples'"' != "" return local pdf_cjk_split_samples `"`pdf_cjk_samples'"'
    if `"`pdf_clip_samples'"' != "" return local pdf_clipped_samples  `"`pdf_clip_samples'"'

    return scalar n_warnings      = `n_warn'
    return scalar n_unchecked     = `n_unch'
    return scalar printwidth_mm   = `pw_mm'
    return scalar minfontsize_pt  = `min_pt'
    return scalar n_bar_series    = `n_bar_series'
    return scalar n_processed     = 0
    return scalar n_skipped       = 0
    return scalar n_failed        = 0

    if `decl_x'           < . return scalar declared_xsize       = `decl_x'
    if `decl_y'           < . return scalar declared_ysize       = `decl_y'
    if `bar_gray_1'       < . return scalar bar_gray_1           = `bar_gray_1'
    if `bar_gray_2'       < . return scalar bar_gray_2           = `bar_gray_2'
    if `bar_gray_3'       < . return scalar bar_gray_3           = `bar_gray_3'
    if `bar_gray_min_gap'  < . return scalar bar_gray_min_gap     = `bar_gray_min_gap'
    if `bar_lstar_min_gap' < . return scalar bar_lstar_min_gap    = `bar_lstar_min_gap'
    if `bar_base_gap'      < . return scalar bar_base_gap         = `bar_base_gap'
    if `png_w'            < . return scalar png_width_px         = `png_w'
    if `png_h'            < . return scalar png_height_px        = `png_h'
    if `png_phys'         < . return scalar png_phys_dpi         = `png_phys'
    if `png_effdpi'       < . return scalar png_effective_dpi    = `png_effdpi'
    if `png_prtdpi'       < . return scalar png_print_dpi        = `png_prtdpi'
    if `pdf_w_in'         < . return scalar pdf_width_in         = `pdf_w_in'
    if `pdf_h_in'         < . return scalar pdf_height_in        = `pdf_h_in'
    if `pdf_w_mm'         < . return scalar pdf_width_mm         = `pdf_w_mm'
    if `pdf_h_mm'         < . return scalar pdf_height_mm        = `pdf_h_mm'
    if `n_pdf_emb'        < . return scalar n_pdf_fonts_embedded = `n_pdf_emb'
    if `n_pdf_unemb'      < . return scalar n_pdf_fonts_unembedded = `n_pdf_unemb'
    if `pdf_min_pt'       < . return scalar pdf_min_font_pt       = `pdf_min_pt'
    if `pdf_raw_min_pt'   < . return scalar pdf_raw_min_font_pt   = `pdf_raw_min_pt'
    if `pdf_script_pt'    < . return scalar pdf_script_min_font_pt = `pdf_script_pt'
    if `pdf_max_pt'       < . return scalar pdf_max_font_pt       = `pdf_max_pt'
    if `scale_factor'     < . return scalar scale_factor          = `scale_factor'
    if `is_upscaling'     < . return scalar is_upscaling          = `is_upscaling'
    if `scaled_min_pt'    < . return scalar scaled_min_font_pt    = `scaled_min_pt'
    if `scaled_script_pt' < . return scalar scaled_script_min_font_pt = `scaled_script_pt'
    if `pdf_cjk_split'    < . return scalar pdf_cjk_split         = `pdf_cjk_split'
    if `pdf_clip_cnt'     < . return scalar pdf_clipped_count     = `pdf_clip_cnt'
    if `gph_editable'     < . return scalar gph_editable          = `gph_editable'
end

* =============================================================================
* Helper 4: Pre-validate Export Plan & Atomic Multi-Format Export (AP-07/AP-08)
* =============================================================================
program define _figset_prepare_export_plan, rclass
    args grname stem formats dpi xsz_ovr ysz_ovr bwcheck replace_mode bundlescheme

    local xinch = 5.55
    local yinch = 3.60
    capture local xinch = `.`grname'.style.declared_xsize.val'
    capture local yinch = `.`grname'.style.declared_ysize.val'
    if `xinch' == . | `xinch' <= 0 local xinch = 5.55
    if `yinch' == . | `yinch' <= 0 local yinch = 3.60
    if `xsz_ovr' > 0 local xinch = `xsz_ovr'
    if `ysz_ovr' > 0 local yinch = `ysz_ovr'

    local px = round(`xinch' * `dpi')
    local has_png : list posof "png" in formats
    if `has_png' > 0 {
        if `px' < 8 | `px' > 16000 {
            di as error "figset error: computed PNG pixel width `px'px (from xsize=`xinch' in * dpi=`dpi') is outside Stata's supported 8..16000 px range."
            di as text  "  Adjust dpi() or xsize() so round(xsize * dpi) falls between 8 and 16000."
            exit 198
        }
    }

    local stemclean : subinstr local stem "\" "/" , all
    local stemclean = ustrregexra(`"`stemclean'"', "(?i)\.(png|pdf|svg|eps|gph)$", "", 1)
    if strtrim(`"`stemclean'"') == "" {
        di as error "figset error: export() path stem is empty after stripping extension."
        exit 198
    }

    * Split parent dir and basename
    local pdir ""
    local bname ""
    mata: _figset_split_path(st_local("stemclean"))
    if `"`bname'"' == "" {
        di as error `"figset error: export() must specify a filename stem, not only a directory (`stemclean')."'
        exit 198
    }
    if `"`pdir'"' == "" local pdir "."

    * Verify parent directory exists (only when explicit directory given)
    if `"`pdir'"' != "." {
        local dir_ok = 0
        mata: st_local("dir_ok", strofreal(direxists(st_local("pdir"))))
        if `dir_ok' != 1 {
            di as error `"figset error: export target directory does not exist: `pdir'."'
            exit 601
        }
    }

    * Determine bwcheck status
    local do_bw = 0
    local bw_status "off"
    if "`bwcheck'" != "" {
        if `has_png' == 0 {
            local bw_status "skipped"
        }
        else if "`c(os)'" != "Windows" {
            local bw_status "skipped"
        }
        else {
            local do_bw = 1
            local bw_status "pending"
        }
    }

    * AP-23: Detect target graph's scheme for LiveGPH portability notice / optional bundlescheme
    local g_scm ""
    capture local g_scm "`.`grname'._scheme.scheme_name'"
    local has_gph : list posof "gph" in formats
    local bundle_src ""
    local bundle_tgt ""
    if `has_gph' > 0 & "`bundlescheme'" != "" & substr("`g_scm'", 1, 5) == "_af6_" {
        capture findfile "scheme-`g_scm'.scheme"
        if _rc != 0 {
            _figset_decode_af6_scheme "`g_scm'"
            if r(valid) == 1 {
                _figset_build_apply_scheme "`r(style)'" "`r(palette)'" "`r(barstyle)'" "`r(spines)'" "`r(markstyle)'" "`r(histstyle)'" "`r(fillstyle)'" "noapply"
                capture findfile "scheme-`g_scm'.scheme"
            }
        }
        if _rc != 0 {
            di as error `"figset error: bundlescheme could not locate scheme-`g_scm'.scheme."'
            exit 601
        }
        local bundle_src `"`r(fn)'"'
        local bundle_tgt `"`pdir'/scheme-`g_scm'.scheme"'
    }

    * In noreplace mode, reject before touching graph or disk if ANY target already exists
    if "`replace_mode'" == "noreplace" {
        local collisions ""
        foreach fmt of local formats {
            local tgt `"`stemclean'.`fmt'"'
            capture confirm file `"`tgt'"'
            if _rc == 0 local collisions `"`collisions' `tgt'"'
        }
        if `do_bw' == 1 {
            local tgt_bw `"`stemclean'_bw.png"'
            capture confirm file `"`tgt_bw'"'
            if _rc == 0 local collisions `"`collisions' `tgt_bw'"'
        }
        if `"`bundle_tgt'"' != "" {
            capture confirm file `"`bundle_tgt'"'
            if _rc == 0 local collisions `"`collisions' `bundle_tgt'"'
        }
        local collisions = strtrim(`"`collisions'"')
        if `"`collisions'"' != "" {
            di as error `"figset error: noreplace specified and target file(s) already exist: `collisions'."'
            exit 602
        }
    }

    return local stemclean  `"`stemclean'"'
    return local pdir       `"`pdir'"'
    return local bname      `"`bname'"'
    return local bw_status  "`bw_status'"
    return local g_scheme   "`g_scm'"
    return local bundle_src `"`bundle_src'"'
    return local bundle_tgt `"`bundle_tgt'"'
    return scalar xinch = `xinch'
    return scalar yinch = `yinch'
    return scalar px    = `px'
    return scalar do_bw = `do_bw'
end

program define _figset_export_graph, rclass
    args grname stemclean pdir bname formats dpi xinch yinch px do_bw bw_status replace_mode strict bundlescheme g_scm bundle_src bundle_tgt

    local uid ""
    mata: st_local("uid", _figset_uid())

    * Transitional compatibility notice if existing files will be overwritten without explicit replace
    if "`replace_mode'" == "compat" {
        local any_exist = 0
        foreach fmt of local formats {
            capture confirm file `"`stemclean'.`fmt'"'
            if _rc == 0 local any_exist = 1
        }
        if `do_bw' == 1 {
            capture confirm file `"`stemclean'_bw.png"'
            if _rc == 0 local any_exist = 1
        }
        if `"`bundle_tgt'"' != "" {
            capture confirm file `"`bundle_tgt'"'
            if _rc == 0 local any_exist = 1
        }
        if `any_exist' == 1 {
            di as text "figset note: overwriting existing export file(s) for backward compatibility; pass replace explicitly (or noreplace to protect existing files)."
        }
    }

    * Stage 1: Render every requested format into unique temp file in SAME parent directory
    local nfmt = 0
    local stage1_err = 0
    local err_rc = 0
    local err_fmt ""
    local tmp_png_path ""
    local _disp_done = 0

    foreach fmt of local formats {
        local ++nfmt
        local f_`nfmt' "`fmt'"
        local tgt_`nfmt' `"`stemclean'.`fmt'"'
        local tmp_`nfmt' `"`pdir'/_ap_tmp_`uid'_`nfmt'.`fmt'"'
        local bak_`nfmt' `"`pdir'/_ap_bak_`uid'_`nfmt'.bak"'
        local hasbak_`nfmt' = 0
        local committed_`nfmt' = 0

        if "$FIGSET_TEST_FAIL_EXPORT_FMT" == "`fmt'" {
            local _rc_exp = 699
        }
        else if "`fmt'" == "gph" {
            * AP-16: Native graph save works on active and non-active graphs without graph display
            capture quietly graph save `grname' `"`tmp_`nfmt''"', replace
            local _rc_exp = _rc
        }
        else if "`fmt'" == "png" {
            capture quietly graph export `"`tmp_`nfmt''"', name(`grname') width(`px') as(png) replace
            local _rc_exp = _rc
            if `_rc_exp' == 693 & `_disp_done' == 0 {
                capture quietly graph display `grname'
                if _rc == 0 {
                    local _disp_done = 1
                    capture quietly graph export `"`tmp_`nfmt''"', name(`grname') width(`px') as(png) replace
                    local _rc_exp = _rc
                }
            }
        }
        else {
            capture quietly graph export `"`tmp_`nfmt''"', name(`grname') as(`fmt') replace
            local _rc_exp = _rc
            if `_rc_exp' == 693 & `_disp_done' == 0 {
                capture quietly graph display `grname'
                if _rc == 0 {
                    local _disp_done = 1
                    capture quietly graph export `"`tmp_`nfmt''"', name(`grname') as(`fmt') replace
                    local _rc_exp = _rc
                }
            }
        }

        local magic_ok = 0
        if `_rc_exp' == 0 {
            mata: st_local("magic_ok", strofreal(_figset_check_export_file(st_local("tmp_`nfmt'"), "`fmt'")))
        }
        if `_rc_exp' != 0 | `magic_ok' != 1 {
            local stage1_err = 1
            local err_rc = cond(`_rc_exp' != 0, `_rc_exp', 699)
            local err_fmt "`fmt'"
            continue, break
        }
        if "`fmt'" == "png" local tmp_png_path `"`tmp_`nfmt''"'
    }

    if `stage1_err' == 1 {
        * Clean up all staging temp files; ZERO existing targets touched!
        forvalues k = 1/`nfmt' {
            capture erase `"`tmp_`k''"'
        }
        di as error "figset error: export failed on format `err_fmt' (rc=`err_rc'); all staged temporary files cleaned and existing target files left untouched."
        forvalues k = 1/`nfmt' {
            local st_k = cond("`f_`k''" == "`err_fmt'", "failed", "aborted (target unchanged)")
            di as text `"  [`f_`k''] `st_k': `tgt_`k''"'
        }
        exit `err_rc'
    }

    * Stage 1b: Optional isolated Windows grayscale proof (never uses fixed script or pre-erases old output!)
    local bw_ready = 0
    local tmp_bw `"`pdir'/_ap_tmp_`uid'_bw.png"'
    local tgt_bw `"`stemclean'_bw.png"'
    local bak_bw `"`pdir'/_ap_bak_`uid'_bw.bak"'
    local hasbak_bw = 0

    if "`bw_status'" == "skipped" {
        local has_png : list posof "png" in formats
        if `has_png' == 0 {
            di as text "  (Note: bwcheck skipped because png is not in formats().)"
        }
        else {
            di as text "  (Note: bwcheck skipped because Windows System.Drawing is required; current OS is `c(os)'.)"
        }
    }
    else if `do_bw' == 1 {
        local tmpd "`c(tmpdir)'"
        local tmpd : subinstr local tmpd "\" "/" , all
        if substr("`tmpd'", -1, 1) == "/" {
            local tmpd = substr("`tmpd'", 1, strlen("`tmpd'") - 1)
        }
        local ps1 `"`tmpd'/_ap_bw_`uid'.ps1"'
        if "$FIGSET_TEST_FAIL_BW" == "1" {
            local bw_ok = 0
        }
        else {
            mata: _figset_write_bw_ps1(st_local("ps1"))
            capture quietly shell powershell -NonInteractive -InputFormat None -NoProfile -ExecutionPolicy Bypass -File "`ps1'" "`tmp_png_path'" "`tmp_bw'"
            capture erase `"`ps1'"'
            local bw_ok = 0
            mata: st_local("bw_ok", strofreal(_figset_check_export_file(st_local("tmp_bw"), "png")))
        }
        if `bw_ok' == 1 {
            local bw_ready = 1
            local bw_status "done"
        }
        else {
            capture erase `"`tmp_bw'"'
            local bw_status "failed"
            di as text "  (Warning: bwcheck grayscale generation failed; no grayscale file was updated.)"
            if "`strict'" != "" {
                forvalues k = 1/`nfmt' {
                    capture erase `"`tmp_`k''"'
                }
                di as error "figset error: strict mode aborted export because bwcheck failed."
                exit 699
            }
        }
    }

    * Stage 1c: Optional bundled dynamic scheme file (AP-23)
    local scm_ready = 0
    local tmp_scm `"`pdir'/_ap_tmp_`uid'_scm.scheme"'
    local bak_scm `"`pdir'/_ap_bak_`uid'_scm.bak"'
    local hasbak_scm = 0
    local committed_scm = 0
    if `"`bundle_src'"' != "" & `"`bundle_tgt'"' != "" {
        capture copy `"`bundle_src'"' `"`tmp_scm'"', replace
        local _src_rc = _rc
        local _scm_ok = 0
        if `_src_rc' == 0 {
            mata: st_local("_scm_ok", strofreal(_figset_is_acadfig_scheme(st_local("tmp_scm"))))
        }
        if `_src_rc' != 0 | `_scm_ok' != 1 {
            capture erase `"`tmp_scm'"'
            capture erase `"`tmp_bw'"'
            forvalues k = 1/`nfmt' {
                capture erase `"`tmp_`k''"'
            }
            di as error `"figset error: bundlescheme failed to stage `bundle_tgt' (rc=`=cond(`_src_rc'!=0,`_src_rc',603)'); export aborted."'
            exit `=cond(`_src_rc'!=0, `_src_rc', 603)'
        }
        local scm_ready = 1
    }

    * Stage 2: Backup existing targets & commit staged files atomically (rollback on commit failure)
    forvalues k = 1/`nfmt' {
        capture confirm file `"`tgt_`k''"'
        if _rc == 0 {
            capture copy `"`tgt_`k''"' `"`bak_`k''"', replace
            if _rc == 0 local hasbak_`k' = 1
        }
    }
    if `bw_ready' == 1 {
        capture confirm file `"`tgt_bw'"'
        if _rc == 0 {
            capture copy `"`tgt_bw'"' `"`bak_bw'"', replace
            if _rc == 0 local hasbak_bw = 1
        }
    }
    if `scm_ready' == 1 {
        capture confirm file `"`bundle_tgt'"'
        if _rc == 0 {
            capture copy `"`bundle_tgt'"' `"`bak_scm'"', replace
            if _rc == 0 local hasbak_scm = 1
        }
    }

    local commit_err = 0
    local commit_rc  = 0
    local commit_fmt ""
    forvalues k = 1/`nfmt' {
        if "$FIGSET_TEST_FAIL_COMMIT_FMT" == "`f_`k''" {
            local _crc = 603
        }
        else {
            capture copy `"`tmp_`k''"' `"`tgt_`k''"', replace
            local _crc = _rc
        }
        if `_crc' != 0 {
            local commit_err = 1
            local commit_rc  = `_crc'
            local commit_fmt "`f_`k''"
            continue, break
        }
        local committed_`k' = 1
    }

    if `commit_err' == 0 & `scm_ready' == 1 {
        if "$FIGSET_TEST_FAIL_COMMIT_FMT" == "scheme" {
            local _scrc = 603
        }
        else {
            capture copy `"`tmp_scm'"' `"`bundle_tgt'"', replace
            local _scrc = _rc
        }
        if `_scrc' != 0 {
            local commit_err = 1
            local commit_rc  = `_scrc'
            local commit_fmt "scheme"
        }
        else {
            local committed_scm = 1
        }
    }

    if `commit_err' == 0 & `bw_ready' == 1 {
        capture copy `"`tmp_bw'"' `"`tgt_bw'"', replace
        if _rc != 0 {
            local bw_status "failed"
            local bw_ready = 0
            di as text `"  (Warning: could not commit grayscale check file `tgt_bw'.)"'
        }
    }

    if `commit_err' == 1 {
        * Roll back all already-committed formats from backups
        local unrecovered ""
        forvalues k = 1/`nfmt' {
            capture erase `"`tmp_`k''"'
            if `committed_`k'' == 1 {
                if `hasbak_`k'' == 1 {
                    capture copy `"`bak_`k''"' `"`tgt_`k''"', replace
                    if _rc != 0 local unrecovered `"`unrecovered' `tgt_`k''"'
                }
                else {
                    capture erase `"`tgt_`k''"'
                    if _rc != 0 local unrecovered `"`unrecovered' `tgt_`k''"'
                }
            }
            if `hasbak_`k'' == 1 capture erase `"`bak_`k''"'
        }
        capture erase `"`tmp_scm'"'
        if `committed_scm' == 1 {
            if `hasbak_scm' == 1 {
                capture copy `"`bak_scm'"' `"`bundle_tgt'"', replace
                if _rc != 0 local unrecovered `"`unrecovered' `bundle_tgt'"'
            }
            else {
                capture erase `"`bundle_tgt'"'
                if _rc != 0 local unrecovered `"`unrecovered' `bundle_tgt'"'
            }
        }
        if `hasbak_scm' == 1 capture erase `"`bak_scm'"'
        capture erase `"`tmp_bw'"'
        if `hasbak_bw' == 1 capture erase `"`bak_bw'"'
        di as error "figset error: commit failed for format `commit_fmt' (rc=`commit_rc'); rolled back previous formats."
        if strtrim(`"`unrecovered'"') != "" {
            di as error `"  WARNING - could not restore path(s): `unrecovered'"'
        }
        exit `commit_rc'
    }

    * Commit succeeded -> clean up all temporary & backup files
    local exported_files ""
    local processed_objs ""
    local failed_objs ""
    local n_proc = 0
    local n_fail = 0
    local eff_dpi = round(`px' / `xinch', 0.1)
    local png_w_ret = .

    forvalues k = 1/`nfmt' {
        capture erase `"`tmp_`k''"'
        if `hasbak_`k'' == 1 capture erase `"`bak_`k''"'
        local exported_files `"`exported_files' `tgt_`k''"'
        local processed_objs "`processed_objs' export:`f_`k''"
        local ++n_proc
        if "`f_`k''" == "png" {
            local png_w_ret = `px'
            local xfmt : display %4.2f `xinch'
            local dfmt : display %5.1f `eff_dpi'
            local xfmt = strtrim("`xfmt'")
            local dfmt = strtrim("`dfmt'")
            di as text "  -> Exported PNG (`px'px; declared width=`xfmt'in, effective DPI=`dfmt'; PNG pHYs metadata unchanged): " as result `"`tgt_`k''"'
        }
        else {
            di as text "  -> Exported " upper("`f_`k''") ": " as result `"`tgt_`k''"'
        }
    }
    if `scm_ready' == 1 {
        capture erase `"`tmp_scm'"'
        if `hasbak_scm' == 1 capture erase `"`bak_scm'"'
        local exported_files `"`exported_files' `bundle_tgt'"'
        local processed_objs "`processed_objs' export:scheme"
        local ++n_proc
        di as text "  -> Exported bundled dynamic scheme: " as result `"`bundle_tgt'"'
    }
    else {
        local _has_gph_out : list posof "gph" in formats
        if `_has_gph_out' > 0 & substr("`g_scm'", 1, 5) == "_af6_" {
            di as text `"  (Note: LiveGPH uses dynamic scheme `g_scm'; reopen across sessions via {cmd:figset use "`stemclean'.gph"}, or export with {cmd:bundlescheme} to bundle scheme-`g_scm'.scheme.)"'
        }
        else if "`bundlescheme'" != "" & `_has_gph_out' > 0 {
            di as text "  (Note: bundlescheme skipped because graph `grname' uses non-dynamic scheme `g_scm'.)"
        }
    }
    if `bw_ready' == 1 {
        capture erase `"`tmp_bw'"'
        if `hasbak_bw' == 1 capture erase `"`bak_bw'"'
        local exported_files `"`exported_files' `tgt_bw'"'
        local processed_objs "`processed_objs' export:bwcheck"
        local ++n_proc
        di as text "  -> Exported B&W print check: " as result `"`tgt_bw'"'
    }
    else if "`bw_status'" == "failed" {
        local failed_objs "export:bwcheck"
        local ++n_fail
    }

    return local exported_files `"`exported_files'"'
    return local processed_objs "`processed_objs'"
    return local failed_objs    "`failed_objs'"
    return local bwcheck_status "`bw_status'"
    return scalar n_processed   = `n_proc'
    return scalar n_failed      = `n_fail'
    return scalar xsize         = `xinch'
    return scalar ysize         = `yinch'
    if `png_w_ret' < . {
        return scalar dpi           = `dpi'
        return scalar effective_dpi = `eff_dpi'
        return scalar png_width     = `png_w_ret'
    }
end

* =============================================================================
* Helper 5: Multi-Line Textbox Enumerator & Rollback-Safe Rewriter (AP-01)
* =============================================================================
program define _figset_apply_mixed, rclass
    args grname cnfont enfont mathit prev_cn prev_en

    local n_proc = 0
    local n_skip = 0
    local n_fail = 0
    local p_objs ""
    local s_objs ""
    local f_objs ""

    foreach p in title subtitle yaxis1.title yaxis2.title xaxis1.title xaxis2.title ///
        grpaxis.title supaxis.title varaxis.title ///
        clegend.zaxis.title clegend.title plegend.title ///
        b1title l1title r1title t1title note caption plotregion1.title plotregion1.subtitle {
        local isbold = inlist("`p'", "title", "subtitle", "plotregion1.title", "plotregion1.subtitle")
        _figset_rewrite_tb "`grname'" "`p'" `"`cnfont'"' `"`enfont'"' `isbold' `mathit' `"`prev_cn'"' `"`prev_en'"'
        local st `"`r(status)'"'
        if "`st'" == "processed" {
            local ++n_proc
            local p_objs "`p_objs' `p'"
        }
        else if "`st'" == "skipped" {
            local ++n_skip
            local s_objs "`s_objs' `p'"
        }
        else {
            local ++n_fail
            local f_objs "`f_objs' `p'"
        }
    }

    * AP-22: bygraph_g panel subtitle array (plotregion1.subtitle[1..k])
    * Pass bold_mode=2: regular font weight while preserving upright (a)-(h)/(A)-(H) panel tags
    local nsub = 0
    capture local nsub = 0`.`grname'.plotregion1.subtitle.arrnels'
    forvalues k = 1/`nsub' {
        local sp "plotregion1.subtitle[`k']"
        _figset_rewrite_tb "`grname'" "`sp'" `"`cnfont'"' `"`enfont'"' 2 `mathit' `"`prev_cn'"' `"`prev_en'"'
        local st `"`r(status)'"'
        if "`st'" == "processed" {
            local ++n_proc
            local p_objs "`p_objs' `sp'"
        }
        else if "`st'" == "skipped" {
            local ++n_skip
            local s_objs "`s_objs' `sp'"
        }
        else {
            local ++n_fail
            local f_objs "`f_objs' `sp'"
        }
    }

    foreach byax in plotregion1.xaxis1 plotregion1.yaxis1 plotregion1.xaxis2 plotregion1.yaxis2 {
        local nby = 0
        capture local nby = 0`.`grname'.`byax'.arrnels'
        forvalues k = 1/`nby' {
            local bp "`byax'[`k'].title"
            _figset_rewrite_tb "`grname'" "`bp'" `"`cnfont'"' `"`enfont'"' 0 `mathit' `"`prev_cn'"' `"`prev_en'"'
            local st `"`r(status)'"'
            if "`st'" == "processed" {
                local ++n_proc
                local p_objs "`p_objs' `bp'"
            }
            else if "`st'" == "skipped" {
                local ++n_skip
                local s_objs "`s_objs' `bp'"
            }
            else {
                local ++n_fail
                local f_objs "`f_objs' `bp'"
            }
        }
    }

    * AP-22: In-plot text() annotations (plotregion1.textbox1..30)
    local _tb_miss = 0
    forvalues k = 1/30 {
        local _tbcls ""
        capture local _tbcls "`.`grname'.plotregion1.textbox`k'.classname'"
        if inlist("`_tbcls'", "pos_textbox", "textbox", "sized_textbox") {
            local _tb_miss = 0
            local tp "plotregion1.textbox`k'"
            _figset_rewrite_tb "`grname'" "`tp'" `"`cnfont'"' `"`enfont'"' 0 `mathit' `"`prev_cn'"' `"`prev_en'"'
            local st `"`r(status)'"'
            if "`st'" == "processed" {
                local ++n_proc
                local p_objs "`p_objs' `tp'"
            }
            else if "`st'" == "skipped" {
                local ++n_skip
                local s_objs "`s_objs' `tp'"
            }
            else {
                local ++n_fail
                local f_objs "`f_objs' `tp'"
            }
        }
        else {
            local ++_tb_miss
            if `_tb_miss' >= 5 continue, break
        }
    }

    local ldraw ""
    capture local ldraw "`.`grname'.legend.draw_view.istrue'"
    if "`ldraw'" == "1" {
        local nkeys = 0
        capture local nkeys = 0`.`grname'.legend.plotregion1.label.arrnels'
        if `nkeys' >= 1 {
            forvalues i = 1/`nkeys' {
                local lp "legend.plotregion1.label[`i']"
                _figset_rewrite_tb "`grname'" "`lp'" `"`cnfont'"' `"`enfont'"' 0 `mathit' `"`prev_cn'"' `"`prev_en'"'
                local st `"`r(status)'"'
                if "`st'" == "processed" {
                    local ++n_proc
                    local p_objs "`p_objs' `lp'"
                }
                else if "`st'" == "skipped" {
                    local ++n_skip
                    local s_objs "`s_objs' `lp'"
                }
                else {
                    local ++n_fail
                    local f_objs "`f_objs' `lp'"
                }
            }
        }
    }

    return scalar n_processed   = `n_proc'
    return scalar n_skipped     = `n_skip'
    return scalar n_failed      = `n_fail'
    return local processed_objs `"`p_objs'"'
    return local skipped_objs   `"`s_objs'"'
    return local failed_objs    `"`f_objs'"'
end

* =============================================================================
* Helper 5b: Read-Only Unpolished-Subplot Scanner for combinegraph_g (AP-27)
* Never modifies any child subgraph. Flags child graphs with raw non-ASCII
* text (when outer/mixed expects fontface) or uncompacted CJK legend widths.
* =============================================================================
program define _figset_scan_combine_unpol, rclass
    args grname expect_mixed

    * Detect whether outer combinegraph_g already uses mixed-font SMCL
    local outer_mixed = (`expect_mixed' == 1)
    if `outer_mixed' == 0 {
        foreach op in title subtitle note caption {
            local _onl = 0
            capture local _onl = 0`.`grname'.`op'.text.arrnels'
            if `_onl' >= 1 {
                local _ot ""
                capture local _ot `"`.`grname'.`op'.text[1]'"'
                if strpos(`"`_ot'"', "{fontface ") > 0 local outer_mixed = 1
            }
        }
    }

    local unpol ""
    forvalues sg = 1/12 {
        local _sgc ""
        capture local _sgc "`.`grname'.plotregion1.graph`sg'.classname'"
        if "`_sgc'" == "" continue, break

        local is_unpol = 0
        * Check 1: Unpolished CJK legend (wide-char label present, specified_textwidth16 not compacted)
        local _ld ""
        capture local _ld "`.`grname'.plotregion1.graph`sg'.legend.draw_view.istrue'"
        if "`_ld'" == "1" {
            local _nk = 0
            capture local _nk = 0`.`grname'.plotregion1.graph`sg'.legend.plotregion1.label.arrnels'
            forvalues li = 1/`_nk' {
                local _lt ""
                capture local _lt `"`.`grname'.plotregion1.graph`sg'.legend.plotregion1.label[`li'].text[1]'"'
                if `"`_lt'"' != "" {
                    local _hasw = 0
                    mata: st_local("_hasw", strofreal(_figset_has_non_en(st_local("_lt"))))
                    if `_hasw' == 1 {
                        local _stw = -1
                        capture local _stw = `.`grname'.plotregion1.graph`sg'.legend.plotregion1.label[`li'].specified_textwidth16.val'
                        if `_stw' == . | `_stw' <= 0 local is_unpol = 1
                        if `outer_mixed' == 1 & strpos(`"`_lt'"', "{fontface ") == 0 local is_unpol = 1
                    }
                }
            }
        }

        * Check 2: When mixed-font mode is expected, check drawn non-ASCII titles lacking {fontface }
        if `is_unpol' == 0 & `outer_mixed' == 1 {
            foreach tp in title subtitle xaxis1.title yaxis1.title {
                local _td ""
                capture local _td "`.`grname'.plotregion1.graph`sg'.`tp'.draw_view.istrue'"
                if "`_td'" != "1" continue
                local _tnl = 0
                capture local _tnl = 0`.`grname'.plotregion1.graph`sg'.`tp'.text.arrnels'
                if `_tnl' < 1 continue
                local _tt ""
                capture local _tt `"`.`grname'.plotregion1.graph`sg'.`tp'.text[1]'"'
                if `"`_tt'"' != "" {
                    local _hasw = 0
                    mata: st_local("_hasw", strofreal(_figset_has_non_en(st_local("_tt"))))
                    if `_hasw' == 1 & strpos(`"`_tt'"', "{fontface ") == 0 {
                        local is_unpol = 1
                    }
                }
            }
        }

        if `is_unpol' == 1 local unpol "`unpol' `sg'"
    }
    local unpol = strtrim("`unpol'")
    return local unpolished_subgraphs "`unpol'"
end

* =============================================================================
* Helper 5b: Cool-Gray Full-Width Subplot Header Strip (v2.6.0 `panelstrip`)
* On single graphs: styles `.title` as full-width #F4F6F9 strip with #DEE4EC
* hairline border (for pre-combine subplots).
* On combinegraph_g (graph combine / grc1leg2): styles every embedded subplot's
* `.plotregion1.graph<k>.title` while leaving the outer combined `.title` pure white.
* =============================================================================
program define _figset_apply_panelstrip, rclass
    args grname

    local n_proc = 0
    local n_skip = 0
    local n_fail = 0
    local p_objs ""
    local s_objs ""
    local f_objs ""

    local gcls ""
    capture local gcls "`.`grname'.classname'"

    local targets ""
    if "`gcls'" == "combinegraph_g" {
        forvalues sg = 1/16 {
            local _sgc ""
            capture local _sgc "`.`grname'.plotregion1.graph`sg'.classname'"
            if "`_sgc'" == "" continue, break
            local targets `"`targets' plotregion1.graph`sg'.title"'
        }
    }
    else {
        local targets "title"
    }

    foreach tp of local targets {
        local drawn ""
        capture local drawn "`.`grname'.`tp'.draw_view.istrue'"
        local nl = 0
        capture local nl = 0`.`grname'.`tp'.text.arrnels'
        local has_txt = 0
        if "`drawn'" == "1" & `nl' >= 1 {
            forvalues li = 1/`nl' {
                local _t ""
                capture local _t `"`.`grname'.`tp'.text[`li']'"'
                if strtrim(`"`_t'"') != "" local has_txt = 1
            }
        }
        if `has_txt' != 1 {
            local ++n_skip
            local s_objs "`s_objs' `tp'.panelstrip"
            continue
        }

        if "$FIGSET_TEST_FAIL_OP" == "panelstrip" {
            local _rc1 = 998
            local _rc2 = 998
        }
        else {
            * Style-aware strip typography: preserves heading > axis_title hierarchy across compact/default/slides
            local _ps_sz "3.35"
            local _ps_is_sub = (strpos("`tp'", "plotregion1.graph") == 1)
            if !`_ps_is_sub' {
                local _ps_scm ""
                capture local _ps_scm "`.`grname'._scheme.scheme_name'"
                local _ps_st ""
                if substr("`_ps_scm'", 1, 5) == "_af6_" {
                    _figset_decode_af6_scheme "`_ps_scm'"
                    if r(valid) == 1 local _ps_st "`r(style)'"
                }
                if "`_ps_st'" == "" local _ps_st "$FIGSET_STYLE"
                if "`_ps_st'" == "slides"       local _ps_sz "4.05"
                else if "`_ps_st'" == "compact" local _ps_sz "3.35"
                else                            local _ps_sz "3.55"
            }
            capture gr_edit .`tp'.as_textbox.setstyle, style(yes)
            local _rc1 = _rc
            capture gr_edit .`tp'.style.editstyle drawbox(yes) size(`_ps_sz') ///
                fillcolor("244 246 249") ///
                linestyle(color("222 228 236") width(0.16) pattern(solid)) ///
                margin(t=1.2 b=1.2 l=1.2 r=1.2) ///
                boxmargin(t=0.5 b=2.0 l=0 r=0) editcopy
            local _rc2 = _rc
        }

        if `_rc1' == 0 & `_rc2' == 0 {
            local ++n_proc
            local p_objs "`p_objs' `tp'.panelstrip"
        }
        else {
            local ++n_fail
            local f_objs "`f_objs' `tp'.panelstrip"
        }
    }

    return scalar n_processed    = `n_proc'
    return scalar n_skipped      = `n_skip'
    return scalar n_failed       = `n_fail'
    return local  processed_objs `"`=strtrim("`p_objs'")'"'
    return local  skipped_objs   `"`=strtrim("`s_objs'")'"'
    return local  failed_objs    `"`=strtrim("`f_objs'")'"'
end

* =============================================================================
* Helper 5b2: Flush-Zero Bar Baseline (v3.2.0 `barbase`)
* Removes the bottom plotregion margin hover gap on twoway bar / rbar / histogram
* while preserving top, left, and right plotregion margins intact.
* =============================================================================
program define _figset_apply_barbase, rclass
    args grname

    local n_proc = 0
    local n_skip = 0
    local n_fail = 0
    local p_objs ""
    local s_objs ""
    local f_objs ""

    local gcls ""
    capture local gcls "`.`grname'.classname'"

    local targets ""
    if "`gcls'" == "combinegraph_g" {
        forvalues sg = 1/16 {
            local _sgc ""
            capture local _sgc "`.`grname'.plotregion1.graph`sg'.classname'"
            if "`_sgc'" == "" continue, break
            if "`_sgc'" == "twowaygraph_g" {
                local _has_bar = 0
                forvalues pi = 1/30 {
                    local _pt ""
                    capture local _pt "`.`grname'.plotregion1.graph`sg'.plotregion1.plot`pi'.type.stylename'"
                    if "`_pt'" == "" continue, break
                    if inlist("`_pt'", "bar", "rbar", "histogram") {
                        local _has_bar = 1
                        continue, break
                    }
                }
                if `_has_bar' == 1 {
                    local targets `"`targets' plotregion1.graph`sg'.plotregion1"'
                }
                else {
                    local ++n_skip
                    local s_objs "`s_objs' plotregion1.graph`sg'.barbase"
                }
            }
            else {
                local ++n_skip
                local s_objs "`s_objs' plotregion1.graph`sg'.barbase"
            }
        }
    }
    else {
        local _prc ""
        capture local _prc "`.`grname'.plotregion1.classname'"
        if "`_prc'" == "plotregion" {
            local targets "plotregion1"
        }
        else {
            local ++n_skip
            local s_objs "`s_objs' plotregion1.barbase"
        }
    }

    foreach prp of local targets {
        if "$FIGSET_TEST_FAIL_OP" == "barbase" {
            local _rc1 = 998
        }
        else {
            capture gr_edit .`prp'.style.editstyle margin(b=0) editcopy
            local _rc1 = _rc
        }
        if `_rc1' == 0 {
            local ++n_proc
            local p_objs "`p_objs' `prp'.barbase"
        }
        else {
            local ++n_fail
            local f_objs "`f_objs' `prp'.barbase"
        }
    }

    return scalar n_processed    = `n_proc'
    return scalar n_skipped      = `n_skip'
    return scalar n_failed       = `n_fail'
    return local  processed_objs `"`=strtrim("`p_objs'")'"'
    return local  skipped_objs   `"`=strtrim("`s_objs'")'"'
    return local  failed_objs    `"`=strtrim("`f_objs'")'"'
end

* =============================================================================
* Helper 5b3: Calibrate Outer Title/Subtitle/Note/Caption on Tall Multi-Row
* Combine Graphs (v3.2.0). Prevents outer note/title from rendering larger than
* subplot titles when min(xsize, ysize) > 4.2in (e.g., 2x2 combine 8.4x6.2in).
* Computed purely from min(xsize, ysize) -> 100% idempotent; respects user custom sizes.
* =============================================================================
program define _figset_scale_combine_outer, rclass
    args grname

    local n_proc = 0
    local p_objs ""

    local gcls ""
    capture local gcls "`.`grname'.classname'"
    if "`gcls'" != "combinegraph_g" {
        return scalar n_processed = 0
        return local processed_objs ""
        exit
    }

    local dx = .
    local dy = .
    capture local dx = `.`grname'.style.declared_xsize.val'
    capture local dy = `.`grname'.style.declared_ysize.val'
    if `dx' >= . | `dy' >= . | `dx' <= 0 | `dy' <= 0 {
        return scalar n_processed = 0
        return local processed_objs ""
        exit
    }

    local min_dim = min(`dx', `dy')
    if `min_dim' <= 4.2 {
        return scalar n_processed = 0
        return local processed_objs ""
        exit
    }

    * Determine whether combined graph uses slides typography
    local _co_scm ""
    capture local _co_scm "`.`grname'._scheme.scheme_name'"
    local _co_st ""
    if substr("`_co_scm'", 1, 5) == "_af6_" {
        _figset_decode_af6_scheme "`_co_scm'"
        if r(valid) == 1 local _co_st "`r(style)'"
    }
    if "`_co_st'" == "" local _co_st "$FIGSET_STYLE"
    local is_sl = ("`_co_st'" == "slides")
    local is_cp = ("`_co_st'" == "compact")

    local base_title    = cond(`is_sl', 4.30, cond(`is_cp', 4.00, 3.85))
    local base_subtitle = cond(`is_sl', 4.05, 3.55)
    local base_note     = cond(`is_sl', 3.35, 3.19)
    local base_caption  = cond(`is_sl', 3.35, 3.19)

    * Target raw physical pt (preserves title > subplot header > note hierarchy AND >= 7pt @ 160mm)
    local pt_title    = cond(`is_sl', 15.0, 13.0)
    local pt_subtitle = cond(`is_sl', 13.2, 11.5)
    local pt_note     = cond(`is_sl', 11.2,  9.8)
    local pt_caption  = cond(`is_sl', 11.2,  9.8)

    local flr_title    = 2.15
    local flr_subtitle = 1.95
    local flr_note     = 1.70
    local flr_caption  = 1.70

    foreach tp in title subtitle note caption {
        local drawn ""
        capture local drawn "`.`grname'.`tp'.draw_view.istrue'"
        if "`drawn'" != "1" continue
        local nl = 0
        capture local nl = 0`.`grname'.`tp'.text.arrnels'
        local has_txt = 0
        if `nl' >= 1 {
            forvalues li = 1/`nl' {
                local _t ""
                capture local _t `"`.`grname'.`tp'.text[`li']'"'
                if strtrim(`"`_t'"') != "" local has_txt = 1
            }
        }
        if `has_txt' != 1 continue

        local cur_sz = .
        capture local cur_sz = `.`grname'.`tp'.style.size.val'
        if `cur_sz' >= . continue

        local b_sz = `base_`tp''
        local tgt_sz = round(max(`flr_`tp'', min(`b_sz', `pt_`tp'' / (0.72 * `min_dim'))), 0.01)
        if `tgt_sz' >= `b_sz' - 0.02 continue

        * Respect explicit user custom size(); only edit scheme-default or already-calibrated target
        if abs(`cur_sz' - `b_sz') <= 0.06 | abs(`cur_sz' - `tgt_sz') <= 0.03 {
            capture gr_edit .`tp'.style.editstyle size(`tgt_sz') editcopy
            if _rc == 0 {
                local ++n_proc
                local p_objs "`p_objs' combine_outer_`tp'"
            }
        }
    }

    return scalar n_processed    = `n_proc'
    return local  processed_objs `"`=strtrim("`p_objs'")'"'
end

* =============================================================================
* Helper 5c: Restore 3D Jewel / Contrast / Clean Markers (v2.6.0 `fixmarkers`)
* Restores translucent fill + dark rim depth on marker-bearing plot layers
* flattened by third-party packages (e.g., binscatter2, binsreg, rdplot) or
* upgrades scatter clouds to active markstyle(jewel | contrast | clean).
* Strictly skips non-marker plot types (line, bar, rbar, area, rcap, rspike)
* and invisible text-label scatters (symbol == none / i). Never changes symbol.
* =============================================================================
program define _figset_fix_markers, rclass
    args grname eff_pal eff_mk

    local n_proc = 0
    local n_skip = 0
    local n_fail = 0
    local p_objs ""
    local s_objs ""
    local f_objs ""

    local use_pal "`eff_pal'"
    local use_mk  "`eff_mk'"
    local use_st  "$FIGSET_STYLE"
    local _gscm ""
    capture local _gscm "`.`grname'._scheme.scheme_name'"
    if substr("`_gscm'", 1, 5) == "_af6_" {
        _figset_decode_af6_scheme "`_gscm'"
        if r(valid) == 1 {
            if "$FIGSET_PALETTE" == ""   local use_pal "`r(palette)'"
            if "$FIGSET_MARKSTYLE" == "" local use_mk  "`r(markstyle)'"
            if "`use_st'" == ""          local use_st  "`r(style)'"
        }
    }
    if "`use_pal'" == "" local use_pal "classic"
    if "`use_mk'"  == "" local use_mk  "jewel"
    local _fm_sld = ("`use_st'" == "slides")

    mata: _figset_palette_derive("`use_pal'", "categorical")

    local gcls ""
    capture local gcls "`.`grname'.classname'"

    local pr_list ""
    if "`gcls'" == "combinegraph_g" {
        forvalues sg = 1/16 {
            local _sgc ""
            capture local _sgc "`.`grname'.plotregion1.graph`sg'.classname'"
            if "`_sgc'" == "" continue, break
            local pr_list `"`pr_list' plotregion1.graph`sg'.plotregion1"'
        }
    }
    else if "`gcls'" == "bygraph_g" {
        forvalues bp = 1/16 {
            local _bpc ""
            capture local _bpc "`.`grname'.plotregion1.plotregion`bp'.classname'"
            if "`_bpc'" == "" continue, break
            local pr_list `"`pr_list' plotregion1.plotregion`bp'"'
        }
    }
    else {
        local pr_list "plotregion1"
    }

    foreach prp of local pr_list {
        local m = 0
        forvalues k = 1/15 {
            local _pcls ""
            capture local _pcls "`.`grname'.`prp'.plot`k'.classname'"
            if "`_pcls'" == "" continue, break

            local _pt ""
            capture local _pt "`.`grname'.`prp'.plot`k'.type.stylename'"
            if !inlist("`_pt'", "scatter", "connected", "dropline", "rcapsym", "pcscatter", "scatteri") {
                continue
            }

            local _sym ""
            capture local _sym "`.`grname'.`prp'.plot`k'.style.marker.symbol.stylename'"
            if inlist("`_sym'", "", "none", "i") {
                continue
            }

            local ++m
            local idx = mod(`m' - 1, 12) + 1
            local cur_sz = .
            capture local cur_sz = `.`grname'.`prp'.plot`k'.style.marker.size.val'

            if "`use_mk'" == "contrast" {
                local t_fill `"`mcf_spec_`idx''"'
                local t_rim  `"`mcr_spec_`idx''"'
                local t_lw   = cond(`_fm_sld', "0.26", "0.22")
                local base_sz = cond(`idx' == 1, 1.38, cond(`idx' == 2, 1.36, cond(`idx' == 3, 1.32, cond(`idx' == 4, 1.38, 1.32))))
                if `_fm_sld' local base_sz = round(`base_sz' + 0.14, 0.02)
            }
            else if "`use_mk'" == "clean" {
                local t_fill "255 255 255%96"
                local t_rim  `"`c`idx''"'
                local t_lw   = cond(`_fm_sld', "0.40", "0.36")
                local base_sz = cond(`_fm_sld', 1.32, 1.18)
            }
            else {
                local t_fill `"`mf`idx''%76"'
                local t_rim  `"`mr`idx''%94"'
                local t_lw   = cond(`_fm_sld', "0.24", "0.20")
                local base_sz = cond(`idx' == 1, 1.22, cond(`idx' == 2, 1.24, cond(`idx' == 3, 1.18, cond(`idx' == 4, 1.24, 1.20))))
                if `_fm_sld' local base_sz = round(`base_sz' + 0.14, 0.02)
            }
            local t_sz = cond(`cur_sz' < . & `cur_sz' > `base_sz', `cur_sz', `base_sz')

            if "$FIGSET_TEST_FAIL_OP" == "fixmarkers" {
                local _mrc = 998
            }
            else {
                capture gr_edit .`prp'.plot`k'.style.editstyle ///
                    marker(fillcolor("`t_fill'") linestyle(color("`t_rim'") width(`t_lw')) size(`t_sz')) editcopy
                local _mrc = _rc
            }

            if `_mrc' == 0 {
                local ++n_proc
                local p_objs "`p_objs' `prp'.plot`k'"
            }
            else {
                local ++n_fail
                local f_objs "`f_objs' `prp'.plot`k'"
            }
        }
    }

    if `n_proc' == 0 & `n_fail' == 0 {
        local n_skip = 1
        local s_objs "fixmarkers"
    }

    return scalar n_processed    = `n_proc'
    return scalar n_skipped      = `n_skip'
    return scalar n_failed       = `n_fail'
    return local  processed_objs `"`=strtrim("`p_objs'")'"'
    return local  skipped_objs   `"`=strtrim("`s_objs'")'"'
    return local  failed_objs    `"`=strtrim("`f_objs'")'"'
end

program define _figset_rewrite_tb, rclass
    args grname gpath cnfont enfont isbold mathit prev_cn prev_en

    local drawn ""
    capture local drawn "`.`grname'.`gpath'.draw_view.istrue'"
    if "`drawn'" != "1" {
        return local status "skipped"
        return local reason "not_drawn"
        exit
    }

    local nlines = 0
    capture local nlines = 0`.`grname'.`gpath'.text.arrnels'
    if _rc != 0 | `nlines' < 1 {
        return local status "skipped"
        return local reason "empty_array"
        exit
    }

    * Read ALL lines into memory first (preserves blank lines & ordering)
    local any_nonblank = 0
    local read_err = 0
    local read_err_ln = 0
    forvalues ln = 1/`nlines' {
        capture local orig_`ln' `"`.`grname'.`gpath'.text[`ln']'"'
        if _rc != 0 {
            local read_err = 1
            local read_err_ln = `ln'
            continue, break
        }
        if strtrim(`"`orig_`ln''"') != "" local any_nonblank = 1
    }
    if `read_err' == 1 {
        return local status "failed"
        return local reason "read_error_line_`read_err_ln'"
        exit
    }
    if `any_nonblank' == 0 {
        return local status "skipped"
        return local reason "all_blank"
        exit
    }

    * Validate and prepare EVERY line in memory BEFORE touching the graph
    local any_changed = 0
    local skip_unsafe = 0
    local skip_reason ""
    local skip_ln = 0
    forvalues ln = 1/`nlines' {
        local _cur_in `"`orig_`ln''"'
        local _val_err ""
        mata: st_local("_val_err", _figset_smcl_validate(st_local("_cur_in")))
        if `"`_val_err'"' != "" {
            local skip_unsafe = 1
            local skip_reason `"`_val_err'"'
            local skip_ln = `ln'
            continue, break
        }
        local _rep ""
        mata: st_local("_rep", _figset_format_line(st_local("_cur_in"), st_local("cnfont"), st_local("enfont"), `isbold', `mathit', st_local("prev_cn"), st_local("prev_en")))
        local new_`ln' `"`_rep'"'
        if `"`new_`ln''"' != `"`orig_`ln''"' {
            local any_changed = 1
        }
    }
    if `skip_unsafe' == 1 {
        di as text `"figset note: skipped `grname'.`gpath' (line `skip_ln': `skip_reason'); original text preserved intact."'
        return local status "skipped"
        return local reason `"`skip_reason'"'
        exit
    }

    if `any_changed' == 0 {
        return local status "processed"
        return local reason "unchanged_idempotent"
        exit
    }

    * Write back all prepared lines; roll back completely if ANY step fails
    capture quietly gr_edit .`gpath'.text = {}
    local wrc = _rc
    if `wrc' == 0 {
        forvalues ln = 1/`nlines' {
            if "$FIGSET_TEST_FAIL_PATH" == "`gpath'" & "$FIGSET_TEST_FAIL_LINE" == "`ln'" {
                local wrc = 999
            }
            else {
                capture quietly gr_edit .`gpath'.text.Arrpush `"`new_`ln''"'
                local wrc = _rc
            }
            if `wrc' != 0 continue, break
        }
    }

    if `wrc' != 0 {
        * Rollback to exact original line array
        capture quietly gr_edit .`gpath'.text = {}
        forvalues ln = 1/`nlines' {
            capture quietly gr_edit .`gpath'.text.Arrpush `"`orig_`ln''"'
        }
        return local status "failed"
        return local reason "writeback_error_rc_`wrc'"
        exit
    }

    return local status "processed"
    return local reason "ok"
end

* =============================================================================
* Helper 5c: Controlled Axis Custom Tick-Label Mixed Font (AP-24)
* Guardrails:
*   1. Writes .major.ticks[i][2] directly (never invokes edit_tick on rule ticks,
*      preventing rule-tick duplication on both drawn & nodraw graphs).
*   2. Skips empty [2] slots (numeric / valuelabel ticks) and pure-ASCII ticks
*      so numeric ticks remain untouched in Helvetica.
*   3. Reads .major.ticks directly (works identically on nodraw graphs).
*   4. Never modifies .major.ticks[i][1] (bit-exact bar centers; zero rescale).
*   5. Detects Stata multi-line quoted tick labels via gettoken & skips safely;
*      validates all slots in memory and rolls back entire axis on any failure.
*   6. Covers scalar axes + bygraph_g panel axis arrays.
* =============================================================================
program define _figset_polish_axis_labels, rclass
    args grname cnfont enfont mathit prev_cn prev_en

    local n_proc = 0
    local n_skip = 0
    local n_fail = 0
    local p_objs ""
    local s_objs ""
    local f_objs ""

    foreach axp in yaxis1 xaxis1 yaxis2 xaxis2 grpaxis supaxis varaxis {
        _figset_rewrite_axis_ticks "`grname'" "`axp'" `"`cnfont'"' `"`enfont'"' `mathit' `"`prev_cn'"' `"`prev_en'"'
        local st `"`r(status)'"'
        if "`st'" == "processed" {
            local ++n_proc
            local p_objs "`p_objs' `axp'.ticks"
        }
        else if "`st'" == "skipped" {
            local ++n_skip
            local s_objs "`s_objs' `axp'.ticks"
        }
        else {
            local ++n_fail
            local f_objs "`f_objs' `axp'.ticks"
        }
    }

    foreach byax in plotregion1.yaxis1 plotregion1.xaxis1 plotregion1.yaxis2 plotregion1.xaxis2 {
        local nby = 0
        capture local nby = 0`.`grname'.`byax'.arrnels'
        forvalues k = 1/`nby' {
            local bp "`byax'[`k']"
            _figset_rewrite_axis_ticks "`grname'" "`bp'" `"`cnfont'"' `"`enfont'"' `mathit' `"`prev_cn'"' `"`prev_en'"'
            local st `"`r(status)'"'
            if "`st'" == "processed" {
                local ++n_proc
                local p_objs "`p_objs' `bp'.ticks"
            }
            else if "`st'" == "skipped" {
                local ++n_skip
                local s_objs "`s_objs' `bp'.ticks"
            }
            else {
                local ++n_fail
                local f_objs "`f_objs' `bp'.ticks"
            }
        }
    }

    return scalar n_processed   = `n_proc'
    return scalar n_skipped     = `n_skip'
    return scalar n_failed      = `n_fail'
    return local processed_objs `"`p_objs'"'
    return local skipped_objs   `"`s_objs'"'
    return local failed_objs    `"`f_objs'"'
end

program define _figset_rewrite_axis_ticks, rclass
    args grname axp cnfont enfont mathit prev_cn prev_en

    local axcls ""
    capture local axcls "`.`grname'.`axp'.classname'"
    if "`axcls'" != "axis" {
        return local status "skipped"
        return local reason "no_axis"
        exit
    }
    local drawn ""
    capture local drawn "`.`grname'.`axp'.draw_view.istrue'"
    if "`drawn'" != "1" {
        return local status "skipped"
        return local reason "not_drawn"
        exit
    }

    local nt = 0
    capture local nt = 0`.`grname'.`axp'.major.ticks.arrnels'
    if _rc != 0 | `nt' < 1 {
        return local status "skipped"
        return local reason "no_custom_ticks"
        exit
    }

    * Pass 1: Read, guard, validate, and format ALL custom ticks in memory before touching graph
    local any_chg  = 0
    local any_elig = 0
    forvalues i = 1/`nt' {
        local chg_`i' = 0
        capture local orig_`i' `"`.`grname'.`axp'.major.ticks[`i'][2]'"'
        if _rc != 0 {
            return local status "failed"
            return local reason "read_error_tick_`i'"
            exit
        }
        if strtrim(`"`orig_`i''"') == "" continue

        * Guardrail 5: Stata multi-line tick label syntax ("line1" "line2") -> skip safely
        local _tk_in `"`orig_`i''"'
        gettoken _tk1 _tk2 : _tk_in, qed(_tkq)
        if `_tkq' & strtrim(`"`_tk2'"') != "" {
            di as text `"figset note: skipped multi-line tick label on `grname'.`axp'[`i']; original text preserved intact."'
            continue
        }

        * Guardrail 2: Skip pure ASCII / numeric custom ticks (keep Helvetica numeric ticks untouched)
        local _has_na = 0
        mata: st_local("_has_na", strofreal(_figset_has_non_ascii(st_local("orig_`i'"))))
        if `_has_na' != 1 continue

        local _val_err ""
        mata: st_local("_val_err", _figset_smcl_validate(st_local("orig_`i'")))
        if `"`_val_err'"' != "" {
            di as text `"figset note: skipped `grname'.`axp'[`i'] (`_val_err'); original text preserved intact."'
            continue
        }

        local _rep ""
        mata: st_local("_rep", _figset_format_line(st_local("orig_`i'"), st_local("cnfont"), st_local("enfont"), 0, `mathit', st_local("prev_cn"), st_local("prev_en")))
        local new_`i' `"`_rep'"'
        local any_elig = 1
        if `"`new_`i''"' != `"`orig_`i''"' {
            local chg_`i' = 1
            local any_chg = 1
        }
    }

    if `any_chg' == 0 {
        if `any_elig' == 1 {
            return local status "processed"
            return local reason "unchanged_idempotent"
        }
        else {
            return local status "skipped"
            return local reason "no_nonascii_custom_ticks"
        }
        exit
    }

    * Pass 2: Write back changed custom tick labels; roll back all modified ticks on ANY error
    local wrote_idx ""
    local wrc = 0
    forvalues i = 1/`nt' {
        if `chg_`i'' == 1 {
            if "$FIGSET_TEST_FAIL_TICK_AX" == "`axp'" & "$FIGSET_TEST_FAIL_TICK_IDX" == "`i'" {
                local wrc = 997
            }
            else {
                capture quietly gr_edit .`axp'.major.ticks[`i'][2] = `"`new_`i''"'
                local wrc = _rc
            }
            if `wrc' != 0 continue, break
            local wrote_idx "`wrote_idx' `i'"
        }
    }

    if `wrc' != 0 {
        foreach wi of local wrote_idx {
            capture quietly gr_edit .`axp'.major.ticks[`wi'][2] = `"`orig_`wi''"'
        }
        return local status "failed"
        return local reason "writeback_error_rc_`wrc'"
        exit
    }

    return local status "processed"
    return local reason "ok"
end

* =============================================================================
* Helper 5d: Compensate Stata's UTF-8 :_length over-allocation on CJK vertical
* axes (twoway/coefplot yaxis1/2, hbar/hbox grpaxis/supaxis/varaxis, and by()
* facet plotregion1.yaxis1[k]). Eliminates 12%-24% dead left whitespace while
* remaining idempotent, LiveGPH-persistent, and zero-overhead on ASCII axes.
* =============================================================================
program define _figset_fix_cjk_axis_width, rclass
    args grname
    local n_adj = 0
    local adj_axes ""

    foreach axp in yaxis1 yaxis2 grpaxis supaxis varaxis {
        _figset_fix_one_cjk_axis "`grname'" "`axp'"
        if r(adjusted) == 1 {
            local ++n_adj
            local adj_axes "`adj_axes' `axp'"
        }
    }

    foreach byax in plotregion1.yaxis1 plotregion1.yaxis2 plotregion1.grpaxis {
        local nby = 0
        capture local nby = 0`.`grname'.`byax'.arrnels'
        forvalues k = 1/`nby' {
            local bp "`byax'[`k']"
            _figset_fix_one_cjk_axis "`grname'" "`bp'"
            if r(adjusted) == 1 {
                local ++n_adj
                local adj_axes "`adj_axes' `bp'"
            }
        }
    }

    return scalar n_adjusted = `n_adj'
    return local adjusted_axes = strtrim("`adj_axes'")
end

program define _figset_fix_one_cjk_axis, rclass
    args grname axp
    return scalar adjusted = 0

    local axcls ""
    capture local axcls "`.`grname'.`axp'.classname'"
    if "`axcls'" != "axis" exit

    local drawn ""
    capture local drawn "`.`grname'.`axp'.draw_view.istrue'"
    if "`drawn'" != "1" exit

    local pos ""
    capture local pos "`.`grname'.`axp'.position.snm'"
    if !inlist("`pos'", "left", "right") exit

    local shlbl ""
    capture local shlbl "`.`grname'.`axp'.style.majorstyle.tickstyle.show_labels.istrue'"
    if "`shlbl'" != "1" exit

    * Angle factor: Stata multiplies :_length by abs(sin(angle - 90)) = abs(cos(tickangle))
    local tang = 0
    capture local tang = `.`grname'.`axp'.style.majorstyle.tickangle.val'
    if missing(`tang') local tang = 0
    local cos_a = abs(cos(`tang' * _pi / 180))
    if `cos_a' < 0.15 exit

    * Label font size in relative units matching title_gap / outer_space
    local lsz = .
    local lsz_type ""
    capture local lsz_type "`.`grname'.`axp'.style.majorstyle.tickstyle.textstyle.size.sztype.setting'"
    if "`lsz_type'" == "relative" | "`lsz_type'" == "" {
        capture local lsz = `.`grname'.`axp'.style.majorstyle.tickstyle.textstyle.size.val'
    }
    else {
        capture local lsz = `.`grname'.`axp'.style.majorstyle.tickstyle.textstyle.size.gmval'
    }
    if missing(`lsz') | `lsz' <= 0 exit

    * Collect visible major tick labels (explicit ticks + value-labeled rule ticks)
    local uselbl = 0
    capture local uselbl = 0`.`grname'.`axp'.style.majorstyle.use_labels.istrue'
    local labser ""
    if `uselbl' == 1 {
        capture local labser "`.`grname'.`axp'._value_label_series y'"
    }
    local lfmt "%8.0gc"
    capture local lfmt `"`.`grname'.`axp'.major.label_format'"'

    local max_st_em = 0
    local max_tr_em = 0
    local max_cjk   = 0
    local n_ticks   = 0
    capture local n_ticks = 0`.`grname'.`axp'.major.ticks.arrnels'

    forvalues i = 1/`n_ticks' {
        local tlbl ""
        capture local tlbl `"`.`grname'.`axp'.major.ticks[`i'][2]'"'
        if `"`tlbl'"' == "" & `uselbl' == 1 & "`labser'" != "" {
            local tx = .
            capture local tx = `.`grname'.`axp'.major.ticks[`i'][1]'
            if !missing(`tx') {
                capture local tlbl `"`.`labser'.value_label `tx' `lfmt''"'
            }
        }
        if `"`tlbl'"' == "" continue

        * Handle multi-line quoted labels ("line 1" "line 2") identically to tickset_g
        local _rem `"`tlbl'"'
        gettoken _chk1 _chk2 : _rem, qed(_isq)
        if `_isq' & `"`_chk2'"' != "" {
            local _lines `"`_rem'"'
        }
        else {
            local _lines `"`"`tlbl'"'"'
        }
        while `"`_lines'"' != "" {
            gettoken _ln _lines : _lines
            if `"`_ln'"' == "" continue
            local _lnx : subinstr local _ln "'" ".", all
            local _st_em = 0
            capture local _st_em : _length `"`_lnx'"'
            if missing(`_st_em') local _st_em = 0

            local _cjk_n = 0
            local _cjk_nsym = 0
            local _cjk_asc ""
            mata: _figset_cjk_em_metrics(st_local("_ln"))
            if `_cjk_n' > `max_cjk' local max_cjk = `_cjk_n'

            if `_cjk_n' > 0 {
                local _asc_em = 0
                if `"`_cjk_asc'"' != "" {
                    local _ascx : subinstr local _cjk_asc "'" ".", all
                    capture local _asc_em : _length `"`_ascx'"'
                    if missing(`_asc_em') local _asc_em = 0
                }
                local _tr_em = `_asc_em' + 1.04 * `_cjk_n' + 0.65 * `_cjk_nsym'
            }
            else {
                local _tr_em = `_st_em'
            }
            if `_st_em' > `max_st_em' local max_st_em = `_st_em'
            if `_tr_em' > `max_tr_em' local max_tr_em = `_tr_em'
        }
    }

    * Also check value-labeled rule ticks when custom ticks array is empty
    if `n_ticks' == 0 & `uselbl' == 1 & "`labser'" != "" {
        local u_rule = 0
        capture local u_rule = 0`.`grname'.`axp'.major.use_rule.istrue'
        if `u_rule' == 1 {
            local rmin = .
            local rmax = .
            local rdel = .
            capture local rmin = `.`grname'.`axp'.major.min'
            capture local rmax = `.`grname'.`axp'.major.max'
            capture local rdel = `.`grname'.`axp'.major.delta'
            if !missing(`rmin') & !missing(`rmax') & !missing(`rdel') & `rdel' > 0 & ((`rmax' - `rmin') / `rdel' <= 50) {
                forvalues rx = `rmin'(`rdel')`rmax' {
                    local tlbl ""
                    capture local tlbl `"`.`labser'.value_label `rx' `lfmt''"'
                    if `"`tlbl'"' == "" continue
                    local _lnx : subinstr local tlbl "'" ".", all
                    local _st_em = 0
                    capture local _st_em : _length `"`_lnx'"'
                    if missing(`_st_em') local _st_em = 0
                    local _cjk_n = 0
                    local _cjk_nsym = 0
                    local _cjk_asc ""
                    mata: _figset_cjk_em_metrics(st_local("tlbl"))
                    if `_cjk_n' > `max_cjk' local max_cjk = `_cjk_n'
                    if `_cjk_n' > 0 {
                        local _asc_em = 0
                        if `"`_cjk_asc'"' != "" {
                            local _ascx : subinstr local _cjk_asc "'" ".", all
                            capture local _asc_em : _length `"`_ascx'"'
                            if missing(`_asc_em') local _asc_em = 0
                        }
                        local _tr_em = `_asc_em' + 1.04 * `_cjk_n' + 0.65 * `_cjk_nsym'
                    }
                    else {
                        local _tr_em = `_st_em'
                    }
                    if `_st_em' > `max_st_em' local max_st_em = `_st_em'
                    if `_tr_em' > `max_tr_em' local max_tr_em = `_tr_em'
                }
            }
        }
    }

    if `max_cjk' < 2 | `max_st_em' <= `max_tr_em' exit
    local excess_val = (`max_st_em' - `max_tr_em') * `lsz' * `cos_a'
    if `excess_val' < 2.0 exit

    * Match axis.class L339: title_gap contributes iff title.draw_view | title.fill_if_undrawn
    local t_dv = 0
    local t_fu = 0
    capture local t_dv = 0`.`grname'.`axp'.title.draw_view.istrue'
    capture local t_fu = 0`.`grname'.`axp'.title.fill_if_undrawn.istrue'

    if `t_dv' == 1 | `t_fu' == 1 {
        local cur_gap = 0
        capture local cur_gap = `.`grname'.`axp'.style.title_gap.val'
        if missing(`cur_gap') exit
        * Idempotency guard: skip if already compensated on an earlier polish pass
        if `cur_gap' < -0.01 exit
        * Preserve extra 1.5 gm breathing margin whenever an explicit non-empty ytitle is drawn
        local _has_yt = 0
        local _ytn = 0
        capture local _ytn = 0`.`grname'.`axp'.title.text.arrnels'
        forvalues _yi = 1/`_ytn' {
            local _ytl ""
            capture local _ytl `"`.`grname'.`axp'.title.text[`_yi']'"'
            if strtrim(`"`_ytl'"') != "" local _has_yt = 1
        }
        if `_has_yt' == 1 {
            local excess_val = `excess_val' - 1.5
            if `excess_val' < 2.0 exit
        }
        local new_gap = round(`cur_gap' - `excess_val', 0.01)
        capture gr_edit .`axp'.style.editstyle title_gap(`new_gap') editcopy
        if _rc == 0 return scalar adjusted = 1
    }
    else {
        local cur_osp = 0
        capture local cur_osp = `.`grname'.`axp'.style.outer_space.val'
        if missing(`cur_osp') exit
        if `cur_osp' < -0.01 exit
        local new_osp = round(`cur_osp' - `excess_val', 0.01)
        capture gr_edit .`axp'.style.editstyle outer_space(`new_osp') editcopy
        if _rc == 0 return scalar adjusted = 1
    }
end

* =============================================================================
* Mata Helpers: SMCL Validator, Format-Preserving Mixed Splitter, Cache & File Checks
* =============================================================================
mata:

string scalar _figset_uid()
{
    real scalar r1, r2
    r1 = floor(runiform(1, 1) * 900000 + 100000)
    r2 = floor(runiform(1, 1) * 900000 + 100000)
    return(strofreal(r1, "%6.0f") + strofreal(r2, "%6.0f"))
}

string scalar _figset_norm_path(string scalar p, string scalar osname)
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

real scalar _figset_same_path(string scalar p1, string scalar p2, string scalar osname)
{
    return(_figset_norm_path(p1, osname) == _figset_norm_path(p2, osname))
}

real scalar _figset_path_in_adopath(string scalar target, string scalar adopath_str, string scalar osname)
{
    string scalar tnorm, entry
    string rowvector parts
    real scalar i
    tnorm = _figset_norm_path(target, osname)
    parts = tokens(adopath_str, ";")
    for (i = 1; i <= cols(parts); i++) {
        entry = strtrim(parts[i])
        if (entry == "" | entry == ";") continue
        if (_figset_norm_path(entry, osname) == tnorm) return(1)
    }
    return(0)
}

void _figset_split_path(string scalar fullp)
{
    real scalar i, lastslash
    string scalar pdir, bname
    lastslash = 0
    for (i = 1; i <= strlen(fullp); i++) {
        if (substr(fullp, i, 1) == "/") lastslash = i
    }
    if (lastslash > 0) {
        pdir  = substr(fullp, 1, lastslash - 1)
        bname = substr(fullp, lastslash + 1, .)
    }
    else {
        pdir  = ""
        bname = fullp
    }
    st_local("pdir", pdir)
    st_local("bname", bname)
}

real scalar _figset_verify_scheme_file(string scalar fpath, string scalar hdr, string scalar footer)
{
    real scalar fh, nbytes, nlines
    string scalar line, first_line, last_nonempty
    if (!fileexists(fpath)) return(0)
    fh = _fopen(fpath, "r")
    if (fh < 0) return(0)
    first_line = ""
    last_nonempty = ""
    nbytes = 0
    nlines = 0
    while ((line = fget(fh)) != J(0, 0, "")) {
        nlines = nlines + 1
        nbytes = nbytes + strlen(line)
        line = subinstr(line, char(13), "", .)
        if (nlines == 1) first_line = line
        if (strtrim(line) != "") last_nonempty = line
    }
    fclose(fh)
    if (nbytes < 200) return(0)
    if (first_line != hdr) return(0)
    if (last_nonempty != footer) return(0)
    return(1)
}

real scalar _figset_is_acadfig_scheme(string scalar fpath)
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
    return(strpos(line, "* ACADFIG_SCHEME_HEADER ") == 1)
}

real scalar _figset_check_export_file(string scalar fpath, string scalar fmt)
{
    real scalar fh
    string scalar head, png_sig
    if (!fileexists(fpath)) return(0)
    fh = _fopen(fpath, "r")
    if (fh < 0) return(0)
    head = fread(fh, 256)
    fclose(fh)
    if (head == J(0, 0, "")) return(0)
    if (strlen(head) < 8) return(0)
    if (fmt == "png") {
        png_sig = char(137) + "PNG" + char(13) + char(10) + char(26) + char(10)
        return(substr(head, 1, 8) == png_sig)
    }
    if (fmt == "pdf") {
        return(substr(head, 1, 5) == "%PDF-")
    }
    if (fmt == "eps") {
        return(substr(head, 1, 4) == "%!PS")
    }
    if (fmt == "svg") {
        return(strpos(strlower(head), "<svg") > 0 | strpos(strlower(head), "<?xml") > 0)
    }
    if (fmt == "gph") {
        return(strlen(head) >= 32 & substr(head, 1, 12) == "StataFileTM:")
    }
    return(1)
}

void _figset_parse_win_log(string scalar logpath)
{
    real scalar fh, pos
    string scalar line, trimmed, rest, key, val
    string scalar wff, wsans, wserif
    wff = ""; wsans = ""; wserif = ""
    if (!fileexists(logpath)) return
    fh = _fopen(logpath, "r")
    if (fh < 0) return
    while ((line = fget(fh)) != J(0, 0, "")) {
        line = subinstr(line, char(13), "", .)
        trimmed = strtrim(line)
        if (strpos(trimmed, "fontface ") == 1 | strpos(trimmed, "fontfacesans ") == 1 | strpos(trimmed, "fontfaceserif ") == 1) {
            pos = strpos(trimmed, " ")
            key = substr(trimmed, 1, pos - 1)
            rest = strltrim(substr(trimmed, pos + 1, .))
            pos = strpos(rest, "font name")
            if (pos > 1) {
                val = strtrim(substr(rest, 1, pos - 1))
                if (key == "fontface")      wff    = val
                if (key == "fontfacesans")  wsans  = val
                if (key == "fontfaceserif") wserif = val
            }
        }
    }
    fclose(fh)
    st_local("_wff", wff)
    st_local("_wsans", wsans)
    st_local("_wserif", wserif)
}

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

void _figset_cjk_em_metrics(string scalar raw)
{
    string scalar clean, asc, ch
    real scalar n, i, blen, b1, b2, b3, ncjk, nsym

    clean = _figset_strip_smcl(raw)
    asc = ""
    ncjk = 0
    nsym = 0
    n = ustrlen(clean)
    for (i = 1; i <= n; i++) {
        ch = usubstr(clean, i, 1)
        blen = strlen(ch)
        if (blen == 1) {
            asc = asc + ch
        }
        else if (blen >= 4) {
            ncjk++
        }
        else if (blen == 3) {
            b1 = ascii(substr(ch, 1, 1))
            b2 = ascii(substr(ch, 2, 1))
            b3 = ascii(substr(ch, 3, 1))
            if (b1 >= 227 | (b1 == 226 & b2 >= 186) | (b1 == 226 & b2 == 128 & b3 == 148)) {
                ncjk++
            }
            else {
                nsym++
            }
        }
        else {
            nsym++
        }
    }
    st_local("_cjk_n", strofreal(ncjk))
    st_local("_cjk_nsym", strofreal(nsym))
    st_local("_cjk_asc", asc)
}

real scalar _figset_legend_grid_width(real rowvector gms, real scalar C, real scalar ksize, real scalar kgap, real scalar cgap)
{
    real scalar n, i, col_idx, w
    real rowvector colw
    n = cols(gms)
    if (C < 1) C = 1
    if (C > n) C = n
    colw = J(1, C, 0)
    for (i = 1; i <= n; i++) {
        col_idx = mod(i - 1, C) + 1
        w = ksize + kgap + gms[i]
        if (w > colw[col_idx]) colw[col_idx] = w
    }
    return(sum(colw) + (C - 1) * cgap)
}

void _figset_choose_legend_cols(real scalar nkeys, string scalar gm_str, real scalar avail_gm, real scalar ksize, real scalar kgap, real scalar cgap)
{
    real rowvector gms, cands
    real scalar i, C, gw, chosen_c, chosen_r, k_use, cg_use

    gms = strtoreal(tokens(gm_str))
    if (cols(gms) != nkeys) {
        st_local("_auto_cols", "2")
        st_local("_auto_rows", "0")
        return
    }
    if (nkeys <= 1) {
        st_local("_auto_cols", "1")
        st_local("_auto_rows", "0")
        return
    }

    // Balanced candidate order per item count (prefer clean symmetric rows that fit target avail_gm)
    if (nkeys == 2)      cands = (2, 1)
    else if (nkeys == 3) cands = (3, 2, 1)
    else if (nkeys == 4) cands = (2, 1)
    else if (nkeys == 5) cands = (5, 3, 2, 1)
    else if (nkeys == 6) cands = (3, 2, 1)
    else if (nkeys <= 8) cands = (4, 3, 2, 1)
    else if (nkeys == 9) cands = (3, 2, 1)
    else                 cands = (4, 3, 2, 1)

    chosen_c = 1
    for (i = 1; i <= cols(cands); i++) {
        C = cands[i]
        k_use  = (C >= 4 ? ksize * 0.88 : ksize)
        cg_use = (C >= 4 ? cgap * 0.82  : cgap)
        gw = _figset_legend_grid_width(gms, C, k_use, kgap, cg_use)
        if (gw <= avail_gm) {
            chosen_c = C
            break
        }
    }
    chosen_r = (chosen_c == nkeys & nkeys <= 3 ? 1 : 0)
    st_local("_auto_cols", strofreal(chosen_c))
    st_local("_auto_rows", strofreal(chosen_r))
}

real scalar _figset_is_allowed_tag(string scalar tag)
{
    string scalar t, ff
    t = strtrim(tag)
    if (t == "bf" | t == "it" | t == "ul" | t == "rm" | t == "sf") return(1)
    if (t == "sup" | t == "superscript" | t == "sub" | t == "subscript") return(1)
    if (t == "stSans" | t == "stSerif" | t == "stMono" | t == "stSymbol") return(1)
    if (strpos(t, "fontface ") == 1) {
        ff = strtrim(substr(t, 10, .))
        if (strlen(ff) > 0) return(1)
    }
    return(0)
}

string scalar _figset_smcl_validate(string scalar s)
{
    real scalar n, i, depth, cp, colp, openp, closep
    string scalar ch, rest, tag

    if (strpos(s, char(96) + char(34)) > 0 | strpos(s, char(34) + char(39)) > 0) {
        return("embedded_compound_quotes")
    }
    n = strlen(s)
    depth = 0
    i = 1
    while (i <= n) {
        ch = substr(s, i, 1)
        if (ch == "{") {
            rest = substr(s, i + 1, .)
            if (substr(rest, 1, 1) == "&") {
                cp = strpos(rest, "}")
                openp = strpos(rest, "{")
                if (cp > 2 & (openp == 0 | openp > cp)) {
                    i = i + 1 + cp
                    continue
                }
                return("unsupported_smcl_directive")
            }
            colp   = strpos(rest, ":")
            openp  = strpos(rest, "{")
            closep = strpos(rest, "}")
            if (colp <= 1 | (closep > 0 & closep < colp) | (openp > 0 & openp < colp)) {
                return("unsupported_smcl_directive")
            }
            tag = substr(rest, 1, colp - 1)
            if (!_figset_is_allowed_tag(tag)) {
                return("unsupported_smcl_directive")
            }
            depth = depth + 1
            i = i + 1 + colp
            continue
        }
        else if (ch == "}") {
            depth = depth - 1
            if (depth < 0) return("unbalanced_braces")
            i = i + 1
        }
        else {
            i = i + 1
        }
    }
    if (depth != 0) return("unbalanced_braces")
    return("")
}

string scalar _figset_unquote_ff(string scalar ff)
{
    string scalar s
    s = strtrim(ff)
    if (strlen(s) >= 2 & substr(s, 1, 1) == char(34) & substr(s, strlen(s), 1) == char(34)) {
        s = substr(s, 2, strlen(s) - 2)
    }
    return(s)
}

real scalar _figset_find_matching_brace(string scalar s, real scalar open_idx)
{
    real scalar n, i, depth
    string scalar ch
    n = strlen(s)
    depth = 1
    i = open_idx + 1
    while (i <= n & depth > 0) {
        ch = substr(s, i, 1)
        if (ch == "{") depth = depth + 1
        else if (ch == "}") depth = depth - 1
        i = i + 1
    }
    return(i - 1)
}

string scalar _figset_unwrap_own(string scalar s, string scalar cnfont, string scalar enfont, real scalar is_bold, string scalar prev_cn, string scalar prev_en)
{
    real scalar n, i, endp, colp, is_own_ff, inner_end
    string scalar out, ch, inner, tag, body, ff, b_tag, b_body

    out = ""
    n = strlen(s)
    i = 1
    while (i <= n) {
        ch = substr(s, i, 1)
        if (ch == "{") {
            endp = _figset_find_matching_brace(s, i)
            inner = substr(s, i + 1, endp - i - 1)
            if (substr(inner, 1, 1) == "&") {
                out = out + substr(s, i, endp - i + 1)
                i = endp + 1
                continue
            }
            colp = strpos(inner, ":")
            tag  = strtrim(substr(inner, 1, colp - 1))
            body = substr(inner, colp + 1, .)
            if (strpos(tag, "fontface ") == 1) {
                ff = _figset_unquote_ff(substr(tag, 10, .))
                is_own_ff = (ff == cnfont | ff == enfont | (prev_cn != "" & ff == prev_cn) | (prev_en != "" & ff == prev_en))
                if (is_own_ff) {
                    // If is_bold == 1 and entire body is a single {bf:...} wrapper, unwrap that default bold wrapper
                    if (is_bold == 1 & substr(body, 1, 4) == "{bf:") {
                        inner_end = _figset_find_matching_brace(body, 1)
                        if (inner_end == strlen(body)) {
                            body = substr(body, 5, strlen(body) - 5)
                        }
                    }
                    out = out + _figset_unwrap_own(body, cnfont, enfont, is_bold, prev_cn, prev_en)
                }
                else {
                    // Author custom fontface: preserve verbatim
                    out = out + substr(s, i, endp - i + 1)
                }
            }
            else if (tag == "bf" & is_bold == 1) {
                out = out + _figset_unwrap_own(body, cnfont, enfont, is_bold, prev_cn, prev_en)
            }
            else {
                // Preserve author tags ({bf:} when !is_bold, {it:}, {ul:}, {sup:}, {sub:}, {stMono:}, etc.)
                out = out + "{" + tag + ":" + _figset_unwrap_own(body, cnfont, enfont, 0, prev_cn, prev_en) + "}"
            }
            i = endp + 1
            continue
        }
        out = out + ch
        i = i + 1
    }
    return(out)
}

real scalar _figset_is_en_char(string scalar ch)
{
    real scalar blen, b1, b2, b3, cp
    blen = strlen(ch)
    if (blen == 1) return(1)
    if (blen == 2) {
        b1 = ascii(substr(ch, 1, 1))
        if (b1 >= 194 & b1 <= 207) return(1)
        return(0)
    }
    if (blen == 3) {
        b1 = ascii(substr(ch, 1, 1))
        b2 = ascii(substr(ch, 2, 1))
        b3 = ascii(substr(ch, 3, 1))
        cp = (b1 - 224)*4096 + (b2 - 128)*64 + (b3 - 128)
        if (cp == 8211 | (cp >= 8592 & cp <= 9215)) return(1)
        return(0)
    }
    return(0)
}

real scalar _figset_has_non_en(string scalar s)
{
    string scalar clean, ch
    real scalar i, n
    clean = _figset_strip_smcl(s)
    n = ustrlen(clean)
    for (i = 1; i <= n; i++) {
        ch = usubstr(clean, i, 1)
        if (!_figset_is_en_char(ch)) return(1)
    }
    return(0)
}

real scalar _figset_has_non_ascii(string scalar raw)
{
    string scalar clean
    real scalar n, i
    clean = _figset_strip_smcl(raw)
    n = strlen(clean)
    for (i = 1; i <= n; i++) {
        if (ascii(substr(clean, i, 1)) > 127) return(1)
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
                is_pan = (is_bold >= 1 & prevc == "(" & nextc == ")" & (ch == "a" | ch == "b" | ch == "c" | ch == "d" | ch == "e" | ch == "f" | ch == "g" | ch == "h" | ch == "A" | ch == "B" | ch == "C" | ch == "D" | ch == "E" | ch == "F" | ch == "G" | ch == "H"))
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

string scalar _figset_wrap_run_ex(string scalar cur, real scalar cur_en, string scalar cnf_q, string scalar enf_q, real scalar is_bold, real scalar mathit, real scalar in_it, real scalar in_ul)
{
    string scalar inner, ch
    real scalar j, m, depth, start, closep

    if (cur_en == 1) {
        if (mathit & !in_it) {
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
        if (in_it)        inner = "{it:" + inner + "}"
        if (in_ul)        inner = "{ul:" + inner + "}"
        if (is_bold == 1) inner = "{bf:" + inner + "}"
        return("{fontface " + enf_q + ":" + inner + "}")
    }
    inner = cur
    if (in_it)        inner = "{it:" + inner + "}"
    if (in_ul)        inner = "{ul:" + inner + "}"
    if (is_bold == 1) inner = "{bf:" + inner + "}"
    return("{fontface " + cnf_q + ":" + inner + "}")
}

string scalar _figset_split_ctx(string scalar clean, string scalar cnf_q, string scalar enf_q, real scalar is_bold, real scalar mathit, real scalar in_it, real scalar in_ul)
{
    string scalar out, cur, ch, tok, inner, tag, body, subfmt
    real scalar i, n, cur_en, ch_en, depth, endp, colp, has_cjk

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
            inner = usubstr(tok, 2, ustrlen(tok) - 2)
            if (substr(inner, 1, 1) == "&") {
                ch_en = 1
                if (cur_en == -1) {
                    cur_en = ch_en
                    cur = tok
                }
                else if (ch_en == cur_en) {
                    cur = cur + tok
                }
                else {
                    out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                    cur_en = ch_en
                    cur = tok
                }
                i = endp
                continue
            }
            colp = strpos(inner, ":")
            tag  = strtrim(substr(inner, 1, colp - 1))
            body = substr(inner, colp + 1, .)

            // Custom fontface or explicit Stata logical font -> flush and keep verbatim
            if (strpos(tag, "fontface ") == 1 | tag == "stSans" | tag == "stSerif" | tag == "stMono" | tag == "stSymbol" | tag == "rm" | tag == "sf") {
                if (cur != "") {
                    out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                    cur = ""
                    cur_en = -1
                }
                out = out + tok
                i = endp
                continue
            }

            has_cjk = _figset_has_non_en(body)

            // Sup/Sub: if pure EN, stay inside EN run; if contains CJK, format inner recursively
            if (tag == "sup" | tag == "superscript" | tag == "sub" | tag == "subscript") {
                if (!has_cjk) {
                    ch_en = 1
                    if (cur_en == -1) {
                        cur_en = ch_en
                        cur = tok
                    }
                    else if (ch_en == cur_en) {
                        cur = cur + tok
                    }
                    else {
                        out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                        cur_en = ch_en
                        cur = tok
                    }
                }
                else {
                    if (cur != "") {
                        out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                        cur = ""
                        cur_en = -1
                    }
                    subfmt = _figset_split_ctx(body, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                    out = out + "{" + tag + ":" + subfmt + "}"
                }
                i = endp
                continue
            }

            // Author manual {bf:}, {it:}, {ul:}
            if (tag == "bf" | tag == "it" | tag == "ul") {
                if (!has_cjk & ((tag == "it" & !in_it) | (tag == "bf" & is_bold != 1) | (tag == "ul" & !in_ul))) {
                    // Pure EN author emphasis: keep directly inside EN run (preserving exact tag)
                    ch_en = 1
                    if (cur_en == -1) {
                        cur_en = ch_en
                        cur = tok
                    }
                    else if (ch_en == cur_en) {
                        cur = cur + tok
                    }
                    else {
                        out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                        cur_en = ch_en
                        cur = tok
                    }
                }
                else {
                    // Contains CJK (or nested emphasis): flush open run and propagate style flags inside
                    if (cur != "") {
                        out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                        cur = ""
                        cur_en = -1
                    }
                    out = out + _figset_split_ctx(body, cnf_q, enf_q, (tag == "bf" ? 1 : is_bold), mathit, (in_it | tag == "it"), (in_ul | tag == "ul"))
                }
                i = endp
                continue
            }

            // Fallback: keep verbatim
            if (cur != "") {
                out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
                cur = ""
                cur_en = -1
            }
            out = out + tok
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
            out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
            cur_en = ch_en
            cur = ch
        }
        i = i + 1
    }
    if (cur != "") {
        out = out + _figset_wrap_run_ex(cur, cur_en, cnf_q, enf_q, is_bold, mathit, in_it, in_ul)
    }
    return(out)
}

string scalar _figset_format_line(string scalar raw, string scalar cnfont, string scalar enfont, real scalar is_bold, real scalar mathit, string scalar prev_cn, string scalar prev_en)
{
    string scalar clean, cnf_q, enf_q
    if (strtrim(raw) == "") return(raw)
    clean = _figset_unwrap_own(raw, cnfont, enfont, (is_bold == 1), prev_cn, prev_en)
    if (strtrim(clean) == "") return(raw)
    cnf_q = (strpos(cnfont, " ") > 0 ? `"""' + cnfont + `"""' : cnfont)
    enf_q = (strpos(enfont, " ") > 0 ? `"""' + enfont + `"""' : enfont)
    return(_figset_split_ctx(clean, cnf_q, enf_q, is_bold, mathit, 0, 0))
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

// =============================================================================
// Unified Canonical Palette Registry & Vectorized Color Derivation (AP-14 & AP-15)
// Single source of truth for all 8 palettes, scheme synthesis, and `figset colors`.
// =============================================================================
string scalar _figset_rgb_str(real rowvector rgb)
{
    return(strofreal(round(rgb[1])) + " " + strofreal(round(rgb[2])) + " " + strofreal(round(rgb[3])))
}

real rowvector _figset_m_mix_rgb(real rowvector rgb, real scalar target, real scalar frac)
{
    return(round(rgb :* (1.0 - frac) :+ target * frac))
}

real rowvector _figset_m_hsl2rgb(real scalar h, real scalar s_new, real scalar l_new)
{
    real scalar q, p, t, k, v
    real rowvector nr, shifts
    if (s_new <= 1e-9) {
        return(round(J(1, 3, l_new * 255.0)))
    }
    q = (l_new < 0.5 ? l_new * (1.0 + s_new) : l_new + s_new - l_new * s_new)
    p = 2.0 * l_new - q
    shifts = (1.0/3.0, 0.0, -1.0/3.0)
    nr = J(1, 3, 0)
    for (k = 1; k <= 3; k++) {
        t = h + shifts[k]
        if (t < 0) t = t + 1.0
        if (t > 1) t = t - 1.0
        if (t < 1.0/6.0)      v = p + (q - p) * 6.0 * t
        else if (t < 0.5)     v = q
        else if (t < 2.0/3.0) v = p + (q - p) * (2.0/3.0 - t) * 6.0
        else                  v = p
        nr[k] = round(v * 255.0)
    }
    return(nr)
}

real scalar _figset_fmin(real scalar a, real scalar b)
{
    return(a < b ? a : b)
}

real scalar _figset_fmax(real scalar a, real scalar b)
{
    return(a > b ? a : b)
}

real rowvector _figset_m_hsl_rgb(real rowvector rgb, string scalar palname, string scalar mode)
{
    real scalar R, G, B, r, g, b, cmax, cmin, chroma, vmax, vmin, d, l, h, s, l_new, s_new
    R = rgb[1]
    G = rgb[2]
    B = rgb[3]
    r = R / 255.0
    g = G / 255.0
    b = B / 255.0
    cmax = max(rgb)
    cmin = min(rgb)
    chroma = cmax - cmin
    vmax = cmax / 255.0
    vmin = cmin / 255.0
    d = vmax - vmin
    l = (vmax + vmin) / 2.0

    if (d <= 1e-9) {
        h = 0
        s = 0
    }
    else {
        s = (l <= 0.5 ? d / (vmax + vmin) : d / (2.0 - vmax - vmin))
        if (cmax == R)      h = (g - b) / d + (g < b ? 6.0 : 0.0)
        else if (cmax == G) h = (b - r) / d + 2.0
        else                h = (r - g) / d + 4.0
        h = h / 6.0
    }

    if (palname == "mono") {
        if (mode == "area") {
            l_new = 0.42 + 0.42 * l
            s_new = _figset_fmin(0.11, s)
        }
        else if (mode == "hist") {
            l_new = 0.56
            s_new = _figset_fmin(0.12, s)
        }
        else if (mode == "bar") {
            l_new = _figset_fmin(0.84, _figset_fmax(0.34, 0.26 + 0.96 * l))
            s_new = _figset_fmin(0.11, s * 0.80)
        }
        else {
            l_new = _figset_fmin(0.78, _figset_fmax(0.53, 0.46 + 0.60 * l))
            s_new = _figset_fmin(0.11, s * 0.80)
        }
    }
    else if (palname == "burgundy") {
        if (chroma <= 32) {
            if (mode == "area") {
                l_new = _figset_fmin(0.79, _figset_fmax(0.58, 0.48 + 0.56 * l))
                s_new = _figset_fmin(0.14, s * 0.85)
            }
            else if (mode == "hist") {
                l_new = 0.62
                s_new = _figset_fmin(0.16, _figset_fmax(s, 0.10))
            }
            else if (mode == "bar") {
                l_new = _figset_fmin(0.79, _figset_fmax(0.58, 0.48 + 0.52 * l))
                s_new = _figset_fmin(0.14, s * 0.85)
            }
            else {
                l_new = _figset_fmin(0.80, _figset_fmax(0.61, 0.52 + 0.48 * l))
                s_new = _figset_fmin(0.14, s * 0.85)
            }
        }
        else {
            if (mode == "area") {
                l_new = _figset_fmin(0.76, _figset_fmax(0.46, 0.30 + 0.76 * l))
                s_new = _figset_fmin(0.48, _figset_fmax(s * 1.04, 0.30))
            }
            else if (mode == "hist") {
                l_new = 0.61
                s_new = _figset_fmin(0.40, _figset_fmax(s * 1.08, 0.30))
            }
            else if (mode == "bar") {
                l_new = _figset_fmin(0.77, _figset_fmax(0.42, 0.18 + 0.98 * l))
                s_new = _figset_fmin(0.48, _figset_fmax(s * 1.05, 0.30))
            }
            else {
                l_new = _figset_fmin(0.79, _figset_fmax(0.48, 0.25 + 0.90 * l))
                s_new = _figset_fmin(0.48, _figset_fmax(s * 1.05, 0.30))
            }
        }
    }
    else if (chroma <= 32) {
        if (mode == "area") {
            l_new = _figset_fmin(0.74, _figset_fmax(0.46, 0.36 + 0.65 * l))
            s_new = _figset_fmin(0.16, s * 0.70)
        }
        else if (mode == "hist") {
            l_new = 0.54
            s_new = _figset_fmin(0.18, s * 0.75)
        }
        else if (mode == "bar") {
            l_new = _figset_fmin(0.76, _figset_fmax(0.36, 0.26 + 0.85 * l))
            s_new = _figset_fmin(0.16, s * 0.70)
        }
        else {
            l_new = _figset_fmin(0.76, _figset_fmax(0.52, 0.42 + 0.62 * l))
            s_new = _figset_fmin(0.16, s * 0.70)
        }
    }
    else if (palname == "cblind") {
        if (mode == "area") {
            l_new = _figset_fmin(0.66, _figset_fmax(0.46, 0.42 + 0.45 * l))
            s_new = _figset_fmin(0.82, _figset_fmax(s * 1.05, 0.58))
        }
        else if (mode == "hist") {
            l_new = 0.52
            s_new = _figset_fmin(0.76, _figset_fmax(s, 0.58))
        }
        else if (mode == "bar") {
            l_new = _figset_fmin(0.74, _figset_fmax(0.42, 0.30 + 0.80 * l))
            s_new = _figset_fmin(0.76, _figset_fmax(s * 1.02, 0.54))
        }
        else {
            l_new = _figset_fmin(0.75, _figset_fmax(0.52, 0.42 + 0.62 * l))
            s_new = _figset_fmin(0.76, _figset_fmax(s * 1.02, 0.54))
        }
    }
    else if (palname == "arctic") {
        if (mode == "area") {
            l_new = _figset_fmin(0.68, _figset_fmax(0.46, 0.38 + 0.56 * l))
            s_new = _figset_fmin(0.50, _figset_fmax(s * 0.85, 0.32))
        }
        else if (mode == "hist") {
            l_new = 0.56
            s_new = _figset_fmin(0.48, _figset_fmax(s * 0.85, 0.34))
        }
        else if (mode == "bar") {
            l_new = _figset_fmin(0.72, _figset_fmax(0.44, 0.34 + 0.70 * l))
            s_new = _figset_fmin(0.50, _figset_fmax(s * 0.85, 0.30))
        }
        else {
            l_new = _figset_fmin(0.74, _figset_fmax(0.52, 0.42 + 0.56 * l))
            s_new = _figset_fmin(0.50, _figset_fmax(s * 0.85, 0.30))
        }
    }
    else if (palname == "sienna" | palname == "scarlet") {
        if (mode == "area") {
            l_new = _figset_fmin(0.66, _figset_fmax(0.46, 0.40 + 0.48 * l))
            s_new = _figset_fmin(0.54, _figset_fmax(s * 0.86, 0.34))
        }
        else if (mode == "hist") {
            l_new = 0.50
            s_new = _figset_fmin(0.52, _figset_fmax(s * 0.86, 0.36))
        }
        else if (mode == "bar") {
            l_new = _figset_fmin(0.68, _figset_fmax(0.44, 0.38 + 0.54 * l))
            s_new = _figset_fmin(0.52, _figset_fmax(s * 0.84, 0.32))
        }
        else {
            l_new = _figset_fmin(0.72, _figset_fmax(0.52, 0.44 + 0.48 * l))
            s_new = _figset_fmin(0.52, _figset_fmax(s * 0.84, 0.32))
        }
    }
    else {
        if (mode == "area") {
            l_new = _figset_fmin(0.66, _figset_fmax(0.46, 0.40 + 0.48 * l))
            s_new = _figset_fmin(0.46, _figset_fmax(s * 0.84, 0.28))
        }
        else if (mode == "hist") {
            l_new = 0.52
            s_new = _figset_fmin(0.46, _figset_fmax(s * 0.84, 0.30))
        }
        else if (mode == "bar") {
            l_new = _figset_fmin(0.70, _figset_fmax(0.46, 0.38 + 0.54 * l))
            s_new = _figset_fmin(0.44, _figset_fmax(s * 0.82, 0.28))
        }
        else {
            l_new = _figset_fmin(0.73, _figset_fmax(0.52, 0.44 + 0.50 * l))
            s_new = _figset_fmin(0.44, _figset_fmax(s * 0.82, 0.28))
        }
    }
    l_new = _figset_fmax(0.12, _figset_fmin(0.92, l_new))
    s_new = _figset_fmax(0.00, _figset_fmin(0.95, s_new))
    return(_figset_m_hsl2rgb(h, s_new, l_new))
}

real rowvector _figset_m_ladder_rgb(real rowvector c1, string scalar palname, real scalar step)
{
    real scalar R, G, B, r, g, b, cmax, cmin, chroma, vmax, vmin, d, l, h, s, mod9, l_step, s_step, base_s, mult
    real rowvector l_gamut
    R = c1[1]
    G = c1[2]
    B = c1[3]
    r = R / 255.0
    g = G / 255.0
    b = B / 255.0
    cmax = max(c1)
    cmin = min(c1)
    chroma = cmax - cmin
    vmax = cmax / 255.0
    vmin = cmin / 255.0
    d = vmax - vmin
    l = (vmax + vmin) / 2.0

    if (d <= 1e-9) {
        h = 0
        s = 0
    }
    else {
        s = (l <= 0.5 ? d / (vmax + vmin) : d / (2.0 - vmax - vmin))
        if (cmax == R)      h = (g - b) / d + (g < b ? 6.0 : 0.0)
        else if (cmax == G) h = (b - r) / d + 2.0
        else                h = (r - g) / d + 4.0
        h = h / 6.0
    }

    if (palname == "mono" | chroma <= 26) {
        // Wide-gamut 9-step progression: series 1-4 span obsidian/silver/pearl/slate
        // (3-bar minGap ~55, min dL* ~20; 4-bar minGap ~40, min dL* ~15.6)
        l_gamut = (0.20, 0.56, 0.80, 0.38, 0.68, 0.29, 0.86, 0.47, 0.74)
        mod9    = mod(step - 1, 9) + 1
        l_step  = l_gamut[mod9]
        s_step  = _figset_fmin(0.08, s)
    }
    else {
        base_s = _figset_fmin(0.54, _figset_fmax(s * 0.86, 0.42))
        l_step = 0.46 + (step - 1) * 0.095
        mult = 1.0 - (step - 1) * 0.065
        s_step = _figset_fmin(0.54, base_s * mult)
    }
    return(_figset_m_hsl2rgb(h, s_step, l_step))
}

string rowvector _figset_m_contrast_mark(real rowvector c_rgb, string scalar pal, real scalar idx)
{
    real scalar dark_even, is_dark
    real rowvector rgb_f, rgb_r

    // Hue-faithful high-contrast primary pairs modeled on the burgundy/sienna gold standard:
    //   Dark group  : rich palette-true fill (L* ~ 40-50, %80-84) + crisp dark rim (%96)
    //   Light group : airy luminous tint (L* ~ 89-91, %58-64) + soft mid-light rim (%88-90)
    //   so small markers achieve >= 30 area-weighted visual luminance contrast (fill + rim).
    if (pal == "classic"  & idx == 1) return(("144 196 220%64", "52 114 146%90"))
    if (pal == "classic"  & idx == 2) return(("156 54 34%84",   "102 30 16%96"))
    if (pal == "cblind"   & idx == 1) return(("10 82 148%84",   "0 48 96%96"))
    if (pal == "cblind"   & idx == 2) return(("252 206 162%60", "226 134 62%88"))
    if (pal == "forest"   & idx == 1) return(("16 86 52%84",    "6 52 30%96"))
    if (pal == "forest"   & idx == 2) return(("246 214 178%60", "198 142 86%88"))
    if (pal == "arctic"   & idx == 1) return(("158 222 238%58", "68 162 188%88"))
    if (pal == "arctic"   & idx == 2) return(("52 64 84%84",    "26 36 52%96"))
    if (pal == "sienna"   & idx == 1) return(("164 64 20%80",   "112 40 10%96"))
    if (pal == "sienna"   & idx == 2) return(("212 206 198%64", "122 114 106%94"))
    if (pal == "scarlet"  & idx == 1) return(("182 24 44%82",   "122 12 28%96"))
    if (pal == "scarlet"  & idx == 2) return(("144 186 226%64", "74 122 172%90"))
    if (pal == "burgundy" & idx == 1) return(("136 48 76%78",   "88 24 46%96"))
    if (pal == "burgundy" & idx == 2) return(("200 208 218%64", "98 108 120%94"))
    if (pal == "mono"     & idx == 1) return(("42 50 64%82",    "17 24 39%96"))
    if (pal == "mono"     & idx == 2) return(("198 204 212%66", "94 104 116%94"))

    // Series 3..12: pure hue-preserving airy tint (soft rim) vs rich dark shade (crisp rim)
    dark_even = (pal == "classic" | pal == "arctic")
    is_dark   = (dark_even ? (mod(idx, 2) == 0) : (mod(idx, 2) == 1))
    if (is_dark) {
        rgb_f = _figset_m_mix_rgb(c_rgb, 0, 0.16)
        rgb_r = _figset_m_mix_rgb(c_rgb, 0, 0.44)
        return((_figset_rgb_str(rgb_f) + "%82", _figset_rgb_str(rgb_r) + "%96"))
    }
    else {
        rgb_f = _figset_m_mix_rgb(c_rgb, 255, 0.66)
        rgb_r = _figset_m_mix_rgb(c_rgb, 255, 0.28)
        return((_figset_rgb_str(rgb_f) + "%60", _figset_rgb_str(rgb_r) + "%88"))
    }
}

string rowvector _figset_m_contrast_fill(real rowvector c_rgb, string scalar pal, real scalar idx)
{
    real scalar dark_even, is_dark
    real rowvector bf, bl, al, hf, hl

    // Hue-faithful dark-vs-light contrast fills for boxplots (Delta L* ~ 36-51),
    // solid-outline density areas (Delta L* ~ 20-29), and gentle overlaid histograms
    // (Delta L* ~ 21-30), preserving each palette's native hue & luminance polarity.
    // Returns 6-tuple: (box_fill, box_line, area_fill, area_line, hist_fill, hist_line).
    if (pal == "classic"  & idx == 1) return(("152 200 224%66", "48 108 140",  "150 198 222%28", "52 112 144",  "150 198 222%54", "54 114 146%86"))
    if (pal == "classic"  & idx == 2) return(("156 56 36%82",   "98 28 16",    "162 60 40%44",   "122 40 24",   "162 62 42%62",   "118 38 24%88"))
    if (pal == "cblind"   & idx == 1) return(("14 86 152%82",   "0 48 96",     "14 86 152%46",   "0 64 124",    "18 96 164%60",   "0 58 114%90"))
    if (pal == "cblind"   & idx == 2) return(("248 196 148%66", "198 112 36",  "248 196 148%30", "198 112 36",  "242 184 134%54", "186 102 28%88"))
    if (pal == "forest"   & idx == 1) return(("18 90 56%82",    "6 52 30",     "18 90 56%46",    "10 66 38",    "26 106 66%60",   "14 70 42%90"))
    if (pal == "forest"   & idx == 2) return(("242 204 164%66", "178 118 58",  "242 204 164%30", "178 118 58",  "230 176 122%54", "176 106 42%88"))
    if (pal == "arctic"   & idx == 1) return(("156 218 236%64", "46 142 172",  "156 218 236%30", "46 142 172",  "144 210 230%54", "42 138 168%88"))
    if (pal == "arctic"   & idx == 2) return(("54 66 86%84",    "26 36 52",    "54 66 86%46",    "34 46 66",    "62 74 96%60",    "34 46 66%90"))
    if (pal == "sienna"   & idx == 1) return(("164 64 20%80",   "112 40 10",   "164 64 20%46",   "124 46 14",   "172 72 28%60",   "120 44 12%90"))
    if (pal == "sienna"   & idx == 2) return(("212 206 198%68", "122 114 106", "212 206 198%30", "122 114 106", "204 198 190%54", "118 110 102%88"))
    if (pal == "scarlet"  & idx == 1) return(("182 28 48%80",   "122 12 28",   "182 28 48%46",   "136 18 34",   "186 38 56%60",   "130 16 32%90"))
    if (pal == "scarlet"  & idx == 2) return(("156 194 230%66", "72 118 168",  "156 194 230%30", "72 118 168",  "152 190 226%54", "68 114 164%88"))
    if (pal == "burgundy" & idx == 1) return(("136 48 76%82",   "78 20 40",    "136 48 76%46",   "92 26 48",    "142 54 82%60",   "88 24 46%90"))
    if (pal == "burgundy" & idx == 2) return(("208 216 226%68", "104 114 126", "208 216 226%30", "104 114 126", "198 206 216%54", "100 110 122%88"))
    if (pal == "mono"     & idx == 1) return(("44 52 66%82",    "17 24 39",    "44 52 66%46",    "28 36 52",    "58 66 80%58",    "28 36 50%90"))
    if (pal == "mono"     & idx == 2) return(("204 210 218%68", "94 104 116",  "204 210 218%30", "94 104 116",  "196 202 210%54", "94 104 116%88"))

    dark_even = (pal == "classic" | pal == "arctic")
    is_dark   = (dark_even ? (mod(idx, 2) == 0) : (mod(idx, 2) == 1))
    if (is_dark) {
        bf = _figset_m_mix_rgb(c_rgb, 0, 0.14)
        bl = _figset_m_mix_rgb(c_rgb, 0, 0.42)
        al = _figset_m_mix_rgb(c_rgb, 0, 0.30)
        hf = _figset_m_mix_rgb(c_rgb, 255, 0.06)
        hl = _figset_m_mix_rgb(c_rgb, 0, 0.28)
        return((_figset_rgb_str(bf) + "%82", _figset_rgb_str(bl),
                _figset_rgb_str(bf) + "%46", _figset_rgb_str(al),
                _figset_rgb_str(hf) + "%60", _figset_rgb_str(hl) + "%90"))
    }
    else {
        bf = _figset_m_mix_rgb(c_rgb, 255, 0.60)
        bl = _figset_m_mix_rgb(c_rgb, 255, 0.12)
        hf = _figset_m_mix_rgb(c_rgb, 255, 0.44)
        hl = _figset_m_mix_rgb(c_rgb, 255, 0.08)
        return((_figset_rgb_str(bf) + "%66", _figset_rgb_str(bl),
                _figset_rgb_str(bf) + "%30", _figset_rgb_str(bl),
                _figset_rgb_str(hf) + "%54", _figset_rgb_str(hl) + "%88"))
    }
}

real matrix _figset_palette_base(string scalar pal)
{
    if (pal == "classic") {
        return((  30,  88, 116 \ 176,  82,  54 \  96, 140, 174 \  46,  56,  68 \
                 164, 114,  48 \  46, 112, 108 \ 114,  90, 124 \  76, 114,  90 \
                 152,  84,  82 \ 138, 120,  78 \  70, 100, 142 \ 118, 128, 139 ))
    }
    if (pal == "cblind") {
        return((   0, 104, 176 \ 213,  94,   0 \   0, 158, 115 \  48,  58,  70 \
                 186,  70, 138 \ 178, 120,   0 \  52, 138, 192 \  42,  54, 118 \
                 156,  56,  14 \ 114, 126, 140 \  24, 112, 142 \ 126,  44,  86 ))
    }
    if (pal == "forest") {
        return((  16, 106,  62 \ 174,  96,  20 \  36,  92, 152 \ 124, 134, 144 \
                 124,  46,  78 \  32, 124, 102 \ 104, 118,  52 \ 158,  84,  62 \
                  66, 108,  92 \ 146, 118,  54 \  78, 122,  82 \  42,  62,  56 ))
    }
    if (pal == "arctic") {
        return((  18, 134, 168 \  66,  78,  98 \ 198,  42,  70 \ 132, 146, 164 \
                  22,  52, 108 \  88, 130, 126 \ 116,  74, 132 \  58, 108, 146 \
                 144,  50,  66 \ 146, 126,  88 \  26,  98, 110 \  44,  82, 106 ))
    }
    if (pal == "sienna") {
        return(( 176,  70,  20 \ 132, 124, 116 \  18,  92, 104 \  74,  48,  36 \
                 184, 132,  10 \ 108, 118,  46 \ 144,  56,  50 \  46, 108, 112 \
                 184,  92,  62 \ 136,  92,  42 \  64,  54,  50 \ 114,  58,  44 ))
    }
    if (pal == "scarlet") {
        return(( 204,  24,  48 \  74, 124, 172 \  26,  32,  42 \ 134, 142, 152 \
                  66, 132, 184 \  48, 114, 118 \ 206,  86,  58 \  74,  88, 106 \
                 132,  32,  48 \ 102, 118, 134 \  46,  72, 104 \  52,  58,  70 ))
    }
    if (pal == "burgundy") {
        return(( 122,  42,  68 \ 104, 114, 126 \ 114,  80, 142 \  46,  42,  64 \
                 174, 132,  84 \ 173, 118, 134 \  52, 114, 126 \ 136, 144, 152 \
                 156, 132, 114 \ 125, 137, 147 \ 140,  96, 120 \  96,  54,  74 ))
    }
    // mono
    return((  17,  24,  39 \  94, 104, 116 \ 122, 132, 144 \  42,  52,  66 \
              68,  78,  92 \ 110, 120, 132 \  30,  40,  54 \  82,  92, 106 \
              54,  64,  78 \ 128, 136, 146 \  36,  46,  60 \ 102, 112, 124 ))
}

void _figset_palette_derive(string scalar pal, string scalar barstyle)
{
    real matrix C, BX, BF_cat, BR_cat, DIV, LAD9
    real rowvector ci_anc, hf, hr, bf, br, bla4, eff_b
    real scalar i, j, idx, m9, g_eff
    string scalar js, bar_op
    string rowvector mc, fc

    C = _figset_palette_base(pal)
    BX     = J(12, 3, 0)
    BF_cat = J(12, 3, 0)
    BR_cat = J(12, 3, 0)

    // Compute unique series 1..12 ONCE (at most 36 HSL transforms total!)
    for (i = 1; i <= 12; i++) {
        js = strofreal(i)
        st_local("c"  + js, _figset_rgb_str(C[i, .]))
        st_local("mf" + js, _figset_rgb_str(_figset_m_mix_rgb(C[i, .], 255, 0.22)))
        st_local("mr" + js, _figset_rgb_str(_figset_m_mix_rgb(C[i, .], 0,   0.22)))
        st_local("ci" + js, _figset_rgb_str(C[i, .]))
        mc = _figset_m_contrast_mark(C[i, .], pal, i)
        st_local("mcf_spec_" + js, mc[1])
        st_local("mcr_spec_" + js, mc[2])
        fc = _figset_m_contrast_fill(C[i, .], pal, i)
        st_local("bxc_f_" + js, fc[1])
        st_local("bxc_l_" + js, fc[2])
        st_local("afc_f_" + js, fc[3])
        st_local("afc_l_" + js, fc[4])
        st_local("hfc_f_" + js, fc[5])
        st_local("hfc_l_" + js, fc[6])

        BX[i, .] = _figset_m_hsl_rgb(C[i, .], pal, "bar")
        st_local("bx" + js, _figset_rgb_str(BX[i, .]))
        st_local("pf" + js, _figset_rgb_str(_figset_m_hsl_rgb(C[i, .], pal, "pie")))
        st_local("af" + js, _figset_rgb_str(_figset_m_hsl_rgb(C[i, .], pal, "area")))

        // v3.1.0 curated airy bar triads ensuring BOTH Rec.601 minGap >= 21 AND CIE L* min dL* >= 9
        // while preserving AP-10 Candidate 6A on cblind bar 3 (CVD guardrail).
        if (pal == "classic"      & i == 1) BF_cat[i, .] = ( 84, 132, 164)
        else if (pal == "classic" & i == 2) BF_cat[i, .] = (212, 142, 118)
        else if (pal == "classic" & i == 3) BF_cat[i, .] = (172, 208, 204)
        else if (pal == "cblind"  & i == 1) BF_cat[i, .] = ( 50, 140, 202)
        else if (pal == "cblind"  & i == 2) BF_cat[i, .] = (240, 168, 108)
        else if (pal == "cblind"  & i == 3) BF_cat[i, .] = (  5, 113,  91)
        else if (pal == "forest"  & i == 1) BF_cat[i, .] = ( 52, 118,  86)
        else if (pal == "forest"  & i == 2) BF_cat[i, .] = (214, 158, 100)
        else if (pal == "forest"  & i == 3) BF_cat[i, .] = (174, 198, 218)
        else if (pal == "arctic"  & i == 1) BF_cat[i, .] = ( 66, 146, 170)
        else if (pal == "arctic"  & i == 2) BF_cat[i, .] = ( 72,  82, 102)
        else if (pal == "arctic"  & i == 3) BF_cat[i, .] = (226, 166, 174)
        else if (pal == "sienna"  & i == 1) BF_cat[i, .] = (204, 122,  82)
        else if (pal == "sienna"  & i == 2) BF_cat[i, .] = (198, 192, 184)
        else if (pal == "sienna"  & i == 3) BF_cat[i, .] = ( 36,  94, 106)
        else if (pal == "scarlet" & i == 1) BF_cat[i, .] = (178,  62,  74)
        else if (pal == "scarlet" & i == 2) BF_cat[i, .] = (164, 190, 214)
        else if (pal == "scarlet" & i == 3) BF_cat[i, .] = ( 48,  58,  74)
        else                                BF_cat[i, .] = BX[i, .]
        // Default bar border is pure white (invisible on white canvas for flat bars, crisp breath-seam on stacked bars)
        BR_cat[i, .] = (255, 255, 255)
    }

    // Derive bar specs for series 1..15 reusing 1..12 (zero duplicate HSL calls)
    bar_op = (pal == "cblind" ? "%86" : "%88")
    if (barstyle == "categorical") {
        st_local("pbar_spec",     _figset_rgb_str(BF_cat[1, .]) + bar_op)
        st_local("pbarline_spec", "255 255 255")
        for (j = 1; j <= 15; j++) {
            idx = mod(j - 1, 12) + 1
            js = strofreal(j)
            st_local("bf_spec_" + js, _figset_rgb_str(BF_cat[idx, .]) + bar_op)
            st_local("br_spec_" + js, "255 255 255")
        }
    }
    else if (barstyle == "diverging" | barstyle == "diverging_rev") {
        if (barstyle == "diverging") DIV = (54, 104, 134 \ 192, 198, 206 \ 198, 108, 86)
        else                         DIV = (198, 108, 86 \ 192, 198, 206 \ 54, 104, 134)
        for (j = 1; j <= 3; j++) {
            js = strofreal(j)
            bf = DIV[j, .]
            if (j == 1) {
                st_local("pbar_spec",     _figset_rgb_str(bf) + "%88")
                st_local("pbarline_spec", "255 255 255")
            }
            st_local("bf_spec_" + js, _figset_rgb_str(bf) + "%88")
            st_local("br_spec_" + js, "255 255 255")
        }
        for (j = 4; j <= 15; j++) {
            idx = mod(j - 1, 12) + 1
            js = strofreal(j)
            st_local("bf_spec_" + js, _figset_rgb_str(BF_cat[idx, .]) + bar_op)
            st_local("br_spec_" + js, "255 255 255")
        }
    }
    else if (pal == "mono") {
        // 9-step wide-gamut gray progression computed once and cycled across 1..15;
        // pale bars (composited Gray601 > 190) receive a darker slate edge ("148 156 166")
        // so pale pearl/cloud bars stay cleanly visible on white paper.
        LAD9 = J(9, 3, 0)
        for (i = 1; i <= 9; i++) LAD9[i, .] = _figset_m_ladder_rgb(C[1, .], "mono", i)
        for (j = 1; j <= 15; j++) {
            m9 = mod(j - 1, 9) + 1
            js = strofreal(j)
            bf = LAD9[m9, .]
            eff_b = round(0.88 :* bf :+ 0.12 * 255.0)
            g_eff = 0.299 * eff_b[1] + 0.587 * eff_b[2] + 0.114 * eff_b[3]
            if (j == 1) {
                st_local("pbar_spec",     _figset_rgb_str(bf) + "%88")
                st_local("pbarline_spec", (g_eff > 190 ? "148 156 166" : "255 255 255"))
            }
            st_local("bf_spec_" + js, _figset_rgb_str(bf) + "%88")
            st_local("br_spec_" + js, (g_eff > 190 ? "148 156 166" : "255 255 255"))
        }
    }
    else {
        // Chromatic 1..4 ordered ladder + 5..15 categorical (white hairline breath-seams)
        for (j = 1; j <= 4; j++) {
            js = strofreal(j)
            bf = _figset_m_ladder_rgb(C[1, .], pal, j)
            if (j == 1) {
                st_local("pbar_spec",     _figset_rgb_str(bf) + "%88")
                st_local("pbarline_spec", "255 255 255")
            }
            st_local("bf_spec_" + js, _figset_rgb_str(bf) + "%88")
            st_local("br_spec_" + js, "255 255 255")
        }
        for (j = 5; j <= 15; j++) {
            idx = mod(j - 1, 12) + 1
            js = strofreal(j)
            st_local("bf_spec_" + js, _figset_rgb_str(BF_cat[idx, .]) + bar_op)
            st_local("br_spec_" + js, "255 255 255")
        }
    }

    // Palette-specific airy histogram fill/rim & luminous CI anchor
    if (pal == "classic") {
        hf = (104, 146, 184)
        hr = (76, 112, 146)
        ci_anc = C[1, .]
    }
    else if (pal == "cblind") {
        hf = (136, 114, 178)
        hr = (90, 72, 126)
        ci_anc = C[4, .]
    }
    else if (pal == "forest") {
        hf = (92, 142, 112)
        hr = (58, 96, 74)
        ci_anc = C[1, .]
    }
    else if (pal == "arctic") {
        hf = (78, 156, 182)
        hr = (48, 108, 130)
        ci_anc = C[1, .]
    }
    else if (pal == "sienna") {
        hf = (76, 136, 146)
        hr = (48, 94, 102)
        ci_anc = (166, 74, 34)
    }
    else if (pal == "scarlet") {
        hf = (104, 116, 132)
        hr = (68, 78, 92)
        ci_anc = (58, 68, 82)
    }
    else if (pal == "burgundy") {
        hf = (176, 128, 144)
        hr = (122, 82, 96)
        ci_anc = C[3, .]
    }
    else {
        hf = (152, 160, 170)
        hr = (100, 108, 118)
        ci_anc = C[1, .]
    }

    st_local("hfill", _figset_rgb_str(hf))
    st_local("hline", _figset_rgb_str(hr))
    st_local("cbeg",  _figset_rgb_str(_figset_m_mix_rgb(C[1, .], 255, 0.92)))
    st_local("cibg",  _figset_rgb_str(ci_anc))
    st_local("cie",   _figset_rgb_str(ci_anc))
    st_local("cibg2", _figset_rgb_str(C[2, .]))
    st_local("cie2",  _figset_rgb_str(C[2, .]))
}

// =============================================================================
// Read-Only Diagnostic Helpers for `figset check` (AP-19)
// Pure Mata for PNG/PDF/GPH metadata & bar grayscale (Rec.601 + CIE L*);
// optional Windows .NET DeflateStream script for exact PDF min text size.
// =============================================================================
void _figset_check_bar_grays(string scalar specs, string scalar pfx)
{
    string rowvector items, flds, rgb_toks
    real rowvector grays, lstars, rgb, c1, eff
    real scalar n, i, j, k, inten, opac, gap, mingap, pi, pj
    real scalar lgap, minlgap, li, lj, u, lin, Y, ls, cidx
    string scalar glst

    items  = tokens(specs, "|")
    grays  = J(1, 0, .)
    lstars = J(1, 0, .)
    for (k = 1; k <= cols(items); k++) {
        if (items[k] == "|" | strtrim(items[k]) == "") continue
        flds = tokens(items[k], ";")
        // flds = (rgb, ";", inten, ";", opac)
        if (cols(flds) >= 5) {
            rgb_toks = tokens(strtrim(flds[1]))
            if (cols(rgb_toks) == 3) {
                rgb = strtoreal(rgb_toks)
                inten = strtoreal(flds[3])
                opac  = strtoreal(flds[5])
                if (missing(rgb) == 0 & inten < . & opac < .) {
                    if (inten < 0) inten = 0
                    if (inten > 100) inten = 100
                    if (opac < 0) opac = 0
                    if (opac > 100) opac = 100
                    c1  = round(rgb :* (inten / 100.0) :+ 255.0 * (1.0 - inten / 100.0))
                    eff = round(c1  :* (opac  / 100.0) :+ 255.0 * (1.0 - opac  / 100.0))
                    grays = (grays, 0.299 * eff[1] + 0.587 * eff[2] + 0.114 * eff[3])
                    Y = 0
                    for (cidx = 1; cidx <= 3; cidx++) {
                        u = eff[cidx] / 255.0
                        lin = (u <= 0.04045 ? u / 12.92 : ((u + 0.055) / 1.055)^2.4)
                        if (cidx == 1)      Y = Y + 0.2126 * lin
                        else if (cidx == 2) Y = Y + 0.7152 * lin
                        else                Y = Y + 0.0722 * lin
                    }
                    ls = (Y > 0.008856 ? 116.0 * (Y^(1/3)) - 16.0 : 903.3 * Y)
                    lstars = (lstars, ls)
                }
            }
        }
    }

    n = cols(grays)
    if (n < 2) {
        st_local(pfx + "_gray_min_gap", ".")
        st_local(pfx + "_lstar_min_gap", ".")
        return
    }
    mingap  = 9999
    minlgap = 9999
    pi = 1; pj = 2
    li = 1; lj = 2
    for (i = 1; i <= n; i++) {
        for (j = i + 1; j <= n; j++) {
            gap = abs(grays[i] - grays[j])
            if (gap < mingap) {
                mingap = gap
                pi = i
                pj = j
            }
            lgap = abs(lstars[i] - lstars[j])
            if (lgap < minlgap) {
                minlgap = lgap
                li = i
                lj = j
            }
        }
    }
    glst = ""
    for (i = 1; i <= n; i++) {
        if (i > 1) glst = glst + ", "
        glst = glst + strtrim(strofreal(grays[i], "%8.2f"))
    }
    if (pfx == "bar") {
        st_local("bar_gray_1", strtrim(strofreal(grays[1], "%10.4f")))
        st_local("bar_gray_2", strtrim(strofreal(grays[2], "%10.4f")))
        if (n >= 3) st_local("bar_gray_3", strtrim(strofreal(grays[3], "%10.4f")))
        st_local("bar_gray_min_gap", strtrim(strofreal(mingap, "%10.4f")))
        st_local("bar_gray_pair", "bar" + strofreal(pi) + "-bar" + strofreal(pj))
        st_local("bar_gray_list", glst)
        st_local("bar_lstar_min_gap", strtrim(strofreal(minlgap, "%10.4f")))
        st_local("bar_lstar_pair", "bar" + strofreal(li) + "-bar" + strofreal(lj))
    }
    else {
        st_local(pfx + "_gap", strtrim(strofreal(mingap, "%10.4f")))
        st_local(pfx + "_lgap", strtrim(strofreal(minlgap, "%10.4f")))
    }
}

void _figset_check_png_meta(string scalar pngpath)
{
    real scalar fh, clen, w, h, ppux, ppuy, unit, got_ihdr, got_phys, rc, nchunks
    real rowvector sig, exp_sig
    colvector C
    string scalar ctype

    st_local("png_ok", "0")
    st_local("png_w", ".")
    st_local("png_h", ".")
    st_local("png_phys", ".")

    fh = _fopen(pngpath, "r")
    if (fh < 0) return

    C = bufio()
    bufbyteorder(C, 1)
    sig = fbufget(C, fh, "%1bu", 1, 8)
    exp_sig = (137, 80, 78, 71, 13, 10, 26, 10)
    if (cols(sig) != 8 | sig != exp_sig) {
        fclose(fh)
        return
    }

    got_ihdr = 0
    got_phys = 0
    w = .
    h = .
    ppux = .
    unit = .
    nchunks = 0
    while (nchunks < 200) {
        nchunks = nchunks + 1
        clen = fbufget(C, fh, "%4bu")
        if (length(clen) == 0 | clen >= .) break
        ctype = fread(fh, 4)
        if (rows(ctype) == 0 | strlen(ctype) != 4) break

        if (ctype == "IHDR" & clen >= 8) {
            w = fbufget(C, fh, "%4bu")
            h = fbufget(C, fh, "%4bu")
            got_ihdr = 1
            rc = _fseek(fh, clen - 8 + 4, 0)
            if (rc < 0) break
        }
        else if (ctype == "pHYs" & clen == 9) {
            ppux = fbufget(C, fh, "%4bu")
            ppuy = fbufget(C, fh, "%4bu")
            unit = fbufget(C, fh, "%1bu")
            got_phys = 1
            rc = _fseek(fh, 4, 0)
            if (rc < 0) break
        }
        else if (ctype == "IEND") {
            break
        }
        else {
            rc = _fseek(fh, clen + 4, 0)
            if (rc < 0) break
        }
        if (got_ihdr == 1 & got_phys == 1) break
    }
    fclose(fh)

    if (got_ihdr == 1 & w > 0 & h > 0) {
        st_local("png_ok", "1")
        st_local("png_w", strofreal(w))
        st_local("png_h", strofreal(h))
        if (got_phys == 1 & unit == 1 & ppux > 0) {
            st_local("png_phys", strtrim(strofreal(ppux * 0.0254, "%10.4f")))
        }
    }
}

real scalar _figset_is_pdf_base14(string scalar bf)
{
    return(bf == "Helvetica" | bf == "Helvetica-Bold" | bf == "Helvetica-Oblique" | bf == "Helvetica-BoldOblique" |
           bf == "Times-Roman" | bf == "Times-Bold" | bf == "Times-Italic" | bf == "Times-BoldItalic" |
           bf == "Courier" | bf == "Courier-Bold" | bf == "Courier-Oblique" | bf == "Courier-BoldOblique" |
           bf == "Symbol" | bf == "ZapfDingbats")
}

void _figset_check_pdf_meta(string scalar pdfpath)
{
    real scalar fh, in_stream, cur_obj, in_font_dict, max_obj, fid, cid, fd, is_emb, i, k
    real scalar mb_w, mb_h, got_mb, n_emb, n_unemb, n_nb14, n_pf, dup
    string scalar line, tr, bf, s_emb, s_unemb, s_nb14
    string colvector obj_bf
    real colvector obj_desc, obj_fd, obj_ff, page_fids
    string rowvector emb_list, unemb_list, nb14_list, toks

    st_local("pdf_ok", "0")
    st_local("pdf_w_pt", ".")
    st_local("pdf_h_pt", ".")
    st_local("pdf_emb", "")
    st_local("pdf_unemb", "")
    st_local("pdf_nonb14", "")
    st_local("n_pdf_emb", ".")
    st_local("n_pdf_unemb", ".")
    st_local("n_pdf_nonb14", "0")

    fh = _fopen(pdfpath, "r")
    if (fh < 0) return

    line = fget(fh)
    if (rows(line) == 0 | strpos(line, "%PDF-") != 1) {
        fclose(fh)
        return
    }

    max_obj  = 256
    obj_bf   = J(max_obj, 1, "")
    obj_desc = J(max_obj, 1, 0)
    obj_fd   = J(max_obj, 1, 0)
    obj_ff   = J(max_obj, 1, 0)
    page_fids = J(0, 1, 0)

    in_stream = 0
    cur_obj   = 0
    in_font_dict = 0
    got_mb    = 0
    mb_w      = .
    mb_h      = .

    while ((line = fget(fh)) != J(0, 0, "")) {
        tr = strtrim(subinstr(line, char(13), "", .))
        if (in_stream == 1) {
            if (tr == "endstream") {
                in_stream = 0
            }
            else if (strlen(tr) >= 9 & substr(tr, -9, 9) == "endstream") {
                in_stream = 0
            }
            continue
        }
        if (tr == "stream") {
            in_stream = 1
            continue
        }
        if (strlen(tr) >= 6 & substr(tr, -6, 6) == "stream" & tr != "endstream") {
            if (strpos(tr, ">>stream") > 0 | tr == "stream") {
                in_stream = 1
                continue
            }
        }
        if (ustrregexm(tr, "^([0-9]+)[ \t]+0[ \t]+obj\b")) {
            cur_obj = strtoreal(ustrregexs(1))
            in_font_dict = 0
            if (cur_obj > max_obj & cur_obj <= 20000) {
                obj_bf   = (obj_bf   \ J(cur_obj - max_obj + 128, 1, ""))
                obj_desc = (obj_desc \ J(cur_obj - max_obj + 128, 1, 0))
                obj_fd   = (obj_fd   \ J(cur_obj - max_obj + 128, 1, 0))
                obj_ff   = (obj_ff   \ J(cur_obj - max_obj + 128, 1, 0))
                max_obj  = rows(obj_bf)
            }
            continue
        }
        if (tr == "endobj") {
            cur_obj = 0
            in_font_dict = 0
            continue
        }

        // First page MediaBox
        if (got_mb == 0 & strpos(tr, "/MediaBox") > 0) {
            if (ustrregexm(tr, "/MediaBox[ \t]*\[[ \t]*([0-9eE\.\+\-]+)[ \t]+([0-9eE\.\+\-]+)[ \t]+([0-9eE\.\+\-]+)[ \t]+([0-9eE\.\+\-]+)[ \t]*\]")) {
                mb_w = strtoreal(ustrregexs(3)) - strtoreal(ustrregexs(1))
                mb_h = strtoreal(ustrregexs(4)) - strtoreal(ustrregexs(2))
                if (mb_w > 0 & mb_h > 0) got_mb = 1
            }
        }

        // Page /Font << /F1 82 0 R ... >> (AP-28: space-pad <<, >>, / to handle compact 0 R>> & 0 R/F2)
        if (strpos(tr, "/Font") > 0 & strpos(tr, "<<") > 0) {
            in_font_dict = 1
        }
        if (in_font_dict == 1) {
            toks = tokens(subinstr(subinstr(subinstr(tr, "<<", " << ", .), ">>", " >> ", .), "/", " /", .))
            for (k = 1; k <= cols(toks) - 3; k++) {
                if (substr(toks[k], 1, 2) == "/F" & toks[k+2] == "0" & toks[k+3] == "R") {
                    fid = strtoreal(toks[k+1])
                    if (fid >= 1 & fid < .) {
                        page_fids = (page_fids \ fid)
                    }
                }
            }
            if (strpos(tr, ">>") > 0) in_font_dict = 0
        }

        if (cur_obj >= 1 & cur_obj <= max_obj) {
            if (strpos(tr, "/BaseFont") > 0) {
                if (ustrregexm(tr, "/BaseFont[ \t]*/([^ \t\r\n/<>\[\]]+)")) {
                    obj_bf[cur_obj] = ustrregexs(1)
                }
            }
            if (strpos(tr, "/DescendantFonts") > 0) {
                if (ustrregexm(tr, "/DescendantFonts[ \t]*\[[ \t]*([0-9]+)[ \t]+0[ \t]+R")) {
                    obj_desc[cur_obj] = strtoreal(ustrregexs(1))
                }
            }
            if (strpos(tr, "/FontDescriptor") > 0) {
                if (ustrregexm(tr, "/FontDescriptor[ \t]+([0-9]+)[ \t]+0[ \t]+R")) {
                    obj_fd[cur_obj] = strtoreal(ustrregexs(1))
                }
            }
            if (strpos(tr, "/FontFile") > 0) {
                if (ustrregexm(tr, "/FontFile[23]?[ \t]+[0-9]+[ \t]+0[ \t]+R")) {
                    obj_ff[cur_obj] = 1
                }
            }
        }
    }
    fclose(fh)

    if (got_mb == 0) return

    emb_list   = J(1, 0, "")
    unemb_list = J(1, 0, "")
    nb14_list  = J(1, 0, "")
    n_pf = rows(page_fids)
    for (i = 1; i <= n_pf; i++) {
        fid = page_fids[i]
        if (fid < 1 | fid > max_obj) continue
        bf = obj_bf[fid]
        if (bf == "") continue
        is_emb = 0
        cid = obj_desc[fid]
        if (cid >= 1 & cid <= max_obj) {
            fd = obj_fd[cid]
            if (fd >= 1 & fd <= max_obj) {
                if (obj_ff[fd] == 1) is_emb = 1
            }
        }
        else {
            fd = obj_fd[fid]
            if (fd >= 1 & fd <= max_obj) {
                if (obj_ff[fd] == 1) is_emb = 1
            }
        }

        if (is_emb == 1) {
            dup = 0
            for (k = 1; k <= cols(emb_list); k++) {
                if (emb_list[k] == bf) dup = 1
            }
            if (dup == 0) emb_list = (emb_list, bf)
        }
        else {
            dup = 0
            for (k = 1; k <= cols(unemb_list); k++) {
                if (unemb_list[k] == bf) dup = 1
            }
            if (dup == 0) unemb_list = (unemb_list, bf)
            if (!_figset_is_pdf_base14(bf)) {
                dup = 0
                for (k = 1; k <= cols(nb14_list); k++) {
                    if (nb14_list[k] == bf) dup = 1
                }
                if (dup == 0) nb14_list = (nb14_list, bf)
            }
        }
    }

    n_emb   = cols(emb_list)
    n_unemb = cols(unemb_list)
    n_nb14  = cols(nb14_list)
    s_emb   = (n_emb   > 0 ? invtokens(emb_list)   : "")
    s_unemb = (n_unemb > 0 ? invtokens(unemb_list) : "")
    s_nb14  = (n_nb14  > 0 ? invtokens(nb14_list)  : "")

    st_local("pdf_ok", "1")
    st_local("pdf_w_pt", strtrim(strofreal(mb_w, "%12.5f")))
    st_local("pdf_h_pt", strtrim(strofreal(mb_h, "%12.5f")))
    st_local("pdf_emb", s_emb)
    st_local("pdf_unemb", s_unemb)
    st_local("pdf_nonb14", s_nb14)
    st_local("n_pdf_emb", strofreal(n_emb))
    st_local("n_pdf_unemb", strofreal(n_unemb))
    st_local("n_pdf_nonb14", strofreal(n_nb14))
}

void _figset_check_gph_meta(string scalar gphpath)
{
    real scalar fh
    string scalar hdr

    st_local("gph_ok", "0")
    st_local("gph_type", "")
    st_local("gph_editable", ".")

    fh = _fopen(gphpath, "r")
    if (fh < 0) return
    hdr = fread(fh, 48)
    fclose(fh)
    if (rows(hdr) == 0 | strpos(hdr, "StataFileTM:") != 1) return

    st_local("gph_ok", "1")
    if (strpos(hdr, "LiveGPH") > 0) {
        st_local("gph_type", "LiveGPH")
        st_local("gph_editable", "1")
    }
    else if (strpos(hdr, "AsIs") > 0) {
        st_local("gph_type", "AsIs")
        st_local("gph_editable", "0")
    }
    else {
        st_local("gph_type", "StataGPH")
        st_local("gph_editable", "1")
    }
}

void _figset_read_gph_scheme(string scalar gphpath)
{
    real scalar fh, nlines
    string scalar line, scm

    st_local("gph_valid", "0")
    st_local("gph_type", "")
    st_local("gph_scm", "")

    fh = _fopen(gphpath, "r")
    if (fh < 0) return

    line = fget(fh)
    if (rows(line) == 0) {
        fclose(fh)
        return
    }
    line = subinstr(line, char(13), "", .)
    if (strpos(line, "StataFileTM:") != 1) {
        fclose(fh)
        return
    }
    st_local("gph_valid", "1")
    if (strpos(line, "LiveGPH") > 0) st_local("gph_type", "LiveGPH")
    else if (strpos(line, "AsIs") > 0) st_local("gph_type", "AsIs")
    else st_local("gph_type", "StataGPH")

    scm = ""
    nlines = 0
    while ((line = fget(fh)) != J(0, 0, "") & nlines < 500) {
        nlines = nlines + 1
        line = subinstr(line, char(13), "", .)
        if (strpos(line, "*! scheme:") == 1) {
            scm = strtrim(substr(line, 11, .))
            break
        }
        if (strtrim(line) == "*! end" | strpos(line, "<BeginItem>") == 1) {
            break
        }
    }
    fclose(fh)
    st_local("gph_scm", scm)
}

void _figset_fput_ps(real scalar fh, string scalar s)
{
    fput(fh, subinstr(s, "~", char(36), .))
}

void _figset_ps1_part1(real scalar fh)
{
    _figset_fput_ps(fh, "param([string]~p, [string]~o)")
    _figset_fput_ps(fh, "~ErrorActionPreference = 'Stop'")
    _figset_fput_ps(fh, "~utf8 = New-Object System.Text.UTF8Encoding(~false)")
    _figset_fput_ps(fh, "function San([string]~s, [int]~ml) {")
    _figset_fput_ps(fh, "  if ([string]::IsNullOrEmpty(~s)) { return '' }")
    _figset_fput_ps(fh, "  ~s = (~s -replace '[\r\n\t\{\}\uE000-\uF8FF]+', ' ').Replace([string][char]34, ' ').Replace([string][char]96, ' ').Trim()")
    _figset_fput_ps(fh, "  if (~s.Length -gt ~ml) { ~s = ~s.Substring(0, ~ml) }")
    _figset_fput_ps(fh, "  return ~s")
    _figset_fput_ps(fh, "}")
    _figset_fput_ps(fh, "try {")
    _figset_fput_ps(fh, "  if (-not [System.IO.Path]::IsPathRooted(~p)) { ~p = Join-Path (Get-Location).Path ~p }")
    _figset_fput_ps(fh, "  if (-not [System.IO.Path]::IsPathRooted(~o)) { ~o = Join-Path (Get-Location).Path ~o }")
    _figset_fput_ps(fh, "  ~bytes = [System.IO.File]::ReadAllBytes(~p)")
    _figset_fput_ps(fh, "  ~lat = [System.Text.Encoding]::GetEncoding('ISO-8859-1')")
    _figset_fput_ps(fh, "  ~txt = ~lat.GetString(~bytes)")
    _figset_fput_ps(fh, "  ~mbX0 = 0.0; ~mbY0 = 0.0; ~mbX1 = 0.0; ~mbY1 = 0.0; ~hasMB = ~false")
    _figset_fput_ps(fh, "  if (~txt -match '/MediaBox\s*\[\s*([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s*\]') {")
    _figset_fput_ps(fh, "    ~mbX0 = [double]~Matches[1]; ~mbY0 = [double]~Matches[2]; ~mbX1 = [double]~Matches[3]; ~mbY1 = [double]~Matches[4]; ~hasMB = (~mbX1 -gt ~mbX0 -and ~mbY1 -gt ~mbY0)")
    _figset_fput_ps(fh, "  }")
    _figset_fput_ps(fh, "  ~fontObj = @{}; ~descObj = @{}")
    _figset_fput_ps(fh, "  foreach (~m in [regex]::Matches(~txt, '(?s)\b(\d+)\s+0\s+obj\b(.*?)\bendobj\b')) {")
    _figset_fput_ps(fh, "    ~oid = [int]~m.Groups[1].Value; ~body = ~m.Groups[2].Value")
    _figset_fput_ps(fh, "    if (~body -match '/Type\s*/Font\b') {")
    _figset_fput_ps(fh, "      if (~body -match '/BaseFont\s*/([^\s/<>\[\]()]+)') {")
    _figset_fput_ps(fh, "        ~bf = ~Matches[1]; if (~bf -match '^[A-Z]{6}\+(.+)~') { ~bf = ~Matches[1] }")
    _figset_fput_ps(fh, "        ~fontObj[~oid] = ~bf")
    _figset_fput_ps(fh, "      }")
    _figset_fput_ps(fh, "      if (~body -match '/DescendantFonts\s*\[\s*(\d+)\s+0\s+R') { ~descObj[~oid] = [int]~Matches[1] }")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "  }")
    _figset_fput_ps(fh, "  ~fAlias = @{}")
    _figset_fput_ps(fh, "  foreach (~m in [regex]::Matches(~txt, '(?s)/Font\s*<<(.*?)>>')) {")
    _figset_fput_ps(fh, "    foreach (~fm in [regex]::Matches(~m.Groups[1].Value, '/(F\d+)\s+(\d+)\s+0\s+R')) {")
    _figset_fput_ps(fh, "      ~oid = [int]~fm.Groups[2].Value")
    _figset_fput_ps(fh, "      if (~fontObj.ContainsKey(~oid)) { ~fAlias[~fm.Groups[1].Value] = ~fontObj[~oid] }")
    _figset_fput_ps(fh, "      elseif (~descObj.ContainsKey(~oid) -and ~fontObj.ContainsKey(~descObj[~oid])) { ~fAlias[~fm.Groups[1].Value] = ~fontObj[~descObj[~oid]] }")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "  }")
    _figset_fput_ps(fh, "  ~cids = @()")
    _figset_fput_ps(fh, "  if (~txt -match '/Contents\s+(\d+)\s+0\s+R') { ~cids += [int]~Matches[1] }")
    _figset_fput_ps(fh, "  elseif (~txt -match '(?s)/Contents\s*\[([^\]]+)\]') {")
    _figset_fput_ps(fh, "    foreach (~m in [regex]::Matches(~Matches[1], '(\d+)\s+0\s+R')) { ~cids += [int]~m.Groups[1].Value }")
    _figset_fput_ps(fh, "  }")
    _figset_fput_ps(fh, "  ~sb = New-Object System.Text.StringBuilder")
    _figset_fput_ps(fh, "  foreach (~cid in ~cids) {")
    _figset_fput_ps(fh, "    ~m = [regex]::Match(~txt, '(?s)\b' + ~cid + '\s+0\s+obj\s*<<(.*?)>>\s*stream\r?\n')")
    _figset_fput_ps(fh, "    if (-not ~m.Success) { continue }")
    _figset_fput_ps(fh, "    ~dict = ~m.Groups[1].Value")
    _figset_fput_ps(fh, "    ~st = [int](~m.Index + ~m.Length)")
    _figset_fput_ps(fh, "    ~en = [int]~txt.IndexOf('endstream', ~st)")
    _figset_fput_ps(fh, "    if (~en -lt 0) { continue }")
    _figset_fput_ps(fh, "    ~ln = [int](~en - ~st)")
    _figset_fput_ps(fh, "    while (~ln -gt 0 -and (~bytes[~st+~ln-1] -eq 10 -or ~bytes[~st+~ln-1] -eq 13)) { ~ln-- }")
    _figset_fput_ps(fh, "    if (~dict -match '/FlateDecode') {")
    _figset_fput_ps(fh, "      ~ms = [System.IO.MemoryStream]::new(~bytes, [int](~st + 2), [int](~ln - 2))")
    _figset_fput_ps(fh, "      ~ds = [System.IO.Compression.DeflateStream]::new(~ms, [System.IO.Compression.CompressionMode]::Decompress)")
    _figset_fput_ps(fh, "      ~sr = [System.IO.StreamReader]::new(~ds, ~lat)")
    _figset_fput_ps(fh, "      [void]~sb.AppendLine(~sr.ReadToEnd())")
    _figset_fput_ps(fh, "      ~sr.Close(); ~ds.Close(); ~ms.Close()")
    _figset_fput_ps(fh, "    } else {")
    _figset_fput_ps(fh, "      [void]~sb.AppendLine(~lat.GetString(~bytes, ~st, ~ln))")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "  }")
}

void _figset_ps1_part2(real scalar fh)
{
    _figset_fput_ps(fh, "  ~stk = New-Object System.Collections.Generic.Stack[double[]]")
    _figset_fput_ps(fh, "  ~ctm = [double[]]@(1.0,0.0,0.0,1.0,0.0,0.0)")
    _figset_fput_ps(fh, "  ~tm = [double[]]@(1.0,0.0,0.0,1.0,0.0,0.0)")
    _figset_fput_ps(fh, "  ~inBT = ~false; ~tf = 0.0; ~curF = ''")
    _figset_fput_ps(fh, "  ~spans = New-Object System.Collections.ArrayList")
    _figset_fput_ps(fh, "  foreach (~raw in (~sb.ToString() -split '\r?\n')) {")
    _figset_fput_ps(fh, "    ~l = ~raw.Trim(); if (~l.Length -eq 0) { continue }")
    _figset_fput_ps(fh, "    if (~l -eq 'q') { ~stk.Push([double[]]~ctm.Clone()); continue }")
    _figset_fput_ps(fh, "    if (~l -eq 'Q') { if (~stk.Count -gt 0) { ~ctm = ~stk.Pop() }; continue }")
    _figset_fput_ps(fh, "    if (~l -match '^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+cm~') {")
    _figset_fput_ps(fh, "      ~a=[double]~Matches[1]; ~b=[double]~Matches[2]; ~c=[double]~Matches[3]; ~dd=[double]~Matches[4]; ~e=[double]~Matches[5]; ~f=[double]~Matches[6]")
    _figset_fput_ps(fh, "      ~ctm = [double[]]@((~a*~ctm[0]+~b*~ctm[2]),(~a*~ctm[1]+~b*~ctm[3]),(~c*~ctm[0]+~dd*~ctm[2]),(~c*~ctm[1]+~dd*~ctm[3]),(~e*~ctm[0]+~f*~ctm[2]+~ctm[4]),(~e*~ctm[1]+~f*~ctm[3]+~ctm[5]))")
    _figset_fput_ps(fh, "      continue }")
    _figset_fput_ps(fh, "    if (~l -eq 'BT') { ~inBT = ~true; ~tm = [double[]]@(1.0,0.0,0.0,1.0,0.0,0.0); continue }")
    _figset_fput_ps(fh, "    if (~l -eq 'ET') { ~inBT = ~false; continue }")
    _figset_fput_ps(fh, "    if (~l -match '^/(F\d+)\s+([\d\.]+)\s+Tf~') { ~curF = ~Matches[1]; ~tf = [double]~Matches[2]; continue }")
    _figset_fput_ps(fh, "    if (~inBT -and ~l -match '^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+Tm~') {")
    _figset_fput_ps(fh, "      ~tm = [double[]]@([double]~Matches[1],[double]~Matches[2],[double]~Matches[3],[double]~Matches[4],[double]~Matches[5],[double]~Matches[6]); continue }")
    _figset_fput_ps(fh, "    if (~inBT -and ~l -match '^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+T[dD]~') {")
    _figset_fput_ps(fh, "      ~tx=[double]~Matches[1]; ~ty=[double]~Matches[2]")
    _figset_fput_ps(fh, "      ~tm[4] += ~tx*~tm[0] + ~ty*~tm[2]; ~tm[5] += ~tx*~tm[1] + ~ty*~tm[3]; continue }")
    _figset_fput_ps(fh, "    ~dec = ~null")
    _figset_fput_ps(fh, "    if (~inBT -and ~l -match '^<([0-9A-Fa-f]+)>\s+Tj~') {")
    _figset_fput_ps(fh, "      ~hx = ~Matches[1]; ~csb = New-Object System.Text.StringBuilder")
    _figset_fput_ps(fh, "      for (~i = 0; ~i + 3 -lt ~hx.Length; ~i += 4) { [void]~csb.Append([char][Convert]::ToInt32(~hx.Substring(~i,4),16)) }")
    _figset_fput_ps(fh, "      ~dec = ~csb.ToString()")
    _figset_fput_ps(fh, "    } elseif (~inBT -and ~l -match '^\((.*)\)\s+Tj~') {")
    _figset_fput_ps(fh, "      ~rawS = ~Matches[1] -replace '\\\(', '(' -replace '\\\)', ')' -replace '\\\\', '\'")
    _figset_fput_ps(fh, "      ~dec = [regex]::Replace(~rawS, '\\([0-7]{3})', { param(~m2) [char][Convert]::ToInt32(~m2.Groups[1].Value, 8) })")
    _figset_fput_ps(fh, "    } elseif (~inBT -and ~l -match '^\[(.*)\]\s+TJ~') {")
    _figset_fput_ps(fh, "      ~csb = New-Object System.Text.StringBuilder")
    _figset_fput_ps(fh, "      foreach (~tm2 in [regex]::Matches(~Matches[1], '\(([^)]*)\)|<([0-9A-Fa-f]{4,})>')) {")
    _figset_fput_ps(fh, "        if (~tm2.Groups[1].Success) { ~rawS = ~tm2.Groups[1].Value -replace '\\\(', '(' -replace '\\\)', ')'; [void]~csb.Append([regex]::Replace(~rawS, '\\([0-7]{3})', { param(~m3) [char][Convert]::ToInt32(~m3.Groups[1].Value, 8) })) }")
    _figset_fput_ps(fh, "        elseif (~tm2.Groups[2].Success) { ~hx=~tm2.Groups[2].Value; for (~i=0; ~i+3 -lt ~hx.Length; ~i+=4) { [void]~csb.Append([char][Convert]::ToInt32(~hx.Substring(~i,4),16)) } }")
    _figset_fput_ps(fh, "      }")
    _figset_fput_ps(fh, "      ~dec = ~csb.ToString()")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "    if (~null -ne ~dec -and ~tf -gt 0) {")
    _figset_fput_ps(fh, "      ~vx = ~tm[0]*~ctm[0] + ~tm[1]*~ctm[2]; ~vy = ~tm[0]*~ctm[1] + ~tm[1]*~ctm[3]")
    _figset_fput_ps(fh, "      ~vyx = ~tm[2]*~ctm[0] + ~tm[3]*~ctm[2]; ~vyy = ~tm[2]*~ctm[1] + ~tm[3]*~ctm[3]")
    _figset_fput_ps(fh, "      ~vlen = [Math]::Sqrt(~vx*~vx + ~vy*~vy); ~ulen = [Math]::Sqrt(~vyx*~vyx + ~vyy*~vyy)")
    _figset_fput_ps(fh, "      ~pt = ~tf * ~ulen")
    _figset_fput_ps(fh, "      if (~pt -gt 0.1 -and ~vlen -gt 1e-9 -and ~ulen -gt 1e-9) {")
    _figset_fput_ps(fh, "        ~px = ~tm[4]*~ctm[0] + ~tm[5]*~ctm[2] + ~ctm[4]")
    _figset_fput_ps(fh, "        ~py = ~tm[4]*~ctm[1] + ~tm[5]*~ctm[3] + ~ctm[5]")
    _figset_fput_ps(fh, "        ~nCjk = ([regex]::Matches(~dec, '[\u4E00-\u9FFF\u3400-\u4DBF\u3000-\u303F\uFF00-\uFFEF]')).Count")
    _figset_fput_ps(fh, "        ~wEst = (~nCjk * 0.96 + (~dec.Length - ~nCjk) * 0.48) * ~pt")
    _figset_fput_ps(fh, "        ~ux = ~vx / ~vlen; ~uy = ~vy / ~vlen")
    _figset_fput_ps(fh, "        ~nx = ~vyx / ~ulen; ~ny = ~vyy / ~ulen")
    _figset_fput_ps(fh, "        if (~dec.Trim().Length -gt 0) {")
    _figset_fput_ps(fh, "          ~bf = if (~fAlias.ContainsKey(~curF)) { ~fAlias[~curF] } else { ~curF }")
    _figset_fput_ps(fh, "          ~isRot = ([Math]::Abs(~uy) -gt 0.09)")
    _figset_fput_ps(fh, "          ~yd = -0.15 * ~pt; ~ya = 0.72 * ~pt")
    _figset_fput_ps(fh, "          ~xs = @((~px+~nx*~yd),(~px+~ux*~wEst+~nx*~yd),(~px+~nx*~ya),(~px+~ux*~wEst+~nx*~ya))")
    _figset_fput_ps(fh, "          ~ys = @((~py+~ny*~yd),(~py+~uy*~wEst+~ny*~yd),(~py+~ny*~ya),(~py+~uy*~wEst+~ny*~ya))")
    _figset_fput_ps(fh, "          ~x0 = (~xs | Measure-Object -Minimum).Minimum; ~x1 = (~xs | Measure-Object -Maximum).Maximum")
    _figset_fput_ps(fh, "          ~y0 = (~ys | Measure-Object -Minimum).Minimum; ~y1 = (~ys | Measure-Object -Maximum).Maximum")
    _figset_fput_ps(fh, "          [void]~spans.Add(@{ Font=~bf; Pt=~pt; X=~px; Y=~py; XEnd=(~px+~ux*~wEst); X0=~x0; X1=~x1; Y0=~y0; Y1=~y1; IsRot=~isRot; Text=~dec; HasCjk=(~nCjk -gt 0); IsScr=~false })")
    _figset_fput_ps(fh, "        }")
    _figset_fput_ps(fh, "        ~tm[4] += (~wEst / ~vlen) * ~tm[0]; ~tm[5] += (~wEst / ~vlen) * ~tm[1]")
    _figset_fput_ps(fh, "      }")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "  }")
}

void _figset_ps1_part3(real scalar fh)
{
    _figset_fput_ps(fh, "  ~nsp = ~spans.Count")
    _figset_fput_ps(fh, "  if (~nsp -le 0) { [System.IO.File]::WriteAllLines(~o, @('0', 'no non-empty text spans found in PDF content stream'), ~utf8); exit 0 }")
    _figset_fput_ps(fh, "  for (~i = 0; ~i -lt ~nsp; ~i++) {")
    _figset_fput_ps(fh, "    ~a = ~spans[~i]; if (~a.IsRot) { continue }")
    _figset_fput_ps(fh, "    ~at = ~a.Text.Trim(); if (~at.Length -lt 1 -or ~at.Length -gt 3) { continue }")
    _figset_fput_ps(fh, "    for (~j = 0; ~j -lt ~nsp; ~j++) {")
    _figset_fput_ps(fh, "      if (~i -eq ~j) { continue }")
    _figset_fput_ps(fh, "      ~b = ~spans[~j]; if (~b.IsRot -or ~b.Pt -le 0) { continue }")
    _figset_fput_ps(fh, "      ~rat = ~a.Pt / ~b.Pt; if (~rat -lt 0.48 -or ~rat -gt 0.78) { continue }")
    _figset_fput_ps(fh, "      ~dy = [Math]::Abs(~a.Y - ~b.Y); if (~dy -lt 0.15*~b.Pt -or ~dy -gt 0.85*~b.Pt) { continue }")
    _figset_fput_ps(fh, "      ~gap = ~a.X - ~b.XEnd")
    _figset_fput_ps(fh, "      if (~a.X -ge ~b.X -and ~gap -ge -0.50*~b.Pt -and ~gap -le 0.65*~b.Pt) { ~a.IsScr = ~true; break }")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "  }")
    _figset_fput_ps(fh, "  ~rawMin = 1e9; ~bodyMin = 1e9; ~scrMin = 1e9; ~maxPt = 0.0")
    _figset_fput_ps(fh, "  ~bodyFont = ''; ~bodyTxt = ''; ~scrTxt = ''")
    _figset_fput_ps(fh, "  ~cjkMap = @{}; ~clips = New-Object System.Collections.ArrayList")
    _figset_fput_ps(fh, "  foreach (~sp in ~spans) {")
    _figset_fput_ps(fh, "    if (~sp.Pt -lt ~rawMin) { ~rawMin = ~sp.Pt }")
    _figset_fput_ps(fh, "    if (~sp.Pt -gt ~maxPt) { ~maxPt = ~sp.Pt }")
    _figset_fput_ps(fh, "    if (~sp.IsScr) {")
    _figset_fput_ps(fh, "      if (~sp.Pt -lt ~scrMin) { ~scrMin = ~sp.Pt; ~scrTxt = San ~sp.Text 16 }")
    _figset_fput_ps(fh, "    } else {")
    _figset_fput_ps(fh, "      if (~sp.Pt -lt ~bodyMin) { ~bodyMin = ~sp.Pt; ~bodyFont = San ~sp.Font 32; ~bodyTxt = San ~sp.Text 28 }")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "    if (~sp.HasCjk) {")
    _figset_fput_ps(fh, "      ~fam = (~sp.Font -replace '[,-](Bold|Italic|Oblique|Regular|Reg).*', '').Trim()")
    _figset_fput_ps(fh, "      if (-not ~cjkMap.ContainsKey(~fam)) { ~cjkMap[~fam] = New-Object System.Collections.ArrayList }")
    _figset_fput_ps(fh, "      [void]~cjkMap[~fam].Add((San ~sp.Text 18))")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "    if (~hasMB) {")
    _figset_fput_ps(fh, "      ~ed = ''; ~ov = 0.0")
    _figset_fput_ps(fh, "      if (~sp.X0 -lt (~mbX0 - 0.5)) { ~ed = 'L'; ~ov = [Math]::Round(~sp.X0 - ~mbX0, 1) }")
    _figset_fput_ps(fh, "      elseif (~sp.X1 -gt (~mbX1 + 0.5)) { ~ed = 'R'; ~ov = [Math]::Round(~sp.X1 - ~mbX1, 1) }")
    _figset_fput_ps(fh, "      elseif (~sp.Y0 -lt (~mbY0 - 0.5)) { ~ed = 'B'; ~ov = [Math]::Round(~sp.Y0 - ~mbY0, 1) }")
    _figset_fput_ps(fh, "      elseif (~sp.Y1 -gt (~mbY1 + 0.5)) { ~ed = 'T'; ~ov = [Math]::Round(~sp.Y1 - ~mbY1, 1) }")
    _figset_fput_ps(fh, "      if (~ed -ne '') { [void]~clips.Add(('[' + ~ed + ':' + ~ov.ToString([System.Globalization.CultureInfo]::InvariantCulture) + 'pt] ' + (San ~sp.Text 16))) }")
    _figset_fput_ps(fh, "    }")
    _figset_fput_ps(fh, "  }")
    _figset_fput_ps(fh, "  if (~bodyMin -ge 1e8) { ~bodyMin = ~rawMin }")
    _figset_fput_ps(fh, "  ~cjkSplit = 0; ~cjkFonts = ''; ~cjkSamps = ''")
    _figset_fput_ps(fh, "  if (~cjkMap.Count -ge 2) {")
    _figset_fput_ps(fh, "    ~cjkSplit = 1")
    _figset_fput_ps(fh, "    ~fams = @(~cjkMap.Keys | Sort-Object)")
    _figset_fput_ps(fh, "    ~cjkFonts = ~fams -join ', '")
    _figset_fput_ps(fh, "    ~fb = ~fams | Where-Object { ~_ -match 'DengXian|YaHei|SimHei|Agency' } | Select-Object -First 1")
    _figset_fput_ps(fh, "    if (-not ~fb) { ~fb = (~fams | Sort-Object { ~cjkMap[~_].Count } | Select-Object -First 1) }")
    _figset_fput_ps(fh, "    ~cjkSamps = (@(~cjkMap[~fb] | Select-Object -Unique -First 3) -join ' | ')")
    _figset_fput_ps(fh, "  }")
    _figset_fput_ps(fh, "  ~clipCnt = ~clips.Count")
    _figset_fput_ps(fh, "  ~clipSamps = if (~clipCnt -gt 0) { (@(~clips | Select-Object -Unique -First 3) -join ' | ') } else { '' }")
    _figset_fput_ps(fh, "  ~inv = [System.Globalization.CultureInfo]::InvariantCulture")
    _figset_fput_ps(fh, "  ~scrOut = if (~scrMin -lt 1e8) { ([Math]::Round(~scrMin,4)).ToString(~inv) } else { '.' }")
    _figset_fput_ps(fh, "  ~outLines = @('1', ([Math]::Round(~bodyMin,4)).ToString(~inv), ([Math]::Round(~maxPt,4)).ToString(~inv), ~nsp.ToString(), ([Math]::Round(~rawMin,4)).ToString(~inv), ~bodyFont, ~bodyTxt, ~scrOut, ~scrTxt, ~cjkSplit.ToString(), ~cjkFonts, ~cjkSamps, ~clipCnt.ToString(), ~clipSamps)")
    _figset_fput_ps(fh, "  [System.IO.File]::WriteAllLines(~o, ~outLines, ~utf8)")
    _figset_fput_ps(fh, "} catch {")
    _figset_fput_ps(fh, "  [System.IO.File]::WriteAllLines(~o, @('0', ~_.Exception.Message), ~utf8)")
    _figset_fput_ps(fh, "}")
}

void _figset_write_pdf_fs_ps1(string scalar ps1)
{
    real scalar fh
    fh = fopen(ps1, "w")
    _figset_ps1_part1(fh)
    _figset_ps1_part2(fh)
    _figset_ps1_part3(fh)
    fclose(fh)
}

void _figset_read_pdf_fs_out(string scalar outpath)
{
    real scalar fh, ok, i
    string colvector ls
    string scalar ln

    st_local("pdf_fs_ok", "0")
    st_local("pdf_min_pt", ".")
    st_local("pdf_raw_min_pt", ".")
    st_local("pdf_max_pt", ".")
    st_local("pdf_nspans", "0")
    st_local("pdf_min_font", "")
    st_local("pdf_min_text", "")
    st_local("pdf_script_pt", ".")
    st_local("pdf_script_text", "")
    st_local("pdf_cjk_split", ".")
    st_local("pdf_cjk_fonts", "")
    st_local("pdf_cjk_samples", "")
    st_local("pdf_clip_cnt", ".")
    st_local("pdf_clip_samples", "")
    st_local("pdf_fs_reason", "")

    fh = _fopen(outpath, "r")
    if (fh < 0) {
        st_local("pdf_fs_reason", "Windows .NET PDF stream helper did not produce output")
        return
    }
    ls = J(14, 1, "")
    for (i = 1; i <= 14; i++) {
        ln = fget(fh)
        if (rows(ln) == 0) break
        ls[i] = strtrim(subinstr(ln, char(13), "", .))
    }
    fclose(fh)

    if (ls[1] == "") return
    ok = strtoreal(ls[1])
    if (ok == 1 & ls[2] != "" & ls[3] != "" & ls[4] != "") {
        st_local("pdf_fs_ok", "1")
        st_local("pdf_min_pt", ls[2])
        st_local("pdf_max_pt", ls[3])
        st_local("pdf_nspans", ls[4])
        st_local("pdf_raw_min_pt", (ls[5] != "" ? ls[5] : ls[2]))
        st_local("pdf_min_font", ls[6])
        st_local("pdf_min_text", ls[7])
        st_local("pdf_script_pt", (ls[8] != "" ? ls[8] : "."))
        st_local("pdf_script_text", ls[9])
        st_local("pdf_cjk_split", (ls[10] != "" ? ls[10] : "0"))
        st_local("pdf_cjk_fonts", ls[11])
        st_local("pdf_cjk_samples", ls[12])
        st_local("pdf_clip_cnt", (ls[13] != "" ? ls[13] : "0"))
        st_local("pdf_clip_samples", ls[14])
    }
    else if (ls[2] != "") {
        st_local("pdf_fs_reason", ls[2])
    }
}

end
