# Changelog

All notable changes to **`acadfig` / `figset`** (formerly `acadpub` through `v2.7.2`) are documented in this file.  
Verification scope: unless explicitly stated otherwise, automated regression suites and PDF/PNG/SVG/EPS readback checks are verified on **Windows + Stata 18.0**; **Stata 16/17** and **macOS/Linux** remain untested on target platforms.

---

## [3.2.0] — 2026-12-26

### Added
- **Unified same-color fine `rcap`/`rspike` whiskers across all 15 series & 8 palettes (`p1other`–`p15other`)**:
  - Calibrated `p1otherline`–`p15otherline` (`c#%72`), `linewidth p1other`–`p15other` (`0.22` default / `0.20` compact / `0.28` slides), and `linepattern p1other`–`p15other solid` across static `scheme-acadfig.scheme` and all 8 dynamic `_af6_*` schemes.
  - Allows clean **unshaded capped-interval plots by default** in one line with zero manual RGBs (`(rcap lo hi x, pstyle(p1)) (connected y x, pstyle(p1))`), scaling cleanly to 15 series while preserving opt-in borderless `%20` `rarea` CI bands (`pstyle(ci)` / `pstyle(ci2)`) and opt-in `panelstrip` headers.
- **Automatic outer `title`/`subtitle`/`note`/`caption` hierarchy calibration on tall multi-row `graph combine` canvases**:
  - Inside `figset polish`, when a `combinegraph_g` has `min(declared_xsize, declared_ysize) > 4.2 in` (e.g., 2×2 `8.4 × 6.2 in` with `iscale(0.68)`), outer scheme-default `title` (`13.0 pt` / slides `15.0 pt`), `subtitle` (`11.5 pt` / `13.2 pt`), and `note`/`caption` (`9.8 pt` / `11.2 pt`) are calibrated from `min(x, y)` so outer footnotes never render larger than subplot titles while still clearing `>= 7.0 pt` at 160 mm (`7.37 pt` measured). 100% idempotent, respects explicit user `size()`, and leaves 1×2 side-by-side combines (`min <= 4.2 in`) untouched.
- **Flush-zero bar baseline (`figset polish ..., barbase`) & read-only `figset check` `r(bar_base_gap)`**:
  - Added post-plot `barbase` option (works standalone or with `polish` on both single graphs and `combinegraph_g` bar subplots) to zero `plotregion1` bottom margin while preserving top/left/right margins, eliminating the `twoway bar` / `rbar` hover gap above the X-axis.
  - Added read-only `r(bar_base_gap)` diagnostic in `figset check` for `twoway bar`/`rbar`/`histogram` figures.
- **`figset colors` semantic neutral tokens & ready-to-use option macros**:
  - Added `r(shade)` (`"226 232 240%42"`), `r(refline)` (`"148 163 184"`), `r(baseline)` (`"75 85 99"`), `r(ink)` (`"17 24 39"`), `r(muted_text)` (`"51 65 85"`), `r(hist_baropt)`, `r(ci_capopt)`, and `r(ci2_capopt)` across all 8 palettes.
- **New isolated test suite & empirical polish showcase**:
  - Added `tests/test_v320_empirical_polish.do` (20/20 PASS, registered in `tests/run_all_tests.do`, now **15/15** suites PASS on Windows + Stata 18.0) and `examples/demo_v320_empirical_polish.do`.

### Changed
- **`preset(journal_cn)` defaults to `fontscope(labels)`**: Bare `figset polish` under `preset(journal_cn)` now automatically converts Chinese categorical/custom axis ticks to `SimSun` + `Times New Roman` (zero CJK split in PDF; explicit `fontscope(titles)` overrides cleanly; bare `font(simsun_times)` keeps `titles` default for full backward compatibility).
- **Calibrated `axis_title_gap` for vertical Chinese y-axis titles**: Widened `gsize axis_title_gap` from `1.45` → `1.80` (static default), `1.55`/`1.35` → `1.70` (`compact`/`wide`/`square`), and `1.55` → `1.90` (`slides`), preventing vertical CJK y-axis titles from crowding multi-digit or comma-formatted ticks.
- **Documentation & empirical recipes**: Expanded `a/acadfig.sthlp`, `f/figset.sthlp`, `README.md`, and `README_EN.md` with empirical best-practice recipes (`pstyle(p1..p15)` unshaded `rcap` vs. opt-in `rarea`, `pstyle(p1bar..p3bar)` on `twoway rbar`, narrow-segment bar labels, sparse-node dense multi-line plots, `pci` vertical threshold dividers, and explicit `mlabel`/numeric-tick font boundaries).
- Bumped dynamic cache namespace to `c(tmpdir)/acadfig_cache_v320` (`lp=v320`).

---

## [3.1.0] — 2026-12-26

### Added
- **Unified Airy Editorial Visual Architecture across all 8 palettes (Layer 1 skeleton + Layer 2 bar & CI grammar + Layer 3 theme calibration)**:
  - **Layer 1 structural skeleton** shared uniformly across static `scheme-acadfig.scheme` and every dynamic `_af6_*` preset: retreating `#4B5563` axes (`0.18`), short outward ticks (`0.88`), print-safe solid `#E4E8EE` horizontal grid (`0.18`; `#DAE0E8` / `0.22` in `slides`), breathing `axis_title_gap` (`1.45` default, `1.55` compact/slides, `1.35` wide/square), and refined lineweights (`0.40/0.36/0.38/0.36`, lifted cleanly across all 15 series plus `subheading 4.05`, `pbarlabel/plabel 3.45`, `note 3.35`, `xyline 0.28`, `refline 0.30` under `style(slides)`).
  - **Nordic Editorial `classic` baseline**: Upgraded default palette to Petrol Blue (`#1E5874`) × Muted Terracotta (`#B05236`) × Mist Blue (`#608CAE`) × Deep Slate (`#2E3844`) (`minCR(1–12) = 3.584`, `min ΔL*(1–4) = 10.03`, `CVD ΔE76 (1–4) = 17.92 / 16.83 / 20.56`), with recalibrated `classic` `markstyle(contrast)` & `fillstyle(contrast)` (`ΔL* = 36.2–51.3` markers, `36.1–51.7` boxes, `20.6–28.9` areas, `22.7–29.7` histograms across all 8 palettes).
  - **Unified white-seam flat & stacked bars + dual B&W print gate**: Unified `%88` (`cblind` `%86`) airy bar fills and `0.18` pure-white dividers across `graph bar`, `graph hbar`, `twoway bar`, `twoway rbar`, and stacked bars. Curated 3-bar triads across all 8 palettes + `diverging`/`diverging_rev` (`111.9 / 204.3 / 147.3`) pass BOTH Rec.601 (`>= 21.82`) and CIE `L*` (`>= 8.4`) separation gates (`cblind` bar 3 preserves Candidate 6A `"5 113 91"%86`). Upgraded `mono` to a wide-gamut 9-step progression (3-bar `Rec.601 = 55.33` / `ΔL* = 20.3`, 4-bar `38.4` / `15.9`) with automatic darker slate edge protection (`"148 156 166"`) on pale bars (`Gray > 190`).
  - **Borderless `%20` gossamer CI clouds**: Upgraded `ci_area` and `ci2_area` to `%20` (`slides` `%24`) with `linewidth none` and matching `ci_arealine` fill (avoiding Stata's `rarea` + `lcolor(none)` fill-drop quirk), achieving `10.2%–18.1%` print ink across all 16 primary/secondary CI bands (`scarlet` anchored on neutral slate `CR = 1.40`).
  - **Dual Rec.601 + CIE `L*` bar grayscale check in `figset check`**: Returns both `r(bar_gray_min_gap)`/`r(bar_gray_pair)` and `r(bar_lstar_min_gap)`/`r(bar_lstar_pair)` and warns when `Rec.601 < 15.0` or `ΔL* < 8.0`.
  - **New regression suite & showcase figures**: Added `tests/test_v310_airy_editorial.do` (18/18 PASS, registered in `tests/run_all_tests.do`, now **14/14** suites PASS on Windows + Stata 18.0), `examples/demo_v310_editorial.do`, `figures/preview_v310_all8_cohesion.png`, `figures/preview_v310_stacked_bar.png`, and `figures/preview_v310_event_study.png`; upgraded Part 3 Panel 17 (`17. Dynamic Event Study (CI + rcap)`) and refreshed all 24 `figures/board_01..08_p1..p3.png` + preview plates.

### Fixed
- **CJK legend compaction under `polish + noautolegend` & multi-line CJK/ASCII width guard**: `figset polish, noautolegend` now still compacts CJK `specified_textwidth16` without altering user manual `rows()/cols()/colgap()`, and multi-line labels combining CJK with longer ASCII lines use the true maximum line width to avoid horizontal truncation.
- **`_figset_fix_markers` class-path & `slides` preservation**: Fixed `.scheme.scheme_name` → `._scheme.scheme_name` typo when auto-detecting schemes in cold sessions, and preserved `slides` marker rim widths & sizes (`0.24 / 0.40 / 0.26`).
- **Dynamic `jewel` & specialty token parity**: Emitted `pmarkfill`/`pmarkline`, `matrix`/`matrixmarkline`, and all `fp*` forestplot colors consistently in dynamic child schemes.
- **Style-aware `panelstrip` sizing & 5-column raw-scheme legend headroom**: Calibrated `_figset_apply_panelstrip` (`slides 4.05` / standalone `3.55` / compact `3.35`, `0.16` border) and tightened static `legend_colgap` to `4.2` to prevent edge clipping on raw unpolished 5-column bar legends.
- Bumped dynamic cache namespace to `c(tmpdir)/acadfig_cache_v310` (`lp=v310`).

---

## [3.0.0] — 2026-12-26

### Breaking Changes (Clean Brand Rename — Part of **AcadPub Suite**)
- **Package, scheme & repository renamed from `acadpub` (`stata-acadpub`) to `acadfig` (`acadfig-stata`)**:
  - Elevates **`AcadPub Suite`** as the umbrella brand for the academic publishing family (`acadpaper` for LaTeX/LyX manuscripts, `acadtalk-beamer` for Beamer presentations, and **`acadfig-stata`** for Stata publication graphics).
  - Renamed package & scheme files cleanly with zero legacy shim baggage:
    - `acadpub.pkg` → **`acadfig.pkg`** (`net install acadfig, from("https://raw.githubusercontent.com/probmetrics/acadfig-stata/main") replace`)
    - `s/scheme-acadpub.scheme` → **`s/scheme-acadfig.scheme`** (`set scheme acadfig`)
    - `a/acadpub.sthlp` → **`a/acadfig.sthlp`** (`help acadfig`)
    - `examples/demo_acadpub.do` → **`examples/demo_acadfig.do`**
  - Main command **`figset`** remains unchanged (sharing the `fig` stem directly with `acadfig`).
  - Dynamic child scheme prefix & cache directory cleanly switched to **`_af6_*`** and **`c(tmpdir)/acadfig_cache_v300`** (`* ACADFIG_SCHEME_HEADER ... lp=v300`).
- **Upgrading from `v2.x`**:
  - Run `ado uninstall acadpub` (optional cleanup of the old package name) and install `acadfig` via `net install acadfig, from("https://raw.githubusercontent.com/probmetrics/acadfig-stata/main") replace`.
  - Update any explicit `set scheme acadpub` calls to `set scheme acadfig`; scripts calling `figset` work directly without option syntax changes.

### Changed
- Added the **AcadPub Suite** family overview across `README.md`, `README_EN.md`, `a/acadfig.sthlp`, and `f/figset.sthlp`.
- Refreshed preview figures containing the legacy name (`figures/preview_before_after.png`, `figures/preview_v240_bars_print.png`, `figures/preview_v250_visual_upgrades.png`) under `acadfig v3.0.0`.
- Historical `v2.x` audit/acceptance documents in `docs/` and prior changelog sections are preserved unchanged as archival records.

---

## [2.7.2] — 2026-12-20

### Changed
- **Content-aware 2-column legend spacing (`col_gap` & `row_gap`) and balanced `wide` key widths**:
  - Updated `_figset_center_legend` in `f/figset.ado` to calibrate 2-column legend spacing according to actual label occupancy while preserving strict plot-region centering and keeping 3+-column multi-key legends compact:
    - **Standard / compact / square / slides 2-column legends**: airy `col_gap = 5.5` and `row_gap = 1.8` for short/normal labels (e.g., 2-item boxplots, density areas, and histograms), tapering smoothly down to `2.6` for long labels.
    - **Wide short `2×2` legends** (e.g., bilingual scatter + fit examples): generous `col_gap = 12.0` and `row_gap = 2.4` when 2-column content occupancy `<= 36%` of available width, tapering cleanly to compact `col_gap = 3.6`, `row_gap = 1.6` for long bilingual `2×2` labels (`>= 43%`).
    - **Wide 2-item `1×2` legends**: balanced `col_gap = 4.5`, `row_gap = 1.8`.
    - **Wide `key_xsize` calibration**: adjusted wide key-slot multiplier from `1.60x` (`11.8 gm`) to `1.25x` (`9.3 gm` / `9.5 gm`), eliminating oversized dot-to-text gaps on mixed scatter+line legends; added `row_gap()` writeback in `polish` and bumped scheme header stamp (`lp=v272`) for automatic in-place cache refresh inside `acadpub_cache_v270`.
  - Updated static baseline defaults in `s/scheme-acadpub.scheme` (`legend_colgap 5.0`, `legend_row_gap 1.8`, `legend_key_gap 1.35`) so unpolished 2-column legends also breathe cleanly.
  - Added 6 adaptive legend spacing regression assertions to `tests/test_v250_stage2.do` (all **13/13** suites passing on Windows + Stata 18.0), updated `f/figset.sthlp` / `README.md` / `README_EN.md`, and refreshed `figures/preview_example_en.png`, `figures/preview_example_cn.png`, `figures/preview_v270_box_contrast_4palettes.png`, and `figures/preview_v270_area_hist_contrast.png`.

---

## [2.7.1] — 2026-12-17

### Added
- **Isolated SVG & EPS edge-case test suite (`tests/test_svg_eps_edges.do`, 17/17 PASS)** and **unified master regression runner (`tests/run_all_tests.do` with `all`, `core`, and `recent` modes; 13/13 suites PASS on Windows + Stata 18.0)**: Empirically verified Windows Stata 18.0 SVG XML (UTF-8 CJK, `'SimSun'` / `'Times New Roman'` / `italic`, `#F4F6F9` `panelstrip`, segmented dashed lines, true `fill-opacity`) and EPS PostScript boundaries (`%%HiResBoundingBox` & pure-ASCII `Times`/`Helvetica` preserved; Stata 18 EPS strips `%` opacity to opaque RGB and replaces CJK/non-WinAnsi glyphs with `?`), plus CJK+space paths, `noreplace`, atomic rollback, `bwcheck` skip, and read-only `figset check` `status=unchecked` handling.
- **Full release changelog (`CHANGELOG.md`)**: Consolidated release history from `v2.0.0` through `v2.7.1`.

### Changed
- **Homepage gallery & documentation alignment**: Refreshed early `v2.3.0`-era homepage preview plates (`figures/preview_before_after.png`, `figures/preview_example_en.png`, `figures/preview_example_cn.png`) under `v2.7.x` styling, and documented measured Windows Stata 18.0 SVG/EPS capabilities and limitations across `f/figset.sthlp`, `README.md`, and `README_EN.md`.
- Dynamic scheme output format is unchanged from `v2.7.0` (retains `acadpub_cache_v270` cache namespace for zero-churn upgrades).

---

## [2.7.0] — 2026-12-17

### Added
- **Orthogonal `fillstyle(default | contrast)` pre-plot option**: Extends the hue-faithful dark-vs-light contrast polarity across all 8 palettes to filled plot types while leaving `fillstyle(default)` and 5-character `_ap6_*` scheme names unchanged:
  - **Grouped boxplots (`graph box`)**: `ΔL* = 35.2–51.7` across all 8 palettes with matching dark/light outlier markers.
  - **Overlaid density areas (`twoway area` / `rarea`)**: `ΔL* = 20.4–28.9` with strictly `solid` outlines (`linewidth 0.48`, zero dashed x-axis clutter).
  - **Gentle overlaid histograms**: `figset colors, fillstyle(contrast)` returns `r(hist1..12)` / `r(histline1..12)` (`ΔL* = 22.7–29.7`) alongside contrast `r(box#)` / `r(boxline#)` and `r(area#)` / `r(arealine#)`.
- **One-line `preset(contrast)`**: Expands `markstyle(contrast)` + `fillstyle(contrast)` together (`style(default) palette(classic) barstyle(categorical) spines(open) histstyle(default)`) without touching persistent device fonts; explicit options always override.
- **6-character self-describing scheme codec (`_ap6_*k_*`)**: Full cold-session `figset use` LiveGPH round-trip and `bundlescheme` support alongside 100% compatibility with existing 5-character `_ap6_*` schemes.
- **Showcase & verification artifacts**: `examples/demo_v270_fillstyle_contrast.do`, `tests/test_v270_fillstyle_contrast.do` (29/29 PASS), and `figures/preview_v270_*.png`.

### Changed
- **Bilingual README overhaul**: Restructured `README.md` (`Summary in English`, feature lists, audit tables, and balanced column proportions) and `README_EN.md`.
- Bumped dynamic cache directory namespace to `acadpub_cache_v270` (`T4` warm cache median `2.5 ms`, cold build `8.0 ms`, `0` failures).

---

## [2.6.0] — 2026-12-17

### Added
- **`markstyle(contrast)`**: Hue-faithful enlarged markers (`1.54 / 1.50 / 1.46 / 1.52`) pairing deep rich dark groups with airy luminous light groups and softened mid-light rims across all 8 palettes (`ΔL* = 35.4–51.3`, area-weighted `fill+rim ΔL*_vis = 30.7–50.0`), with non-colliding `_ap6_*k*` scheme code, `figset colors, markstyle(contrast)`, and `figset use` support.
- **`panelstrip` post-plot toggle**: One-click `#F4F6F9` full-width cool-gray subplot header strips (`#DEE4EC` `0.18` hairline border) for single subplots and embedded `graph combine` / `grc1leg2` subpanels while keeping outer combined titles pure white and borderless.
- **`fixmarkers` post-plot toggle**: One-click 3D `jewel` / `contrast` / `clean` marker restoration on scatter layers flattened by third-party packages (`binscatter2`, `binsreg`, `rdplot`) or manual `mcolor()`, preserving original symbols and strictly skipping non-marker layers and invisible `msymbol(none)` text layers.
- Added `examples/demo_v260_visual_globals.do`, `tests/test_v260_visual_globals.do` (29/29 PASS), and `figures/preview_v260_*.png`.

---

## [2.5.0] — 2026-12-17

### Added
- **Cross-session LiveGPH loader (`figset use`) & optional `bundlescheme`** (`AP-23`): Reads LiveGPH scheme headers in pure Mata and regenerates missing dynamic `_ap6_*` child schemes in cache without changing active `c(scheme)`.
- **Opt-in axis-label mixed typography (`fontscope(titles | labels)`)** (`AP-24`): Unifies non-ASCII categorical and custom axis labels in `SimSun` with 6 safety guardrails (zero rule-tick duplication, exact `hbar` coordinates, idempotency, atomic rollback), paired with automatic UTF-8 CJK vertical-axis left-whitespace reclamation in `figset polish`.
- **Upgraded read-only `figset check`** (`AP-21`, `AP-27`, `AP-28`): Added `hbargraph_g` grayscale checks, `combinegraph_g` unpolished-subplot notices, body vs. super/subscript min font separation with object attribution, ideograph-level CJK font-split detection, `[UPSCALING]` banner, and MediaBox edge-clipping checks.
- **Visual refinements & empirical recipes** (`AP-29`, `AP-32`, `AP-33`, `AP-34`): Cool-gray `by()` facet header strips, upright `(a)–(h)` / `(A)–(H)` facet tags, slim 2D contour colorbars with mixed-font `ztitle`, series-rimmed `graph box` outlines with airy translucent outliers, enlarged `>= 7 pt` default labels at 160 mm, named linepatterns surviving `lcolor()`/`lwidth()` cloning, and `examples/demo_v250_features.do` (5×5 continuous heatmap, nested 90%/95% CI `coefplot`, `binscatter2`, `grc1leg2`).
- Regenerated all 24 high-resolution theme showcase boards (`figures/board_01..08_p1..p3.png`).

### Fixed
- Long Chinese `note()` / `caption()` crowding y-axis titles and tight legend-to-note gap (`AP-20`: explicit `note_span yes`, `caption_span yes`, `margin small_body`).
- Mixed-font splitting of `by()` facet subtitle arrays and `text()` annotations (`AP-22`).
- En-dash (`–`, U+2013) misrouted to CJK font while preserving Chinese em-dash (`——`, U+2014) in `SimSun` (`AP-25`).
- Legend aspect-ratio branch alignment (`xsize >= 6.4` & `aspect >= 1.85`) and narrow-plotregion width bounds (`AP-26`).

---

## [2.4.0] — 2026-12-17

### Added
- **Stata-style subcommands sharing a single core** (`AP-18`): `figset set`, `figset polish`, `figset export`, `figset query`, `figset restore`, `figset reset`, `figset clearcache`, `figset colors`, and read-only `figset check` (with exact full spelling enforced).
- **One-line presets** (`AP-19`): `preset(journal | journal_cn | slides | print)` with zero persistent device-font writes and explicit override precedence.
- **Read-only single-source palette query (`figset colors`)** (`AP-15`) and **session export defaults (`exportformats()`, `exportdpi()`, `gph`)** (`AP-16`).
- **3-class semantic diverging bars (`barstyle(diverging | diverging_rev)`)** and print-calibrated `cblind` bar series 3 (`AP-10`: grayscale gap raised from `0.00` to `24.79`).
- Full isolated test and benchmark suite (`T1`–`T4`, `tests/audit_palettes.do`, `tests/verify_t3_artifacts.ps1`).

### Fixed
- Multi-line textbox protection, nested SMCL preservation, and atomic write-back rollback (`AP-01`).
- Eliminated unrequested persistent `graph set` device-font mutations under bare `figset`, mixed mode, and `install_local.do`; separated `reset` vs. `restore` (`AP-02`).
- Structured `r()` execution accounting and failure-blocking export abort (`AP-03`), `slides` duplicate linewidth override (`AP-04`), upfront option validation (`AP-05`), versioned isolated cache directory & safe `adopath +` (`AP-06`), atomic multi-format export with isolated `bwcheck` temp script (`AP-07`), PNG pixel-width bounds & DPI metadata clarity (`AP-08`), target-graph legend sizing immune to unrelated `c(scheme)` switches (`AP-12`), and redundant `graph display` / HSL elimination (`AP-14`).

---

## [2.3.0] — 2026-12-16

- Rebranded package from `econpub` to **`acadpub`** for broader quantitative social sciences and empirical research.
- Restored **Stata 16.0+ compatibility** (`#include s2color` base with Stata 18 visual parity) and zero third-party dependencies.
- Aligned README syntax and bilateral English/Chinese examples with `help figset`.

---

## [2.2.0] — 2026-12-15

- Added `markstyle(jewel | clean)` and `histstyle(default | crisp)`, automated CJK & wide-canvas legend centering, and pure-Mata deterministic 20-panel showcase board generator (`examples/render_showcase_boards.do`).

---

## [2.0.0] — 2026-12-14

- Initial public release of the 8 curated 12-color publication palettes, open-spine white canvas baseline, translucent bars/scatters/histograms, and interactive `figset` controller.
