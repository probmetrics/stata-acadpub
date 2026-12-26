# acadfig · 学术出版与社会科学实证绘图主题工具包 (`figset`)

**Language / 语言**: **中文文档 (`README.md`)** | **[English Documentation (README_EN.md)](README_EN.md)**

[![Stata](https://img.shields.io/badge/Stata-%3E%3D%2016.0-1E5874.svg)](#二安装方式--installation)
[![Version](https://img.shields.io/badge/Version-3.2.0-608CAE.svg)](#一核心特性--key-features)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-3E7CB1.svg)](#一核心特性--key-features)
[![AcadPub Suite](https://img.shields.io/badge/AcadPub%20Suite-acadfig--stata-245C4F.svg)](#七acadpub-suite-学术出版工具家族--acadpub-suite)
[![License: MIT](https://img.shields.io/badge/License-MIT-B05236.svg)](LICENSE)

`acadfig`（仓库 `acadfig-stata`，`v2.x` 曾用名 `acadpub`）是 **AcadPub Suite** 学术写作与出版工具家族中的 Stata 绘图模块，面向社会科学量化研究、经济学与多学科实证论文、数值模拟复现包（Replication Package）与学术汇报，包含基础主题 [scheme-acadfig.scheme](s/scheme-acadfig.scheme) 与交互式控制命令 [figset.ado](f/figset.ado)。

> **环境与依赖**：**零第三方依赖**，安装后即可在 Stata 16.0+（`s2color` 兼容基线）中直接启用；当前全部自动化回归与导出验证均在 **Windows Stata 18.0** 完成（Stata 16/17 与 macOS/Linux 尚未实机验证）。

### Summary in English

`acadfig` (`v3.2.0`, repository `acadfig-stata`, formerly `acadpub` in `v2.x`, part of **AcadPub Suite**) pairs a pure-white, open-spine airy editorial Stata scheme with the zero-dependency `figset` command — supporting both unified `figset, ...` options and exact-spelling subcommands (`set`, `polish`, `export`, `use`, `check`, `colors`, `query`, `restore`).

- **Unified Airy Editorial Skeleton, Same-Color `rcap` Whiskers & 8 Audited Palettes**: All 8 palettes share one cohesive visual architecture — retreating `#4B5563` axes (`0.18`), print-safe `#E4E8EE` horizontal grids (`0.18`), breathing `axis_title_gap` (`1.80` default / `1.70` compact & wide / `1.90` slides), airy curves (`0.40/0.36/0.38/0.36`), unified same-color `%72` solid `rcap`/`rspike` whiskers across all 15 series (`pstyle(p1..p15)` for unshaded clean intervals by default, alongside opt-in borderless `%20` `rarea` CI clouds), and Nordic Editorial `classic` (`#1E5874` Petrol × `#B05236` Terracotta × `#608CAE` Mist × `#2E3844` Slate). All 8 12-color base palettes exceed WCAG `3.0:1` non-text contrast on `#FFFFFF` (lowest `3.168` on `arctic`), and support `jewel`, hollow `clean`, `markstyle(contrast)` (`ΔL* = 36.2–51.3`), and `fillstyle(contrast)` (`graph box`, `area`, histograms) via `preset(contrast)`.
- **Print-Calibrated White-Seam Bars, `barbase` & Tall-Combine Hierarchy**: Unifies airy `%88`/`%86` fills with pure-white `0.18` breath-seam dividers across `bar`, `hbar`, `rbar`, and `twoway bar` (use `pstyle(p1bar..p3bar)` on `twoway bar`/`rbar`), with curated 3-bar triads across all 8 themes + `diverging` passing BOTH Rec.601 (`>= 21.8`) and CIE `L*` (`>= 8.4`) grayscale gates. Adds `figset polish ..., barbase` to seat `twoway bar`/`rbar`/histograms flush on the X-axis, automatic outer `title`/`note` hierarchy calibration on tall multi-row `graph combine` canvases (`min(x,y) > 4.2 in`), semantic neutral tokens & `r(hist_baropt)` in `figset colors`, opt-in `panelstrip` headers, and `fixmarkers` 3D restoration.
- **Smart Legend Centering & Bilingual Typography**: Reclaims excess CJK vertical-axis left whitespace, auto-centers plot-aligned legends (including CJK compaction under `polish + noautolegend` and multi-line ASCII width guards), and splits multi-line titles, `by()` facet subtitles, `text()`, colorbar `ztitle`, and `fontscope(labels)` ticks (enabled by default in `preset(journal_cn)`) into `SimSun` + `Times New Roman` without modifying persistent device fonts.
- **Presets, Portable LiveGPH & Read-Only Diagnostics**: Includes five presets (`journal`, `journal_cn`, `slides`, `print`, `contrast`), atomic multi-format export (`png pdf svg eps gph`), cross-session LiveGPH reopening (`figset use` & optional `bundlescheme`), and strictly read-only `figset check` audits (dual Rec.601 + CIE `L*` bar checks, `r(bar_base_gap)` baseline detection, PDF/PNG/GPH readback).

---

## 一、核心特性 / Key Features

1. **全 8 套配色统一的简洁版式与默认配色（`v3.2.0`，默认 `classic`）**
   - **统一版式与线宽**：全 8 套配色共享同一套清爽的出版样式——浅石板灰坐标轴（`#4B5563`、`0.18` 细线）、短外伸刻度（`0.88`）、打印清晰且不抢眼的浅灰实线水平网格（`#E4E8EE`、`0.18`；`slides` 模式自动加深至 `#DAE0E8`、`0.22`）、宽松的轴标题间距（`axis_title_gap 1.80`，`compact`/`wide`/`square` 为 `1.70`，`slides` 为 `1.90`，避免中文纵轴标题贴近多位数刻度）以及适中的曲线线宽（`0.40/0.36/0.38/0.36`，投屏 `slides` 自动加粗至 `0.50/0.46/0.48/0.46`）。
   - **深青 × 暖陶红默认配色 (`classic`)**：采用 **深油青 `#1E5874` × 哑光暖陶红 `#B05236` × 浅钢蓝 `#608CAE` × 深石板灰 `#2E3844`** 作为默认基线，便于区分基准估计与对照序列，1–12 序列相对白底的对比度全部高于 WCAG `3.0:1` 门槛（最低 `3.584`），核心 1–4 序列明度差 `ΔL* = 10.03`。

2. **白缝柱图、区间误差棒、半透明置信带与明暗对比样式**
   - **跨命令统一的白缝柱图**：`bar`、`hbar`、`rbar`、`twoway bar` 全部采用 `%88`（`cblind` 为 `%86`）柔和填充配 `0.18` 白色分缝——白底单柱显得干净利落，纵向与横向堆叠柱图各层之间分隔清晰；全 8 套主题前三组柱体与 `diverging` 三分类分歧色均同时通过 Rec.601 灰度差（`>= 21.8`）与 CIE `L*` 感知明度差（`>= 8.4`）双门槛，`mono` 采用 9 级宽域灰阶并在浅灰柱（灰度 `> 190`）自动加印深灰细边，防止融入白底。
   - **同色细实线误差棒与可选半透明置信带（`v3.2.0`）**：全 8 套主题 15 组序列的 `twoway rcap`/`rspike`（`pstyle(p1)`–`pstyle(p15)`）默认呈现同色 `%72` 细实线（`0.22`，`compact` `0.20`，`slides` `0.28`），无底色即可一行绘出清爽的区间图；如需叠加置信区间阴影带，可按需显式加入无外框 `%20` 浅色带 `(rarea ..., sort pstyle(ci))` / `pstyle(ci2)`（`slides` `%24`，全 16 条主次置信带打印着墨比例均控制在 `10.2%–18.1%` 之间）。
   - **散点标记 (`markstyle`) 与填充明暗对比 (`fillstyle(contrast)`)**：全部 8 套主题默认采用 `jewel` 半透明散点（`%76` 浅透内芯 + `%94` `0.20` 细边），并支持白底空心 `clean` 与同色系强明暗标记 `contrast`（全 8 套 `ΔL* = 36.2–51.3`）；`fillstyle(contrast)` 与一行预设 `preset(contrast)` 将同色系明暗对比扩展至分组盒箱图（`ΔL* = 36.1–51.7`）、全实线轮廓重叠密度面积图（`ΔL* = 20.6–28.9`）与柔对比叠加直方图（`ΔL* = 22.7–29.7`，见 [examples/demo_v270_fillstyle_contrast.do](examples/demo_v270_fillstyle_contrast.do)）。
   - **常用绘后润色开关（`barbase` / 合图外框字号校准 / `panelstrip` / `fixmarkers`）**：`barbase` 一键将 `twoway bar`/`rbar`/直方图贴齐 X 轴，消除底部悬空缝；多行大画布 `graph combine`（如 2×2 `8.4×6.2 in`）经 `figset polish` 自动校准外层 `title`/`note` 字号，避免底部脚注比子图标题更大；可选 `panelstrip` 为子图添加浅灰通栏标题条（默认关闭，外层总标题始终纯白无框）；`fixmarkers` 一键为 `binscatter2`/`binsreg` 扁平散点恢复立体标记；`figset colors` 同步提供 `r(shade)`、`r(refline)`、`r(baseline)`、`r(ink)`、`r(muted_text)` 与群聚密柱选项宏 `r(hist_baropt)`（完整范例见 [examples/demo_v320_empirical_polish.do](examples/demo_v320_empirical_polish.do)）。

3. **黑白打印与色觉友好四重正交区分**
   - 每条曲线同步绑定独立 **色相 + 线型 + 线宽 + 空/实心几何标记**，8 套基础色 1–12 序列相对纯白画布的最小对比度全组最低为 `3.168`（均高于 WCAG 非文本 `3.0:1` 门槛）。
   - `classic` / `arctic` / `sienna` / `scarlet` / `burgundy` / `mono` 在核心 1–4 序列同时保持灰度明度差 `min ΔL* >= 6.71`；`cblind` 核心 1–4 序列的 Machado 色觉模拟最小色差为 `19.79`–`37.35`（复算脚本见 [tests/audit_palettes.do](tests/audit_palettes.do)）；Windows 下支持 `bwcheck` 输出灰度打印核验图。

4. **目标图自适应图例居中、中文纵轴留白回收与拼图保持**
   - **画布与留白校准**：图例相对绘图区居中且无框（`legend_span no`）；长脚注横跨全画布（`note_span yes`）并保留上下间距。针对 Stata 对中文长纵轴刻度高估字符宽（约 `1.87 em/字`）导致的左侧空余，`figset polish` 在图例排版前自动回收横向中文图（含 `coefplot`、`graph hbar`、`by()` 分面）的多余左空隙，幂等且纯英文/数值轴零开销。
   - **精准居中与 `graph combine` 兼容**：依据**目标图自身声明宽高、长宽比与实际绘图区宽度（`plotregion1.xsize_ren`）**自动估算列数并锁定 `specified_textwidth16`（自动保留侧边或图内 `ring(0)` 布局，不受无关 `c(scheme)` 切换影响），实测单行与多行基准图 PDF 图例偏移均在 `0.28%`–`0.78%` 内且无裁切；先对子图执行 `figset polish` 再 `graph combine` 即可完整保留居中，遗漏子图润色时 `polish` 与 `check` 均会只读提醒。

5. **非侵入式多行中英混排、图表深化与跨会话复开**
   - **零设备字体污染**：无参调用、安装自检与混排模式均不改动持久化 `graph set` 设备字体。`font(simsun_times) mathitalic` 通过图内 SMCL 将单/多行标题、`by()` 分面子标题、`text()` 注释、色条 `ztitle`、轴标题、图例与脚注拆分为 **宋体 + Times New Roman + 孤立变量斜体**，保持 `(a)–(h)` / `(A)–(H)` 与全大写缩写正体、年份短破折号 `2010–2023` 紧凑、中文 `——` 留在宋体，写回失败自动回滚。
   - **分类轴与高级图型**：按需传入 `fontscope(labels)` 可将分类轴及自定义中文刻度统一转为宋体（保持数字刻度原状与 `graph hbar` 精确坐标）。同步深化 `by()` 浅冷灰分面标题条、原生盒箱图、二维等高面纤细色条与清晰默认数值标注（常规画布缩至 160 mm 仍 `>= 7 pt`），并提供 `figset use` 跨会话复开、可选 `bundlescheme`，以及 5×5 连续渐变热力图与双层 90%/95% CI `coefplot` 精修范式（见 [examples/demo_v250_features.do](examples/demo_v250_features.do)）。

6. **20 类图型三段式基准验证（零私有数据依赖）**
   - 在 [stata-schemepack](https://github.com/asjadnaqvi/stata-schemepack) 12 类基准图型（Part 1 & Part 2）基础上扩展 8 类常见实证与政策评估图型（Part 3：分布聚束图、双组中位直方图、正负误差柱、设定对照柱、事件研究、多维系数误差棒、敏感性阶梯界、分组折线 CI），由 [examples/render_showcase_boards.do](examples/render_showcase_boards.do) 全程通过 Mata 生成确定性模拟数据。

---

## 二、安装方式 / Installation

### 方式 1：从 GitHub 一键在线安装（推荐）

在 Stata 命令窗口执行：

```stata
net install acadfig, from("https://raw.githubusercontent.com/probmetrics/acadfig-stata/main") replace
```

如需更新至最新版本，再次执行上述命令并保留 `replace` 即可。

---

### 方式 2：离线包安装（分享给合作者或离线环境）

解压对应版本发布压缩包（或克隆仓库）后，在 Stata 中执行以下任一方式：

```stata
* 方法 A：切换至解压目录运行一键安装脚本
cd "D:/解压路径/acadfig-stata"
do install_local.do

* 方法 B：直接指定本地路径安装到 PLUS 目录
net install acadfig, from("D:/解压路径/acadfig-stata") replace
```

---

### 方式 3：嵌入复现包随包运行（Coauthor-Safe）

若不希望修改合作者或审稿人机器上的全局 `PLUS` 目录，可将仓库下的 `a/`、`f/`、`s/` 目录放入复现包子目录（如 `code/acadfig-stata/`），在主 `do` 文件开头加入：

```stata
adopath ++ "code/acadfig-stata"
figset
```

安装或加载完成后，可运行以下命令自检：

```stata
help figset
help acadfig
figset, query
```

---

## 三、对比预览与全量 8 套主题三段式展示 / Visual Gallery

### 1. 原生主题对比与中英混排居中效果（`stcolor` vs. `acadfig`）

| Stata 原生 `stcolor` vs. `acadfig`（散点 / 柱图 / 箱图 / 置信带） | 宋体 + Times New Roman + `mathitalic` @ 450 DPI（图例精确居中） |
| :---: | :---: |
| ![Stata原生stcolor与acadfig对比](figures/preview_before_after.png) | ![中英混排导出示例](figures/preview_mixed_polish.png) |

#### 全 8 套配色统一版式与白缝堆叠柱总览
全 8 套配色统一采用浅石板灰坐标轴（`#4B5563`）、打印清晰的浅灰水平网格（`#E4E8EE`）和 `0.18` 白色柱间分缝，均通过黑白灰度双门槛校验；`mono` 浅灰柱自动加印深灰细边，防止融入白底。

![全 8 套配色统一版式与白缝堆叠柱总览](figures/preview_v310_all8_cohesion.png)

#### 常见实证图型：纵向白缝堆叠柱与动态事件研究双子图
基于默认 `classic` 配色（无需手写柱色，搭配无外框 `%20` 半透明置信带 `pstyle(ci)` / `pstyle(ci2)` 与可选 `panelstrip` 浅灰子图标题条），完整复现脚本见 [examples/demo_v310_editorial.do](examples/demo_v310_editorial.do) 与 [examples/demo_v320_empirical_polish.do](examples/demo_v320_empirical_polish.do)。

| 纵向 100% 白缝堆叠柱状图（原生白缝 + 清晰段内数值） | 动态事件研究双子图（半透明置信带 + 细误差棒） |
| :---: | :---: |
| ![纵向白缝堆叠柱状图示例](figures/preview_v310_stacked_bar.png) | ![动态事件研究图双子图示例](figures/preview_v310_event_study.png) |

#### 打印灰度校准柱图对照
`palette(cblind)` 最小灰度差 `35.99`（`ΔL* = 11.7`）、`barstyle(diverging)` 最小灰度差 `35.42`（`ΔL* = 11.6`）；右侧为 `bwcheck` 实测灰度核验图。

![彩色与黑白灰度打印柱图对照](figures/preview_v240_bars_print.png)

#### 进阶图型示例（二维等高面、盒箱图与数值标注）
二维等高面纤细色条与混排 `ztitle`、原生盒箱图分系列描边与离群点、默认清晰数值标注与窄段外置（复现见 [examples/demo_v250_features.do](examples/demo_v250_features.do)）。

![二维色条、盒箱图与清晰数值标注示例](figures/preview_v250_visual_upgrades.png)

#### 强明暗对比散点、子图标题条与第三方散点修复
`markstyle(contrast)` 同色系明暗对比散点、可选 `panelstrip` 浅灰通栏标题条与 `fixmarkers` 立体标记恢复（复现见 [examples/demo_v260_visual_globals.do](examples/demo_v260_visual_globals.do)）。

| `markstyle(contrast)` + `panelstrip`（四套代表配色） | `fixmarkers` 修复扁平散点标记（前后对照） |
| :---: | :---: |
| ![强明暗对比标记与子图灰条](figures/preview_v260_contrast_4palettes.png) | ![立体标记恢复前后对照](figures/preview_v260_fixmarkers_compare.png) |

#### 分组盒箱图、重叠密度与直方图明暗对比
`fillstyle(contrast)` 与一行预设 `preset(contrast)`：免手调色分组盒箱图、全实线重叠核密度面积图与柔对比叠加直方图（复现见 [examples/demo_v270_fillstyle_contrast.do](examples/demo_v270_fillstyle_contrast.do)）。

| `preset(contrast)` 四调色板分组盒箱图（零手动调色） | `fillstyle(contrast)` 全实线重叠核密度与柔对比叠加直方图 |
| :---: | :---: |
| ![v2.7.0 分组盒箱图明暗对比](figures/preview_v270_box_contrast_4palettes.png) | ![v2.7.0 重叠密度与叠加直方图明暗对比](figures/preview_v270_area_hist_contrast.png) |

---

### 2. 全量 8 套主题 × 20 类代表图型（三段式独立高清展板）

每套主题均拆分为三幅独立清晰展板（Part 1–2 来自 `stata-schemepack` 12 类基准测试；Part 3 来自 `examples/render_showcase_boards.do` 纯 Mata 模拟的 8 类实证量化代表图与中英混排）：
- **Part 1/3（6 图，`2800×1687 px`）**：`1. Scatter (jewel default)` / `2. Line (12 groups)` / `3. Scatter + Labels` / `4. By Graphs (2x2)` / `5. Confidence Bands` / `6. Range Plot`
- **Part 2/3（6 图，`2800×1687 px`）**：`7. Histogram` / `8. Density Area` / `9. Box` / `10. Bar` / `11. Hbar Stacked (%)` / `12. Pie`
- **Part 3/3（8 图，`3200×1812 px`）**：`13. Bunching Histogram + Fit` / `14. Overlaid Histograms + Medians` / `15. Signed Bar + CI` / `16. Specification Bars + CI` / `17. Dynamic Event Study (CI + rcap)` / `18. Paired Coefficient Error Bars` / `19. Sensitivity Bounds` / `20. Grouped Line + CI`

#### 01/8 `classic` — 北欧油青 × 暖陶红 × 冰雾蓝 × 炭墨灰（默认基线）
![classic Part 1](figures/board_01_classic_p1.png)
![classic Part 2](figures/board_01_classic_p2.png)
![classic Part 3](figures/board_01_classic_p3.png)

---

#### 02/8 `cblind` — 扩展 Okabe-Ito：深钴蓝 × 亮橘橙 × 翠绿青 × 深炭灰（色盲强区分）
![cblind Part 1](figures/board_02_cblind_p1.png)
![cblind Part 2](figures/board_02_cblind_p2.png)
![cblind Part 3](figures/board_02_cblind_p3.png)

---

#### 03/8 `forest` — 深松林绿 × 复古铜金 × 皇室钴蓝 × 冷石灰（别名 `oxford`）
![forest Part 1](figures/board_03_forest_p1.png)
![forest Part 2](figures/board_03_forest_p2.png)
![forest Part 3](figures/board_03_forest_p3.png)

---

#### 04/8 `arctic` — 极地冰川青 × 深石板灰 × 绯红珊瑚焦点 × 银霜灰
![arctic Part 1](figures/board_04_arctic_p1.png)
![arctic Part 2](figures/board_04_arctic_p2.png)
![arctic Part 3](figures/board_04_arctic_p3.png)

---

#### 05/8 `sienna` — 焦赭赤陶 × 暖石灰 × 石油深青 × 浓咖褐
![sienna Part 1](figures/board_05_sienna_p1.png)
![sienna Part 2](figures/board_05_sienna_p2.png)
![sienna Part 3](figures/board_05_sienna_p3.png)

---

#### 06/8 `scarlet` — 正漆朱红 × 冷钢蓝 × 炭墨黑 × 锡灰（朱红高对比）
![scarlet Part 1](figures/board_06_scarlet_p1.png)
![scarlet Part 2](figures/board_06_scarlet_p2.png)
![scarlet Part 3](figures/board_06_scarlet_p3.png)

---

#### 07/8 `burgundy` — 勃艮第酒红 × 雾岩灰 × 梅子紫靛 × 深梅黑
![burgundy Part 1](figures/board_07_burgundy_p1.png)
![burgundy Part 2](figures/board_07_burgundy_p2.png)
![burgundy Part 3](figures/board_07_burgundy_p3.png)

---

#### 08/8 `mono` — 12 级曜石至银灰纯黑白灰阶（`barstyle` 默认 `ladder`）
![mono Part 1](figures/board_08_mono_p1.png)
![mono Part 2](figures/board_08_mono_p2.png)
![mono Part 3](figures/board_08_mono_p3.png)

---

### 3. 全 8 套主题量化审计指标

基于 `f/figset.ado` 实际基础 RGB 复算，完整脚本见 [tests/audit_palettes.do](tests/audit_palettes.do)。

| 代号 | 主题定位与适用风格 | 核心色脉（1–4） | 对比度<br>1–12 | ΔL*<br>1–4 | ΔE76 (1–4)<br>D/P/T | ΔE76 (1–12)<br>D/P/T |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **`classic`** | 深青与暖陶红基线（默认） | 深油青 × 暖陶红 × 浅钢蓝 × 深石板灰 | `3.584` | `10.03` | `17.92/16.83/20.56` | `7.52/4.50/6.92` |
| **`cblind`** | 扩展 Okabe-Ito 色觉友好 | 深钴蓝 × 亮橘橙 × 翠绿青 × 深炭灰 | `3.421` | `3.56` | `37.30/37.35/19.79` | `1.65/5.31/5.10` |
| **`forest`** | 深松林绿与复古铜金 | 深松绿 × 复古铜金 × 皇室钴蓝 × 冷石灰 | `3.704` | `0.81` | `28.00/28.33/11.73` | `3.29/1.83/5.33` |
| **`arctic`** | 极地冰川高冷对比 | 极川青蓝 × 深石板灰 × 绯红珊瑚 × 银霜 | `3.168` | `7.46` | `20.15/13.31/23.96` | `4.35/3.38/6.42` |
| **`sienna`** | 暖陶赤赭财经风 | 焦赭赤陶 × 暖石灰 × 石油深青 × 浓咖褐 | `3.311` | `8.18` | `28.21/21.24/32.32` | `3.20/3.05/6.42` |
| **`scarlet`** | 朱红与钢蓝高对比 | 正漆朱红 × 冷钢蓝 × 炭墨黑 × 锡灰 | `3.314` | `6.71` | `27.52/22.91/26.33` | `4.04/3.82/4.03` |
| **`burgundy`** | 勃艮第酒红与雾岩灰 | 勃艮第酒红 × 雾岩灰 × 梅子紫 × 深梅黑 | `3.236` | `7.58` | `20.55/11.30/18.79` | `3.57/2.12/3.85` |
| **`mono`** | 12 级纯黑白印刷灰阶 | 曜石黑至银灰交错序列 | `3.587` | `11.15` | `11.17/11.14/11.21` | `2.15/1.99/2.09` |

> **审计口径与柱体实测说明**
> - **基础色指标口径**：上表针对不透明线条与标记主色，采用 W3C WCAG 2.2 白底相对亮度对比度（`arctic` 最低未舍入 `3.168`，约 `3.17`）、IEC sRGB 转 D65 CIELAB 明度差（`ΔL*`）及 Machado (2009) 强度 100 色觉模拟（线性 RGB 变换 → 截断 `[0,1]` → 8 位量化 → `ΔE76`；`cblind` 1–12 最近色对为 `5-10` [D]、`2-6` [P]、`1-11` [T]）。
> - **半透明柱体与置信带渲染实测（`v3.1.0`）**：全 8 套主题前三组柱体与 `barstyle(diverging)` 叠加白底后的合成灰度与感知明度差均由 [tests/audit_palettes.do](tests/audit_palettes.do) 与 [tests/test_v310_airy_editorial.do](tests/test_v310_airy_editorial.do) 自动核验，**全部通过 Rec.601 差值 `>= 21.8` 且 CIE `L*` 差值 `>= 8.4` 双门槛**：`classic`（`137.6 / 171.7 / 204.0`，差 `32.2` / `ΔL* 10.7`）、`cblind`（保留第 3 组 `"5 113 91"%86` 与折线 `p3line` 不变，`139.0 / 192.7 / 103.0`，差 `36.0` / `ΔL* 11.7`，CVD `39.0 / 34.1 / 15.0`）、`forest`（`21.8` / `8.4`）、`arctic`（`38.2` / `15.2`）、`sienna`（`45.2` / `16.8`）、`scarlet`（`35.9` / `14.8`）、`burgundy`（`31.0` / `10.8`）、`mono` 宽域阶梯（3 柱 `55.3` / `20.3`，4 柱 `38.4` / `15.9`，浅柱自动加印 `"148 156 166"` 细框），以及 `barstyle(diverging)`（`111.9 / 204.3 / 147.3`，差 `35.4` / `ΔL* 11.6`，CVD `36.6 / 34.1 / 39.5`）。全部 16 条主/次无边框 `%20` 置信带打印着墨比例位于 `10.2%–18.1%`（`classic` 对比度 `1.37`，`scarlet` 石板灰锚色 `1.40`）。
> - **多序列与 4+ 柱黑白打印建议**：2–4 组折线/散点优先使用核心色，5 组及以上叠加不同线型、标记或直接标签；对于 4 组及以上分类柱图，彩色方案无法保证所有两两黑白灰阶均远离，若需黑白印刷请优先使用 `palette(mono)`、`barstyle(ladder)` 或配合 `blabel(bar)` 数值标注。色觉模拟不能替代真实读者验证。

---

## 四、语法总览、主程序与 `polish` 配合工作流及完整选项说明

### 1. 命令语法与两阶段状态规则

完整命令语法（与 Stata 内置 `help figset` 完全一致）：

```stata
* 统一选项接口（完全向后兼容既有脚本）
figset [, pre_plot_options font_options post_plot_options session_options]

* Stata 风格子命令接口（共享同一内核，要求完整拼写子命令与选项）
figset set [, preset(...) style(...) palette(...) font(...) exportformats(...) exportdpi(...)]
figset polish [grname] [, legendcols(...) legendpos(...) title(...) font(...) ...]
figset export [grname] using "file_stem" [, formats(...) dpi(...) replace|noreplace bundlescheme bwcheck strict]
figset use "file.gph" [, name(grname) replace nodraw]
figset check [grname] [using "file_stem"] [, printwidth(160) minfontsize(7) name(grname)]
figset colors [, palette(name) barstyle(mode) markstyle(type) fillstyle(type)]
figset query | restore | reset | clearcache
```

`figset` 严格区分 **“绘前配置”** 与 **“绘后润色导出（`polish`）”** 两个阶段：

1. **绘前设置阶段**：`figset [, pre_plot_options]`（或 `figset set, ...`）修改当前 Stata 图形主题（`acadfig` 或在版本化缓存目录 `c(tmpdir)/acadfig_cache_v320` 自动生成并校验的子主题 `_af6_*`）及全局会话变量 `$FIGSET_*`，**只作用于之后新绘制的图形**（不会改变内存里已画好的旧图配色）。
2. **标准 Stata 绘图**：正常执行 `twoway`、`histogram`、`graph bar/hbar/box/pie`、`coefplot`、`binscatter` 等命令。
3. **绘后润色与导出阶段**：执行 `figset, polish [font_options export(...)]` 对内存中的当前图（或 `name()` 指定图）依次完成五个步骤：
   - ① 若传入 `xsize()`/`ysize()` 或 `title()`/`xtitle()`/`ytitle()`，先就地更新尺寸与标题文本；
   - ② 除非显式传入 `noautolegend`，按**目标图自身声明宽高**、现有图例位置（保留预设侧置或 `ring(0)` 图内单列布局）与每条标签最长可见行在 `gm` 单位下自动估算列数（宽幅画布按 `1.25x` 适度拉长符号线，`slides` 按 `1.12x`，2 列图例按实际标签占宽自适应放宽 `col_gap`/`row_gap` 而长标签与 3 列及以上保持紧凑，且不受后续无关 `c(scheme)` 切换影响）；调用 `.legend.repositionkeys` 后再将精确 `specified_textwidth16` 写回含中文标签（多行中英混杂标签自动取最长行防截断，即便指定 `noautolegend` 保留手工行列仍自动压缩中文留白），消除中文图例右侧虚高留白并严格居中；
   - ③ 为条形/箱线分类轴以及 `twoway ..., xlabel(..., noticks)` 轴补全 `textgap(1.65)` 防贴边保护；
   - ④ 仅在图例宽度锁死**之后**，按需对单行及多行文本执行中英/数学混排拆词（`{fontface ...}` 与 `{it:...}`），保留空行与作者手工格式，不破坏图例居中；
   - ⑤ 若传入 `export()`，按精确像素宽度 `round(图宽 * DPI)` 经同目录临时文件原子导出多种格式并校验（Windows 下含 `png` 时支持 `bwcheck`）。

> **语法与状态持久化注意点**：
> - **完整拼写选项与子命令**：`figset` 全部子命令与选项均须写出全称（例如 `figset set`、`palette(cblind)`、`polish`，不可简写为 `figset s`、`pal()` 或 `pol`）；歧义缩写与跨阶段混用参数（如在 `figset set` 中写 `polish`）一律报 `r(198)` 或 `r(101)` 且不修改任何会话状态。正式复现脚本可沿用完整选项写法，旧 `do` 文件无需改动。
> - **空参数调用 vs 局部更新**：不带任何选项运行 `figset` 会**全面还原默认出厂基线**（关闭混排与 `mathitalic`）；若仅传入部分绘前选项（如 `figset, palette(cblind)`），则会**保留**此前已设定的字体、`style`、`spines`、`markstyle`、`fillstyle`、`histstyle`。例外规则：未显式指定 `barstyle()` 时，切换到 `palette(mono)` 会自动将 `barstyle` 切为 `ladder`，切回其他彩色方案时自动恢复 `categorical`。
> - **混排字体粘滞**：若在绘前先执行了 `figset, font(simsun_times) mathitalic`（或 `font(arial_times) mathitalic`），后续每画完一张图直接运行 `figset, polish` 即可自动应用对应混排与数学斜体，无需重复写字体参数；退出混排模式可调用无参 `figset`、`figset, font(default)` 或 `figset, reset`。
> - **单源调色板只读查询 (`figset colors`)**：需要手写 `rarea` 置信带、`rcap` 误差棒或自定义参考线时，直接执行 `figset colors, palette(classic)` 读取 `r(c1)`（不透明线条/边框/文字主色）、`r(bar1)` / `r(barline1)`（`%88`/`%86` 轻盈柱体与纯白分割线）、`r(ci1)` 与 `r(ci_area)`（`%20` 无边框置信带），全程只读，不改动当前主题、全局变量、设备字体、`e()` 或内存图形。手写无边框 `twoway rarea` 时请使用 `pstyle(ci)` 或 `lwidth(none)`，**切勿传入 `lcolor(none)`**（Stata 遇到 `rarea` + `lcolor(none)` 会静默清空内部填充）；多组叠加 `twoway histogram` 请显式附带 `pstyle(p1)` / `pstyle(p2)` 或 `figset colors, fillstyle(contrast)` 返回的 `r(hist#)` / `r(histline#)`。
> - **批量导出默认配置与原生 `gph`**：可在绘前显式设定 `figset, exportformats("png pdf gph") exportdpi(320)`，后续调用 `figset, polish export("out/fig1") replace` 即同步原子保存 PNG、PDF 与可再编辑 `.gph`；单次传入 `formats()` / `dpi()` 仅覆盖当次导出且不反写会话默认值（无 `export()` 时孤立传入 `formats()`/`dpi()` 仍报 `r(198)`）。
> - **不会破坏估计结果**：`figset` 全程不调用 `discard`，已跑出的回归估计 `e()` 与内存中其他命名图形均不受影响；活动图润色与导出跳过冗余 `graph display`，命令为 `rclass`，执行结果与对象统计通过 `r()` 结构化返回。

---

### 2. 中英文双示例与 `graph combine` 搭配（与 `help figset` 对齐）

为方便国际期刊与中文期刊用户对照复用，以下先给出与 `help figset` 语法完全一致的**英文基准示例**与**中文混排示例**（均基于 Stata 内置 `sysuse auto` 直接可运行，开头先调用 `figset` 重置粘滞状态），再附高频组合配方：

#### A. 英文示例：英文 `title` / `xtitle` / `ytitle` / `legend`（与 `help figset` 一致）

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

#### B. 中文示例：中文 `title` / `xtitle` / `ytitle` / `legend`（宋体 + Times + 图例居中）

```stata
sysuse auto, clear

* 恢复默认基线，再设定宽幅版式与 classic 配色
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

* 自动居中压缩中文图例 + 宋体/Times New Roman 混排斜体 + 450 DPI 导出
figset, polish font(simsun_times) mathitalic ///
    export("fig_wide_cn") formats("png pdf") dpi(450) bwcheck
```

| 示例 A 英文输出（`font(arial_times) mathitalic`） | 示例 B 中文输出（`font(simsun_times) mathitalic`） |
| :---: | :---: |
| ![English example output](figures/preview_example_en.png) | ![Chinese example output](figures/preview_example_cn.png) |

#### C. 高密度分箱直方图 (`histstyle(crisp)`) 与白芯空心散点 (`markstyle(clean)`)

```stata
sysuse auto, clear
figset
figset, palette(cblind) histstyle(crisp) markstyle(clean)
histogram mpg, bin(20) percent ///
    title("Fuel Economy Distribution (crisp histogram)") ///
    xtitle("Mileage (mpg)") ytitle("Percent")
figset, polish
```

#### 纵向白缝堆叠柱与动态事件研究图（`v3.2.0` 标准写法）

```stata
* 1) 纵向 100% 白缝堆叠柱图（无需手写柱色，原生自动附带 0.18 白色分缝）
figset set, style(default) palette(classic) font(simsun_times) mathitalic
graph bar (asis) s1 s2 s3, over(yr, gap(85)) stack ///
    blabel(bar, position(center) format(%4.1f) size(small)) ///
    ylabel(0(25)100) ytitle("构成占比 (%)") ///
    legend(order(1 "基础项" 2 "调节项" 3 "边际项") rows(1))
figset polish, legendcols(3)

* 2) 动态事件研究图：默认无底色同色细误差棒（pstyle(p1) 一步到位），按需加 (rarea ..., sort pstyle(ci)) 叠加半透明置信带
quietly figset colors, palette(classic)
local c1  "`r(c1)'"
local rln "`r(refline)'"
twoway (rarea lo hi t, sort pstyle(ci)) ///
       (rcap lo hi t, pstyle(p1)) ///
       (connected b t, sort pstyle(p1)), ///
    yline(0, lcolor("`rln'") lpattern(solid) lwidth(0.20)) ///
    xline(-1, lcolor("`c1'%60") lpattern(shortdash) lwidth(0.22)) ///
    legend(order(3 "政策效应估计" 1 "95% 置信区间") rows(1))
figset polish, legendcols(2)
* 完整可运行脚本见 examples/demo_v310_editorial.do 与 examples/demo_v320_empirical_polish.do
```

#### D. 多子图拼接 `graph combine`（核心规则：**每个子图须在拼接前先 `polish`**）

`graph combine` 合并子图时会自动**原样保留各子图在拼接前已锁定的图例居中宽度（`specified_textwidth16`）、`noticks` 间距和混排字体**；反之，若未经润色就直接拼图，在合并后的主图上调用 `figset, polish` 仅作用于外层总标题，无法穿透修正已嵌入的子图。推荐写法（与 `help figset` 一致）：

```stata
sysuse auto, clear
figset
figset, style(compact) palette(classic)

* Polish each subplot BEFORE graph combine
twoway (scatter mpg weight if !foreign) (lfit mpg weight if !foreign), ///
    title("(a) Domestic") xtitle("Vehicle weight x") ytitle("Mileage y") ///
    legend(order(1 "Observed" 2 "Linear fit")) name(p1, replace)
figset, polish font(arial_times) mathitalic name(p1)

twoway (scatter mpg weight if foreign) (lfit mpg weight if foreign), ///
    title("(b) Foreign") xtitle("Vehicle weight x") ytitle("Mileage y") ///
    legend(order(1 "Observed" 2 "Linear fit")) name(p2, replace)
figset, polish font(arial_times) mathitalic name(p2)

graph combine p1 p2, cols(2) xsize(7.2) ysize(3.2) iscale(1.05) ///
    title("Subsample Comparison (N=74)") name(comb, replace)
figset, polish font(arial_times) mathitalic name(comb) ///
    export("fig_combine_en") formats("png pdf") dpi(320) replace
```

> **合图与分面实用提示**
> - **中文期刊拼图**：将上述文本替换为中文并改用 `font(simsun_times) mathitalic` 即可；事件研究、分歧柱图、5×5 热力矩阵、盒箱图与窄段外置堆叠标注示例见 [demo_acadfig.do](examples/demo_acadfig.do)、[demo_stage2_quality.do](examples/demo_stage2_quality.do)、[demo_v250_features.do](examples/demo_v250_features.do)、[demo_v260_visual_globals.do](examples/demo_v260_visual_globals.do) 与 [demo_v270_fillstyle_contrast.do](examples/demo_v270_fillstyle_contrast.do)。
> - **分面与横向长标签**：`twoway ..., by(...)` 绘图后直接执行一次 `figset polish` 即可自动格式化分面子标题；横向长中文标签图（如 `graph hbar` 或横向 `coefplot`）若需标题跨全画布居中，在绘图命令中显式加 `title("...", span)`（必要时加 `legend(..., span)`）。
> - **状态检查与还原**：随时可用 `figset query` 查看当前状态、`figset restore` 还原调用前配置，或 `figset reset` 恢复 Stata 内置默认主题。

#### E. 版心宽度与合图可读性换算参考（基于 Windows Stata 18 PDF 实测）

单靠提高 PNG 导出 DPI 只增加像素密度，不会放大图件在固定正文版宽中的实际文字尺寸。下表以 **160 毫米版心宽度与 7.0 pt 下限作为示范情景**（仅用于展示换算方法，不代表所有期刊的统一要求），对照不同画布和 `iscale()` 参数的实测 PDF 非空最小字号（换算公式：`实际字号 = 原始最小字号 × 目标版宽 / 原图宽度`）：

| 图形与参数组合 | PDF 尺寸 | PNG 像素（有效 DPI） | 原始最小字号 | 缩至 160 mm 后 |
| :--- | :---: | :---: | :---: | :---: |
| 宽幅单图（`style(wide)`） | `6.80 × 3.30 in`（`172.7 mm`） | `2176 × 1056`（`320`） | `7.70 pt`（刻度） | `7.13 pt` |
| 横排双图过大画布（`xsize(9.6) ysize(3.9) iscale(.83)`） | `9.60 × 3.90 in`（`243.8 mm`） | `2880 × 1170`（`300`） | `7.80 pt`（刻度） | `5.12 pt`（偏小） |
| **横排双图校准**（`cols(2) xsize(7.2) ysize(3.2) iscale(1.05)`） | `7.20 × 3.20 in`（`182.9 mm`） | `2304 × 1024`（`320`） | `8.10 pt`（刻度） | **`7.09 pt`** |
| **竖排双图校准**（`cols(1) xsize(6.3) ysize(5.6) iscale(0.60)`） | `6.30 × 5.60 in`（`160.0 mm`） | `2016 × 1792`（`320`） | `8.11 pt`（刻度） | **`8.11 pt`** |

> 实用建议：横排多面板缩小后若刻度字号低于目标，优先收紧 `xsize()` / 适度调高 `iscale()`、去除重复图例，或改用 `cols(1)` 纵向分行排布。

#### F. “对象 × 输出格式”字体支持与 PDF 嵌入实测矩阵（Windows Stata 18.0，`font(simsun_times) mathitalic`）

位图渲染效果不能直接推断矢量文件的字体嵌入状态。下表由隔离测试直接解析导出 PDF 字体字典与内容流、SVG 样式表及重开 `.gph` 得出：

| 图形文字对象 | `polish` 改写 | PNG | PDF 实际字体与嵌入 | SVG | 重开 `.gph` |
| :--- | :---: | :--- | :--- | :--- | :--- |
| 标题、副标题、`by()` 分面子标题、轴标题、色条 `ztitle`、`text()` 注释、图例、脚注 | **默认改写** | 宋体 + Times 混排（含单字母斜体；`2010–2023` 无宽缝） | 中文：`HPDF*+SimSun`（**已嵌入 `/FontFile2`**）；ASCII 西文/数字：`Times-Roman/Bold/Italic`（Base-14 Type1，**未嵌入**）；`τ`/`×`/`−` 等非 WinAnsi 符号会回退至系统字体，若改用 `enfont("Georgia")` 则完整嵌入 TrueType 子集 | 完整保留 UTF-8 中文、破折号、希腊字母、`SimSun`/`Times New Roman`/斜体、`#F4F6F9` 灰条与矢量 `fill-opacity`（不嵌入，依赖阅读器字体） | 完整保留混排 SMCL 标签，可继续编辑 |
| 分类轴 `over()` 与自定义非 ASCII 刻度 | **按需改写**<br>（`fontscope(labels)`） | 默认为系统回退；启用 `fontscope(labels)` 后转为宋体 + Times | 默认下中文落入 `HPDF*+DengXian`；启用 `fontscope(labels)` 后全部统一为 `HPDF*+SimSun`（**已嵌入**），且实测左轴脊线零漂移、`hbar` 柱心坐标不变 | 默认 `'Helvetica'`；启用 `fontscope(labels)` 后显式写宋体/西文 | 启用后随 LiveGPH 完整保留 |
| 纯数字刻度、`blabel()`、`mlabel()` | 否（保留原状） | 无衬线数字 | `Helvetica`（Base-14 Type1，**未嵌入**） | `'Helvetica'` | 保留原状 |
| `graph combine` 内嵌子图 | 拼图前子图各自改写 | 完整保留子图混排结果 | 与单图一致；若子图未先润色，`polish` 与 `check` 均只读提示 | 与单图一致 | 完整保留，外层与子图均可再编辑 |

#### G. 新旧接口对照、跨会话复开、五套预设、第三方互操作与只读诊断 (`v3.2.0`)

1. **新旧写法等价对照与状态继承**：子命令与既有 `figset, ...` 共用同一内核，产生完全等价的主题、图形与导出文件：

| 场景 | 既有完整选项写法（持续兼容） | 子命令写法（需完整拼写） | 状态继承与阶段边界 |
| :--- | :--- | :--- | :--- |
| 绘前全局配置 | `figset, style(wide) palette(classic) font(simsun_times)` | `figset set, style(wide) palette(classic) font(simsun_times)` | 更新主题与 `$FIGSET_*`（支持 `fontscope()`）；拒绝 `polish`/`export()` |
| 内存图润色 | `figset, polish name(g1) legendcols(2) fontscope(labels)` | `figset polish g1, legendcols(2) fontscope(labels)` | 仅编辑目标图，不改绘前主题；拒绝 `style()`/`export()` |
| 原子导出 | `figset, name(g1) export("fig1") formats(png pdf gph) dpi(320) replace` | `figset export g1 using "fig1", formats(png pdf gph) dpi(320) replace` | 省略 `formats()`/`dpi()` 时继承会话默认，支持可选 `bundlescheme` |
| 跨会话重开 `.gph` | — | `figset use "fig1.gph", name(g1) replace` | 自动识别 `.gph` 头部动态主题 `_af6_*` 并在缓存缺失时重建，杜绝 `s2color` 退化 |
| 会话维护 | `figset, query` / `restore` / `reset` / `clearcache` | `figset query` / `restore` / `reset` / `clearcache` | 互斥执行；不接受多余位置参数或选项 |
| 只读查询与诊断 | — | `figset colors` / `figset check [g1] [using "fig1"]` | 严格只读：不改图、不写设备字体、不改主题与 `e()`、不写目标文件 |

2. **可选场景预设 (`preset()`)**：支持在 `figset, preset(...)` 或 `figset set, preset(...)` 中调用，每次自动打印完整展开配置，不修改持久化设备字体，且同次显式传入的任何选项始终优先覆盖预设值：

| 预设名 | `style` | `palette` / `barstyle` | `markstyle` / `fillstyle` | `font` / `mathitalic` | 默认导出 |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `journal` | `default` | `classic` / `categorical` | `jewel` / `default` | `arial_times` / 开 | `"png pdf"` @ `450` |
| `journal_cn` | `wide` | `classic` / `categorical` | `jewel` / `default` | `simsun_times` / 开（默认 `fontscope(labels)`） | `"png pdf gph"` @ `320` |
| `slides` | `slides` | `classic` / `categorical` | `jewel` / `default` | `arial_times` / 关 | `"png pdf"` @ `300` |
| `print` | `default` | `mono` / `ladder` | `clean` / `default` | `default` / 关 | `"png pdf"` @ `450` |
| `contrast` | `default` | `classic` / `categorical` | `contrast` / `contrast` | `default` / 关 | `"png pdf"` @ `450` |

3. **只读出版诊断 (`figset check`)**：

```stata
figset set, preset(journal_cn)
twoway (scatter price mpg if !foreign) (scatter price mpg if foreign), ///
    title("单图核查示例") legend(order(1 "国产车" 2 "进口车")) name(g1, replace)
figset polish g1, legendcols(2) fontscope(labels)
figset export g1 using "out/fig1", replace
figset check g1 using "out/fig1", printwidth(160) minfontsize(7)
```

诊断输出严格分四块展示：

1. **内存图属性与双口径灰度巡检**：汇报声明尺寸、图例状态、竖向/横向柱图（`bargraph_g` 与 `hbargraph_g`）实际填充的 Rec.601 灰度差（`< 15`）与 CIE `L*` 明度差（`< 8`）双口径巡检（任一不达标即告警 `bar_grayscale_collision`）及 `combinegraph_g` 未润色子图巡检。
2. **导出文件只读核验**：跨平台纯 Mata 解析 PNG `IHDR`/`pHYs`/有效 DPI、PDF `MediaBox` 与兼容紧凑字典的嵌入/未嵌入字体清单、GPH `LiveGPH` 头；Windows 下可选调用临时 `.NET DeflateStream` 脚本分离正文与上下标字号并溯源对象、识别汉字级字体分裂（排除 Base-14 符号回退）及检测 `MediaBox` 四边文字裁切。
3. **指定版宽缩放估算**：按用户传入的 `printwidth()` 毫米与 `minfontsize()` pt 换算成图字号；当 `scale_factor > 1.02` 时显式提示 `[UPSCALING]` 放大情景。
4. **未检查项如实汇总**：缺文件或平台缺少内容流解析能力时明确列出 `unchecked_items` 并返回 `r(status) == "unchecked"`（有告警时返回 `"warn"`），绝不伪装通过。

4. **第三方社区命令配色互操作指南（零运行依赖，可选独立验证）**：

| 常见外部绘图包 | 与 `acadfig` 配色协作方式 | 说明 |
| :--- | :--- | :--- |
| `coefplot` | 直接绘制，自动继承当前活跃调色板 | 中文系数标签建议配合 `figset polish, fontscope(labels)` 统一为宋体 |
| `binscatter2` | 先 `figset colors, palette(classic)`，传 `colors("`r(c1)'" "`r(c2)'" "`r(c3)'")`，绘后执行 `figset polish, fixmarkers` | 覆盖默认硬编码色（RGB 误差为 0）并一键恢复 3D 立体标记；推荐配 `legend(order(...))` 去掉 `grp=` 前缀 |
| `binsreg` | 先 `figset colors, palette(cblind)`，传 `bycolors(`""`r(c1)'""' `""`r(c2)'""' `""`r(c3)'""')`，绘后执行 `figset polish, fixmarkers` | 适配复合引号解析规则，精确命中规范 RGB 并一键恢复立体标记 |
| `binscatter` (7.02) | `binscatter y x, by(grp) savedata("tmp") replace`，再导入 `tmp.csv` 用原生 `twoway` 绘制 `x_by1/y_by1...` | 旧版 `binscatter` 拒绝 RGB 三元组参数；经原生 `twoway` 重绘可完整保留配色与 `jewel` 散点 |
| `grc1leg2` | 先逐一 `figset polish` 各子图，再 `grc1leg2 ..., legendfrom(...)`，最后对外层合图执行 `figset polish, panelstrip` | 自动适配外层共享底端图例居中、宽幅键宽与统一子图浅灰标题条 |

> **EPS 实测边界说明（Windows Stata 18.0，用例见 [tests/test_svg_eps_edges.do](tests/test_svg_eps_edges.do)）**：Stata 18 导出的 EPS 精确保留 `%%HiResBoundingBox` 物理尺寸与纯英文 ASCII 的 `Times` / `Helvetica` 字体，但 PostScript 8 位引擎会**剥离 `%` 透明度**（重叠 `twoway area` / `ci_area` 变为 100% 不透明遮挡底层）并将**中文与非 WinAnsi 符号替换为 `?`**；凡含中文或半透明填充（`jewel` / `contrast` / 置信带）的成图请优先导出 **PDF**（或 **SVG**），EPS 仅建议用于纯英文不透明线图或 `markstyle(clean)` 图件。

> **跨版本与跨平台实测范围说明**：本版本全部自动化回归测试及 PNG / PDF / SVG / EPS / LiveGPH 读回验证均在 **Windows Stata 18.0** 完成（可一键运行 [tests/run_all_tests.do](tests/run_all_tests.do)）；**Stata 16.0 / 17.0 与 macOS / Linux** 尚未开展实机回归，后续如具备环境将补充实测记录。

---

### 3. 完整选项速查表 / Options

| 选项 | 默认值与可选参数 | 适用阶段与功能说明 |
| :--- | :--- | :--- |
| `preset(name)` | 可选：`journal` \| `journal_cn`<br>`slides` \| `print` \| `contrast` | **绘前**：展开常用组合配置并打印完整参数（不修改持久化设备字体）；`contrast` 一键同时启用 `markstyle(contrast)` 与 `fillstyle(contrast)`；同次显式指定的其他选项始终优先覆盖预设。 |
| `style(name)` | 默认：`default`<br>可选：`compact` \| `wide` \| `square` \| `slides` | **绘前**：控制画幅尺寸与字号基线：`default`（`5.55×3.60`）、`compact`（`4.45×3.35`，适配拼图子面板）、`wide`（`6.80×3.30`，自动加长图例线长并扩列距）、`square`（`4.20×4.20`）与 `slides`（`7.20×4.50` 加粗投屏）。 |
| `palette(name)` | 默认：`classic`<br>`cblind` \| `forest`（别名 `oxford`） \| `arctic`<br>`sienna` \| `scarlet` \| `burgundy` \| `mono` | **绘前**：切换 8 套审计配色；自动派生浅透内芯、深化边框、纯白分割饼图及四重打印区分。 |
| `barstyle(mode)` | 彩色默认：`categorical`<br>`mono` 默认：`ladder`<br>可选：`diverging` \| `diverging_rev` | **绘前**：统一覆盖 `bar`/`hbar`/`rbar`/`twoway bar` 与 `0.18` 白色分缝：`categorical` 采用全 8 套双门槛校验柱色；`ladder` 启用深浅阶梯（`mono` 为 9 级宽域灰阶且浅柱自动加印深灰细边，彩色为 1–4 渐变）；`diverging` / `diverging_rev` 提供“改善/中性/恶化”三分类分歧色（Rec.601 差 `35.42`、`ΔL* = 11.6`，CVD `36.6 / 34.1 / 39.5`）。 |
| `spines(type)` | 默认：`open` \| 可选：`box` | **绘前**：`open` 去除上右框线，配 `#4B5563` `0.18` 坐标轴与 `#E4E8EE` `0.18` 打印安全实线水平网格；`box` 启用 `#4B5563` `0.18` 四边细框（`slides` `#374151` `0.22`）并隐藏主辅助网格。 |
| `markstyle(type)` | 默认：`jewel`<br>可选：`clean` \| `contrast` | **绘前**：`jewel`（默认）为 `%76` 轻盈半透内芯 + `%94` 细深框（`0.20` / `slides` `0.24`）；`clean` 为高亮白心（`%96`）配饱和 `0.36` 边框（`slides` `0.40`）；`contrast` 为全 8 套配色同色系强明暗对比放大标记（`ΔL* = 36.2–51.3`）。 |
| `fillstyle(type)` | 默认：`default` \| 可选：`contrast` | **绘前**：`default` 保持轻盈盒箱/面积填充（`%72` / `%20`）与 5 字符 `_af6_*` 编码；`contrast` 同步开启 8 套配色同源明暗填充——分组盒箱图（`ΔL* = 36.1–51.7`）、全实线轮廓重叠密度面积图（`ΔL* = 20.6–28.9`）以及 `figset colors` 柔对比叠加直方图令牌 `r(hist1..12)` / `r(histline1..12)`（`ΔL* = 22.7–29.7`）。 |
| `histstyle(type)` | 默认：`default` \| 可选：`crisp` | **绘前**：控制直方图与柱图边框粗细；`default` 为轻盈 `0.14`/`0.18`（`slides` `0.18`/`0.20`），`crisp` 切为极细线框（`0.10`/`0.14`），适合 50–200+ 窄箱聚束直方图。 |
| `font(name)` | 默认：`default`（Stata 原生）<br>混排：`simsun_times`（`mixed`/`cn_en`） \| `arial_times`（`sans_serif`）<br>设备：`dengxian` \| `yahei` \| `simsun` \| 任意字体名 | **字体**：`default` 保持 Stata 原生字体不变；`simsun_times` / `arial_times` 开启宋体（或 Arial）+ Times 混排，可在 `polish` 或绘前粘滞生效；`dengxian`/`yahei`/`simsun` 直接绑定 Stata 设备级字体。 |
| `cnfont()`<br>`enfont()` | 默认：`SimSun` / `Times New Roman`<br>可传入任意系统已安装字体名 | **字体**：分别自定义中文与西文/数字字体，显式指定任一项即自动开启混排拆词模式。 |
| `mathitalic`<br>`nomathitalic` | 默认关闭（粘滞开关选项） | **字体**：`mathitalic` 混排时自动将孤立单字母（`t`、`x`、`N`）及希腊字母设斜体，同时保留 `(a)–(h)` / `(A)–(H)` 加粗分图号与 `ATE`/`DID`/`CI` 等全大写缩写正体；短破折号 `–` 留在西文段、中文 `——` 留在中文段；`nomathitalic` 关闭斜体开关。 |
| `fontscope(mode)` | 默认：`titles`<br>可选：`labels` | **字体（绘前或绘后均可）**：`titles` 覆盖标题、分面子标题、轴标题、色条 `ztitle`、`text()`、图例与脚注；按需启用 `labels` 可将分类轴与自定义非 ASCII 刻度统一为中文字体，保持数字刻度原状与 `hbar` 精确坐标，失败自动回滚。 |
| `polish` | 绘后按需调用 | **绘后**：执行中文纵轴多余左留白自动回收、底端图例智能分列、宽幅线长缩放、中文图例精准居中、无刻度/分类轴间距保护、多行大画布 `combine` 外层标题/脚注字号层级校准（`min(x,y) > 4.2 in` 时生效，幂等且尊重手工 `size()`）、混排字体拆分及可选导出。 |
| `barbase` | 绘后开关选项（可单用或随 `polish` 调用） | **绘后**：将 `plotregion1` 底边距清零使 `twoway bar` / `rbar` / 直方图紧贴 X 轴（保留上左右边距）；用于 `combinegraph_g` 时仅作用于含柱图/直方图的子面板。 |
| `panelstrip`<br>`fixmarkers` | 绘后开关选项（可单用或随 `polish` 调用） | **绘后**：`panelstrip`（默认关闭）为单图或 `graph combine` / `grc1leg2` 内嵌子图添加浅冷灰通栏标题条（外层总标题保持纯白无框）；`fixmarkers` 一键为扁平单色散点（如 `binscatter2`/`binsreg`）恢复立体 `jewel`/`contrast`/`clean` 标记，并跳过非散点与无标记标注层。 |
| `autolegend`<br>`noautolegend` | `polish` 时默认自动启用图例排版 | **绘后**：`noautolegend` 在混排或导出时保留手工设定的 `legend(cols(...) ...)` 行列排列；单独调用 `autolegend` 则仅排版图例不改动字体与轴间距。 |
| `legendcols(#)`<br>`legendpos(pos)` | 整型列数 / 方位名（`bottom`/`top`/`right`/`left` 或 `1–12` 钟点数字） | **绘后**：强行指定图例列数或图例位置（`cols >= 4` 时自动紧凑排列），并继续保留宽度修正与中文居中。 |
| `title()`<br>`xtitle()` \| `ytitle()` | 默认沿用原图标题<br>支持单行或多引号多行字符串 | **绘后**：无需重跑绘图命令，直接在内存中替换主标题或坐标轴标题（写回失败自动回滚原文并中止导出）。 |
| `xsize(#)` \| `ysize(#)`<br>`name(gname)` | 默认沿用当前尺寸与当前激活图<br>可传英寸数值或内存中图名 | **绘后**：临时微调输出宽高（英寸），或指定对内存中非当前活跃图形执行排版与导出（孤立传入 `name()` 将报 `r(198)`）。 |
| `exportformats()`<br>`exportdpi(#)` | 默认：`"png pdf"` @ `450` DPI<br>格式：`png` \| `pdf` \| `svg` \| `eps` \| `gph` | **绘前/会话**：显式设置后续 `export()` 的默认格式与 DPI（如 `exportformats("png pdf gph") exportdpi(320)`）；单次 `formats()`/`dpi()` 优先且不反写默认值；无参 `figset` / `reset` / `restore` 还原出厂默认。 |
| `export(stem)`<br>`formats()` \| `dpi(#)`<br>`bundlescheme` | 继承会话默认（出厂 `"png pdf"` @ `450`）<br>格式：`png` \| `pdf` \| `svg` \| `eps` \| `gph` | **导出**：自动剔除后缀（含 `.gph`）并去重格式，通过同目录临时文件原子导出与校验（失败回滚；`gph` 走 `graph save`，位图/矢量走 `graph export`）；附加 `bundlescheme` 可随 `.gph` 复制当前动态主题文件便于独立分发。PNG 像素宽按 `round(声明图宽 × DPI)` 计算并在写入前校验 `8..16000` 像素范围（反映声明宽度下的**有效 DPI**；PNG 文件内 `pHYs` 元数据保持 Stata 默认约 96 DPI，矢量 PDF 保持声明物理尺寸）。 |
| `figset use` | `"file.gph"`<br>`name()` \| `replace` \| `nodraw` | **跨会话复开**：读取 `.gph` 头部的动态主题名（`_af6_*`），若当前缓存缺失则自动重建再调用 `graph use`（兼容 `name(g1) replace` 与 `name(g1, replace)`），防止跨会话打开退化为 `s2color`。 |
| `figset colors` | 可选 `palette()` / `barstyle()`<br>`markstyle()` / `fillstyle()` | **只读查询**：统一数据源查询任意主题的 1–12 基础色 `r(c#)`、柱体 `r(bar#)`、盒箱 `r(box#)`/`r(boxline#)`、面积 `r(area#)`/`r(arealine#)`、叠加直方图 `r(hist#)`/`r(histline#)`、置信带 `r(ci#)`/`r(ci_area)`、标记 `r(mfill#)`/`r(mrim#)`、中性语义色（`r(shade)`/`r(refline)`/`r(baseline)`/`r(ink)`/`r(muted_text)`）及即用宏（`r(hist_baropt)`/`r(ci_capopt)`/`r(ci2_capopt)`），不修改任何会话状态或图形。 |
| `figset check` | `[grname] [using "stem"]`<br>`printwidth(160)` \| `minfontsize(7)` | **只读诊断**：分四块汇报内存图声明值、竖/横柱图灰度差、`twoway bar`/`rbar` 贴零轴状态（`r(bar_base_gap)`）与未润色合图子图、PNG/PDF/GPH 文件读回（Windows 可选解析正文与上下标字号分离、对象溯源、汉字级字体分裂及 `MediaBox` 四边裁切）、指定版宽缩放与放大提示及未检查项；绝不改图、不写设备或覆盖文件。 |
| `replace` / `noreplace`<br>`strict` | 覆盖与严格失败开关 | **导出/校验**：`replace` 显式允许覆盖，`noreplace` 遇已存在目标直接报错保护旧文件（过渡期省略二者保持兼容并提示）；`strict` 将自动优化或灰度预览失败提升为非零错误并阻断导出。 |
| `bwcheck` | 默认关闭（开关选项，需含 `png`） | **导出**：Windows 下随 PNG 导出用每次调用独立的临时脚本生成 `<stem>_bw.png` 感知亮度灰度图（`0.299R + 0.587G + 0.114B`）；缺 PNG 或非 Windows 明确报告跳过，失败绝不冒用旧文件。 |
| `query` / `reset`<br>`restore` / `clearcache` | 无附加参数（互斥会话命令） | **会话**：`query` 只读查看状态；`reset` 恢复 Stata 内置主题与出厂全局变量（不覆写未修改的设备字体）；`restore` 还原调用 `figset` 前保存的原主题、缓存路径与已改设备字体；`clearcache` 清理本包版本化缓存目录内的方案文件。 |

> **也可不经过 `figset` 直接使用标准主题语法**：`set scheme acadfig` 或 `twoway ..., scheme(acadfig)`（即刻享有 `classic` 配色、`jewel` 立体散点、`notickgap 1.65` 与底端居中图例）。

---

## 五、仓库目录结构 / Repository Structure

```text
acadfig-stata/
├── stata.toc                        # Stata net install 包目录索引
├── acadfig.pkg                      # Stata net install 文件清单（v3.2.0）
├── install_local.do                 # 合作者解压后离线一键安装脚本
├── README.md                        # 中文使用、对比与设计指南（本文件）
├── README_EN.md                     # 面向国际用户的完整英文指南
├── CHANGELOG.md                     # v2.0.0–v3.2.0 版本变更日志
├── LICENSE                          # MIT License (Copyright (c) 2026 probmetrics)
├── .gitignore
├── a/
│   └── acadfig.sthlp                # help acadfig 主包交互式帮助卡片
├── f/
│   ├── figset.ado                   # figset 主程序（v3.2.0）
│   └── figset.sthlp                 # help figset 完整帮助手册
├── s/
│   └── scheme-acadfig.scheme        # 默认出版级图形主题文件（v3.2.0）
├── examples/
│   ├── demo_acadfig.do              # 开箱入门、拼图工作流与只读核查演示脚本
│   ├── demo_stage2_quality.do       # 分歧柱图、极小占比外置标注与版心合图校准示例
│   ├── demo_v250_features.do        # 二维等高/5×5热力矩阵、盒箱图、清晰标注与跨会话复开示例
│   ├── demo_v260_visual_globals.do  # 强明暗标记、子图浅灰通栏标题条与扁平散点恢复立体标记示例
│   ├── demo_v270_fillstyle_contrast.do # 分组盒箱图、全实线重叠密度与柔对比叠加直方图示例
│   ├── demo_v310_editorial.do       # 纵向白缝堆叠柱图与动态事件研究双子图示例
│   ├── demo_v320_empirical_polish.do # 无底色纯 rcap 区间、2×2 合图外框字号校准、barbase 群聚直方图与中文分类堆叠柱示例
│   └── render_showcase_boards.do    # 全 8 套配色三段式 20 图纯模拟看板生成脚本（Mata）
├── tests/                           # 零外部依赖隔离回归套件（总控 run_all_tests.do + 调色板/文本/SVG-EPS/出版质量/性能/第三方互操作核验）
└── figures/                         # README 基准对比、视觉深化示例与全 8 主题三段式高清看板
```

---

## 六、致谢与参考 / Acknowledgments

本项目在设计、实现与验证过程中深受以下开源工作与可视化标准体系的启发，特此致谢：

1. **Asjad Naqvi 与 [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack)**：直接启发了本项目的无框白底美学定位、`net install` 仓库分发规范、`cblind1` 无障碍色板思路，以及用于 12 类基准测试的验证矩阵与公开测试数据集。
2. **Stata 社区绘图与主题生态先驱**：感谢 **Trenton Mize**（[`cleanplots`](https://www.trentonmize.com/software/cleanplots)）、**Daniel Bischof**（`blindschemes` / `plotplain`）以及 **Ben Jann**（`grstyle`、`palettes`、`colrspace`）在 Stata 出版级配色与样式定制上的开创性工作（底层基于 Stata 内置 `s2color` 主题体系通过 `#include s2color` 扩展实现，兼顾 `stcolor` 极简设计并支持 Stata 16.0+）。
3. **色彩科学与无障碍评价体系**：`cblind` 与全系 8 套方案的量化校核立足 **Masataka Okabe & Kei Ito** *Color Universal Design (CUD)* 原则、**Paul Tol** 科学配色指南、**W3C WCAG** 非文本图形对比度准则、**CIE $L^*a^*b^*$** 均匀色彩空间与灰度阶梯度量，以及 **Machado, Oliveira & Fernandes (2009)** 色觉缺陷仿真矩阵。
4. **科学配色与版式灵感**：感谢学术绘图美学与期刊数据可视化实践（含 *Edward Tufte* 高数据-墨水比理念及《勃艮第岩灰》等科学图表配色分享对 `burgundy` 方案的灵感启发）。

---

## 七、AcadPub Suite 学术出版工具家族 / AcadPub Suite

本项目属于 **`AcadPub Suite`** 学术写作与出版工具家族（统一采用 `acad<载体>[-<后端>]` 命名规范，`acadpub` 作为整套家族总称）：

| 成员模块 | 定位与覆盖环节 | 载体 / 引擎 |
| :--- | :--- | :--- |
| **`acadpaper`** | 学术论文排版模板（中英文期刊与工作论文） | LaTeX / LyX |
| **`acadtalk-beamer`** | 学术报告与组会演示幻灯片模板 | Beamer |
| **`acadfig-stata`**（本仓） | 实证研究出版级图表主题（`acadfig`）与 `figset` 工具包 | Stata 16.0+（零第三方依赖） |

---

## 八、引用与许可 / Citation & License

- **License**: [MIT License](LICENSE)
- **Maintainer**: `probmetrics` ([https://github.com/probmetrics/acadfig-stata](https://github.com/probmetrics/acadfig-stata))
- 若本主题或配色规范在您的论文与复现包中使用，可在致谢或复现包说明中注明 `acadfig / figset (https://github.com/probmetrics/acadfig-stata)`。
