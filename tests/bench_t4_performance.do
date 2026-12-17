*! bench_t4_performance.do — T4 itemized timing, call-count & equivalence benchmark (AP-14)
* Usage:
*   do "tests/bench_t4_performance.do" before
*   do "tests/bench_t4_performance.do" after
* Pure Stata + Mata; zero external downloads.
* Protocol (per docs/development-audit-v2.3.0.md Section 6 T4):
*   - Fixed Stata version, OS, font (simsun_times), synthetic/built-in data, canvas (wide 6.8x3.3), output dir
*   - 7 itemized stages: cache_cold, cache_hit, legend_only, mixed_only, polish_full, export_png, export_pdf
*   - First run recorded separately; 2 warmups; 12 measured repetitions (>=10) reporting median, IQR, failures
*   - Every post-plot repetition starts from a fresh unprocessed copy reloaded from a fixed .gph template
*   - Separate untimed trace audit counts actual graph display, graph set, and HSL calls

args tag
if "`tag'" == "" local tag "run"

version 16.0
clear all
set more off
set seed 20261216

capture mkdir "tests/out"
capture mkdir "tests/out/t4"
capture mkdir "tests/out/t4/cache_`tag'"

adopath ++ "f"
adopath ++ "s"
* Isolate from any prior acadpub_cache_* entry lingering on adopath in the same session
mata:
_adop = tokens(c("adopath"), ";")
for (_i = 1; _i <= cols(_adop); _i++) {
    if (strpos(strlower(_adop[_i]), "acadpub_cache") > 0) {
        stata(`"capture quietly adopath - ""' + _adop[_i] + `"""')
    }
}
end
discard

global FIGSET_CACHE_ROOT "tests/out/t4/cache_`tag'"

* Save host scheme for clean exit
local _HOST_SCM "`c(scheme)'"

di as text _n "=========================================================================="
di as result "T4 PERFORMANCE & CALL-COUNT BENCHMARK [tag=`tag']"
di as text "Stata " c(stata_version) " | OS=" c(os) " | Machine=" c(machine_type)
di as text "Date: " c(current_date) " " c(current_time) " | Seed=20261216"
di as text "=========================================================================="

* -----------------------------------------------------------------------------
* 1. Build fixed unprocessed template .gph and pre-polished .gph on disk
* -----------------------------------------------------------------------------
sysuse auto, clear
keep in 1/40
figset
figset, style(wide) palette(classic)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign) ///
       (lfit price mpg if !foreign)    (lfit price mpg if foreign), ///
       title("(a) 汽车价格与燃油效率基准对比 (N=40)" "第二行副说明：保留 {it:x} 与 R{sup:2}") ///
       xtitle("燃油效率 x（英里/加仑）") ytitle("售价 y（美元）") ///
       note("数据来源：Stata 内置 auto 样本") ///
       legend(order(1 "国产车 Domestic" 2 "进口车 Foreign" 3 "国产线性拟合" 4 "进口线性拟合")) ///
       name(t4_tmpl, replace)
quietly graph save t4_tmpl "tests/out/t4/t4_raw_template_`tag'.gph", replace

* Also create a pre-polished copy for pure PNG/PDF export timings
figset, polish font(simsun_times) mathitalic name(t4_tmpl)
quietly graph save t4_tmpl "tests/out/t4/t4_polished_template_`tag'.gph", replace
graph drop t4_tmpl

* -----------------------------------------------------------------------------
* 2. Untimed call-count audit (1 cold scheme build + 1 full polish + 1 export)
* -----------------------------------------------------------------------------
quietly figset, clearcache
local trlog "tests/out/t4/t4_trace_`tag'.log"
capture erase "`trlog'"
quietly graph use "tests/out/t4/t4_raw_template_`tag'.gph", name(t4_tr, replace)
quietly figset
set tracedepth 3
set trace on
quietly log using "`trlog'", text name(t4tr) replace
    figset, style(wide) palette(forest)
    figset, polish font(simsun_times) mathitalic name(t4_tr) ///
        export("tests/out/t4/t4_tr_out_`tag'") formats("png pdf") dpi(320) replace
quietly log close t4tr
set trace off
graph drop t4_tr

mata:
fh = fopen(st_local("trlog"), "r")
n_gdisp = 0; n_gset = 0; n_hsl_cmd = 0; n_hsl_mata = 0
while ((ln = fget(fh)) != J(0,0,"")) {
    s = strtrim(ln)
    if (strpos(s, "= capture quietly graph display ") > 0) n_gdisp++
    if (strpos(s, "graph set ") > 0 & (strpos(s, "= capture") > 0 | strpos(s, "= graph set") > 0)) n_gset++
    if (strpos(s, "- _figset_hsl_rgb ") > 0) n_hsl_cmd++
    if (strpos(s, "_figset_palette_derive(") > 0 & strpos(s, "= mata:") > 0) n_hsl_mata++
}
fclose(fh)
st_local("cnt_gdisp", strofreal(n_gdisp))
st_local("cnt_gset",  strofreal(n_gset))
st_local("cnt_hsl",   strofreal(n_hsl_cmd))
st_local("cnt_hmata", strofreal(n_hsl_mata))
end
di as text "Untimed trace call counts (cold wide/forest scheme + polish + png/pdf export on active graph):"
di as result "  graph display calls : `cnt_gdisp'"
di as result "  graph set calls     : `cnt_gset'"
di as result "  _figset_hsl_rgb     : `cnt_hsl' (Mata batch derive calls: `cnt_hmata')"

* -----------------------------------------------------------------------------
* 3. Itemized Timer Harness: First Run + 2 Warmups + 12 Measured Reps
* -----------------------------------------------------------------------------
local NWARM = 2
local NREPS = 12
local NTOT  = 1 + `NWARM' + `NREPS'

mata:
// 7 stages: 1=cache_cold, 2=cache_hit, 3=legend_only, 4=mixed_only, 5=polish_full, 6=export_png, 7=export_pdf
T = J(strtoreal(st_local("NTOT")), 7, .)
F = J(1, 7, 0)
void t4_record(real scalar idx, real rowvector ts, real rowvector rcs)
{
    external real matrix T
    external real rowvector F
    real scalar k
    T[idx, .] = ts
    for (k = 1; k <= 7; k++) if (rcs[k] != 0) F[k] = F[k] + 1
}
end

* Pre-load polished graph once for stages 6 & 7
quietly graph use "tests/out/t4/t4_polished_template_`tag'.gph", name(t4_exp, replace)

forvalues it = 1/`NTOT' {
    * Stage 1: cache_cold (clear cache -> build wide + forest)
    quietly figset, clearcache
    quietly figset
    timer clear 1
    timer on 1
    capture quietly figset, style(wide) palette(forest)
    local rc1 = _rc
    timer off 1
    quietly timer list 1
    local t1 = r(t1)

    * Stage 2: cache_hit (switch to acadpub -> re-apply cached wide + forest)
    quietly figset
    timer clear 2
    timer on 2
    capture quietly figset, style(wide) palette(forest)
    local rc2 = _rc
    timer off 2
    quietly timer list 2
    local t2 = r(t2)

    * Stage 3: legend_only (fresh unprocessed copy -> autolegend)
    quietly graph use "tests/out/t4/t4_raw_template_`tag'.gph", name(t4_leg, replace)
    timer clear 3
    timer on 3
    capture quietly figset, autolegend name(t4_leg)
    local rc3 = _rc
    timer off 3
    quietly timer list 3
    local t3 = r(t3)
    capture graph drop t4_leg

    * Stage 4: mixed_only (fresh unprocessed copy -> mixed fonts without legend re-layout)
    quietly graph use "tests/out/t4/t4_raw_template_`tag'.gph", name(t4_mix, replace)
    timer clear 4
    timer on 4
    capture quietly figset, font(simsun_times) mathitalic noautolegend name(t4_mix)
    local rc4 = _rc
    timer off 4
    quietly timer list 4
    local t4 = r(t4)
    capture graph drop t4_mix

    * Stage 5: polish_full (fresh unprocessed copy -> full polish + mixed fonts)
    quietly graph use "tests/out/t4/t4_raw_template_`tag'.gph", name(t4_pol, replace)
    timer clear 5
    timer on 5
    capture quietly figset, polish font(simsun_times) mathitalic name(t4_pol)
    local rc5 = _rc
    timer off 5
    quietly timer list 5
    local t5 = r(t5)
    capture graph drop t4_pol

    * Stage 6: export_png (active pre-polished graph -> PNG @ 320 DPI)
    quietly graph display t4_exp
    timer clear 6
    timer on 6
    capture quietly figset, name(t4_exp) export("tests/out/t4/bench_png_`tag'") formats("png") dpi(320) replace
    local rc6 = _rc
    timer off 6
    quietly timer list 6
    local t6 = r(t6)

    * Stage 7: export_pdf (active pre-polished graph -> PDF)
    timer clear 7
    timer on 7
    capture quietly figset, name(t4_exp) export("tests/out/t4/bench_pdf_`tag'") formats("pdf") replace
    local rc7 = _rc
    timer off 7
    quietly timer list 7
    local t7 = r(t7)

    mata: t4_record(`it', (`t1',`t2',`t3',`t4',`t5',`t6',`t7'), (`rc1',`rc2',`rc3',`rc4',`rc5',`rc6',`rc7'))
}
capture graph drop t4_exp

* -----------------------------------------------------------------------------
* 4. Compute First Run, Median, Q25, Q75, IQR, Failures & Export CSV
* -----------------------------------------------------------------------------
local csvout "tests/out/t4/t4_summary_`tag'.csv"
capture erase "`csvout'"
mata:
names = ("cache_cold", "cache_hit", "legend_only", "mixed_only", "polish_full", "export_png", "export_pdf")
nwarm = strtoreal(st_local("NWARM"))
nreps = strtoreal(st_local("NREPS"))
fh = fopen(st_local("csvout"), "w")
fput(fh, "stage,first_ms,median_ms,q25_ms,q75_ms,iqr_ms,min_ms,max_ms,failures,n_reps")

printf("\n------------------------------------------------------------------------------------------\n")
printf("%-13s | %9s | %9s | %9s | %17s | %5s\n", "Stage", "First(ms)", "Median", "IQR(ms)", "[Q25, Q75](ms)", "Fails")
printf("------------------------------------------------------------------------------------------\n")

tot_fail = 0
for (k = 1; k <= 7; k++) {
    v_first = T[1, k] * 1000.0
    v = sort(T[(2 + nwarm)..(1 + nwarm + nreps), k] :* 1000.0, 1)
    n = rows(v)
    // Linear-interpolated quartiles (Hyndman & Fan type 7)
    med = (v[floor((n+1)/2)] + v[ceil((n+1)/2)]) / 2.0
    p25 = 1 + 0.25 * (n - 1)
    q25 = v[floor(p25)] + (p25 - floor(p25)) * (v[ceil(p25)] - v[floor(p25)])
    p75 = 1 + 0.75 * (n - 1)
    q75 = v[floor(p75)] + (p75 - floor(p75)) * (v[ceil(p75)] - v[floor(p75)])
    iqr = q75 - q25
    tot_fail = tot_fail + F[k]
    printf("%-13s | %9.1f | %9.1f | %9.1f | [%7.1f, %7.1f] | %5.0f\n", ///
           names[k], v_first, med, iqr, q25, q75, F[k])
    fput(fh, names[k] + "," + strtrim(strofreal(v_first,"%12.2f")) + "," + strtrim(strofreal(med,"%12.2f")) + "," + ///
         strtrim(strofreal(q25,"%12.2f")) + "," + strtrim(strofreal(q75,"%12.2f")) + "," + strtrim(strofreal(iqr,"%12.2f")) + "," + ///
         strtrim(strofreal(min(v),"%12.2f")) + "," + strtrim(strofreal(max(v),"%12.2f")) + "," + strofreal(F[k]) + "," + strofreal(n))
}
printf("------------------------------------------------------------------------------------------\n")
fclose(fh)
st_local("tot_fail", strofreal(tot_fail))
end

* Clean up session
quietly figset, restore
global FIGSET_CACHE_ROOT ""
capture quietly adopath - "f"
capture quietly adopath - "s"
if "`_HOST_SCM'" != "" & "`c(scheme)'" != "`_HOST_SCM'" {
    capture set scheme `_HOST_SCM'
}

if `tot_fail' > 0 {
    di as error "T4 benchmark finished with `tot_fail' stage failure(s)!"
    exit 9
}
di as result "T4 benchmark [`tag'] completed with 0 failures -> `csvout'"
