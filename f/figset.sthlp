{smcl}
{* *! version 3.2.0  26dec2026}{...}
{vieweralsosee "acadfig" "help acadfig"}{...}
{vieweralsosee "" "--"}{...}
{vieweralsosee "[G-2] graph set" "help graph_set"}{...}
{vieweralsosee "[G-2] graph combine" "help graph_combine"}{...}
{vieweralsosee "[G-2] set scheme" "help set_scheme"}{...}
{viewerjumpto "Syntax" "figset##syntax"}{...}
{viewerjumpto "Description" "figset##description"}{...}
{viewerjumpto "Workflow & Pairing" "figset##workflow"}{...}
{viewerjumpto "Options" "figset##options"}{...}
{viewerjumpto "Palettes" "figset##palettes"}{...}
{viewerjumpto "Examples" "figset##examples"}{...}
{viewerjumpto "Technical Remarks" "figset##remarks"}{...}
{viewerjumpto "Author" "figset##author"}{...}
{right:package {bf:acadfig} v3.2.0 ({browse "https://github.com/probmetrics/acadfig-stata":GitHub})}
{hline}
{title:Title}

{phang}
{bf:figset} {hline 2} Publication-grade Stata graphics configuration,
8 curated high-contrast palettes, 3D translucent jewel/crisp styles, smart
bottom legend centering, multi-line mixed CJK/Latin typography, atomic
multi-format export, Stata-style subcommands, and read-only publication
diagnostics{p_end}


{marker syntax}{...}
{title:Syntax}

{pstd}Unified option-based interface (full backward compatibility):{p_end}
{p 8 15 2}
{cmd:figset} [{cmd:,} {it:pre_plot_options} {it:font_options}
{it:post_plot_options} {it:session_options}]

{pstd}Stata-style subcommands (exact subcommand spelling required; shared core):{p_end}
{p 8 15 2}
{cmd:figset set} [{cmd:,} {it:pre_plot_options} {it:font_options}]

{p 8 15 2}
{cmd:figset polish} [{it:grname}] [{cmd:,} {it:polish_options} {it:font_options}]

{p 8 15 2}
{cmd:figset export} [{it:grname}] {cmd:using} {it:"file_stem"} [{cmd:,}
{opt formats(string)} {opt dpi(integer)} {opt xsize(real)} {opt ysize(real)}
{opt name(grname)} {opt bundlescheme} {opt bwcheck} {opt strict}
{opt replace}|{opt noreplace}]

{p 8 15 2}
{cmd:figset use} {it:"file.gph"} [{cmd:,} {opt name(grname)} {opt replace}
{opt nodraw}]

{p 8 15 2}
{cmd:figset check} [{it:grname}] [{cmd:using} {it:"file_stem"}] [{cmd:,}
{opt printwidth(real)} {opt minfontsize(real)} {opt name(grname)}]

{p 8 15 2}
{cmd:figset colors} [{cmd:,} {opt palette(string)} {opt barstyle(string)} {opt markstyle(string)} {opt fillstyle(string)}]

{p 8 15 2}
{cmd:figset} {c -(}{cmd:query}|{cmd:restore}|{cmd:reset}|{cmd:clearcache}{c )-}

{synoptset 30 tabbed}{...}
{synopthdr:pre_plot_options}
{synoptline}
{synopt:{opt preset(string)}}expand curated defaults before explicit options
(explicit options always take precedence; never writes persistent device
fonts): {bf:journal}, {bf:journal_cn}, {bf:slides}, {bf:print}, or
{bf:contrast}{p_end}
{synopt:{opt style(string)}}canvas size & weight preset:
{bf:default} (5.55x3.60 in), {bf:compact} (4.45x3.35),
{bf:wide} (6.80x3.30), {bf:square} (4.20x4.20),
{bf:slides} (7.20x4.50){p_end}
{synopt:{opt palette(string)}}8 audited 12-color schemes:
{bf:classic} (default), {bf:cblind}, {bf:forest} (alias {bf:oxford}),
{bf:arctic}, {bf:sienna}, {bf:scarlet}, {bf:burgundy}, {bf:mono}{p_end}
{synopt:{opt barstyle(string)}}bar fill logic: {bf:categorical}
(default for chromatic palettes), {bf:ladder} (default for {bf:mono}:
continuous gray ramp 1-15; 1-4 shade ramp on color palettes),
{bf:diverging} (3-class semantic deep blue / light gray / terracotta), or
{bf:diverging_rev} (reversed 3-class order){p_end}
{synopt:{opt spines(string)}}plot framing: {bf:open} (default: top/right
hidden + #E4E8EE print-safe 0.18 horizontal grid) or {bf:box} (4-sided
#4B5563 0.18 thin frame, major grids off; #374151 0.22 under {bf:slides}){p_end}
{synopt:{opt markstyle(string)}}marker depth styling: {bf:jewel}
(default: %76 translucent fill + %94 dark rim, width 0.20 / slides 0.24),
{bf:clean} (white-centered %96 fill + saturated 0.36 outline, size 1.18 /
slides 0.40, 1.32), or {bf:contrast} (enlarged 1.38/1.36/1.32/1.38 markers with
strong alternating bright-vs-dark luminance contrast across all 8 palettes,
Delta L* = 36.2-51.3; ideal for overlapping scatter clouds and multi-panel
scatter comparisons){p_end}
{synopt:{opt fillstyle(string)}}box, area & overlaid-histogram fill contrast
mode: {bf:default} (airy scheme fills: %72 box, %20 area, 0.24/0.36 outlines;
preserves 5-char {cmd:_af6_*} codes) or {bf:contrast} (hue-faithful
dark-vs-light contrast across all 8 palettes: grouped {cmd:graph box} with
Delta L* = 36.1-51.7 & matching outlier markers, overlaid {cmd:twoway area}
with Delta L* = 20.6-28.9 & strictly solid 0.40 outlines, and gentle overlaid
histogram tokens {cmd:r(hist1..12)} / {cmd:r(histline1..12)} with Delta L* =
22.7-29.7 via {cmd:figset colors}){p_end}
{synopt:{opt histstyle(string)}}histogram/bar edge thickness:
{bf:default} (0.14 hist / 0.18 bar; slides 0.18 / 0.20) or {bf:crisp}
(0.10 hist / 0.14 bar hairline edges for dense multi-bin histograms){p_end}
{synopt:{opt exportformats(string)}}explicit session default formats for
subsequent {opt export()} calls: subset of {bf:png pdf svg eps gph}
(default {bf:"png pdf"}); overridden per call by {opt formats()} without
write-back{p_end}
{synopt:{opt exportdpi(integer)}}explicit session default PNG target DPI for
subsequent {opt export()} calls (default {bf:450}); overridden per call by
{opt dpi()} without write-back{p_end}
{synoptline}

{synopthdr:font_options}
{synoptline}
{synopt:{opt font(string)}}font preset: {bf:default} (Stata native),
{bf:simsun_times} (aliases {bf:mixed}, {bf:cn_en}), {bf:arial_times}
(alias {bf:sans_serif}), {bf:dengxian}, {bf:yahei}, {bf:simsun}, or any
OS font face{p_end}
{synopt:{opt cnfont(string)}}custom CJK font family for mixed-script
splitting (default {bf:SimSun}); supplying triggers mixed mode{p_end}
{synopt:{opt enfont(string)}}custom Latin/numeric/Greek font family for
mixed-script splitting (default {bf:Times New Roman}); supplying triggers
mixed mode{p_end}
{synopt:{opt mathitalic} | {opt nomathitalic}}sticky toggle: italicize isolated
single Latin letters & Greek symbols during mixed-script splitting while
keeping bold {bf:(a)-(h)} / {bf:(A)-(H)} tags and uppercase acronyms (ATE, DID)
upright; {opt nomathitalic} turns italics off{p_end}
{synopt:{opt fontscope(string)}}mixed-font target scope (usable in
{cmd:figset set}, {cmd:figset polish}, or unified {cmd:figset, ...}):
{bf:titles} (default for general mixed modes: titles, subtitles, facet
{cmd:by()} subtitles, notes, axis titles, {cmd:text()}, colorbar {cmd:ztitle},
and legend labels) or {bf:labels} (default inside {cmd:preset(journal_cn)},
opt-in elsewhere: additionally rewrites non-ASCII custom/categorical axis
tick labels while preserving numeric ticks and exact {cmd:hbar} bar coordinates,
with atomic rollback on write failure){p_end}
{synoptline}

{synopthdr:post_plot_options}
{synoptline}
{synopt:{opt polish}}run post-plot CJK vertical-axis width compensation
(reclaiming Stata's UTF-8 left whitespace bloat on horizontal Chinese charts),
legend auto-layout & CJK centering, axis {cmd:noticks}/category text-gap
protection, tall multi-row {cmd:combinegraph_g} outer {cmd:title}/{cmd:note}
hierarchy calibration (when {it:min(xsize, ysize) > 4.2 in}; idempotent and
respects explicit custom {cmd:size()}), and active mixed-font text splitting on
target graph{p_end}
{synopt:{opt barbase}}zero the bottom margin of {cmd:plotregion1} so
{cmd:twoway bar}, {cmd:twoway rbar}, and {cmd:histogram} sit flush on the
X-axis without a hover gap while preserving top/left/right margins; on a
{cmd:combinegraph_g}, applies selectively to embedded bar/histogram subplots
only{p_end}
{synopt:{opt panelstrip}}style subplot title(s) into cool-gray full-width header
strips ({cmd:#F4F6F9} fill, {cmd:#DEE4EC} 0.16 outline, centered padding; size
auto-calibrated across {bf:slides} 4.05, standalone 3.55, and compact subpanels
3.35) matching native {cmd:by()} facets; on a single graph edits {cmd:.title},
and on a {cmd:combinegraph_g} ({cmd:graph combine} / {cmd:grc1leg2}) edits
every embedded subplot title while keeping the outer combined title pure white
and borderless{p_end}
{synopt:{opt fixmarkers}}restore 3D translucent-fill + dark-rim markers on
visible marker-bearing layers ({cmd:scatter}, {cmd:connected}, {cmd:dropline},
{cmd:rcapsym}) flattened by third-party packages ({cmd:binscatter2},
{cmd:binsreg}, {cmd:rdplot}) or upgrade existing scatters to the active
{opt markstyle()} ({bf:jewel}, {bf:contrast}, or {bf:clean}); preserves original
marker symbols and strictly skips non-marker plots ({cmd:line}, {cmd:lfit},
{cmd:bar}, {cmd:rbar}, {cmd:area}, {cmd:rcap}) and invisible {cmd:msymbol(none)}
label layers{p_end}
{synopt:{opt autolegend} | {opt noautolegend}}force or suppress automated
legend row/col adaptation (default ON whenever {cmd:polish} is called){p_end}
{synopt:{opt legendcols(integer)}}explicitly set legend column count during
legend layout instead of automatic estimation{p_end}
{synopt:{opt legendpos(string)}}move legend clock position: {bf:bottom} (6),
{bf:top} (12), {bf:right} (3), {bf:left} (9), or clock integers 1-12{p_end}
{synopt:{opt xsize(real)} {opt ysize(real)}}override declared graph
width/height (inches) in memory before export{p_end}
{synopt:{opt title(text)} {opt xtitle(text)} {opt ytitle(text)}}override
main title, x-axis title, or y-axis title on target graph without
re-plotting{p_end}
{synopt:{opt name(grname)}}target a specific named graph in memory
(defaults to currently active graph){p_end}
{synopt:{opt export(stem)}}export path prefix without extension (trailing
.png/.pdf/.svg/.eps/.gph automatically stripped); exports atomically via temp
files with rollback{p_end}
{synopt:{opt formats(string)}}space- or comma-separated formats from
{bf:png pdf svg eps gph} (deduplicated; {bf:gph} uses {cmd:graph save});
defaults to {opt exportformats()} or {bf:"png pdf"}{p_end}
{synopt:{opt dpi(integer)}}target DPI at declared width used to compute PNG
pixel width {it:round(xsize*dpi)} (validated within Stata's 8..16,000 px
range); defaults to {opt exportdpi()} or {bf:450}. PNG {cmd:pHYs} metadata
stays at Stata's default (~96 DPI){p_end}
{synopt:{opt replace} | {opt noreplace}}control overwriting existing export
targets; {opt noreplace} aborts before writing if any target exists. In this
transitional release, omitting both permits backward-compatible overwrites
with a notice{p_end}
{synopt:{opt bundlescheme}}optional with {cmd:gph} export: copy the active
generated child scheme ({cmd:scheme-_af6_*.scheme}) beside the exported
{cmd:.gph} file for self-contained cold-session sharing (omitted by default to
keep output folders clean; use {cmd:figset use} to reopen dynamically){p_end}
{synopt:{opt bwcheck}}Windows only: when {bf:png} is exported, also render
grayscale proof {it:<stem>_bw.png} using an isolated per-call temp script{p_end}
{synopt:{opt strict}}promote non-fatal automatic {cmd:polish} or
{cmd:bwcheck} failures to non-zero errors and block export{p_end}
{synoptline}

{synopthdr:session_options}
{synoptline}
{synopt:{opt query}}display active Stata scheme, sticky {cmd:$FIGSET_*}
defaults, and restore snapshot availability (read-only){p_end}
{synopt:{opt reset}}restore Stata's built-in {bf:stcolor} (18+) / {bf:s2color}
(16-17) scheme and factory globals; leaves unmodified user device fonts
untouched{p_end}
{synopt:{opt restore}}revert only settings saved before the first {cmd:figset}
change (original scheme, package-added cache {cmd:adopath}, and any
session-modified readable device fonts){p_end}
{synopt:{opt clearcache}}remove verified generated scheme files inside this
package's versioned cache directory{p_end}
{synopt:{cmd:figset colors}}read-only subcommand returning canonical palette
base colors ({cmd:r(c1)}-{cmd:r(c12)}), translucent bar fills
({cmd:r(bar1)}-{cmd:r(bar12)}), CI fills ({cmd:r(ci1)}-{cmd:r(ci12)},
{cmd:r(ci_area)}), and jewel marker/area/histogram specs without modifying
active scheme, globals, device fonts, {cmd:e()}, or graphs{p_end}
{synopt:{cmd:figset use}}cross-session LiveGPH loader: inspects the saved
{cmd:.gph} scheme header, regenerates any missing dynamic {cmd:_af6_*} child
scheme in cache, and opens the graph via {cmd:graph use} without falling back
to {cmd:s2color}{p_end}
{synopt:{cmd:figset check}}strictly read-only publication diagnostics:
reports declared graph properties & actual multi-series bar grayscale
separation on both Rec.601 ({cmd:< 15}) and CIE L* ({cmd:< 8}) across
{cmd:bargraph_g} and {cmd:hbargraph_g}, unpolished {cmd:graph combine}
subplots, exported PNG/PDF/GPH readback (pure Mata; plus Windows-only optional
.NET PDF stream body vs. script min font size with object attribution,
ideograph-level CJK font split, and MediaBox edge-clipping detection),
scenario scaling & upscaling notice at {opt printwidth()} mm /
{opt minfontsize()} pt, and explicit {cmd:unchecked} items (never alters
graphs, device fonts, or files){p_end}
{synoptline}
{p2colreset}{...}
{p 4 6 2}
{it:Important syntax note:} All {cmd:figset} subcommand and option names must
be spelled in full (e.g., {cmd:figset set}, not {cmd:figset s};
{cmd:palette()}, not {cmd:pal()}; {cmd:polish}, not {cmd:pol}). Ambiguous
abbreviations or cross-phase option mixing are rejected with {cmd:r(198)} or
{cmd:r(101)} without modifying session state. Requirements: Stata 16.0 or
higher (verified on Windows Stata 18.0 across PNG, PDF, SVG, EPS, and LiveGPH;
Stata 16/17 and macOS/Linux not yet tested); zero third-party packages.


{marker description}{...}
{title:Description}

{pstd}
{cmd:figset} pairs with {help acadfig:scheme-acadfig.scheme} to provide a
complete, zero-dependency publication workflow across quantitative social
sciences and empirical research. It enforces a unified airy editorial skeleton
across all 8 palettes: pure-white open-spine canvases with retreating
{cmd:#4B5563} axes and print-safe {cmd:#E4E8EE} grids, plot-area centered
borderless bottom legends, four-way B&W orthogonal line/marker distinction,
translucent jewel scatters, airy flat and pure-white-seam stacked bars unified
across all Stata bar commands, borderless gossamer CI clouds ({cmd:%20}),
white-divided pie wedges, calibrated title/axis gaps, non-destructive
multi-line bilingual text splitting, and atomic multi-format export.

{pstd}
Calling bare {cmd:figset} (no options) restores the package baseline
({cmd:scheme=acadfig}, {cmd:style=default}, {cmd:palette=classic},
{cmd:barstyle=categorical}, {cmd:spines=open}, {cmd:markstyle=jewel},
{cmd:fillstyle=default}, {cmd:histstyle=default}, {cmd:font=default}, and resets mixed/math-italic
toggles to off) without altering persistent {cmd:graph set} device fonts.
Whenever non-baseline combinations are chosen, {cmd:figset} deterministically
synthesizes, validates, and caches a versioned child scheme named
{cmd:_af6_<codes>_<palette>.scheme} in {cmd:c(tmpdir)/acadfig_cache_v310}
inheriting from {bf:acadfig}, appends that dedicated directory via
{cmd:adopath +}, and never calls {cmd:discard} -- so stored estimation
results ({cmd:e()}) and other in-memory graphs remain untouched. {cmd:figset}
is {cmd:rclass} and returns structured execution counts and paths in
{cmd:r()}.


{marker workflow}{...}
{title:Workflow & Pairing figset with Stata Plotting Commands}

{pstd}
Understanding the separation between {bf:pre-plot scheme state} and
{bf:post-plot} {cmd:polish} {bf:editing} avoids common pitfalls and lets
{cmd:figset} integrate cleanly with {cmd:twoway}, {cmd:histogram},
{cmd:graph bar/hbox/box/pie}, {cmd:coefplot}, {cmd:binscatter}, {cmd:by()}
facets, and {cmd:graph combine}:

{dlgtab:1. Standard two-step pattern (Single graph)}

{pstd}
Pre-plot options ({opt style()}, {opt palette()}, {opt barstyle()},
{opt spines()}, {opt markstyle()}, {opt fillstyle()}, {opt histstyle()}) apply to graphs drawn
{bf:after} {cmd:figset}; post-plot options ({opt polish}, {opt legendcols()},
{opt export()}, etc.) edit a graph {bf:already in memory}. Always follow the
order:

{phang2}1) {it:Before plotting:} {cmd:figset [, pre_plot_options]}{p_end}
{phang2}2) {it:Plot:} {cmd:twoway ...} / {cmd:histogram ...} /
{cmd:graph bar ...}{p_end}
{phang2}3) {it:After plotting:}
{cmd:figset, polish [font_options export(...)]}{p_end}

{pstd}
Note on mixed-call behavior: If pre-plot options (such as
{opt palette(scarlet)}) and post-plot options (such as {opt polish}) are
passed in a single call, {cmd:figset} changes the active scheme for
{it:future} graphs first and then edits the {it:existing} graph in memory
(which keeps the colors it was originally drawn with). Keeping pre-plot setup
before the graph command and {cmd:polish}/{cmd:export()} after is strongly
recommended.

{dlgtab:2. State persistence across multiple graphs}

{p 8 12 2}{bf:Bare} {cmd:figset}{bf::} Resets everything (all pre-plot settings
+ {cmd:font=default} + turns off {cmd:FIGSET_MIXED} and
{cmd:FIGSET_MATHIT}).{p_end}
{p 8 12 2}{bf:Partial pre-plot update (e.g.,} {cmd:figset, palette(cblind)}{bf:):}
Updates only {cmd:palette} while preserving your current {cmd:style},
{cmd:spines}, {cmd:markstyle}, {cmd:fillstyle}, {cmd:histstyle}, and sticky font settings.
{it:Automatic} {cmd:barstyle} {it:rule:} if you switch {cmd:palette()} without
passing {opt barstyle()}, {cmd:palette(mono)} automatically activates
{cmd:barstyle(ladder)}, whereas any chromatic palette restores
{cmd:barstyle(categorical)}.{p_end}
{p 8 12 2}{bf:Pre-plot font binding:} Calling
{cmd:figset, font(simsun_times) mathitalic} before plotting marks sticky
session flags ({cmd:FIGSET_MIXED=1}, {cmd:FIGSET_MATHIT=1}), so a plain
{cmd:figset, polish} after each subsequent graph automatically applies
{bf:SimSun} + {bf:Times New Roman} + math italics without repeating font
flags. Call bare {cmd:figset} or {cmd:figset, font(default)} to exit
mixed-font mode.{p_end}

{dlgtab:3. Exact execution pipeline of polish}

{pstd}
When {cmd:figset, polish} runs on target graph {it:grname} (active graph
unless {opt name()} is given), it performs five steps in strict sequence:

{p 8 12 2}Step 1 {hline 1} Apply optional {opt xsize()}/{opt ysize()} and
{opt title()}/{opt xtitle()}/{opt ytitle()} overrides.{p_end}
{p 8 12 2}Step 2 {hline 1} Unless {opt noautolegend} is specified, inspect
the target graph's {bf:own} declared dimensions ({cmd:declared_xsize},
{cmd:declared_ysize}), actual rendered plot width ({cmd:plotregion1.xsize_ren}),
and existing legend cell position relative to {cmd:plotregion1} (preserving
pre-placed side/inside legends without forcing bottom layout unless
{opt legendpos()} is given). Compute bottom legend columns in Stata {cmd:gm}
units from each label's longest visible line and actual key width -- immune to
unrelated {cmd:c(scheme)} switches and bounded by narrow plot regions on
long-label horizontal charts. Scale {cmd:key_xsize} by 1.25x on wide canvases
({cmd:xsize >= 6.4} and aspect {cmd:>= 1.85}) and 1.12x on slide canvases
({cmd:xsize >= 7.0} and aspect {cmd:< 1.85}), and adapt 2-column {cmd:col_gap}
and {cmd:row_gap} to actual label occupancy (airy spacing for short 2-item and
short wide 2x2 legends, compact spacing for long 2-column and 3+-column
legends). Call {cmd:.legend.repositionkeys},
{bf:then} write compact {cmd:specified_textwidth16} onto labels containing
non-ASCII glyphs (bounded by the longest visible line on multi-line CJK/ASCII
labels) so Chinese/mixed legends stay centered on the plot region. Even when
{opt noautolegend} preserves manual {cmd:rows()}/{cmd:cols()}/{cmd:colgap()},
{cmd:polish} still compacts CJK {cmd:specified_textwidth16} so Chinese legends
remain centered.{p_end}
{p 8 12 2}Step 3 {hline 1} Inspect category axes ({cmd:grpaxis}, {cmd:supaxis},
{cmd:varaxis}) and any {cmd:twoway} axes drawn with {cmd:noticks} or tick
length {cmd:0}; enforce {cmd:tickstyle(textgap(1.65))} so labels never sit
flush against the axis line.{p_end}
{p 8 12 2}Step 4 {hline 1} {it:After} legend geometry is locked, if
mixed-font mode is requested (via current options or sticky session state),
split single- and multi-line {cmd:title}, {cmd:subtitle}, {cmd:by()} facet
{cmd:subtitle[k]}, {cmd:note}, axis titles, {cmd:text()} annotations,
{cmd:clegend.zaxis.title}, and legend labels into {cmd:{c -(}fontface ...{c )-}}
runs via Mata while preserving author SMCL formatting, blank lines, numeric
en-dash ranges ({cmd:2010–2023} kept in English run while Chinese {cmd:——}
stays in CJK run), and data encodings. When {opt fontscope(labels)} is opted in,
non-ASCII custom/categorical axis labels are also rewritten directly in-place
with exact tick-coordinate preservation and atomic rollback. On
{cmd:combinegraph_g} figures, {cmd:polish} performs a read-only scan of
embedded subpanels and prints a notice if unpolished CJK subpanels are
detected.{p_end}
{p 8 12 2}Step 5 {hline 1} Export files via {opt export()} at
{it:round(declared_xsize * dpi)} pixels (and generate {it:<stem>_bw.png} if
{opt bwcheck} is requested alongside PNG).{p_end}

{dlgtab:4. Multi-panel graph combine and by() facets}

{pstd}
{bf:Important rule for} {cmd:graph combine}{bf::} Always run {cmd:figset, polish}
on {bf:each individual subplot BEFORE} calling {cmd:graph combine}! Because
Stata stores each subplot as an embedded sub-object once combined,
pre-polishing each subplot locks its centered CJK {cmd:specified_textwidth16}
legend width, {cmd:noticks} gaps, and mixed-script font spans so
{cmd:graph combine} preserves them cleanly across all panels. Recommended
recipe:

{phang2}1) Set {cmd:figset, style(compact) palette(...)} (enlarged weights
calibrated for subpanels).{p_end}
{phang2}2) Draw subplot 1 with {cmd:name(p1, replace)} -> immediately run
{cmd:figset, polish [font(simsun_times) mathitalic] name(p1)}.{p_end}
{phang2}3) Repeat for {cmd:p2}, {cmd:p3}, ...{p_end}
{phang2}4) Combine calibrated to final print width (note: 160 mm / 7 pt below
is an illustrative example, not a universal journal standard):{p_end}
{phang3}- Horizontal 2-panel (measured min text 8.10 pt raw -> 7.09 pt at
160 mm): {cmd:graph combine p1 p2, cols(2) xsize(7.2) ysize(3.2)}
{cmd:iscale(1.05) title("...") name(comb, replace)}{p_end}
{phang3}- Vertical 2-panel (measured min text 8.11 pt at 160 mm):
{cmd:graph combine p1 p2, cols(1) xsize(6.3) ysize(5.6) iscale(0.60)}
{cmd:title("...") name(comb, replace)}{p_end}
{phang3}(Caution: an oversized canvas such as {cmd:xsize(9.6) ysize(3.9)}
{cmd:iscale(0.83)} shrinks minimum PDF text from 7.80 pt down to ~5.12 pt
when scaled into a 160 mm text column; raising PNG DPI alone adds pixels
without enlarging text at a fixed print width.){p_end}
{phang2}5) If the outer combined figure has an overall title or shared legend
needing mixed-font formatting or DPI export, finish with
{cmd:figset, polish name(comb) export("out/fig_comb")} (note: running
{cmd:polish} on {cmd:comb} edits outer graph elements and leaves pre-polished
subpanels intact).{p_end}

{pstd}
For {cmd:by(...)} faceted graphs, draw {cmd:twoway ..., by(...)} and run
{cmd:figset polish} directly -- facet {cmd:plotregion1.subtitle[k]} boxes are
formatted automatically alongside outer titles and axes. For horizontal charts
with very long left-axis labels (such as 14-19 Chinese characters on
{cmd:graph hbar}, horizontal {cmd:coefplot}, or {cmd:by()} facets),
{cmd:figset polish} automatically compensates Stata's UTF-8 {cmd::_length}
over-allocation (~1.87 em per CJK character vs. 1.00 em actual glyph width)
before legend layout so excess empty left margin is reclaimed (idempotent,
LiveGPH-persistent, and zero-overhead on ASCII/numeric axes). {bf:acadfig}
intentionally keeps {cmd:yesno title_span no} by default so standard vertical
single-Y charts remain centered over their plot region; add native
{cmd:title("...", span)} (and optionally {cmd:legend(..., span)}) on
wide-margin horizontal charts when canvas-centered titles are desired.

{dlgtab:5. Cross-session LiveGPH & third-party command interoperability}

{pstd}
{bf:Cross-session LiveGPH} ({cmd:figset use} / {opt bundlescheme}): Dynamic
child schemes ({cmd:_af6_*}) are cached in {cmd:c(tmpdir)/acadfig_cache_v310}.
When exporting {cmd:formats(... gph)} from a dynamic scheme, {cmd:figset}
prints a portability note without cluttering your output folder. To reopen that
{cmd:.gph} in a fresh Stata session or on another machine with {bf:acadfig}
installed, run {cmd:figset use "path/fig.gph", name(g1) replace} (or
Stata's native {cmd:name(g1, replace)} syntax) -- it reads
the embedded scheme name, regenerates any missing {cmd:_af6_*} scheme into the
cache, and opens the graph cleanly with zero {cmd:s2color} fallback. If sharing
a standalone {cmd:.gph} with collaborators, pass {opt bundlescheme} to
{cmd:figset export} to copy the active {cmd:.scheme} alongside the {cmd:.gph}.

{pstd}
{bf:Third-party plotting packages} (zero runtime dependency; optional community
packages tested independently):{p_end}
{p 8 12 2}- {cmd:coefplot}: automatically inherits the active {bf:acadfig}
palette, scheme weights, and cool-gray {cmd:by()} facet header strips; pair
with {cmd:figset polish, fontscope(labels)} to unify Chinese coefficient
labels in {bf:SimSun} and keep {bf:(a)-(h)} facet tags upright. For nested
90%/95% CI bars, snug multi-model pairing ({cmd:offset(0.14)}/{cmd:-0.14}),
and dual-color faceted {cmd:|| _skip} layouts, see
{cmd:examples/demo_v250_features.do}.{p_end}
{p 8 12 2}- {cmd:binscatter2}: hardcodes default series colors unless supplied;
query {cmd:figset colors, palette(classic)} (or {cmd:cblind}), pass quoted RGB
strings via {cmd:colors("`r(c1)'" "`r(c2)'" "`r(c3)'")}, add explicit
{cmd:legend(order(1 "..." 2 "..." 3 "...") rows(1))} to drop {cmd:by()} variable
prefixes (such as {cmd:grp=}), and call {cmd:figset polish, fixmarkers} to
restore 3D {cmd:jewel} (or {cmd:contrast}) marker depth in one line (see
{cmd:examples/demo_v260_visual_globals.do}).{p_end}
{p 8 12 2}- {cmd:binsreg}: pass compound-quoted RGB strings via
{cmd:bycolors(`""`r(c1)'""' `""`r(c2)'""' `""`r(c3)'""')}, add explicit
{cmd:legend(order(1 "..." 2 "..." 3 "...") rows(1))} to drop {cmd:by()} variable
prefixes (such as {cmd:grp=}), and call {cmd:figset polish, fixmarkers} to
restore 3D marker depth.{p_end}
{p 8 12 2}- {cmd:binscatter} (7.02): older versions reject RGB triples inside
{cmd:colors()}; use {cmd:savedata("stem")} and plot the exported
{cmd:x_by1/y_by1...} bins with native
{cmd:twoway (scatter ..., pstyle(p1)) (lfit ..., pstyle(p1line))}
to retain exact palette colors, distinct named line patterns, and translucent
{cmd:jewel} markers.{p_end}
{p 8 12 2}- {cmd:grc1leg2}: set {cmd:figset set, style(compact) markstyle(contrast)}
for overlapping multi-group scatter clouds, polish each subplot (optionally with
{cmd:panelstrip}), combine with {cmd:grc1leg2 ..., legendfrom(...)}, then call
{cmd:figset polish, panelstrip} on the combined figure to center the shared
bottom legend and apply unified cool-gray full-width subplot header strips
(see {cmd:examples/demo_v260_visual_globals.do}).{p_end}

{pstd}
{bf:2D heatmaps, boxplots & stacked-bar labels}: {bf:acadfig} ships slim
{cmd:clegend} colorbars ({cmd:clegend_width 4.0}) with widened cool-blue
contour ramps and mixed-font {cmd:ztitle}, series-rimmed {cmd:graph box}
outlines with airy translucent outliers ({cmd:symbolsize 0.88}), and enlarged
default bar/marker/note labels (>= 7 pt at 160 mm on standard canvases). For
non-equidistant numeric-x manual {cmd:twoway} boxplots, bind matching
{cmd:pstyle(p1)} / {cmd:pstyle(p2)} (or {cmd:figset colors}) across
{cmd:rcap}, {cmd:rbar}, and median segments so each group stays color-coherent.
For zero-gutter continuous-gradient 5x5 quantile heatmaps (with continuous
right colorbar) and hybrid inner/outer stacked-bar labels, see
{cmd:examples/demo_v250_features.do}.

{dlgtab:6. Legacy vs. Subcommand Equivalence & State Inheritance Rules}

{pstd}
All subcommands delegate to the single {cmd:figset} core and produce identical
schemes, graph edits, exported files, and {cmd:r()} results. Existing scripts
using {cmd:figset, ...} require zero changes; formal replication scripts may
use either interface (full option spelling is enforced in both):

{p 8 12 2}{cmd:figset set, style(wide) palette(classic) font(simsun_times)}
{hline 1} equivalent to {cmd:figset, style(wide) palette(classic) font(simsun_times)}
(rejects post-plot/session options; updates sticky {cmd:$FIGSET_*} and active scheme
for subsequent graphs).{p_end}
{p 8 12 2}{cmd:figset polish g1, legendcols(2)} {hline 1} equivalent to
{cmd:figset, polish name(g1) legendcols(2)} (edits {cmd:g1} in memory without
changing pre-plot scheme state; rejects pre-plot/export options).{p_end}
{p 8 12 2}{cmd:figset export g1 using "fig1", formats(png pdf gph) dpi(320) replace}
{hline 1} equivalent to {cmd:figset, name(g1) export("fig1") formats(png pdf gph) dpi(320) replace}
(inherits session {opt exportformats()}/{opt exportdpi()} when omitted; single-call
overrides never write back).{p_end}
{p 8 12 2}{cmd:figset use "fig1.gph", name(g1) replace} {hline 1}
cross-session LiveGPH opener (reconstructs missing dynamic {cmd:_af6_*} schemes
automatically before calling {cmd:graph use}).{p_end}
{p 8 12 2}{cmd:figset query} / {cmd:restore} / {cmd:reset} / {cmd:clearcache}
{hline 1} equivalent to {cmd:figset, query} / {cmd:restore} / {cmd:reset} /
{cmd:clearcache} (reject extra arguments or options).{p_end}
{p 8 12 2}{cmd:figset colors [, palette() barstyle() markstyle() fillstyle()]} and
{cmd:figset check [grname] [using "stem"] [, printwidth() minfontsize()]}
{hline 1} strictly read-only inspection commands (zero writes to scheme, globals,
device fonts, {cmd:adopath}, {cmd:e()}, graphs, or files).{p_end}

{dlgtab:7. Presets and Read-Only Publication Diagnostics}

{pstd}
{opt preset(name)} prints its full expanded settings for reproducibility,
never touches persistent device fonts, and always yields to any explicit
option supplied in the same call:

{p 8 12 2}{bf:journal} {hline 1} {cmd:style(default) palette(classic) barstyle(categorical) spines(open) markstyle(jewel) fillstyle(default) histstyle(default) font(arial_times) mathitalic exportformats("png pdf") exportdpi(450)}.{p_end}
{p 8 12 2}{bf:journal_cn} {hline 1} {cmd:style(wide) palette(classic) barstyle(categorical) spines(open) markstyle(jewel) fillstyle(default) histstyle(default) font(simsun_times) mathitalic exportformats("png pdf gph") exportdpi(320)}.{p_end}
{p 8 12 2}{bf:slides} {hline 1} {cmd:style(slides) palette(classic) barstyle(categorical) spines(open) markstyle(jewel) fillstyle(default) histstyle(default) font(arial_times) nomathitalic exportformats("png pdf") exportdpi(300)}.{p_end}
{p 8 12 2}{bf:print} {hline 1} {cmd:style(default) palette(mono) barstyle(ladder) spines(open) markstyle(clean) fillstyle(default) histstyle(default) font(default) nomathitalic exportformats("png pdf") exportdpi(450)}.{p_end}
{p 8 12 2}{bf:contrast} {hline 1} {cmd:style(default) palette(classic) barstyle(categorical) spines(open) markstyle(contrast) fillstyle(contrast) histstyle(default) font(default) nomathitalic exportformats("png pdf") exportdpi(450)}.{p_end}

{pstd}
{cmd:figset check [grname] [using "file_stem"] [, printwidth(160) minfontsize(7) name(grname)]}
separates its read-only output into four blocks: (1) {it:Declared Graph Properties}
(graph class, scheme, declared inches/mm, legend status, actual multi-series
bar grayscale separation across both {cmd:bargraph_g} and {cmd:hbargraph_g}
warning if Rec.601 {cmd:< 15} or CIE L* {cmd:< 8}, and {cmd:combinegraph_g}
unpolished-subplot check),
(2) {it:Exported File Readback} (cross-platform pure Mata PNG
{cmd:IHDR}/{cmd:pHYs}/effective DPI, PDF {cmd:/MediaBox} & embedded vs.
unembedded {cmd:/Font} inventory supporting compact dictionaries, and GPH
{cmd:LiveGPH}/{cmd:AsIs} check; plus Windows-only optional .NET
{cmd:DeflateStream} PDF content-stream diagnostics separating body vs.
super/subscript minimum font sizes with font & text attribution, ideograph-level
CJK font-split detection ignoring Base-14 symbol fallbacks, and MediaBox
edge-clipping detection), (3) {it:Scenario Scaling Estimates} at user-supplied
{opt printwidth()} mm and {opt minfontsize()} pt with explicit
{cmd:[UPSCALING]} notice whenever {cmd:scale_factor > 1.02} (illustrative
target, not a universal journal rule), and (4) {it:Diagnostics Summary & Unchecked Items}.
Whenever files or platform capabilities are unavailable, {cmd:r(status)} returns
{cmd:"unchecked"} (or {cmd:"warn"} if warnings exist) and never falsely
reports {cmd:"ok"}.


{marker options}{...}
{title:Options}

{dlgtab:Pre-plot layout, styling & edge presets}

{phang}
{opt style(string)} selects physical aspect ratio, line weight, legend key
proportions, and font scale:

{p 8 12 2}{bf:default} {hline 1} 5.55 x 3.60 in (2498 px at 450 DPI),
balanced for academic journals ({cmd:key_label 3.35},
{cmd:legend_key_xsize 7.6}, {cmd:legend_colgap 4.2}, {cmd:axis_title_gap 1.45},
curve widths {cmd:0.40/0.36/0.38/0.36}).{p_end}
{p 8 12 2}{bf:compact} {hline 1} 4.45 x 3.35 in, slightly larger titles and
ticks ({cmd:heading 4.00}, {cmd:axis_title 3.60}, {cmd:tick_label 3.35},
{cmd:axis_title_gap 1.55}) calibrated for subplots destined for
{cmd:graph combine}.{p_end}
{p 8 12 2}{bf:wide} {hline 1} 6.80 x 3.30 in (3060 px at 450 DPI), suited
for 15+ period event studies or long time series; automatically enlarges
legend line-key widths ({cmd:legend_key_xsize 9.3},
{cmd:legend_key_ysize 3.25}, {cmd:legend_colgap 5.5}, {cmd:legend_row_gap 1.8},
{cmd:axis_title_gap 1.35})
both natively and during {cmd:polish} ({cmd:1.25x} with content-aware 2-column
spacing).{p_end}
{p 8 12 2}{bf:square} {hline 1} 4.20 x 4.20 in ({cmd:axis_title_gap 1.35}),
suited for scatter parity plots, ROC/policy boundaries, and 2D maps.{p_end}
{p 8 12 2}{bf:slides} {hline 1} 7.20 x 4.50 in, full projection lift across
curves ({cmd:p1..p4 0.50/0.46/0.48/0.46}, {cmd:p/pline 0.46}, {cmd:p5..15}
scaled up), reference lines ({cmd:xyline 0.28}, {cmd:refline 0.30}), darker
axes/grids ({cmd:#374151 0.24} / {cmd:#DAE0E8 0.22}), %24 CI clouds, larger
typography ({cmd:heading 4.30}, {cmd:subheading 4.05}, {cmd:key_label 3.72},
{cmd:pbarlabel/plabel 3.45}, {cmd:note 3.35}, {cmd:axis_title_gap 1.55}), and
{cmd:1.12x} polish key scaling for Beamer/projector talks.{p_end}

{phang}
{opt palette(string)} selects one of 8 palettes (see
{help figset##palettes:Palettes} below). Backward alias {bf:oxford} maps
cleanly to {bf:forest}.

{phang}
{opt barstyle(string)} sets fill assignment unified across {cmd:graph bar},
{cmd:graph hbar}, {cmd:twoway bar}, {cmd:twoway rbar}, and stacked bars using
pure-white {cmd:0.18} dividers (invisible on white canvas for flat bars, crisp
hairline breath-seams on stacked bars): {bf:categorical} (default on all
chromatic palettes; curated 3-bar triads at {cmd:%88}, {bf:cblind} {cmd:%86},
passing both Rec.601 min gap >= 21.8 and CIE L* min dL* >= 8.4), {bf:ladder}
(default on {bf:mono}: wide-gamut 9-step grayscale progression repeated across
1-15 with 3-bar Rec.601 55.3 / dL* 20.3 and 4-bar Rec.601 38.4 / dL* 15.9,
automatically protecting pale bars > Gray 190 with darker slate edge
{cmd:"148 156 166"}; on chromatic palettes, a 1-4 dark-to-light shade ramp with
categorical fallback on 5-15), {bf:diverging} (3-class semantic triad: muted
petrol blue / cool neutral gray / warm terracotta at {cmd:%88}, composited
grayscale 111.9 / 204.3 / 147.3, Rec.601 min gap 35.4, CIE dL* 11.6, Machado
CVD dE76 36.6 / 34.1 / 39.5), or {bf:diverging_rev} (reverses the diverging
triad). For 4+ categorical bars that must survive B&W printing, prefer
{cmd:palette(mono)}, {cmd:barstyle(ladder)}, or direct {cmd:blabel(bar)}
annotations. For grouped bars containing tiny shares (e.g., 0%, 0.54%, 1.4%)
or negative values, prefer external {cmd:blabel(bar)} values and an explicit
denominator note rather than dropping small classes silently; see
{cmd:examples/demo_stage2_quality.do}.

{phang}
{opt spines(string)} toggles {bf:open} (default: top/right axis spines
suppressed, retreating {cmd:#4B5563} {cmd:0.18} axes, print-safe {cmd:#E4E8EE}
{cmd:0.18} solid major horizontal grid) vs. {bf:box} (4-sided closed thin frame
{cmd:#4B5563} {cmd:0.18}, {cmd:#374151} {cmd:0.22} under {bf:slides}, major
vertical & horizontal grids off, ideal for heatmaps/spatial boundaries).

{phang}
{opt markstyle(string)} selects scatter marker rendering across all 15 series:

{p 8 12 2}{bf:jewel} {hline 1} (Default) Mineral gem effect pairing a
lightened translucent interior ({cmd:22%} white blend at {cmd:%76} opacity)
with a fine darkened outer rim ({cmd:22%} black blend at {cmd:%94} opacity,
{cmd:linewidth 0.20}; {bf:slides} {cmd:0.24}) and calibrated symbol sizes
({cmd:1.12-1.28}), keeping dense overlapping clusters airy and clearly
separated.{p_end}
{p 8 12 2}{bf:clean} {hline 1} Bright white-filled hollow rings
({cmd:255 255 255%96} interior, saturated series-color {cmd:0.36} outline,
uniform {cmd:symbolsize 1.18}; {bf:slides} {cmd:0.40}/{cmd:1.32}), suited for
extremely high-N scatter clouds or clean open markers.{p_end}
{p 8 12 2}{bf:contrast} {hline 1} Enlarged markers ({cmd:1.38/1.36/1.32/1.38},
{cmd:0.22} rim; {bf:slides} {cmd:+0.14}/{cmd:0.26}) with hue-faithful
alternating bright-vs-dark luminance contrast across all 8 palettes (fill
{it:Delta L*} 36.2-51.3), pairing deep rich dark fills with airy luminous tints
and softened mid-light rims for crisp separation in color and B&W.{p_end}

{phang}
{opt fillstyle(string)} controls filled-region contrast across {cmd:graph box},
overlaid {cmd:twoway area} / {cmd:rarea}, and multi-group overlaid histogram
tokens returned by {cmd:figset colors}:

{p 8 12 2}{bf:default} {hline 1} (Default) Airy {bf:acadfig} box ({cmd:%72}
fill, {cmd:0.24} rim, {cmd:0.84} outliers), area ({cmd:%20} fill, {cmd:0.36}
solid outline), and histogram fills; preserves 5-character {cmd:_af6_*} scheme
codes.{p_end}
{p 8 12 2}{bf:contrast} {hline 1} Extends the exact same hue-faithful
dark-vs-light polarity across all 8 palettes: grouped {cmd:graph box}
({it:Delta L*} 36.1-51.7 with {cmd:0.28} outlines and matching dark/light
outlier markers), overlaid {cmd:twoway area} ({it:Delta L*} 20.6-28.9 with
strictly {cmd:solid} outlines and {cmd:0.40} linewidth; {bf:slides}
{cmd:0.48}), and gentle overlaid histogram tokens
{cmd:r(hist1..12)} / {cmd:r(histline1..12)} ({it:Delta L*} 22.7-29.7). Combine
with {cmd:preset(contrast)} to enable both {cmd:markstyle(contrast)} and
{cmd:fillstyle(contrast)} in one line (see
{cmd:examples/demo_v270_fillstyle_contrast.do}).{p_end}

{phang}
{opt histstyle(string)} controls histogram and bar border weights:

{p 8 12 2}{bf:default} {hline 1} Airy editorial outlines
({cmd:linewidth histogram 0.14}, {cmd:pbar 0.18}, {cmd:inside}-aligned
histogram stroke with {cmd:%76} fill + {cmd:%56} subtle border; {bf:slides}
{cmd:0.18}/{cmd:0.20}) for clean 10-40 bin histograms and white-seam bars.{p_end}
{p 8 12 2}{bf:crisp} {hline 1} Ultra-fine hairline edges
({cmd:linewidth histogram 0.10}, {cmd:linewidth pbar 0.14}) tailored for dense
narrow-bin histograms (e.g., 50-200+ bin bunching charts) where thicker strokes
would obscure bar interiors.{p_end}

{dlgtab:Fonts & mixed-script typesetting}

{phang}
{opt font(string)} leaves persistent {cmd:graph set} device fonts untouched
under bare {cmd:figset}, {bf:default}, and mixed-font modes
({bf:simsun_times}/{bf:mixed}/{bf:cn_en}, {bf:arial_times}/{bf:sans_serif},
{opt cnfont()}, {opt enfont()}). Mixed-font modes rely strictly on in-graph
SMCL {cmd:{c -(}fontface ...{c )-}} tags. Passing an explicit device font
({bf:dengxian}, {bf:yahei}, {bf:simsun}, or another installed OS font face)
snapshots readable device settings ({cmd:pdf}, {cmd:svg}, and {cmd:window}
only when reliably readable) before writing persistent {cmd:graph set} values
and prints a notice; devices whose prior settings cannot be read back reliably
(such as {cmd:graph set window} in console/batch Stata) are left unchanged by
default. Use {cmd:figset, restore} to revert saved device changes.

{phang}
{opt cnfont(string)} and {opt enfont(string)} customize the CJK and
Latin/numeric/Greek font families (defaulting to {bf:SimSun} and
{bf:Times New Roman}) and automatically activate mixed-script mode
({cmd:FIGSET_MIXED=1}). Tip: passing {cmd:enfont("Georgia")} embeds a full
TrueType subset in PDF so Greek symbols ({it:tau}), multiplication signs
({cmd:×}), and en-dashes ({cmd:–}) avoid Base-14 fallback to system sans fonts.

{phang}
{opt fontscope(string)} controls which graph text elements receive mixed-font
SMCL splitting: {bf:titles} (default: titles, subtitles, facet {cmd:by()}
subtitles, notes, axis titles, {cmd:text()}, colorbar {cmd:ztitle}, and legend
labels) or {bf:labels} (opt-in: additionally rewrites non-ASCII custom or
categorical axis labels via direct tick-label updates while keeping numeric
ticks intact, preserving exact {cmd:graph hbar} bar-center coordinates,
remaining idempotent across repeated {cmd:polish} calls, and atomically rolling
back on failure). Works in {cmd:figset set}, {cmd:figset polish}, or unified
{cmd:figset, ...}.

{phang}
{opt mathitalic} and {opt nomathitalic} control sticky math italics
({cmd:FIGSET_MATHIT}) during mixed-font splitting: {opt mathitalic} wraps
isolated single Latin letters (e.g., {it:t}, {it:x}, {it:N}) and Greek
symbols (e.g., {it:tau}, {it:beta}) in {cmd:{c -(}it:...{c )-}}, while
automatically protecting multi-letter uppercase acronyms ({cmd:ATE},
{cmd:DID}, {cmd:CI}, {cmd:ATT}) and bold panel prefixes
({bf:(a)}-{bf:(h)}, {bf:(A)}-{bf:(H)}) upright. Numeric en-dashes
({cmd:2010–2023}, U+2013) stay in the English/numeric run without wide CJK
gaps, while Chinese em-dashes ({cmd:——}, U+2014) remain in the CJK run. Note:
{opt mathitalic} remains sticky across subsequent graphs until cleared by
{opt nomathitalic}, bare {cmd:figset}, {cmd:figset, font(default)}, or
{cmd:figset, reset}.

{dlgtab:Post-plot polish, overrides & export}

{phang}
{opt polish} triggers the full post-plot pipeline (auto-legend layout & CJK
centering, {cmd:noticks}/categorical gap cleanup, active mixed-font
splitting, and optional export).

{phang}
{opt autolegend} and {opt noautolegend} explicitly enable or skip automated
legend column sizing & CJK centering. When {opt polish} is called,
{opt autolegend} runs by default unless {opt noautolegend} is supplied. Passing
{opt autolegend} without {opt polish} formats only the legend without
modifying axis gaps or mixed fonts.

{phang}
{opt legendcols(integer)} locks legend column count to the given integer
while still applying key sizing, spacing, and CJK centering fixes (forces
{cmd:cols >= 4} compact spacing when {cmd:cols >= 4}).

{phang}
{opt legendpos(string)} moves the legend clock direction: accepts
{bf:bottom} ({cmd:6}), {bf:top} ({cmd:12}), {bf:right} ({cmd:3}),
{bf:left} ({cmd:9}), or any integer {cmd:1-12}.

{phang}
{opt xsize(real)} / {opt ysize(real)} and {opt title(text)} /
{opt xtitle(text)} / {opt ytitle(text)} modify declared output size (inches)
and override graph text on the active (or {opt name()}) graph in memory
prior to font splitting and export.

{phang}
{opt name(grname)} specifies which in-memory graph to polish or export
(default: active graph).

{phang}
{opt export(stem)} writes all unique formats in {opt formats(string)} (inherits
explicit session {opt exportformats()} or defaults to {bf:"png pdf"}; accepts
any space- or comma-separated subset of {bf:png pdf svg eps gph}, where
{bf:gph} runs {cmd:graph save} and raster/vector formats run
{cmd:graph export}). Trailing extensions in {it:stem} are automatically
stripped. Formats are staged to unique temporary files in the target
directory, verified (magic header & size), and committed with rollback on
failure. PNG pixel width equals {it:round(declared_xsize * dpi)} (inherits
{opt exportdpi()} or defaults to {cmd:450}; validated against Stata's
8..16,000 px limit; Stata leaves PNG {cmd:pHYs} metadata at ~96 DPI while
vector PDF preserves declared physical inches). Per-call {opt formats()} and
{opt dpi()} never overwrite session defaults set via {opt exportformats()} /
{opt exportdpi()}; supplying {opt formats()} or {opt dpi()} without
{opt export()} remains an error ({cmd:r(198)}).

{phang}
{opt replace} and {opt noreplace} explicitly permit or forbid overwriting
existing target files (including {it:<stem>_bw.png} when {opt bwcheck} is
active). {opt noreplace} aborts with {cmd:r(602)} before modifying the graph
or disk if any target exists. Omitting both currently preserves backward
compatibility with a transitional notice.

{phang}
{opt bwcheck} (Windows only, active when {bf:png} is included in
{opt formats()}) uses an isolated per-call temporary PowerShell script calling
.NET {cmd:System.Drawing} to render perceptual grayscale verification image
{it:<stem>_bw.png} ({cmd:0.299R + 0.587G + 0.114B}). If PNG is absent or the
platform is non-Windows, {opt bwcheck} explicitly reports that it was skipped;
failed runs never report stale pre-existing grayscale files as success.

{phang}
{opt strict} promotes automatic {cmd:polish} or {cmd:bwcheck} failures to
non-zero errors and prevents partial export. Explicit requests (missing
target graph, {opt xsize()}/{opt ysize()}, {opt title()}/{opt xtitle()}/
{opt ytitle()}, {opt legendcols()}/{opt legendpos()}, or explicit mixed-font
write-back errors) always return a non-zero code and halt export.


{marker palettes}{...}
{title:Built-in 8 Curated Palettes}

{pstd}
All 8 themes define 12 audited base series (repeating across 13-15) verified
by {cmd:tests/audit_palettes.do} (W3C WCAG 2.2 sRGB contrast against
{cmd:#FFFFFF}, IEC sRGB-to-D65 CIELAB {it:dL*}, and Machado 2009 severity=100
CVD simulation with 8-bit quantization prior to {it:dE76}). Base-color
1-12 contrast ratios exceed the WCAG 3.0 non-text threshold (lowest across all
8 palettes is ~3.17, unrounded 3.168 on {bf:arctic} #4). For 2-4 series,
prefer the core 1-4 colors; for 5+ series, combine colors with the built-in
distinct dash patterns, filled/hollow symbols, or direct labels. Note that
base-color metrics apply to opaque strokes/markers and do not replace checks
on translucent bar fills or confidence bands, nor do CVD simulations replace
testing with readers:

{p 8 12 2}{bf:classic} {hline 1} (Default) Nordic Editorial Petrol Blue
({cmd:#1E5874}) x Warm Terracotta ({cmd:#B05236}) x Nordic Mist Blue
({cmd:#608CAE}) x Deep Slate Charcoal ({cmd:#2E3844}); minCR(1-12) 3.584,
min dL*(1-4) 10.03, CVD dE(1-4) 17.92/16.83/20.56, CVD dE(1-12) 7.52/4.50/6.92.
Curated airy bars 1-3 render at grayscale 137.6 / 171.7 / 204.0 (Rec.601 min
gap 32.2, CIE dL* 10.7, CVD dE76 27.6/24.5/26.0); borderless CI cloud at %20
achieves 14.1% ink (CR 1.37).{p_end}
{p 8 12 2}{bf:cblind} {hline 1} Extended Okabe-Ito multi-hue Cobalt Blue
({cmd:#0068B0}) x Vermilion Orange ({cmd:#D55E00}) x Sea-Teal Green
({cmd:#009E73}) x Charcoal Slate ({cmd:#303A46}); minCR(1-12) 3.421, min
dL*(1-4) 3.56, CVD dE(1-4) 37.30/37.35/19.79, CVD dE(1-12)
1.65/5.31/5.10 (nearest pairs 5-10, 2-6, 1-11). Print-calibrated airy bar triad
keeps Candidate 6A on bar 3 ({cmd:"5 113 91"%86}, leaving {cmd:p3line}
unchanged) so bars 1-3 achieve grayscale 139.0 / 192.7 / 103.0 (Rec.601 min
gap 36.0, CIE dL* 11.7, rendered bar CVD dE76 39.0/34.1/15.0).{p_end}
{p 8 12 2}{bf:forest} {hline 1} Forest Pine Green ({cmd:#106A3E}) x Antique
Copper Gold ({cmd:#AE6014}) x Royal Slate Blue ({cmd:#245C98}) x Cool Stone
Slate ({cmd:#7C8690}) (alias {bf:oxford}); minCR(1-12) 3.704, min dL*(1-4)
0.81, CVD dE(1-4) 28.00/28.33/11.73; curated bars 1-3 grayscale 113.5 / 178.8 /
200.7 (Rec.601 21.8, dL* 8.4).{p_end}
{p 8 12 2}{bf:arctic} {hline 1} Polar Glacier Cyan ({cmd:#1286A8}) x Dark
Granite Slate ({cmd:#424E62}) x Polar Crimson Focal ({cmd:#C62A46}) x Silver
Frost; minCR(1-12) 3.168 (~3.17), min dL*(1-4) 7.46, CVD dE(1-4)
20.15/13.31/23.96; curated bars 1-3 grayscale 140.5 / 102.3 / 193.4 (Rec.601
38.2, dL* 15.2).{p_end}
{p 8 12 2}{bf:sienna} {hline 1} Burnt Copper-Sienna ({cmd:#B04614}) x Warm
Limestone ({cmd:#847C74}) x Deep Petrol-Teal ({cmd:#125C68}) x Espresso Umber;
minCR(1-12) 3.311, min dL*(1-4) 8.18, CVD dE(1-4) 28.21/21.24/32.32; curated
bars 1-3 grayscale 155.5 / 200.7 / 99.0 (Rec.601 45.2, dL* 16.8).{p_end}
{p 8 12 2}{bf:scarlet} {hline 1} Lacquer Crimson ({cmd:#CC1830}) x Steel Blue
({cmd:#4A7CAC}) x Jet Charcoal Ink ({cmd:#1A202A}) x Pewter Slate; minCR(1-12)
3.314, min dL*(1-4) 6.71, CVD dE(1-4) 27.52/22.91/26.33; curated bars 1-3
grayscale 116.8 / 193.5 / 80.9 (Rec.601 35.9, dL* 14.8) with neutral-slate CI
cloud (14.7% ink, CR 1.40).{p_end}
{p 8 12 2}{bf:burgundy} {hline 1} Burgundy Wine ({cmd:#7A2A44}) x Fog Pewter
({cmd:#68727E}) x Dusty Plum ({cmd:#72508E}) x Deep Plum Ink ({cmd:#2E2A40});
minCR(1-12) 3.236, min dL*(1-4) 7.58, CVD dE(1-4) 20.55/11.30/18.79; curated
bars 1-3 grayscale 124.6 / 189.8 / 155.6 (Rec.601 31.0, dL* 10.8).{p_end}
{p 8 12 2}{bf:mono} {hline 1} 12-step Obsidian-to-Silver grayscale (defaults
to wide-gamut {cmd:barstyle(ladder)} with 3-bar Rec.601 55.3 / dL* 20.3,
4-bar Rec.601 38.4 / dL* 15.9, and slate {cmd:"148 156 166"} edge protection
on pale bars > Gray 190); minCR(1-12) 3.587, min dL*(1-4) 11.15.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}1. Default academic baseline + two-step polish:{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset}{p_end}
{phang2}{stata twoway (scatter price weight if !foreign) (scatter price weight if foreign) (lfit price weight if !foreign) (lfit price weight if foreign)}{p_end}
{phang2}{stata figset, polish}{p_end}

{pstd}2. Wide layout with automatic key scaling & Times New Roman math
italics (add {opt export()} to save exact-DPI files):{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset}{p_end}
{phang2}{stata figset, style(wide) palette(classic)}{p_end}
{phang2}{cmd:twoway (scatter price weight if !foreign)}
{cmd:(scatter price weight if foreign), title("(a) Price vs. Weight")}
{cmd:xtitle("Weight x") ytitle("Price y")}
{cmd:legend(order(1 "Dom" 2 "For"))}{p_end}
{pin2}{it:({stata `"twoway (scatter price weight if !foreign) (scatter price weight if foreign), title("(a) Price vs. Weight") xtitle("Weight x") ytitle("Price y") legend(order(1 "Dom" 2 "For"))"':click to run})}{p_end}
{phang2}{stata figset, polish font(arial_times) mathitalic}{p_end}
{phang2}{cmd:. figset, polish font(arial_times) mathitalic export("out/fig_wide")}
{cmd:formats("png pdf") dpi(450) bwcheck}{p_end}

{pstd}3. Dense histogram ({opt histstyle(crisp)}) or hollow clean scatter
({opt markstyle(clean)}):{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset}{p_end}
{phang2}{stata figset, palette(cblind) histstyle(crisp) markstyle(clean)}{p_end}
{phang2}{stata histogram mpg, bin(20) percent}{p_end}

{pstd}4. Multi-panel {cmd:graph combine} pairing workflow (polish each subplot
BEFORE combining):{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset}{p_end}
{phang2}{stata figset, style(compact) palette(classic)}{p_end}
{phang2}{cmd:twoway (scatter mpg weight if !foreign)}
{cmd:(lfit mpg weight if !foreign), title("(a) Domestic")}
{cmd:legend(order(1 "Obs" 2 "Fit")) name(p1, replace)}{p_end}
{pin2}{it:({stata `"twoway (scatter mpg weight if !foreign) (lfit mpg weight if !foreign), title("(a) Domestic") legend(order(1 "Obs" 2 "Fit")) name(p1, replace)"':click to run})}{p_end}
{phang2}{stata figset, polish font(arial_times) mathitalic name(p1)}{p_end}
{phang2}{cmd:twoway (scatter mpg weight if foreign)}
{cmd:(lfit mpg weight if foreign), title("(b) Foreign")}
{cmd:legend(order(1 "Obs" 2 "Fit")) name(p2, replace)}{p_end}
{pin2}{it:({stata `"twoway (scatter mpg weight if foreign) (lfit mpg weight if foreign), title("(b) Foreign") legend(order(1 "Obs" 2 "Fit")) name(p2, replace)"':click to run})}{p_end}
{phang2}{stata figset, polish font(arial_times) mathitalic name(p2)}{p_end}
{phang2}{cmd:graph combine p1 p2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05)}
{cmd:title("Subsample Comparison (N=74)") name(comb, replace)}{p_end}
{pin2}{it:({stata `"graph combine p1 p2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) title("Subsample Comparison (N=74)") name(comb, replace)"':click to run})}{p_end}
{phang2}{stata figset, polish font(arial_times) mathitalic name(comb)}{p_end}

{pstd}5. Query canonical palette colors (read-only) and configure batch export
defaults:{p_end}
{phang2}{stata figset colors, palette(classic)}{p_end}
{phang2}{cmd:. figset, style(wide) exportformats("png pdf gph") exportdpi(320)}{p_end}
{phang2}{stata figset, query}{p_end}
{phang2}{stata figset, reset}{p_end}

{pstd}6. Preset + subcommand workflow with {opt fontscope(labels)}, cross-session {cmd:figset use}, and read-only publication check:{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset set, preset(journal_cn)}{p_end}
{phang2}{cmd:twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), title("Price vs. MPG") legend(order(1 "Domestic" 2 "Foreign")) name(g1, replace)}{p_end}
{phang2}{cmd:. figset polish g1, legendcols(2) fontscope(labels)}{p_end}
{phang2}{cmd:. figset export g1 using "out/fig1", replace}{p_end}
{phang2}{cmd:. figset check g1 using "out/fig1", printwidth(160) minfontsize(7)}{p_end}
{phang2}{cmd:. figset use "out/fig1.gph", name(g1_reopen) replace}{p_end}
{phang2}{stata figset restore}{p_end}


{marker remarks}{...}
{title:Technical Remarks & Stored Results}

{pstd}
1. {it:Multi-line textboxes and author formatting in mixed mode}: Mixed-font
splitting reads all lines of each textbox (titles, subtitles, notes, axis
titles, and legend labels), preserves line order, blank lines, nested
subscripts/superscripts ({cmd:{c -(}sup:...{c )-}}, {cmd:{c -(}sub:...{c )-}}),
and manual author emphasis ({cmd:{c -(}bf:...{c )-}}, {cmd:{c -(}it:...{c )-}},
{cmd:{c -(}ul:...{c )-}}, custom {cmd:{c -(}fontface ...{c )-}}), and is
idempotent across repeated {cmd:polish} calls. Textboxes containing unbalanced
braces or unsupported SMCL directives are skipped intact with a notice. All
lines are prepared in memory before write-back; any write-back failure rolls
back the original text array and halts export.

{pstd}
2. {it:Stored results (rclass)}: {cmd:figset} preserves estimation results
{cmd:e()} and stores structured metadata in {cmd:r()}: scalars
{cmd:r(n_processed)}, {cmd:r(n_skipped)}, {cmd:r(n_failed)}, and (when
applicable) {cmd:r(dpi)}, {cmd:r(effective_dpi)}, {cmd:r(png_width)},
{cmd:r(xsize)}, {cmd:r(ysize)}, {cmd:r(restored)}, {cmd:r(n_cleared)};
macros {cmd:r(mode)}, {cmd:r(graph)}, {cmd:r(scheme)}, {cmd:r(style)},
{cmd:r(palette)}, {cmd:r(barstyle)}, {cmd:r(spines)}, {cmd:r(markstyle)},
{cmd:r(fillstyle)}, {cmd:r(histstyle)}, {cmd:r(font)}, {cmd:r(preset)} (when preset used),
{cmd:r(export_formats)}, {cmd:r(processed_objs)}, {cmd:r(skipped_objs)},
{cmd:r(failed_objs)}, {cmd:r(exported_files)}, and {cmd:r(bwcheck_status)},
plus scalar {cmd:r(export_dpi)}. Under {cmd:figset colors}, {cmd:r()}
additionally returns {cmd:r(n_colors)}, {cmd:r(fillstyle)}, {cmd:r(c1)}-{cmd:r(c12)} (opaque base
RGB), {cmd:r(bar1)}-{cmd:r(bar12)}, {cmd:r(barline1)}-{cmd:r(barline12)},
{cmd:r(box1)}-{cmd:r(box12)}, {cmd:r(boxline1)}-{cmd:r(boxline12)},
{cmd:r(ci1)}-{cmd:r(ci12)}, {cmd:r(mfill1)}-{cmd:r(mfill12)},
{cmd:r(mrim1)}-{cmd:r(mrim12)}, {cmd:r(area1)}-{cmd:r(area12)},
{cmd:r(arealine1)}-{cmd:r(arealine12)}, {cmd:r(hist1)}-{cmd:r(hist12)},
{cmd:r(histline1)}-{cmd:r(histline12)},
{cmd:r(ci_area)}, {cmd:r(ci_arealine)}, {cmd:r(ci2_area)},
{cmd:r(hist_fill)}, {cmd:r(hist_rim)}, {cmd:r(hist_baropt)},
{cmd:r(ci_capopt)}, {cmd:r(ci2_capopt)}, semantic neutrals {cmd:r(shade)},
{cmd:r(refline)}, {cmd:r(baseline)}, {cmd:r(ink)}, {cmd:r(muted_text)},
{cmd:r(contour_begin)}, and {cmd:r(contour_end)}. Under {cmd:figset check},
{cmd:r()} returns {cmd:r(status)} ({cmd:"ok"}|{cmd:"warn"}|{cmd:"unchecked"}),
{cmd:r(warning_items)}, {cmd:r(unchecked_items)}, {cmd:r(n_warnings)},
{cmd:r(n_unchecked)}, {cmd:r(printwidth_mm)}, {cmd:r(minfontsize_pt)},
{cmd:r(declared_xsize)}, {cmd:r(declared_ysize)}, {cmd:r(bar_gray_min_gap)},
{cmd:r(bar_gray_pair)}, {cmd:r(bar_lstar_min_gap)}, {cmd:r(bar_lstar_pair)},
{cmd:r(bar_base_gap)} (1 if {cmd:twoway bar}/{cmd:rbar} hovers above X-axis,
0 if flush), {cmd:r(png_width_px)}, {cmd:r(png_height_px)},
{cmd:r(png_phys_dpi)}, {cmd:r(png_effective_dpi)}, {cmd:r(png_print_dpi)},
{cmd:r(pdf_width_in)}, {cmd:r(pdf_height_in)}, {cmd:r(pdf_fonts_embedded)},
{cmd:r(pdf_fonts_unembedded)}, {cmd:r(pdf_min_font_pt)} (body min),
{cmd:r(pdf_raw_min_font_pt)}, {cmd:r(pdf_script_min_font_pt)},
{cmd:r(scaled_min_font_pt)}, {cmd:r(scaled_script_min_font_pt)},
{cmd:r(pdf_min_font_name)}, {cmd:r(pdf_min_font_text)},
{cmd:r(pdf_script_min_text)}, {cmd:r(pdf_cjk_split)},
{cmd:r(pdf_cjk_split_fonts)}, {cmd:r(pdf_cjk_split_samples)},
{cmd:r(pdf_clipped_count)}, {cmd:r(pdf_clipped_samples)},
{cmd:r(is_upscaling)}, {cmd:r(n_unpolished_subs)},
{cmd:r(scale_factor)}, {cmd:r(gph_type)}, and {cmd:r(gph_editable)}.

{pstd}
3. {it:Object x Output Format font support & PDF embedding (measured on
Windows Stata 18.0 under} {opt font(simsun_times) mathitalic}{it:)}:

{p 8 12 2}- {bf:Titles, subtitles, by() facet subtitles, xtitle/ytitle, ztitle (clegend), text() annotations, legend labels, notes}:
Mixed SMCL splitting applies by default across PNG, PDF, SVG, and reloaded GPH.
In PDF, CJK runs embed TrueType subset {cmd:HPDF*+SimSun} ({cmd:/FontFile2});
ASCII Latin/digits/parentheses map to PDF Base-14 Type-1 {cmd:Times-Roman} /
{cmd:Times-Bold} / {cmd:Times-Italic} ({bf:not embedded}); non-WinAnsi symbols
inside Times runs (such as Greek {it:tau}, {cmd:×}, or Unicode minus U+2212)
fall back to an installed system TrueType subset unless {cmd:enfont("Georgia")}
is chosen. In SVG, explicit {cmd:'SimSun'}, {cmd:'Times New Roman'}, and
{cmd:font-style="italic"} styles, UTF-8 CJK/en-dash/em-dash/Greek glyphs,
{cmd:panelstrip} {cmd:#F4F6F9} strips, segmented dashed curves, and vector
{cmd:fill-opacity} transparency are all preserved without font embedding (viewer
fonts required). In EPS, Stata's 8-bit PostScript engine preserves exact
{cmd:%%HiResBoundingBox} physical inches and Base-14 {cmd:Times}/{cmd:Helvetica}
for pure-ASCII English figures without translucent overlays, but strips {cmd:%}
opacity to 100% opaque RGB and substitutes {cmd:?} for CJK and non-WinAnsi
glyphs; use PDF (or SVG) for bilingual CJK figures or any translucent
{cmd:jewel}/{cmd:contrast}/{cmd:ci_area} graphics.{p_end}
{p 8 12 2}- {bf:Category axes (over()) & custom non-ASCII tick labels}:
Left intact under default {cmd:fontscope(titles)} (ASCII uses {cmd:Helvetica},
CJK falls back to {cmd:HPDF*+DengXian}); unified into {bf:SimSun} +
{bf:Times New Roman} across PNG, PDF, and reloaded GPH when opt-in
{cmd:fontscope(labels)} is supplied.{p_end}
{p 8 12 2}- {bf:Numeric axis ticks, blabel(bar), & mlabel()}: Left intact by
{cmd:polish} by design (preserving Stata's native device fonts without altering
persistent {cmd:graph set} preferences); exported as unembedded PDF Base-14
{cmd:Helvetica} (SVG {cmd:'Helvetica'}). Authors requiring uniform serif
digits across numeric ticks and {cmd:mlabel()} may explicitly invoke
{cmd:font("Times New Roman")} for the session and revert via
{cmd:figset restore}.{p_end}
{p 8 12 2}- {bf:Subplots in graph combine}: Preserve whatever SMCL tags were
locked by {cmd:figset, polish} prior to combining; running {cmd:polish} on
the outer combined graph updates outer titles/notes only.{p_end}
{p 8 12 2}- {bf:Device-font scope}: {cmd:graph set window} exposes no
programmatic {cmd:r()} readback in Stata and is left untouched in
console/batch mode even when an explicit device font is requested.{p_end}

{pstd}
4. {it:Stata plotting quirks & empirical best-practice recipes (v3.2.0)}:

{p 8 12 2}- {bf:Unshaded clean} {cmd:rcap} {bf:intervals (default) vs. opt-in} {cmd:rarea} {bf:CI bands}:
Use {cmd:pstyle(p1)}..{cmd:pstyle(p15)} on {cmd:twoway rcap}/{cmd:rspike}
({cmd:(rcap lo hi x, pstyle(p1)) (connected y x, pstyle(p1))}) to inherit
refined same-color {cmd:%72} solid whiskers ({cmd:0.22} default / {cmd:0.20}
compact / {cmd:0.28} slides) across all 15 series with zero shaded fill and
zero manual RGBs. To add an optional borderless {cmd:%20} CI cloud behind the
whiskers, prepend {cmd:(rarea lo hi x, sort pstyle(ci))} or
{cmd:pstyle(ci2)} (or pass {cmd:fcolor("`r(ci_area)'") lwidth(none)} -- never
{cmd:lcolor(none)}, which causes Stata to drop the fill). Because
{cmd:pstyle(ci)} keeps {cmd:linewidth ci_area none} for borderless
{cmd:rarea}, pass {cmd:pstyle(p1)} or {cmd:lwidth(0.22)} if you use
{cmd:twoway lfitci ..., ciplot(rcap)}.{p_end}
{p 8 12 2}- {bf:White-seam} {cmd:twoway bar}/{cmd:rbar} {bf:& flush-zero baseline}:
Pass {cmd:pstyle(p1bar)}, {cmd:pstyle(p2bar)}, {cmd:pstyle(p3bar)} (not
{cmd:pstyle(p1)}) on {cmd:twoway bar}/{cmd:rbar} layers to inherit airy
white-seam bar fills directly without querying RGBs; pair with
{cmd:figset polish, barbase} (or {cmd:plotregion(margin(b=0))}) so bars sit
flush on the X-axis. For narrow stacked segments, place tiny middle-segment
labels beside the bar in matching series ink and float tiny top-segment labels
above the cap. For dense {cmd:twoway bar} bunching histograms, unpack
{cmd:r(hist_baropt)} alongside {cmd:r(shade)} and {cmd:r(refline)} from
{cmd:figset colors}.{p_end}
{p 8 12 2}- {bf:Dense multi-line plots, ranked-bar cutoffs & aligned combines}:
When plotting 20+ discrete periods across multiple converging series, draw
{cmd:connected ... if mk} at spaced intervals plus endpoints to prevent marker
clumping while keeping combined line+marker legend keys. On densely labeled
ranked bars, replace horizontal {cmd:yline()} cutoffs that slice through bar
value labels with a short vertical dashed divider ({cmd:pci}) placed between
adjacent bars plus a whitespace callout. In side-by-side {cmd:graph combine}
panels, match legend row counts across subplots so X-axis baselines stay level.{p_end}
{p 8 12 2}- {bf:Multi-group overlaid} {cmd:twoway histogram}: Native
{cmd:twoway (histogram x1) (histogram x2)} defaults both layers to the single
{cmd:histogram} style; attach {cmd:pstyle(p1)} / {cmd:pstyle(p2)} or query
{cmd:figset colors, fillstyle(contrast)} ({cmd:fcolor("`r(hist1)'") lcolor("`r(histline1)'")})
for distinct overlaid series.{p_end}
{p 8 12 2}- {bf:Choosing} {cmd:r(c#)} {bf:vs.} {cmd:r(bar#)} {bf:from} {cmd:figset colors}:
Use {cmd:r(c#)} (opaque base RGB) for lines, scatter rims, error bars, and
reference annotations; use {cmd:r(bar#)} (curated airy fills at {cmd:%88}/{cmd:%86})
and {cmd:r(barline#)} (pure-white seam, or slate on pale {bf:mono} bars) for
manual {cmd:twoway bar}/{cmd:rbar} layers.{p_end}
{p 8 12 2}- {bf:4+ chromatic categorical bars in B&W print}: Curated 3-bar
triads guarantee strong B&W separation (Rec.601 >= 21.8, CIE dL* >= 8.4),
whereas 4+ chromatic categorical bars cannot guarantee pairwise B&W separation
without additional cues; use {cmd:palette(mono)} (4-bar Rec.601 38.4, dL* 15.9),
{cmd:barstyle(ladder)}, or direct {cmd:blabel(bar)} labels.{p_end}
{p 8 12 2}- {bf:EPS opacity & CJK boundaries}: Stata's 8-bit EPS engine strips
{cmd:%} transparency to 100% opaque RGB and replaces CJK/non-WinAnsi characters
with {cmd:?}; export PDF or SVG whenever charts include Chinese text or
translucent {cmd:jewel}/{cmd:contrast}/CI layers.{p_end}

{pstd}
5. {it:Replication-package bundling}: For coauthor-safe reproducibility
without altering global {cmd:PLUS}, copy {cmd:a/}, {cmd:f/}, and {cmd:s/}
into e.g. {cmd:code/acadfig-stata/} and call
{cmd:adopath ++ "code/acadfig-stata"} before {cmd:figset}.


{marker author}{...}
{title:AcadPub Suite, Acknowledgments, Author & License}

{pstd}
{bf:acadfig} ({cmd:acadfig-stata}, formerly {cmd:acadpub} in v2.x) is the Stata
graphics module of the {bf:AcadPub Suite} academic publishing workflow alongside
{bf:acadpaper} (LaTeX/LyX manuscript templates) and {bf:acadtalk-beamer}
(Beamer slide templates).

{pstd}
Inspired by Asjad Naqvi's
{browse "https://github.com/asjadnaqvi/stata-schemepack":stata-schemepack},
Trenton Mize's {bf:cleanplots}, Daniel Bischof's {bf:blindschemes}, Ben
Jann's {bf:grstyle}/{bf:palettes}/{bf:colrspace}, Masataka Okabe & Kei Ito's
CUD, and Paul Tol's scientific color schemes.

{pstd}
Package {bf:acadfig} ({cmd:figset} and scheme {bf:acadfig}) v3.2.0, MIT
License.{break}
Maintainer: {browse "https://github.com/probmetrics":probmetrics}{break}
Repository:
{browse "https://github.com/probmetrics/acadfig-stata":https://github.com/probmetrics/acadfig-stata}{p_end}
