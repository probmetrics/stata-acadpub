# acadpub 阶段三候选验收记录（AP-14–AP-16 + T4 分项计时基准）

| 项目 | 记录 |
|---|---|
| 验收日期 | 2026-12-16 |
| 基线与工作区状态 | 基于 `main` 阶段二提交 `60dffec`，阶段三代码、静态 scheme 同步修正、测试与文档改动待确认提交 |
| 实测环境 | Windows 64-bit，Stata 18.0 IC（控制台/PyStata，`mcp-stata`），随机种子 `20261216`，零第三方依赖（纯 Stata + Mata） |
| 未运行环境（严格标明） | Stata 16.0（未安装，未运行）、Stata 17.0（未安装，未运行）、macOS / Linux（无对应主机，未运行）、Windows GUI 交互式窗口模式 `graph set window` 注册表持久化（未运行） |
| 阶段回归命令 | ① `do "tests/run_stage3.do"`（`audit_palettes` + `test_stage3_perf_colors_export` + `bench_t4_performance after`，0 失败）；② `do "tests/run_stage1.do"` 与 `do "tests/run_stage2.do"`（合计 52 秒，全部 `rc = 0`）；③ `tests/verify_t3_artifacts.ps1`（45 项全通过，0 失败）；④ `do "examples/render_showcase_boards.do" p3 classic "tests/out/s3/sb_test"`（`rc = 0`） |

---

## 1. 逐项验收明细（按规范第 8 节口径）

| 编号 | 用例与验证路径 | 预期结果 | 实测结果与证据 | 结论 | 剩余限制 / 备注 |
|---|---|---|---|---|---|
| **AP-14** | `tests/bench_t4_performance.do`（`before` 采自提交 `60dffec`，`after` 采自优化后；预热 2 轮 + 12 轮实测）+ `tests/test_stage3_perf_colors_export.do` Part 1 + 像素逐点对比 | 目标图已激活时跳过冗余 `graph display`，非活动图编辑/控制台 `r(693)` 导出自动安全切换；取消图例重复 Mata 遍历；全部调色板派生合并为单次 Mata 批量计算（常规 12 色最多 36 组唯一 HSL 变换、13–15 复用 1–3）；多图切换、同名重画、`nodraw` 与纯导出不选错图；视觉与文件等价通过后再报告加速 | ① **调用次数实测**（冷构建 `wide/forest` + 活动图 `polish` + `png/pdf` 导出追踪）：`graph display` 由 `1` 次降至 **`0`** 次、`graph set` 保持 **`0`** 次、Stata 宏 `_figset_hsl_rgb` 由 **`61`** 次降至 **`0`** 次（由 1 次 Mata `_figset_palette_derive()` 完成，仅算 12 序列 × 3 用途 = 36 组唯一 HSL）；② **成图等价性**：`t4_tr_out_before.png` 与 `t4_tr_out_after.png`（`1760×1280`）采样像素差异为 **`0`**；非活动图 `s3_gA` 编辑不改 `s3_gB`，纯导出 `s3_gB`、`SameName v2` 重画、`nodraw` 图均准确命中目标图；③ **`T4` 分项计时（见下表）**：除 `cache_hit` 已处 `2.0 ms` 下限无明确提速外，其余 6 项均呈四分位距无重叠的稳定提速，全部 `0` 失败 | **通过（Stata 18 Windows）** | 未在 macOS/Linux 或 GUI Stata 下复测 `T4`（均标为未运行）；不同机器 CPU/磁盘下绝对毫秒数会波动 |
| **AP-15** | `tests/test_stage3_perf_colors_export.do` Part 2 + `tests/audit_palettes.do` + `examples/render_showcase_boards.do` + `ap15_ci_reuse.png` 目视检查 | 8 套主题由单一权威 Mata 源定义；静态 `s/scheme-acadpub.scheme` 与动态 `classic` 在全部重叠颜色属性上一致；提供只读 `figset colors [, palette() barstyle()]` 返回 `r(c1..12)`、`r(bar1..12)`、`r(ci1..12)`、`r(ci_area)` 等；不改当前主题、全局变量、设备字体、`e()` 或图形；展示脚本改为动态读取颜色；实绘置信带+点估计+参考线核验图层与图例 | ① **静动态同步**：程序自动发现原 `v2.3.0` 静态 scheme 在 `ci2_arealine` 与 `contour_begin` 的 2 处历史漂移，同步修正后与动态 `classic` 重叠的全部 **`180`** 项颜色属性 **0 差异**；② **全 8 套主题逐项比对**：`classic`/`cblind`/`forest`/`arctic`/`sienna`/`scarlet`/`burgundy`/`mono` 的 1–12 序列 `p#`/`p#bar`/`p#barline`/`p#markfill`/`p#markline`/`p#area`/`ci_area`/`histogram`，以及 `oxford -> forest` 和 `diverging`/`diverging_rev` 均与生成 scheme 100% 吻合；③ **严格只读**：在 `scheme=s1mono` + `regress` 估计结果 + 活动图下执行 `figset colors, palette(cblind)`，`c(scheme)`、`$FIGSET_PALETTE`、`e(N)`、`_b[mpg]`、`c(adopath)` 与活动图标题均零变动，非法选项全返 `r(198)`；④ **复用绘图与展示脚本**：用 `r(ci1)`/`r(c1)`/`r(c2)` 绘制的 `ap15_ci_reuse.png` 图层顺序与图例清晰；`audit_palettes.do` 与 `render_showcase_boards.do`（抽测 `p3 classic` 通过）均已消除硬编码 RGB 副本 | **通过（Stata 18 Windows）** | 无 |
| **AP-16** | `tests/test_stage3_perf_colors_export.do` Part 3 + `f/figset.sthlp` / 双语 README | 显式支持会话导出默认值 `exportformats()`、`exportdpi()` 及 `formats(png pdf gph)`；`gph` 走 `graph save` 并遵循 `AP-07` 原子提交、回滚与 `noreplace`；单次 `formats()`/`dpi()` 优先且不反写默认值；省略新配置时默认仍为 `"png pdf"` @ `450` DPI；中文路径、空格、带 `.gph` 后缀及多图交替导出通过；重开 `.gph` 可编辑 | ① **默认兼容与孤立校验**：未设默认值时仅输出 `.png`/`.pdf` @ `450` DPI（无多余 `.gph`）；无 `export()` 时孤立传 `formats()`/`dpi()` 仍返 `r(198)`；非法 `exportformats("png bmp")` 与 `exportdpi(0)` 返 `r(198)` 且零状态泄漏；② **会话默认与单次覆盖**：`exportformats("png, pdf, gph, png") exportdpi(320)` 自动去重并由 `figset, query` 回报；`b1` 继承导出 `2176×1056` PNG + PDF + GPH；`b2` 单次传 `formats("png") dpi(200)` 导出 `1360 px` PNG 且不改写会话默认；后续中文/空格带后缀路径 `tests/out/s3/中文 导出/测试 图形 02.gph` 自动剥离 `.gph` 并继续按 320 DPI 产出 3 文件；③ **交替多图与 `AP-07` 回滚**：交替导出 `s3_b1`/`s3_b2` 后重开 `.gph` 核对标题、图例与 `6.8 in` 尺寸完全准确且可二次修改；`noreplace` 遇已存 `.gph` 返 `r(602)`；`gph` 暂存失败与提交失败注入均完整回滚全部格式且目录内零 `_ap_*` 残留 | **通过（Stata 18 Windows）** | 无 |

---

## 2. `T4` 分项计时对照表（Windows Stata 18.0 IC，预热 2 轮，12 轮实测，0 失败）

证据文件：`tests/out/t4/t4_summary_before.csv`（提交 `60dffec`）与 `tests/out/t4/t4_summary_after.csv`（阶段三优化后）；成图等价性校验 `t4_tr_out_before.png` vs `t4_tr_out_after.png` 采样像素差异 = `0`。

| 分项阶段 | 优化前首次 (ms) | 优化前中位数 `[Q25, Q75]` (ms) | 优化前 IQR | 优化后首次 (ms) | 优化后中位数 `[Q25, Q75]` (ms) | 优化后 IQR | 中位数变化 | 结论 |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| `cache_cold` | 16.0 | **14.5** `[13.8, 18.2]` | 4.5 | 7.0 | **6.0** `[5.0, 6.0]` | 1.0 | **−8.5 ms (−58.6%)** | 明确提速（IQR 无重叠） |
| `cache_hit` | 2.0 | **2.0** `[2.0, 2.0]` | 0.0 | 2.0 | **2.0** `[1.8, 2.0]` | 0.2 | 0.0 ms (0.0%) | 无明确提速（已达计时下限） |
| `legend_only` | 361.0 | **362.5** `[346.5, 416.5]` | 70.0 | 281.0 | **280.5** `[278.0, 284.2]` | 6.2 | **−82.0 ms (−22.6%)** | 明确提速（IQR 无重叠） |
| `mixed_only` | 805.0 | **791.5** `[771.0, 795.2]` | 24.2 | 649.0 | **651.0** `[644.8, 656.2]` | 11.5 | **−140.5 ms (−17.8%)** | 明确提速（IQR 无重叠） |
| `polish_full` | 1076.0 | **1094.0** `[1041.2, 1178.8]` | 137.5 | 929.0 | **931.5** `[925.2, 946.0]` | 20.8 | **−162.5 ms (−14.9%)** | 明确提速（IQR 无重叠） |
| `export_png` | 347.0 | **331.5** `[323.8, 338.2]` | 14.5 | 247.0 | **248.0** `[247.0, 250.2]` | 3.2 | **−83.5 ms (−25.2%)** | 明确提速（IQR 无重叠） |
| `export_pdf` | 954.0 | **1068.0** `[1023.5, 1157.2]` | 133.8 | 851.0 | **861.0** `[846.0, 929.5]` | 83.5 | **−207.0 ms (−19.4%)** | 明确提速（IQR 无重叠） |
