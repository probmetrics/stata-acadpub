# acadpub v2.4.0 候选发布验收记录（规范第 8 节汇总）

> 本文件依据 [docs/development-audit-v2.3.0.md](development-audit-v2.3.0.md) 第 8 节口径，汇总 `AP-01` 至 `AP-19`、`T1`–`T4` 全量回归、离线发布包一致性核验及未运行环境清单。各阶段明细另见 [docs/acceptance-stage1.md](acceptance-stage1.md)、[docs/acceptance-stage2.md](acceptance-stage2.md) 与 [docs/acceptance-stage3.md](acceptance-stage3.md)。

| 项目 | 记录 |
|---|---|
| 候选版本与发布日期 | `v2.4.0`（`2026-12-17` / `Distribution-Date: 20261217`） |
| 提交脉络 | 基线 `744ed22` → 审计入库 `2375c71` → 阶段一 `2f534c3`（`AP-01`–`AP-09`, `AP-17`）→ 阶段二 `60dffec`（`AP-10`–`AP-13`, `T3`）→ 阶段三 `a05b4d7`（`AP-14`–`AP-16`, `T4`）→ 阶段四（`AP-18`, `AP-19`, `v2.4.0` 文档与打包，待确认后本地提交） |
| 实测环境 | Windows 64-bit，Stata 18.0 IC（控制台/PyStata，`mcp-stata`），零第三方 Stata 包依赖；像素/PDF 辅助验证采用 Windows `.NET`（PowerShell） |
| 版本化缓存目录 | `c(tmpdir)/acadpub_cache_v240` |
| 本地 `PLUS` 安装路径 | `C:\Users\s_xu\ado\plus\`（经 `do "install_local.do"` 覆盖安装并验证未修改原主题与设备字体） |
| 离线发布包 | `dist/stata-acadpub-v2.4.0.zip`（54 个文件，14,866,175 字节；含核心包、示例、展板与可重复测试脚本，不含 `.git/`、`tests/out/`、`demo_out/`） |

---

## 一、第 8 节发布验收清单

- [x] **AP-01 至 AP-03 在隔离环境通过，含多行内容、回滚、重启和错误目标**：`tests/run_stage1.do`（`audit_palettes` + `test_t1_text_integrity` + `test_t2_env_options_export`）全套通过，0 失败（`rc = 0`）。
- [x] **受本次修改影响的 P1/P2/P3 项逐项核对，保留修改前后成图及相关返回码**：`tests/run_stage2.do`、`tests/verify_t3_artifacts.ps1`（45/45 通过）、`tests/run_stage3.do`（0 失败）与 `tests/run_stage4.do`（83/83 通过）全部在最终 `v2.4.0` 代码上复跑通过。
- [x] **对照既有语法、公开示例和独立加载 scheme 的路径，核查无关默认外观没有改变**：`set scheme acadpub`、全部旧版 `figset, ...` 选项拼写、`classic` 主色、`oxford -> forest` 别名、先 `polish` 子图再 `graph combine` 流程均保持兼容；`examples/demo_acadpub.do` 与 `examples/demo_stage2_quality.do` 在 `v2.4.0` 下均 `rc = 0`；静态 `s/scheme-acadpub.scheme` 与动态合成 `classic` 在全部 180 个重叠色键上零差异。
- [x] **双语 README、两份帮助、示例、版本号及安装包说明与实际行为一致，未开放提案不进入可执行示例**：`f/figset.ado`、`s/scheme-acadpub.scheme`、`f/figset.sthlp`、`a/acadpub.sthlp`、`acadpub.pkg`、`README.md`、`README_EN.md`、`examples/demo_acadpub.do` 已统一至 `v2.4.0`（`20261217`），所有写入文档的语法（含已正式落地的 `AP-18` 子命令与 `AP-19` `preset()` / `figset check`）均已通过隔离实测。
- [x] **记录未测平台、设备与格式，性能改善附 T4 分项结果**：见下文第四节（T4 实测表）与第六节（未运行清单）。

---

## 二、AP-01 至 AP-19 汇总验收表（Stata 18.0 Windows 64-bit）

| 编号 | 级别 | 关键验收项与实测证据 | 证据脚本 / 路径 | 结论 | 剩余限制 |
|---|---|---|---|---|---|
| **AP-01** | P0 | 多行标题/注释/图例全行改写、保留空行与手工 `{bf:}`/`{it:}`/`{sup:}`、重复 `polish` 幂等、异常花括号跳过保留原文、注入写回失败后完整回滚原文并阻断导出 | `tests/test_t1_text_integrity.do` | **通过** | 跨平台系统缺字回退仅在 Windows 实测 |
| **AP-02** | P0 | 无参 `figset`、混排模式与 `install_local.do` 均不写入持久化 `graph set` 设备字体；区分 `reset`（恢复 Stata 内置主题）与 `restore`（还原会话前主题、缓存 `adopath` 与已改可读设备字体）；控制台模式下跳过无读回能力的 `window` 设备 | `tests/test_t2_env_options_export.do`、`install_local.do` | **通过** | Windows GUI `graph set window` 注册表持久化 **未运行** |
| **AP-03** | P0 | `figset` 改为 `rclass` 返回 `n_processed`/`n_skipped`/`n_failed` 与对象清单；可跳过空对象与显式指定失败严格分离，显式目标失败返回非零码并中止导出；新增 `strict` | `tests/test_t2_env_options_export.do` | **通过** | — |
| **AP-04** | P1 | 消除 `slides` 线宽重复覆盖；`connected` 线宽统一使用 `linewidth p1..p15` 合法键 | `f/figset.ado`、`tests/test_t2_env_options_export.do` | **通过** | — |
| **AP-05** | P1 | 显式解析 `*` 识别 `no*` 开关；孤立参数（`formats()`/`dpi()`/`name()`/`replace`/`strict`/`bwcheck`）、互斥选项与空字符串均前置报 `r(198)` 且零状态泄漏 | `tests/test_t2_env_options_export.do` | **通过** | — |
| **AP-06** | P1 | 使用独立版本化缓存目录 `c(tmpdir)/acadpub_cache_v240`、先写临时文件校验后落盘、`adopath +` 追加并在 `restore` 移除、`clearcache` 仅删校验通过的缓存文件 | `tests/test_t2_env_options_export.do` | **通过** | — |
| **AP-07** | P1 | 导出阶段先同目录临时文件渲染并校验魔数，全部成功后再提交，失败回滚旧文件；支持 `replace`/`noreplace`（过渡期省略兼容并提示）；`bwcheck` 使用独立临时脚本且非 Windows/缺 PNG 明确报跳过 | `tests/test_t2_env_options_export.do` | **通过** | 非 Windows `bwcheck` 跳过仅通过代码路径与 Windows 缺 PNG 实测，macOS/Linux **未运行** |
| **AP-08** | P1 | 导出前校验 `round(xsize*dpi)` 落入 `8..16000 px`；二进制读回证实 `6.8×3.3 @ 320` 为 `2176×1056 px`、`9.6×3.9 @ 300` 为 `2880×1170 px`，PNG `pHYs` 为 `3780 px/m`（`96.012 DPI`），PDF 保持物理英寸 | `tests/test_t2_env_options_export.do`、`tests/verify_t3_artifacts.ps1` | **通过** | — |
| **AP-09** | P1 | 纯 Stata + Mata 复算脚本校验全 8 套 1–12 色白底对比度（最低 `arctic` `3.168`，约 `3.17`）、1–4 色明度差与 1–4 / 1–12 色 Machado 强度 100 色觉模拟 `ΔE76`，并单列半透明柱体/置信带核验 | `tests/audit_palettes.do` | **通过** | — |
| **AP-10** | P1 | `cblind` 第 3 组柱体改用候选 6A（`"5 113 91"%86`，实测内芯 `RGB(40,133,114)`、灰度 `103.03`），前三组实测最小灰度差由旧版 `0.90`（`_bw.png` 仅剩 2 档 `[182,157]`）提升至 `24.79`（3 档 `[157,182,103]`），同时保持 `p3line` `"0 158 115"` 不变；新增 `barstyle(diverging)`/`diverging_rev`（实测灰度差 `29.12`，CVD `ΔE76 > 42`） | `tests/test_t3_publication_quality.do`、`tests/verify_t3_artifacts.ps1`、`examples/demo_stage2_quality.do` | **通过** | — |
| **AP-11** | P1 | 实测发布“对象 × 输出格式”字体支持与 PDF 嵌入矩阵（`SimSun`/`DengXian` 子集嵌入 `/FontFile2`；Base-14 `Helvetica`/`Times-*` Type1 未嵌入；SVG 写样式不嵌入；GPH 保留 SMCL） | `tests/test_t3_publication_quality.do`、`tests/verify_t3_artifacts.ps1`、`README.md`/`README_EN.md`/`f/figset.sthlp` | **通过** | 非 WinAnsi 回退字体名因主机字库而异；macOS/Linux **未运行** |
| **AP-12** | P1 | 按目标图自身声明宽高、已有图例位置（保留预设侧置与 `ring(0)` 图内单列）与最长可见行在 `gm` 单位下计算列数；实测单行及多行基准 PDF 居中偏移 `-0.28%` 至 `-0.78%`（零裁切），免疫无关 `c(scheme)` 切换 | `tests/test_t3_publication_quality.do`、`tests/verify_t3_artifacts.ps1` | **通过** | 极端窄幅超长单列（`4.45 in` 配约 20 字全宽标签）偏移 `-1.66%` 且无裁切 |
| **AP-13** | P1 | 复现 160 mm 示范版宽下单图 `7.13 pt` 与 9.6×3.9 基线合图 `5.12 pt`，提供横排（`7.2×3.2 iscale(1.05)` → `7.09 pt`）与竖排（`6.3×5.6 iscale(0.60)` → `8.11 pt`）校准示例并核验 GPH 重开编辑性与清窗后磁盘完好性 | `tests/test_t3_publication_quality.do`、`tests/verify_t3_artifacts.ps1`、`examples/demo_stage2_quality.do` | **通过** | 160 mm / 7 pt 明确标注为示范情景，非所有期刊统一标准 |
| **AP-14** | P2 | 活动图跳过冗余 `graph display`（非活动图 `rc=693` 延迟兜底）、消除图例重复遍历、61 次 Stata HSL 宏调用合并为 1 次 Mata `_figset_palette_derive()`；逐像素 PNG 对比 0 差异，`T4` 6/7 阶段 IQR 互不重叠提速 `13.8%`–`65.5%` | `tests/test_stage3_perf_colors_export.do`、`tests/bench_t4_performance.do` | **通过** | `cache_hit` 耗时本已处于 `2.0 ms` 量级，无显著变化 |
| **AP-15** | P2 | 建立 Mata 单源调色板注册表与只读 `figset colors`；修复 `s/scheme-acadpub.scheme` 中 2 处历史静态/动态色值漂移，180/180 重叠色键 100% 一致；重构 `audit_palettes.do` 与 `render_showcase_boards.do` 统一查询 `figset colors` | `tests/test_stage3_perf_colors_export.do`、`tests/audit_palettes.do` | **通过** | — |
| **AP-16** | P2 | 新增 `exportformats()` / `exportdpi()` 会话默认配置与 `formats(png pdf gph)` 原子保存（`gph` 走 `graph save` 并校验 `StataFileTM:` 头）；单次覆盖不反写默认；中文/空格路径、重开编辑与 `noreplace` 均通过 | `tests/test_stage3_perf_colors_export.do` | **通过** | — |
| **AP-17** | P1 | 建立独立 `tests/` 目录与分阶段隔离运行脚本，全部采用内置/小型模拟数据零下载运行，执行核心文件与离线包及 `PLUS` 一致性核验 | `tests/run_stage1..4.do`、`tests/verify_t3_artifacts.ps1` | **通过** | Stata 16/17 与 macOS/Linux **未运行** |
| **AP-18** | P3 | 落地完整拼写子命令（`set`/`polish`/`export`/`query`/`restore`/`reset`/`clearcache`/`colors`/`check`），共享单一 `figset` 内核；新旧接口结果字节级/数值级等价；16 项歧义缩写与 24 项跨阶段混用全部拒止（`r(198)`/`r(101)`）且零状态泄漏；旧脚本零改动全部通过 | `tests/test_stage4_subcmd_check.do`（`S4-A`、`S4-B`） | **通过** | 正式复现脚本继续推荐完整拼写选项 |
| **AP-19** | P3 | 新增 `preset(journal|journal_cn|slides|print)`（打印完整展开配置、显式选项优先、零设备字体修改）与严格只读 `figset check`（4 段分离输出：内存声明+柱体灰度差、纯 Mata PNG/PDF/GPH 读回 + Windows `.NET` PDF 最小字号、情景缩放估算、显式未检查项）；精准检出 `5.12 pt` 小字号、`gap=0.90` 灰度重合与 `108.0 DPI` 低分辨率；缺文件或模拟无流解析能力时严格返回 `status="unchecked"` | `tests/test_stage4_subcmd_check.do`（`S4-C`、`S4-D`） | **通过** | PDF FlateDecode 内容流精确最小字号读回为 Windows `.NET` 可选能力，非 Windows 环境自动记为 `pdf_min_font_size` 未检查 |

---

## 三、全阶段终版回归执行记录（基于 `v2.4.0` + `acadpub_cache_v240`）

| 回归套件 / 命令 | 覆盖范围 | 实测结果 |
|---|---|---|
| `do "tests/run_stage1.do"` | `audit_palettes` + `T1` (`AP-01`) + `T2` (`AP-02`–`AP-08`) | **通过**（3 套件全通过，0 失败，`rc = 0`，12s） |
| `do "tests/run_stage2.do"` | `audit_palettes` + `T3` (`AP-10`–`AP-13`) | **通过**（0 失败，`rc = 0`，41s） |
| `powershell -File "tests\verify_t3_artifacts.ps1"` | `T3` 像素 RGB/灰度、PDF 字体嵌入、图例居中偏移与 160 mm 字号 | **通过**（**45 / 45 PASS**，0 失败，`rc = 0`） |
| `do "tests/run_stage3.do"` | `audit_palettes` + `AP-14`–`AP-16` + `T4` 终版基准 | **通过**（0 失败，`rc = 0`，78s） |
| `do "tests/run_stage4.do"` | `AP-18` 子命令等价与拒止 + `AP-19` 预设与只读 `figset check` | **通过**（**83 / 83 PASS**，0 失败，`rc = 0`，19s） |
| `do "examples/demo_acadpub.do"` | 公开入门示例 + `graph combine` + `figset check` (`7.09 pt`, `status=ok`) | **通过**（`rc = 0`） |
| `do "examples/demo_stage2_quality.do"` | 候选 6A、分歧柱图、极小占比外置标注与横竖排合图校准 | **通过**（`rc = 0`） |
| `do "install_local.do"`（独立干净会话） | 离线安装到 `C:\Users\s_xu\ado\plus\` 及 `tmpdir` 外目录验证 | **通过**（`rc = 0`，安装前后 `scheme=stcolor` 与 PDF/SVG 设备字体完全不变） |

---

## 四、T4 分项计时回归对比（`v2.3.0` 基线 vs. `v2.4.0` 终版）

测量条件固定：Windows 64-bit，Stata 18.0 IC（控制台），同一模拟数据与画布，每阶段 1 次冷首测 + 2 次预热 + 12 次正式重复（每轮从未处理副本开始），数据源为落盘文件 `tests/out/t4/t4_summary_before.csv` 与 `tests/out/t4/t4_summary_after.csv`：

| 阶段 | 优化前中位数 (ms) | 优化前 `[Q25, Q75]` | `v2.4.0` 中位数 (ms) | `v2.4.0` `[Q25, Q75]` | 相对变化 | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|
| `cache_cold` | `14.50` | `[13.75, 18.25]` | `5.00` | `[5.00, 5.00]` | **-65.5%**（IQR 不重叠） | `0` |
| `cache_hit` | `2.00` | `[2.00, 2.00]` | `2.00` | `[2.00, 2.00]` | `0.0%`（无显著差异） | `0` |
| `legend_only` | `362.50` | `[346.50, 416.50]` | `284.00` | `[282.50, 287.25]` | **-21.7%**（IQR 不重叠） | `0` |
| `mixed_only` | `791.50` | `[771.00, 795.25]` | `657.00` | `[655.75, 661.75]` | **-17.0%**（IQR 不重叠） | `0` |
| `polish_full` | `1094.00` | `[1041.25, 1178.75]` | `943.00` | `[937.00, 947.00]` | **-13.8%**（IQR 不重叠） | `0` |
| `export_png` | `331.50` | `[323.75, 338.25]` | `244.00` | `[242.00, 245.25]` | **-26.4%**（IQR 不重叠） | `0` |
| `export_pdf` | `1068.00` | `[1023.50, 1157.25]` | `892.50` | `[878.50, 925.50]` | **-16.4%**（IQR 不重叠） | `0` |

---

## 五、核心文件、离线包与本地 `PLUS` 一致性核验

### 1. 仓库源文件 vs. `dist/stata-acadpub-v2.4.0.zip`（逐字节 SHA-256）

| 文件 | 字节数 | SHA-256 | 离线包一致性 |
|---|---:|---|---|
| `a/acadpub.sthlp` | `5,040` | `297554330302e769e867c9bf592004c49869b1a54bea3730348124371f744405` | **一致** |
| `f/figset.ado` | `207,873` | `2a5d7f6152a156aa3af3aecd5bb1844a71928959b4e48567f32c2ea0db1c20f2` | **一致** |
| `f/figset.sthlp` | `42,771` | `bda0b88e3a1951c1069bd805a605c3a1b062f107eea01e3c9d2fb13a4b0bd102` | **一致** |
| `s/scheme-acadpub.scheme` | `25,628` | `f20e2d01d90d5fa032dc0b733bace1a5f21cbc22dc99392303032757fb22d80b` | **一致** |
| `acadpub.pkg` | `318` | `315b0d3b67ba17c74528838f5388363d47a864373ecc201018b554a47908a272` | **一致** |
| `stata.toc` | `165` | `df5f84d98ad9fc6563ea2a334db9ebfd846fa693bff4a49c9bb404aaa3cf2a8c` | **一致** |
| `install_local.do` | `1,559` | `8939a889ec8cd798a22333ba414284f66b71106697d8c4dc0fa373b637a9b6e3` | **一致** |
| `README.md` | `41,864` | `17319371c4a38b2f8ff3c78093a2dff92b653805d727894eadcaffb5b06e420b` | **一致** |
| `README_EN.md` | `37,987` | `531184947d1cf1f0137e90ffd59c6c6ebcc72a1c54a60bd5e0fa14225ebd1f28` | **一致** |

### 2. 仓库源文件 vs. 本地 `C:\Users\s_xu\ado\plus\`

Stata `net install` 在 Windows 下会自动将 LF 文本行尾规范为 CRLF；去除 `\r` 后逐字符比对：
- `a/acadpub.sthlp`：`5,040 == 5,040`（**100% 一致**）
- `f/figset.ado`：`207,873 == 207,873`（**100% 一致**）
- `f/figset.sthlp`：`42,771 == 42,771`（**100% 一致**）
- `s/scheme-acadpub.scheme`：`24,955 == 24,955`（原始字节亦 `25,628 == 25,628`，**100% 一致**）

---

## 六、未运行环境与明确声明的剩余限制

以下环境与平台因本机不具备对应安装条件，严格登记为 **“未运行”**（不得视为已验证通过）：

| 项目 | 状态 | 说明 |
|---|---|---|
| Stata 16.0（Windows / macOS / Linux） | **未运行** | 本机未安装 Stata 16.0；代码遵循 `version 16.0`、零第三方包与 Stata 16 兼容函数（已复查并替换 Stata 非原生函数），待目标环境实测 |
| Stata 17.0（Windows / macOS / Linux） | **未运行** | 本机未安装 Stata 17.0 |
| macOS / Linux（Stata 16/17/18） | **未运行** | 无对应主机；纯 Mata 逻辑与非 Windows 路径（`bwcheck` 跳过、`figset check` 记 `pdf_min_font_size` 未检查）尚未在真机实测 |
| Windows GUI 交互式窗口模式 `graph set window` 注册表持久化 | **未运行** | 本轮实测均在控制台/PyStata 会话完成；GUI 模式下 `graph set window` 的保存、重启与恢复尚未实测 |
| 真实色觉障碍读者主观评估 | **未运行** | 配色校核基于 WCAG 2.2 对比度、CIELAB 明度差与 Machado (2009) 仿真矩阵，不能替代真实读者测试 |
