* =============================================================================
* test_v250_stage3.do — Isolated Stage 3 Verification Suite for AP-28 (T5/T6)
* Verifies:
*   1. Superscript/subscript separation (body_min_pt vs script_min_pt) & attribution
*   2. Isolated small bar value (49.7) NOT misclassified as super/subscript
*   3. CJK ideograph-level font split (separates real DengXian CJK vs Base-14 symbols)
*   4. Upscaling scenario notice (compact 4.45in @ 160mm -> is_upscaling=1)
*   5. Edge-clipping detection (left angled clip + right text() clip; 0 false pos on clean)
*   6. Non-Windows / no-stream honest unchecked degradation
*   7. Compact PDF /Font<</F1 5 0 R/F2 6 0 R>> zero-space regex parser
* =============================================================================
version 16.0
clear all
set more off
set graphics off

adopath ++ "D:/GitHub/stata-acadpub/f"
adopath ++ "D:/GitHub/stata-acadpub/s"

local outdir "D:/GitHub/stata-acadpub/tests/out/v25_stage3"
capture mkdir "D:/GitHub/stata-acadpub/tests/out"
capture mkdir "`outdir'"

global S3_PASS = 0
global S3_FAIL = 0
capture program drop _s3_assert
program define _s3_assert
    args cond msg
    if `cond' {
        global S3_PASS = $S3_PASS + 1
        di as result "  [PASS] `msg'"
    }
    else {
        global S3_FAIL = $S3_FAIL + 1
        di as error  "  [FAIL] `msg'"
    }
end

local host_scheme "`c(scheme)'"
quietly graph set pdf
local host_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local host_svg_ff `"`r(fontface)'"'

di as text "{hline 72}"
di as result "Stage 3 Test Suite (AP-28: figset check Diagnostics Upgrade)"
di as text "{hline 72}"

* =============================================================================
* TEST 1: s5d-style chart (R{sup:2} script separation + Base-14 symbols + right clip)
* =============================================================================
di as text _n "--- Test 1: Superscript separation, Base-14 symbol filter & right text() clip ---"
sysuse auto, clear
keep in 1/24
figset, preset(journal_cn)

* 1a. Clean version (no clipped text, WITH R{sup:2} and Base-14 symbols tau, x, en-dash)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("基准模型估计结果（τ × 10，2010–2023）") ///
    xtitle("百公里油耗 x") ytitle("全要素生产率 y") ///
    ylabel(0(5000)15000, format(%9.0fc)) ///
    legend(label(1 "处理组（2015–2018）") label(2 "对照组（2019–2023）")) ///
    note("注：样本涵盖 2010–2023 年，包含行业与年份固定效应，模型拟合优度 R{sup:2} = 0.64。") ///
    name(g_t1_clean, replace)
figset polish g_t1_clean
figset export g_t1_clean using "`outdir'/s3_t1_clean", formats(png pdf gph) replace
figset check g_t1_clean using "`outdir'/s3_t1_clean", printwidth(160) minfontsize(7)

local t1_stat   "`r(status)'"
local t1_warn   "`r(warning_items)'"
local t1_bmin   = r(pdf_min_font_pt)
local t1_rmin   = r(pdf_raw_min_font_pt)
local t1_smin   = r(pdf_script_min_font_pt)
local t1_scb    = r(scaled_min_font_pt)
local t1_mfnt   `"`r(pdf_min_font_name)'"'
local t1_mtxt   `"`r(pdf_min_font_text)'"'
local t1_stxt   `"`r(pdf_script_min_text)'"'
local t1_cjk    = r(pdf_cjk_split)
local t1_clip   = r(pdf_clipped_count)
di as text "  [MEASURE] T1a clean: body=`t1_bmin' (@160mm=`t1_scb') font=`t1_mfnt' txt=`t1_mtxt' | script=`t1_smin' (`t1_stxt') | raw=`t1_rmin' | cjk=`t1_cjk' | clip=`t1_clip'"
_s3_assert `=("`t1_stat'" == "ok" & strpos("`t1_warn'", "min_font_size") == 0)' "AP-28 T1a: R{sup:2} superscript excluded from body min_font_size -> status=ok"
_s3_assert `=(`t1_bmin' >= 7.0 & `t1_scb' >= 7.0 & `t1_smin' < 5.5 & `t1_rmin' < 5.5 & "`t1_stxt'" == "2")' "AP-28 T1a: body_min (`t1_bmin'pt) and script_min (`t1_smin'pt '2') cleanly separated"
_s3_assert `=(`"`t1_mfnt'"' != "" & `"`t1_mtxt'"' != "")' "AP-28 T1a: min font object attribution populated (`t1_mfnt': `t1_mtxt')"
_s3_assert `=(`t1_cjk' == 0 & strpos("`t1_warn'", "pdf_cjk_font_split") == 0)' "AP-28 T1a: Base-14 symbols (τ, ×, –) do NOT trigger false pdf_cjk_font_split"
_s3_assert `=(`t1_clip' == 0 & strpos("`t1_warn'", "pdf_text_clipped") == 0)' "AP-28 T1a: clean chart produces ZERO false pdf_text_clipped warnings"

* 1b. Right-edge clipped text() version (reproduces s5d clipping!)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("右边界注释裁切检测试例") ///
    xtitle("百公里油耗 x") ytitle("全要素生产率 y") ///
    text(13500 28.5 "高生产率离群区间（N=6, p<0.01）", placement(e)) ///
    legend(label(1 "处理组") label(2 "对照组")) ///
    name(g_t1_rclip, replace)
figset polish g_t1_rclip
figset export g_t1_rclip using "`outdir'/s3_t1_rclip", formats(png pdf gph) replace
figset check g_t1_rclip using "`outdir'/s3_t1_rclip", printwidth(160) minfontsize(7)
local t1b_warn "`r(warning_items)'"
local t1b_clip = r(pdf_clipped_count)
local t1b_csmp `"`r(pdf_clipped_samples)'"'
di as text "  [MEASURE] T1b rclip: clip_cnt=`t1b_clip' samples=[`t1b_csmp']"
_s3_assert `=(`t1b_clip' >= 1 & strpos("`t1b_warn'", "pdf_text_clipped") > 0 & strpos(`"`t1b_csmp'"', "[R:") > 0)' "AP-28 T1b: right-edge text() overhang accurately detected ([R:...])"

* =============================================================================
* TEST 2: s5a-style vertical bar (isolated 49.7 body min + left clip + CJK split)
* =============================================================================
di as text _n "--- Test 2: Isolated bar label (49.7), left angled clip & CJK font split ---"
clear
input grp v1 v2
1 49.7 42.1
2 54.3 46.8
3 43.2 38.5
4 39.6 34.2
5 36.1 31.4
end
label define s5a_lbl ///
    1 "长三角一体化高质量发展核心示范区" ///
    2 "粤港澳大湾区科技创新协同试点片区" ///
    3 "京津冀协同发展重点产业承接示范区" ///
    4 "成渝地区双城经济圈先进制造试验区" ///
    5 "西部陆海新通道重点开放枢纽承载区"
label values grp s5a_lbl

figset, style(wide) palette(cblind) font(simsun_times) mathitalic
graph bar (asis) v1 v2, over(grp, label(angle(45))) ///
    blabel(bar, size(vsmall) format(%4.1f)) ///
    title("斜排长中文标签与孤立小柱值检验（s5a 类）") ///
    ytitle("综合评价指数") ///
    legend(label(1 "基准期") label(2 "评估期")) ///
    name(g_t2_s5a, replace)
figset polish g_t2_s5a
figset export g_t2_s5a using "`outdir'/s3_t2_s5a", formats(png pdf gph) replace
figset check g_t2_s5a using "`outdir'/s3_t2_s5a", printwidth(160) minfontsize(7)

local t2_warn  "`r(warning_items)'"
local t2_bmin  = r(pdf_min_font_pt)
local t2_scb   = r(scaled_min_font_pt)
local t2_cjk   = r(pdf_cjk_split)
local t2_cjks  `"`r(pdf_cjk_split_samples)'"'
local t2_clip  = r(pdf_clipped_count)
local t2_csmp  `"`r(pdf_clipped_samples)'"'
di as text "  [MEASURE] T2 s5a: body_min=`t2_bmin' (@160mm=`t2_scb') | cjk_split=`t2_cjk' [`t2_cjks'] | clip=`t2_clip' [`t2_csmp']"
_s3_assert `=(`t2_bmin' < 5.5 & strpos("`t2_warn'", "min_font_size") > 0)' "AP-28 T2: isolated small bar value (49.7) stays in body_min (`t2_bmin'pt), NOT misclassified as script"
_s3_assert `=(`t2_cjk' == 1 & strpos("`t2_warn'", "pdf_cjk_font_split") > 0 & `"`t2_cjks'"' != "")' "AP-28 T2: real CJK font split (SimSun vs DengXian) detected with fallback samples"
_s3_assert `=(`t2_clip' >= 1 & strpos("`t2_warn'", "pdf_text_clipped") > 0 & strpos(`"`t2_csmp'"', "[L:") > 0)' "AP-28 T2: left-edge angled label clipping accurately detected ([L:...])"

* Resolve CJK split on horizontal bar via fontscope(labels) -> pdf_cjk_font_split MUST disappear!
graph hbar (asis) v1 v2, over(grp) blabel(bar, format(%4.1f)) yscale(range(0 68)) ///
    title("开启 fontscope(labels) 后消除 CJK 分裂") ytitle("综合评价指数") ///
    legend(label(1 "基准期") label(2 "评估期")) name(g_t2_clean, replace)
figset polish g_t2_clean, fontscope(labels)
figset export g_t2_clean using "`outdir'/s3_t2_clean", formats(png pdf gph) replace
figset check g_t2_clean using "`outdir'/s3_t2_clean", printwidth(160) minfontsize(7)
_s3_assert `=(r(pdf_cjk_split) == 0 & strpos("`r(warning_items)'", "pdf_cjk_font_split") == 0 & r(pdf_clipped_count) == 0)' "AP-28 T2b: fontscope(labels) clears pdf_cjk_font_split (0 split, 0 clip)"

* =============================================================================
* TEST 3: s5c compact upscaling scenario notice (4.45in @ 160mm vs @ 113mm)
* =============================================================================
di as text _n "--- Test 3: Upscaling scenario notice (compact 4.45in @ 160mm vs 113mm) ---"
sysuse auto, clear
figset, style(compact) palette(classic) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(300)
twoway (scatter price mpg if foreign==0) (scatter price mpg if foreign==1), ///
    title("紧凑单栏图放大情景核查") xtitle("油耗") ytitle("价格") ///
    legend(label(1 "国产车") label(2 "进口车")) name(g_t3_cmp, replace)
figset polish g_t3_cmp
figset export g_t3_cmp using "`outdir'/s3_t3_compact", formats(png pdf gph) dpi(300) replace

figset check g_t3_cmp using "`outdir'/s3_t3_compact", printwidth(160) minfontsize(7)
local t3_up160 = r(is_upscaling)
local t3_sf160 = r(scale_factor)
_s3_assert `=(`t3_up160' == 1 & `t3_sf160' > 1.40)' "AP-28 T3a: compact 4.45in @ 160mm explicitly flags upscaling (`=string(`t3_sf160',"%5.3f")'x)"

figset check g_t3_cmp using "`outdir'/s3_t3_compact", printwidth(113) minfontsize(7)
local t3_up113 = r(is_upscaling)
local t3_w113  "`r(warning_items)'"
_s3_assert `=(`t3_up113' == 0 & strpos("`t3_w113'", "png_low_print_dpi") == 0 & "`r(status)'" == "ok")' "AP-28 T3b: compact 4.45in @ actual printwidth(113) clears upscaling & passes ok"

* =============================================================================
* TEST 4: Non-Windows / unavailable stream degradation (honest unchecked)
* =============================================================================
di as text _n "--- Test 4: Non-Windows / no-stream honest unchecked degradation ---"
global FIGSET_TEST_NO_PDF_STREAM "1"
figset check g_t2_s5a using "`outdir'/s3_t2_s5a", printwidth(160) minfontsize(7)
global FIGSET_TEST_NO_PDF_STREAM ""
_s3_assert `=("`r(status)'" == "unchecked" & r(n_unchecked) == 1 & "`r(unchecked_items)'" == "pdf_min_font_size" & r(n_pdf_fonts_embedded) >= 2)' "AP-28 T4: no-stream mode reports honest unchecked (never fake ok) while keeping pure-Mata metadata"

* =============================================================================
* TEST 5: Compact /Font<</F1 5 0 R/F2 6 0 R>> zero-space regex hardening
* =============================================================================
di as text _n "--- Test 5: Compact /Font zero-space PDF dictionary parsing ---"
local syn_pdf "`outdir'/s3_t5_compact_font.pdf"
tempname fh
file open `fh' using "`syn_pdf'", write replace
file write `fh' "%PDF-1.4" _n
file write `fh' "1 0 obj" _n
file write `fh' "<< /Type /Catalog /Pages 2 0 R >>" _n
file write `fh' "endobj" _n
file write `fh' "2 0 obj" _n
file write `fh' "<< /Type /Pages /Kids [3 0 R] /Count 1 >>" _n
file write `fh' "endobj" _n
file write `fh' "3 0 obj" _n
file write `fh' "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 400 250] /Resources << /Font<</F1 5 0 R/F2 6 0 R>> >> >>" _n
file write `fh' "endobj" _n
file write `fh' "5 0 obj" _n
file write `fh' "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>" _n
file write `fh' "endobj" _n
file write `fh' "6 0 obj" _n
file write `fh' "<< /Type /Font /Subtype /Type1 /BaseFont /Times-Roman >>" _n
file write `fh' "endobj" _n
file write `fh' "%%EOF" _n
file close `fh'

global FIGSET_TEST_NO_PDF_STREAM "1"
figset check using "`outdir'/s3_t5_compact_font"
global FIGSET_TEST_NO_PDF_STREAM ""
local t5_unemb "`r(pdf_fonts_unembedded)'"
local t5_nu = r(n_pdf_fonts_unembedded)
_s3_assert `=(`t5_nu' == 2 & strpos("`t5_unemb'", "Helvetica") > 0 & strpos("`t5_unemb'", "Times-Roman") > 0)' "AP-28 T5: compact /Font<</F1 5 0 R/F2 6 0 R>> parsed both fonts (`t5_unemb')"
capture erase "`syn_pdf'"

* =============================================================================
* Hygiene check
* =============================================================================
figset restore
graph drop _all
quietly graph set pdf
local end_pdf_ff `"`r(fontface)'"'
quietly graph set svg
local end_svg_ff `"`r(fontface)'"'
_s3_assert `=("`c(scheme)'" == "`host_scheme'" & `"`end_pdf_ff'"' == `"`host_pdf_ff'"' & `"`end_svg_ff'"' == `"`host_svg_ff'"')' "Hygiene: host scheme & device fonts completely untouched"

di as text "{hline 72}"
di as result "Stage 3 (AP-28) Summary: PASS=$S3_PASS  FAIL=$S3_FAIL"
di as text "{hline 72}"
local nf = $S3_FAIL
global S3_PASS ""
global S3_FAIL ""
if `nf' > 0 {
    di as error "STAGE 3 (AP-28) TEST SUITE FAILED (`nf' failures)."
    exit 9
}
di as result "STAGE 3 (AP-28) TEST SUITE ALL PASSED."
