# econpub · 经济学学术绘图主题与智能排版工具包 (`figset`)

**Language / 语言**: **中文文档 (`README.md`)** | **[English Documentation (README_EN.md)](README_EN.md)**

[![Stata](https://img.shields.io/badge/Stata-%3E%3D%2016.0%20(18%20rec.)-163E6C.svg)](#二安装方式--installation)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-3E7CB1.svg)](#一核心特性--key-features)
[![License: MIT](https://img.shields.io/badge/License-MIT-A83E2B.svg)](LICENSE)

`econpub` 是面向经济学实证研究、数值模拟复制包（Replication Package）与学术汇报的 Stata 绘图主题与增强命令集，包含基础主题 [scheme-econpub.scheme](s/scheme-econpub.scheme) 与交互式控制命令 [figset.ado](f/figset.ado)。**零第三方依赖**，安装后即可在 Stata 中直接启用。

*Summary in English*: `econpub` delivers a pure-white, open-spine publication Stata scheme alongside the `figset` helper command. All 8 curated high-distinctness 12-color palettes are quantitatively audited for WCAG sRGB graphical contrast (`>= 3.15:1`), grayscale luminance progression (`CIE L* >= 6.0`), color-vision deficiency safety (`>= 12.7`), and confidence-band contrast (`>= 3.28:1`), paired with 3D translucent marker/bar/box fills, crisp borders, white-separated pie slices, crisp solid area contours, smart bottom legend centering, non-destructive mixed CJK/Times typography, and exact-DPI dual export.

---

## 一、核心特性 / Key Features

1. **学术期刊冷暖对偶基线（默认 `classic`）**：采用实证经济学期刊经典的 **深海藏蓝 `#163E6C` × 暖陶红 `#A83E2B`** 冷暖对偶主色，自然区分基准估计与对照/稳健性序列，并扩展至 12–15 组高对比序列。
2. **立体透亮质感与白色分割饼图**：全部 8 套主题自动派生 **“浅透内芯 × 深化实线边框”**，改善散点重叠与深色箱图吞没中位线的问题；饼图配备纯白无外晕分割线（`alignstroke center` + `pieline white`）；柱图支持 `categorical`（彩色方案默认，全图型组色一致）与 `ladder`（`mono` 默认 12 级连续灰阶，彩色方案亦可显式启用）双模式。
3. **黑白打印四重正交区分**：每条曲线同步绑定独立 **色相 + 灰度 $L^*$ 阶梯 + 线型 + 空/实心几何标记**，支持通过 `bwcheck` 一键输出灰度打印核验图。
4. **居中紧凑底端图例与智能排版**：图例相对绘图区居中对齐（`legend_span no`）且去边框；`figset, polish` 按图例项数与标签字符长度自动决定 1 行（2–3 短项）、2×2（4 项）或 3–5 列（5–12 项）防裁切布局。
5. **非侵入式字体策略**：默认**保留 Stata 原生字体**；需要投稿中文或双语期刊时，可按需开启 `font(simsun_times) mathitalic`，通过 `gr_edit` 将文本拆分为 **宋体（中文）+ Times New Roman（英文/数字/希腊字母）+ 孤立变量斜体**，同时保留 `(a)–(f)` 加粗分图号与 `ATE`/`DID` 等全大写缩写正体。
6. **12 类复杂图型全量实测**：参考 [stata-schemepack](https://github.com/asjadnaqvi/stata-schemepack) 的 12 类图型基准测试集（12 组散点、12 组折线、10 组饼图、9 变量箱图/直方图/柱图/百分比堆叠条图、`lpolyci` 置信带、`rcapsym` 范围图、核密度面积图、标签散点与 `2×2` `by()` 分面图），确保全部 8 套主题开箱即用。

---

## 二、安装方式 / Installation

### 方式 1：从 GitHub 一键在线安装（推荐）

在 Stata 命令窗口执行：

```stata
net install econpub, from("https://raw.githubusercontent.com/probmetrics/stata-econpub/main") replace
```

如需更新至最新版本，再次执行上述命令并保留 `replace` 即可。

---

### 方式 2：离线包安装（分享给合作者或离线环境）

解压发布压缩包 `stata-econpub-v2.0.0.zip`（或克隆仓库）后，在 Stata 中执行以下任一方式：

```stata
* 方法 A：切换至解压目录运行一键安装脚本
cd "D:/解压路径/stata-econpub"
do install_local.do

* 方法 B：直接指定本地路径安装到 PLUS 目录
net install econpub, from("D:/解压路径/stata-econpub") replace
```

---

### 方式 3：嵌入 Replication Package 随包运行（Coauthor-Safe）

若不希望修改合作者或审稿人机器上的全局 `PLUS` 目录，可将仓库下的 `e/`、`f/`、`s/` 目录放入复现包子目录（如 `code/stata-econpub/`），在主 `do` 文件开头加入：

```stata
adopath ++ "code/stata-econpub"
figset
```

安装或加载完成后，可运行以下命令自检：

```stata
help figset
help econpub
figset, query
```

---

## 三、基准对比与 8 套精选主题全览 / Benchmarks & Visual Gallery

### 1. 原生主题对比与 12 类基准图型实测（Stata `stcolor` vs. `econpub`）

| Stata 原生 `stcolor` vs. `econpub`（散点 / 柱图 / 箱图 / 置信带） | `econpub` 默认方案 12 类基准图型全览 (`classic`) |
| :---: | :---: |
| ![Stata原生stcolor与econpub对比](figures/preview_before_after.png) | ![12类基准图型实测](figures/preview_asjad12.png) |

### 2. 色盲安全方案演进对比（`cblind1` vs. `econpub cblind`）与双语排版导出

| `stata-schemepack` 原版 `cblind1` vs. `econpub cblind` | 宋体 + Times New Roman + `mathitalic` 450 DPI 混排 |
| :---: | :---: |
| ![cblind1与econpub cblind对比](figures/preview_cblind_upgrade.png) | ![中英混排导出示例](figures/preview_mixed_polish.png) |

### 3. 全量 8 套主题 × 12 类基准图型逐套展示

每套主题均基于统一 12 类基准图型（第 12 格采用 `2×2` `by()` 分面散点）独立生成 `3200 × 2100 px` 高清展板，以下依次展示全部 8 套主题：

#### 01/8 `classic` — 深海藏蓝 × 暖陶红 × 钢天蓝 × 哑光石板灰（默认基线）

![01/8 classic](figures/preview_theme_01_classic.png)

#### 02/8 `cblind` — 扩展 Okabe-Ito：深钴蓝 × 亮橘橙 × 海碧青 × 深炭灰（高区分色盲安全）

![02/8 cblind](figures/preview_theme_02_cblind.png)

#### 03/8 `forest` — 深松林绿 × 复古铜金 × 林地莓紫 × 午夜靛（森松学院）

![03/8 forest](figures/preview_theme_03_forest.png)

#### 04/8 `arctic` — 极地冰川青 × 绯红珊瑚焦点 × 极夜深蓝 × 花岗岩（冷感高反差）

![04/8 arctic](figures/preview_theme_04_arctic.png)

#### 05/8 `sienna` — 焦赭赤陶 × 石油深青 × 万寿菊琥珀 × 暖石灰（暖阳大地）

![05/8 sienna](figures/preview_theme_05_sienna.png)

#### 06/8 `scarlet` — 正漆朱红 × 纯炭墨黑 × 冷钢蓝 × 锡灰（极简社论）

![06/8 scarlet](figures/preview_theme_06_scarlet.png)

#### 07/8 `burgundy` — 勃艮第酒红 × 雾紫靛 × 暖麦香槟 × 亮雾岩灰（莫兰迪酒红）

![07/8 burgundy](figures/preview_theme_07_burgundy.png)

#### 08/8 `mono` — 12 级均分曜石至银灰纯黑白灰阶（平滑连续阶梯）

![08/8 mono](figures/preview_theme_08_mono.png)

<details>
<summary>展开查看更多跨图型专项对比（分组独立卡片：堆叠条形图 & 密度面积图、箱线 & 折线、全量饼图与 2×2 分面散点）</summary>

#### A. 8 套主题堆叠条形图 & 密度面积图（`Hbar + Area` · 独立主题卡片分组对比）

![第一组 Hbar 与 Area 对比](figures/preview_palettes_g1.png)

![第二组 Hbar 与 Area 对比](figures/preview_palettes_g2.png)

#### B. 跨图型分化实测：箱线图 & 折线图（`Box + Line` · 独立主题卡片分组对比）

![第一组 Box 与 Line 对比](figures/preview_multitype_g1.png)

![第二组 Box 与 Line 对比](figures/preview_multitype_g2.png)

#### C. 8 套主题纯白分割饼图全览（`Pie`）

![8套配色饼图全览](figures/preview_pie_all8.png)

#### D. 4 组 `by()` 分面散点（`2×2` 清晰布局）

![4组 2×2 by() 分面散点图](figures/preview_by_4.png)

</details>

| 代号 | 主题定位 | 核心色脉 | 白底对比度<br>`minCR` | 核心灰度差<br>`min ΔL*` | 色盲最小距离<br>`ΔE (D / P / T)` |
| :--- | :--- | :--- | :---: | :---: | :---: |
| **`classic`**（默认） | 经典学术基线 | **深海藏蓝 × 暖陶红**<br>钢天蓝 × 哑光石板灰 | `3.51` | `6.8` | `22.1 / 22.9 / 23.0` |
| **`cblind`** | 高区分色盲安全 | **深钴蓝 × 亮橘橙 × 海碧青**<br>深炭灰 × 梅紫（Okabe-Ito 扩展） | `3.46` | `6.5` | `26.4 / 32.8 / 14.1` |
| **`forest`** | 森松铜金 | **深松绿 × 复古铜金 × 林地莓紫**<br>午夜靛 × 银石灰 | `3.42` | `8.6` | `29.5 / 27.1 / 23.1` |
| **`arctic`** | 极地冰川 | **极光青蓝 × 绯红珊瑚焦点**<br>极夜深蓝 × 花岗岩 | `3.17` | `7.5` | `20.4 / 13.4 / 24.0` |
| **`sienna`** | 暖陶琥珀 | **焦赭赤陶 × 石油深青**<br>万寿菊琥珀 × 暖石灰 | `4.10` | `8.2` | `28.1 / 21.1 / 32.6` |
| **`scarlet`** | 朱绯墨黑 | **正漆朱红 × 纯炭墨黑**<br>冷钢蓝 × 锡灰 | `3.31` | `6.7` | `27.9 / 23.5 / 26.3` |
| **`burgundy`** | 勃艮第紫灰 | **勃艮第酒红 × 雾紫靛**<br>暖麦香槟 × 亮雾岩灰 | `4.89` | `7.6` | `21.0 / 11.0 / 19.0` |
| **`mono`** | 黑白灰阶 | 12 级曜石至银灰交错阶梯<br>纯黑白灰阶（含奇数曲线反差） | `3.80` | `11.1` | `11.2 / 11.1 / 11.1` |

---

## 四、快速上手与语法速查 / Quick Start & Reference

### 1. 开箱示例（可运行 [examples/demo_econpub.do](examples/demo_econpub.do)）

```stata
* Step 1: 绘前设定（无参数即启用 classic 默认主题 + 原生字体）
figset
* 或切换配色/画幅/边框，例如：
* figset, style(wide) palette(burgundy) barstyle(categorical) spines(box)

* Step 2: 照常使用 Stata 绘图命令
sysuse auto, clear
twoway ///
    (scatter price weight if foreign==0) ///
    (scatter price weight if foreign==1) ///
    (lfit price weight if foreign==0) ///
    (lfit price weight if foreign==1), ///
    title("(a) 汽车价格与整车自重关系 (N=74)") ///
    xtitle("整车重量 w") ytitle("售价 p（美元）") ///
    legend(order(1 "国产车" 2 "进口车" 3 "国产拟合" 4 "进口拟合"))

* Step 3: 绘后一键排版、混排字体与多格式 450 DPI 导出
figset, polish font(simsun_times) mathitalic ///
    export("output/fig1_auto") formats("png pdf") dpi(450) bwcheck
```

### 2. 选项说明 / Options

| 选项 | 默认值与可选参数 | 适用阶段与功能说明 |
| :--- | :--- | :--- |
| `style(name)` | 默认：`default`<br>可选：`compact` \| `wide` \| `square` \| `slides` | **绘前**：控制画幅与字号基线，依次对应 `5.55×3.60`、`4.20×3.00`、`6.80×3.30`、`4.20×4.20` 与 `7.20×4.50`（`slides` 自动加粗大字以适配投影）。 |
| `palette(name)` | 默认：`classic`<br>`cblind` \| `forest` \| `arctic`<br>`sienna` \| `scarlet`<br>`burgundy` \| `mono` | **绘前**：切换 8 套量化审计配色；自动派生浅透内芯、深化边框、纯白分割饼图及黑白打印四重正交区分。 |
| `barstyle(mode)` | 彩色默认：`categorical`<br>`mono` 默认：`ladder`<br>（彩色亦可显式传 `ladder`） | **绘前**：`categorical` 保持全图型组色一致；`ladder` 启用浅到深同色阶梯（`mono` 为 12 级，彩色为 1–4 级渐变）。 |
| `spines(type)` | 默认：`open` \| 可选：`box` | **绘前**：`open` 去除上右框线并配 `#EAECEF` 淡水平网格；`box` 启用四边细框并隐藏辅助网格。 |
| `font(name)` | 默认：`default`（Stata 原生）<br>可选：`simsun_times` \| `dengxian` \| `yahei` \| `simsun` | **字体**：`default` 保持原生字体不变；`simsun_times` 启用宋体+Times 混排（配合 `polish` 或在导出时生效）。 |
| `cnfont()`<br>`enfont()` | 默认：`SimSun` / `Times New Roman`<br>可传入任意系统已安装字体名 | **字体**：分别自定义中文与西文/数字字体，显式指定任一项即自动启用中英混排拆词模式。 |
| `mathitalic` | 默认关闭（开关选项） | **字体**：混排时自动将孤立单字母（`t`、`x`、`N`）及希腊字母设斜体，同时保留 `(a)–(f)` 标号与 `ATE`/`DID` 等缩写正体。 |
| `polish` | 绘后按需调用（`autolegend` \| `noautolegend`<br>`legendcols(#)` \| `legendpos()`） | **绘后**：按图例项数与标签字符长自动计算底端居中列数（2–3 短项单行、4 项 `2×2`、5–12 项 3–5 列）并执行混排。 |
| `title()`<br>`xtitle()` \| `ytitle()` | 默认沿用原图标题<br>可传入任意新标题字符串 | **绘后**：无需重跑绘图命令，临时替换或覆盖主标题与坐标轴标题。 |
| `xsize(#)` \| `ysize(#)`<br>`name(gname)` | 默认沿用 `style` 与当前图<br>可传英寸数值或内存中图名 | **绘后**：临时微调输出宽高（英寸），或选中内存中非当前图形进行图例润色与导出。 |
| `export(stem)`<br>`formats()` \| `dpi(#)` | 默认：`"png pdf"` @ `450` DPI<br>格式：`png` \| `pdf` \| `svg` \| `eps` | **导出**：同源批量输出矢量与位图；PNG 宽度按图宽换算精确像素（如 `5.55 in × 450 = 2498 px`）。 |
| `bwcheck` | 默认关闭（开关选项，需含 `png`） | **导出**：Windows 下随 PNG 导出同步生成 `<stem>_bw.png` 灰度图，便于直接核验黑白打印与影印分辨度。 |
| `query` / `reset` | 无附加参数（会话命令） | **会话**：`query` 查看当前激活方案与字体状态；`reset` 一键还原 Stata 原生 `stcolor` 与默认字体。 |

> **也可不经过 `figset` 直接使用标准主题语法**：`set scheme econpub` 或 `twoway ..., scheme(econpub)`。

---

## 五、仓库目录结构 / Repository Structure

```text
stata-econpub/
├── stata.toc                    # Stata net install 包目录索引
├── econpub.pkg                  # Stata net install 文件清单（v2.0.0）
├── install_local.do             # 合作者解压后离线一键安装脚本
├── README.md                    # 中文使用、基准对比与致谢指南（本文件）
├── README_EN.md                 # 面向国际用户的完整英文指南
├── LICENSE                      # MIT License (Copyright (c) 2026 probmetrics)
├── .gitignore
├── e/
│   └── econpub.sthlp            # help econpub 主包交互式帮助卡片
├── f/
│   ├── figset.ado               # figset 主程序（v2.0.0）
│   └── figset.sthlp             # help figset 完整帮助手册
├── s/
│   └── scheme-econpub.scheme    # 默认出版级图形主题文件
├── examples/
│   └── demo_econpub.do          # 零外部数据依赖开箱演示脚本
└── figures/                     # README 展示高清对比与 8 主题预览图
```

---

## 六、致谢与参考 / Acknowledgments

本项目在设计、实现与验证过程中深受以下开源工作与可视化标准体系的启发，特此致谢：

1. **Asjad Naqvi 与 [`stata-schemepack`](https://github.com/asjadnaqvi/stata-schemepack)**：直接启发了本项目的无框白底美学定位、`net install` 仓库分发规范、`cblind1` 无障碍色板思路，以及用于全量压测的 **12 类基准图形测试矩阵与模拟测试数据集**。
2. **Stata 社区绘图与主题生态先驱**：感谢 **Trenton Mize**（[`cleanplots`](https://www.trentonmize.com/software/cleanplots)）、**Daniel Bischof**（`blindschemes` / `plotplain`）以及 **Ben Jann**（`grstyle`、`palettes`、`colrspace`）在 Stata 出版级配色与样式定制上的开创性工作（底层基于 Stata 原生 `stcolor` 主题体系通过 `#include stcolor` 扩展实现）。
3. **色彩科学与无障碍评价体系**：`cblind` 与全系 8 套方案的量化校核立足 **Masataka Okabe & Kei Ito** *Color Universal Design (CUD)* 原则、**Paul Tol** 科学配色指南、**W3C WCAG** 非文本图形对比度准则、**CIE $L^*a^*b^*$** 均匀色彩空间与灰度阶梯度量，以及 **Machado, Oliveira & Fernandes (2009)** 色觉缺陷仿真矩阵。
4. **科学配色与版式灵感**：感谢学术绘图美学与期刊数据可视化实践（含 *Edward Tufte* 高数据-墨水比理念及《勃艮第岩灰》等科学图表配色分享对 `burgundy` 方案的灵感启发）。

---

## 七、引用与许可 / Citation & License

- **License**: [MIT License](LICENSE)
- **Maintainer**: `probmetrics` ([https://github.com/probmetrics/stata-econpub](https://github.com/probmetrics/stata-econpub))
- 若本主题或配色规范在您的论文与复制包中使用，可在致谢或复制包说明中注明 `econpub / figset (https://github.com/probmetrics/stata-econpub)`。
