{smcl}
{* *! version 3.2.0  26dec2026}{...}
{vieweralsosee "figset" "help figset"}{...}
{vieweralsosee "" "--"}{...}
{vieweralsosee "[G-2] set scheme" "help set_scheme"}{...}
{vieweralsosee "[G-2] graph combine" "help graph_combine"}{...}
{viewerjumpto "Overview" "acadfig##overview"}{...}
{viewerjumpto "Quick Switcher" "acadfig##switcher"}{...}
{viewerjumpto "AcadPub Suite & License" "acadfig##author"}{...}
{right:{browse "https://github.com/probmetrics/acadfig-stata":acadfig v3.2.0 (GitHub)}}
{hline}
{title:Title}

{phang}
{bf:acadfig} {hline 2} Publication-grade Stata graphics scheme
({bf:scheme-acadfig.scheme}) and interactive {help figset} toolkit
for social sciences and empirical research (part of {bf:AcadPub Suite}){p_end}


{marker overview}{...}
{title:Overview}

{pstd}
{it:Requirements: Stata 16.0 or higher (s2color-compatible; verified on Windows Stata 18.0; Stata 16/17 and macOS/Linux not yet tested). Zero third-party dependencies.}

{pstd}
{bf:acadfig} (formerly {bf:acadpub} in {cmd:v2.x}) provides a publication-ready
default Stata graphics scheme paired with the {help figset} control command.
Designed across quantitative social sciences and empirical research (including
economics, political science, sociology, management, public policy, education,
and demography), it establishes an airy editorial visual skeleton across all 8
palettes: pure-white open-spine canvases with retreating slate axes
({cmd:#4B5563}, {cmd:0.18}) and print-safe horizontal grids ({cmd:#E4E8EE}),
plot-centered borderless bottom legends with content-aware 2-column spacing,
four-way B&W orthogonal line/marker differentiation across 12+ series,
translucent {cmd:jewel} scatter markers, airy flat and white-seam stacked bars
unified across {cmd:bar}/{cmd:hbar}/{cmd:rbar}/{cmd:twoway bar}, same-color
fine solid {cmd:rcap}/{cmd:rspike} whiskers via {cmd:pstyle(p1..p15)} alongside
opt-in borderless gossamer CI clouds ({cmd:%20} fill, {cmd:linewidth none}),
series-rimmed boxplots with airy translucent outliers, slim 2D contour
colorbars, readable default bar/note/marker labels (>= 7 pt at 160 mm),
white-separated pie slices, and calibrated title/axis/note spacing
(including automatic outer title/note calibration on tall multi-row
{cmd:graph combine} canvases).

{pstd}
You can use the baseline theme directly via native Stata syntax
({stata set scheme acadfig}) or access all 8 audited palettes, 5 layout
ratios, {cmd:markstyle(jewel|clean|contrast)}, {cmd:fillstyle(default|contrast)},
{cmd:histstyle(default|crisp)},
{cmd:barstyle(categorical|ladder|diverging|diverging_rev)},
one-line presets ({cmd:preset(journal|journal_cn|slides|print|contrast)}),
post-plot {cmd:polish} bottom-legend compaction & CJK centering (plus
{cmd:panelstrip} cool-gray subplot header strips, {cmd:fixmarkers} 3D marker
restoration, and {cmd:barbase} flush-zero bar baselines), multi-line
bilingual {bf:SimSun} + {bf:Times New Roman} font splitting (covering titles,
facet subtitles, {cmd:text()}, colorbar {cmd:ztitle}, and
{cmd:fontscope(labels)} for category/custom axis labels — enabled automatically
in {cmd:preset(journal_cn)}), atomic
multi-format export ({cmd:png pdf svg eps gph}, optional {cmd:bundlescheme}),
cross-session LiveGPH reopening ({cmd:figset use}), Stata-style subcommands
({cmd:figset set/polish/export/use/check/colors/query/restore}), and read-only
publication diagnostics ({cmd:figset check}) via {help figset}.


{marker switcher}{...}
{title:Quick Interactive Switcher}

{pstd}1. Load built-in sample data:{p_end}
{phang2}{stata sysuse auto, clear}{p_end}

{pstd}2. Click to switch {bf:figset} palettes directly:{p_end}
{phang2}{bf:Classic (Default)} - {stata figset, palette(classic):classic}
(Nordic Editorial Petrol Blue x Warm Terracotta x Mist Blue x Deep Slate, airy 12-series publication baseline){p_end}
{phang2}{bf:Colorblind-Safe} - {stata figset, palette(cblind):cblind}
(Okabe-Ito Multi-Hue: Cobalt Blue x Vermilion Orange x Sea-Teal x Charcoal){p_end}
{phang2}{bf:Forest & Frost} - {stata figset, palette(forest):forest}
(Forest Pine Green x Antique Copper Gold x Royal Blue; alias {cmd:oxford})
| {stata figset, palette(arctic):arctic}
(Polar Glacier Cyan x Crimson Coral x Slate){p_end}
{phang2}{bf:Warm & Editorial} - {stata figset, palette(sienna):sienna}
(Burnt Sienna x Petrol-Teal x Limestone)
| {stata figset, palette(scarlet):scarlet}
(Lacquer Crimson x Steel Blue x Charcoal Ink)
| {stata figset, palette(burgundy):burgundy}
(Burgundy Wine x Fog Pewter x Dusty Plum){p_end}
{phang2}{bf:Monochrome Print} - {stata figset, palette(mono):mono}
(Wide-gamut 9-step Obsidian-to-Pearl grayscale with slate border protection on pale bars; defaults to
{cmd:barstyle(ladder)}){p_end}

{pstd}3. Plot and polish:{p_end}
{phang2}{stata twoway (scatter price weight if !foreign) (scatter price weight if foreign) (lfit price weight if !foreign) (lfit price weight if foreign)}{p_end}
{phang2}{stata figset, polish}{p_end}
{phang2}{stata graph bar (mean) mpg headroom trunk turn, over(foreign)}{p_end}

{pstd}4. Typical 2-step & {cmd:graph combine} usage:{p_end}
{phang2}Pre-plot options ({cmd:style()}, {cmd:palette()}, {cmd:markstyle()},
{cmd:fillstyle()}, {cmd:histstyle()}, etc.) affect subsequent graphs; post-plot
{cmd:figset, polish} formats bottom legends, protects
{cmd:noticks}/category gaps, splits mixed CJK/Latin fonts, and exports. For
{cmd:graph combine}, use {cmd:figset, style(compact)} and run
{cmd:figset, polish} on {bf:each subplot before combining} so subpanel legend
centering is preserved automatically. Full details & syntax (note options are
spelled in full): {help figset}.{p_end}


{marker author}{...}
{title:AcadPub Suite, Acknowledgments & License}

{pstd}
{bf:acadfig} ({cmd:acadfig-stata}) is the Stata graphics component of the
{bf:AcadPub Suite} academic publishing workflow alongside {bf:acadpaper}
(LaTeX/LyX manuscript templates) and {bf:acadtalk-beamer} (Beamer academic
slide decks).

{pstd}
Inspired by Asjad Naqvi's
{browse "https://github.com/asjadnaqvi/stata-schemepack":stata-schemepack},
Trenton Mize's {bf:cleanplots}, Daniel Bischof's {bf:blindschemes}, Ben
Jann's {bf:grstyle}/{bf:palettes}/{bf:colrspace}, Masataka Okabe & Kei Ito's
Color Universal Design (CUD), and Paul Tol's scientific color schemes.

{p2colset 4 19 21 2}{...}
{p2col :Version}{bf:acadfig} v3.2.0{p_end}
{p2col :Release Date}26 Dec 2026{p_end}
{p2col :Suite}AcadPub Suite ({cmd:acadpaper} · {cmd:acadtalk-beamer} · {cmd:acadfig-stata}){p_end}
{p2col :Components}{cmd:figset.ado}, {cmd:figset.sthlp},
{cmd:scheme-acadfig.scheme}, {cmd:acadfig.sthlp}{p_end}
{p2col :Repository}{browse "https://github.com/probmetrics/acadfig-stata":https://github.com/probmetrics/acadfig-stata}{p_end}
{p2col :License}MIT{p_end}
{p2colreset}{...}
