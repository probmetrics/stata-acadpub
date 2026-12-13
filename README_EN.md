# econpub · Publication-Grade Stata Graphics Scheme & `figset` Toolkit

**中文说明 / Language**: **[中文文档 (README.md)](README.md)** | **English Documentation (`README_EN.md`)**

[![Stata](https://img.shields.io/badge/Stata-%3E%3D%2016.0%20(18%20rec.)-163E6C.svg)](#2-installation)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-3E7CB1.svg)](#1-key-features)
[![License: MIT](https://img.shields.io/badge/License-MIT-A83E2B.svg)](LICENSE)

`econpub` provides a clean, pure-white, open-spine publication Stata graphics scheme ([scheme-econpub.scheme](s/scheme-econpub.scheme)) paired with the interactive [figset.ado](f/figset.ado) configuration, legend-formatting, typography, and exact-DPI export utility. It has **zero external package dependencies** and runs out of the box in empirical papers, replication packages, and academic presentations.

---

## 1. Key Features

1. **Journal-Ready Warm/Cool Baseline (`classic` default)**: Anchored on deep navy (`#163E6C`) × warm terracotta (`#A83E2B`) × steel blue (`#3676AC`) × cool slate, cleanly separating primary estimates, comparison baselines, and reference series across up to 12–15 distinct groups.
2. **3D Translucent Fills & White-Separated Pies**: All 8 curated themes synthesize translucent inner fills with crisp darker borders (`markfill`/`markline`, `bar`/`barline`, `box`/`pboxline`) to keep overlapping scatter clouds and boxplot medians legible; pie charts use pure-white centered dividers (`alignstroke center`, `pieline white`); bar charts support both `categorical` (default for all chromatic palettes) and `ladder` (default 12-step continuous grayscale progression for `mono`, opt-in 1–4 ramp for chromatic themes).
3. **4-Way Print & Grayscale Orthogonal Encoding**: Every series combines distinct **hue + CIE $L^*$ luminance spacing + line pattern + filled/hollow geometric markers**, paired with Windows `bwcheck` grayscale proof export.
4. **Plot-Centered Borderless Bottom Legends**: Legends align cleanly to the plot region (`legend_span no`) with smart row/column sizing via `figset, polish` (1 row for 2–3 concise items, 2×2 for 4 items, 3–5 columns for larger sets).
5. **Non-Destructive Dual-Script Typography**: Preserves Stata's native font by default; for bilingual/CJK manuscripts, `font(simsun_times) mathitalic` splits mixed text runs into **SimSun + Times New Roman** with automatic italics on isolated math/Greek variables while keeping panel tags like `(a)`–`(f)` and uppercase acronyms (`ATE`, `DID`) upright.
6. **12-Graph Benchmark Validated**: Stress-tested across all 12 complex chart types inspired by [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack) (`scatter`, `line`, `pie`, `box`, `histogram`, `bar`, stacked `hbar`, `lpolyci`, `rcapsym`, density `area`, labeled `scatter`, and `2×2` `by()` facets).

---

## 2. Installation

### Option 1: Direct Install from GitHub (Recommended)

Run in Stata:

```stata
net install econpub, from("https://raw.githubusercontent.com/probmetrics/stata-econpub/main") replace
```

Re-run the same command with `replace` anytime to upgrade to the latest release.

---

### Option 2: Offline Install (Collaborators & Restricted Networks)

Download `stata-econpub-v2.0.0.zip` from [Releases](https://github.com/probmetrics/stata-econpub/releases) (or clone the repository), unzip, and run either:

```stata
* Method A: run the bundled offline installer
cd "path/to/stata-econpub"
do install_local.do

* Method B: install directly from local directory
net install econpub, from("path/to/stata-econpub") replace
```

---

### Option 3: Embed Inside a Replication Package (Zero Global `PLUS` Edits)

Copy `e/`, `f/`, and `s/` into a subfolder of your replication package (e.g. `code/stata-econpub/`) and add one line at the top of your master `.do` file:

```stata
adopath ++ "code/stata-econpub"
figset
```

Verify installation anytime with:

```stata
help figset
help econpub
figset, query
```

---

## 3. Benchmarks & Visual Gallery (All 8 Curated Themes)

### 1. Native Stata (`stcolor`) vs. `econpub` (`classic`) & 12-Graph Benchmark

| Stata Native (`stcolor`) vs. `econpub` (`classic`) | All 12 Benchmark Graph Types (`scheme=econpub`) |
| :---: | :---: |
| ![Stata native vs econpub](figures/preview_before_after.png) | ![12-graph benchmark suite](figures/preview_asjad12.png) |

### 2. Colorblind-Safe Evolution (`cblind1` vs. `econpub cblind`) & Mixed-Script Export

| Original `cblind1` (`stata-schemepack`) vs. `econpub cblind` | Bilingual Typography + `mathitalic` @ 450 DPI |
| :---: | :---: |
| ![cblind1 vs econpub cblind](figures/preview_cblind_upgrade.png) | ![Mixed typography export](figures/preview_mixed_polish.png) |

### 3. All 8 Curated Themes across the 12-Graph Benchmark

Each theme is independently rendered at `3200 × 2100 px` across all 12 benchmark chart types (with a crisp `2×2` `by()` faceted scatter in Panel 12), presented sequentially below:

#### 01/8 `classic` — Deep Navy × Warm Terracotta × Steel Sky × Matte Slate (Default)

![01/8 classic](figures/preview_theme_01_classic.png)

#### 02/8 `cblind` — Extended Okabe-Ito: Cobalt Blue × Tangerine × Sea-Teal × Charcoal

![02/8 cblind](figures/preview_theme_02_cblind.png)

#### 03/8 `forest` — Deep Forest Pine × Antique Copper Gold × Midnight Indigo × Cool Slate

![03/8 forest](figures/preview_theme_03_forest.png)

#### 04/8 `arctic` — Polar Glacier Cyan × Crimson Focal × Deep Midnight × Granite Slate

![04/8 arctic](figures/preview_theme_04_arctic.png)

#### 05/8 `sienna` — Burnt Copper-Sienna × Deep Petrol-Teal × Marigold Amber × Limestone

![05/8 sienna](figures/preview_theme_05_sienna.png)

#### 06/8 `scarlet` — Vivid Lacquer Scarlet × Charcoal-Navy Ink × Cool Steel × Pewter

![06/8 scarlet](figures/preview_theme_06_scarlet.png)

#### 07/8 `burgundy` — Burgundy Wine × Bright Fog Slate × Warm Caramel Sand × Cool Steel-Teal

![07/8 burgundy](figures/preview_theme_07_burgundy.png)

#### 08/8 `mono` — 12-Step Obsidian-to-Silver Grayscale (Smooth Linear Ramp)

![08/8 mono](figures/preview_theme_08_mono.png)

<details>
<summary>Expand additional cross-chart comparisons (Grouped Theme Cards: Stacked Hbar & Density Area, Box & Line, Pie Overview, and 2×2 By-Facets)</summary>

#### A. Stacked Hbar & Density Area across 8 Themes (Isolated Theme Cards, Grouped 4+4)

![Group 1 Hbar and Area](figures/preview_palettes_g1.png)

![Group 2 Hbar and Area](figures/preview_palettes_g2.png)

#### B. Cross-Graph Differentiation: Box & Line (Isolated Theme Cards, Grouped 4+4)

![Group 1 Box and Line](figures/preview_multitype_g1.png)

![Group 2 Box and Line](figures/preview_multitype_g2.png)

#### C. White-Divided Pie Charts across All 8 Themes

![8 themes pie overview](figures/preview_pie_all8.png)

#### D. 4-Group `by()` Faceted Scatter (`2×2` Layout)

![2x2 by() faceted scatter](figures/preview_by_4.png)

</details>

| Theme | Style Role | Core Color Signature | Min CR<br>(White) | `min ΔL*`<br>Step | CVD `min ΔE`<br>(D / P / T) |
| :--- | :--- | :--- | :---: | :---: | :---: |
| **`classic`**<br>(default) | Academic Baseline | **Deep Navy × Warm Terracotta**<br>Steel Sky × Matte Slate | `3.51` | `6.8` | `22.1/22.9/23.0` |
| **`cblind`** | Multi-Hue CVD-Safe | **Cobalt Blue × Tangerine × Sea-Teal**<br>Charcoal × Plum (Okabe-Ito) | `3.84` | `9.2` | `24.4/30.5/15.2` |
| **`forest`** | Botanical Heritage | **Deep Forest Pine × Copper Gold**<br>Midnight Indigo × Cool Slate | `3.62` | `8.6` | `30.0/31.7/15.6` |
| **`arctic`** | Crisp Cold Contrast | **Polar Glacier Cyan × Crimson Focal**<br>Deep Midnight × Granite Slate | `4.20` | `7.9` | `22.9/20.8/12.6` |
| **`sienna`** | Warm Earthy Finance | **Burnt Copper-Sienna × Petrol-Teal**<br>Marigold Amber × Limestone | `3.15` | `8.1` | `25.5/21.5/27.8` |
| **`scarlet`** | Minimalist Editorial | **Vivid Scarlet × Charcoal-Navy Ink**<br>Cool Steel × Pewter | `3.31` | `8.2` | `27.9/23.5/26.3` |
| **`burgundy`** | Luminous Vintage Rose | **Burgundy Wine × Bright Fog Slate**<br>Warm Sand × Cool Steel-Teal | `3.72` | `7.9` | `18.0/13.8/23.8` |
| **`mono`** | Monochrome Proof | Interleaved Obsidian-to-Silver grayscale<br>(high contrast on curves & CI bands) | `3.80` | `11.1` | `11.2/11.1/11.1` |

---

## 4. Quick Start & Command Reference

### 1. Minimal Example (see [examples/demo_econpub.do](examples/demo_econpub.do))

```stata
* Step 1: Activate defaults (bare figset = classic palette + native Stata fonts)
figset
* Or customize dimensions, theme, bar mode, and spines:
* figset, style(wide) palette(burgundy) barstyle(categorical) spines(box)

* Step 2: Plot using standard Stata graph commands
sysuse auto, clear
twoway ///
    (scatter price weight if foreign==0) ///
    (scatter price weight if foreign==1) ///
    (lfit price weight if foreign==0) ///
    (lfit price weight if foreign==1), ///
    title("(a) Price vs. Curb Weight (N=74)") ///
    xtitle("Weight (lbs)") ytitle("Price (USD)") ///
    legend(order(1 "Domestic" 2 "Foreign" 3 "Domestic fit" 4 "Foreign fit"))

* Step 3: Post-plot polish & multi-format exact-DPI export
figset, polish export("output/fig1_auto") formats("png pdf") dpi(450) bwcheck
```

### 2. Full Options Reference

| Option | Default & Allowed Values | Phase & Description |
| :--- | :--- | :--- |
| `style(name)` | Default: `default`<br>`compact` \| `wide` \| `square` \| `slides` | **Pre-plot**: Presets figure dimensions (`5.55×3.60`, `4.20×3.00`, `6.80×3.30`, `4.20×4.20`, `7.20×4.50` in); `slides` enables bold projection styling. |
| `palette(name)` | Default: `classic`<br>`cblind` \| `forest` \| `arctic`<br>`sienna` \| `scarlet`<br>`burgundy` \| `mono` | **Pre-plot**: Switches among 8 audited palettes with translucent fills, crisp dark outlines, white pie dividers, and 4-way print separation. |
| `barstyle(mode)` | Color default: `categorical`<br>`mono` default: `ladder`<br>(optional `ladder` for color) | **Pre-plot**: `categorical` keeps series colors unified across chart types; `ladder` renders light-to-dark monochromatic bars (`mono` 12-step / color 1–4). |
| `spines(type)` | Default: `open` \| Optional: `box` | **Pre-plot**: `open` removes top/right axes and draws faint `#EAECEF` horizontal gridlines; `box` draws a 4-sided thin frame without gridlines. |
| `font(name)` | Default: `default` (Stata native)<br>`simsun_times` \| `dengxian` \| `yahei` \| `simsun` | **Typography**: Keeps native device fonts by default; `simsun_times` enables mixed SimSun + Times New Roman runs (applied during `polish` or `export`). |
| `cnfont()`<br>`enfont()` | Default: `SimSun` / `Times New Roman`<br>Any installed font family name | **Typography**: Overrides the CJK or Latin/numeric font family; passing either option automatically activates mixed-script splitting. |
| `mathitalic` | Off by default (toggle) | **Typography**: Italicizes isolated single Latin & Greek variables (`t`, `x`, `τ`) while keeping panel tags `(a)–(f)` and uppercase acronyms (`ATE`) upright. |
| `polish` | Post-plot (`autolegend` \| `noautolegend`<br>`legendcols(#)` \| `legendpos()`) | **Post-plot**: Computes plot-centered bottom legend columns by item count and label width (1 row for 2–3, `2×2` for 4, 3–5 cols for 5–12) plus script split. |
| `title()`<br>`xtitle()` \| `ytitle()` | Keeps existing graph text<br>Any replacement string | **Post-plot**: Overrides the main title or axis titles in memory without re-running the underlying estimation/graph command. |
| `xsize(#)` \| `ysize(#)`<br>`name(gname)` | Inherits `style` & active graph<br>Inches / graph name in memory | **Post-plot**: Temporarily resizes figure dimensions before export or targets a specific named graph stored in Stata memory. |
| `export(stem)`<br>`formats()` / `dpi(#)` | Default: `"png pdf"` @ `450` DPI<br>Formats: `png` \| `pdf` \| `svg` \| `eps` | **Export**: Writes matching vector/raster files; PNG pixel width is computed exactly from figure width × DPI (e.g., `5.55 in × 450 = 2498 px`). |
| `bwcheck` | Off by default (toggle, requires `png`) | **Export**: On Windows alongside PNG export, renders a perceptual grayscale verification image `<stem>_bw.png` to check print legibility. |
| `query` / `reset` | No extra arguments (session tools) | **Session**: `query` inspects current `figset` configuration; `reset` restores Stata's native `stcolor` scheme and default font settings. |

> You may also use pure Stata scheme syntax without invoking `figset`: `set scheme econpub` or `twoway ..., scheme(econpub)`.

---

## 5. Repository Structure

```text
stata-econpub/
├── stata.toc                    # Stata net install table of contents
├── econpub.pkg                  # Stata net install package manifest (v2.0.0)
├── install_local.do             # Offline installer for unzipped collaboration bundles
├── README.md                    # Chinese guide (中文使用与设计指南)
├── README_EN.md                 # English guide (this document)
├── LICENSE                      # MIT License (Copyright (c) 2026 probmetrics)
├── .gitignore
├── e/
│   └── econpub.sthlp            # help econpub interactive quick switcher
├── f/
│   ├── figset.ado               # Main figset command (v2.0.0)
│   └── figset.sthlp             # Full help figset reference manual
├── s/
│   └── scheme-econpub.scheme    # Base publication scheme file
├── examples/
│   └── demo_econpub.do          # Self-contained showcase script (no external data needed)
└── figures/                     # Benchmark comparisons & 8-theme visual gallery
```

---

## 6. Acknowledgments

This project builds on and owes generous credit to:

1. **Asjad Naqvi & [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack)**: Direct inspiration for the white open-spine aesthetic, GitHub `net install` packaging, accessible `cblind1` design philosophy, and the **12-graph benchmark evaluation suite & test dataset** used throughout our gallery.
2. **Stata Community Visualization Pioneers**: **Trenton Mize** ([`cleanplots`](https://www.trentonmize.com/software/cleanplots)), **Daniel Bischof** (`blindschemes` / `plotplain`), and **Ben Jann** (`grstyle`, `palettes`, `colrspace`) for advancing publication-grade graphics ergonomics in Stata (`scheme-econpub.scheme` extends Stata's built-in `stcolor` via `#include stcolor`).
3. **Color Science & Accessibility Frameworks**: **Masataka Okabe & Kei Ito** (*Color Universal Design*), **Paul Tol** (*Colour Schemes*), **W3C WCAG** non-text contrast criteria, **CIE $L^*a^*b^*$** perceptual uniformity metrics, and **Machado, Oliveira & Fernandes (2009)** CVD simulation matrices.
4. **Data Visualization Craft**: **Edward Tufte**'s data-ink principles and scientific palette curation notes (including Burgundy × Slate Rock × Warm Sand harmonies inspiring `burgundy`).

---

## 7. Citation & License

- **License**: [MIT License](LICENSE)
- **Maintainer**: `probmetrics` ([https://github.com/probmetrics/stata-econpub](https://github.com/probmetrics/stata-econpub))
- If you use `econpub` / `figset` in published research or replication packages, you may cite `econpub / figset (https://github.com/probmetrics/stata-econpub)`.
