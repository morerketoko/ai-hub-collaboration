# UX-STATE-CHECK — 模组与 UI 当前启用状态核查

- 任务 ID：`MC-MAID-20261129-01`
- 轮次：Fabric 体验迁移轮后续核查（不替代 NEXT-ROUND-03 世界重建任务）
- 执行端：豆包（Windows 本机）
- 固定基线 HEAD：`34cf2b8ec8c84c02c2ea2daa39549b46b4ff410c`
- 授权：`READ_ONLY`
- 同步：`CHECKPOINT`；仅允许在本任务目录提交脱敏报告/证据索引
- 本轮不启动游戏、不加载世界、不改配置；只检查已存在文件与最近一次启动日志。

## 1. 用户反馈与核查目标

用户反馈：似乎没有完全启动所有模组；此前启动过的 UI 现在看起来像是关闭了，不确定是否为了测试而关闭。

本轮要回答：
1. 用户看到的实例究竟是源 Fabric（SRC）、正式 NeoForge 目标（TARGET），还是独立 UX 测试实例（TEST）？
2. 当前实例的 Mod JAR 是否全部处于可加载目录，是否有文件被放入 `mods-disabled`、`.disabled-mods` 或其他禁用目录？
3. 最近一次启动日志实际加载了哪些 Mod ID，是否有缺依赖、加载失败、条件禁用或配置导致的功能关闭？
4. CozyUI+ 本体与 ysnEX 叠层是否存在于对应实例的 `resourcepacks`，且当前 `options.txt` 是否将二者列入启用资源包及正确排序？
5. 资源包/UI 状态是否曾在测试中被临时关闭，报告是否记录了原因？
6. “没有完全启动所有模组”究竟是预期的跨加载器迁移缺口（无原生构建/不迁移），还是意外禁用、缺文件或启动器选错实例？

## 2. 已知事实（不得擅自改写）

根据本任务远端报告：
- 本轮 78 Mod 组装与 P0 实测均发生在独立 TEST 实例。
- 执行端报告 TEST 最终启动为 0 FATAL、0 缺失依赖、0 新增崩溃；游戏内曾实测 BSL、Double Hotbar、Quick Skin、CozyUI+ 主菜单/背包主题。
- 执行端报告 TARGET 的 mods/config/options 与存档、备份本轮零写入；因此正式 TARGET 尚未迁入本轮 UX 改动。
- 矩阵明确存在无原生构建、不迁移及非等价替代项目；“78 个源 Mod”不等于“78 个 Mod 全部逐个原生迁移”。
- CozyUI+ 是资源包叠层，不是 NeoForge Mod。目标方案为 CozyUI+ 本体在下、ysnEX v1.0a 在上；ysnCE v1.3.1 不适配 1.21.1。
- 报告提到 options.txt 曾合并 276 个键，且写入 resource pack 顺序；但没有明确说明最终游戏退出后该状态是否仍保留，也没有独立可读的 TEST 最新 options.txt 和资源包目录清单。

以上均为远端报告自述，不代表本轮已独立核验本机现场。

## 3. 只读检查步骤

1. 枚举相关实例目录，识别 SRC、TARGET、TEST 的实际路径和对应启动 BAT/args.txt；读取启动参数中的 gameDir，禁止运行启动器或游戏。
2. 对每个实例分别读取：
   - `mods/*.jar` 顶层文件名、数量、大小、SHA-256；
   - `mods-disabled/`、`.disabled-mods/`、`.disabled/` 等禁用目录（若存在）的 JAR 文件名与数量；
   - 资源包目录中 CozyUI+ 本体、ysnEX、L10nMods 等相关文件的存在性、大小、SHA-256；
   - `options.txt` 的 `resourcePacks`、`incompatibleResourcePacks`、`lang` 等相关字段（仅摘录与本任务有关的值；不要上传其他个人设置）。
3. 读取最近一次启动日志与 crash report，按实际 gameDir/时间戳对应实例：
   - 提取 NeoForge/Minecraft 版本、Mod 加载摘要、Mod ID 与版本；
   - 统计 missing dependency、mod loading issue、FATAL、ERROR、禁用/跳过提示；
   - 说明顶层 JAR 数、Mod ID 数、Jar-in-Jar 内嵌模块数之间的口径差异；
   - 检查日志中的实际资源包加载记录（若日志提供），不要仅凭文件存在就判定已启用。
4. 将 TEST 实际清单与本任务 MOD-MIGRATION-MATRIX 的迁移分类对照：逐项标明已加载、无原生版、按策略不迁移、替代、缺失/意外禁用、证据不足。重点核对 Quick Skin、Double Hotbar、Iris/Sodium、CozyUI+ 本体与 ysnEX。
5. 如日志或 options.txt 显示 UI 关闭，区分：
   - 用户当前查看的是 TARGET（尚未迁入，符合既定隔离策略）；
   - TEST 资源包曾启用但后续 options.txt 被改回/游戏保存状态改变；
   - 文件不存在或被移动；
   - 资源包版本不兼容/加载失败；
   - 无法从现有证据判断。
6. 输出最小修复建议，但本轮不得实施任何修复。若需用户辨认启动器当前所选实例，提供实例名称/路径代称与可视化识别方法，不要求用户粘贴私人路径。

## 4. 严格禁止

- 不得修改/重写任何 `options.txt`、配置、BAT、args.txt、JAR 或资源包。
- 不得移动/复制/删除/重命名任何 Mod、资源包或禁用文件。
- 不得启动游戏/启动器，不得打开或加载任何世界，不得运行 datapack。
- 不得改动 SRC、TARGET、TEST、主存档、任何备份或第三轮 restore-test。
- 不得将本地截图、账号信息、皮肤、私人路径、原始日志或完整 options.txt 上传 GitHub。
- 不得因用户反馈就把全部候选 Mod 强行启用；有明确不兼容/无原生构建的项目须维持现状并解释。

## 5. 停止条件

- 实例身份或路径映射不明确：停止并标 UNKNOWN，不猜测。
- 无法确认日志属于哪个 gameDir：停止，不把其他实例日志当作当前实例证据。
- 发现可能需要写入才能确认状态：停止，提出最小人工检查步骤。
- 发现任何现有文件状态与报告冲突：记录证据，不自行修复。
- 发现 SRC/TARGET/TEST 之间存在意外共享写目录：停止并报告，不改 junction。

## 6. 交付与验收

在本任务目录新增 `UX-STATE-CHECK-REPORT.md`，必要时在 `EVIDENCE-INDEX.md` 追加脱敏索引。报告包含：
- 检查时间、环境、实例映射与每个证据文件时间戳；
- TEST/TARGET 启用 Mod、禁用 Mod、Mod ID 和启动错误摘要；
- CozyUI+ 本体/ysnEX 文件状态及 options.txt 启用状态/顺序；
- 实际最近一次启动日志与实例的对应关系；
- 用户反馈最可能对应哪种情况，事实/推断/未知分开；
- 是否为测试隔离的预期结果，是否存在意外关闭；
- 仅给出修复建议，不实施修改；
- Git Diff、检查命令、哈希/退出码（只针对本轮只读检查）及证据边界。

验收状态必须使用 PASS / PARTIAL / FAIL / BLOCKED / UNKNOWN。只读检查未覆盖的项目标 UNKNOWN；不得将“文件存在”写成“游戏已加载”，也不得将“日志未报错”写成“所有功能正常”。

**预期价值：先查清用户看到的是哪个实例，以及 UI 是未迁入还是意外关闭，再决定是否需要恢复；不以测试为由擅自改变正式实例。**
