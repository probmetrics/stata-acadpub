{smcl}
{* *! version 2.3.0  16dec2026}{...}
{vieweralsosee "acadpub" "help acadpub"}{...}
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
{right:package {bf:acadpub} v2.3.0 ({browse "https://github.com/probmetrics/stata-acadpub":GitHub})}
{hline}
{title:Title}

{phang}
{bf:figset} {hline 2} Publication-grade Stata graphics configuration, 8 curated high-contrast palettes, 3D translucent jewel/crisp styles, smart bottom legend centering, mixed CJK/Latin typography, and exact-DPI dual export


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:figset} [{cmd:,} {it:pre_plot_options} {it:font_options} {it:post_plot_options} {it:session_options}]

{synoptset 30 tabbed}{...}
{synopthdr:pre_plot_options}
{synoptline}
{synopt:{opt style(string)}}canvas size & weight preset: {bf:default} (5.55x3.60 in), {bf:compact} (4.45x3.35), {bf:wide} (6.80x3.30), {bf:square} (4.20x4.20), {bf:slides} (7.20x4.50){p_end}
{synopt:{opt palette(string)}}8 audited 12-color schemes: {bf:classic} (default), {bf:cblind}, {bf:forest} (alias {bf:oxford}), {bf:arctic}, {bf:sienna}, {bf:scarlet}, {bf:burgundy}, {bf:mono}{p_end}
{synopt:{opt barstyle(string)}}bar fill logic: {bf:categorical} (default for all chromatic palettes) or {bf:ladder} (default for {bf:mono}: continuous gray ramp 1-15; 1-4 shade ramp on color palettes){p_end}
{synopt:{opt spines(string)}}plot framing: {bf:open} (default: top/right hidden + #EAECEF horizontal grid) or {bf:box} (4-sided thin frame, major grids off){p_end}
{synopt:{opt markstyle(string)}}marker depth styling: {bf:jewel} (default: %74 translucent fill + %96 dark rim, width 0.35) or {bf:clean} (white-centered %96 fill + saturated 0.44 outline){p_end}
{synopt:{opt histstyle(string)}}histogram/bar edge thickness: {bf:default} (0.40 hist / 0.28 bar) or {bf:crisp} (0.12 hist / 0.14 bar hairline edges for dense multi-bin histograms){p_end}
{synoptline}

{synopthdr:font_options}
{synoptline}
{synopt:{opt font(string)}}font preset: {bf:default} (Stata native), {bf:simsun_times} (aliases {bf:mixed}, {bf:cn_en}), {bf:arial_times} (alias {bf:sans_serif}), {bf:dengxian}, {bf:yahei}, {bf:simsun}, or any OS font face{p_end}
{synopt:{opt cnfont(string)}}custom CJK font family for mixed-script splitting (default {bf:SimSun}); supplying triggers mixed mode{p_end}
{synopt:{opt enfont(string)}}custom Latin/numeric/Greek font family for mixed-script splitting (default {bf:Times New Roman}); supplying triggers mixed mode{p_end}
{synopt:{opt mathitalic}}sticky toggle: italicize isolated single Latin letters & Greek symbols during mixed-script splitting while keeping bold {bf:(a)-(f)} tags and uppercase acronyms (ATE, DID) upright{p_end}
{synoptline}

{synopthdr:post_plot_options}
{synoptline}
{synopt:{opt polish}}run post-plot legend auto-layout & CJK centering, axis {cmd:noticks}/category text-gap protection, and active mixed-font text splitting on target graph{p_end}
{synopt:{opt autolegend} | {opt noautolegend}}force or suppress automated legend row/col adaptation (default ON whenever {cmd:polish} is called){p_end}
{synopt:{opt legendcols(integer)}}explicitly set legend column count during legend layout instead of automatic estimation{p_end}
{synopt:{opt legendpos(string)}}move legend clock position: {bf:bottom} (6), {bf:top} (12), {bf:right} (3), {bf:left} (9), or clock integers 1-12{p_end}
{synopt:{opt xsize(real)} {opt ysize(real)}}override declared graph width/height (inches) in memory before export{p_end}
{synopt:{opt title(text)} {opt xtitle(text)} {opt ytitle(text)}}override main title, x-axis title, or y-axis title on target graph without re-plotting{p_end}
{synopt:{opt name(grname)}}target a specific named graph in memory (defaults to currently active graph){p_end}
{synopt:{opt export(stem)}}export path prefix without extension (trailing .png/.pdf/.svg/.eps automatically stripped){p_end}
{synopt:{opt formats(string)}}space-separated formats from {bf:png pdf svg eps}; default {bf:"png pdf"}{p_end}
{synopt:{opt dpi(integer)}}PNG target DPI used to compute pixel width {it:round(xsize*dpi)}; default {bf:450}{p_end}
{synopt:{opt bwcheck}}Windows only: when {bf:png} is exported, also render grayscale proof {it:<stem>_bw.png}{p_end}
{synoptline}

{synopthdr:session_options}
{synoptline}
{synopt:{opt query}}display active Stata scheme and all sticky {cmd:$FIGSET_*} session defaults{p_end}
{synopt:{opt reset}}restore Stata's built-in {bf:stcolor} scheme, native device fonts, and factory globals{p_end}
{synoptline}
{p 4 6 2}
{it:Important syntax note:} All {cmd:figset} option names must be spelled in full (e.g., {cmd:palette()}, not {cmd:pal()}; {cmd:polish}, not {cmd:pol}). Requirements: Stata 16.0 or higher (Stata 18 recommended); zero third-party packages.


{marker description}{...}
{title:Description}

{pstd}
{cmd:figset} pairs with {help acadpub:scheme-acadpub.scheme} to provide a complete, zero-dependency publication workflow across quantitative social sciences and empirical research. It enforces pure-white open-spine canvases, plot-area centered borderless bottom legends, four-way B&W orthogonal line/marker distinction (hue + grayscale luminance + dash pattern + filled/hollow symbol), translucent jewel scatters and bars with darker crisp rims, white-divided pie wedges, calibrated title/axis gaps, non-destructive bilingual text splitting, and exact-DPI export.

{pstd}
Calling bare {cmd:figset} (no options) restores the factory baseline ({cmd:scheme=acadpub}, {cmd:style=default}, {cmd:palette=classic}, {cmd:barstyle=categorical}, {cmd:spines=open}, {cmd:markstyle=jewel}, {cmd:histstyle=default}, {cmd:font=default}, and resets mixed/math-italic toggles to off). Whenever non-baseline combinations are chosen, {cmd:figset} deterministically synthesizes and caches a child scheme named {cmd:_ap5_<codes>_<palette>.scheme} in {cmd:c(tmpdir)} inheriting from {bf:acadpub}, without calling {cmd:discard} — so stored estimation results ({cmd:e()}, {cmd:r()}) and in-memory graphs remain untouched.


{marker workflow}{...}
{title:Workflow & Pairing figset with Stata Plotting Commands}

{pstd}
Understanding the separation between {bf:pre-plot scheme state} and {bf:post-plot {cmd:polish} editing} avoids common pitfalls and lets {cmd:figset} integrate cleanly with {cmd:twoway}, {cmd:histogram}, {cmd:graph bar/hbox/box/pie}, {cmd:coefplot}, {cmd:binscatter}, {cmd:by()} facets, and {cmd:graph combine}:

{dlgtab:1. Standard two-step pattern (Single graph)}

{pstd}
Pre-plot options ({opt style()}, {opt palette()}, {opt barstyle()}, {opt spines()}, {opt markstyle()}, {opt histstyle()}) apply to graphs drawn {bf:after} {cmd:figset}; post-plot options ({opt polish}, {opt legendcols()}, {opt export()}, etc.) edit a graph {bf:already in memory}. Always follow the order:

{phang2}1) {it:Before plotting:} {cmd:figset [, pre_plot_options]}{p_end}
{phang2}2) {it:Plot:} {cmd:twoway ...} / {cmd:histogram ...} / {cmd:graph bar ...}{p_end}
{phang2}3) {it:After plotting:} {cmd:figset, polish [font_options export(...)]}{p_end}

{pstd}
Note on mixed-call behavior: If pre-plot options (such as {opt palette(scarlet)}) and post-plot options (such as {opt polish}) are passed in a single call, {cmd:figset} changes the active scheme for {it:future} graphs first and then edits the {it:existing} graph in memory (which keeps the colors it was originally drawn with). Keeping pre-plot setup before the graph command and {cmd:polish}/{cmd:export()} after is strongly recommended.

{dlgtab:2. State persistence across multiple graphs}

{p 8 12 2}{bf:Bare {cmd:figset}:} Resets everything (all pre-plot settings + {cmd:font=default} + turns off {cmd:FIGSET_MIXED} and {cmd:FIGSET_MATHIT}).{p_end}
{p 8 12 2}{bf:Partial pre-plot update (e.g. {cmd:figset, palette(cblind)}):} Updates only {cmd:palette} while preserving your current {cmd:style}, {cmd:spines}, {cmd:markstyle}, {cmd:histstyle}, and sticky font settings. {it:Automatic {cmd:barstyle} rule:} if you switch {cmd:palette()} without passing {opt barstyle()}, {cmd:palette(mono)} automatically activates {cmd:barstyle(ladder)}, whereas any chromatic palette restores {cmd:barstyle(categorical)}.{p_end}
{p 8 12 2}{bf:Pre-plot font binding:} Calling {cmd:figset, font(simsun_times) mathitalic} before plotting marks sticky session flags ({cmd:FIGSET_MIXED=1}, {cmd:FIGSET_MATHIT=1}), so a plain {cmd:figset, polish} after each subsequent graph automatically applies {bf:SimSun} + {bf:Times New Roman} + math italics without repeating font flags. Call bare {cmd:figset} or {cmd:figset, font(default)} to exit mixed-font mode.{p_end}

{dlgtab:3. Exact execution pipeline of polish}

{pstd}
When {cmd:figset, polish} runs on target graph {it:grname} (active graph unless {opt name()} is given), it performs five steps in strict sequence:

{p 8 12 2}Step 1 {hline 1} Apply optional {opt xsize()}/{opt ysize()} and {opt title()}/{opt xtitle()}/{opt ytitle()} overrides.{p_end}
{p 8 12 2}Step 2 {hline 1} Unless {opt noautolegend} is specified, compute smart bottom legend columns using visual character widths (weighting ASCII at 0.65 and wide/CJK glyphs at 2.0, calibrated to active {cmd:c(scheme)} width): 1 item -> 1 col; 2 items -> 1x2 (or 1 col if long); 3 items -> 1x3 (or 2 cols if long); 4 items -> 2x2; 5-12 items -> adaptive 2-5 cols. Detect {cmd:style(wide)} ({cmd:c(scheme)} prefix {cmd:_ap5_w}) to boost {cmd:key_xsize} by 1.60x and widen column/key gaps (and {cmd:style(slides)} by 1.12x). Call {cmd:.legend.repositionkeys}, {bf:then} calculate compact per-label widths and write {cmd:specified_textwidth16} onto labels containing non-ASCII glyphs so Stata stops reserving excess UTF-8 byte padding and keeps Chinese/mixed legends strictly centered on the plot region.{p_end}
{p 8 12 2}Step 3 {hline 1} Inspect category axes ({cmd:grpaxis}, {cmd:supaxis}, {cmd:varaxis}) and any {cmd:twoway} axes drawn with {cmd:noticks} or tick length {cmd:0}; enforce {cmd:tickstyle(textgap(1.65))} so labels never sit flush against the axis line.{p_end}
{p 8 12 2}Step 4 {hline 1} {it:After} legend geometry is locked, if mixed-font mode is requested (via current options or sticky session state), split single-line {cmd:title}, {cmd:subtitle}, axis titles, and legend labels into {cmd:{c -(}fontface ...{c )-}} runs via Mata without touching axis ticks or data encodings.{p_end}
{p 8 12 2}Step 5 {hline 1} Export files via {opt export()} at {it:round(declared_xsize * dpi)} pixels (and generate {it:<stem>_bw.png} if {opt bwcheck} is requested alongside PNG).{p_end}

{dlgtab:4. Multi-panel graph combine and by() facets}

{pstd}
{bf:Important rule for {cmd:graph combine}:} Always run {cmd:figset, polish} on {bf:each individual subplot BEFORE} calling {cmd:graph combine}! Because Stata stores each subplot as an embedded sub-object once combined, pre-polishing each subplot locks its centered CJK {cmd:specified_textwidth16} legend width, {cmd:noticks} gaps, and mixed-script font spans so {cmd:graph combine} preserves them cleanly across all panels. Recommended recipe:

{phang2}1) Set {cmd:figset, style(compact) palette(...)} (enlarged weights calibrated for subpanels).{p_end}
{phang2}2) Draw subplot 1 with {cmd:name(p1, replace)} -> immediately run {cmd:figset, polish [font(simsun_times) mathitalic] name(p1)}.{p_end}
{phang2}3) Repeat for {cmd:p2}, {cmd:p3}, ...{p_end}
{phang2}4) Combine: {cmd:graph combine p1 p2 ..., cols(2) xsize(10.0) ysize(6.6) iscale(0.55) title("...") name(comb, replace)}.{p_end}
{phang2}5) If the outer combined figure has an overall title or shared legend needing mixed-font formatting or DPI export, finish with {cmd:figset, polish name(comb) export("out/fig_comb")} (note: running {cmd:polish} on {cmd:comb} edits outer graph elements and leaves pre-polished subpanels intact).{p_end}

{pstd}
For {cmd:by(...)} faceted graphs, simply draw {cmd:twoway ..., by(...)} and run {cmd:figset, polish} directly on the resulting graph.


{marker options}{...}
{title:Options}

{dlgtab:Pre-plot layout, styling & edge presets}

{phang}
{opt style(string)} selects physical aspect ratio, line weight, legend key proportions, and font scale:

{p 8 12 2}{bf:default} {hline 1} 5.55 x 3.60 in (2498 px at 450 DPI), balanced for academic journals ({cmd:key_label 3.35}, {cmd:legend_key_xsize 7.6}, {cmd:axis_title_gap 0.85}).{p_end}
{p 8 12 2}{bf:compact} {hline 1} 4.45 x 3.35 in, slightly larger titles and ticks ({cmd:heading 4.00}, {cmd:axis_title 3.60}, {cmd:tick_label 3.35}, {cmd:axis_title_gap 0.95}) calibrated for subplots destined for {cmd:graph combine}.{p_end}
{p 8 12 2}{bf:wide} {hline 1} 6.80 x 3.30 in (3060 px at 450 DPI), suited for 15+ period event studies or long time series; automatically enlarges legend line-key widths ({cmd:legend_key_xsize 11.8}, {cmd:legend_key_ysize 3.30}, {cmd:legend_colgap 3.0}) both natively and during {cmd:polish} ({cmd:1.60x}).{p_end}
{p 8 12 2}{bf:square} {hline 1} 4.20 x 4.20 in ({cmd:axis_title_gap 0.72}), suited for scatter parity plots, ROC/policy boundaries, and 2D maps.{p_end}
{p 8 12 2}{bf:slides} {hline 1} 7.20 x 4.50 in, bolder curve widths ({cmd:p1line 0.65}), larger text ({cmd:heading 4.30}, {cmd:key_label 3.72}), and {cmd:1.12x} polish key scaling for Beamer/projector talks.{p_end}

{phang}
{opt palette(string)} selects one of 8 palettes (see {help figset##palettes:Palettes} below). Backward alias {bf:oxford} maps cleanly to {bf:forest}.

{phang}
{opt barstyle(string)} sets fill assignment across {cmd:graph bar}, {cmd:graph hbar}, and stacked bars: {bf:categorical} (default on all chromatic palettes so bar colors match lines/scatters/boxes consistently across figures) vs. {bf:ladder} (default on {bf:mono}: continuous 9-step grayscale luminance progression repeated cleanly across 1-15; on chromatic palettes, creates a 1-4 light-to-dark shade ramp on series 1-4 while falling back to categorical colors on 5-15).

{phang}
{opt spines(string)} toggles {bf:open} (default: top/right axis spines suppressed, faint {cmd:#EAECEF} solid major horizontal grid) vs. {bf:box} (4-sided closed thin frame {cmd:0.24}, major vertical & horizontal grids off, ideal for heatmaps/spatial boundaries).

{phang}
{opt markstyle(string)} selects scatter marker rendering across all 15 series:

{p 8 12 2}{bf:jewel} {hline 1} (Default) Mineral gem effect pairing a lightened translucent interior ({cmd:22%} white blend at {cmd:%74} opacity) with a crisp darkened outer rim ({cmd:22%} black blend at {cmd:%96} opacity, {cmd:linewidth 0.35}) and varied symbol sizes ({cmd:1.25-1.48}), keeping dense overlapping clusters clearly separated.{p_end}
{p 8 12 2}{bf:clean} {hline 1} Bright white-filled hollow rings ({cmd:255 255 255%96} interior, saturated series-color {cmd:0.44} outline, uniform {cmd:symbolsize 1.24}), suited for extremely high-N scatter clouds or clean open markers.{p_end}

{phang}
{opt histstyle(string)} controls histogram and bar border weights:

{p 8 12 2}{bf:default} {hline 1} Balanced outlines ({cmd:linewidth histogram 0.40}, {cmd:pbar 0.28}, {cmd:inside}-aligned stroke, {cmd:%68} fill + {cmd:%94} darker border) for typical 10-40 bin histograms.{p_end}
{p 8 12 2}{bf:crisp} {hline 1} Hairline edges ({cmd:linewidth histogram 0.12}, {cmd:linewidth pbar 0.14}) tailored for dense narrow-bin histograms (e.g., 50-200+ bin bunching charts) where thicker strokes would obscure bar interiors.{p_end}

{dlgtab:Fonts & mixed-script typesetting}

{phang}
{opt font(string)} leaves Stata's built-in font settings untouched at {bf:default}. Passing {bf:dengxian}, {bf:yahei}, {bf:simsun}, or any installed font family name binds Stata's device-level {cmd:window}/{cmd:pdf}/{cmd:svg} font directly (taking effect on graphs drawn or exported afterward). Passing {bf:simsun_times} (aliases {bf:mixed}, {bf:cn_en}) sets {bf:CN=SimSun}, {bf:EN=Times New Roman} and enables mixed-font splitting; passing {bf:arial_times} (alias {bf:sans_serif}) sets {bf:CN=Arial}, {bf:EN=Times New Roman} and enables mixed-font splitting (combinable with {opt cnfont()}).

{phang}
{opt cnfont(string)} and {opt enfont(string)} customize the CJK and Latin/numeric/Greek font families (defaulting to {bf:SimSun} and {bf:Times New Roman}) and automatically activate mixed-script mode ({cmd:FIGSET_MIXED=1}).

{phang}
{opt mathitalic} is a sticky switch ({cmd:FIGSET_MATHIT=1}) active during mixed-font splitting: wraps isolated single Latin letters (e.g., {it:t}, {it:x}, {it:N}) and Greek letters (e.g., {it:τ}, {it:β}) in {cmd:{c -(}it:...{c )-}}, while automatically protecting multi-letter uppercase acronyms ({cmd:ATE}, {cmd:DID}, {cmd:CI}, {cmd:ATT}) and bold panel prefixes ({bf:(a)}-{bf:(f)}) upright. Note: {opt mathitalic} remains sticky across subsequent graphs until cleared by bare {cmd:figset} or {cmd:figset, reset}.

{dlgtab:Post-plot polish, overrides & export}

{phang}
{opt polish} triggers the full post-plot pipeline (auto-legend layout & CJK centering, {cmd:noticks}/categorical gap cleanup, active mixed-font splitting, and optional export).

{phang}
{opt autolegend} and {opt noautolegend} explicitly enable or skip automated legend column sizing & CJK centering. When {opt polish} is called, {opt autolegend} runs by default unless {opt noautolegend} is supplied. Passing {opt autolegend} without {opt polish} formats only the legend without modifying axis gaps or mixed fonts.

{phang}
{opt legendcols(integer)} locks legend column count to the given integer while still applying key sizing, spacing, and CJK centering fixes (forces {cmd:cols >= 4} compact spacing when {cmd:cols >= 4}).

{phang}
{opt legendpos(string)} moves the legend clock direction: accepts {bf:bottom} ({cmd:6}), {bf:top} ({cmd:12}), {bf:right} ({cmd:3}), {bf:left} ({cmd:9}), or any integer {cmd:1-12}.

{phang}
{opt xsize(real)} / {opt ysize(real)} and {opt title(text)} / {opt xtitle(text)} / {opt ytitle(text)} modify declared output size (inches) and override graph text on the active (or {opt name()}) graph in memory prior to font splitting and export.

{phang}
{opt name(grname)} specifies which in-memory graph to polish or export (default: active graph).

{phang}
{opt export(stem)} writes all formats in {opt formats(string)} (default {bf:"png pdf"}; accepts any space-separated subset of {bf:png pdf svg eps}). Trailing extensions in {it:stem} are automatically stripped. PNG pixel width equals {it:round(declared_xsize * dpi)} (default {cmd:dpi(450)} yields 2498 px for {cmd:default}, 3060 px for {cmd:wide}, 2003 px for {cmd:compact}).

{phang}
{opt bwcheck} (Windows only, active when {bf:png} is included in {opt formats()}) calls .NET {cmd:System.Drawing} via PowerShell to output perceptual grayscale verification image {it:<stem>_bw.png} ({cmd:0.299R + 0.587G + 0.114B}).


{marker palettes}{...}
{title:Built-in 8 Curated Palettes}

{pstd}
All 8 themes provide 12 audited base series (repeating cleanly across 13-15) achieving WCAG sRGB graphical contrast >= 3.17:1 against pure white ({cmd:#FFFFFF}), distinct line dash patterns + filled/hollow symbols, and paired confidence-band fills:

{p 8 12 2}{bf:classic} {hline 1} (Default) Balanced Academic Journal Deep Navy ({cmd:#163E6C}) x Warm Terracotta ({cmd:#A83E2B}) x Steel Sky ({cmd:#3676AC}) x Cool Slate ({cmd:#7E8A98}); minCR 3.51, min dL* (1-4) 6.8.{p_end}
{p 8 12 2}{bf:cblind} {hline 1} High-distinction Okabe-Ito multi-hue Cobalt Blue ({cmd:#0068B0}) x Vermilion Orange ({cmd:#D55E00}) x Sea-Teal Green ({cmd:#009E73}) x Charcoal Slate ({cmd:#303A46}); zero red-green confusion (min CVD dE >= 19.8 across D/P/T), minCR 3.42.{p_end}
{p 8 12 2}{bf:forest} {hline 1} Forest Pine Green ({cmd:#106A3E}) x Antique Copper Gold ({cmd:#AE6014}) x Royal Slate Blue ({cmd:#245C98}) x Cool Stone Slate ({cmd:#7C8690}) (alias {bf:oxford}); minCR 3.70.{p_end}
{p 8 12 2}{bf:arctic} {hline 1} Polar Glacier Cyan ({cmd:#1286A8}) x Dark Granite Slate ({cmd:#424E62}) x Polar Crimson Focal ({cmd:#C62A46}) x Silver Frost; minCR 3.17, min dL* 7.5.{p_end}
{p 8 12 2}{bf:sienna} {hline 1} Burnt Copper-Sienna ({cmd:#B04614}) x Warm Limestone ({cmd:#847C74}) x Deep Petrol-Teal ({cmd:#125C68}) x Espresso Umber; minCR 3.31, min dL* 8.2.{p_end}
{p 8 12 2}{bf:scarlet} {hline 1} Lacquer Crimson ({cmd:#CC1830}) x Steel Blue ({cmd:#4A7CAC}) x Jet Charcoal Ink ({cmd:#1A202A}) x Pewter Slate; minCR 3.31, min dL* 6.7.{p_end}
{p 8 12 2}{bf:burgundy} {hline 1} Burgundy Wine ({cmd:#7A2A44}) x Fog Pewter ({cmd:#68727E}) x Dusty Plum ({cmd:#72508E}) x Deep Plum Ink ({cmd:#2E2A40}); minCR 3.24, min dL* 7.6.{p_end}
{p 8 12 2}{bf:mono} {hline 1} 12-step Obsidian-to-Silver grayscale (defaults to {cmd:barstyle(ladder)}); minCR 3.59, min dL* 11.1.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}1. Default academic baseline + two-step polish:{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset}{p_end}
{phang2}{stata twoway (scatter price weight if foreign==0) (scatter price weight if foreign==1) (lfit price weight if foreign==0) (lfit price weight if foreign==1)}{p_end}
{phang2}{stata figset, polish}{p_end}

{pstd}2. Wide layout with automatic key scaling, Times New Roman math italics & 450 DPI dual export:{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset, style(wide) palette(classic)}{p_end}
{phang2}{cmd:twoway (scatter price weight if foreign==0) (scatter price weight if foreign==1), title("(a) Price vs. Weight Distribution (N=74)") xtitle("Vehicle weight x") ytitle("Price y") legend(order(1 "Domestic DID" 2 "Foreign Placebo"))}{p_end}
{phang3}{it:({stata `"twoway (scatter price weight if foreign==0) (scatter price weight if foreign==1), title("(a) Price vs. Weight Distribution (N=74)") xtitle("Vehicle weight x") ytitle("Price y") legend(order(1 "Domestic DID" 2 "Foreign Placebo"))"':click to run})}{p_end}
{phang2}{cmd:figset, polish font(arial_times) mathitalic export("fig_wide_demo") formats("png pdf") dpi(450) bwcheck}{p_end}
{phang3}{it:({stata `"figset, polish font(arial_times) mathitalic export("fig_wide_demo") formats("png pdf") dpi(450) bwcheck"':click to run})}{p_end}

{pstd}3. Dense histogram ({opt histstyle(crisp)}) or hollow clean scatter ({opt markstyle(clean)}):{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset, palette(cblind) histstyle(crisp) markstyle(clean)}{p_end}
{phang2}{stata histogram mpg, bin(20) percent}{p_end}

{pstd}4. Multi-panel {cmd:graph combine} pairing workflow (polish each subplot BEFORE combining):{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset, style(compact) palette(classic)}{p_end}
{phang2}{cmd:twoway (scatter mpg weight if foreign==0) (lfit mpg weight if foreign==0), title("(a) Domestic") legend(order(1 "Observed" 2 "Linear fit")) name(p1, replace)}{p_end}
{phang3}{it:({stata `"twoway (scatter mpg weight if foreign==0) (lfit mpg weight if foreign==0), title("(a) Domestic") legend(order(1 "Observed" 2 "Linear fit")) name(p1, replace)"':click to run})}{p_end}
{phang2}{stata figset, polish font(arial_times) mathitalic name(p1)}{p_end}
{phang2}{cmd:twoway (scatter mpg weight if foreign==1) (lfit mpg weight if foreign==1), title("(b) Foreign") legend(order(1 "Observed" 2 "Linear fit")) name(p2, replace)}{p_end}
{phang3}{it:({stata `"twoway (scatter mpg weight if foreign==1) (lfit mpg weight if foreign==1), title("(b) Foreign") legend(order(1 "Observed" 2 "Linear fit")) name(p2, replace)"':click to run})}{p_end}
{phang2}{stata figset, polish font(arial_times) mathitalic name(p2)}{p_end}
{phang2}{cmd:graph combine p1 p2, cols(2) xsize(9.6) ysize(4.0) iscale(0.68) title("Subsample Comparison (N=74)") name(comb, replace)}{p_end}
{phang3}{it:({stata `"graph combine p1 p2, cols(2) xsize(9.6) ysize(4.0) iscale(0.68) title("Subsample Comparison (N=74)") name(comb, replace)"':click to run})}{p_end}
{phang2}{cmd:figset, polish font(arial_times) mathitalic name(comb) export("fig_combine_demo") formats("png") dpi(300)}{p_end}
{phang3}{it:({stata `"figset, polish font(arial_times) mathitalic name(comb) export("fig_combine_demo") formats("png") dpi(300)"':click to run})}{p_end}

{pstd}5. Query state or reset Stata native defaults:{p_end}
{phang2}{stata figset, query}{p_end}
{phang2}{stata figset, reset}{p_end}


{marker remarks}{...}
{title:Technical Remarks}

{pstd}
1. {it:Single-line textbox expectation in mixed mode}: Mixed-font splitting formats {cmd:text[1]} of title, subtitle, axis titles, and legend labels. Keep each title/label as a single logical string (rather than multi-quote multi-line arrays) when using {opt font(simsun_times)} or {opt font(arial_times)}.

{pstd}
2. {it:PDF Greek glyph fallback}: Under {opt font(simsun_times)}, Stata maps Times New Roman to PDF Type-1 {it:Times}, which lacks some non-Latin-1 Greek glyphs (such as {it:τ}). TrueType PNG/SVG exports always render all Unicode math/Greek characters natively; Windows PDF viewers substitute a system fallback font when needed.

{pstd}
3. {it:Replication-package bundling}: For coauthor-safe reproducibility without altering global {cmd:PLUS}, copy {cmd:a/}, {cmd:f/}, and {cmd:s/} into e.g. {cmd:code/stata-acadpub/} and call {cmd:adopath ++ "code/stata-acadpub"} before {cmd:figset}.


{marker author}{...}
{title:Acknowledgments, Author & License}

{pstd}
Inspired by Asjad Naqvi's {browse "https://github.com/asjadnaqvi/stata-schemepack":stata-schemepack}, Trenton Mize's {bf:cleanplots}, Daniel Bischof's {bf:blindschemes}, Ben Jann's {bf:grstyle}/{bf:palettes}/{bf:colrspace}, Masataka Okabe & Kei Ito's CUD, and Paul Tol's scientific color schemes.

{pstd}
Package {bf:acadpub} ({cmd:figset} and scheme {bf:acadpub}) v2.3.0, MIT License.{break}
Maintainer: {browse "https://github.com/probmetrics":probmetrics}{break}
Repository: {browse "https://github.com/probmetrics/stata-acadpub":https://github.com/probmetrics/stata-acadpub}
{smcl}
