# acadfig · Publication-Grade Stata Graphics Scheme & `figset` Toolkit

**中文说明 / Language**: **[中文文档 (README.md)](README.md)** | **English Documentation (`README_EN.md`)**

[![Stata](https://img.shields.io/badge/Stata-%3E%3D%2016.0-1E5874.svg)](#2-installation)
[![Version](https://img.shields.io/badge/Version-3.2.0-608CAE.svg)](#1-key-features)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-3E7CB1.svg)](#1-key-features)
[![AcadPub Suite](https://img.shields.io/badge/AcadPub%20Suite-acadfig--stata-245C4F.svg)](#7-acadpub-suite)
[![License: MIT](https://img.shields.io/badge/License-MIT-B05236.svg)](LICENSE)

`acadfig` (`v3.2.0`, repository `acadfig-stata`, formerly `acadpub` in `v2.x`, part of **AcadPub Suite**) pairs a pure-white, open-spine airy editorial Stata graphics scheme ([scheme-acadfig.scheme](s/scheme-acadfig.scheme)) with the interactive [figset.ado](f/figset.ado) toolkit — covering a unified airy structural skeleton across all 8 curated palettes, white-seam flat & stacked bars (`pstyle(p1bar..p3bar)` + `barbase`), same-color fine `rcap` whiskers across all 15 series (`pstyle(p1..p15)`) with opt-in borderless `%20` CI clouds, tall-combine outer text calibration, one-line presets (`preset(journal_cn)` defaulting to `fontscope(labels)`), target-aware legend centering, multi-line bilingual typography, cross-session LiveGPH reopening (`figset use`), atomic multi-format export, Stata-style subcommands, and strictly read-only publication diagnostics.

> **Compatibility & Dependencies**: **Zero third-party package dependencies**; runs out of the box on Stata 16.0+ (`s2color`-compatible base) across economics, political science, sociology, public policy, management, replication packages, and academic presentations. Full automated regression and PDF/pixel checks are verified on **Windows Stata 18.0** (Stata 16/17 and macOS/Linux have not yet been tested on target platforms).

---

## 1. Key Features

1. **Unified Airy Editorial Visual Skeleton & Nordic Baseline (`v3.2.0`, `classic` default)**
   - **Cohesive structural skeleton across all 8 themes**: Retreating `#4B5563` slate axes (`0.18`), short outward ticks (`0.88`), print-safe `#E4E8EE` solid horizontal grids (`0.18`; `#DAE0E8` / `0.22` in `slides`), generous `axis_title_gap` (`1.80` default, `1.70` compact/wide/square, `1.90` slides — keeping vertical CJK y-axis titles clear of multi-digit ticks), and crisp editorial curve weights (`0.40/0.36/0.38/0.36`, lifted cohesively across all 15 series under `style(slides)`).
   - **Nordic Petrol × Terracotta baseline (`classic`)**: Anchored on Nordic petrol blue (`#1E5874`) × muted terracotta (`#B05236`) × Nordic mist blue (`#608CAE`) × deep slate charcoal (`#2E3844`), exceeding WCAG `3.0:1` across all 12 series (`minCR = 3.584`, `min ΔL*(1–4) = 10.03`).

2. **White-Seam Airy Bars, Borderless Gossamer CI Clouds & Hue-Faithful Contrast**
   - **Unified white-seam bars across all Stata bar families**: `bar`, `hbar`, `rbar`, and `twoway bar` share `%88` (`cblind` `%86`) airy fills and pure-white `0.18` dividers — flat and borderless on white paper, cleanly breath-seamed on stacked charts. Curated 3-bar triads across all 8 themes + `diverging` pass BOTH Rec.601 (`>= 21.8`) and CIE `L*` (`>= 8.4`) grayscale gates, while wide-gamut `mono` achieves `Rec.601 = 55.3` (3-bar) and `38.4` (4-bar) with automatic slate edge protection (`#949CA6`) on pale bars (`Gray > 190`).
   - **Same-color fine `rcap` whiskers (default unshaded) & opt-in borderless `%20` CI clouds (`v3.2.0`)**: All 15 series across all 8 themes bind `twoway rcap`/`rspike` (`pstyle(p1..p15)`) to refined same-color `%72` solid whiskers (`0.22` default / `0.20` compact / `0.28` slides), enabling clean unshaded interval plots in one line with zero manual RGBs; prepend `(rarea ..., sort pstyle(ci))` or `pstyle(ci2)` whenever optional borderless `%20` CI shading is desired (`10.2%–18.1%` print ink across all 16 bands).
   - **Markers (`markstyle`) & fill contrast (`fillstyle(contrast)`)**: All 8 themes default to airy `jewel` scatters (`%76` translucent fill + `%94` rim `0.20`), hollow `clean` rings (`0.36`), and alternating dark-vs-light `contrast` markers (`ΔL* = 36.2–51.3`); `fillstyle(contrast)` / `preset(contrast)` extends the same polarity to grouped `graph box` (`ΔL* = 36.1–51.7`), solid-outline overlaid `twoway area` (`ΔL* = 20.6–28.9`), and gentle overlaid histograms (`ΔL* = 22.7–29.7`, see [examples/demo_v270_fillstyle_contrast.do](examples/demo_v270_fillstyle_contrast.do)).
   - **One-click polish helpers (`barbase` / combine outer calibration / `panelstrip` / `fixmarkers`)**: `barbase` seats `twoway bar`/`rbar`/histograms flush on the X-axis; `figset polish` automatically calibrates outer `title`/`note` sizes on tall multi-row `graph combine` canvases (`min(x,y) > 4.2 in`) so footnotes never tower over subplot titles; opt-in `panelstrip` adds cool-gray subplot headers while keeping outer titles borderless; `fixmarkers` restores 3D markers on flattened third-party scatters (`binscatter2`, `binsreg`, `rdplot`); and `figset colors` returns semantic neutrals (`r(shade)`, `r(refline)`, `r(baseline)`, `r(ink)`, `r(muted_text)`) plus `r(hist_baropt)` (see [examples/demo_v320_empirical_polish.do](examples/demo_v320_empirical_polish.do)).

3. **WCAG Graphical Contrast & Multi-Way Print Distinction**
   - All 8 base palettes exceed the WCAG `3.0:1` non-text contrast threshold against `#FFFFFF` across all 12 series (lowest `3.168` on `arctic`), paired with distinct dash patterns, line weights, filled/hollow symbols, and Windows `bwcheck` grayscale proofing.
   - `classic`, `arctic`, `sienna`, `scarlet`, `burgundy`, and `mono` preserve core 1–4 luminance separation (`min ΔL* >= 6.71`), while `cblind` achieves Machado severity-100 CVD `min ΔE76` of `19.79`–`37.35` on series 1–4 (reproducible audit in [tests/audit_palettes.do](tests/audit_palettes.do)).

4. **Target-Graph Legend Centering, CJK Axis Whitespace Reclamation & `graph combine` Preservation**
   - **Canvas alignment & CJK axis fix**: Plot-aligned borderless legends (`legend_span no`) pair with full-width footnotes (`note_span yes`) that never crowd y-axis titles. Before legend layout, `figset polish` compensates Stata's UTF-8 width over-allocation (~`1.87 em`/char) on vertical axes carrying Chinese category/coefficient labels (`coefplot`, `graph hbar`, `by()` facets), reclaiming dead left whitespace idempotently with zero overhead on ASCII/numeric axes.
   - **Exact centering & subplot retention**: Reads the **target graph's own declared dimensions, aspect ratio, and actual plot width (`plotregion1.xsize_ren`)**, preserves pre-placed side/inside `ring(0)` legends (immune to unrelated `c(scheme)` switches), scales key widths on wide (`1.25x`) and slide (`1.12x`) canvases, and locks compact `specified_textwidth16` widths after `.legend.repositionkeys` (including CJK compaction under `polish + noautolegend` and multi-line ASCII width guards; measured single- and multi-line PDF offsets `0.28%`–`0.78%`, zero clipping). Pre-polishing subplots before `graph combine` preserves centering across panels, and unpolished subplots trigger a read-only reminder.

5. **Non-Destructive Multi-Line Typography, Refined Chart Types & Portable LiveGPH**
   - **Zero device-font pollution**: Leaves persistent `graph set` device fonts untouched under bare `figset`, mixed-font modes, and `install_local.do`. `font(simsun_times) mathitalic` splits single- and multi-line titles, `by()` facet subtitles, notes, axis titles, `text()`, colorbar `ztitle`, and legend labels via in-graph SMCL into **SimSun + Times New Roman** with italics on isolated variables while keeping `(a)–(h)` / `(A)–(H)` tags and uppercase acronyms (`ATE`, `DID`) upright, compact en-dashes (`2010–2023`), and Chinese `——` intact — with atomic rollback on failure.
   - **Labels, heatmaps & cross-session `.gph`**: Opt-in `fontscope(labels)` unifies non-ASCII categorical/custom ticks in `SimSun` with zero left-spine shift and exact `hbar` coordinates. Ships cool-gray `by()` facet headers, series-rimmed boxplots, slim 2D contour colorbars, `>= 7 pt` default labels at 160 mm, cross-session `figset use` (plus optional `bundlescheme`), and 5×5 continuous-gradient heatmap + nested 90%/95% CI `coefplot` recipes (see [examples/demo_v250_features.do](examples/demo_v250_features.do)).

6. **20-Panel 3-Part Showcase across All 8 Themes (Self-Contained Simulation)**
   - Combines the 12 [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack) benchmark graphs (`Part 1` & `Part 2`) with an 8-panel empirical research & policy-evaluation gallery (`Part 3`), generated deterministically in pure Mata by [examples/render_showcase_boards.do](examples/render_showcase_boards.do) with zero external data dependencies.

---

## 2. Installation

### Option 1: Direct Install from GitHub (Recommended)

Run in Stata:

```stata
net install acadfig, from("https://raw.githubusercontent.com/probmetrics/acadfig-stata/main") replace
```

Re-run the same command with `replace` anytime to upgrade to the latest version.

---

### Option 2: Offline Install (Collaborators & Restricted Networks)

Download the release zip archive (or clone the repository), unzip, and run either:

```stata
* Method A: run the bundled offline installer
cd "path/to/acadfig-stata"
do install_local.do

* Method B: install directly from local directory
net install acadfig, from("path/to/acadfig-stata") replace
```

---

### Option 3: Embed Inside a Replication Package (Zero Global `PLUS` Edits)

Copy `a/`, `f/`, and `s/` into a subfolder of your replication package (e.g. `code/acadfig-stata/`) and add two lines at the top of your master `.do` file:

```stata
adopath ++ "code/acadfig-stata"
figset
```

Verify installation anytime with:

```stata
help figset
help acadfig
figset, query
```

---

## 3. Benchmarks & Visual Gallery (8 Curated Palettes × 3-Part Showcase)

### 1. Native Stata (`stcolor`) vs. `acadfig` (`classic`) & Exact-Centered Bilingual Export

| Stata Native (`stcolor`) vs. `acadfig` (`classic`) | Bilingual Typography (`SimSun` + `Times New Roman` + `mathitalic`) |
| :---: | :---: |
| ![Stata native vs acadfig](figures/preview_before_after.png) | ![Mixed typography export](figures/preview_mixed_polish.png) |

#### All 8 Palettes — Stacked Bar Overview
All 8 themes share the same clean layout (`#4B5563` axes, `#E4E8EE` print-safe horizontal grids, `0.18` pure-white dividers, dual Rec.601 & CIE `L*` grayscale checks, and slate edge protection on pale `mono` bars).

![All-8 Palettes Stacked Bar Overview](figures/preview_v310_all8_cohesion.png)

#### Empirical Research Charts: Vertical Stacked Bar & Dual-Panel Event Study
Rendered directly under default `classic` with zero manual bar overrides, borderless `%20` CI bands (`pstyle(ci)` / `pstyle(ci2)`), same-color `rcap` whiskers (`pstyle(p1)`), and opt-in `panelstrip` subplot headers (full reproducible scripts in [examples/demo_v310_editorial.do](examples/demo_v310_editorial.do) and [examples/demo_v320_empirical_polish.do](examples/demo_v320_empirical_polish.do)).

| Vertical 100% Stacked Bar (White Dividers & Centered Labels) | Dual-Panel Dynamic Event Study (CI Band + Error Bars vs. CI Band Only) |
| :---: | :---: |
| ![Vertical Stacked Bar Showcase](figures/preview_v310_stacked_bar.png) | ![Dual-Panel Dynamic Event Study Showcase](figures/preview_v310_event_study.png) |

#### Print-Calibrated Bars: Color vs. B&W Grayscale Proof
`palette(cblind)` min gray gap `35.99` (`ΔL* = 11.7`); `barstyle(diverging)` min gray gap `35.42` (`ΔL* = 11.6`); right column rendered directly via `bwcheck`.

![Print-Calibrated Bars Color vs B&W Proof](figures/preview_v240_bars_print.png)

#### Advanced Chart Types (2D Contour, Boxplots & Stacked-Bar Labels)
2D contour colorbar with mixed-font `ztitle`, series-rimmed `graph box` with translucent outliers, and crisp `>= 7 pt` stacked-bar labels (see [examples/demo_v250_features.do](examples/demo_v250_features.do)).

![2D Contour, Boxplot, and Stacked-Bar Label Showcase](figures/preview_v250_visual_upgrades.png)

#### High-Contrast Scatter Markers, Subplot Headers & Scatter Restoration
`markstyle(contrast)` hue-faithful dark-vs-light markers, opt-in `panelstrip` cool-gray subplot headers, and `fixmarkers` marker restoration (see [examples/demo_v260_visual_globals.do](examples/demo_v260_visual_globals.do)).

| `markstyle(contrast)` + `panelstrip` (4 Palettes) | `fixmarkers` Flattened Scatter Restoration (Before / After) |
| :---: | :---: |
| ![Contrast Markers and Panel Strips](figures/preview_v260_contrast_4palettes.png) | ![Fixmarkers Before and After](figures/preview_v260_fixmarkers_compare.png) |

#### Contrast Fills for Grouped Boxplots, Overlaid Densities & Histograms
`fillstyle(contrast)` & `preset(contrast)`: zero-manual-RGB grouped boxplots, solid-outline overlaid density areas, and overlaid histograms (see [examples/demo_v270_fillstyle_contrast.do](examples/demo_v270_fillstyle_contrast.do)).

| `preset(contrast)` 4-Palette Grouped Boxplots | `fillstyle(contrast)` Overlaid Density Areas & Histograms |
| :---: | :---: |
| ![Grouped Boxplot Contrast Showcase](figures/preview_v270_box_contrast_4palettes.png) | ![Overlaid Density Area and Histogram Contrast Showcase](figures/preview_v270_area_hist_contrast.png) |

---

### 2. All 8 Themes across 20 Chart Types (3-Part High-Resolution Showcase)

Each theme is independently rendered across three readable boards (Parts 1–2 follow the 12-graph `stata-schemepack` benchmark; Part 3 demonstrates 8 empirical social-science & policy graph types simulated purely in Mata):
- **Part 1/3 (`2800×1687 px`)**: `1. Scatter (jewel default)` / `2. Line (12 groups)` / `3. Scatter + Labels` / `4. By Graphs (2x2)` / `5. Confidence Bands` / `6. Range Plot`
- **Part 2/3 (`2800×1687 px`)**: `7. Histogram` / `8. Density Area` / `9. Box` / `10. Bar` / `11. Hbar Stacked (%)` / `12. Pie`
- **Part 3/3 (`3200×1812 px`)**: `13. Bunching Histogram + Fit` / `14. Overlaid Histograms + Medians` / `15. Signed Bar + CI` / `16. Specification Bars + CI` / `17. Dynamic Event Study (CI + rcap)` / `18. Paired Coefficient Error Bars` / `19. Sensitivity Bounds` / `20. Grouped Line + CI`

#### 01/8 `classic` — Nordic Petrol Blue × Warm Terracotta × Mist Blue × Deep Slate (Default)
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

### 3. Quantitative Palette Audit

Computed directly from the base RGB definitions in `f/figset.ado`; reproducible script in [tests/audit_palettes.do](tests/audit_palettes.do).

| Palette | Visual Role & Positioning | Core Signature (1–4) | Min CR<br>(1–12) | ΔL*<br>(1–4) | ΔE76 (1–4)<br>D/P/T | ΔE76 (1–12)<br>D/P/T |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **`classic`** | Default Nordic Airy Baseline | Petrol Blue × Terracotta × Mist Blue × Slate | `3.584` | `10.03` | `17.92/16.83/20.56` | `7.52/4.50/6.92` |
| **`cblind`** | Extended Okabe-Ito CVD-Friendly | Cobalt Blue × Vermilion × Sea-Teal × Charcoal | `3.421` | `3.56` | `37.30/37.35/19.79` | `1.65/5.31/5.10` |
| **`forest`** | Botanical Pine & Antique Copper | Pine Green × Antique Copper × Royal Blue × Slate | `3.704` | `0.81` | `28.00/28.33/11.73` | `3.29/1.83/5.33` |
| **`arctic`** | Crisp Polar Cold Contrast | Glacier Cyan × Deep Slate × Crimson Focal × Frost | `3.168` | `7.46` | `20.15/13.31/23.96` | `4.35/3.38/6.42` |
| **`sienna`** | Warm Earthy Finance & Policy | Burnt Sienna × Limestone × Petrol-Teal × Umber | `3.311` | `8.18` | `28.21/21.24/32.32` | `3.20/3.05/6.42` |
| **`scarlet`** | Minimalist Editorial Crimson | Lacquer Crimson × Steel Blue × Charcoal × Pewter | `3.314` | `6.71` | `27.52/22.91/26.33` | `4.04/3.82/4.03` |
| **`burgundy`** | Editorial Wine & Fog Pewter | Burgundy Wine × Fog Pewter × Dusty Plum × Ink | `3.236` | `7.58` | `20.55/11.30/18.79` | `3.57/2.12/3.85` |
| **`mono`** | 12-Step Monochrome Print | Obsidian-to-Silver Grayscale | `3.587` | `11.15` | `11.17/11.14/11.21` | `2.15/1.99/2.09` |

> **Audit Methodology & Rendering-Stage Notes**
> - **Base-color metrics**: Apply to opaque line/marker base colors using W3C WCAG 2.2 contrast against `#FFFFFF` (lowest unrounded `3.168`, ~`3.17`, on `arctic`), IEC sRGB-to-D65 CIELAB lightness gap (`ΔL*`), and Machado (2009) severity-100 CVD simulation quantized to 8-bit sRGB prior to `ΔE76` (nearest 1–12 pairs for `cblind`: `5-10` [D], `2-6` [P], `1-11` [T]).
> - **Rendering-stage bar & CI audit (`v3.1.0`)**: Curated 3-bar triads across all 8 themes and `barstyle(diverging)` composited over white are verified by [tests/audit_palettes.do](tests/audit_palettes.do) and [tests/test_v310_airy_editorial.do](tests/test_v310_airy_editorial.do), **every palette clearing BOTH Rec.601 (`>= 21.8`) and CIE `L*` (`>= 8.4`)**: `classic` (`137.6 / 171.7 / 204.0`, gap `32.2` / `ΔL* 10.7`), `cblind` (keeping Candidate 6A `"5 113 91"%86` on bar 3 and `p3line` unchanged: `139.0 / 192.7 / 103.0`, gap `36.0` / `ΔL* 11.7`, CVD `39.0 / 34.1 / 15.0`), `forest` (`21.8` / `8.4`), `arctic` (`38.2` / `15.2`), `sienna` (`45.2` / `16.8`), `scarlet` (`35.9` / `14.8`), `burgundy` (`31.0` / `10.8`), wide-gamut `mono` (3-bar `55.3` / `20.3`, 4-bar `38.4` / `15.9`, automatic `"148 156 166"` edge on pale bars `> 190`), and `barstyle(diverging)` (`111.9 / 204.3 / 147.3`, gap `35.4` / `ΔL* 11.6`, CVD `36.6 / 34.1 / 39.5`). All 16 borderless `%20` primary/secondary CI bands achieve `10.2%–18.1%` print ink (`classic` `CR = 1.37`, `scarlet` slate anchor `1.40`).
> - **Multi-series & 4+ bar B&W guidance**: Prefer core series 1–4 for lines/scatters and combine extra series with dash patterns, markers, or direct labels; for 4+ categorical bars that must print clearly in B&W, prefer `palette(mono)`, `barstyle(ladder)`, or `blabel(bar)` annotations. CVD simulations do not replace testing with real readers.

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
figset export [grname] using "file_stem" [, formats(...) dpi(...) replace|noreplace bundlescheme bwcheck strict]
figset use "file.gph" [, name(grname) replace nodraw]
figset check [grname] [using "file_stem"] [, printwidth(160) minfontsize(7) name(grname)]
figset colors [, palette(name) barstyle(mode) markstyle(type) fillstyle(type)]
figset query | restore | reset | clearcache
```

`figset` strictly separates **pre-plot scheme configuration** from **post-plot `polish` & export editing**:

1. **Pre-plot**: `figset [, pre_plot_options]` (or `figset set, ...`) selects the scheme (`acadfig` or verified cached `_af6_*` child scheme in `c(tmpdir)/acadfig_cache_v320`), optional explicit device font, and sticky session globals `$FIGSET_*`. It governs graphs drawn **after** the call (never alters colors of already-drawn graphs in memory).
2. **Plot**: Run `twoway`, `histogram`, `graph bar/hbar/box/pie`, `coefplot`, `binscatter`, etc.
3. **Post-plot**: `figset, polish [font_options export(...)]` executes five ordered steps on the active graph (or `name()`):
   - Applies optional `xsize()`/`ysize()` and `title()`/`xtitle()`/`ytitle()` overrides;
   - Reads the **target graph's own dimensions** and existing legend position (preserving pre-placed side/inside `ring(0)` 1-col layout unless `legendpos()` is passed, immune to unrelated `c(scheme)` switches), estimates bottom legend columns in Stata `gm` units from each label's longest visible line, scales `key_xsize` on wide (`1.25x`) and slide (`1.12x`) canvases with content-aware 2-column `col_gap`/`row_gap` spacing (airy on short 2-item and short wide 2×2 legends, compact on long 2-column and 3+-column legends), runs `.legend.repositionkeys`, and **then** writes calibrated `specified_textwidth16` onto CJK/wide labels so legends center strictly on the plot region;
   - Enforces `textgap(1.65)` clearance on category axes (`grpaxis`, `supaxis`, `varaxis`) and `twoway ..., xlabel(..., noticks)` axes;
   - Splits single- and multi-line textboxes into mixed font spans when `font(simsun_times|arial_times)`, `cnfont()`, `enfont()`, or sticky `FIGSET_MIXED=1` is active (preserving blank lines and author SMCL emphasis, running *after* legend width locking so `{fontface}` tags never disturb centering);
   - Atomically exports exact-DPI raster/vector deliverables via `export()` with rollback on failure (and optional Windows `bwcheck`).

> **Key usage notes**:
> - **Full subcommand & option spelling**: All subcommand and option names in `figset` must be spelled out in full (e.g., `figset set`, `palette(cblind)`, `polish` — not abbreviated forms like `figset s`, `pal()`, or `pol`). Ambiguous abbreviations and cross-phase option mixing are rejected with `r(198)` / `r(101)` and zero state mutation; existing scripts using `figset, ...` continue to run unmodified.
> - **Bare `figset` vs partial calls**: Calling `figset` with **no arguments** resets all pre-plot options and clears `FIGSET_MIXED`/`FIGSET_MATHIT`; calling partial options such as `figset, palette(cblind)` preserves your active `style`, `spines`, `markstyle`, `fillstyle`, `histstyle`, and sticky fonts (note: switching `palette(mono)` without `barstyle()` selects `barstyle(ladder)`, while any chromatic `palette()` defaults back to `barstyle(categorical)`).
> - **Sticky fonts**: Setting `figset, font(arial_times) mathitalic` (or `font(simsun_times) mathitalic`) once before plotting allows subsequent `figset, polish` calls to apply font formatting and math italics automatically until cleared by bare `figset`, `figset, font(default)`, or `figset, reset`.
> - **Read-only palette query (`figset colors`) & Stata plotting notes**: Reuse canonical colors via `figset colors, palette(classic)` (`r(c1)` opaque base RGB for lines/rims/text, `r(bar1)` / `r(barline1)` airy `%88`/`%86` bar fills & white seams, `r(ci1)` / `r(ci_area)` `%20` borderless CI bands) without mutating `c(scheme)`, globals, device fonts, `e()`, or graphs. For borderless `twoway rarea` bands, always use `pstyle(ci)` or `lwidth(none)` — **never `lcolor(none)`** (Stata silently drops the fill area under `rarea` + `lcolor(none)`). For overlaid `twoway histogram` groups, attach explicit `pstyle(p1)` / `pstyle(p2)` or `figset colors, fillstyle(contrast)` tokens `r(hist#)` / `r(histline#)`.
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

#### Vertical White-Seam Stacked Bar & Dynamic Event Study (`v3.2.0` Idiomatic Recipe)

```stata
* 1) Vertical 100% white-seam stacked bar (pure scheme — zero manual bar RGBs)
figset set, style(default) palette(classic) font(simsun_times) mathitalic
graph bar (asis) s1 s2 s3, over(yr, gap(85)) stack ///
    blabel(bar, position(center) format(%4.1f) size(small)) ///
    ylabel(0(25)100) ytitle("Share (%)") ///
    legend(order(1 "Base" 2 "Adjustment" 3 "Marginal") rows(1))
figset polish, legendcols(3)

* 2) Dynamic event study: clean unshaded rcap whiskers via pstyle(p1); prepend (rarea ..., sort pstyle(ci)) when shaded CI bands are desired
quietly figset colors, palette(classic)
local c1  "`r(c1)'"
local rln "`r(refline)'"
twoway (rarea lo hi t, sort pstyle(ci)) ///
       (rcap lo hi t, pstyle(p1)) ///
       (connected b t, sort pstyle(p1)), ///
    yline(0, lcolor("`rln'") lpattern(solid) lwidth(0.20)) ///
    xline(-1, lcolor("`c1'%60") lpattern(shortdash) lwidth(0.22)) ///
    legend(order(3 "Treatment effect" 1 "95% CI") rows(1))
figset polish, legendcols(2)
* See examples/demo_v310_editorial.do & examples/demo_v320_empirical_polish.do for full scripts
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

> **Multi-Panel & Facet Tips**
> - **Bilingual panels & full recipes**: Swap labels to Chinese and use `font(simsun_times) mathitalic`; see [demo_acadfig.do](examples/demo_acadfig.do), [demo_stage2_quality.do](examples/demo_stage2_quality.do), [demo_v250_features.do](examples/demo_v250_features.do), [demo_v260_visual_globals.do](examples/demo_v260_visual_globals.do), and [demo_v270_fillstyle_contrast.do](examples/demo_v270_fillstyle_contrast.do) for diverging bars, 5×5 heatmaps, boxplots, contrast areas, and calibrated combines.
> - **Facets & wide horizontal labels**: Run `figset polish` directly after `twoway ..., by(...)` to format facet subtitles automatically. On horizontal charts with long left-axis labels (`graph hbar`, horizontal `coefplot`), `acadfig` keeps `title_span no` by default for vertical-chart balance; add `title("...", span)` (and optionally `legend(..., span)`) when canvas-centered headings are preferred.
> - **Session inspection & rollback**: Use `figset query` to inspect active state, `figset restore` to revert pre-`figset` settings, or `figset reset` to restore native Stata defaults.

#### E. Print-Width Readability Calibration for `graph combine` (Measured on Windows Stata 18 PDF)

Raising PNG DPI increases pixel density only—it does not enlarge text at a fixed manuscript print width. Using **160 mm text width and 7.0 pt as an illustrative example only** (not a universal journal standard), the table below reports measured minimum non-empty PDF font sizes (`scaled_pt = raw_min_pt × target_width / pdf_width`):

| Layout & Options | PDF Size | PNG Pixels (Eff. DPI) | Raw Min Font | @ 160 mm |
| :--- | :---: | :---: | :---: | :---: |
| Single wide (`style(wide)`) | `6.80 × 3.30 in` (`172.7 mm`) | `2176 × 1056` (`320`) | `7.70 pt` (tick) | `7.13 pt` |
| Oversized 2-panel (`xsize(9.6) ysize(3.9) iscale(.83)`) | `9.60 × 3.90 in` (`243.8 mm`) | `2880 × 1170` (`300`) | `7.80 pt` (tick) | `5.12 pt` (too small) |
| **Calibrated horizontal** (`cols(2) xsize(7.2) ysize(3.2) iscale(1.05)`) | `7.20 × 3.20 in` (`182.9 mm`) | `2304 × 1024` (`320`) | `8.10 pt` (tick) | **`7.09 pt`** |
| **Calibrated vertical** (`cols(1) xsize(6.3) ysize(5.6) iscale(0.60)`) | `6.30 × 5.60 in` (`160.0 mm`) | `2016 × 1792` (`320`) | `8.11 pt` (tick) | **`8.11 pt`** |

#### F. Object × Output Format Font Support & PDF Embedding Matrix (Windows Stata 18.0, `font(simsun_times) mathitalic`)

Bitmap rendering cannot establish vector PDF font embedding. Measured directly from exported PDF font dictionaries, content streams, SVG styles, and reloaded `.gph` files:

| Graph Text Object | `polish` Rewrite | PNG | PDF Font & Embedding | SVG | Reloaded `.gph` |
| :--- | :---: | :--- | :--- | :--- | :--- |
| Title, subtitle, `by()` facet subtitles, axis titles, colorbar `ztitle`, `text()`, legend, note | **Yes (default)** | SimSun + Times (math italics; compact `2010–2023`) | CJK: `HPDF*+SimSun` (**embedded `/FontFile2`**); ASCII Latin/digits: `Times-Roman/Bold/Italic` (Base-14 Type1, **not embedded**); non-WinAnsi symbols (`τ`, `×`, `−`) fall back to system fonts unless `enfont("Georgia")` is set | Preserves UTF-8 CJK, dashes, Greek, `'SimSun'` / `'Times New Roman'` / `italic`, `#F4F6F9` strips & true `fill-opacity` (not embedded; viewer fonts required) | Preserves SMCL tags intact; editable |
| Category axes (`over()`) & custom non-ASCII ticks | **Opt-in**<br>(`fontscope(labels)`) | OS fallback by default; SimSun + Times with `fontscope(labels)` | Default CJK falls back to `HPDF*+DengXian`; with `fontscope(labels)` unifies into `HPDF*+SimSun` (**embedded**) with zero left-spine shift and exact `hbar` coordinates | `'Helvetica'` by default; explicit CJK/Latin when opted in | Preserved intact inside LiveGPH |
| Numeric axis ticks, `blabel(bar)`, `mlabel()` | No (left intact) | Sans-serif digits | `Helvetica` (Base-14 Type1, **not embedded**) | `'Helvetica'` | Preserved intact |
| Embedded subplots in `graph combine` | Pre-polished before combining | Preserves pre-polished styling | Matches single graph; `polish` and `check` warn read-only if subplots were not pre-polished | Matches single graph | Preserved & editable |

#### G. Legacy vs. Subcommand Equivalence, Portable LiveGPH, Presets, Third-Party Interop & Read-Only Diagnostics (`v3.2.0`)

1. **Subcommand Equivalence & State Inheritance**: Subcommands share the single `figset` core and produce identical schemes, graph objects, exported deliverables, and `r()` results:

| Workflow Step | Legacy Unified Syntax (Fully Preserved) | Subcommand Syntax (Full Spelling) | State Scope & Phase Guard |
| :--- | :--- | :--- | :--- |
| Pre-plot setup | `figset, style(wide) palette(classic) font(simsun_times)` | `figset set, style(wide) palette(classic) font(simsun_times)` | Updates scheme & `$FIGSET_*` (incl. `fontscope()`); rejects post-plot/session options |
| In-memory polish | `figset, polish name(g1) legendcols(2) fontscope(labels)` | `figset polish g1, legendcols(2) fontscope(labels)` | Edits target graph only (incl. mixed fonts); rejects pre-plot/export options |
| Atomic export | `figset, name(g1) export("fig1") formats(png pdf gph) dpi(320) replace` | `figset export g1 using "fig1", formats(png pdf gph) dpi(320) replace` | Inherits `exportformats()`/`exportdpi()` when omitted; supports optional `bundlescheme` |
| Cross-session `.gph` | — | `figset use "fig1.gph", name(g1) replace` | Inspects `.gph` scheme header, regenerates missing `_af6_*` child scheme, opens without `s2color` fallback |
| Session utility | `figset, query` / `restore` / `reset` / `clearcache` | `figset query` / `restore` / `reset` / `clearcache` | Mutually exclusive; rejects extra args or options |
| Read-only inspection | — | `figset colors` / `figset check [g1] [using "fig1"]` | Strictly read-only (zero writes to scheme, globals, device fonts, `e()`, graphs, or files) |

2. **Curated Presets (`preset()`)**: Available in both `figset, preset(...)` and `figset set, preset(...)`. Every call prints the full expanded configuration, never writes persistent device fonts, and lets any explicit option in the same call override the preset:

| Preset | `style` | `palette` / `barstyle` | `markstyle` / `fillstyle` | `font` / `mathitalic` | Default Export |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `journal` | `default` | `classic` / `categorical` | `jewel` / `default` | `arial_times` / on | `"png pdf"` @ `450` |
| `journal_cn` | `wide` | `classic` / `categorical` | `jewel` / `default` | `simsun_times` / on (`fontscope(labels)` default) | `"png pdf gph"` @ `320` |
| `slides` | `slides` | `classic` / `categorical` | `jewel` / `default` | `arial_times` / off | `"png pdf"` @ `300` |
| `print` | `default` | `mono` / `ladder` | `clean` / `default` | `default` / off | `"png pdf"` @ `450` |
| `contrast` | `default` | `classic` / `categorical` | `contrast` / `contrast` | `default` / off | `"png pdf"` @ `450` |

3. **Strictly Read-Only Publication Diagnostics (`figset check`)**:

```stata
figset set, preset(journal_cn)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("Single-Graph Check") legend(order(1 "Domestic" 2 "Foreign")) name(g1, replace)
figset polish g1, legendcols(2) fontscope(labels)
figset export g1 using "out/fig1", replace
figset check g1 using "out/fig1", printwidth(160) minfontsize(7)
```

Diagnostic output is structured into four clear blocks:

1. **In-memory graph & dual grayscale checks**: Reports declared dimensions, legend status, actual multi-series bar grayscale separation across both `bargraph_g` and `hbargraph_g` on BOTH Rec.601 (`< 15`) and CIE `L*` (`< 8`) (warns `bar_grayscale_collision` when either fails), and `combinegraph_g` unpolished-subplot scans.
2. **Exported disk-file readback**: Cross-platform pure Mata reads PNG `IHDR` / `pHYs` / effective DPI, PDF `/MediaBox` & compact-dictionary-safe embedded vs. unembedded `/Font` lists, and GPH `LiveGPH` headers; on Windows, an optional temporary `.NET DeflateStream` script adds body vs. super/subscript min font separation with text attribution, ideograph-level CJK font-split detection (excluding Base-14 symbol fallbacks), and MediaBox edge-clipping detection.
3. **Print-width scaling estimates**: Projects font sizes to user-supplied `printwidth()` mm / `minfontsize()` pt, flagging `[UPSCALING]` whenever `scale_factor > 1.02` (illustrative target, not a universal journal rule).
4. **Honest unchecked reporting**: Explicitly lists `unchecked_items` and returns `r(status) == "unchecked"` (or `"warn"` when warnings exist) whenever files or stream parsers are unavailable — never falsely returning `"ok"`.

4. **Third-Party Community Package Interoperability (Zero Runtime Dependency)**:

| Community Package | Recommended Color & Polish Workflow | Notes |
| :--- | :--- | :--- |
| `coefplot` | Plot directly; inherits active `acadfig` palette automatically | Pair with `figset polish, fontscope(labels)` to unify Chinese coefficient labels in `SimSun` |
| `binscatter2` | Query `figset colors, palette(classic)`, pass `colors("`r(c1)'" "`r(c2)'" "`r(c3)'")`, then run `figset polish, fixmarkers` | Overrides hardcoded defaults (exact RGB match) and restores 3D markers; add `legend(order(...))` to drop `grp=` prefixes |
| `binsreg` | Query `figset colors, palette(cblind)`, pass `bycolors(`""`r(c1)'""' `""`r(c2)'""' `""`r(c3)'""')`, then run `figset polish, fixmarkers` | Matches `binsreg` compound-quote parser with exact RGB parity and restores 3D markers |
| `binscatter` (7.02) | Run `binscatter y x, by(grp) savedata("tmp") replace`, import `tmp.csv`, and plot `x_by1/y_by1...` via native `twoway` | Older `binscatter` rejects RGB triples in `colors()`; native `twoway` preserves palette and `jewel` markers |
| `grc1leg2` | Polish each subplot first, combine with `grc1leg2 ..., legendfrom(...)`, then run `figset polish, panelstrip` on the combined figure | Automatically centers the shared bottom legend with target-canvas key scaling and cool-gray subplot headers |

> **Measured EPS Boundaries (Windows Stata 18.0; [tests/test_svg_eps_edges.do](tests/test_svg_eps_edges.do))**: Stata 18 EPS preserves exact `%%HiResBoundingBox` physical inches and PostScript Base-14 `Times` / `Helvetica` on pure-ASCII English charts without translucent overlaps, but its 8-bit PostScript engine **strips `%` opacity to 100% opaque RGB** (causing overlaid `twoway area` / `ci_area` layers to occlude series underneath) and **substitutes `?` for CJK and non-WinAnsi glyphs**. Prefer **PDF** (or **SVG**) for bilingual CJK charts or translucent `jewel` / `contrast` / CI-band graphics; reserve EPS for pure-ASCII opaque plots or `markstyle(clean)`.

> **Verified vs. Untested Environments**: Full automated regression and PNG / PDF / SVG / EPS / LiveGPH verification (runnable via [tests/run_all_tests.do](tests/run_all_tests.do)) have been completed on **Windows Stata 18.0** only. **Stata 16.0 / 17.0 and macOS / Linux** have not yet been tested directly on target platforms.

---

### 3. Complete Options Reference

| Option | Default & Allowed Values | Phase & Description |
| :--- | :--- | :--- |
| `preset(name)` | `journal` \| `journal_cn`<br>`slides` \| `print` \| `contrast` | **Pre-plot**: Expands curated defaults and prints the full expanded config (never alters persistent device fonts); `contrast` enables both `markstyle(contrast)` and `fillstyle(contrast)` in one line; explicit options always override. |
| `style(name)` | Default: `default`<br>`compact` \| `wide` \| `square` \| `slides` | **Pre-plot**: Presets canvas size and font scale (`default` `5.55×3.60`, `compact` `4.45×3.35` for subplots, `wide` `6.80×3.30` with automatic legend key widening, `square` `4.20×4.20`, `slides` `7.20×4.50` bold). |
| `palette(name)` | Default: `classic`<br>`cblind` \| `forest` (`oxford`) \| `arctic`<br>`sienna` \| `scarlet` \| `burgundy` \| `mono` | **Pre-plot**: Switches among 8 audited palettes with translucent fills, darker borders, white pie dividers, and orthogonal line/marker differentiation. |
| `barstyle(mode)` | Color default: `categorical`<br>`mono` default: `ladder`<br>Optional: `diverging` \| `diverging_rev` | **Pre-plot**: Unified across `bar`/`hbar`/`rbar`/`twoway bar` with pure-white `0.18` breath-seam dividers: `categorical` uses dual-audited 3-bar triads; `ladder` uses ordered shade steps (wide-gamut 9-step `mono` with slate edge protection on pale bars `> 190`); `diverging` / `diverging_rev` provides a 3-class semantic triad (`Rec.601 = 35.42`, `ΔL* = 11.6`, CVD `36.6 / 34.1 / 39.5`). |
| `spines(type)` | Default: `open` \| Optional: `box` | **Pre-plot**: `open` removes top/right axes with retreating `#4B5563` `0.18` axes and `#E4E8EE` `0.18` print-safe horizontal grid; `box` draws a 4-sided `#4B5563` `0.18` frame (`#374151` `0.22` in `slides`) with major grids off. |
| `markstyle(type)` | Default: `jewel`<br>Optional: `clean` \| `contrast` | **Pre-plot**: `jewel` pairs `%76` translucent fills with `%94` fine `0.20` rims (`slides` `0.24`); `clean` fills interiors with crisp white (`%96`) and `0.36` rims (`slides` `0.40`); `contrast` enlarges markers with hue-faithful dark-vs-light contrast across all 8 palettes (`ΔL* = 36.2–51.3`). |
| `fillstyle(type)` | Default: `default` \| Optional: `contrast` | **Pre-plot**: `default` preserves airy fills (`%72` box / `%20` area) & 5-char `_af6_*` codes; `contrast` applies hue-faithful dark-vs-light fills across all 8 palettes to grouped `graph box` (`ΔL* = 36.1–51.7`), strictly solid-outline overlaid `twoway area` (`ΔL* = 20.6–28.9`), and gentle overlaid histogram tokens `r(hist1..12)` / `r(histline1..12)` (`ΔL* = 22.7–29.7`) via `figset colors`. |
| `histstyle(type)` | Default: `default` \| Optional: `crisp` | **Pre-plot**: Sets histogram/bar stroke width (`0.14`/`0.18` airy default, `0.18`/`0.20` in `slides`, vs `0.10`/`0.14` hairline edges in `crisp` for dense 50–200+ bin bunching charts). |
| `font(name)` | Default: `default` (Stata native)<br>`simsun_times` (`mixed`/`cn_en`) \| `arial_times` (`sans_serif`)<br>`dengxian` \| `yahei` \| `simsun` \| OS font | **Typography**: Keeps native device fonts at `default`; `simsun_times` / `arial_times` enable bilingual script splitting; `dengxian`/`yahei`/`simsun` bind device-level Stata fonts. |
| `cnfont()`<br>`enfont()` | Default: `SimSun` / `Times New Roman`<br>Any installed font family name | **Typography**: Overrides the CJK or Latin/numeric/Greek font family and automatically activates mixed-script splitting (`FIGSET_MIXED=1`). |
| `mathitalic`<br>`nomathitalic` | Off by default (sticky toggle) | **Typography**: `mathitalic` italicizes isolated single Latin & Greek variables (`t`, `x`, `τ`) while keeping panel tags `(a)–(h)` / `(A)–(H)` and uppercase acronyms (`ATE`, `DID`) upright, compact en-dashes `–` in Latin runs, and `——` in CJK runs; `nomathitalic` clears it. |
| `fontscope(mode)` | Default: `titles`<br>Optional: `labels` | **Typography (pre- or post-plot)**: `titles` covers titles, facet subtitles, axis titles, colorbar `ztitle`, `text()`, legend, and notes; opt-in `labels` additionally converts non-ASCII categorical/custom axis ticks while keeping numeric ticks and exact `hbar` coordinates intact with atomic rollback. |
| `polish` | Post-plot master pass | **Post-plot**: Reclaims excess CJK vertical-axis left whitespace, runs smart bottom legend layout & CJK centering, wide key boost, `noticks`/category gap protection, tall multi-row `combine` outer `title`/`note` hierarchy calibration (`min(x,y) > 4.2 in`, idempotent & respects custom `size()`), active mixed-font splitting, and optional export. |
| `barbase` | Post-plot toggle (standalone or with `polish`) | **Post-plot**: Zeroes `plotregion1` bottom margin so `twoway bar`/`rbar`/histograms sit flush on the X-axis (preserving top/left/right margins); on `combinegraph_g`, selectively adjusts bar/histogram subplots only. |
| `panelstrip`<br>`fixmarkers` | Post-plot toggles (standalone or with `polish`) | **Post-plot**: `panelstrip` (off by default) applies cool-gray full-width header strips to single or embedded `graph combine`/`grc1leg2` subplot titles (leaving outer combined titles white); `fixmarkers` restores 3D `jewel`/`contrast`/`clean` markers on flattened scatter layers (`binscatter2`/`binsreg`) while skipping non-marker and `msymbol(none)` layers. |
| `autolegend`<br>`noautolegend` | On automatically under `polish` | **Post-plot**: `noautolegend` preserves manual `legend(cols(...))` during mixed-font polishing/export; `autolegend` alone updates legend columns/centering without touching fonts. |
| `legendcols(#)`<br>`legendpos(pos)` | Column integer / clock pos (`bottom`, `top`, `right`, `left`, or `1–12`) | **Post-plot**: Locks column count or legend position explicitly while preserving CJK legend width compaction and centering. |
| `title()`<br>`xtitle()` \| `ytitle()` | Keeps existing text<br>Single- or multi-line string | **Post-plot**: Overrides title or axis titles directly in memory without re-running the plot command (rolls back and halts export on write failure). |
| `xsize(#)` \| `ysize(#)`<br>`name(gname)` | Inherits active figure dimensions<br>Inches / graph name in memory | **Post-plot**: Overrides figure size before export or targets a named graph stored in memory (orphan `name()` raises `r(198)`). |
| `exportformats()`<br>`exportdpi(#)` | Default: `"png pdf"` @ `450` DPI<br>Formats: `png` \| `pdf` \| `svg` \| `eps` \| `gph` | **Pre-plot/Session**: Sets explicit defaults inherited by subsequent `export()` calls; per-call `formats()`/`dpi()` override without write-back; cleared by bare `figset`, `reset`, or `restore`. |
| `export(stem)`<br>`formats()` \| `dpi(#)`<br>`bundlescheme` | Inherits session defaults (`"png pdf"` @ `450`)<br>Formats: `png` \| `pdf` \| `svg` \| `eps` \| `gph` | **Export**: Strips extensions (incl. `.gph`), deduplicates formats, and writes atomically via same-directory temp files with rollback (`gph` via `graph save`, raster/vector via `graph export`); optional `bundlescheme` copies the active dynamic `.scheme` beside `.gph`. PNG width is `round(declared_xsize * dpi)` (pre-checked against `8..16,000` px), giving effective DPI at declared width while Stata keeps PNG `pHYs` metadata at ~96 DPI; vector PDF preserves declared physical inches. |
| `figset use` | `"file.gph"`<br>`name()` \| `replace` \| `nodraw` | **Cross-session loader**: Reads `.gph` scheme header, regenerates any missing `_af6_*` child scheme into cache, and opens via `graph use` without `s2color` fallback (accepts both `name(g1) replace` and `name(g1, replace)`). |
| `figset colors` | Optional `palette()` / `barstyle()`<br>`markstyle()` / `fillstyle()` | **Read-only query**: Returns canonical 1–12 base RGBs `r(c#)`, bar fills `r(bar#)`, box fills `r(box#)`/`r(boxline#)`, area fills `r(area#)`/`r(arealine#)`, overlaid histogram fills `r(hist#)`/`r(histline#)`, CI fills `r(ci#)`/`r(ci_area)`, marker specs `r(mfill#)`/`r(mrim#)`, semantic neutrals (`r(shade)`/`r(refline)`/`r(baseline)`/`r(ink)`/`r(muted_text)`), and ready macros (`r(hist_baropt)`/`r(ci_capopt)`/`r(ci2_capopt)`) without mutating state or graphs. |
| `figset check` | `[grname] [using "stem"]`<br>`printwidth(160)` \| `minfontsize(7)` | **Read-only diagnostics**: Reports declared properties, `bargraph_g`/`hbargraph_g` grayscale separation, `twoway bar`/`rbar` baseline status (`r(bar_base_gap)`), unpolished `graph combine` subplots, PNG/PDF/GPH readback (plus Windows optional `.NET` body vs. script min font size, attribution, CJK ideograph split, and MediaBox clipping), scenario scaling with upscaling notice, and explicit `unchecked_items`. |
| `replace` / `noreplace`<br>`strict` | Overwrite & strict-failure toggles | **Export/Validation**: `replace` explicitly permits overwriting; `noreplace` aborts with `r(602)` if any target exists (omitting both keeps backward compatibility with a transitional notice). `strict` upgrades automatic `polish`/`bwcheck` failures to non-zero errors blocking export. |
| `bwcheck` | Off by default (toggle, requires `png`) | **Export**: On Windows alongside PNG export, renders grayscale proof `<stem>_bw.png` (`0.299R + 0.587G + 0.114B`) via an isolated per-call temp script; reports skipped when PNG is absent or on non-Windows, and never mistakes stale files for success. |
| `query` / `reset`<br>`restore` / `clearcache` | No arguments (mutually exclusive) | **Session**: `query` inspects state read-only; `reset` restores Stata's built-in scheme and globals without altering untouched device fonts; `restore` reverts saved pre-`figset` scheme, cache `adopath`, and modified device fonts; `clearcache` removes verified files from the versioned cache directory. |

> Pure Stata scheme syntax (`set scheme acadfig` or `twoway ..., scheme(acadfig)`) works directly without calling `figset`.

---

## 5. Repository Structure

```text
acadfig-stata/
├── stata.toc                        # Stata net install table of contents
├── acadfig.pkg                      # Stata net install package manifest (v3.2.0)
├── install_local.do                 # Offline installer for unzipped collaboration bundles
├── README.md                        # Chinese guide (中文使用与设计指南)
├── README_EN.md                     # English guide (this document)
├── CHANGELOG.md                     # Release history (v2.0.0–v3.2.0)
├── LICENSE                          # MIT License (Copyright (c) 2026 probmetrics)
├── .gitignore
├── a/
│   └── acadfig.sthlp                # help acadfig interactive quick switcher
├── f/
│   ├── figset.ado                   # Main figset command (v3.2.0)
│   └── figset.sthlp                 # Full help figset reference manual
├── s/
│   └── scheme-acadfig.scheme        # Base publication scheme file (v3.2.0)
├── examples/
│   ├── demo_acadfig.do              # Quick starter, graph combine & read-only check workflow
│   ├── demo_stage2_quality.do       # Diverging bars, tiny-segment labeling & print-width combine recipes
│   ├── demo_v250_features.do        # 2D contour/5x5 heatmap, boxplots, crisp labels & figset use showcase
│   ├── demo_v260_visual_globals.do  # High-contrast markers, panelstrip headers & fixmarkers restoration
│   ├── demo_v270_fillstyle_contrast.do # Contrast boxplots, solid-outline density areas & gentle histograms
│   ├── demo_v310_editorial.do       # Vertical white-seam stacked bar & dual-panel dynamic event study showcase
│   ├── demo_v320_empirical_polish.do # Unshaded rcap intervals, calibrated 2x2 combine, barbase bunching & journal_cn stack
│   └── render_showcase_boards.do    # Pure-Mata deterministic generator for all 24 showcase boards
├── tests/                           # Zero-dependency isolated regression suites (master run_all_tests.do + palettes, text, SVG/EPS, quality, perf, interop)
└── figures/                         # Native contrast preview, visual upgrades & all 8 themes (3-part showcase boards)
```

---

## 6. Acknowledgments

This project builds on and owes generous credit to:

1. **Asjad Naqvi & [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack)**: Direct inspiration for the white open-spine aesthetic, GitHub `net install` packaging, accessible `cblind1` design philosophy, and the 12-graph benchmark suite & test dataset.
2. **Stata Community Visualization Pioneers**: **Trenton Mize** ([`cleanplots`](https://www.trentonmize.com/software/cleanplots)), **Daniel Bischof** (`blindschemes` / `plotplain`), and **Ben Jann** (`grstyle`, `palettes`, `colrspace`) for advancing publication-grade graphics ergonomics in Stata (`scheme-acadfig.scheme` extends Stata's built-in `s2color` via `#include s2color` with Stata 16.0+ zero-dependency support).
3. **Color Science & Accessibility Frameworks**: **Masataka Okabe & Kei Ito** (*Color Universal Design*), **Paul Tol** (*Colour Schemes*), **W3C WCAG** non-text contrast criteria, **CIE $L^*a^*b^*$** perceptual uniformity metrics, and **Machado, Oliveira & Fernandes (2009)** CVD simulation matrices.
4. **Data Visualization Craft**: **Edward Tufte**'s data-ink principles and scientific palette curation notes (including Burgundy × Slate Rock × Warm Sand harmonies inspiring `burgundy`).

---

## 7. AcadPub Suite

`acadfig-stata` is part of the **`AcadPub Suite`** academic publishing toolkit (following the unified `acad<artifact>[-<engine>]` naming convention, with `AcadPub` as the suite umbrella):

| Module | Scope & Workflow Stage | Engine / Platform |
| :--- | :--- | :--- |
| **`acadpaper`** | Academic manuscript & working-paper templates | LaTeX / LyX |
| **`acadtalk-beamer`** | Academic seminar & conference presentation decks | Beamer |
| **`acadfig-stata`** *(this repo)* | Publication-grade Stata graphics scheme (`acadfig`) & `figset` toolkit | Stata 16.0+ (zero dependencies) |

---

## 8. Citation & License

- **License**: [MIT License](LICENSE)
- **Maintainer**: `probmetrics` ([https://github.com/probmetrics/acadfig-stata](https://github.com/probmetrics/acadfig-stata))
- If you use `acadfig` / `figset` in published research or replication packages, please cite `acadfig / figset (https://github.com/probmetrics/acadfig-stata)`.
