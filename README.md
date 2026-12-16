# acadpub · 学术出版与社会科学实证绘图主题工具包 (`figset`)

**Language / 语言**: **中文文档 (`README.md`)** | **[English Documentation (README_EN.md)](README_EN.md)**

[![Stata](https://img.shields.io/badge/Stata-%3E%3D%2016.0-163E6C.svg)](#二安装方式--installation)
[![Version](https://img.shields.io/badge/Version-2.3.0-3676AC.svg)](#一核心特性--key-features)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-3E7CB1.svg)](#一核心特性--key-features)
[![License: MIT](https://img.shields.io/badge/License-MIT-A83E2B.svg)](LICENSE)

`acadpub` 是面向社会科学量化研究、经济学与多学科实证论文、数值模拟复现包（Replication Package）与学术汇报的 Stata 绘图主题与增强命令集，包含基础主题 [scheme-acadpub.scheme](s/scheme-acadpub.scheme) 与交互式控制命令 [figset.ado](f/figset.ado)。**零第三方依赖**，安装后即可在 Stata 16.0+（内置 `s2color` 兼容基线，已在 Stata 18 完成全量测试）中直接启用。

*Summary in English*: `acadpub` (`v2.3.0`) delivers a pure-white, open-spine publication Stata scheme for economics and quantitative social sciences alongside the `figset` command. All 8 audited 12-color base palettes exceed WCAG 3.0:1 non-text graphical contrast on `#FFFFFF` (lowest across all 8 sets is ~3.17, unrounded `3.168` on `arctic`), paired with default 3D translucent `jewel` scatters (`%74` fill + `%96` rim) or `clean` rings, `default`/`crisp` bar & histogram edges, `categorical`/`ladder` bars, plot-centered bottom legends with automatic `wide`/`slides` symbol scaling and CJK width compaction (`graph combine`-safe), non-destructive multi-line mixed CJK/Times typography, and atomic multi-format export with target-width effective-DPI PNG pixel sizing (PNG `pHYs` metadata remains Stata default ~96 DPI; vector PDF preserves declared physical inches).

---

## 一、核心特性 / Key Features

1. **学术期刊冷暖对偶基线（默认 `classic`）**：采用定量社会科学与实证研究期刊经典的 **深海藏蓝 `#163E6C` × 暖陶红 `#A83E2B` × 钢天蓝 `#3676AC` × 哑光石板灰 `#7E8A98`** 冷暖对偶主色，自然区分基准估计与对照/稳健性序列，并扩展至 12–15 组高对比序列。
2. **立体宝石散点 (`jewel`) 与细腻边框控制 (`histstyle`)**：全部 8 套主题默认采用 **宝石立体散点 (`markstyle(jewel)`)**（`%74` 浅透内芯 + `%96` 深化外框、`0.35` 线宽），同时保留白底空心 (`clean`) 切换；直方图支持常规 `default` 边框与细线 `crisp` 模式（适配高密度分箱聚束图）；饼图配备纯白无外晕分割线（`alignstroke center` + `pieline white`）；柱图支持 `categorical`（彩色方案默认，全图型组色一致）与 `ladder`（`mono` 默认 9 级连续灰阶，彩色方案亦可显式指定 1–4 渐变）。
3. **黑白打印与色觉友好四重正交区分**：每条曲线同步绑定独立 **色相 + 线型 + 线宽 + 空/实心几何标记**，8 套基础配色 1–12 序列相对纯白画布的最小对比度全组最低约为 `3.17`（未舍入 `3.168`，均高于 WCAG 非文本 `3.0:1` 门槛）；`classic`/`arctic`/`sienna`/`scarlet`/`burgundy`/`mono` 在核心 1–4 序列同时保持灰度明度阶差 `min ΔL* >= 6.71`，`cblind` 在核心 1–4 序列的 Machado 色觉模拟最小色差为 `19.79`–`37.35`（1–12 序列降至 `1.65`–`5.31`，详见下表与 [tests/audit_palettes.do](tests/audit_palettes.do)）；Windows 下支持 `bwcheck` 输出灰度打印核验图。
4. **底端居中智能图例与 `graph combine` 居中保持**：图例相对绘图区居中对齐（`legend_span no`）且去边框。`figset, polish` 自动完成多项排版优化：按项数与中英文视觉长度智能选择列数；识别 `style(wide)` / `style(slides)` 并按比例自动拉长图例线型符号与列距；计算精准标签宽写入 `specified_textwidth16`，彻底消除 Stata 按 UTF-8 字节估算汉字导致的右侧隐形留白与左偏现象——先对各子图执行 `figset, polish` 再 `graph combine`，各分图图例居中可在拼图中自动完整保留。
5. **非侵入式字体与多行混排策略**：默认调用、安装自检与混排模式均**不修改用户的持久化 `graph set` 设备字体**；投稿中文或双语期刊时，可开启 `font(simsun_times) mathitalic`（亦提供 `font(arial_times)` 及任意 `cnfont()` / `enfont()` 组合），通过图内 SMCL 将单行或多行标题、注释、坐标轴标题与图例拆分为 **宋体（中文）+ Times New Roman（英文/数字/希腊字母）+ 孤立变量斜体**，同时保留空行、上下标、作者手工强调（`{bf:}`/`{it:}`/`{ul:}`）、`(a)–(h)` 加粗分图号与 `ATE`/`DID` 等全大写缩写正体；写回失败自动回滚原文。
6. **20 类图型三段式基准验证（零私有数据依赖）**：基于 [stata-schemepack](https://github.com/asjadnaqvi/stata-schemepack) 12 类基准图型（Part 1 & Part 2）扩展纳入 8 类常见定量实证与政策评估高级图型（Part 3：分布聚束图、双组中位直方图、正负误差柱、设定对照柱、事件研究、多维系数误差棒、敏感性阶梯界、分组折线 CI）。配套全模拟数据脚本 [examples/render_showcase_boards.do](examples/render_showcase_boards.do) 全程由 Mata 向量化生成确定性模拟数据，不依赖任何私有论文数据。

---

## 二、安装方式 / Installation

### 方式 1：从 GitHub 一键在线安装（推荐）

在 Stata 命令窗口执行：

```stata
net install acadpub, from("https://raw.githubusercontent.com/probmetrics/stata-acadpub/main") replace
```

如需更新至最新版本，再次执行上述命令并保留 `replace` 即可。

---

### 方式 2：离线包安装（分享给合作者或离线环境）

解压对应版本发布压缩包（或克隆仓库）后，在 Stata 中执行以下任一方式：

```stata
* 方法 A：切换至解压目录运行一键安装脚本
cd "D:/解压路径/stata-acadpub"
do install_local.do

* 方法 B：直接指定本地路径安装到 PLUS 目录
net install acadpub, from("D:/解压路径/stata-acadpub") replace
```

---

### 方式 3：嵌入复现包随包运行（Coauthor-Safe）

若不希望修改合作者或审稿人机器上的全局 `PLUS` 目录，可将仓库下的 `a/`、`f/`、`s/` 目录放入复现包子目录（如 `code/stata-acadpub/`），在主 `do` 文件开头加入：

```stata
adopath ++ "code/stata-acadpub"
figset
```

安装或加载完成后，可运行以下命令自检：

```stata
help figset
help acadpub
figset, query
```

---

## 三、对比预览与全量 8 套主题三段式展示 / Visual Gallery

### 1. 原生主题对比与中英混排居中效果（`stcolor` vs. `acadpub v2.3`）

| Stata 原生 `stcolor` vs. `acadpub`（散点 / 柱图 / 箱图 / 置信带） | 宋体 + Times New Roman + `mathitalic` @ 450 DPI（图例精确居中） |
| :---: | :---: |
| ![Stata原生stcolor与acadpub对比](figures/preview_before_after.png) | ![中英混排导出示例](figures/preview_mixed_polish.png) |

---

### 2. 全量 8 套主题 × 20 类代表图型（三段式独立高清展板）

每套主题均拆分为三幅独立清晰展板（Part 1–2 来自 `stata-schemepack` 12 类基准测试；Part 3 来自 `examples/render_showcase_boards.do` 纯 Mata 模拟的 8 类实证量化代表图与中英混排）：
- **Part 1/3（6 图，`2800×1687 px`）**：`1. Scatter (jewel default)` / `2. Line (12 groups)` / `3. Scatter + Labels` / `4. By Graphs (2x2)` / `5. Confidence Bands` / `6. Range Plot`
- **Part 2/3（6 图，`2800×1687 px`）**：`7. Histogram` / `8. Density Area` / `9. Box` / `10. Bar` / `11. Hbar Stacked (%)` / `12. Pie`
- **Part 3/3（8 图，`3200×1812 px`）**：`13. Bunching Histogram + Fit` / `14. Overlaid Histograms + Medians` / `15. Signed Bar + CI` / `16. Specification Bars + CI` / `17. Event Study` / `18. Paired Coefficient Error Bars` / `19. Sensitivity Bounds` / `20. Grouped Line + CI`

#### 01/8 `classic` — 深海藏蓝 × 暖陶红 × 钢天蓝 × 哑光石板灰（默认基线）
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

#### 06/8 `scarlet` — 正漆朱红 × 冷钢蓝 × 炭墨黑 × 锡灰（极简社论）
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

### 3. 全 8 套主题量化审计指标（基于 `f/figset.ado` 实际基础 RGB 复算，复算脚本见 [tests/audit_palettes.do](tests/audit_palettes.do)）

| 代号 | 主题定位 | 核心色脉（序列 1–4） | 1–12 基础色白底最小对比度<br>`minCR`（未舍入 3 位） | 1–4 核心色最小明度差<br>`min ΔL*` | 1–4 核心色色觉模拟最小色差<br>`ΔE76 (D / P / T)` | 1–12 全序列色觉模拟最小色差<br>`ΔE76 (D / P / T)` |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **`classic`**（默认） | 经典学术基线 | **深海藏蓝 × 暖陶红 × 钢天蓝 × 石板灰** | `3.514` | `6.78` | `22.13 / 22.71 / 23.19` | `3.19 / 6.17 / 8.05` |
| **`cblind`** | 高区分色觉友好 | **深钴蓝 × 亮橘橙 × 翠绿青 × 深炭灰** | `3.421` | `3.56` | `37.30 / 37.35 / 19.79` | `1.65 / 5.31 / 5.10` |
| **`forest`** | 森松铜金 | **深松绿 × 复古铜金 × 皇室钴蓝 × 冷石灰** | `3.704` | `0.81` | `28.00 / 28.33 / 11.73` | `3.29 / 1.83 / 5.33` |
| **`arctic`** | 极地冰川 | **极川青蓝 × 深石板灰 × 绯红珊瑚 × 银霜** | `3.168`（约 `3.17`） | `7.46` | `20.15 / 13.31 / 23.96` | `4.35 / 3.38 / 6.42` |
| **`sienna`** | 暖陶琥珀 | **焦赭赤陶 × 暖石灰 × 石油深青 × 浓咖褐** | `3.311` | `8.18` | `28.21 / 21.24 / 32.32` | `3.20 / 3.05 / 6.42` |
| **`scarlet`** | 朱绯墨黑 | **正漆朱红 × 冷钢蓝 × 炭墨黑 × 锡灰** | `3.314` | `6.71` | `27.52 / 22.91 / 26.33` | `4.04 / 3.82 / 4.03` |
| **`burgundy`** | 勃艮第紫灰 | **勃艮第酒红 × 雾岩灰 × 梅子紫 × 深梅黑** | `3.236` | `7.58` | `20.55 / 11.30 / 18.79` | `3.57 / 2.12 / 3.85` |
| **`mono`** | 黑白灰阶 | **曜石黑至银灰交错序列** | `3.587` | `11.15` | `11.17 / 11.14 / 11.21` | `2.15 / 1.99 / 2.09` |

> 注：上表针对**不透明基础色**（线条与标记主色），采用 W3C WCAG 2.2 相对亮度、IEC sRGB 转 D65 CIELAB 以及 Machado (2009) 强度 100 仿真矩阵（线性 RGB 变换 → 截断 `[0,1]` → sRGB 8 位量化 → D65 CIELAB 欧氏距离 `ΔE76`）计算；`cblind` 1–12 序列最近色对分别为 `5-10`（D）、`2-6`（P）、`1-11`（T）。**渲染阶段提示**：半透明柱体（`%86`）与置信带（`%35`）叠加白底后的最终对比度与灰度需单独核验（`tests/audit_palettes.do` 同步输出合成填充指标，不可用基础色结果替代）；2–4 组数据建议优先使用核心色，更多序列应叠加不同线型、标记或直接标签；色觉模拟不能替代真实读者测试。

---

## 四、语法总览、主程序与 `polish` 配合工作流及完整选项说明

### 1. 命令语法与两阶段状态规则

完整命令语法（与 Stata 内置 `help figset` 完全一致）：

```stata
figset [, pre_plot_options font_options post_plot_options session_options]
```

`figset` 严格区分 **“绘前配置”** 与 **“绘后润色导出（`polish`）”** 两个阶段：

1. **绘前设置阶段**：`figset [, pre_plot_options]` 修改当前 Stata 图形主题（`acadpub` 或在 `c(tmpdir)` 自动生成的缓存子主题 `_ap5_*`）及全局会话变量 `$FIGSET_*`，**只作用于之后新绘制的图形**（不会改变内存里已画好的旧图配色）。
2. **标准 Stata 绘图**：正常执行 `twoway`、`histogram`、`graph bar/hbar/box/pie`、`coefplot`、`binscatter` 等命令。
3. **绘后润色与导出阶段**：执行 `figset, polish [font_options export(...)]` 对内存中的当前图（或 `name()` 指定图）依次完成五个步骤：
   - ① 若传入 `xsize()`/`ysize()` 或 `title()`/`xtitle()`/`ytitle()`，先就地更新尺寸与标题文本；
   - ② 除非显式传入 `noautolegend`，按字符视觉宽与当前方案自适应底端图例列数（`wide` 自动按 `1.60x` 拉长符号线，`slides` 按 `1.12x`），调用 `.legend.repositionkeys` 后再将精确 `specified_textwidth16` 写回含中文标签，消除中文图例右侧虚高留白并严格居中；
   - ③ 为条形/箱线分类轴以及 `twoway ..., xlabel(..., noticks)` 轴补全 `textgap(1.65)` 防贴边保护；
   - ④ 仅在图例宽度锁死**之后**，按需执行中英/数学混排拆词（`{fontface ...}` 与 `{it:...}`），故不会破坏图例居中；
   - ⑤ 若传入 `export()`，按精确像素宽度 `round(图宽 * DPI)` 同步导出多种格式（Windows 下含 `png` 时支持 `bwcheck`）。

> **语法与状态持久化注意点**：
> - **完整拼写选项**：`figset` 全部选项在主程序中使用完整名称定义，调用时须写出全称（例如 `figset, palette(cblind)` 和 `figset, polish`，不可简写为 `pal()` 或 `pol`）。
> - **空参数调用 vs 局部更新**：不带任何选项运行 `figset` 会**全面还原默认出厂基线**（关闭混排与 `mathitalic`）；若仅传入部分绘前选项（如 `figset, palette(cblind)`），则会**保留**此前已设定的字体、`style`、`spines`、`markstyle`、`histstyle`。例外规则：未显式指定 `barstyle()` 时，切换到 `palette(mono)` 会自动将 `barstyle` 切为 `ladder`，切回其他彩色方案时自动恢复 `categorical`。
> - **混排字体粘滞**：若在绘前先执行了 `figset, font(simsun_times) mathitalic`（或 `font(arial_times) mathitalic`），后续每画完一张图直接运行 `figset, polish` 即可自动应用对应混排与数学斜体，无需重复写字体参数；退出混排模式可调用无参 `figset`、`figset, font(default)` 或 `figset, reset`。
> - **不会破坏估计结果**：`figset` 全程不调用 `discard`，已跑出的回归估计 `e()` 与内存中其他命名图形均不受影响；命令为 `rclass`，执行结果与对象统计通过 `r()` 结构化返回。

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

graph combine p1 p2, cols(2) xsize(9.6) ysize(4.0) iscale(0.68) ///
    title("Subsample Comparison (N=74)") name(comb, replace)
figset, polish font(arial_times) mathitalic name(comb) ///
    export("fig_combine_en") formats("png pdf") dpi(450)
```

> 中文期刊拼图只需将上述 `title` / `xtitle` / `ytitle` / `legend` 替换为中文并改用 `font(simsun_times) mathitalic`（完整事件研究、双轴直方图与拼图中文示例脚本见 [examples/demo_acadpub.do](examples/demo_acadpub.do)）。对于 `twoway ..., by(...)` 分面图，直接绘图后运行一次 `figset, polish` 即可；随时可用 `figset, query` 查看状态或 `figset, reset` 恢复 Stata 默认主题。

---

### 3. 完整选项速查表 / Options

| 选项 | 默认值与可选参数 | 适用阶段与功能说明 |
| :--- | :--- | :--- |
| `style(name)` | 默认：`default`<br>可选：`compact` \| `wide` \| `square` \| `slides` | **绘前**：控制画幅尺寸与字号基线：`default`（`5.55×3.60`）、`compact`（`4.45×3.35`，适配拼图子面板）、`wide`（`6.80×3.30`，自动加长图例线长并扩列距）、`square`（`4.20×4.20`）与 `slides`（`7.20×4.50` 加粗投屏）。 |
| `palette(name)` | 默认：`classic`<br>`cblind` \| `forest`（别名 `oxford`） \| `arctic`<br>`sienna` \| `scarlet` \| `burgundy` \| `mono` | **绘前**：切换 8 套审计配色；自动派生浅透内芯、深化边框、纯白分割饼图及四重打印区分。 |
| `barstyle(mode)` | 彩色默认：`categorical`<br>`mono` 默认：`ladder`<br>（彩色亦可显式传 `ladder`） | **绘前**：`categorical` 保持全图型组色一致；`ladder` 启用由深到浅渐变阶梯（`mono` 为 9 级连续灰阶循环，彩色方案仅对 1–4 组施加渐变、5–15 组回归分类色）。 |
| `spines(type)` | 默认：`open` \| 可选：`box` | **绘前**：`open` 去除上右框线并配 `#EAECEF` 淡实线水平网格；`box` 启用四边细框并隐藏主辅助网格。 |
| `markstyle(type)` | 默认：`jewel` \| 可选：`clean` | **绘前**：`jewel`（默认）为 `%74` 半透内芯 + `%96` 深色 `0.35` 边框立体散点；`clean` 为高亮白心（`"255 255 255%96"`）配高饱和 `0.44` 边框。 |
| `histstyle(type)` | 默认：`default` \| 可选：`crisp` | **绘前**：控制直方图与柱图边框粗细；`default` 为 `0.40`/`0.28`，`crisp` 切为极细线框（`0.12`/`0.14`），适合 50–200+ 窄箱聚束直方图。 |
| `font(name)` | 默认：`default`（Stata 原生）<br>混排：`simsun_times`（`mixed`/`cn_en`） \| `arial_times`（`sans_serif`）<br>设备：`dengxian` \| `yahei` \| `simsun` \| 任意字体名 | **字体**：`default` 保持 Stata 原生字体不变；`simsun_times` / `arial_times` 开启宋体（或 Arial）+ Times 混排，可在 `polish` 或绘前粘滞生效；`dengxian`/`yahei`/`simsun` 直接绑定 Stata 设备级字体。 |
| `cnfont()`<br>`enfont()` | 默认：`SimSun` / `Times New Roman`<br>可传入任意系统已安装字体名 | **字体**：分别自定义中文与西文/数字字体，显式指定任一项即自动开启混排拆词模式。 |
| `mathitalic`<br>`nomathitalic` | 默认关闭（粘滞开关选项） | **字体**：`mathitalic` 混排时自动将孤立单字母（`t`、`x`、`N`）及希腊字母设斜体，同时保留 `(a)–(h)` 加粗分图号与 `ATE`/`DID`/`CI` 等全大写缩写正体；`nomathitalic` 关闭斜体开关。 |
| `polish` | 绘后按需调用 | **绘后**：执行底端图例智能分列、宽幅线长缩放、中文图例精准居中、无刻度/分类轴间距保护、混排字体拆分及可选导出。 |
| `autolegend`<br>`noautolegend` | `polish` 时默认自动启用图例排版 | **绘后**：`noautolegend` 在混排或导出时保留手工设定的 `legend(cols(...) ...)` 行列排列；单独调用 `autolegend` 则仅排版图例不改动字体与轴间距。 |
| `legendcols(#)`<br>`legendpos(pos)` | 整型列数 / 方位名（`bottom`/`top`/`right`/`left` 或 `1–12` 钟点数字） | **绘后**：强行指定图例列数或图例位置（`cols >= 4` 时自动紧凑排列），并继续保留宽度修正与中文居中。 |
| `title()`<br>`xtitle()` \| `ytitle()` | 默认沿用原图标题<br>支持单行或多引号多行字符串 | **绘后**：无需重跑绘图命令，直接在内存中替换主标题或坐标轴标题（写回失败自动回滚原文并中止导出）。 |
| `xsize(#)` \| `ysize(#)`<br>`name(gname)` | 默认沿用当前尺寸与当前激活图<br>可传英寸数值或内存中图名 | **绘后**：临时微调输出宽高（英寸），或指定对内存中非当前活跃图形执行排版与导出（孤立传入 `name()` 将报 `r(198)`）。 |
| `export(stem)`<br>`formats()` \| `dpi(#)` | 默认：`"png pdf"` @ `450` DPI<br>格式：`png` \| `pdf` \| `svg` \| `eps` | **导出**：自动剔除后缀并去重格式，通过同目录临时文件原子导出（失败回滚）。PNG 像素宽按 `round(声明图宽 × DPI)` 计算并在写入前校验 `8..16000` 像素范围（反映声明宽度下的**有效 DPI**；PNG 文件内 `pHYs` 元数据保持 Stata 默认约 96 DPI，矢量 PDF 保持声明物理尺寸）。 |
| `replace` / `noreplace`<br>`strict` | 覆盖与严格失败开关 | **导出/校验**：`replace` 显式允许覆盖，`noreplace` 遇已存在目标直接报错保护旧文件（过渡期省略二者保持兼容并提示）；`strict` 将自动优化或灰度预览失败提升为非零错误并阻断导出。 |
| `bwcheck` | 默认关闭（开关选项，需含 `png`） | **导出**：Windows 下随 PNG 导出用每次调用独立的临时脚本生成 `<stem>_bw.png` 感知亮度灰度图（`0.299R + 0.587G + 0.114B`）；缺 PNG 或非 Windows 明确报告跳过，失败绝不冒用旧文件。 |
| `query` / `reset`<br>`restore` / `clearcache` | 无附加参数（互斥会话命令） | **会话**：`query` 只读查看状态；`reset` 恢复 Stata 内置主题与出厂全局变量（不覆写未修改的设备字体）；`restore` 还原调用 `figset` 前保存的原主题、缓存路径与已改设备字体；`clearcache` 清理本包版本化缓存目录内的方案文件。 |

> **也可不经过 `figset` 直接使用标准主题语法**：`set scheme acadpub` 或 `twoway ..., scheme(acadpub)`（即刻享有 `classic` 配色、`jewel` 立体散点、`notickgap 1.65` 与底端居中图例）。

---

## 五、仓库目录结构 / Repository Structure

```text
stata-acadpub/
├── stata.toc                        # Stata net install 包目录索引
├── acadpub.pkg                      # Stata net install 文件清单（v2.3.0）
├── install_local.do                 # 合作者解压后离线一键安装脚本
├── README.md                        # 中文使用、对比与设计指南（本文件）
├── README_EN.md                     # 面向国际用户的完整英文指南
├── LICENSE                          # MIT License (Copyright (c) 2026 probmetrics)
├── .gitignore
├── a/
│   └── acadpub.sthlp                # help acadpub 主包交互式帮助卡片
├── f/
│   ├── figset.ado                   # figset 主程序（v2.3.0）
│   └── figset.sthlp                 # help figset 完整帮助手册
├── s/
│   └── scheme-acadpub.scheme        # 默认出版级图形主题文件（v2.3.0）
├── examples/
│   ├── demo_acadpub.do              # 开箱入门与拼图工作流演示脚本
│   └── render_showcase_boards.do    # 全 8 套配色三段式 20 图纯模拟看板生成脚本（Mata）
└── figures/                         # README 基准对比与全 8 主题三段式高清看板
```

---

## 六、致谢与参考 / Acknowledgments

本项目在设计、实现与验证过程中深受以下开源工作与可视化标准体系的启发，特此致谢：

1. **Asjad Naqvi 与 [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack)**：直接启发了本项目的无框白底美学定位、`net install` 仓库分发规范、`cblind1` 无障碍色板思路，以及用于 12 类基准测试的验证矩阵与公开测试数据集。
2. **Stata 社区绘图与主题生态先驱**：感谢 **Trenton Mize**（[`cleanplots`](https://www.trentonmize.com/software/cleanplots)）、**Daniel Bischof**（`blindschemes` / `plotplain`）以及 **Ben Jann**（`grstyle`、`palettes`、`colrspace`）在 Stata 出版级配色与样式定制上的开创性工作（底层基于 Stata 内置 `s2color` 主题体系通过 `#include s2color` 扩展实现，兼顾 `stcolor` 极简设计并支持 Stata 16.0+）。
3. **色彩科学与无障碍评价体系**：`cblind` 与全系 8 套方案的量化校核立足 **Masataka Okabe & Kei Ito** *Color Universal Design (CUD)* 原则、**Paul Tol** 科学配色指南、**W3C WCAG** 非文本图形对比度准则、**CIE $L^*a^*b^*$** 均匀色彩空间与灰度阶梯度量，以及 **Machado, Oliveira & Fernandes (2009)** 色觉缺陷仿真矩阵。
4. **科学配色与版式灵感**：感谢学术绘图美学与期刊数据可视化实践（含 *Edward Tufte* 高数据-墨水比理念及《勃艮第岩灰》等科学图表配色分享对 `burgundy` 方案的灵感启发）。

---

## 七、引用与许可 / Citation & License

- **License**: [MIT License](LICENSE)
- **Maintainer**: `probmetrics` ([https://github.com/probmetrics/stata-acadpub](https://github.com/probmetrics/stata-acadpub))
- 若本主题或配色规范在您的论文与复现包中使用，可在致谢或复现包说明中注明 `acadpub / figset (https://github.com/probmetrics/stata-acadpub)`。
