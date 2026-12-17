# acadpub · Publication-Grade Stata Graphics Scheme & `figset` Toolkit

**中文说明 / Language**: **[中文文档 (README.md)](README.md)** | **English Documentation (`README_EN.md`)**

[![Stata](https://img.shields.io/badge/Stata-%3E%3D%2016.0-163E6C.svg)](#2-installation)
[![Version](https://img.shields.io/badge/Version-2.6.0-3676AC.svg)](#1-key-features)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-3E7CB1.svg)](#1-key-features)
[![License: MIT](https://img.shields.io/badge/License-MIT-A83E2B.svg)](LICENSE)

`acadpub` (`v2.6.0`) delivers a pure-white, open-spine publication Stata graphics scheme ([scheme-acadpub.scheme](s/scheme-acadpub.scheme)) paired with the interactive [figset.ado](f/figset.ado) configuration, preset, legend-layout, multi-line bilingual typography, cross-session LiveGPH loader (`figset use`), atomic multi-format export (`png pdf svg eps gph`), Stata-style subcommand, and read-only publication diagnostic utility. It has **zero third-party package dependencies** and runs out of the box across empirical social sciences (economics, political science, sociology, public policy, management, and quantitative research), replication packages, and academic presentations on Stata 16.0+ (`s2color`-compatible base; verified on Windows Stata 18.0; Stata 16/17 and macOS/Linux not yet tested).

---

## 1. Key Features

1. **Journal Warm/Cool Baseline (`classic` default)**: Anchored on deep navy (`#163E6C`) × warm terracotta (`#A83E2B`) × steel sky blue (`#3676AC`) × cool slate (`#7E8A98`), extending cleanly across 12–15 distinct series.
2. **3D Translucent `jewel` Scatters, High-Contrast `contrast` Markers, `panelstrip` / `fixmarkers` & Semantic `diverging` Bars**: All 8 curated themes default to `markstyle(jewel)` (`%74` translucent mineral fill + `%96` crisp darker rim, width `0.35`), with hollow white-centered `markstyle(clean)` rings and enlarged alternating bright-vs-dark `markstyle(contrast)` markers (`ΔL* = 35.4–51.3` across all 8 palettes, e.g., luminous sky-blue circles vs. deep burgundy triangles on `classic`; full `figset use` LiveGPH and `figset colors, markstyle(contrast)` support). `figset polish` adds one-click `panelstrip` (cool-gray `#F4F6F9` full-width subplot header strips on single subplots or `graph combine`/`grc1leg2` subpanels while keeping outer combined titles borderless) and `fixmarkers` (restoring 3D `jewel`/`contrast`/`clean` depth on scatter layers flattened by `binscatter2`/`binsreg`/`rdplot` while strictly skipping lines, bars, and `msymbol(none)` text layers; reproducible script in [examples/demo_v260_visual_globals.do](examples/demo_v260_visual_globals.do)). Histograms support balanced `default` (`0.40`) or hairline `histstyle(crisp)` (`0.12`); pie charts render crisp white centered dividers; bar charts support `categorical` (`cblind` bars 1–3 grayscale `156.80 / 181.59 / 103.03`, min gap `24.79`), `ladder`, and 3-class semantic `diverging` / `diverging_rev` (grayscale gap `29.12`, CVD `ΔE76 > 42`).
3. **WCAG Graphical Contrast & Multi-Way Print Distinction**: All 8 base palettes exceed the WCAG `3.0:1` non-text contrast threshold against `#FFFFFF` across all 12 series (lowest across all 8 palettes is ~`3.17`, unrounded `3.168` on `arctic`; `classic`, `arctic`, `sienna`, `scarlet`, `burgundy`, and `mono` also preserve core 1–4 grayscale luminance spacing `min ΔL* >= 6.71`, while `cblind` achieves Machado severity-100 CVD `min ΔE76` of `19.79`–`37.35` on series 1–4 and `1.65`–`5.31` on 1–12; reproducible audit in [tests/audit_palettes.do](tests/audit_palettes.do)), combined with distinct dash patterns, line weights, filled/hollow symbols, and Windows `bwcheck` grayscale proofing.
4. **Target-Graph Legend Centering, CJK Axis Whitespace Reclamation & `graph combine` Preservation**: Legends align strictly to the plot region (`legend_span no`) without frames, while multi-line footnotes span the full canvas (`note_span yes`) with clean top clearance so long notes never crowd the y-axis title. Before laying out the legend, `figset polish` automatically compensates Stata's UTF-8 width over-allocation (~`1.87 em`/char) on vertical axes carrying Chinese category/coefficient labels (`coefplot`, `graph hbar`, `by()` facets), reclaiming dead left whitespace idempotently with zero overhead on ASCII/numeric axes. It then reads the **target graph's own declared dimensions, aspect ratio, and actual plot width (`plotregion1.xsize_ren`)**, detects pre-placed side or inside `ring(0)` legends (preserving 1-column placement when `legendpos()` is omitted, immune to unrelated session `c(scheme)` switches), scales key lengths on wide (`xsize >= 6.4` & aspect `>= 1.85`: `1.60x`) and slide (`aspect < 1.85`: `1.12x`) canvases, locks compact `specified_textwidth16` widths after `.legend.repositionkeys` (measured single-line and multi-line PDF legend offsets `0.28%`–`0.78%` with zero clipping), protects `noticks`/category axis clearance (`textgap(1.65)`), preserves subplot centering when subplots are pre-polished before `graph combine`, and emits read-only notices if unpolished subplots are detected.
5. **Non-Destructive Multi-Line Typography, Refined Facets/Boxplots/2D Contours & Portable LiveGPH**: Leaves persistent `graph set` device fonts untouched under bare `figset`, mixed-font modes, and `install_local.do`. `font(simsun_times) mathitalic` splits single- and multi-line titles, `by()` facet subtitles, notes, axis titles, `text()` annotations, colorbar `ztitle`, and legend labels via in-graph SMCL into **SimSun + Times New Roman** with italics on isolated single-letter variables and Greek symbols while preserving blank lines, subscripts/superscripts, author emphasis, upright `(a)–(h)` / `(A)–(H)` panel tags (in both main titles and `by()` facet subtitles), uppercase acronyms (`ATE`, `DID`), compact numeric en-dashes (`2010–2023`), and Chinese em-dashes (`——`), with atomic rollback on failure. Opt-in `fontscope(labels)` unifies non-ASCII categorical/custom axis labels in `SimSun` with zero left-spine drift and exact `hbar` coordinate preservation. Pairs with subtle cool-gray `by()` facet header strips (`#F4F6F9` fill + `#DEE4EC` hairline outline, keeping standalone subtitles and `text()` borderless), series-rimmed `graph box` styling and airy translucent outliers, slim 2D contour colorbars, crisp `>= 7 pt` default labels at 160 mm, cross-session `figset use` (plus optional `bundlescheme`), and publication recipes for 5×5 continuous-gradient heatmaps and nested 90%/95% CI `coefplot` layouts in [examples/demo_v250_features.do](examples/demo_v250_features.do).
6. **20-Panel 3-Part Showcase across All 8 Themes (Self-Contained Simulation)**: Combines the 12 [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack) benchmark graphs (`Part 1` & `Part 2`) with an 8-panel empirical research & policy-evaluation gallery (`Part 3`, 100% pure-Stata + vectorized Mata simulation in [examples/render_showcase_boards.do](examples/render_showcase_boards.do) with zero private external data dependencies).

---

## 2. Installation

### Option 1: Direct Install from GitHub (Recommended)

Run in Stata:

```stata
net install acadpub, from("https://raw.githubusercontent.com/probmetrics/stata-acadpub/main") replace
```

Re-run the same command with `replace` anytime to upgrade to the latest version.

---

### Option 2: Offline Install (Collaborators & Restricted Networks)

Download the release zip archive (or clone the repository), unzip, and run either:

```stata
* Method A: run the bundled offline installer
cd "path/to/stata-acadpub"
do install_local.do

* Method B: install directly from local directory
net install acadpub, from("path/to/stata-acadpub") replace
```

---

### Option 3: Embed Inside a Replication Package (Zero Global `PLUS` Edits)

Copy `a/`, `f/`, and `s/` into a subfolder of your replication package (e.g. `code/stata-acadpub/`) and add two lines at the top of your master `.do` file:

```stata
adopath ++ "code/stata-acadpub"
figset
```

Verify installation anytime with:

```stata
help figset
help acadpub
figset, query
```

---

## 3. Benchmarks & Visual Gallery (8 Curated Palettes × 3-Part Showcase)

### 1. Native Stata (`stcolor`) vs. `acadpub` (`classic`) & Exact-Centered Bilingual Export

| Stata Native (`stcolor`) vs. `acadpub` (`classic`) | Bilingual Typography (`SimSun` + `Times New Roman` + `mathitalic`) |
| :---: | :---: |
| ![Stata native vs acadpub](figures/preview_before_after.png) | ![Mixed typography export](figures/preview_mixed_polish.png) |

**Print-Calibrated Bars: Color vs. B&W Grayscale Proof (`palette(cblind)` min gray gap `24.79`, `barstyle(diverging)` min gray gap `29.12`; right column rendered directly via `bwcheck`)**:

![Print-Calibrated Bars Color vs B&W Proof](figures/preview_v240_bars_print.png)

**`v2.5.0` Visual Upgrades (slim 2D contour colorbar with mixed-font `ztitle`, series-rimmed `graph box` with translucent outliers, and crisp `>= 7 pt` stacked-bar labels with external narrow-slice annotation; reproducible script in [examples/demo_v250_features.do](examples/demo_v250_features.do))**:

![v2.5.0 2D Contour, Boxplot, and Crisp Label Showcase](figures/preview_v250_visual_upgrades.png)

**`v2.6.0` Global Visual Upgrades (`markstyle(contrast)` hue-faithful dark-vs-light markers, one-click `panelstrip` cool-gray subplot header strips, and `fixmarkers` 3D marker restoration; reproducible script in [examples/demo_v260_visual_globals.do](examples/demo_v260_visual_globals.do))**:

| `markstyle(contrast)` + `panelstrip` (4 Palettes) | `fixmarkers` Flattened Scatter Restoration (Before / After) |
| :---: | :---: |
| ![v2.6.0 Contrast Markers and Panel Strips](figures/preview_v260_contrast_4palettes.png) | ![v2.6.0 Fixmarkers Before and After](figures/preview_v260_fixmarkers_compare.png) |

---

### 2. All 8 Themes across 20 Chart Types (3-Part High-Resolution Showcase)

Each theme is independently rendered across three readable boards (Parts 1–2 follow the 12-graph `stata-schemepack` benchmark; Part 3 demonstrates 8 empirical social-science & policy graph types simulated purely in Mata):
- **Part 1/3 (`2800×1687 px`)**: `1. Scatter (jewel default)` / `2. Line (12 groups)` / `3. Scatter + Labels` / `4. By Graphs (2x2)` / `5. Confidence Bands` / `6. Range Plot`
- **Part 2/3 (`2800×1687 px`)**: `7. Histogram` / `8. Density Area` / `9. Box` / `10. Bar` / `11. Hbar Stacked (%)` / `12. Pie`
- **Part 3/3 (`3200×1812 px`)**: `13. Bunching Histogram + Fit` / `14. Overlaid Histograms + Medians` / `15. Signed Bar + CI` / `16. Specification Bars + CI` / `17. Event Study` / `18. Paired Coefficient Error Bars` / `19. Sensitivity Bounds` / `20. Grouped Line + CI`

#### 01/8 `classic` — Academic Navy × Warm Terracotta × Steel Sky × Cool Slate (Default)
![classic Part 1](figures/board_01_classic_p1.png)
![classic Part 2](figures/board_01_classic_p2.png)
![classic Part 3](figures/board_01_classic_p3.png)

---

#### 02/8 `cblind` — Extended Okabe-Ito: Cobalt Blue × Vermilion Orange × Sea-Teal Green × Charcoal
![cblind Part 1](figures/board_02_cblind_p1.png)
![cblind Part 2](figures/board_02_cblind_p2.png)
![cblind Part 3](figures/board_02_cblind_p3.png)

---

#### 03/8 `forest` — Forest Pine Green × Antique Copper Gold × Royal Slate Blue (alias `oxford`)
![forest Part 1](figures/board_03_forest_p1.png)
![forest Part 2](figures/board_03_forest_p2.png)
![forest Part 3](figures/board_03_forest_p3.png)

---

#### 04/8 `arctic` — Polar Glacier Cyan × Deep Slate × Polar Crimson Focal × Silver Frost
![arctic Part 1](figures/board_04_arctic_p1.png)
![arctic Part 2](figures/board_04_arctic_p2.png)
![arctic Part 3](figures/board_04_arctic_p3.png)

---

#### 05/8 `sienna` — Burnt Copper-Sienna × Warm Limestone × Petrol-Teal × Espresso Umber
![sienna Part 1](figures/board_05_sienna_p1.png)
![sienna Part 2](figures/board_05_sienna_p2.png)
![sienna Part 3](figures/board_05_sienna_p3.png)

---

#### 06/8 `scarlet` — Lacquer Crimson × Steel Blue × Jet Charcoal Ink × Pewter
![scarlet Part 1](figures/board_06_scarlet_p1.png)
![scarlet Part 2](figures/board_06_scarlet_p2.png)
![scarlet Part 3](figures/board_06_scarlet_p3.png)

---

#### 07/8 `burgundy` — Burgundy Wine × Fog Pewter × Dusty Plum × Deep Plum Ink
![burgundy Part 1](figures/board_07_burgundy_p1.png)
![burgundy Part 2](figures/board_07_burgundy_p2.png)
![burgundy Part 3](figures/board_07_burgundy_p3.png)

---

#### 08/8 `mono` — 12-Step Obsidian-to-Silver Grayscale (`barstyle(ladder)` by default)
![mono Part 1](figures/board_08_mono_p1.png)
![mono Part 2](figures/board_08_mono_p2.png)
![mono Part 3](figures/board_08_mono_p3.png)

---

### 3. Quantitative Palette Audit (Reproducible Script: [tests/audit_palettes.do](tests/audit_palettes.do))

| Theme | Role | Core Signature (Series 1–4) | Min CR (1–12 base)<br>(vs. `#FFFFFF`) | `min ΔL*`<br>(Series 1–4) | CVD `min ΔE76` (1–4)<br>(D / P / T) | CVD `min ΔE76` (1–12)<br>(D / P / T) |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **`classic`** (default) | Academic Baseline | **Deep Navy × Terracotta × Steel Sky × Slate** | `3.514` | `6.78` | `22.13 / 22.71 / 23.19` | `3.19 / 6.17 / 8.05` |
| **`cblind`** | Multi-Hue CVD-Friendly | **Cobalt Blue × Vermilion × Sea-Teal × Charcoal** | `3.421` | `3.56` | `37.30 / 37.35 / 19.79` | `1.65 / 5.31 / 5.10` |
| **`forest`** | Botanical Pine | **Pine Green × Antique Copper × Royal Blue × Slate** | `3.704` | `0.81` | `28.00 / 28.33 / 11.73` | `3.29 / 1.83 / 5.33` |
| **`arctic`** | Crisp Cold Contrast | **Glacier Cyan × Deep Slate × Crimson Focal × Frost** | `3.168` (~`3.17`) | `7.46` | `20.15 / 13.31 / 23.96` | `4.35 / 3.38 / 6.42` |
| **`sienna`** | Warm Earthy Finance | **Burnt Sienna × Limestone × Petrol-Teal × Umber** | `3.311` | `8.18` | `28.21 / 21.24 / 32.32` | `3.20 / 3.05 / 6.42` |
| **`scarlet`** | Minimalist Editorial | **Lacquer Crimson × Steel Blue × Charcoal × Pewter** | `3.314` | `6.71` | `27.52 / 22.91 / 26.33` | `4.04 / 3.82 / 4.03` |
| **`burgundy`** | Editorial Wine | **Burgundy Wine × Fog Pewter × Dusty Plum × Ink** | `3.236` | `7.58` | `20.55 / 11.30 / 18.79` | `3.57 / 2.12 / 3.85` |
| **`mono`** | Monochrome Print | **Obsidian-to-Silver Grayscale** | `3.587` | `11.15` | `11.17 / 11.14 / 11.21` | `2.15 / 1.99 / 2.09` |

> Note: Metrics above apply to **opaque base series colors** (W3C WCAG 2.2 relative luminance, IEC sRGB-to-D65 CIELAB, and Machado 2009 severity=100 simulation quantized to 8-bit sRGB prior to Euclidean `ΔE76`; nearest 1–12 pairs for `cblind` are `5-10` [D], `2-6` [P], and `1-11` [T]). **Rendering-stage bar audit**: translucent bar fills (`%86`) and CI bands (`%35`) composited over white are verified separately by [tests/audit_palettes.do](tests/audit_palettes.do) and pixel sampling in [tests/verify_t3_artifacts.ps1](tests/verify_t3_artifacts.ps1): `cblind` bar series 3 uses print-calibrated fill `"5 113 91"%86` (rendered `RGB(40,133,114)`, keeping `p3line` `"0 158 115"` unchanged), separating bars 1–3 to grayscale `156.80 / 181.59 / 103.03` (min gap `24.79` vs `0.00` in v2.3.0; rendered bar CVD `ΔE76` `43.80 / 33.02 / 21.91`); `barstyle(diverging)` bars render at grayscale `97.72 / 202.93 / 126.36` (min gap `28.65` theoretical / `29.12` measured PNG; CVD `ΔE76` `44.92 / 42.32 / 43.77`). Prefer core series 1–4 for 2–4 groups and pair additional series with dash patterns, markers, or direct labels. CVD simulations do not replace testing with real readers.

---

## 4. Syntax, Workflow, Pairing with `polish` & Full Options Reference

### 1. Command Syntax & Two-Step Lifecycle Rules

Formal syntax (aligned identically with `help figset`):

```stata
* Unified option interface (100% backward compatible)
figset [, pre_plot_options font_options post_plot_options session_options]

* Stata-style subcommands (shared core; full subcommand & option spelling required)
figset set [, preset(...) style(...) palette(...) font(...) exportformats(...) exportdpi(...)]
figset polish [grname] [, legendcols(...) legendpos(...) title(...) font(...) ...]
figset export [grname] using "file_stem" [, formats(...) dpi(...) replace|noreplace bwcheck strict]
figset check [grname] [using "file_stem"] [, printwidth(160) minfontsize(7) name(grname)]
figset colors [, palette(name) barstyle(mode)]
figset query | restore | reset | clearcache
```

`figset` strictly separates **pre-plot scheme configuration** from **post-plot `polish` & export editing**:

1. **Pre-plot**: `figset [, pre_plot_options]` (or `figset set, ...`) selects the scheme (`acadpub` or verified cached `_ap6_*` child scheme in `c(tmpdir)/acadpub_cache_v240`), optional explicit device font, and sticky session globals `$FIGSET_*`. It governs graphs drawn **after** the call (never alters colors of already-drawn graphs in memory).
2. **Plot**: Run `twoway`, `histogram`, `graph bar/hbar/box/pie`, `coefplot`, `binscatter`, etc.
3. **Post-plot**: `figset, polish [font_options export(...)]` executes five ordered steps on the active graph (or `name()`):
   - Applies optional `xsize()`/`ysize()` and `title()`/`xtitle()`/`ytitle()` overrides;
   - Reads the **target graph's own dimensions** and existing legend position (preserving pre-placed side/inside `ring(0)` 1-col layout unless `legendpos()` is passed, immune to unrelated `c(scheme)` switches), estimates bottom legend columns in Stata `gm` units from each label's longest visible line, scales `key_xsize`/`col_gap` on wide (`1.60x`) and slide (`1.12x`) canvases, runs `.legend.repositionkeys`, and **then** writes calibrated `specified_textwidth16` onto CJK/wide labels so legends center strictly on the plot region;
   - Enforces `textgap(1.65)` clearance on category axes (`grpaxis`, `supaxis`, `varaxis`) and `twoway ..., xlabel(..., noticks)` axes;
   - Splits single- and multi-line textboxes into mixed font spans when `font(simsun_times|arial_times)`, `cnfont()`, `enfont()`, or sticky `FIGSET_MIXED=1` is active (preserving blank lines and author SMCL emphasis, running *after* legend width locking so `{fontface}` tags never disturb centering);
   - Atomically exports exact-DPI raster/vector deliverables via `export()` with rollback on failure (and optional Windows `bwcheck`).

> **Key usage notes**:
> - **Full subcommand & option spelling**: All subcommand and option names in `figset` must be spelled out in full (e.g., `figset set`, `palette(cblind)`, `polish` — not abbreviated forms like `figset s`, `pal()`, or `pol`). Ambiguous abbreviations and cross-phase option mixing are rejected with `r(198)` / `r(101)` and zero state mutation; existing scripts using `figset, ...` continue to run unmodified.
> - **Bare `figset` vs partial calls**: Calling `figset` with **no arguments** resets all pre-plot options and clears `FIGSET_MIXED`/`FIGSET_MATHIT`; calling partial options such as `figset, palette(cblind)` preserves your active `style`, `spines`, `markstyle`, `histstyle`, and sticky fonts (note: switching `palette(mono)` without `barstyle()` selects `barstyle(ladder)`, while any chromatic `palette()` defaults back to `barstyle(categorical)`).
> - **Sticky fonts**: Setting `figset, font(arial_times) mathitalic` (or `font(simsun_times) mathitalic`) once before plotting allows subsequent `figset, polish` calls to apply font formatting and math italics automatically until cleared by bare `figset`, `figset, font(default)`, or `figset, reset`.
> - **Read-only palette query (`figset colors`)**: Reuse canonical colors in custom `rarea` CI bands, `rcap` error bars, or reference lines via `figset colors, palette(classic)` (`r(c1)` opaque base RGB, `r(bar1)` `%86`/`%88` translucent bar fill, `r(ci1)` `%35` CI band fill, `r(ci_area)` scheme default) without modifying `c(scheme)`, globals, device fonts, `e()`, or graphs.
> - **Session export defaults & native `gph`**: Set explicit batch defaults with `figset, exportformats("png pdf gph") exportdpi(320)`; subsequent `export()` calls inherit them atomically (`gph` via `graph save`), while per-call `formats()`/`dpi()` override once without writing back (orphan `formats()`/`dpi()` without `export()` still raises `r(198)`).
> - **Safe for estimation results**: `figset` never calls `discard`; `e()` and other named graphs in memory stay intact. Active-graph polish/export skips redundant `graph display`; `figset` is `rclass` and returns structured execution metadata in `r()`.

---

### 2. Practical Recipes (English Baseline, Chinese Bilingual & `graph combine`, Aligned with `help figset`)

#### A. English Example (`title` / `xtitle` / `ytitle` / `legend`, matching `help figset`)

```stata
sysuse auto, clear

* Reset sticky defaults, then apply wide layout & classic palette
figset
figset, style(wide) palette(classic)

twoway ///
    (scatter price weight if !foreign) ///
    (scatter price weight if foreign) ///
    (lfit price weight if !foreign) ///
    (lfit price weight if foreign), ///
    title("(a) Price vs. Weight Distribution (N=74)") ///
    xtitle("Vehicle weight x") ///
    ytitle("Price y (USD)") ///
    legend(order(1 "Domestic" 2 "Foreign" 3 "Domestic fit" 4 "Foreign fit"))

* Polish legend centering, apply Times New Roman math italics & export at 450 DPI
figset, polish font(arial_times) mathitalic ///
    export("fig_wide_en") formats("png pdf") dpi(450) bwcheck
```

#### B. Chinese / Bilingual Example (CJK `title` / `xtitle` / `ytitle` / `legend` with `SimSun` + `Times New Roman`)

```stata
sysuse auto, clear

* Reset sticky defaults, then apply wide layout & classic palette
figset
figset, style(wide) palette(classic)

twoway ///
    (scatter price weight if !foreign) ///
    (scatter price weight if foreign) ///
    (lfit price weight if !foreign) ///
    (lfit price weight if foreign), ///
    title("(a) 汽车价格与整车自重关系 (N=74)") ///
    xtitle("整车重量 w") ///
    ytitle("售价 p（美元）") ///
    legend(order(1 "国产车" 2 "进口车" 3 "国产拟合" 4 "进口拟合"))

* Auto-compact & center CJK legend + SimSun/Times math italics + 450 DPI export
figset, polish font(simsun_times) mathitalic ///
    export("fig_wide_cn") formats("png pdf") dpi(450) bwcheck
```

| Example A: English Output (`font(arial_times) mathitalic`) | Example B: Chinese / Bilingual Output (`font(simsun_times) mathitalic`) |
| :---: | :---: |
| ![English example output](figures/preview_example_en.png) | ![Chinese example output](figures/preview_example_cn.png) |

#### C. Dense Histogram (`histstyle(crisp)`) & Hollow Clean Scatter (`markstyle(clean)`)

```stata
sysuse auto, clear
figset
figset, palette(cblind) histstyle(crisp) markstyle(clean)
histogram mpg, bin(20) percent ///
    title("Fuel Economy Distribution (crisp histogram)") ///
    xtitle("Mileage (mpg)") ytitle("Percent")
figset, polish
```

#### D. Multi-Panel `graph combine` (Crucial Rule: **Polish Each Subplot BEFORE Combining**)

```stata
sysuse auto, clear
figset
figset, style(compact) palette(classic)

* Draw and polish EACH subplot individually before combining
twoway (scatter mpg weight if !foreign) (lfit mpg weight if !foreign), ///
    title("(a) Domestic") xtitle("Vehicle weight x") ytitle("Mileage y") ///
    legend(order(1 "Observed" 2 "Linear fit")) name(p1, replace)
figset, polish font(arial_times) mathitalic name(p1)

twoway (scatter mpg weight if foreign) (lfit mpg weight if foreign), ///
    title("(b) Foreign") xtitle("Vehicle weight x") ytitle("Mileage y") ///
    legend(order(1 "Observed" 2 "Linear fit")) name(p2, replace)
figset, polish font(arial_times) mathitalic name(p2)

* Combine calibrated to print width (preserves centered legends & fonts) and export
graph combine p1 p2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) ///
    title("Subsample Comparison (N=74)") name(comb, replace)
figset, polish font(arial_times) mathitalic name(comb) ///
    export("fig_combine_en") formats("png pdf") dpi(320) replace
```

> For Chinese/bilingual panels, swap the labels to Chinese and use `font(simsun_times) mathitalic` (see [examples/demo_acadpub.do](examples/demo_acadpub.do), [examples/demo_stage2_quality.do](examples/demo_stage2_quality.do), and [examples/demo_v250_features.do](examples/demo_v250_features.do) for diverging bars, native 5×5 quantile heatmaps, upgraded boxplots, hybrid stacked-bar labels, and print-width-calibrated `graph combine` recipes). For `twoway ..., by(...)` facets, simply run `figset polish` directly—facet subtitles are formatted automatically. For horizontal charts with long left-axis labels (such as `graph hbar` or horizontal `coefplot`), `acadpub` intentionally keeps `title_span no` by default so regular vertical charts remain centered over their plot region; add native `title("...", span)` (and optionally `legend(..., span)`) when canvas-centered headings are desired. Use `figset query` to inspect state, `figset restore` to revert pre-`figset` settings, or `figset reset` to restore native Stata defaults.

#### E. Print-Width Readability Calibration for `graph combine` (Measured on Windows Stata 18 PDF)

Raising PNG DPI increases pixel density only—it does not enlarge text at a fixed manuscript print width. Using **160 mm text width and 7.0 pt as an illustrative example only** (not a universal journal standard), the table below reports measured minimum non-empty PDF font sizes (`scaled_pt = raw_min_pt × target_width / pdf_width`):

| Layout & Options | PDF Physical Size | PNG Pixels (Effective DPI) | Raw Min Font Size | Scaled @ 160 mm |
| :--- | :---: | :---: | :---: | :---: |
| Single wide (`style(wide)`) | `6.80 × 3.30 in` (`172.7 mm`) | `2176 × 1056` (`320`) | `7.70 pt` (tick) | `7.13 pt` |
| Oversized 2-panel (`xsize(9.6) ysize(3.9) iscale(.83)`) | `9.60 × 3.90 in` (`243.8 mm`) | `2880 × 1170` (`300`) | `7.80 pt` (tick) | `5.12 pt` (too small) |
| **Calibrated horizontal** (`cols(2) xsize(7.2) ysize(3.2) iscale(1.05)`) | `7.20 × 3.20 in` (`182.9 mm`) | `2304 × 1024` (`320`) | `8.10 pt` (tick) | **`7.09 pt`** |
| **Calibrated vertical** (`cols(1) xsize(6.3) ysize(5.6) iscale(0.60)`) | `6.30 × 5.60 in` (`160.0 mm`) | `2016 × 1792` (`320`) | `8.11 pt` (tick) | **`8.11 pt`** |

#### F. Object × Output Format Font Support & PDF Embedding Matrix (Windows Stata 18.0, `font(simsun_times) mathitalic`)

Bitmap rendering cannot establish vector PDF font embedding. Measured directly from exported PDF font dictionaries, content streams, SVG styles, and reloaded `.gph` files:

| Graph Text Object | Rewritten by `polish`? | PNG (Raster) | PDF Actual Font & Embedding | SVG Style | Reloaded `.gph` |
| :--- | :---: | :--- | :--- | :--- | :--- |
| Title, subtitle, `by()` facet subtitles, axis titles, colorbar `ztitle`, `text()`, legend, note | **Yes (default)** | SimSun + Times (math italics; compact `2010–2023`) | CJK: `HPDF*+SimSun` (**embedded `/FontFile2`**); ASCII Latin/digits: `Times-Roman/Bold/Italic` (Base-14 Type1, **not embedded**); non-WinAnsi symbols (`τ`, `×`, `−`) fall back to system fonts unless `enfont("Georgia")` is set | Explicit `'SimSun'` and `'Times New Roman'` (not embedded; viewer fonts required) | Preserves SMCL tags intact; editable |
| Category axes (`over()`) & custom non-ASCII ticks | **Opt-in**<br>(`fontscope(labels)`) | OS fallback by default; SimSun + Times with `fontscope(labels)` | Default CJK falls back to `HPDF*+DengXian`; with `fontscope(labels)` unifies into `HPDF*+SimSun` (**embedded**) with zero left-spine shift and exact `hbar` coordinates | `'Helvetica'` by default; explicit CJK/Latin when opted in | Preserved intact inside LiveGPH |
| Numeric axis ticks, `blabel(bar)`, `mlabel()` | No (left intact) | Sans-serif digits | `Helvetica` (Base-14 Type1, **not embedded**) | `'Helvetica'` | Preserved intact |
| Embedded subplots in `graph combine` | Pre-polished before combining | Preserves pre-polished styling | Matches single graph; `polish` and `check` warn read-only if subplots were not pre-polished | Matches single graph | Preserved & editable |

#### G. Legacy vs. Subcommand Equivalence, Portable LiveGPH, Presets, Third-Party Interop & Read-Only Diagnostics (`v2.5.0`)

1. **Subcommand Equivalence & State Inheritance**: Subcommands share the single `figset` core and produce identical schemes, graph objects, exported deliverables, and `r()` results:

| Workflow Step | Legacy Unified Syntax (Fully Preserved) | Subcommand Syntax (Full Spelling) | State Scope & Phase Guard |
| :--- | :--- | :--- | :--- |
| Pre-plot setup | `figset, style(wide) palette(classic) font(simsun_times)` | `figset set, style(wide) palette(classic) font(simsun_times)` | Updates scheme & `$FIGSET_*` (incl. `fontscope()`); rejects post-plot/session options |
| In-memory polish | `figset, polish name(g1) legendcols(2) fontscope(labels)` | `figset polish g1, legendcols(2) fontscope(labels)` | Edits target graph only (incl. mixed fonts); rejects pre-plot/export options |
| Atomic export | `figset, name(g1) export("fig1") formats(png pdf gph) dpi(320) replace` | `figset export g1 using "fig1", formats(png pdf gph) dpi(320) replace` | Inherits `exportformats()`/`exportdpi()` when omitted; supports optional `bundlescheme` |
| Cross-session `.gph` | — | `figset use "fig1.gph", name(g1) replace` | Inspects `.gph` scheme header, regenerates missing `_ap6_*` child scheme, opens without `s2color` fallback |
| Session utility | `figset, query` / `restore` / `reset` / `clearcache` | `figset query` / `restore` / `reset` / `clearcache` | Mutually exclusive; rejects extra args or options |
| Read-only inspection | — | `figset colors` / `figset check [g1] [using "fig1"]` | Strictly read-only (zero writes to scheme, globals, device fonts, `e()`, graphs, or files) |

2. **Curated Presets (`preset()`)**: Available in both `figset, preset(...)` and `figset set, preset(...)`. Every call prints the full expanded configuration, never writes persistent device fonts, and lets any explicit option in the same call override the preset:

| Preset | `style` | `palette` / `barstyle` | `markstyle` | `font` / `mathitalic` | Default `exportformats` / `exportdpi` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `journal` | `default` | `classic` / `categorical` | `jewel` | `arial_times` / on | `"png pdf"` @ `450` |
| `journal_cn` | `wide` | `classic` / `categorical` | `jewel` | `simsun_times` / on | `"png pdf gph"` @ `320` |
| `slides` | `slides` | `classic` / `categorical` | `jewel` | `arial_times` / off | `"png pdf"` @ `300` |
| `print` | `default` | `mono` / `ladder` | `clean` | `default` / off | `"png pdf"` @ `450` |

3. **Strictly Read-Only Publication Diagnostics (`figset check`)**:

```stata
figset set, preset(journal_cn)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("Single-Graph Check") legend(order(1 "Domestic" 2 "Foreign")) name(g1, replace)
figset polish g1, legendcols(2) fontscope(labels)
figset export g1 using "out/fig1", replace
figset check g1 using "out/fig1", printwidth(160) minfontsize(7)
```

- Output is strictly divided into four blocks: (1) declared in-memory graph properties, actual multi-series bar grayscale separation across both `bargraph_g` and `hbargraph_g` (warns `bar_grayscale_collision` when `< 15`), and `combinegraph_g` unpolished-subplot inspection; (2) exported disk-file readback (cross-platform pure Mata PNG `IHDR`/`pHYs`/effective DPI, PDF `/MediaBox` & compact-dictionary-safe embedded vs. unembedded `/Font` inventory, GPH `LiveGPH` header; plus Windows-only optional `.NET DeflateStream` PDF stream diagnostics separating body vs. super/subscript min font sizes with font & text attribution, ideograph-level CJK font-split detection excluding Base-14 symbol fallbacks, and MediaBox edge-clipping detection); (3) scenario scaling estimates at user-specified `printwidth()` mm / `minfontsize()` pt with an explicit `[UPSCALING]` banner when `scale_factor > 1.02` (illustrative target, not a universal journal rule); and (4) explicit `unchecked_items`. When files or platform stream capabilities are unavailable, `r(status)` returns `"unchecked"` (or `"warn"` if warnings exist) and never falsely returns `"ok"`.

4. **Third-Party Community Package Interoperability (Zero Runtime Dependency)**:

| Community Package | Recommended Color & Polish Workflow | Notes |
| :--- | :--- | :--- |
| `coefplot` | Plot directly; inherits active `acadpub` palette automatically | Pair with `figset polish, fontscope(labels)` to unify Chinese coefficient labels in `SimSun` |
| `binscatter2` | Query `figset colors, palette(cblind)` and pass `colors("`r(c1)'" "`r(c2)'" "`r(c3)'")` | Overrides hardcoded defaults with exact canonical RGB match |
| `binsreg` | Query `figset colors, palette(cblind)` and pass `bycolors(`""`r(c1)'""' `""`r(c2)'""' `""`r(c3)'""')` | Matches `binsreg` compound-quote parser with exact RGB parity |
| `binscatter` (7.02) | Run `binscatter y x, by(grp) savedata("tmp") replace`, import `tmp.csv`, and plot `x_by1/y_by1...` via native `twoway` | Older `binscatter` rejects RGB triples in `colors()`; native `twoway` preserves palette and `jewel` markers |
| `grc1leg2` | Polish each subplot first, combine with `grc1leg2 ..., legendfrom(...)`, then polish the outer figure | Automatically centers the shared bottom legend with target-canvas key scaling |

> **Verified vs. Untested Environments**: Full automated regression and PDF/pixel verification have been completed on **Windows Stata 18.0** only. **Stata 16.0 / 17.0, macOS / Linux, and SVG / EPS edge cases** have not yet been tested directly on target platforms.

---

### 3. Complete Options Reference

| Option | Default & Allowed Values | Phase & Description |
| :--- | :--- | :--- |
| `preset(name)` | `journal` \| `journal_cn`<br>`slides` \| `print` | **Pre-plot**: Expands curated defaults and prints the full expanded config (never alters persistent device fonts); explicit options always override. |
| `style(name)` | Default: `default`<br>`compact` \| `wide` \| `square` \| `slides` | **Pre-plot**: Presets canvas size and font scale (`default` `5.55×3.60`, `compact` `4.45×3.35` for subplots, `wide` `6.80×3.30` with automatic legend key widening, `square` `4.20×4.20`, `slides` `7.20×4.50` bold). |
| `palette(name)` | Default: `classic`<br>`cblind` \| `forest` (`oxford`) \| `arctic`<br>`sienna` \| `scarlet` \| `burgundy` \| `mono` | **Pre-plot**: Switches among 8 audited palettes with translucent fills, darker borders, white pie dividers, and orthogonal line/marker differentiation. |
| `barstyle(mode)` | Color default: `categorical`<br>`mono` default: `ladder`<br>Optional: `diverging` \| `diverging_rev` | **Pre-plot**: `categorical` aligns bar colors with scatter/box series; `ladder` uses dark-to-light shade steps (`mono` 9-step gray / color 1–4 ramp); `diverging` / `diverging_rev` provides a 3-class semantic deep blue / light neutral gray / terracotta triad (grayscale gap `28.65`–`29.12`, CVD `ΔE76 > 42`). |
| `spines(type)` | Default: `open` \| Optional: `box` | **Pre-plot**: `open` removes top/right axes with `#EAECEF` solid horizontal grid; `box` draws a 4-sided closed frame with major grids off. |
| `markstyle(type)` | Default: `jewel` \| Optional: `clean` | **Pre-plot**: `jewel` pairs `%74` translucent inner fills with `%96` dark `0.35` rims; `clean` fills interiors with crisp white (`%96`) and `0.44` saturated rims. |
| `histstyle(type)` | Default: `default` \| Optional: `crisp` | **Pre-plot**: Sets histogram/bar stroke width (`0.40`/`0.28` standard vs `0.12`/`0.14` hairline edges in `crisp` for dense 50–200+ bin bunching charts). |
| `font(name)` | Default: `default` (Stata native)<br>`simsun_times` (`mixed`/`cn_en`) \| `arial_times` (`sans_serif`)<br>`dengxian` \| `yahei` \| `simsun` \| OS font | **Typography**: Keeps native device fonts at `default`; `simsun_times` / `arial_times` enable bilingual script splitting; `dengxian`/`yahei`/`simsun` bind device-level Stata fonts. |
| `cnfont()`<br>`enfont()` | Default: `SimSun` / `Times New Roman`<br>Any installed font family name | **Typography**: Overrides the CJK or Latin/numeric/Greek font family and automatically activates mixed-script splitting (`FIGSET_MIXED=1`). |
| `mathitalic`<br>`nomathitalic` | Off by default (sticky toggle) | **Typography**: `mathitalic` italicizes isolated single Latin & Greek variables (`t`, `x`, `τ`) while keeping panel tags `(a)–(h)` / `(A)–(H)` and uppercase acronyms (`ATE`, `DID`) upright, compact en-dashes `–` in Latin runs, and `——` in CJK runs; `nomathitalic` clears it. |
| `fontscope(mode)` | Default: `titles`<br>Optional: `labels` | **Typography (pre- or post-plot)**: `titles` covers titles, facet subtitles, axis titles, colorbar `ztitle`, `text()`, legend, and notes; opt-in `labels` additionally converts non-ASCII categorical/custom axis ticks while keeping numeric ticks and exact `hbar` coordinates intact with atomic rollback. |
| `polish` | Post-plot master pass | **Post-plot**: Reclaims excess CJK vertical-axis left whitespace, runs smart bottom legend layout & CJK centering, wide key boost, `noticks`/category gap protection, active mixed-font splitting, and optional export. |
| `autolegend`<br>`noautolegend` | On automatically under `polish` | **Post-plot**: `noautolegend` preserves manual `legend(cols(...))` during mixed-font polishing/export; `autolegend` alone updates legend columns/centering without touching fonts. |
| `legendcols(#)`<br>`legendpos(pos)` | Column integer / clock pos (`bottom`, `top`, `right`, `left`, or `1–12`) | **Post-plot**: Locks column count or legend position explicitly while preserving CJK legend width compaction and centering. |
| `title()`<br>`xtitle()` \| `ytitle()` | Keeps existing text<br>Single- or multi-line string | **Post-plot**: Overrides title or axis titles directly in memory without re-running the plot command (rolls back and halts export on write failure). |
| `xsize(#)` \| `ysize(#)`<br>`name(gname)` | Inherits active figure dimensions<br>Inches / graph name in memory | **Post-plot**: Overrides figure size before export or targets a named graph stored in memory (orphan `name()` raises `r(198)`). |
| `exportformats()`<br>`exportdpi(#)` | Default: `"png pdf"` @ `450` DPI<br>Formats: `png` \| `pdf` \| `svg` \| `eps` \| `gph` | **Pre-plot/Session**: Sets explicit defaults inherited by subsequent `export()` calls; per-call `formats()`/`dpi()` override without write-back; cleared by bare `figset`, `reset`, or `restore`. |
| `export(stem)`<br>`formats()` \| `dpi(#)`<br>`bundlescheme` | Inherits session defaults (`"png pdf"` @ `450`)<br>Formats: `png` \| `pdf` \| `svg` \| `eps` \| `gph` | **Export**: Strips extensions (incl. `.gph`), deduplicates formats, and writes atomically via same-directory temp files with rollback (`gph` via `graph save`, raster/vector via `graph export`); optional `bundlescheme` copies the active dynamic `.scheme` beside `.gph`. PNG width is `round(declared_xsize * dpi)` (pre-checked against `8..16,000` px), giving effective DPI at declared width while Stata keeps PNG `pHYs` metadata at ~96 DPI; vector PDF preserves declared physical inches. |
| `figset use` | `"file.gph"`<br>`name()` \| `replace` \| `nodraw` | **Cross-session loader**: Reads `.gph` scheme header, regenerates any missing `_ap6_*` child scheme into cache, and opens via `graph use` without `s2color` fallback (accepts both `name(g1) replace` and `name(g1, replace)`). |
| `figset colors` | Optional `palette()` / `barstyle()` | **Read-only query**: Returns canonical 1–12 base RGBs `r(c#)`, translucent bar fills `r(bar#)`, CI fills `r(ci#)`/`r(ci_area)`, jewel markers `r(mfill#)`/`r(mrim#)`, and histogram specs without mutating state or graphs. |
| `figset check` | `[grname] [using "stem"]`<br>`printwidth(160)` \| `minfontsize(7)` | **Read-only diagnostics**: Reports declared properties, `bargraph_g`/`hbargraph_g` grayscale separation, unpolished `graph combine` subplots, PNG/PDF/GPH readback (plus Windows optional `.NET` body vs. script min font size, attribution, CJK ideograph split, and MediaBox clipping), scenario scaling with upscaling notice, and explicit `unchecked_items`. |
| `replace` / `noreplace`<br>`strict` | Overwrite & strict-failure toggles | **Export/Validation**: `replace` explicitly permits overwriting; `noreplace` aborts with `r(602)` if any target exists (omitting both keeps backward compatibility with a transitional notice). `strict` upgrades automatic `polish`/`bwcheck` failures to non-zero errors blocking export. |
| `bwcheck` | Off by default (toggle, requires `png`) | **Export**: On Windows alongside PNG export, renders grayscale proof `<stem>_bw.png` (`0.299R + 0.587G + 0.114B`) via an isolated per-call temp script; reports skipped when PNG is absent or on non-Windows, and never mistakes stale files for success. |
| `query` / `reset`<br>`restore` / `clearcache` | No arguments (mutually exclusive) | **Session**: `query` inspects state read-only; `reset` restores Stata's built-in scheme and globals without altering untouched device fonts; `restore` reverts saved pre-`figset` scheme, cache `adopath`, and modified device fonts; `clearcache` removes verified files from the versioned cache directory. |

> Pure Stata scheme syntax (`set scheme acadpub` or `twoway ..., scheme(acadpub)`) works directly without calling `figset`.

---

## 5. Repository Structure

```text
stata-acadpub/
├── stata.toc                        # Stata net install table of contents
├── acadpub.pkg                      # Stata net install package manifest (v2.5.0)
├── install_local.do                 # Offline installer for unzipped collaboration bundles
├── README.md                        # Chinese guide (中文使用与设计指南)
├── README_EN.md                     # English guide (this document)
├── LICENSE                          # MIT License (Copyright (c) 2026 probmetrics)
├── .gitignore
├── a/
│   └── acadpub.sthlp                # help acadpub interactive quick switcher
├── f/
│   ├── figset.ado                   # Main figset command (v2.5.0)
│   └── figset.sthlp                 # Full help figset reference manual
├── s/
│   └── scheme-acadpub.scheme        # Base publication scheme file (v2.5.0)
├── examples/
│   ├── demo_acadpub.do              # Quick starter, graph combine & read-only check workflow
│   ├── demo_stage2_quality.do       # Diverging bars, tiny-segment labeling & print-width combine recipes
│   ├── demo_v250_features.do        # 2D contour/5x5 heatmap, boxplots, crisp labels & figset use showcase
│   └── render_showcase_boards.do    # Pure-Mata deterministic generator for all 24 showcase boards
├── tests/                           # Zero-dependency isolated regression suites (palettes, text, export, quality, perf, interop)
└── figures/                         # Native contrast preview, visual upgrades & all 8 themes (3-part showcase boards)
```

---

## 6. Acknowledgments

This project builds on and owes generous credit to:

1. **Asjad Naqvi & [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack)**: Direct inspiration for the white open-spine aesthetic, GitHub `net install` packaging, accessible `cblind1` design philosophy, and the 12-graph benchmark suite & test dataset.
2. **Stata Community Visualization Pioneers**: **Trenton Mize** ([`cleanplots`](https://www.trentonmize.com/software/cleanplots)), **Daniel Bischof** (`blindschemes` / `plotplain`), and **Ben Jann** (`grstyle`, `palettes`, `colrspace`) for advancing publication-grade graphics ergonomics in Stata (`scheme-acadpub.scheme` extends Stata's built-in `s2color` via `#include s2color` with Stata 16.0+ zero-dependency support).
3. **Color Science & Accessibility Frameworks**: **Masataka Okabe & Kei Ito** (*Color Universal Design*), **Paul Tol** (*Colour Schemes*), **W3C WCAG** non-text contrast criteria, **CIE $L^*a^*b^*$** perceptual uniformity metrics, and **Machado, Oliveira & Fernandes (2009)** CVD simulation matrices.
4. **Data Visualization Craft**: **Edward Tufte**'s data-ink principles and scientific palette curation notes (including Burgundy × Slate Rock × Warm Sand harmonies inspiring `burgundy`).

---

## 7. Citation & License

- **License**: [MIT License](LICENSE)
- **Maintainer**: `probmetrics` ([https://github.com/probmetrics/stata-acadpub](https://github.com/probmetrics/stata-acadpub))
- If you use `acadpub` / `figset` in published research or replication packages, please cite `acadpub / figset (https://github.com/probmetrics/stata-acadpub)`.
