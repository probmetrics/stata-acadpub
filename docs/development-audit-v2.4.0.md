# acadpub v2.4.0 实证压力审计与 v2.5.0 验收规范

**建议优先修复长中文脚注挤压纵轴标题、`figset check` 漏检横向柱图灰度碰撞，以及分面子标题、图内注释、动态主题 GPH 跨会话退化，并同步深化二维图/色条、盒箱图与数值标注默认字号的出版观感。** 本轮在 5 类高频实证作图场景（`coefplot`、`binscatter` 生态、双 Y 轴、多面板 `graph combine` / `grc1leg2` 与中文长标签）下共实测 19 幅成图，并结合用户反馈的 4 幅真实研究图（二维热力矩阵、盒箱图、两版带数值标注堆叠柱图）补充 3 幅 `v2.4.0` 复现诊断图，经只读独立第三方评审交叉核验源码与 PDF 内容流，剔除了审计脚本的 3 类误报与 1 项伪需求（双 Y 轴自动去右网格），形成面向 `v2.5.0` 的 `AP-20` 至 `AP-34` 整改清单与 `T5`–`T9` 回归规范。

| 项目 | 记录 |
|---|---|
| 审计日期与基线 | 2026-12-17，`acadpub 2.4.0`，Git 提交 `86feab6cdb769921d98167676928d9f07174faab` |
| 范围 | `f/figset.ado`、`s/scheme-acadpub.scheme`、`f/figset.sthlp`，及与 `coefplot 1.8.8`、`binscatter 7.02`、`binscatter2 0.91`、`binsreg 2.2`、`grc1leg2 2.26` 的联合实证成图 |
| 运行证据 | Windows 平台 Stata 18 实测 19 幅 PNG / PDF / LiveGPH（含 1 幅黑白核验图）、4 组隔离探针图、原始 SMCL 转储与第三方独立复核报告 |
| 当前状态 | 实证压测、用户真实成图核查与独立评审已完成。下列 `AP-20`–`AP-34` 均待实施，验收用例 `T5`–`T9` 待在候选版本上运行 |
| 阅读方式 | 先查第 1 节修复顺序与兼容原则，再按 `AP-20`–`AP-34` 查问题、工程风险与验收条件；文末提供 `T5`–`T9` 用例、19 场景实测基线与发布检查表 |

源码链接固定在 `86feab6`。本次未改动核心程序、基础主题与帮助文件，压测脚本 `tests/stress_v250_scenarios.do` 与量化审计脚本 `tests/audit_v250_artifacts.ps1` 暂存于工作区待一并评估纳入；所有压测成图及中间报表均输出至已忽略目录 `tests/out/v25_stress/`。

## 1. 修复顺序、兼容范围与归属原则

| 优先级 | 事项 | 建议安排 |
|---|---|---|
| P0 · 阻断级排版损毁与核心漏检 | AP-20 长中文脚注挤压纵轴与间距、AP-21 `check` 漏检横向柱图 `hbargraph_g` | 下一阶段首批落地，影响直接、改动局部、收益立见 |
| P1 · 实证排版一致性与资产可移植 | AP-22 分面子标题与 `text()` 润色、AP-23 动态主题 LiveGPH 跨会话退化、AP-24 分类/系数轴中文标签混排、AP-25 短破折号 `–` 切分与 Base-14 边界、AP-26 图例长宽比与窄绘图区估算、AP-27 合图未润色子图提示、AP-34 数值标注默认字号提升与堆叠薄段策略 | 逐项附带隔离回归断言与防回退护栏实施；AP-24 须先过全部 6 项底层陷阱实测 |
| P2 · 视觉深化、诊断升级与社区互操作 | AP-28 `figset check` 上标分离/溯源/分裂/放大/裁切升级、AP-29 `binscatter` 生态配色互操作、AP-30 审计脚本纠偏与 `T5`–`T9` 落地、AP-32 二维图与色条 `clegend` 美化、AP-33 盒箱图默认样式与离群点/中位线美化 | 与 P1 同步演进，使自动检查与默认成图出版观感对齐 |
| P3 · 审慎保留项 | AP-31 横向长标签图标题居中策略（维持 `title_span no` 默认，文档引导原生 `span`） | 仅文档与示例增强，不改变全包默认标题居中语义 |
| 明确否决项 | 双 Y 轴 `yaxis2` 自动去网格 | 经 Stata 18 源码与像素哈希反证属伪需求，禁止实施 |

**兼容原则。** 延续 `v2.3.0`/`v2.4.0` 既定红线：保留 `set scheme acadpub`、完整 `figset, ...` 旧语法及 `v2.4.0` 全部子命令；默认实现保持纯 Stata 16.0+ 与 Mata、零第三方运行时依赖（`coefplot`、`binscatter`、`binscatter2`、`binsreg`、`grc1leg2` 仅作外部联合测试对象，不得成为本包依赖）；继续坚守“绘前配置作用于后续新图、绘后 `polish` 仅编辑目标图、先润色子图再 `graph combine` 拼图”的生命周期契约；保留全部 8 套调色板与 `oxford` 别名；未开放验证的新提案语法（如 `figset use`）不得提前写入可执行示例。

**证据标记与归属界定。** “实测”指本次在 Windows Stata 18 下读取成图、PDF 内容流、日志或图对象获得的事实；“复算”指基于 PDF 坐标、字节或 RGB 数值的独立核算；“静态”指由本包或 Stata 基础类源码直接确认的逻辑路径；“提案”指尚未开放的新增接口或选项设计。所有真实缺陷均明确区分三类归属：（1）本包代码或主题缺陷；（2）上游第三方命令的硬编码行为与安全互操作边界；（3）Stata 16–18 及 Windows PDF 引擎固有约束。

## 2. P0 · 阻断级排版损毁与核心诊断漏检

### AP-20　修复长中文 `note()` / `caption()` 挤压纵轴标题与图例-脚注间距过紧

**位置**　[scheme-acadpub.scheme L23–34](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/s/scheme-acadpub.scheme#L23-L34)、[scheme-acadpub.scheme L175](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/s/scheme-acadpub.scheme#L175)、[figset.ado L1632](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1632)。

**问题〔实测与静态〕**　在 `s5d_longcn_multiline_notes` 及隔离对照图 `_probe_iso_longnote`（剔除全部 `mlabel()` 与 `text()`，仅保留 3 行常规长度中文学术图注）中，纵轴标题“企业全要素生产率水平 y（对数值）”直接压穿纵轴数字刻度 `15,000`、`10,000`、`5,000`；实测 PDF 坐标显示左轴脊线被推至 `x = 32.07 pt`，`15,000` 位于 `x = 4.62 pt`，纵轴标题位于 `x = 10.76 pt`，发生严重叠字。与此同时，图例底部与脚注首行间距仅约 `1.3 pt`，视觉紧贴。根因核实为两点：（1）`scheme-acadpub.scheme` 未声明 `note_span` 与 `caption_span`，隐式继承 `s2color` 的 `no`，使脚注被绑定在 `plotregion1` 所在列内；当中文长图注经混排后触发 Stata `sized_textbox` 按 UTF-8 字节高估文本宽度，网格布局器被迫向左压缩 `yaxis1` 占位；（2）`margin legend "0 0 0 1.2"` 下边距为 `0` 且 `note` 未设顶边距。

**修复**　在 `s/scheme-acadpub.scheme` 中显式声明 `yesno note_span yes`、`yesno caption_span yes`，并增设 `margin small_body "0 0 0 2.2"`（Stata 中 `note()` 通过 `textboxstyle note small_body` 读取边距，左 0、右 0、下 0、上 2.2；**不修改 `margin legend` 下边距**，以确保所有无脚注图形的垂直布局零变化）。同步将 `f/figset.ado` 动态主题缓存版本由 `v240` 升级至 `v250`，防止旧缓存掩盖基础主题修复。若实测超长 60 字以上单行中文脚注在 `note_span yes` 下仍撑宽画布边距，再审慎评估在 `_figset_apply_mixed` 中仅对无外框（`drawbox == 0`）的含宽字符 `note`/`caption` 追加保守 `specified_textwidth16` 补偿。

**验收**　运行用例 T5：（1）对照无脚注、短 3 行脚注、52 字长 3 行脚注三幅图，纵轴标题与 `15,000` 刻度均无重叠，左轴脊线位置相对无脚注基线偏移 `< 2 pt`；（2）图例底边至脚注顶边保持清晰正间距（`>= 4 pt`）；（3）带长脚注的双 Y 轴图、`graph hbar` 及原有无脚注 `T1`–`T3` 回归用例布局无回退。

### AP-21　修复 `figset check` 漏检横向柱图 `hbargraph_g` 灰度碰撞

**位置**　[figset.ado L2372–2388](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L2372-L2388)、[figset.ado L2411–2446](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L2411-L2446)。

**问题〔实测与静态〕**　对 2 系列横向柱图 `s5b_longcn_hbar`（与 `s5a` 使用同一套 `cblind` 数据与配色）运行 `figset check` 时，报告返回 `Bar grayscale : N/A (not a multi-series bar graph; 0 bar series)`、`r(n_bar_series) = 0`、`r(bar_gray_min_gap) = .`。底层探测证实 `graph hbar` 的对象类名为 `hbargraph_g`，其 `.barstyles[1..15]` 属性结构与 `bargraph_g` 完全一致（可直接读出 `65 162 229` 与 `233 153 91`），但 `f/figset.ado` L2373（顶层检查）及 L2418（`combinegraph_g` 子图扫描）均硬编码为 `== "bargraph_g"`，导致所有横向柱图及拼图内的横向柱图子面板完全逃过黑白印刷灰度核验。

**修复**　将 L2373 与 L2418 的类判断扩展为 `inlist("`g_class'", "bargraph_g", "hbargraph_g")`（子图对应 `_sgc`），并在诊断输出 `bar_check_scope` 中准确标注 `"graph bar"` 或 `"graph hbar"`。

**验收**　运行用例 T6：对 `s5b_longcn_hbar` 执行 `figset check` 必须返回 `r(n_bar_series) = 2` 与 `r(bar_gray_min_gap) = 24.794`（与 `s5a` 一致）；对故意构造灰度差 `< 15` 的 3 系列 `graph hbar`（以及嵌入 `graph combine` 的横向柱图子面板）均准确触发 `bar_grayscale_collision` 告警。

## 3. P1 · 实证场景排版一致性、几何精度与资产可移植性

### AP-22　补全 `by()` 分面子标题数组与 `text()` 注释的混合字体润色

**位置**　[figset.ado L3222–3305](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L3222-L3305)、[figset.ado L3904–3937](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L3904-L3937)。

**问题〔实测与静态〕**　（1）`s1c_coefplot_byopts` 与原生 `twoway, by()` 均为 `bygraph_g`，其各分面子标题挂在数组 `plotregion1.subtitle[1..k]` 下；但 `_figset_apply_mixed` L3233 只探测标量 `plotregion1.subtitle`，导致全部中文分面标题停留在默认等线体 `DengXian` 且括号内 `N=1,200` 未应用数学斜体。（2）`s5d` 中由 `text(13500 28 "...")` 生成的图内手工注释挂在 `plotregion1.textbox1`（类 `pos_textbox`）下，同样未被枚举，停留在 `DengXian` 且 `p < 0.01` 未斜体化。底层实测对 `plotregion1.subtitle[1]` 与 `plotregion1.textbox1` 调用 `gr_edit` 改写均返回 `rc = 0`。（3）标量与分面轴遍历遗漏 `grpaxis.title`、`supaxis.title`、`varaxis.title` 及 `plotregion1.xaxis2[k].title`、`plotregion1.yaxis2[k].title`。（4）`_figset_apply_mathit` L3924 仅对小写面板前缀 `(a)`–`(h)` 豁免斜体，遗漏大写 `(A)`–`(H)`。

**修复**　（1）在 `_figset_apply_mixed` 中新增 `plotregion1.subtitle[1..nsub]` 数组遍历（默认 `isbold = 0`，避免与总标题字重冲突）；（2）新增 `plotregion1.textbox1..30` 扫描（识别 `pos_textbox`/`textbox`/`sized_textbox` 并调用 `_figset_rewrite_tb`，允许中间存在空槽，连续多槽为空再中止）；（3）补齐柱图与分面副轴标题路径；（4）在 `_figset_apply_mathit` 中将 `is_bold == 1` 且处于括号内的面板编号豁免范围扩展至大写 `A`–`H`。所有新增路径沿用既有逐行校验与失败回滚机制。

**验收**　运行用例 T7：重跑 `s1c_coefplot_byopts`、原生 `twoway, by()` 与 `s5d`，核对全部 `plotregion1.subtitle[k]` 与 `plotregion1.textbox1..N` 转为 `SimSun` + `Times New Roman`、数学斜体生效、大写 `(A)` 主标题保持正体、重复执行 `figset polish` 幂等，且 `r(processed_objs)` 准确列出新增对象。

### AP-23　解决动态派生主题 `_ap6_*` 导致的 LiveGPH 跨会话与跨机退化

**位置**　[figset.ado L1622–1636](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1622-L1636)、[figset.ado L1677–1958](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1677-L1958)、[figset.ado L2944–3217](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L2944-L3217)、[figset.sthlp L202–209](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.sthlp#L202-L209)、[figset.sthlp L539–552](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.sthlp#L539-L552)。

**问题〔实测与静态〕**　当用户使用任何非默认组合（如 `preset(journal_cn)`、`style(wide)`、`palette(cblind)`）作图并通过 `formats(png pdf gph)` 保存可编辑 LiveGPH 后，`.gph` 文件头记录的是临时派生主题名（如 `_ap6_wcojd_classic`），而该文件仅存放在 `c(tmpdir)/acadpub_cache_v240` 中，且 `figset restore` 会从 `adopath` 移除该路径。冷会话探针实测直接 `graph use "s1c_coefplot_byopts.gph"` 输出 `(note: scheme _ap6_wcojd_classic not found, using s2color)`，整幅图静默退化为蓝灰底的旧版 `s2color`。凡重启 Stata、清理临时目录或发送 `.gph` 给合作者，均会复现该问题。

**修复〔含提案〕**　保留独立隔离缓存目录原则（不把派生文件混入用户 `PERSONAL/s/` 或静默污染导出目录），分两层闭环：（1）在 `figset export ..., formats(... gph)` 导出依赖动态 `_ap6_*` 主题的 `.gph` 时，打印清晰的可移植性提示，说明跨会话或移交合作者需通过本包重建主题或附带主题文件；（2）拟新增只读恢复入口 `figset use "file.gph" [, name(grname) replace]`〔提案〕：纯 Mata 读取 LiveGPH 头部声明的 `_ap6_<st1><b1><sp1><m1><h1'>_<palette>` 名称，校验命名合法性后反向解码参数并自动重建对应缓存主题挂入 `adopath`，再执行 `graph use`（遇到未知前缀或旧版 `_ap5_*` 平稳回退并提示）；（3）拟在 `figset export` 评估可选 `bundlescheme` 开关〔提案〕，供需要脱离本包向未装 `acadpub` 的外部合作者交付 `.gph` 时显式拷贝一份 `scheme-_ap6_*.scheme` 至同目录。

**验收**　运行用例 T8：用动态主题保存 `.gph`，随后执行 `figset restore` 与 `figset clearcache` 模拟全新冷会话，确认：（1）直接 `graph use` 会复现缺失提示，而调用 `figset use "t8.gph"` 无 `s2color` 退化，`._scheme.scheme_name` 精确还原且外观与原图一致；（2）默认 `export(..., formats(gph))` 不向输出目录写入多余 `.scheme` 文件并给出提示；（3）旧版静态 `acadpub` 导出的 `.gph` 及 `figset clearcache` 隔离策略均不受影响。

### AP-24　受控支持分类与系数自定义轴标签混排（`fontscope` 边界与 6 项底层护栏）

**位置**　[figset.ado L63–76](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L63-L76)、[figset.ado L967–1056](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L967-L1056)、[figset.ado L3222–3305](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L3222-L3305)。

**问题〔实测与静态〕**　在 `s1b`、`s1c`、`s4a(d)`、`s5a`、`s5b` 全部 5 幅含中文系数或分类标签的图形中，纵轴/分类轴文字全部渲染为无衬线等线体 `DengXian`，与宋体 `SimSun` 标题和图例形成明显的中文字体分裂。底层核查证实 Stata 的 `textstyle` 类本身无 `fontface` 字段（`gr_edit ... textstyle(face(SimSun))` 返回 `rc = 198`），但 `gr_edit .yaxis1.edit_tick` 与 `.grpaxis.edit_tick` 均返回 `rc = 0`，实测 `_probe_s1b_edittick.png` 成功将单条系数标签改写为宋体而不触碰全局设备字体。

**修复与工程风险护栏〔提案〕**　承接 `v2.3.0` AP-11 的范围控制思路，拟引入显式选项 `fontscope(titles | labels)`〔提案〕（**默认策略须待实测裁定**：在 5 条 14–19 字长中文标签全量加注 `{fontface ...}` 后，必须实测检验 Stata `:_length` 是否放大左轴宽度并进一步压缩绘图区；若挤压显著，则默认维持 `titles`、`labels` 作为显式 opt-in 并写明代价）。针对 Stata `tickset_g.class` 源码已暴露的 6 项陷阱，实现层强制设置全部护栏：
1. **规避规则刻度重复叠加**：`tickset_g.class` 在索引 `<= num_rule_ticks` 时会将 `edit_tick` 转为 `add_ticks` 重复追加刻度；因此仅处理显式自定义刻度，且传给 `edit_tick` 的索引必须带偏移 `num_rule_ticks + i`。
2. **保护数值轴与 `valuelabel`**：仅改写 `.major.ticks[i][2]` 非空且含非 ASCII 字符的条目，纯数字轴与空 `[2]` 衍生标签一律跳过，保持 `Helvetica` 刻度不变。
3. **规避 `nodraw` 为空陷阱**：不读取仅在绘制期填充的 `dlg_tickpos`/`dlg_ticklabel`，改为直接读取建图期即存在的 `.major.ticks[i][1]`（位置）与 `.major.ticks[i][2]`（标签文本）。
4. **保持非整数柱心精度**：`graph bar`/`hbar` 分类坐标为浮点值（如 `9.685039370078741`），写回时须以 `%21.15g` 全精度传递坐标，防止柱签偏心或触发 `rescale` 改变轴域。
5. **多行标签与幂等回滚**：先用 `gettoken` 探测多行引号刻度并安全跳过（或逐行拆分重拼），在内存中全量校验后再写回；任一条失败即按原 `(pos_i, orig_lbl_i)` 全量恢复；二次 `polish` 依赖 `_figset_unwrap_own` 保持 100% 幂等。
6. **覆盖范围**：涵盖 `yaxis1`、`xaxis1`、`grpaxis`、`supaxis`、`varaxis` 以及 `bygraph_g` 下的 `plotregion1.yaxis1[k]`、`plotregion1.xaxis1[k]`。

**验收**　运行用例 T6：在 `s1b`、`s1c`、`s5a`、`s5b`、`s4a(d)`、带 `valuelabel` 数值轴及 `nodraw` 建图上分别验证：（1）开启 `fontscope(labels)` 后中文分类/系数轴转为 `SimSun`，PDF 不再因分类轴嵌入 `DengXian`；（2）数值刻度零重复且留在 `Helvetica`；（3）`hbar` 条形中心坐标偏移 `< 1e-12`；（4）二次 `polish` 幂等，模拟失败可完整回滚；（5）记录全量改写前后的绘图区宽度变化供默认值拍板。

### AP-25　修复短破折号 `–` 误划入中文字体并明确 PDF Base-14 符号回退边界

**位置**　[figset.ado L3846–3865](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L3846-L3865)、[figset.sthlp L739–765](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.sthlp#L739-L765)。

**问题〔实测与静态〕**　`raw_smcl_dump.txt` 实测证实，年份区间 `2015–2018`、`2018–2020` 中的 en-dash `–`（U+2013，码点 8211）因不在 `_figset_is_en_char()` 放行的 3 字节码段（8592–9215）内，被切为 `{fontface "Times New Roman":2018}{fontface SimSun:–}{fontface "Times New Roman":2020 }`；宋体以全角方框绘制 `–`，在 `s4b`、`s5a`、`s5b`、`s5d` 中均造成数字间刺眼的宽空隙。同时，直接解析 `s5d` PDF 内容流确认：Stata Windows PDF 导出器将 `"Times New Roman"` 映射为无嵌入 Base-14 Type-1 字体且仅接受 7-bit ASCII（`0x20–0x7E`），故 `×`（U+00D7）、`°`（U+00B0）、`τ`（U+03C4）、`Δ`（U+0394）与 `−`（U+2212）均不可避免地回退至系统 TrueType（实测为 `DengXian` 或 `AgencyFB-Reg`）。

**修复**　（1）在 `_figset_is_en_char()` 中仅将 U+2013（`–`，`cp == 8211`）纳入西文字符集，**刻意保留 U+2014（中文破折号 `——`）留在 `SimSun`**，以免截断中文长破折号；（2）实测改写后 `2015–2018` 在 Windows PNG 与 PDF 中的实际渲染与回退落点字体（若在 PDF 中异常落入窄体 `AgencyFB-Reg`，须记录并权衡是否采用其他提示方案）；（3）在 `figset.sthlp` 明确说明：若投稿要求 PDF 内希腊字母、乘号、负号与正文西文同字体完全嵌入、杜绝 Base-14 回退，应显式指定真 TrueType 西文衬线体（如 `enfont("Georgia")` 或 `enfont("Cambria")`）。

**验收**　运行用例 T5：目视与 PDF 流双检 `2010–2023`、`2018–2020` 及中文 `——`；年份区间在 PNG 与 PDF 中不再出现全角大缝隙，中文破折号保持宋体连贯，且 `enfont("Georgia")` 对照图可验证非 Base-14 完整嵌入行为。

### AP-26　修正 `_figset_polish_legend` 长宽比判定偏差与窄绘图区可用宽度高估

**位置**　[figset.ado L1456–1462](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1456-L1462)、[figset.ado L1529–1574](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1529-L1574)、[figset.sthlp L281–282](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.sthlp#L281-L282)。

**问题〔静态与实测〕**　独立源码复核发现图例排版存在两处隐藏几何缺陷：（1）`figset.sthlp` L281 宣称宽画布放大条件为 `xsize >= 6.4` 且 `aspect >= 1.85`，但 `f/figset.ado` L1459–1462 只检查了 `dxsz >= 6.4` 与 `dxsz >= 7.0`，完全遗漏长宽比判断，导致 `7.2 × 3.5` 横幅合图（`s4b`，长宽比 `2.06`）被误判为 `slides`（1.12× 键宽）而非 `wide`（1.60×），而 `6.5 × 5.0` 高图反而被当作 `wide`；（2）L1457 将底端可用宽度固定为 `avail_gm = 100 * (0.84 * dxsz / gmin)`，未考虑 `legend_span no` 下左侧超长中文标签对绘图区的挤压——在 `s1b` 横向 `coefplot` 中绘图区仅占右半幅面约 52% 宽，高估可用宽度在图例稍长时即会导致最右项冲出画布边界。

**修复**　（1）统一代码与文档口径：`aspect = dxsz / dysz`，`is_wide = (dxsz >= 6.4 & aspect >= 1.85)`，`is_slides = (dxsz >= 7.0 & aspect < 1.85)`（同时回归核验 `s4b` 共享图例效果）；（2）当目标图非侧边/内置图例、未启用 `legend_span` 且 `plotregion1.xsize_ren` 可读且有效（`> 0`）时，结合绘图区实际渲染宽度及右侧可用安全边界收紧 `avail_gm` 上限，防止横向 `coefplot`/`hbar` 自动分列溢出右界；在 `nodraw` 无法读取 `xsize_ren` 时平稳退回既有估算公式。

**验收**　运行用例 T6：覆盖 `6.5 × 5.0`、`7.2 × 3.5`（`s4b`）、`7.2 × 4.5`（`slides`）三类画布与横向 `coefplot` 超长 3 项图例压测，断言长宽比分支与 `figset.sthlp` 严格一致，自动分列后无图例文字越出右边界。

### AP-27　为 `combinegraph_g` 增加未润色子图只读检测与非破坏性提示

**位置**　[figset.ado L854–1083](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L854-L1083)、[figset.ado L2411–2446](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L2411-L2446)。

**问题〔实测与静态〕**　在反例 `s4d_combine_unpolished_sub` 中，两幅子图未预先执行 `polish` 即合并；随后对外层合图执行 `figset polish` 仅处理了总标题（`n_proc = 1`）即以 `rc = 0` 静默结束，随后的 `figset check` 亦返回 `status: ok`（`n_warn = 0`），而成图子面板内全部残留等线体文字、未斜体变量与宽间距偏左中文图例。

**修复**　**坚守既有非破坏契约**：`figset polish` 默认绝不静默递归修改已嵌入 `combinegraph_g` 内的子图（因合图子面板已冻结 `iscale()` 与内部网格，外层强改子图图例易破坏已精调布局）。改为增加只读巡检：当目标图为 `combinegraph_g` 且开启混排模式（`FIGSET_MIXED == "1"`）或运行 `figset check` 时，只读扫描 `plotregion1.graph1..12` 的 `title`、`xaxis1.title`、`yaxis1.title` 与 `legend.plotregion1.label[1]`，若发现子图含非 ASCII 文本却无 `{fontface ` 标记，或含宽字符图例却未设置紧凑 `specified_textwidth16`（`< 0`），则在 `polish` 控制台打印可操作提示（指明具体子图序号，提醒先对各子图执行 `figset polish` 再拼图），并在 `figset check` 中记为 `combine_unpolished_subgraphs` 警告（对纯英文且无宽字符图例的子图避免误报）。

**验收**　运行用例 T8：对已预先润色子图的 `s4a`、`s4b`、`s4c` 零误报且子图内容零改动；对未预先润色的 `s4d`，`polish` 打印明确提醒，`check` 返回 `combine_unpolished_subgraphs` 告警。

### AP-34　提升数值标注默认字号并规范堆叠柱图薄段标注策略

**位置**　[scheme-acadpub.scheme L77–107](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/s/scheme-acadpub.scheme#L77-L107)、[figset.sthlp L212–340](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.sthlp#L212-L340)。

**问题〔实测与静态〕**　结合用户提供的两版带数值标签堆叠柱图，在 `v2.4.0` 宽幅默认配置（`style(wide)` / `preset(journal_cn)`，`6.80 × 3.30 in`）下复现原生 `graph bar, stack blabel(bar, position(center))`（不显式降字号）：`figset check` 实测默认柱值标签仅 `7.25 pt`、缩至 160 mm 版心后跌至 **`6.72 pt < 7 pt`**，开箱即触发本包自身的 `min_font_size` 告警。核对源码确认 `scheme-acadpub.scheme` 中 `gsize label 2.85`（`6.27 pt @ 160 mm`）、`gsize plabel / pbarlabel / small_label 3.05`（`6.72 pt @ 160 mm`）、`gsize text_option 3.15`（`6.93 pt @ 160 mm`）且缺失 `gsize pboxlabel`（继承 `s2color` 的更小值 `small`）。同时，当堆叠柱顶部薄段仅占总高 2%–5% 时，强行将 `position(center)` 塞入薄段会压穿上下边框；将薄段数值移至柱顶外侧（参考用户第 4 图）则清晰利落。另经复现核实，用户旧版三图中的中文图例偏右与列距不均已在 `v2.4.0`（AP-12）彻底解决（复现的 2 项盒箱图例与 3 项堆叠柱图例均已严格居中）。

**修复**　（1）将 `scheme-acadpub.scheme` 中默认标注字号系统性校准至 160 mm 版宽不低于 7 pt：`gsize label 3.20`、`gsize plabel 3.22`、`gsize pbarlabel 3.22`、`gsize pboxlabel 3.22`、`gsize small_label 3.22`、`gsize text_option 3.24`、`gsize note 3.05`、`gsize barlabel_gap 1.15`；（2）在帮助文档与示例中添加“堆叠柱图混合内外标注”推荐模板（高段保留内部居中标注，薄顶段改用 `twoway scatter ..., msymbol(none) mlabel(...) mlabpos(12)` 置于柱顶外侧）。

**验收**　重跑复现堆叠柱图与 `s5a`/`s5b` 默认 `blabel(bar)`（不传 `vsmall`），验证 160 mm 折算字号 `>= 7.0 pt`、`figset check` 不再因默认标注触发 `min_font_size`，且柱顶外置标注间距匀称、不压柱框。

## 4. P2 · 诊断升级、社区包互操作与测试基建纠偏

### AP-28　升级 `figset check`：上下标分离、对象溯源、CJK 分裂、放大情景与裁切检测

**位置**　[figset.ado L2533–2640](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L2533-L2640)、[figset.ado L2716–2775](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L2716-L2775)、[figset.ado L2799–2843](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L2799-L2843)、[figset.ado L4894–4908](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L4894-L4908)、[figset.ado L5032–5148](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L5032-L5148)。

**问题〔实测与静态〕**　19 场景压测集中暴露出 `figset check` 5 处诊断精度不足：（1）`s5d` 中脚注 `R{sup:2}` 的 `4.09 pt` 上标 `'2'` 直接触发了 `min_font_size`（`@160mm = 3.78 pt`），掩盖了真实正文最小字号（脚注 `7.01 pt`、刻度 `7.70 pt`），且报告不给出触发对象的字体与文本片段；（2）纯 Mata 已解析出 PDF 嵌入字体表，但未检出 `SimSun` 与 `DengXian` 共存的真中文字体分裂；（3）`s5c`（`compact` `4.45 × 3.35 in` = `113 mm`）在默认 `printwidth(160)` 下处于 `1.416×` **放大情景**，导致 `png_low_print_dpi` 告警与虚高字号 `11.43 pt` 易误导用户；（4）未检出 `s5a` 左端斜排裁切与 `s5d` 右端 `text()` 裁切；（5）`_figset_check_pdf_meta` L4900 解析 `/Font << ... >>` 依赖 `R` 与 `>>` 间有空格，属防御性解析缺口。

**修复**　（1）**最小字号溯源与上下标分离（Windows `.NET` 内容流）**：记录并输出最小字号对应的字体名与文本摘要（`r(pdf_min_font_name)`、`r(pdf_min_font_text)`）；依据严格几何护栏区分上下标——**仅当**某短片段（1–3 字符）存在同行紧邻左侧（水平间距 `< 0.5 * body_pt`）、字号更大（自身占其 `0.50..0.75×`）且基线偏移 `±0.15..0.85 * body_pt` 的主体字符（如 `R` 紧接 `2`）时归入 `script_min_pt`，确保孤立柱顶小字（如 `s5a` 的 `49.7`）永不误归上下标；`min_font_size` 警告基于正文 `body_min_pt` 判定，并将 `script_min_pt` 分列展示。（2）**CJK 字体分裂检测**：Windows 下结合内容流仅当系统回退字体承载实际 CJK 汉字（`U+4E00–U+9FFF` 等）时触发 `pdf_cjk_font_split` 并附前 3 个样本片段，自动过滤仅含 `τ`/`×` 的 Base-14 符号回退；非 Windows 平台无法解压流时降级为提示性信息并显式标注“未分离符号回退”。（3）**放大情景提示**：当 `scale_factor > 1.02` 时，在 Section 3 显式提示当前处于放大情景，建议紧凑/方形图按实际单栏或子图版宽传入 `printwidth()`。（4）**边缘裁切检测（Windows 流读回）**：在正确推进同 `BT` 块内 `Tm` 位移的前提下，对超出 `/MediaBox` 超过 `0.5 pt` 的文本触发 `pdf_text_clipped`。（5）加固 `_figset_check_pdf_meta` L4900 的 `/Font` 字典正则，兼容无空格的 `0 R>>`。非 Windows 平台对流依赖项仍严格标为 `unchecked`，绝不误报 `ok`。

**验收**　运行用例 T5 与 T6：`s5d` 分别报告正文最小 `7.01 pt`（指出 `note`）与上标 `4.09 pt`（`'2'`）并捕获右边界 `text()` 裁切；`s5a` 捕获左边界裁切且不将 `49.7` 误判为上标；`s1a`/`s3a`/`s3b`/`s4c`/`s5c` 不触发 `pdf_cjk_font_split` 误报；`s5c` 显式标出 `1.416×` 放大情景；非 Windows 降级路径通过测试模式模拟验证。

### AP-29　完善 `binscatter` / `binscatter2` / `binsreg` 配色互操作范式与文档边界

**位置**　[figset.ado L1965–2058](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1965-L2058)、[figset.sthlp L212–259](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.sthlp#L212-L259)、双语 README。

**问题〔实测〕**　`s2a`–`s2e` 实测证实，三个主流分箱散点社区包（`binscatter 7.02`、`binscatter2 0.91`、`binsreg 2.2`）在默认调用下均显式传入硬编码旧版 `s2color` 配色（`navy`、`maroon`、`forest_green`），直接覆盖 `acadpub` 活跃主题——尤其在 `palette(cblind)` 下造成红绿并存、色盲安全彻底失效。进一步语法实测显示三者传参接口各不相同：`binscatter2` 接受引号 RGB（`colors("`r(c1)'" ...)`）；`binsreg` 会按空格拆词普通引号 RGB，必须传入复合引号 RGB（``bycolors(`""`r(c1)'""' ...)``，实测渲染精确命中 `0 104 176`）；而 `binscatter 7.02` 对引号 RGB、复合引号（`rc = 198`）、`p1 p2 p3` 及 `#0068b0` 全部失效或回落为黑色，仅接受单词命名颜色样式。

**修复**　不修改任何第三方包源码、不引入运行时依赖：（1）在 `figset.sthlp` 与双语 README 中新增“第三方命令配色互操作对照表”，直接给出经实测验证的可复制调用模板——`coefplot` 自动继承、`binscatter2` 用引号 `r(c#)`、`binsreg` 用复合引号 `r(c#)`、`binscatter 7.02` 用 `savedata()` 导出后配合原生 `twoway` 绘图以完整保留 `cblind`/`mono` 与圆润珠光散点；（2）评估在只读 `figset colors` 返回值中增补现成的复合引号字符串 `r(colors_binsreg)` 或保持文档清晰范式（不默认向安装包增加几十个微型 `color-ap_*.style` 静态文件，避免包体积和跨机耦合膨胀）。

**验收**　运行条件测试用例 T9：在已安装对应社区包的环境中，断言 `binscatter2` 与 `binsreg` 传入 `figset colors, palette(cblind)` 返回值后，实际成图及 PDF 序列 RGB 与 `cblind` 通道误差 `<= 1`；未安装包时明确记为 `SKIPPED (not installed)`，不阻断核心回归。

### AP-30　修复压测审计脚本 `audit_v250_artifacts.ps1` 误差并固化 `T5`–`T9` 回归体系

**位置**　`tests/audit_v250_artifacts.ps1` L230–332、`tests/stress_v250_scenarios.do` L2 及 L101、新增 `tests/test_v250_*.do`。

**问题〔实测与静态〕**　独立第三方核验发现本轮压测的外部 PowerShell 审计脚本自身存在 3 类误报与 1 处漏报：（1）在单个 `BT...ET` 块内连续出现多个 `Tj` 时未按字宽推进 `$tm[4]/$tm[5]`，导致 10 例同行字体切换产生伪 `TEXT_OVERLAP` 告警，并因此漏报了 `s5d` 右上 `text()` 末尾 `1)` 的真实右边缘裁切；（2）图例偏移启发式仅假定单面板底轴，对无图例分面图（`s1c`）、多面板合图（`s4a`/`s4b`/`s4d`）及长 3 行脚注图（`s5d`）全部报出失真大偏移；（3）未区分 `CJK_FONT_SPLIT` 中的真汉字回退（7 例）与仅含 `τ`/`×` 的 Base-14 符号回退（5 例）。此外，`tests/stress_v250_scenarios.do` 注释与标题仍写“16/18”，与实际 19 个用例不符。

**修复**　（1）在 `audit_v250_artifacts.ps1` 处理每个 `Tj` 后按文本方向与估算字宽推进 `$tm[4]/$tm[5]`；（2）对检出 `>= 2` 条主横轴的多面板/分面图跳过单轴图例偏移启发式并标注 `N/A (multi-panel)`，单图亦过滤下方脚注行；（3）将 `CjkSplit` 拆分为 `CjkTextSplit`（回退字体含 `U+4E00–U+9FFF` 等汉字）与 `SymbolFallback`；（4）修正 `stress_v250_scenarios.do` 计数说明为 19，并按第 6 节将核心断言固化为隔离回归脚本 `T5`–`T9`。

**验收**　重跑修订后的 `audit_v250_artifacts.ps1` 核验既有 19 份 PDF：`s1a`/`s1b`/`s1c`/`s2e`/`s4a`/`s4c`/`s4d`/`s5a`/`s5c` 伪重叠清零，`s5d` 的纵轴压字与右边界 `text()` 裁切均被准确检出，`s5d` 图例偏移回落至约 `−1.4%`，汉字分裂与符号回退精确分离为 7 例与 5 例。

### AP-32　优化二维热力/等高线图默认样式、`clegend` 色条与 `ztitle` 混排

**位置**　[scheme-acadpub.scheme L635–648](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/s/scheme-acadpub.scheme#L635-L648)、[figset.ado L1905–1906](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1905-L1906)、[figset.ado L3232–3272](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L3232-L3272)。

**问题〔实测与静态〕**　复现二维等高线/热力矩阵图（`_diag_u1_contour_v240.png`）并对照用户上传的 5×5 分位热力图发现 4 处可显著美化的默认细节：（1）右侧色条宽度继承 `s2color` 的 `gsize clegend_width huge`，显得粗重，且 `ztitle` 与色条数字紧贴；（2）`_figset_apply_mixed` 未枚举色条标题对象（`clegend.zaxis.title` / `plegend`），导致色条标题中的 `APW` 等英文仍留在无衬线字体；（3）默认 `contour_begin "218 224 231"` 起始明度偏灰，色阶动态范围偏窄；（4）使用 `twoway area` / `heatplot` 风格绘制热力块时，若未显式覆盖透明度与线宽，易继承 `p#area` 的 `%25` 极浅填充与 `0.46` 粗深边框，造成色块与右侧饱和色条视觉脱节，且默认水平网格线会从矩阵边缘外漏。

**修复**　（1）在 `scheme-acadpub.scheme` 中精调 `clegend` 色条：`gsize clegend_width 4.2`（修长利落）、`margin clegend "1.6 1.0 0 0"`、`margin cleg_title "1.0 0 0 0"`，并将 `classic` 基础 `contour_begin` 提亮至 `"238 243 248"`（同步调整 `_figset_palette_derive` 的浅色端混合系数 `0.84 -> 0.90` 拓宽连续色阶明度跨度）；（2）在 `_figset_apply_mixed` 中新增 `clegend.zaxis.title` 与 `plegend.title` 探测及混排改写；（3）不破坏 `p#area` 在核密度阴影图（展板 8）上的通透效果，在帮助文档与示例库补充零依赖原生二维热力矩阵图推荐写法（`twoway rbar` / `contour` + `ylabel(, nogrid)` + 细白缝分隔格）。

**验收**　对比优化前后二维等高线与 5×5 分位热力矩阵图：色条纤细、刻度与 `ztitle` 间距舒适、`ztitle` 完整套用 `SimSun` + `Times New Roman`，且核密度阴影图外观无回退。

### AP-33　美化原生 `graph box` 盒箱图默认样式（分系列边框、离群点与中位线层次）

**位置**　[scheme-acadpub.scheme L504–523](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/s/scheme-acadpub.scheme#L504-L523)、[figset.ado L1854–1882](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/f/figset.ado#L1854-L1882)。

**问题〔实测与静态〕**　核查 `board_01_classic_p2.png`（图 9）与复现盒箱图 `_diag_u2_box_v240.png` 确认：（1）`scheme-acadpub.scheme` 仅设了统一黑灰边框 `color pboxline "17 24 39"` 与单一线宽 `0.30`，未给 `p1boxline..p15boxline` 配分系列深色描边，导致箱框、须线、中位线完全同色同粗，缺少视觉重心；（2）未声明 `symbolsize p1box..p15box` 与 `color p#boxmarkfill`，离群点继承了 `1.42–1.46` 的巨大实心散点，密集分布时糊成黑块；（3）`relsize box_fence` 继承 `67pct` 偏宽，箱体与须帽比例不够精炼。此外，用户上传的第二幅图因在非等距横轴（`20, 25, 30, 35, 40, 42`）上手工叠加 `twoway rcap + rbar + scatter` 而未固定 `pstyle()`，导致同一组箱体的须线、箱体、中位线步进了 3 种冲突色。

**修复**　（1）在 `scheme-acadpub.scheme` 与 `_figset_build_apply_scheme` 中为 `p1boxline..p15boxline` 赋予与 `p#barline` 同源的系列加深描边，保持箱体填充柔和通透（`%80`）、中位线更清晰醒目（`linewidth pbox 0.30` 配合更细的须线与精致帽宽 `relsize box_fence 52pct`、`box_gap 26pct`、`box_groupgap 110pct`）；（2）显式收紧离群点为 `symbolsize p1box..p15box 0.90` 并设柔和半透填充 `p#boxmarkfill`（`%65`）+ 同系列描边 `p#boxmarkline`，避免黑柱堆叠；（3）在帮助文档补充“非等距数值横轴手工 `twoway` 盒箱图”同色组配色范式（使用 `pstyle(p1)` / `figset colors` 保持箱体、须线、中位线同色系协调）。

**验收**　在原生多组盒箱图（含密集离群点，覆盖 `classic`/`cblind`/`mono`）上前后目视对比：箱框与同系列填充协调、中位线一眼可辨、离群点清爽不糊团，且既有 24 幅展板重新渲染后观感明显提升。

## 5. P3 · 审慎评估项与明确否决项

### AP-31　横向长标签图标题居中策略（维持默认 `title_span no`，文档引导原生 `span`）

**位置**　[scheme-acadpub.scheme L32](https://github.com/probmetrics/stata-acadpub/blob/86feab6cdb769921d98167676928d9f07174faab/s/scheme-acadpub.scheme#L32)、`f/figset.sthlp`。

**评估〔实测与静态〕**　在 `s1b_coefplot_multi_horiz` 与 `s5b_longcn_hbar` 中，左侧 14–19 字长中文标签占去约 42%–45% 画布宽，默认 `yesno title_span no` 使标题居中于右半绘图区，视觉略偏右。但若将全局方案改为 `yesno title_span yes`，所有常规单 Y 轴竖向图（左轴占 10%–14%、右侧开放无轴）的标题会相对绘图区视觉重心向左偏出 5%–7%，破坏 `v2.3.0`/`v2.4.0` 已验收的常规图排版平衡。因此建议**维持 `yesno title_span no` 默认不变**，仅在帮助文档与横向长标签示例中明确推荐作者显式写 `title("...", span)`（必要时配合 `legend(..., span)`）。

### 明确否决项：禁止在 `figset polish` 中自动关闭双 Y 轴 `yaxis2` 网格

**反证依据〔实测与静态〕**　初步排查曾怀疑 `scheme-acadpub.scheme` L134 的 `yesno draw_major_vgrid yes` 会在非对齐双 Y 轴图上画出冲突的双重水平网格。但独立第三方评审直接核查了 Stata 18 基础源码 `twowaygraph_g.class` L827–828（`local axlook = cond(m==1, "vertical_default", "vertical_nogrid")`）与 `axisstyle-vertical_nogrid.style`（`set draw_major_grid no`），并对非对齐双 Y 轴探针图 `_probe_dualy_clash_before.png`（未写 `nogrid`）与 `_probe_dualy_clash_after.png`（手工隐藏 `yaxis2` 网格）计算了逐字节 SHA256 与像素行扫描：两图哈希完全相同（`85E7D100ED3D46AF5E1611A44EF07A2FA9CE63C6E7600C7891513E50CF9CA5F7`），全图仅有左轴 5 条水平网格线（`y = 82, 222, 361, 500, 640 px`），右轴默认**从未绘制冲突网格**。若在 `polish` 中强行关闭 `yaxis2` 网格，不仅毫无收益，反而会静默破坏用户显式指定的 `ylabel(..., axis(2) grid)`。该项正式否决，并在 T7 中加入反回归锁定。

## 6. 可重复验证的回归用例（`T5`–`T9`）

以下用例承接 `v2.3.0` 的 `T1`–`T4`，全部在隔离环境中运行：仅用确定性模拟数据或 Stata 内置数据、零外部下载、独立输出目录、退出前验证宿主 `c(scheme)` 与设备字体零污染，并逐项做非零码与读回断言。

### T5　长中文脚注护栏、短破折号切分与 `check` 精细诊断（覆盖 AP-20、AP-25、AP-28）

1. 以同一组 `sysuse auto` 24 观测子样本分别绘制无脚注、短 3 行脚注、52 字长 3 行中文脚注（含 `R{sup:2}`、`2010–2023`、`——`、`text()`）三幅图，经 `figset polish` 后导出 PNG 与 PDF。
2. 读回 PDF 坐标与成图，断言三幅图的纵轴标题与 `15,000` 刻度均零重叠、左轴脊线偏差 `< 2 pt`、图例与脚注间保持正间距（`>= 4 pt`）；核验 `2010–2023` 无全角宽缝且中文 `——` 留在 `SimSun`。
3. 对长脚注图、斜排截断竖柱图（`s5a` 类）与 `enfont("Georgia")` 对照图分别执行 `figset check`，断言：（a）正文最小字号 `body_min_pt` 与上标 `script_min_pt` 分别输出且不因 `R{sup:2}` 误报正文小字；（b）`s5a` 的 `49.7` 不被误归上标；（c）准确捕获左边界与右边界 `text()` 裁切；（d）`compact` 图按 `printwidth(160)` 检查时显式标出放大情景。

### T6　`hbargraph_g` 灰度核验、分类轴混排与图例几何（覆盖 AP-21、AP-24、AP-26）

1. 绘制 2 系列 `cblind` 横向柱图、故意构造灰度差 `< 15` 的 3 系列横向柱图，以及内嵌横向柱图的 1×2 合图，断言 `figset check` 准确识别 `hbargraph_g` 并返回非空 `r(n_bar_series)` 与 `r(bar_gray_min_gap)`，碰撞组正确触发 `bar_grayscale_collision`。
2. 对横向长中文标签图（含 `graph hbar` 非整数柱心坐标）、带 `valuelabel` 的数值轴、`nodraw` 建图，测试 `fontscope(labels)` 与默认 `fontscope(titles)`：断言中文自定义轴标签转为 `SimSun`、数值刻度保持 `Helvetica` 且零重复、`hbar` 柱心坐标偏移 `< 1e-12`、二次 `polish` 幂等、模拟中途失败可完整回滚，并记录绘图区宽度变化。
3. 在 `6.5 × 5.0`、`7.2 × 3.5`、`7.2 × 4.5` 三类画布及左侧长标签窄绘图区图上测试自动图例分列，断言长宽比分支与文档一致且图例不越右边界。

### T7　分面 `bygraph_g`、`text()` 注释与双 Y 轴反回归（覆盖 AP-22 与双 Y 否决项）

1. 绘制原生 `twoway, by()` 与含 2 条 `text()` 注释及大写 `(A)` 标题的图，断言 `plotregion1.subtitle[1..2]` 与 `plotregion1.textbox1..2` 全部转为 `SimSun` + `Times New Roman`，`(A)` 保持正体，重复 `polish` 幂等。
2. 绘制非对齐刻度双 Y 轴对照图：（a）未写 `nogrid` 的默认双 Y 轴图；（b）显式写 `ylabel(0(10)30, axis(2) grid)` 的双 Y 轴图。断言（a）默认无右轴冲突网格，（b）经 `figset polish` 后用户显式开启的右轴网格完整保留。

### T8　LiveGPH 跨会话可移植性与 `combinegraph_g` 巡检（覆盖 AP-23、AP-27）

1. 用动态主题 `_ap6_wcojd_classic` 绘图并 `figset export ..., formats(png pdf gph)`，确认输出目录无多余 `.scheme` 文件且打印跨会话提示；随后执行 `figset restore` 与 `figset clearcache` 模拟全新冷会话，调用 `figset use` 重新打开该 `.gph`，断言 `._scheme.scheme_name == "_ap6_wcojd_classic"` 且无 `s2color` 退化。
2. 对照“先润色子图再合图”与“未润色子图直接合图”两幅 `combinegraph_g`，断言 `polish` 与 `check` 仅对后者发出未润色子图提醒/告警，且均不破坏已润色子图内容。

### T9　第三方社区包互操作条件测试（覆盖 AP-29，与核心回归解耦）

启动前通过 `capture which` 逐一探测 `coefplot`、`binscatter`、`binscatter2`、`binsreg`、`grc1leg2`：未安装者明确记为 `SKIPPED (not installed)`，不得导致套件报错。已安装者分别验证：（1）`coefplot` 自动继承活跃调色板与分面子标题混排；（2）`binscatter2` 传引号 `r(c1..c3)` 与 `binsreg` 传复合引号 `r(c1..c3)` 后，图对象及 PDF RGB 与 `palette(cblind)` 误差 `<= 1`；（3）`grc1leg2` 共享图例经 `figset polish` 居中且 `rc = 0`。

## 7. 19 场景实测基线与独立复核汇总

### 7.1 压测环境与 19 场景量化基线（基线版本 `v2.4.0` / `86feab6`）

全部 19 例在 Windows Stata 18.0（已装 `coefplot 1.8.8`、`binscatter 7.02`、`binscatter2 0.91`、`binsreg 2.2`、`grc1leg2 2.26`）下由 `tests/stress_v250_scenarios.do` 运行，全部以 `plot_rc = polish_rc = export_rc = check_rc = 0` 完成，退出后宿主 `graph set pdf` 与 `graph set svg` 设备字体零变动。下表合并了 `stress_run_summary.csv`、`stress_artifact_audit.csv` 与独立第三方逐图/PDF 流复核后的降噪实证结果（`figset check` 与外部脚本对原始最小字号的读数完全一致，`chk_diff_pt = 0`）：

| 用例编号 | 模块 | 画布 (in) | 原始最小字号 / 160 mm 折算 (pt) | `check` 状态与告警 | 降噪后真实问题归类〔实测〕 |
|---|---|---|---:|---|---|
| `s1a_coefplot_event` | S1 `coefplot` | 6.8×3.3 | 7.70 / 7.13 | `ok` | 中文无分裂；仅 `τ`、`−` 触发 Base-14 符号回退（`DengXian` / `AgencyFB-Reg`） |
| `s1b_coefplot_multi_horiz` | S1 `coefplot` | 6.8×3.3 | 7.70 / 7.13 | `ok` | 横向 5 条中文系数标签留在 `DengXian`（真分裂）；窄绘图区标题偏右 |
| `s1c_coefplot_byopts` | S1 `coefplot` | 6.8×3.3 | 6.55 / 6.07 | `warn` (`min_font_size`) | 分面子标题 `plotregion1.subtitle[1..2]` 与系数轴均未润色（真分裂）；分面默认小字 |
| `s2a_binscatter_basic` | S2 `binscatter` | 6.8×3.3 | 7.70 / 7.13 | `ok` | 第三方包硬编码 `navy`/`maroon`，覆盖 `acadpub` 配色 |
| `s2b_binscatter_by_longcn` | S2 `binscatter` | 6.8×3.3 | 7.70 / 7.13 | `ok` | 第三方包硬编码红绿蓝，覆盖 `palette(cblind)` 致色盲安全失效 |
| `s2c_binscatter_rd` | S2 `binscatter` | 6.8×3.3 | 7.70 / 7.13 | `ok` | 第三方包硬编码 `navy`/`maroon` |
| `s2d_binscatter2_by` | S2 `binscatter2` | 6.8×3.3 | 7.70 / 7.13 | `ok` | 默认硬编码覆盖 `cblind`；传引号 `r(c#)` 可解 |
| `s2e_binsreg_cb_ci` | S2 `binsreg` | 6.8×3.3 | 7.70 / 7.13 | `ok` | 默认硬编码覆盖 `classic`；传复合引号 `r(c#)` 实测命中 `0 104 176` |
| `s3a_dualy_hist_line` | S3 双 Y 轴 | 6.8×3.3 | 7.70 / 7.13 | `ok` | 整体正常；仅 `τ` 触发 Base-14 符号回退 |
| `s3b_dualy_lines_cblind` | S3 双 Y 轴 | 6.8×3.3 | 7.70 / 7.13 | `ok` | 整体正常；仅 `×` 触发 Base-14 符号回退 |
| `s3c_dualy_bar_line` | S3 双 Y 轴 | 6.8×3.3 | 7.70 / 7.13 | `ok` | 柱体灰度差 `24.79`，黑白核验图清晰，零问题 |
| `s4a_combine_2x2_mixed` | S4 合图 | 7.2×5.4 | 5.51 / 4.82 | `warn` (`min_font_size`) | 子图 d 柱图分类轴留在 `DengXian`（真分裂）；2×2 + `vsmall` 柱值过小 |
| `s4b_grc1leg2_shared` | S4 `grc1leg2` | 7.2×3.5 | 6.95 / 6.08 | `warn` (`min_font_size`) | 共享图例居中良好；年份 `2015–2018` 宽缝；`7.2×3.5` 被误判为 `slides` 键宽；缩印图例字偏小 |
| `s4c_combine_1x3_wide` | S4 合图 | 8.4×3.0 | 6.88 / 5.16 | `warn` (`min_font_size`) | 8.4 in 三连图压至 160 mm 缩字明显；仅 `×` 符号回退 |
| `s4d_combine_unpolished_sub` | S4 合图反例 | 7.2×3.2 | 8.10 / 7.09 | `ok` | 未润色子图全部残留 `DengXian` 与未居中图例，但 `polish` 与 `check` 均无提醒 |
| `s5a_longcn_vbar_angle` | S5 长标签 | 6.8×3.3 | 4.96 / 4.59 | `warn` (`min_font_size`) | 分类轴留在 `DengXian`（真分裂）；首条斜排标签左截断（`x = −4.3 pt`）；`2018–2020` 宽缝；柱值 `vsmall` 偏小 |
| `s5b_longcn_hbar` | S5 长标签 | 6.8×3.3 | 4.96 / 4.59 | `warn` (`min_font_size`) | **漏检 `hbargraph_g` 灰度（`n_bar_series = 0`）**；分类轴留在 `DengXian`（真分裂）；`2018–2020` 宽缝；标题偏右 |
| `s5c_longcn_legend_compact` | S5 长标签 | 4.45×3.35 | 8.08 / 11.43 | `warn` (`png_low_print_dpi`) | 4 项超长中英图例自动折为 1 列居中无裁切；113 mm 紧凑图按 160 mm 放大 `1.416×` 引发低 DPI 误读 |
| `s5d_longcn_multiline_notes` | S5 长标签 | 6.8×3.3 | 4.09 / 3.78 | `warn` (`min_font_size`) | **长中文 `note` 致 `ytitle` 压穿 `15,000`**；图例紧贴脚注；`text()` 留 `DengXian` 且右裁切；`R{sup:2}` 上标 `'2'` 误报 `min_font_size`；`2010–2023` 宽缝 |

### 7.2 审计脚本降噪摘要与未测边界声明

**审计脚本伪阳性与漏报汇总〔实测〕。** 经独立解压 PDF 内容流并逐图目检，`audit_v250_artifacts.ps1` 原始报出的 11 例 `TEXT_OVERLAP` 中有 10 例为未推进同 `BT` 块内 `Tm` 位移造成的伪阳性（仅 `s5d` 真实重叠），并因同一原因漏报了 `s5d` 右上 `text()` 的真实裁切；5 例 `Legend approx bottom offset` 大偏移全部为多面板/无图例/多行脚注导致的启发式伪阳性（`s5d` 实际偏移仅约 `−1.4%`）；12 例 `CJK_FONT_SPLIT` 中实为 7 例真中文字体分裂与 5 例 Base-14 非 ASCII 符号回退。上述偏差均归入 AP-30 修正。

**未测环境与边界（严禁标注为已验证）。**
- **跨版本未测**：本轮全部实测基于 **Windows Stata 18.0**，**Stata 16.0 与 Stata 17.0** 尚未运行（尤其 `note_span yes`、`edit_tick` 偏移规则与 `tickset_g` 内部属性在 Stata 16 中的一致性须待实测）。
- **跨平台未测**：**macOS 与 Linux** 尚未运行，包括 macOS Quartz PDF 字体嵌入、系统默认 CJK 字体回退、无 `.NET` 环境下 `figset check` 降级为 `unchecked` 的完整链路及 `bwcheck` 跳过路径。
- **未覆盖输出格式与边缘用例**：本轮未对 **SVG / EPS** 进行回归实测，亦未覆盖无 `SimSun` 机器的缺字回退、超 60 汉字单行 `note()`、3×3 以上超密合图与历史 `grc1leg`（v1）包。

## 8. `v2.5.0` 候选版本验收记录

每次修复按编号登记候选提交、Stata 版本与平台、用例、预期、实测、证据路径、结论和剩余限制。未运行项一律保留“未运行”，不得把单平台测试结果外推至未测版本或操作系统。

- [x] **阶段一（P0 止损 + 确定性修复）**：`AP-20`（`note_span yes` / `caption_span yes` / `margin small_body "0 0 0 1.4"`）、`AP-21`（`figset check` 支持 `hbargraph_g` 与 `bargraph_g` 柱体灰度检测）与 `AP-30`（`tests/audit_v250_artifacts.ps1` 字体/上标/坐标审计纠偏）已在 Windows Stata 18.0 隔离环境全部通过：
  - 提交基线：`4512c6d`（`AP-30` 与压测脚本）、`0ba82cb`（`AP-20`/`AP-21`）；最终全量回归复验通过。
  - 实测结果：`tests/test_v250_stage1_p0.do` **19/19 PASS**（`rc=0`）；`tests/verify_v250_stage1.ps1` **7/7 PASS**（长注 `SpineX` 漂移 `0.00 pt`，`YClear = 3.96–5.74 pt > 2 pt`，`LegNoteGap = 5.48–5.49 pt >= 4 pt`，零右裁切）；`tests/test_t1_text_integrity.do`、`tests/test_t2_env_options_export.do`、`tests/test_t3_publication_quality.do`（+ `tests/verify_t3_artifacts.ps1` **45/45 PASS**）零回退。
- [x] **阶段二（P1 排版一致性、标注字号、中文纵轴留白与可移植性）**：`AP-22`（`bygraph_g` 分面子标题数组、`text()` 注释、大写 `(A)–(H)` 保护）、`AP-23`（动态主题 LiveGPH 冷打开提示、`figset use` 自动重建且兼容 `name(g1) replace` 与 `name(g1, replace)`、可选 `bundlescheme` 原子回滚）、`AP-24`（`fontscope(titles|labels)` 6 项护栏、写回失败回滚、`hbar` 坐标位精确保持，外加 `polish` 内置中文纵轴 UTF-8 宽估自动补偿 `_figset_fix_cjk_axis_width`）、`AP-25`（`U+2013` 短破折号西文归属与 `U+2014` 中文破折号保宋体，含 Georgia 对照）、`AP-26`（图例长宽比分支与窄绘图区防越界）、`AP-27`（`combinegraph_g` 未润色子图只读提示）与 `AP-34`（默认柱图/散点/脚注字号提升至 160 mm 版宽 `>= 7.0 pt`）全部通过：
  - 提交基线：`b7b5d0e`、`23aa9ed`、`6a50f7a` 及最终精修提交（具名线型保留、`by()` 默认浅冷灰分面标题条、`by()` 分面子标题 `(a)–(h)` 正体保护、以及 `examples/demo_v250_features.do` 中的精修 `coefplot` 范式）。
  - 实测结果：`tests/test_v250_stage2.do` **59/59 PASS**（`rc=0`，含静态与动态方案 `lcolor()`/`lwidth()` 线型保留锁定及 `by()` 分面 `(a)` 正体与幂等断言）；`tests/verify_v250_stage2.ps1` **11/11 PASS**（`s1b` 与 `s5b` 的 `DengXian` 汉字片段均从 `5 -> 0`、`SpineX` 从 `212.99 / 212.03 pt` 回收至 `160.05 / 155.26 pt` 且 `titles` 与 `labels` 间偏移 `0.00 pt`；`narrow_leg` `SpineX` 从 `246.8 pt` 回收至 `157.13 pt`、`MaxXEnd = 473.25 pt / 489.6 pt` 零裁切；`U+2013` 退出 `SimSun` 且 Georgia 直接嵌入渲染，`U+2014` 保留 `SimSun`；`longnote` 缩放字号 `7.02 pt @ 160 mm`，`YClear = 7.23 pt`，`LegNoteGap = 4.92 pt`；默认 `blabel(bar)` 与混排堆叠柱缩放字号均 `7.09 pt @ 160 mm`）。
- [x] **阶段三（P2 视觉深化、诊断升级与社区互操作）**：`AP-28`（`figset check` 正文与上下标分离、字体/文本溯源、汉字级字体分裂检测、放大比例提示与 `MediaBox` 四边裁切检测）、`AP-29`（`coefplot`/`binscatter2`/`binsreg`/`binscatter 7.02`/`grc1leg2` 互操作文档与 T9 条件实测）、`AP-32`（`twoway contour` 纤细 `clegend` 色条与 `ztitle` 混排 + 零依赖 5×5 无宽白缝连续渐变热力矩阵与 60 切片连续色条范式）、`AP-33`（原生 `graph box` 分系列边框、细须线与半透小离群点）与 `T7b`（双 Y 轴显式右轴网格反回归锁定）全部通过：
  - 实测结果：`tests/test_v250_stage3.do` **15/15 PASS**（`rc=0`）；`tests/test_v250_t9_thirdparty.do` **9/9 PASS, 0 SKIPPED**（`rc=0`，含 `binscatter2` 三条拟合线保留 `dash_dot / vshortdash / longdash` 互异线型、去掉 `grp=` 图例前缀与立体标记还原，以及 `grc1leg2` 双面板亮蓝暗红立体散点与浅灰子图标题条范式）；`tests/test_stage3_perf_colors_export.do` 全通过（`rc=0`）；`tests/test_stage4_subcmd_check.do` **83/83 PASS**（`rc=0`，并在 `D3b`/`D3c` 中文分类柱图补入 `fontscope(labels)` 验证与 `AP-28` 汉字级分裂诊断协同闭环）；`tests/audit_palettes.do` 全通过（`rc=0`）。
- [x] **文档与发布包一致性**：`s/scheme-acadpub.scheme`、`f/figset.ado`、`a/acadpub.sthlp`、`f/figset.sthlp`、`acadpub.pkg`、`README.md`、`README_EN.md`、`examples/demo_acadpub.do`、`examples/demo_v250_features.do`、`examples/render_showcase_boards.do`、全套 24 张展板 `figures/board_01..08_p1..p3.png` 及预览图 `figures/preview_v250_visual_upgrades.png` 已同步更新至 `v2.5.0`；`examples/demo_acadpub.do`（`rc=0`）、`examples/demo_v250_features.do`（`rc=0`）与 `install_local.do`（`rc=0`，`PLUS` 写入成功且 PDF 设备字体零改动）均已实测通过；离线压缩包 `dist/stata-acadpub-v2.5.0.zip` 已按标准目录打包并核验条目清单；未开放验证的提案语法未写入任何可执行示例。
- [x] **跨版本、跨平台诚实登记与 T4 性能回归**：
  - **已实测环境**：Windows + Stata 18.0（上述全部 11 套 Stata 测试/审计/性能脚本 + 3 份 PowerShell PDF/像素量化审计脚本 + 2 份示例脚本 + `install_local.do`）。
  - **T4 性能回归实测**（`tests/bench_t4_performance.do v250`，0 失败，`rc=0`）：追踪计数保持 `graph display = 0`、`graph set = 0`、`_figset_hsl_rgb = 0`（Mata 批处理 `1` 次），证明新增中文纵轴补偿在纯英文/数值轴上**零额外开销**；7 项中位耗时为 `cache_cold = 6.0 ms`、`cache_hit = 2.0 ms`、`legend_only = 295.5 ms`、`mixed_only = 683.5 ms`、`polish_full = 971.5 ms`、`export_png = 249.0 ms`、`export_pdf = 966.0 ms`（证据：`tests/out/t4/t4_summary_v250.csv`）。
  - **未运行项（明确保留，不作外推）**：Stata 16 / Stata 17 实机回归（**未运行**）；macOS / Linux 跨平台回归（**未运行**）；SVG / EPS 边缘字体与跨阅读器渲染回归（**未运行**）。
