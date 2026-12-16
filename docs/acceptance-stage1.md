# acadpub 阶段一候选验收记录（AP-01–AP-09 + AP-17）

| 项目 | 记录 |
|---|---|
| 验收日期 | 2026-12-16 |
| 基线与工作区状态 | 基于 `main` 提交 `2375c71`（已纳入 `docs/development-audit-v2.3.0.md`），阶段一代码与测试改动待确认提交 |
| 实测环境 | Windows 64-bit，Stata 18.0 IC（控制台/PyStata，`mcp-stata`），随机种子 `20261216` |
| 未运行环境（严格标明） | Stata 16.0（未安装，未运行）、Stata 17.0（未安装，未运行）、macOS / Linux（无对应主机，未运行）、Windows GUI 交互式窗口模式 `graph set window` 注册表持久化（未运行） |
| 总控回归命令 | `do "tests/run_stage1.do"`（总耗时约 22 秒，3 个套件全部 `rc = 0`，0 失败） |

---

## 1. 逐项验收明细（按规范第 8 节口径）

| 编号 | 用例与验证路径 | 预期结果 | 实测结果与证据 | 结论 | 剩余限制 / 备注 |
|---|---|---|---|---|---|
| **AP-01** | `tests/test_t1_text_integrity.do`（`T1`：多行标题/注释、空行、手工 `{bf:}`/`{ul:}`/`{it:}`/自定义 `{fontface}`、多行图例、不安全 SMCL 跳过、二次 `polish` 幂等、写回第 2 行故障注入回滚、GPH 重开回读） | 多行与空白行不丢失；手工强调与上下标在 `mathitalic` 与 `nomathitalic` 下均保留；二次 `polish` 逐字符等价；花括号失衡/未知指令原样跳过并报告；写回中途失败完整回滚并阻断导出；GPH 重开文本数组一致 | 全部断言通过：`title` 2 行、`note` 2 行、`{it:x}`/`{sup:2}`/`(a) DID`/`{it:τ}` 全部保留；空行 `" "` 原样保留；二次 `polish` 与 `tests/out/t1/ap_text.gph` 重开逐行一致；未闭合 `{bf:` 与 `{space 4}` 原样跳过并记入 `r(skipped_objs)`；写回第 2 行注入失败返回 `r(198)`、3 行原文完整恢复且未生成导出文件 | **通过** | 含缺字回退视觉检查留待阶段二 `AP-11`（PDF 字体实嵌矩阵）统一复核 |
| **AP-02** | `tests/test_t2_env_options_export.do` Part A + 隔离 `PLUS` 执行 `install_local.do` + 跨进程重启复查 | 安装自检、无参 `figset`、混排、重复调用与未改设备时的 `reset` 均不修改持久化设备字体；显式设备字体先快照可读设备再修改；`restore` 精准还原原主题、已改设备与包缓存 `adopath`；无快照或二次 `restore` 不改无关设置 | 在预设 `s1mono` 与 `pdf/svg = Georgia` 下：`install_local.do`（安装至 `tests/out/iso_plus`）、无参 `figset`、混排、重复调用与 `reset` 均保持 `Georgia` 不变；显式 `font(dengxian)` 切换 `pdf/svg` 至 `DengXian` 后，`figset, restore` 完整恢复 `s1mono`、`Georgia` 并移除包缓存路径；二次连续 `restore` 返回 `r(restored)=0` 不动任何设置 | **通过（控制台实测）** | 实测发现 Stata 18 控制台模式下 `graph set window` 无程序回读能力（已按规范默认不修改），且 `pdf`/`svg` 在控制台重启后恢复默认不写注册表；Windows GUI 模式注册表跨重启持久化标记为**未运行** |
| **AP-03** | `tests/test_t2_env_options_export.do` Part B / E + `T1.4` | 校验前置、失败零状态泄漏；无图例/无副轴合法跳过；显式目标不存在或 `xsize`/`title`/`legendcols` 失败返回非零码并阻断导出；`rclass` 返回结构与实际对象一致；`e()` 回归结果保留 | 35 项非法/缺图调用全返 `r(198)` 且前后状态不变；`legend(off)` 在 `polish` 下跳过、显式 `legendcols(2)` 返 `r(198)`；`xsize` 与 `title` 故障注入均阻断导出；`regress price mpg` 后 `e(N)=74` 与 `_b[mpg]` 完整保留；`strict` 下 `bwcheck` 失败升级为非零并中止 PNG 导出 | **通过** | 无 |
| **AP-04** | `tests/test_t2_env_options_export.do` Part C + 二进制解压 PDF 描边核查 | 生成的 `slides` scheme 无重复属性；`line` 与 `connected` 第 1、2、4 组加粗、第 3 组相同；冷启动与缓存命中一致 | 静态扫描 `scheme-_ap6_scojd_classic.scheme` 重复键为 `0`；同步补齐 `linewidth p#` 使 `connected` 与 `line` 保持一致（`default`: `0.56/0.50/0.52/0.50`，`slides`: `0.65/0.52/0.52/0.54`）；解压 5 份 PDF 内容流实测 4 条描边宽度 `w`：`default`（`line`/`connected`）均 `94.8696 / 84.705 / 88.0932 / 84.705`，`slides`（热缓存/冷启动/`connected`）均 `110.1165 / 88.0932 / 88.0932 / 91.4814`，SVG 同步复验通过；独立 `set scheme acadpub` 散点外框仍为 `0.35` | **通过** | 无 |
| **AP-05** | `tests/test_t2_env_options_export.do` Part B（35 项正负矩阵） | 孤立附属选项（含显式默认 `dpi(450)`）、会话命令混用、正反开关冲突、`noautolegend` 与 `legendcols`/`legendpos` 冲突、非法数值/空路径、缩写选项全返 `r(198)`；`mono`/彩色 `barstyle` 自动规则与 `oxford` 别名保留 | 全部 35 项负例均返回 `r(198)` 且会话主题/全局零泄漏；顺带修复了 Stata `syntax` 静默吞并 `noautolegend`/`nomathitalic`/`noreplace` 的底层缺陷；`palette(mono)` 自动切 `ladder`、`palette(oxford)` 映射 `forest` 并恢复 `categorical` | **通过** | 无 |
| **AP-06** | `tests/test_t2_env_options_export.do` Part D | 版本化专用子目录 `acadpub_cache_v231/`、`_ap6_` 前缀、头尾签名校验、损坏缓存自愈、`adopath +` 尾部追加不置顶 `tmpdir`、`clearcache` 仅删已验缓存、不可写目录报 `r(603)` | 实测 `acadpub_cache_v231` 位于 `BASE` 之后且父目录未入 `adopath`；写入截断垃圾后重调自动重建并通过 0 重复校验；`clearcache` 清除缓存并完整保留同目录无关文件 `unrelated_keep.txt`；不可写路径返 `r(603)` 与回退提示 | **通过** | 多进程并发写入同一配置仅做单进程原子临时文件与发布后复核逻辑检查，双 Stata 进程并发压测留待后续补充 |
| **AP-07** | `tests/test_t2_env_options_export.do` Part E | 支持中文/空格路径与格式去重；`noreplace` 保护旧文件哈希不变；第二格式暂存/提交失败均回滚且不留临时文件；过渡期省略开关允许覆盖并提示；`bwcheck` 独立临时脚本且失败不冒用旧文件 | `tests/out/t2/测试 目录/样本 图形 01` 去重导出通过；`noreplace` 返 `r(602)` 且 PNG/PDF 校验和完全不变；暂存失败与提交失败注入均完整回滚且目录内无 `_ap_*` 残留；无 PNG 时 `bwcheck` 报告 `skipped`；Windows PNG 下生成 `bw_ok_bw.png`（`status=done`）；故障注入失败报告 `failed` 且旧 `_bw.png` 不进入 `r(exported_files)` | **通过（Windows）** | 非 Windows 平台 `bwcheck` 跳过分支仅完成静态路径核对，macOS/Linux **未运行** |
| **AP-08** | `tests/test_t2_env_options_export.do` Part E（二进制 `IHDR`/`pHYs` 与 PDF `/MediaBox`） | 预检 `8..16000` 像素范围；报告像素宽、声明宽与有效 DPI 并注明 `pHYs` 未改写；双基准尺寸二进制度量精确吻合 | `px=7` 与 `px=20400` 均在写盘前以 `r(198)` 拦截且未生成文件；`6.8×3.3 @ 320` 实测 PNG `2176×1056`、`pHYs=3780×3780`（`unit=1`，约 `96.012 DPI`）、PDF `6.8×3.3 in`；`9.6×3.9 @ 300` 实测 PNG `2880×1170`、`pHYs=3780×3780`、PDF `9.6×3.9 in`；双语 README 与两份 `.sthlp` 口径已同步更新 | **通过** | 可选 PNG `pHYs` 写入功能按规范暂不开发 |
| **AP-09** | `tests/audit_palettes.do` + 双语 README + `f/figset.sthlp` | 自动复算 8 组 1–12 对比度、1–4 明度差、Machado 强度 100 的 1–4 与 1–12 色差及最近色对，并单列最终柱体/置信带填充色；文档消除绝对表述并区分渲染阶段 | 实测 `minCR(1-12)` 与 `min dL*(1-4)` 与审计文档第 7.2 节逐项吻合（`arctic` `3.168`、`cblind` `min dL*` `3.56`、CVD `1-4`: `37.30/37.35/19.79`、`1-12`: `1.65(5-10)/5.31(2-6)/5.10(1-11)`）；从生成 scheme 实读 `cblind` 柱体 1–3 组合成灰度为 `156.80 / 181.59 / 181.29`（差 `0.30`，留待阶段二 `AP-10` 修正） | **通过** | 无 |
| **AP-17**（阶段一部分） | `tests/run_stage1.do` | 独立 `tests/` 目录，零额外下载运行 `T1`、`T2` 与配色复算，失败返回非零码 | `tests/run_stage1.do` 完整跑通 `audit_palettes.do`、`test_t1_text_integrity.do`、`test_t2_env_options_export.do`（0 失败），临时输出 `tests/out/` 已加入 `.gitignore` | **通过（Stata 18 Windows）** | `T3`/`T4` 与离线 zip 一致性检查分别在阶段二、阶段三、阶段四补齐；Stata 16/17 **未运行** |

---

## 2. 阶段一额外修复的隐藏缺陷记录

1. **Stata `syntax` 静默吞并 `NO*` 开关缺陷**：原 `v2.3.0` 将 `AUTOLEGEND NOAUTOLEGEND`、`MATHITALIC NOMATHITALIC` 同列于 `syntax` 中，在 Stata 18 实测单独传入 `noautolegend` 或 `nomathitalic` 时对应局域宏均为空。已改为通过 `syntax [, ... *]` 显式解析三组正反开关（含 `replace`/`noreplace`），同时对任何未知或缩写选项严格返回 `r(198)`。
2. **Stata `forvalues` 内无参 `exit` 陷阱**：`_figset_rewrite_tb` 循环体内直接使用 `exit` 仅跳出循环体导致不安全 SMCL 文本框仍继续落入写回分支，已通过实测发现并改为标志位跳出循环后再返回。
3. **`twoway connected` 线宽回退 `0.48` 缺陷**：经核查 Stata `scheme-s2color.scheme`，`connected` 线宽读取 `linewidth p#` 而非 `p#line`/`p#lineplot`，已同步补齐至 `s/scheme-acadpub.scheme` 与 `f/figset.ado`，确保 `default` 与 `slides` 在 `line` 和 `connected` 下完全一致。
