{smcl}
{* *! version 2.0.0  13dec2026}{...}
{vieweralsosee "[G-2] graph set" "help graph_set"}{...}
{vieweralsosee "[G-2] set scheme" "help set_scheme"}{...}
{vieweralsosee "econpub" "help econpub"}{...}
{viewerjumpto "Syntax" "figset##syntax"}{...}
{viewerjumpto "Description" "figset##description"}{...}
{viewerjumpto "Options" "figset##options"}{...}
{viewerjumpto "Palettes" "figset##palettes"}{...}
{viewerjumpto "Examples" "figset##examples"}{...}
{viewerjumpto "Remarks" "figset##remarks"}{...}
{viewerjumpto "Author" "figset##author"}{...}
{right:package {bf:econpub} v2.0.0 ({browse "https://github.com/probmetrics/stata-econpub":GitHub})}
{hline}
{title:Title}

{phang}
{bf:figset} {hline 2} Economics publication graphics configuration, 8 curated high-contrast color palettes, 3D translucent styling, smart bottom legend layout, mixed CJK/Latin typography, and multi-format DPI export


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:figset} [{cmd:,} {it:pre_plot_options} {it:font_options} {it:post_plot_options} {it:session_options}]

{synoptset 28 tabbed}{...}
{synopthdr:pre_plot_options}
{synoptline}
{synopt:{opt st:yle(string)}}canvas & weight preset: {bf:default} (5.55x3.60 in), {bf:compact} (4.20x3.00), {bf:wide} (6.80x3.30), {bf:square} (4.20x4.20), {bf:slides} (7.20x4.50 bold){p_end}
{synopt:{opt pal:ette(string)}}8 curated high-distinctness 12-color schemes: {bf:classic} (default), {bf:cblind}, {bf:forest}, {bf:arctic}, {bf:sienna}, {bf:scarlet}, {bf:burgundy}, {bf:mono}{p_end}
{synopt:{opt bar:style(string)}}bar fill logic: {bf:categorical} (default for {bf:classic} and all chromatic palettes, matching scatter/box colors) or {bf:ladder} (default for {bf:mono}: continuous smooth ramp on 1-15; 1-4 translucent ramp on chromatic palettes){p_end}
{synopt:{opt spi:nes(string)}}axis spine framing: {bf:open} (default top/right removed + faint horizontal grid) or {bf:box} (4-sided thin frame, grid off){p_end}
{synoptline}

{synopthdr:font_options}
{synoptline}
{synopt:{opt fo:nt(string)}}device font mode: {bf:default} (Stata native), {bf:simsun_times} (mixed SimSun + Times New Roman via {cmd:polish}), {bf:dengxian}, {bf:yahei}, {bf:simsun}{p_end}
{synopt:{opt cn:font(string)}}custom Chinese font family for mixed-script mode (default {bf:SimSun}); specifying enables mixed mode{p_end}
{synopt:{opt en:font(string)}}custom Latin/numeric/math font family for mixed-script mode (default {bf:Times New Roman}); specifying enables mixed mode{p_end}
{synopt:{opt math:italic}}italicize isolated single Latin variables & Greek symbols while preserving bold panel tags {bf:(a)-(f)} and uppercase acronyms (e.g., ATE, DID){p_end}
{synoptline}

{synopthdr:post_plot_options}
{synoptline}
{synopt:{opt pol:ish}}apply smart bottom-legend column sizing plus mixed-font splitting (when active) to target graph{p_end}
{synopt:{opt auto:legend} | {opt noauto:legend}}toggle automatic legend row/column adaptation during {cmd:polish} (default ON when {cmd:polish} runs){p_end}
{synopt:{opt legendc:ols(#)}}override legend column count explicitly instead of auto-sizing{p_end}
{synopt:{opt legendp:os(string)}}override legend clock position: {bf:bottom} (6), {bf:right} (3), {bf:top} (12), or {bf:left} (9){p_end}
{synopt:{opt xs:ize(#)} {opt ys:ize(#)}}adjust current graph declared width/height (inches) prior to export{p_end}
{synopt:{opt ti:tle(text)} {opt xt:itle(text)} {opt yt:itle(text)}}override main title, x-axis title, or y-axis title on target graph{p_end}
{synopt:{opt na:me(grname)}}target named graph in memory (defaults to active graph){p_end}
{synopt:{opt exp:ort(stem)}}export path prefix (without extension){p_end}
{synopt:{opt for:mats(string)}}space-separated output formats from {bf:png pdf svg eps}; default {bf:"png pdf"}{p_end}
{synopt:{opt dpi(#)}}PNG resolution used to compute exact pixel width from declared graph width; default {bf:450}{p_end}
{synopt:{opt bw:check}}Windows only: alongside PNG export, write grayscale print-check image {it:<stem>_bw.png}{p_end}
{synoptline}

{synopthdr:session_options}
{synoptline}
{synopt:{opt q:uery}}display current active scheme, layout preset, palette, barstyle, spines, and font state{p_end}
{synopt:{opt r:eset}}restore Stata's built-in {bf:stcolor} scheme and native default device fonts{p_end}
{synoptline}
{p 4 6 2}
{it:Requirements:} Stata 16.0 or higher (Stata 18 recommended); zero external community packages required.


{marker description}{...}
{title:Description}

{pstd}
{cmd:figset} provides a unified, self-contained publication graphics workflow built on top of {help econpub:scheme-econpub.scheme}. It enforces clean white canvases, crisp open axes, plot-area centered borderless bottom legends, four-way orthogonal B&W readability (hue + CIE L* luminance separation + distinct line patterns + filled/hollow markers), and a signature {bf:3D translucent fill + darker crisp rim} treatment across markers, histograms, bars, and boxplots.

{pstd}
Calling {cmd:figset} without arguments resets to the factory publication baseline ({cmd:scheme=econpub}, {cmd:style=default}, {cmd:palette=classic}, {cmd:barstyle=categorical}, {cmd:spines=open}, {cmd:font=default}). Whenever non-default combinations are requested, {cmd:figset} synthesizes a deterministic child scheme in {cmd:c(tmpdir)} inheriting from {bf:econpub} without invoking {cmd:discard}, ensuring stored estimation results ({cmd:e()}, {cmd:r()}) and in-memory graphs remain intact.

{pstd}
After generating a graph, {cmd:figset, polish} inspects legend item count and clean label lengths to choose 1-row (2-3 concise items), 2x2 (4 items), or 3-5 column layouts, splits mixed Chinese/English/math textboxes into separate {cmd:{c -(}fontface ...{c )-}} spans via Mata without altering underlying Stata text options, and optionally exports identical-source raster/vector deliverables at exact DPI pixel dimensions.


{marker options}{...}
{title:Options}

{dlgtab:Pre-plot layout and styling}

{phang}
{opt style(string)} controls physical aspect ratio, line thickness, and typographic scaling:

{p 8 12 2}{bf:default} {hline 1} 5.55 x 3.60 in, balanced for Chinese/international journal single-column width.{p_end}
{p 8 12 2}{bf:compact} {hline 1} 4.20 x 3.00 in, scaled-up labels for tight 2-column subpanels.{p_end}
{p 8 12 2}{bf:wide} {hline 1} 6.80 x 3.30 in, ideal for event studies with 15+ periods or multi-series time series.{p_end}
{p 8 12 2}{bf:square} {hline 1} 4.20 x 4.20 in, suited for decision boundaries, scatter parity plots, and 2D maps.{p_end}
{p 8 12 2}{bf:slides} {hline 1} 7.20 x 4.50 in, bolder lines and enlarged fonts designed for Beamer/projector talks.{p_end}

{phang}
{opt barstyle(string)} sets how {cmd:graph bar}, {cmd:graph hbar}, and stacked bars assign colors. By default, {bf:classic} and all chromatic palettes ({bf:cblind}, {bf:forest}, {bf:arctic}, {bf:sienna}, {bf:scarlet}, {bf:burgundy}) default to {bf:categorical} so series colors match line, scatter, and boxplot encodings consistently; {bf:mono} defaults to {bf:ladder} (continuous smooth 9-step grayscale luminance progression across 1-15). Pass {opt barstyle(ladder)} on chromatic palettes when plotting ordered 1-4 intensity series.

{phang}
{opt spines(string)} sets {bf:open} (default: left & bottom axes with faint {cmd:#EAECEF} horizontal gridlines) or {bf:box} (4-sided closed thin frame with grids suppressed, suited for spatial/contour/heatmaps).

{dlgtab:Fonts and mixed-script typesetting}

{phang}
{opt font(string)} leaves Stata's native font unchanged by default ({bf:default}). Setting {opt font(simsun_times)} enables non-destructive post-plot {cmd:gr_edit} font splitting during {cmd:polish}: Chinese runs render in {bf:SimSun} while ASCII numbers, English words, Greek letters, and mathematical operators render in {bf:Times New Roman}. Presets {bf:dengxian}, {bf:yahei}, and {bf:simsun} bind Stata's device-level window/pdf/svg fonts instead.

{phang}
{opt cnfont(string)} and {opt enfont(string)} override the Chinese and Latin font families respectively and automatically activate mixed-font mode.

{phang}
{opt mathitalic} applies {cmd:{c -(}it:...{c )-}} automatically to isolated single Latin variables (such as {it:t}, {it:x}, {it:N}) and Greek letters (such as {it:τ}, {it:β}) while keeping uppercase abbreviations (such as ATE, DID, SE) and bold subpanel prefixes like {bf:(a)}-{bf:(f)} upright.

{dlgtab:Post-plot polish and export}

{phang}
{opt polish} executes automated bottom legend formatting ({opt autolegend} unless {opt noautolegend} is passed) and applies mixed-font runs to title, subtitle, axis titles, and legend labels.

{phang}
{opt export(stem)} writes all formats listed in {opt formats(string)} (default {bf:"png pdf"}). PNG pixel width is computed as {it:round(declared_xsize * dpi)} (at default width 5.55 in and {cmd:dpi(450)}, PNG exports at 2498 px wide). Adding {opt bwcheck} produces {it:<stem>_bw.png} on Windows via System.Drawing perceptual luminance weighting ({cmd:0.299R + 0.587G + 0.114B}).


{marker palettes}{...}
{title:Built-in 8 Curated Palettes}

{pstd}
Every palette provides 12 audited base series (with clean 13-15 fallback wrapping) where all thin lines and marker rims achieve WCAG sRGB graphical contrast >= 3.15:1 against pure white ({cmd:#FFFFFF}), core series 1-4 maintain CIE L* luminance separation >= 6.0 for grayscale print, marker fills / bars / boxplots / pies pair rich mineral fills with crisp outlines, and double-layered confidence bands retain line contrast >= 3.0:1:

{p 8 12 2}{bf:classic} {hline 1} (Default) Balanced Economics Journal Deep Navy ({cmd:#163E6C}) x Warm Terracotta ({cmd:#A83E2B}) x Steel Sky ({cmd:#3676AC}) x Cool Slate ({cmd:#7E8A98}) with muted secondary stones.{p_end}
{p 8 12 2}{bf:cblind} {hline 1} Multi-hue Okabe-Ito/Tol colorblind-safe Cobalt Blue x Sea-Teal Green x Vivid Tangerine Orange x Charcoal Slate x Orchid Magenta (zero red-green confusion; distinct across all 12 groups).{p_end}
{p 8 12 2}{bf:forest} {hline 1} Botanical Pine Emerald Green ({cmd:#106A3E}) x Midnight Indigo x Vintage Copper Gold x Silver Slate x Woodland Plum (rich foliage depth; backward alias {bf:oxford} also accepted).{p_end}
{p 8 12 2}{bf:arctic} {hline 1} Polar Glacier Ice Cyan x Dark Granite Slate x Vivid Polar Crimson x Silver Frost x Deep Midnight Arctic Navy.{p_end}
{p 8 12 2}{bf:sienna} {hline 1} Warm Mediterranean Burnt Copper-Sienna x Warm Limestone x Deep Petrol-Teal x Espresso Umber x Rich Marigold Gold.{p_end}
{p 8 12 2}{bf:scarlet} {hline 1} Crisp minimalist Editorial Vivid Scarlet x Steel Blue x Jet Charcoal Ink x Tin Pewter Silver (high-contrast Swiss press aesthetic).{p_end}
{p 8 12 2}{bf:burgundy} {hline 1} Understated editorial Burgundy Wine ({cmd:#7A2A44}) x Fog Pewter Slate x Dusty Lavender-Violet x Deep Plum Ink x Warm Champagne Sand.{p_end}
{p 8 12 2}{bf:mono} {hline 1} 12-step evenly spaced Obsidian-Slate grayscale (recommended up to 6 nominal groups or ordered grayscale bars).{p_end}


{marker examples}{...}
{title:Examples}

{pstd}1. Load sample data and activate default {bf:econpub} baseline:{p_end}
{phang2}{stata sysuse auto, clear}{p_end}
{phang2}{stata figset}{p_end}
{phang2}{stata twoway (scatter price weight if foreign==0) (scatter price weight if foreign==1) (lfit price weight if foreign==0) (lfit price weight if foreign==1)}{p_end}
{phang2}{stata figset, polish}{p_end}

{pstd}2. Switch to Okabe-Ito multi-hue colorblind-safe {bf:cblind} with categorical translucent bars:{p_end}
{phang2}{stata figset, palette(cblind) barstyle(categorical)}{p_end}
{phang2}{stata graph bar (mean) mpg headroom trunk turn, over(foreign)}{p_end}

{pstd}3. Full publication polish with mixed SimSun + Times New Roman, math italics, 450 DPI dual export & B&W print check:{p_end}
{phang2}{stata figset}{p_end}
{phang2}{stata `"twoway (scatter mpg weight if foreign==0) (scatter mpg weight if foreign==1), title("(a) 油耗与车重关系 (N=74)") xtitle("整车重量 x") ytitle("每加仑英里数 y") legend(order(1 "Domestic 组" 2 "Foreign 组"))"'}{p_end}
{phang2}{stata figset, polish font(simsun_times) mathitalic export("fig_demo") formats("png pdf") dpi(450) bwcheck}{p_end}

{pstd}4. Query current configuration or reset to Stata native defaults:{p_end}
{phang2}{stata figset, query}{p_end}
{phang2}{stata figset, reset}{p_end}


{marker remarks}{...}
{title:Technical Remarks}

{pstd}
1. {it:PDF Greek fallback}: When exporting PDFs with {opt font(simsun_times)}, Stata maps ASCII Times New Roman to PDF Base-14 Type-1 {it:Times} fonts which lack non-Latin-1 Greek glyphs (e.g., {it:τ}); Windows systems may fall back to an embedded Unicode font for that single glyph in PDF while PNG/SVG outputs render full TrueType glyphs directly.

{pstd}
2. {it:Offline reproducibility}: When sharing replication packages with coauthors or journals, keep {cmd:figset} pre-plot settings at the top of your master script and note that {bf:bwcheck} uses Windows PowerShell + .NET {cmd:System.Drawing} only when {cmd:png} is included in {opt formats()}.


{marker author}{...}
{title:Acknowledgments, Author & License}

{pstd}
This package owes strong inspiration to Asjad Naqvi's {browse "https://github.com/asjadnaqvi/stata-schemepack":stata-schemepack} (clean open-spine aesthetics, {cmd:cblind1} accessible palette design, net-install package conventions, and the 12-graph benchmark validation suite), as well as Trenton Mize's {bf:cleanplots}, Daniel Bischof's {bf:blindschemes}, Ben Jann's {bf:grstyle}/{bf:palettes}/{bf:colrspace}, Masataka Okabe & Kei Ito's Color Universal Design (CUD), and Paul Tol's scientific color schemes.

{pstd}
Package {bf:econpub} (commands {cmd:figset} and scheme {bf:econpub}) v2.0.0, MIT License.{break}
Maintainer: {browse "https://github.com/probmetrics":probmetrics}{break}
Repository: {browse "https://github.com/probmetrics/stata-econpub":https://github.com/probmetrics/stata-econpub}
{smcl}
