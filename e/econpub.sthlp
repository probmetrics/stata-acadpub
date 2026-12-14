{smcl}
{* *! version 2.0.0  13dec2026}{...}
{vieweralsosee "figset" "help figset"}{...}
{vieweralsosee "[G-2] set scheme" "help set_scheme"}{...}
{right:{browse "https://github.com/probmetrics/stata-econpub":econpub v2.0.0 (GitHub)}}
{hline}
{title:Title}

{phang}
{bf:econpub} {hline 2} Economics publication graphics scheme ({bf:scheme-econpub.scheme}) and interactive {help figset} suite


{title:Overview}

{pstd}
{it:Requirements: Stata 16.0 or higher (Stata 18 recommended). Zero third-party dependencies.}

{pstd}
{bf:econpub} provides a publication-ready default Stata graphics scheme paired with the {help figset} command. Inspired by top empirical economics journals and modern accessible color science, {bf:econpub} establishes a pure-white open-spine canvas, plot-region centered borderless bottom legends, four-way B&W orthogonal line/marker distinction across 12+ series, and 3D translucent marker/bar/box styling.

{pstd}
You can activate the default theme directly via standard Stata syntax ({stata set scheme econpub}) or manage all 8 curated palettes, 5 layout dimensions, categorical/ladder bars, mixed Chinese/English fonts, and 450 DPI dual export via {help figset}.


{title:Quick Interactive Switcher}

{pstd}1. Load built-in sample data:{p_end}
{phang2}{stata sysuse auto, clear}{p_end}

{pstd}2. Click to switch {bf:figset} palettes directly:{p_end}
{phang2}{bf:Classic (Default)} - {stata figset, palette(classic):classic} (Deep Navy x Warm Terracotta, balanced 12-series publication baseline){p_end}
{phang2}{bf:Colorblind-Safe}   - {stata figset, palette(cblind):cblind} (Okabe-Ito Multi-Hue: Blue x Tangerine x Sea-Teal x Charcoal){p_end}
{phang2}{bf:Nature & Frost}    - {stata figset, palette(forest):forest} (Forest Pine Green x Copper Gold x Woodland Plum) | {stata figset, palette(arctic):arctic} (Polar Glacier Cyan x Crimson Coral x Midnight Navy){p_end}
{phang2}{bf:Warm & Editorial} - {stata figset, palette(sienna):sienna} (Burnt Sienna x Petrol-Teal x Marigold Amber) | {stata figset, palette(scarlet):scarlet} (Vivid Scarlet x Jet Charcoal Ink x Steel Cobalt) | {stata figset, palette(burgundy):burgundy} (Burgundy Wine x Dusty Lavender x Warm Champagne x Fog Slate){p_end}
{phang2}{bf:Monochrome Print}  - {stata figset, palette(mono):mono} (12-step Obsidian-Slate grayscale){p_end}

{pstd}3. Try a sample graph & polish:{p_end}
{phang2}{stata twoway (scatter price weight if foreign==0) (scatter price weight if foreign==1) (lfit price weight if foreign==0) (lfit price weight if foreign==1)}{p_end}
{phang2}{stata figset, polish}{p_end}
{phang2}{stata graph bar (mean) mpg headroom trunk turn, over(foreign)}{p_end}

{pstd}For full options ({opt style()}, {opt barstyle()}, {opt spines()}, {opt font(simsun_times)}, {opt mathitalic}, {opt export()}, {opt bwcheck}), see {help figset}.


{title:Acknowledgments & License}

{pstd}
Inspired by Asjad Naqvi's {browse "https://github.com/asjadnaqvi/stata-schemepack":stata-schemepack} (repository packaging, accessible color architecture, and 12-graph benchmark suite), Trenton Mize's {bf:cleanplots}, Daniel Bischof's {bf:blindschemes}, Ben Jann's {bf:grstyle}/{bf:palettes}/{bf:colrspace}, and Masataka Okabe & Kei Ito's Color Universal Design (CUD).

{p 4 4 2}
Version       : {bf:econpub} v2.0.0{break}
Release Date  : 13 Dec 2026{break}
Components    : {cmd:figset.ado}, {cmd:figset.sthlp}, {cmd:scheme-econpub.scheme}, {cmd:econpub.sthlp}{break}
Repository    : {browse "https://github.com/probmetrics/stata-econpub":https://github.com/probmetrics/stata-econpub}{break}
License       : MIT
{smcl}
