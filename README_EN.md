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
6. **12-Graph Benchmark Validated**: Stress-tested across all 12 complex chart types inspired by [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack) (`scatter`, `line`, `pie`, `box`, `histogram`, `bar`, stacked `hbar`, `lpolyci`, `rcapsym`, density `area`, labeled `scatter`, and 12-panel `by()` facets).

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

### 3. Complete 8 Themes × 12 Benchmark Graphs Matrix

![8 Themes across 12 Benchmark Graphs](figures/preview_all8_grid.png)

<details>
<summary>Expand additional cross-chart comparisons (Stacked Hbar, Density Area, Box & Line, Pie Overview, 4x3 By-Facets)</summary>

| 8-Theme Stacked Hbar & Density Area (`Hbar + Area`) | Cross-Graph Differentiation (`Box + Line`) |
| :---: | :---: |
| ![8 themes Hbar and Area](figures/preview_palettes_8.png) | ![Box and Line across 8 themes](figures/preview_multitype.png) |

| 8-Theme White-Divided Pies (`Pie`) | 12-Group `by()` Faceted Scatter (`4×3` Layout) |
| :---: | :---: |
| ![8 themes pie overview](figures/preview_pie_all8.png) | ![12-group by scatter](figures/preview_by_12.png) |

</details>

| Theme | Style Role | Core Color Signature | Min Contrast vs. White (`minCR`) | Core 4 Grayscale Step ($\Delta L^*_{\min}$) | Min CVD Distance (`D / P / T`) |
| :--- | :--- | :--- | :---: | :---: | :---: |
| **`classic`** (default) | Academic Baseline | **Deep Navy × Warm Terracotta × Steel Sky × Matte Slate** | `3.51` | `6.8` | `22.1 / 22.7 / 23.2` |
| **`cblind`** | Multi-Hue Colorblind-Safe | Extended Okabe-Ito: **Cobalt Blue × Tangerine × Sea-Teal × Charcoal** | `3.76` | `9.2` | `24.5 / 30.7 / 15.6` |
| **`forest`** | Botanical Heritage | **Deep Forest Pine × Antique Copper Gold × Midnight Indigo × Cool Slate** | `3.62` | `8.6` | `30.0 / 32.1 / 15.2` |
| **`arctic`** | Crisp Cold Contrast | **Polar Glacier Cyan × Crimson Focal × Deep Midnight × Granite Slate** | `3.83` | `7.9` | `22.9 / 20.5 / 12.7` |
| **`sienna`** | Warm Earthy Finance | **Burnt Copper-Sienna × Deep Petrol-Teal × Marigold Amber × Limestone** | `3.15` | `8.1` | `25.3 / 21.4 / 28.2` |
| **`scarlet`** | Minimalist Editorial | **Vivid Lacquer Scarlet × Charcoal-Navy Ink × Cool Steel × Pewter** | `3.80` | `6.0` | `23.1 / 19.7 / 22.0` |
| **`burgundy`** | Luminous Vintage Rose | **Burgundy Wine × Bright Fog Slate × Warm Cream-Sand × Mauve Rose** | `3.29` | `11.3` | `17.9 / 13.5 / 28.4` |
| **`mono`** | Monochrome Print Proof | 12-step evenly spaced Obsidian-to-Silver grayscale (smooth ladder) | `3.31` | `10.3` | `10.4 / 10.3 / 10.2` |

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

| Category | Option | Description |
| :--- | :--- | :--- |
| **Canvas & Theme** | `style(string)` | `default` (5.55×3.60 in) \| `compact` (4.20×3.00) \| `wide` (6.80×3.30) \| `square` (4.20×4.20) \| `slides` (7.20×4.50 bold) |
| | `palette(string)` | `classic` (default) \| `cblind` \| `forest` \| `arctic` \| `sienna` \| `scarlet` \| `burgundy` \| `mono` |
| | `barstyle(string)` | `categorical` (default for `classic` & all chromatic themes) \| `ladder` (default 12-step ramp for `mono`; 1–4 translucent ramp on chromatic themes) |
| | `spines(string)` | `open` (default: top/right removed + faint `#EAECEF` horizontal gridlines) \| `box` (4-sided thin frame, grid suppressed) |
| **Typography** | `font(string)` | `default` (Stata native) \| `simsun_times` (mixed SimSun + Times New Roman) \| `dengxian` \| `yahei` \| `simsun` |
| | `cnfont()` / `enfont()` | Custom CJK (`SimSun`) and Latin/numeric (`Times New Roman`) font families for mixed-script mode |
| | `mathitalic` | Automatically italicize isolated single Latin & Greek variables (`t`, `x`, `τ`) while keeping `(a)–(f)` and uppercase acronyms upright |
| **Polish & Export** | `polish` | Smart bottom legend layout (`autolegend`/`noautolegend`/`legendcols(#)`/`legendpos()`) plus mixed-script splitting |
| | `title()` / `xtitle()` / `ytitle()` | Override graph or axis titles post-plot |
| | `xsize(#)` / `ysize(#)` / `name()` | Adjust graph dimensions before export or target a named graph in memory |
| | `export(stem)` / `formats()` / `dpi(#)` | Export matching raster/vector deliverables (`png pdf svg eps`; default `"png pdf"` at `450` DPI) |
| | `bwcheck` | On Windows alongside PNG export, write a perceptual luminance grayscale copy `<stem>_bw.png` |
| **Session** | `query` / `reset` | Inspect current configuration or restore Stata's native `stcolor` and default device fonts |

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
