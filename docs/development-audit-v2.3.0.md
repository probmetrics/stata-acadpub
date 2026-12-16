# acadpub v2.3.0 开发审计与验收规范

**建议先修复文字丢失、持久化配置变更和编辑失败未报告三项问题。** 保留现有的原生 Stata 绘图流程、`classic` 核心配色和单行中文图例修正。发布说明应尽快澄清 PNG 分辨率和色差指标适用范围。

| 项目 | 记录 |
|---|---|
| 审计日期与基线 | 2026-12-16，`acadpub 2.3.0`，Git 提交 `744ed22a7c257fd14d3257f11e232a0c6d83150f` |
| 范围 | `figset`、基础及动态 scheme、安装程序、帮助、示例、发布包与实际导出 |
| 运行证据 | Windows 上已有的 Stata 18 绘图日志、11 张 PNG、11 张 PDF、11 个 GPH 文件清单 |
| 当前状态 | 审计已完成。下列修改均待实施，验收用例均待在候选版本上运行 |
| 阅读方式 | 先查修复顺序，再按 `AP-xx` 查问题与验收条件。文末提供复测样例、测量基线和发布检查表 |

源码链接固定在 `23bae0e`。已核对其与审计提交之间只改动两份 README 和两张预览图，链接所指的程序、帮助和示例内容相同。README 行号按审计提交计。安装版与仓库的 ado 和 scheme 相同，两份帮助文件统一换行后相同。离线包内的核心文件、示例和说明与仓库一致。

## 1. 修复顺序与兼容范围

| 优先级 | 事项 | 建议安排 |
|---|---|---|
| P0 · 保护内容与环境 | AP-01 文字完整性、AP-02 设备设置、AP-03 失败处理 | 下一补丁优先做最小安全修复，复杂功能可后置 |
| P1 · 行为正确性 | AP-04 演示线宽、AP-05 选项分派、AP-06 缓存、AP-07 导出覆盖、AP-08 分辨率、AP-09 配色证据 | 先改说明和确定性错误，再完善状态与文件处理 |
| P1 · 出版质量 | AP-10 柱图灰度、AP-11 字体范围、AP-12 图例、AP-13 合图 | 先补基准图，按最终版面复测 |
| P2 · 实现与复现 | AP-14 重绘和重复计算、AP-15 调色板、AP-16 批量导出、AP-17 回归测试 | 与关联修复同步建立测试，性能优化须有分项计时 |
| P3 · 可选扩展 | AP-18 命令接口、AP-19 出版诊断与预设 | 先验证使用收益，再决定是否纳入正式接口 |

**兼容原则。** 保留 `set scheme acadpub` 和现有 `figset, ...` 简写。绘前设置作用于后续新图，绘后处理只编辑指定图。继续支持先处理子图、再用 `graph combine` 拼图的流程。默认路径保持纯 Stata 与 Mata。可选的 Windows 灰度预览单独说明平台条件。保留既有调色板名称和 `oxford` 别名。

**证据标记。** “实测”来自对已有文件和日志的读取。“复算”来自源码颜色或成图像素的独立计算。“静态”指可从代码确定的路径，实际设备表现另行复现。“提案”指尚未开放的接口或验收目标。文中的版本安排、阈值与新语法均为开发建议。

## 2. P0 · 保护用户内容和环境

### AP-01　完整保留多行文字和作者格式

**位置**　[figset.ado L1435–1482](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1435-L1482)、[figset.ado L1538–1592](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1538-L1592)、[figset.ado L1732–1799](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1732-L1799)、[figset.sthlp L501–508](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L501-L508)。

**问题〔静态〕**　`_figset_rewrite_tb` 读取行数后只处理 `text[1]`，随后清空整个数组并追加一行。标题、注释、轴标题、图例均可能受影响。`_figset_prep_mixed()` 还会剥离部分手工加粗、斜体、下划线和字体标记。当前帮助提示使用单行文本，无法避免已有内容在编辑中丢失。

**修复**　补丁版先对多行和无法安全解析的格式原样跳过，明确报告对象路径和原因。完整实现先读出所有行，在内存中逐行转换，保留空行、顺序、已有嵌套标记和手工强调。全部准备成功后再写回，保留原数组供失败恢复。显式 `title()` 替换与普通 `polish` 分开处理。

**验收**　运行用例 T1。首次和第二次处理后，逐对象比较行数、顺序、可见字符、上下标和手工强调。补丁允许完整跳过并提示，完整实现要求逐行排版。模拟写回中途失败，原文仍可恢复，不能只留下空框或首行。保存再打开 GPH 后重复核对。

### AP-02　消除默认调用对设备设置的持久影响

**位置**　[figset.ado L22–49](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L22-L49)、[figset.ado L212–263](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L212-L263)、[figset.ado L276–310](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L276-L310)、[figset.ado L420–466](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L420-L466)、[install_local.do L24–31](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/install_local.do#L24-L31)。

**问题〔静态与官方行为〕**　无参 `figset` 两次调用默认设备字体设置，混排选项也触发设备重设。安装脚本末尾还会调用 `figset`。`reset` 选用内置主题并写入一组预设字体，无法恢复用户进入前的个性配置。[Stata 的 graph set 手册](https://www.stata.com/manuals/g-2graphset.pdf)说明图窗和导出设备的部分设置会持久保存。

**修复**　无参初始化、混排和安装自检默认不写设备字体。混排优先使用图内 SMCL。显式设备字体请求保留，并提示其影响。`reset` 继续表示回到内置基线。拟新增的 `restore` 只恢复实际保存过的调用前状态，覆盖原 scheme、本包状态和本包添加的搜索路径。若某设备无法可靠读取原配置，默认不修改，并在帮助中写清限制。

**验收**　在隔离的用户配置中预设非默认字体和 scheme。记录 `graph set`、`c(scheme)`、`adopath` 和本包全局变量。分别走安装自检、无参初始化、混排、重复调用、显式设备修改和异常退出。前四条路径的原设备设置在会话内与重启后均保持不变。未保存状态时请求恢复必须明确提示。连续两次恢复不改变无关设置。

### AP-03　区分可跳过的对象与必须成功的编辑

**位置**　[figset.ado L315–399](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L315-L399)、[figset.ado L402–415](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L402-L415)、[figset.ado L471–488](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L471-L488)、[figset.ado L626–671](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L626-L671)、[figset.ado L1465–1482](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1465-L1482)。

**问题〔静态〕**　图形对象探测、标题重写、尺寸修改及图例调整多处使用 `capture`。不存在的可选第二轴可以跳过，用户指定的尺寸或标题失败时仍继续导出则容易误交旧内容。部分配置在主题与目标图校验之前已写入。

**修复**　先完成选项校验和目标识别。每次受保护操作后立即保存返回码，区分“无需处理”“已处理”和“处理失败”。显式要求失败应返回非零码并停止依赖该操作的导出。自动优化失败应保留原图并警告。拟采用 `rclass` 返回图名、主题、处理数、跳过数和失败数，拟增 `strict` 将自动优化失败提升为错误。

**验收**　无图例、无副轴且未请求修改时可成功。指定不存在的图、明确要求修改却无法写入时返回非零码，指出对象和操作，原图与已有文件不变。成功后的 `return list` 与实际处理对象逐项一致。用例 T1 和 T2 分别覆盖文字失败、错误目标和状态泄漏。

## 3. P1 · 参数、缓存和导出

### AP-04　消除 slides 线宽的重复定义

**位置**　[figset.ado L737–750](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L737-L750)、[figset.ado L924–967](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L924-L967)、[figset.sthlp L281–283](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L281-L283)。

**问题〔静态〕**　演示预设先写入前四条线宽 0.65、0.52、0.52、0.54，后续循环又写入 0.56、0.50、0.52、0.50。重复定义已确认，最终设备采用哪组值尚待实测。

**修复**　先生成默认参数，再按 `style` 覆盖，最后一次性写出 `p#line` 与 `p#lineplot`。同步更新缓存版本，避免旧文件掩盖修复。

**验收**　检查新建子主题同一属性只定义一次。比较 `slides` 与 `default` 的四条 `line` 和 `connected`，按相同输出尺寸复查 PDF 描边。第 1、2、4 组应按设定加粗，第 3 组保持相同。冷启动与命中缓存结果一致。

### AP-05　阻止孤立参数和互斥选项悄然改变状态

**位置**　[figset.ado L5–137](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L5-L137)、[figset.ado L148–181](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L148-L181)、[figset.ado L264–278](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L264-L278)、[figset.ado L352–358](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L352-L358)、[figset.sthlp L76–114](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L76-L114)。

**问题〔静态〕**　`name()`、`dpi()`、`formats()` 未独立参与模式分派。单独传入时可能落入无参初始化路径。`reset` 和 `query` 提前退出，部分互斥开关按执行顺序决定结果。

**修复**　保留原始选项是否给出的信息，在写入状态之前完成一次校验。将下表用作候选接口约定。

| 输入情形 | 建议结果 |
|---|---|
| 只有 `name(g)`，或仅提供 `dpi()`、`formats()` 而无导出操作 | 当前接口返回 `r(198)` 并提示缺少操作。未来显式设置子命令可保存默认值 |
| `query` 或 `reset` 与其他操作并列，正反开关同时出现 | 返回 `r(198)`，不得更改主题、设备或图形 |
| `noautolegend` 与要求重排的 `legendcols()` 或 `legendpos()` 同时出现 | 拒绝冲突，提示选择保留布局或重排 |
| 显式 `legendcols(0)`、非正尺寸、非法方位或非正 DPI | 拒绝非法值，未指定选项继续使用内部默认值 |
| `bwcheck` 缺少 PNG 或平台不支持 | 指明已跳过的原因，不报告灰度图已生成 |
| 有效的绘前设置与绘后操作同时出现 | 保留旧语义，先检查目标存在，再更新配置，不重绘已有数据序列 |

**验收**　逐行执行表中正负例。无效输入的调用前后状态一致。合法的局部设置能继承其他配置，切换 `mono` 和彩色调色板时仍遵循已文档化的 `barstyle` 规则。特别测试显式设置默认数值时的判断。

### AP-06　限制临时主题缓存的作用范围

**位置**　[figset.ado L678–705](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L678-L705)、[figset.ado L1093–1103](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1093-L1103)、[figset.sthlp L131–142](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L131-L142)。

**问题〔静态〕**　`_ap5_` 前缀未与发布版本强制关联。只检查缓存文件存在，损坏或未完成写入的文件可能被复用。查找失败时 `adopath ++` 将整个临时目录移到搜索路径首位，影响其他命令的查找顺序。[Stata sysdir 与 adopath 手册](https://www.stata.com/manuals/psysdir.pdf)说明了这一搜索顺序。

**修复**　仅在本包专用、带生成规则版本的子目录下缓存。先写入唯一临时文件，关闭并核对版本、配置和结束标记后再发布。优先追加专用目录并确认 `findfile` 解析到预期位置。仅撤销本包添加的路径。拟增 `clearcache` 时限定在已验证的包目录内。

**验收**　测试冷启动、重复命中、旧版本同名文件、截断文件、两个会话同时生成同一配置及只读目录。不得加载残缺文件、留下重复路径或改变无关命令的解析。对不具备写权限的情形报告目标路径及可用回退方案。

### AP-07　使覆盖行为和多格式导出结果可核对

**位置**　[figset.ado L117–135](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L117-L135)、[figset.ado L1378–1430](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1378-L1430)、[figset.ado L1801–1825](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1801-L1825)、[figset.sthlp L395–406](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L395-L406)。

**问题〔静态〕**　所有导出都内置 `replace`。逐个写入可能导致 PNG 已更新而 PDF 仍为旧版。灰度辅助脚本采用固定文件名，并在生成前尝试删除旧输出。参见 [Stata graph export 的覆盖约定](https://www.stata.com/manuals/g-2graphexport.pdf)。

**修复**　统一解析文件名、后缀和格式列表，去重后检查所有路径。建议过渡版支持显式 `replace` 与防覆盖选项，旧调用维持兼容并提示覆盖策略。下一主要版本可要求覆盖时显式指定 `replace`。多格式先分别写入同目录的唯一临时文件，检查后再替换，失败时恢复原文件或明确列出未恢复的路径。灰度脚本改用每次调用独立的临时文件。

**验收**　测试中文与空格路径、重复格式、已有文件、第二种格式失败、灰度生成失败、并发调用。防覆盖模式下旧文件哈希不变。成功后所有输出来自同一命名图，文件可打开。任何部分失败必须报告每种格式的实际状态，旧灰度文件不得充当本轮成功证据。

### AP-08　准确区分目标分辨率、像素尺寸和 PNG 元数据

**位置**　[figset.ado L1381–1400](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1381-L1400)、[figset.sthlp L95–100](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L95-L100)、[acadpub.sthlp L37–42](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/a/acadpub.sthlp#L37-L42)、`README.md` 第 12、310 行、`README_EN.md` 第 305 行。

**问题〔实测〕**　11 张 PNG 的宽度均符合图宽乘请求 DPI 后取整的结果，`pHYs` 均记录每米 3,780 像素，折合 96.012 DPI。排版工具按该字段读取时，可能得到不同的默认放置尺寸。矢量 PDF 的页面宽度与预期一致。

**修复**　保留像素算法，输出像素尺寸、声明宽度和该宽度下的有效 DPI。当前只传入 `width()`，不承诺文件内分辨率标签已改写。按目标版本的 [Stata PNG 导出选项](https://www.stata.com/manuals/g-3png_options.pdf)预检像素范围。可选元数据写入功能另行开发，避免重新采样。

**验收**　重复文末两种尺寸，核对 PNG 图像头、`pHYs` 和 PDF 物理尺寸。以图宽计算的有效 DPI 符合取整误差。若新增元数据写入，回读结果应符合整数像素每米的取整误差，解码后的像素保持完全相同。过小或超范围的请求须在写入前给出可操作的错误信息。

## 4. P1 · 颜色、字体与最终版面

### AP-09　给配色指标标明系列范围与渲染阶段

**位置**　[figset.ado L767–906](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L767-L906)、[figset.sthlp L410–442](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L410-L442)、`README.md` 第 18–22、150–161 行、`README_EN.md` 第 18、148–159 行。

**问题〔复算〕**　白底对比度可以用 12 个基础颜色复现。`cblind` 的三类色觉缺陷最小色差可在前 4 色复现，扩展到 12 色时明显下降。基础色的表现无法保证透明合成后的柱体、置信带或细线同样易辨。

**修复**　双语说明和帮助分别列出 1–12 色的白底最小对比度、1–4 色的最小明度差及各模拟下的最小色差。公开复算参数和可重复执行的检查程序。推荐 2–4 组优先使用核心色，更多组叠加线型、标记或直接标签。避免“完全消除混淆”等绝对结论。

**验收**　从 8 组各 12 个 RGB 自动生成文末配色表。明确先量化再计算色差的顺序，报告最接近的色对。按显示精度核对每个值，发现差异保留原始精度与算法说明。另算最终填充色，禁止以基础色结果替代。色觉模拟不作为读者测试的替代证据。

### AP-10　改善柱图灰度区分和极小类别表达

**位置**　[figset.ado L997–1046](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L997-L1046)、[figset.ado L1223–1240](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1223-L1240)、[figset.ado L1814–1818](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1814-L1818)、[render_showcase_boards.do L389–414](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/examples/render_showcase_boards.do#L389-L414)。

**问题〔实测与复算〕**　`cblind` 的第 2、3 组柱体经过 HSL 变换和透明度合成后，按包内公式均舍入为灰度 182。横向堆叠图中占比约 0.54% 的类别接近细边框宽度。项目脚本为此手工调整颜色，移除计数为零的类别并在表格中保留精确数值。

**修复**　优先调整打印用柱体的明度，保留现有线条配色。候选方案是让绿色柱体最终显示为 `RGB(40,133,114)`，预计灰度约 103，须经真实渲染验证。可试验 `barstyle(diverging)`，按改善、中间状态、恶化设置深蓝、浅灰、陶红，允许反转顺序。补充分组柱外置标签与极小堆叠段的对照示例，避免程序自行删组、改值或更换图形类型。

**验收**　用相同数据导出分组柱与堆叠柱，核对彩色、包内灰度、色觉模拟及缩印效果。前三组内芯灰度不得重复，报告最小差并检查图例色块。新旧颜色均保留可复核样本。0%、0.54%、1.4% 和负值均须有清晰标注或对应数表。空类处理和分母由示例明确说明。

### AP-11　明确字体作用范围与 PDF 字体结果

**位置**　[figset.ado L420–466](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L420-L466)、[figset.ado L1435–1463](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1435-L1463)、[figset.sthlp L216–226](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L216-L226)、[figset.sthlp L501–515](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L501-L515)。

**问题〔实测〕**　标题和图例的中英混排有效。数字刻度仍为 Helvetica，部分中文分类轴及 `text()` 注释为 DengXian。PDF 的 Times 系列实际字体名与请求的 Times New Roman 不完全一致。样本中 SimSun 和 DengXian 具有嵌入数据，Helvetica 和 Times 基础字体未嵌入对应字体程序。

**修复**　先发布“对象 × 输出格式”支持表，分别说明标题、图例、轴刻度、分类轴、柱体数值、`text()`、`mlabel()` 和子图。后续可按 `fontscope(titles)`、`fontscope(labels)`、`fontscope(all)` 逐步扩展。无法可靠读取或改写的对象应保留原状并报告。保留数学变量、希腊字母、缩写、分图编号和作者手工格式。

**验收**　同一张中英混合图分别检查图窗、PNG、PDF、SVG 和重新打开的 GPH。用 PDF 字体清单、具体文本片段和视觉渲染共同核查替代字体、嵌入和缺字情况。对 `τ(x)`、`DID`、`(a)`、负号、百分号及中文标点逐项核验。不能从位图直接推断字体嵌入。

### AP-12　分别验证自动分列、中文居中和手工布局

**位置**　[figset.ado L471–510](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L471-L510)、[figset.ado L519–673](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L519-L673)、[figset.ado L1594–1603](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1594-L1603)、[scheme-acadpub.scheme L32–33](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/s/scheme-acadpub.scheme#L32-L33)。

**问题〔实测与静态〕**　八张显式指定列数的单图中，图例中心均略微偏左，绝对偏移低于绘图区宽度的 1%。自动选列仍缺少独立验证。初次选列只读首行，依据当前会话的 `c(scheme)` 和目标图宽度推断风格。没有传入位置时按底部估算，可能与已经放在侧面的图例不符。

**修复**　保留现有单行参数作为对照。按目标图实际尺寸、位置、每个标签的最长可见行和图例键宽估算所需空间。手工设置优先。先用多种中英比例和字体校准，再考虑调整 `0.98`、`1.04`、`0.30` 这些系数。

**验收**　用例 T2 单独测试自动分列、指定列数、侧置、关闭和保留布局。单行中文基准图建议维持绝对偏移不超过 1%，无裁切或重叠。多行或侧置案例按实际可用空间检查。先画宽图、再切换紧凑主题处理原图时，布局不应随无关的当前主题漂移。

### AP-13　用最终放置宽度检查合图可读性

**位置**　[figset.ado L708–751](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L708-L751)、[scheme-acadpub.scheme L77–86](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/s/scheme-acadpub.scheme#L77-L86)、[figset.sthlp L229–250](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L229-L250)、[demo_acadpub.do L56–74](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/examples/demo_acadpub.do#L56-L74)。

**问题〔实测与情景换算〕**　原始宽度 9.6 英寸的两张双面板 PDF，在 160 毫米宽版面中最小字号约 5.12 pt。单纯增加像素数量无法放大版面中的文字。具体结果同时受作者选择的 `iscale()`、`labsize()` 和版面宽度影响。

**修复**　保留先处理子图再合图的推荐流程。新增按目标版心宽度选取 `xsize()`、`ysize()`、`iscale()` 的示例，优先调整比例、减少重复图例或分行排版。将自动诊断作为 AP-19 的候选功能。

**验收**　用例 T3 做单图和双面板缩印。给定目标宽度和用户选择的最小字号，报告原始及换算字号。低于目标时提示最小文字对象和可选调整方法。不能读取字号时明确标为未检查。160 毫米与 7 pt 仅用于示范，不设为所有期刊的统一标准。

## 5. P2 与 P3 · 实现效率、复现与接口提案

### AP-14　减少重复显示、设备调用与颜色换算

**位置**　[figset.ado L215–235](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L215-L235)、[figset.ado L289–305](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L289-L305)、[figset.ado L315–338](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L315-L338)、[figset.ado L947–1009](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L947-L1009)、[figset.ado L1114–1300](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1114-L1300)。

**问题〔静态〕**　按四份脚本的调用路径推算，默认设备设置助手共进入 19 次，每次尝试 9 条设置命令，共约 171 条。每次绘后处理都显示目标图。首次生成普通分类子主题时，HSL 转换调用约 61 次，其中柱体存在重复计算，序列 13–15 复用前 3 色。上述计数不代表各环节耗时。

**修复**　先落实 AP-02。当前图已可编辑时避免重复显示，非当前图或确有需要时保留切换。纯导出优先使用 `graph export, name()`。按调色板、基础色与用途复用颜色转换结果，常规 12 色的柱、饼、面积三类转换最多需 36 个不同组合。先用 Stata 和 Mata 优化，暂不引入插件。

**验收**　执行 T4，比较命令调用次数、分项耗时和产图等价性。反复画同名图、切换目标图和批量导出时不能选错图。视觉和文件检查通过后才报告实测加速，若波动覆盖差值则保留“无明确提速”的结论。

### AP-15　统一调色板定义并开放颜色查询

**位置**　[scheme-acadpub.scheme L190–243](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/s/scheme-acadpub.scheme#L190-L243)、[scheme-acadpub.scheme L450–482](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/s/scheme-acadpub.scheme#L450-L482)、[figset.ado L767–906](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L767-L906)、[render_showcase_boards.do L270–342](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/examples/render_showcase_boards.do#L270-L342)。

**问题〔静态〕**　基础 scheme、动态生成程序和展示脚本各自维护颜色。复杂的置信带、线条与误差棒需要手工复制 RGB，容易造成同一系列在不同图中换色。

**修复**　保留可独立加载的静态 scheme，在开发或发布阶段从统一定义生成并核对默认颜色和示例。拟提供 `figset colors, palette(classic)`，通过 `r(c1)`、`r(c2)`、`r(ci1)` 等返回可直接复用的颜色。说明基础色、填充色与透明度各自的含义。

**验收**　8 套主题逐项比对基础色和衍生色。默认静态 scheme 与相同配置的动态路径在重叠属性上保持一致。颜色查询不修改当前主题、设备或图形。用返回值画一组置信带、点估计和基准线，核对图例与图层关系。

### AP-16　减少多图导出中的重复代码

**位置**　[figset.ado L117–135](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L117-L135)、[figset.ado L1378–1401](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1378-L1401)、[figset.sthlp L394–406](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L394-L406)。

**问题〔实测〕**　四份脚本多次指定相同的 `formats()` 和 `dpi()`，再对全部 11 张最终图单独执行 `graph save`。

**修复**　拟支持显式导出默认配置和 `formats(png pdf gph)`。GPH 走 `graph save`，矢量和位图继续走 `graph export`。单次选项优先于会话默认值，单图覆盖不反写默认值。文件名、覆盖、错误处理遵循 AP-07。

**验收**　同一批图同时保存 PNG、PDF、GPH，逐一核对图名、图例、文字和尺寸。重新打开 GPH 后可继续编辑。省略新配置时仍默认输出 PNG 和 PDF。中文路径、空格、带扩展名的文件名和多图交替导出均通过。

### AP-17　把演示与可重复的回归测试分开

**位置**　[demo_acadpub.do L1–81](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/examples/demo_acadpub.do#L1-L81)、[render_showcase_boards.do L343–364](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/examples/render_showcase_boards.do#L343-L364)、[acadpub.pkg L1–13](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/acadpub.pkg#L1-L13)。

**问题〔静态〕**　展示脚本含清空数据、删除图形、尝试获取外部样本及切换模拟数据的路径。视觉展示不足以检验错误返回、状态恢复、文本完整性和设备差异。

**修复**　建议建立独立的 `tests/`，用固定的小型模拟数据和内置数据完成核心案例。测试在隔离会话、专用输出目录运行，记录 Stata 版本、操作系统、字体、包路径、缓存和随机种子。跨平台测试只在有对应环境时报告结果。历史项目图为补充对照，公开测试无需取得研究底表。

**验收**　在没有额外下载的条件下运行 T1–T4，记录每项通过、失败、跳过或未运行及原因。失败用例返回可识别的非零码。检测核心文件与离线包一致性。Stata 16、17、18 分别留存结果，未运行版本不得标注为已验证。

### AP-18　逐步提供符合 Stata 习惯的子命令

**位置**　[figset.ado L5–85](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L5-L85)、[figset.sthlp L28–114](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L28-L114)、[figset.sthlp L144–192](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.sthlp#L144-L192)。

**问题〔提案〕**　目前设置、查询、编辑和导出共用选项入口，用户需记住哪些参数会持续影响后续图形。完整拼写清晰，但交互操作较长。

**修复**　先实现 AP-05，再考虑按下列方式共享同一内核。缩写仅在无歧义且与未来扩展兼容时开放。正式复现示例继续使用完整选项名。

以下代码为**拟议语法，v2.3.0 不支持**。

```stata
figset set, style(wide) palette(classic) font(simsun_times)
figset polish g1, legendcols(2)
figset export g1 using "fig1", formats(png pdf gph) dpi(320) replace
figset query
figset restore
```

**验收**　新旧入口对同一有效输入产生等价主题、图形与导出结果。旧 do-file 不改动即可运行。歧义缩写明确报错，`query` 与颜色查询不得产生写入。文档给出新旧写法对照及状态继承规则。

### AP-19　提供只读出版诊断和可选预设

**位置**　[figset.ado L52–76](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L52-L76)、[figset.ado L471–510](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L471-L510)、[figset.ado L1378–1400](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1378-L1400)、[figset.ado L1435–1463](https://github.com/probmetrics/stata-acadpub/blob/23bae0e102b9175b2dcd39698f1ec572772efbf7/f/figset.ado#L1435-L1463)。

**问题〔提案〕**　当前 `query` 可显示会话设置，无法回答具体图形的最终字号、字体覆盖、灰度区分及文件元数据是否符合目标。

**修复**　拟提供 `figset check g1, printwidth(160) minfontsize(7)`。分别展示图形声明值、从导出文件读回的值、情景估算值和无法检查的项目。版面宽度单位为毫米，字号为 pt。可按需要增加 `journal`、`journal_cn`、`slides`、`print` 等配置，显式选项优先。

**验收**　诊断路径不改图、不写设备、不覆盖文件。T3 的小字号及 AP-10 的灰度重合产生可解释的提示。缺少文件或平台能力时返回“未检查”，不能一律通过。每个预设列出展开后的配置，便于复现。

## 6. 复测用例

以下均为待执行的开发测试。v2.3.0 的字体设置可能持久化，请在隔离测试环境中运行。每次对比从相同的原始图开始，分别保留处理前、首次处理和再次处理的输出。

### T1　多行文字、数学符号与重复处理

在可使用中文字体的环境中运行。读取图形对象的文字数组并保存各次输出，不能仅凭命令成功判定通过。

```stata
version 16.0
sysuse auto, clear
figset, style(wide) palette(classic)
twoway (scatter price mpg if foreign == 0) ///
       (scatter price mpg if foreign == 1), ///
       title("汽车价格与燃油效率" "1978 年样本") ///
       subtitle("(a) DID 与 τ(x)") ///
       note("数据来自 Stata auto" "单位为美元，保留 {it:x} 与 R{sup:2}") ///
       legend(order(1 "国产车" 2 "进口车")) name(ap_text, replace)
figset, polish name(ap_text) font(simsun_times) mathitalic
figset, polish name(ap_text)
```

另测空白第二行、手工加粗、多行图例和缺字回退。测试写回失败时在测试副本中注入失败点，检查原文可读且没有导出不完整文件。

### T2　选项、目标图和图例

1. 保存设备与主题状态。画 `wide` 图 A 和 `compact` 图 B，保持 B 为当前图，按名称处理 A。核对 B 的文字、数据图层和图例均未变化。
2. 用同一组长短不等的中英标签，分别设置 2、3、4、6 个图例项。对照省略 `legendcols()`、显式指定列数、`legendpos(right)`、`noautolegend` 和 `legend(off)`。
3. 逐一提交 AP-05 表中的无效组合，记录返回码及调用前后状态。另测不存在的图名、空白路径、已有同名文件和不允许写入的目录。
4. 对比 `reset`、拟议的 `restore` 和异常退出，重启隔离配置后复查持久设置。

### T3　出版尺寸、灰度和可编辑性

1. 画 6.8 × 3.3 英寸单图，按 320 DPI 导出。另取两张 `compact` 子图，分别处理后按 `xsize(9.6) ysize(3.9) iscale(.83)` 合图，以 300 DPI 导出。分别留存 PNG、PDF 和 GPH。
2. 用 3 个系列、3 组类别复现分组柱。三组内的显示值依次为 `87.7 / 1.4 / 11.0`、`23.1 / 59.6 / 17.3`、`27.4 / 16.9 / 55.7`。使用 `palette(cblind)` 与外置数字。数值已经舍入，只用于绘图测试。
3. 在远离边框、网格、文字和抗锯齿像素的柱内取样。将最终填充色、灰度图和图例色块对照。对 PDF 同时检查页面框、文字大小、分类标签、中文注释与字体嵌入。
4. 重新打开 GPH，复核可编辑性。分别验证图窗保留、导出后关闭图窗时的文件状态。自动化工具延迟取回预览受图窗生命周期影响，单列预览结果与磁盘导出结果。

### T4　分项计时与回归比较

固定 Stata 版本、图形设备、字体、输入数据、画布及输出目录条件。用 `timer` 分测新建缓存、缓存命中、仅图例、仅混排、完整 `polish`、PNG、PDF。将首次运行独立记录，预热后各重复至少 10 次，报告中位数、四分位距和失败次数。每轮从未处理副本开始，避免把对同图的重复编辑当作常规耗时。新旧版本使用同一测量方法。

## 7. 实测基线与复算方法

### 7.1 图形样本和测量边界

| 研究脚本 | 最终图形文件名，不含后缀 | 日志全程 |
|---|---|---:|
| `97_plot_menu_fit.do` | `01_convergence`、`02_budget`、`03_switch`、`04_move` | 约 10 秒 |
| `101_plot_pension_frontier.do` | `01_near_target`、`02_protection`、`03_newmode` | 约 4 秒 |
| `105_plot_menu_census.do` | `01_income_threshold`、`02_rural_switch` | 约 2 秒 |
| `107_validate_plot_population.do` | `01_reevaluate`、`02_yunan` | 约 3 秒 |

上述时间覆盖数据处理、检查、绘制及保存，不能分离 `figset` 耗时。样本文件名只用于定位原审计证据，研究底表和图形不随本开发文档分发。已核对 PNG、PDF 和 GPH 文件清单，未在新会话中逐个打开 GPH。

| 图形 | 数量 | PDF 宽 × 高 | PNG 像素 | 有效 DPI | PNG 元数据 |
|---|---:|---|---|---:|---:|
| 宽幅单图 | 9 | 6.8 × 3.3 英寸 | 2176 × 1056 | 320 | 96.012 DPI |
| 双面板合图 | 2 | 9.6 × 3.9 英寸 | 2880 × 1170 | 300 | 96.012 DPI |

**字号换算。** 取 PDF 非空文字片段的最小字号，乘以目标版面宽度与原图宽度之比，二者须用相同长度单位。按等比缩至 160 毫米计算，`01_convergence` 从 7.70 pt 降至 7.13 pt，`03_switch` 从 6.59 pt 降至 6.11 pt，两张合图从 7.80 pt 降至 5.12 pt。

**图例偏移。** 以 PDF 最下方主横轴两端为绘图区边界，以最左图例键和最右可见文字的外接范围估算图例中心。用图例中心减绘图区中心，再除以绘图区宽度，负值表示偏左。排除两张合图和无图例的 `02_yunan`。八张图均显式指定列数。

| 图形 | 偏移 | 图形 | 偏移 |
|---|---:|---|---:|
| `01_convergence` | −0.53% | `03_switch` | −0.43% |
| `01_near_target` | −0.70% | `02_protection` | −0.81% |
| `03_newmode` | −0.64% | `01_income_threshold` | −0.35% |
| `02_rural_switch` | −0.64% | `01_reevaluate` | −0.51% |

### 7.2 配色复算

按 [W3C 的 sRGB 相对亮度定义](https://www.w3.org/WAI/WCAG22/Understanding/relative-luminance.html)线性化基础色，计算各颜色与白底的对比度并取最小值。将前四个基础色转换至 D65 参考白的 CIELAB，取所有颜色对中最小的绝对明度差。下表列出独立复算的舍入值，判断阈值时应使用未舍入结果。实际图形另按[非文本对比度说明](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)检查必要边界和相邻区域。

| 调色板 | 1–12 色最小白底对比度 | 1–4 色最小明度差 |
|---|---:|---:|
| classic | 3.514 | 6.78 |
| cblind | 3.421 | 3.56 |
| forest | 3.704 | 0.81 |
| arctic | 3.168 | 7.46 |
| sienna | 3.311 | 8.18 |
| scarlet | 3.314 | 6.71 |
| burgundy | 3.236 | 7.58 |
| mono | 3.587 | 11.15 |

`arctic` 的最低值显示为 3.17，未舍入时略低于 3.17。建议写成“全组最低约为 3.17”，避免把显示精度当作严格下界。`cblind` 明度差单列原始精度复核，现有表中显示为 3.5。

**色觉模拟。** 采用 [Machado 模型的公开矩阵表](https://raw.githubusercontent.com/njsmith/colorspacious/master/colorspacious/cvd.py)，强度 100。依次对线性 RGB 应用矩阵、截断到单位区间、转回 sRGB 并量化到 8 位，再转至 D65 CIELAB，取颜色两两之间的最小欧氏距离 \(\Delta E_{76}\)。保留量化步骤以便与原表比较。

| `cblind` 范围 | 绿色觉缺陷 D | 红色觉缺陷 P | 蓝色觉缺陷 T |
|---|---:|---:|---:|
| 1–4 色 | 37.31 | 37.35 | 19.79 |
| 1–12 色 | 1.65 | 5.31 | 5.09 |
| 12 色中最近的序号对 | 5、10 | 2、6 | 1、11 |

**柱体灰度。** 按 `bwcheck` 采用的加权和 \(0.299R+0.587G+0.114B\) 复算，三个通道均取 PNG 的 0–255 整数。`03_switch` 中蓝、橙、绿的实际填充 RGB 依次为 `92 175 233`、`236 167 114`、`81 231 191`，灰度值分别为 156.795、181.589、181.590。该计算只说明包内灰度转换的表现。

## 8. 候选版本验收记录

每次修复按编号记录候选提交、Stata 版本与平台、用例、预期、实测、证据路径、结论和剩余限制。没有运行的测试保留“未运行”，缺失环境与已复现失败分开登记。

- [ ] AP-01 至 AP-03 在隔离环境通过，含多行内容、回滚、重启和错误目标。
- [ ] 受本次修改影响的 P1 项逐项核对，保留修改前后成图及相关返回码。
- [ ] 对照既有语法、公开示例和独立加载 scheme 的路径，核查无关默认外观没有改变。
- [ ] 双语 README、两份帮助、示例、版本号及安装包说明与实际行为一致。未开放的提案不进入可执行示例。
- [ ] 记录未测平台、设备与格式。需要报告性能改善时附 T4 分项结果。
