*! test_t1_text_integrity.do — T1 & AP-01 multi-line, author-format, idempotency, rollback & GPH verification
* Pure Stata + Mata; zero external downloads. Exits non-zero on any assertion failure.

version 16.0
clear all
set more off
set seed 20261216

capture mkdir "tests/out"
capture mkdir "tests/out/t1"
capture mkdir "tests/out/t1/cache"

adopath ++ "f"
adopath ++ "s"
discard

program define _t1_assert
    args ok msg
    if "`ok'" != "1" {
        di as error `"  [FAIL] `msg'"'
        exit 9
    }
    di as result `"  [PASS] `msg'"'
end

mata:
string scalar t1_strip_smcl(string scalar s)
{
    string scalar out, ch, rest, tag
    real scalar n, i, colp, closep, top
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
                closep = strpos(rest, "}")
                if (closep > 1) {
                    out = out + "?"
                    i = i + 1 + closep
                    continue
                }
            }
            colp = strpos(rest, ":")
            if (colp > 1) {
                tag = substr(rest, 1, colp - 1)
                if (tag == "sup" | tag == "superscript" | tag == "sub" | tag == "subscript" | strpos(tag, "fontface") == 1 | tag == "bf" | tag == "it" | tag == "sf" | tag == "rm" | tag == "ul" | tag == "stSans" | tag == "stSerif" | tag == "stMono" | tag == "stSymbol") {
                    keep_stack = (keep_stack, 0)
                    i = i + 1 + colp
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
end

di as text _n "================================================================"
di as result "T1: Multi-Line Text, Author Formats, Idempotency, Rollback & GPH"
di as text "Stata " c(stata_version) " | OS=" c(os) " | Seed=20261216"
di as text "================================================================"

* Use isolated cache root inside tests/out/t1
global FIGSET_CACHE_ROOT "tests/out/t1/cache"

* -----------------------------------------------------------------------------
* T1.1 Core audit snippet (multi-line title, subtitle with (a) DID tau(x),
*      multi-line note with manual {it:x} & R{sup:2}, CJK legend)
* -----------------------------------------------------------------------------
di as text _n "--- T1.1 Core multi-line + 1st vs 2nd polish idempotency + GPH reload ---"
sysuse auto, clear
figset, style(wide) palette(classic)

twoway (scatter price mpg if foreign == 0) ///
       (scatter price mpg if foreign == 1), ///
       title("汽车价格与燃油效率" "1978 年样本") ///
       subtitle("(a) DID 与 τ(x)") ///
       note("数据来自 Stata auto" "单位为美元，保留 {it:x} 与 R{sup:2}") ///
       legend(order(1 "国产车" 2 "进口车")) name(ap_text, replace)

local pre_tn = `.ap_text.title.text.arrnels'
local pre_nn = `.ap_text.note.text.arrnels'
_t1_assert `=(`pre_tn' == 2)' "T1.1 pre-polish title has 2 lines"
_t1_assert `=(`pre_nn' == 2)' "T1.1 pre-polish note has 2 lines"

* First polish
figset, polish name(ap_text) font(simsun_times) mathitalic
_t1_assert `=(r(n_failed) == 0)' "T1.1 1st polish r(n_failed)==0"
local rgr `"`r(graph)'"'
_t1_assert `=(`"`rgr'"' == "ap_text")' "T1.1 1st polish r(graph)==ap_text"

local t1_n  = `.ap_text.title.text.arrnels'
local t1_l1 `"`.ap_text.title.text[1]'"'
local t1_l2 `"`.ap_text.title.text[2]'"'
local s1_l1 `"`.ap_text.subtitle.text[1]'"'
local n1_n  = `.ap_text.note.text.arrnels'
local n1_l1 `"`.ap_text.note.text[1]'"'
local n1_l2 `"`.ap_text.note.text[2]'"'
local g1_l1 `"`.ap_text.legend.plotregion1.label[1].text[1]'"'
local g1_l2 `"`.ap_text.legend.plotregion1.label[2].text[1]'"'

_t1_assert `=(`t1_n' == 2)' "T1.1 1st polish preserves 2-line title"
_t1_assert `=(`n1_n' == 2)' "T1.1 1st polish preserves 2-line note"
_t1_assert `=(strpos(`"`t1_l1'"', "汽车价格与燃油效率") > 0)' "T1.1 title line 1 text intact"
_t1_assert `=(strpos(`"`t1_l2'"', "1978") > 0 & strpos(`"`t1_l2'"', "年样本") > 0)' "T1.1 title line 2 text intact"
_t1_assert `=(strpos(`"`s1_l1'"', "(a) DID") > 0 & strpos(`"`s1_l1'"', "{it:τ}") > 0 & strpos(`"`s1_l1'"', "{it:x}") > 0)' "T1.1 subtitle keeps (a) DID upright & italicizes tau, x"
_t1_assert `=(strpos(`"`n1_l1'"', "数据来自") > 0 & strpos(`"`n1_l1'"', "Stata auto") > 0)' "T1.1 note line 1 intact"
_t1_assert `=(strpos(`"`n1_l2'"', "{it:x}") > 0 & strpos(`"`n1_l2'"', "{sup:2}") > 0)' "T1.1 note line 2 preserves manual {it:x} and {sup:2}"

* Verify stripped visible characters match original exactly
mata:
st_local("vis_t1", t1_strip_smcl(st_local("t1_l1")))
st_local("vis_t2", t1_strip_smcl(st_local("t1_l2")))
st_local("vis_s1", t1_strip_smcl(st_local("s1_l1")))
st_local("vis_n1", t1_strip_smcl(st_local("n1_l1")))
st_local("vis_n2", t1_strip_smcl(st_local("n1_l2")))
end
_t1_assert `=(`"`vis_t1'"' == "汽车价格与燃油效率")' "T1.1 stripped title line 1 matches original"
_t1_assert `=(`"`vis_t2'"' == "1978 年样本")' "T1.1 stripped title line 2 matches original"
_t1_assert `=(`"`vis_s1'"' == "(a) DID 与 τ(x)")' "T1.1 stripped subtitle matches original"
_t1_assert `=(`"`vis_n1'"' == "数据来自 Stata auto")' "T1.1 stripped note line 1 matches original"
_t1_assert `=(`"`vis_n2'"' == "单位为美元，保留 x 与 R2")' "T1.1 stripped note line 2 matches original"

* Second polish (must be bit-for-bit idempotent!)
figset, polish name(ap_text)
_t1_assert `=(r(n_failed) == 0)' "T1.1 2nd polish r(n_failed)==0"
local t2_n  = `.ap_text.title.text.arrnels'
local t2_l1 `"`.ap_text.title.text[1]'"'
local t2_l2 `"`.ap_text.title.text[2]'"'
local s2_l1 `"`.ap_text.subtitle.text[1]'"'
local n2_n  = `.ap_text.note.text.arrnels'
local n2_l1 `"`.ap_text.note.text[1]'"'
local n2_l2 `"`.ap_text.note.text[2]'"'
local g2_l1 `"`.ap_text.legend.plotregion1.label[1].text[1]'"'
local g2_l2 `"`.ap_text.legend.plotregion1.label[2].text[1]'"'

_t1_assert `=(`t2_n' == 2)' "T1.1 2nd polish keeps 2-line title"
_t1_assert `=(`"`t2_l1'"' == `"`t1_l1'"')' "T1.1 2nd polish title[1] idempotent"
_t1_assert `=(`"`t2_l2'"' == `"`t1_l2'"')' "T1.1 2nd polish title[2] idempotent"
_t1_assert `=(`"`s2_l1'"' == `"`s1_l1'"')' "T1.1 2nd polish subtitle[1] idempotent"
_t1_assert `=(`n2_n' == 2)' "T1.1 2nd polish keeps 2-line note"
_t1_assert `=(`"`n2_l1'"' == `"`n1_l1'"')' "T1.1 2nd polish note[1] idempotent"
_t1_assert `=(`"`n2_l2'"' == `"`n1_l2'"')' "T1.1 2nd polish note[2] idempotent"
_t1_assert `=(`"`g2_l1'"' == `"`g1_l1'"')' "T1.1 2nd polish legend[1] idempotent"
_t1_assert `=(`"`g2_l2'"' == `"`g1_l2'"')' "T1.1 2nd polish legend[2] idempotent"

* Save GPH, drop, reopen, and verify exact text survives round-trip
quietly graph save ap_text "tests/out/t1/ap_text.gph", replace
graph drop ap_text
quietly graph use "tests/out/t1/ap_text.gph", name(ap_text_reopen, replace)
local rt_n  = `.ap_text_reopen.title.text.arrnels'
local rt_l1 `"`.ap_text_reopen.title.text[1]'"'
local rt_l2 `"`.ap_text_reopen.title.text[2]'"'
local rn_l2 `"`.ap_text_reopen.note.text[2]'"'
_t1_assert `=(`rt_n' == 2)' "T1.1 GPH reload keeps 2-line title"
_t1_assert `=(`"`rt_l1'"' == `"`t1_l1'"')' "T1.1 GPH reload title[1] exact"
_t1_assert `=(`"`rt_l2'"' == `"`t1_l2'"')' "T1.1 GPH reload title[2] exact"
_t1_assert `=(`"`rn_l2'"' == `"`n1_l2'"')' "T1.1 GPH reload note[2] exact"
graph drop ap_text_reopen

* -----------------------------------------------------------------------------
* T1.2 Blank second line, manual {bf:}/{ul:}/{it:}/{fontface Courier:}, multi-line legend
*      with mathitalic OFF (verifies author manual {it:x} survives even under nomathitalic!)
* -----------------------------------------------------------------------------
di as text _n "--- T1.2 Blank line, manual emphasis (nomathitalic), custom font & multi-line legend ---"
twoway (scatter price mpg if foreign == 0) ///
       (scatter price mpg if foreign == 1), ///
       title("主标题首行" " " "主标题第三行") ///
       note("保留 {bf:手工加粗}、{ul:下划线}、{it:x} 与 {fontface Courier:code_x}") ///
       legend(order(1 "国产车" "Domestic" 2 "进口车" "Foreign")) ///
       name(ap_edge, replace)

figset, polish name(ap_edge) font(simsun_times) nomathitalic
_t1_assert `=(r(n_failed) == 0)' "T1.2 1st polish rc==0"
local et_n = `.ap_edge.title.text.arrnels'
local et_2 `"`.ap_edge.title.text[2]'"'
local e_note1 `"`.ap_edge.note.text[1]'"'
_t1_assert `=(`et_n' == 3)' "T1.2 preserves 3 lines incl. blank line 2"
_t1_assert `=(`"`et_2'"' == " ")' "T1.2 line 2 blank space preserved verbatim"
_t1_assert `=(strpos(`"`e_note1'"', "{bf:手工加粗}") > 0)' "T1.2 manual {bf:手工加粗} preserved"
_t1_assert `=(strpos(`"`e_note1'"', "{ul:下划线}") > 0)' "T1.2 manual {ul:下划线} preserved"
_t1_assert `=(strpos(`"`e_note1'"', "{it:x}") > 0)' "T1.2 manual {it:x} preserved even under nomathitalic"
_t1_assert `=(strpos(`"`e_note1'"', "{fontface Courier:code_x}") > 0)' "T1.2 author custom {fontface Courier:code_x} preserved verbatim"

* Multi-line legend
local el1_n = `.ap_edge.legend.plotregion1.label[1].text.arrnels'
local el2_n = `.ap_edge.legend.plotregion1.label[2].text.arrnels'
_t1_assert `=(`el1_n' == 2)' "T1.2 multi-line legend[1] keeps 2 lines"
_t1_assert `=(`el2_n' == 2)' "T1.2 multi-line legend[2] keeps 2 lines"
local el1_1 `"`.ap_edge.legend.plotregion1.label[1].text[1]'"'
local el1_2 `"`.ap_edge.legend.plotregion1.label[1].text[2]'"'

* Second polish idempotency
figset, polish name(ap_edge)
local e2_note1 `"`.ap_edge.note.text[1]'"'
local el1_1b   `"`.ap_edge.legend.plotregion1.label[1].text[1]'"'
local el1_2b   `"`.ap_edge.legend.plotregion1.label[1].text[2]'"'
_t1_assert `=(`"`e2_note1'"' == `"`e_note1'"')' "T1.2 2nd polish note idempotent"
_t1_assert `=(`"`el1_1b'"' == `"`el1_1'"')' "T1.2 2nd polish multi-line legend[1][1] idempotent"
_t1_assert `=(`"`el1_2b'"' == `"`el1_2'"')' "T1.2 2nd polish multi-line legend[1][2] idempotent"
graph drop ap_edge

* -----------------------------------------------------------------------------
* T1.3 Unbalanced braces & unsupported SMCL skipped safely (original intact!)
* -----------------------------------------------------------------------------
di as text _n "--- T1.3 Unbalanced braces & unsupported SMCL safe skip ---"
twoway scatter price mpg, ///
       title("未闭合花括号 {bf:危险标签" "第二行保护") ///
       note("含未知控制符 {space 4} 原样跳过") ///
       name(ap_unsafe, replace)

local orig_ut1 `"`.ap_unsafe.title.text[1]'"'
local orig_ut2 `"`.ap_unsafe.title.text[2]'"'
local orig_un1 `"`.ap_unsafe.note.text[1]'"'

figset, polish name(ap_unsafe) font(simsun_times)
local sk_objs `"`r(skipped_objs)'"'
_t1_assert `=(r(n_failed) == 0)' "T1.3 unsafe SMCL skip is not an error"
local ut_n = `.ap_unsafe.title.text.arrnels'
local ut_1 `"`.ap_unsafe.title.text[1]'"'
local ut_2 `"`.ap_unsafe.title.text[2]'"'
local un_1 `"`.ap_unsafe.note.text[1]'"'
_t1_assert `=(`ut_n' == 2)' "T1.3 unsafe title retains 2 lines"
_t1_assert `=(`"`ut_1'"' == `"`orig_ut1'"')' "T1.3 unsafe title[1] untouched"
_t1_assert `=(`"`ut_2'"' == `"`orig_ut2'"')' "T1.3 unsafe title[2] untouched"
_t1_assert `=(`"`un_1'"' == `"`orig_un1'"')' "T1.3 unsupported SMCL note untouched"
_t1_assert `=(strpos(`"`sk_objs'"', "title") > 0 & strpos(`"`sk_objs'"', "note") > 0)' "T1.3 skipped_objs reports title and note"
graph drop ap_unsafe

* -----------------------------------------------------------------------------
* T1.4 Write-back fault injection -> rollback restores original & blocks export!
* -----------------------------------------------------------------------------
di as text _n "--- T1.4 Write-back failure rollback & export blocking ---"
twoway scatter price mpg, ///
       title("故障注入首行" "故障注入次行" "故障注入第三行") ///
       name(ap_fail, replace)

local fb_orig1 `"`.ap_fail.title.text[1]'"'
local fb_orig2 `"`.ap_fail.title.text[2]'"'
local fb_orig3 `"`.ap_fail.title.text[3]'"'
capture erase "tests/out/t1/should_not_exist.png"
capture erase "tests/out/t1/should_not_exist.pdf"

global FIGSET_TEST_FAIL_PATH "title"
global FIGSET_TEST_FAIL_LINE "2"
capture noisily figset, polish name(ap_fail) font(simsun_times) ///
    export("tests/out/t1/should_not_exist") formats("png pdf") replace
local rc_fail = _rc
global FIGSET_TEST_FAIL_PATH ""
global FIGSET_TEST_FAIL_LINE ""

local fb_n = `.ap_fail.title.text.arrnels'
local fb_1 `"`.ap_fail.title.text[1]'"'
local fb_2 `"`.ap_fail.title.text[2]'"'
local fb_3 `"`.ap_fail.title.text[3]'"'
_t1_assert `=(`rc_fail' != 0)' "T1.4 write-back failure returns non-zero rc (`rc_fail')"
_t1_assert `=(`fb_n' == 3)' "T1.4 rollback preserves all 3 title lines"
_t1_assert `=(`"`fb_1'"' == `"`fb_orig1'"')' "T1.4 rollback restores title[1]"
_t1_assert `=(`"`fb_2'"' == `"`fb_orig2'"')' "T1.4 rollback restores title[2]"
_t1_assert `=(`"`fb_3'"' == `"`fb_orig3'"')' "T1.4 rollback restores title[3]"
capture confirm file "tests/out/t1/should_not_exist.png"
_t1_assert `=(_rc != 0)' "T1.4 blocked PNG export on write-back failure"
capture confirm file "tests/out/t1/should_not_exist.pdf"
_t1_assert `=(_rc != 0)' "T1.4 blocked PDF export on write-back failure"

* Explicit multi-line title() override + fault-injected rollback
figset, name(ap_fail) title("显式首行" "显式次行")
local ex_n = `.ap_fail.title.text.arrnels'
local ex_1 `"`.ap_fail.title.text[1]'"'
local ex_2 `"`.ap_fail.title.text[2]'"'
_t1_assert `=(`ex_n' == 2)' "T1.4 explicit multi-line title() writes 2 lines"
_t1_assert `=(`"`ex_1'"' == "显式首行" & `"`ex_2'"' == "显式次行")' "T1.4 explicit multi-line title() content exact"

global FIGSET_TEST_FAIL_PATH "title"
global FIGSET_TEST_FAIL_LINE "2"
capture noisily figset, name(ap_fail) title("坏首行" "坏次行") export("tests/out/t1/should_not_exist") formats("png") replace
local rc_tfail = _rc
global FIGSET_TEST_FAIL_PATH ""
global FIGSET_TEST_FAIL_LINE ""
local rb_n = `.ap_fail.title.text.arrnels'
local rb_1 `"`.ap_fail.title.text[1]'"'
local rb_2 `"`.ap_fail.title.text[2]'"'
_t1_assert `=(`rc_tfail' != 0)' "T1.4 explicit title() failure returns non-zero rc"
_t1_assert `=(`rb_n' == 2 & `"`rb_1'"' == "显式首行" & `"`rb_2'"' == "显式次行")' "T1.4 explicit title() failure rolls back cleanly"
capture confirm file "tests/out/t1/should_not_exist.png"
_t1_assert `=(_rc != 0)' "T1.4 explicit title() failure blocks export"

graph drop ap_fail
quietly figset, restore
global FIGSET_CACHE_ROOT ""
capture quietly adopath - "f"
capture quietly adopath - "s"

di as result _n "ALL T1 / AP-01 TESTS PASSED!"
