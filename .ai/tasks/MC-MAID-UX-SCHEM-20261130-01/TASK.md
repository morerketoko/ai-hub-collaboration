# TASK — MC-MAID-UX-SCHEM-20261130-01

- 任务 ID：`MC-MAID-UX-SCHEM-20261130-01`
- 执行端：豆包（Windows 本机）
- 上游：ChatGPT
- 模式：B 协作开发（先只读诊断，再在隔离 TEST 中修复/验证）
- 授权：`SANDBOX_WRITE`，仅限独立 UX TEST 实例
- 同步：`CHECKPOINT`
- 仓库：`morerketoko/ai-hub-collaboration`
- 分支：`task/MC-MAID-UX-SCHEM-20261130-01`
- 固定基线：`93dfa80527a0d3936e45b7c8fb33e33aa89d6ff2`
- 允许同步：仅本任务目录中的脱敏报告、清单和证据索引；不得上传 JAR、完整 options/config、世界、原始日志、截图中的私人信息或个人皮肤。

## 1. 目标

用户在独立 UX 测试版本进入测试世界后，提供 HUD 截图并反馈 UI 有加载/显示问题；同时希望拥有类似 Axiom 的原理图预览与自动放置能力。

本轮目标：
1. 识别截图中 Double Hotbar / CozyUI / 资源包叠层的真实状态，区分预期箭头、未加载主题、布局冲突和真实缺失纹理。
2. 完成 ysnEX 与 L10nMods 的启用和 UI 复验；只在 TEST。
3. 核实 Forgematica / MaFgLib / WorldEdit 是否已在 TEST 安装并实际可用；用可回滚的小型测试验证原理图加载、预览、放置、方向与撤销。
4. 如当前 Mod 有明确可复现的问题，先做最小 A/B 实验；不要未经证据就换版本或叠加更多 UI Mod。
5. 给出最适合用户实际工作流的推荐：创造模式整张蓝图直接粘贴，还是生存模式逐块 Easy Place。

## 2. 固定事实（远端报告/清单，不等于本轮现场复核）

- 目标游戏：MC 1.21.1 / NeoForge 21.1.267。
- TEST 为独立 UX 测试实例；TARGET 为正式女仆+饰品实例；SRC 为原 Fabric 实例。
- 最近资源包复验报告显示 TEST 当前只选择 `CozyUI+_v1.10.zip`；ysnEX v1.0a 与 L10nMods-zhCN 文件仍未选中。
- 最近报告称 TEST 游戏仍在运行、用户已进入 `UX测试世界`；**本轮必须先检查实际进程状态，不得假设游戏已退出。**
- 迁移矩阵记录 TEST 的 Double Hotbar 为 `1.2.1-mc1.21.1-neoforge`，两排与切换箭头曾被报告为正常；矩阵记录 Axiom 的替代方案为 WorldEdit 7.3.8 + Forgematica 0.4.3 + MaFgLib 0.4.3，曾通过加载级验证，但没有证明原理图功能已实测。
- 用户截图可见两排快捷栏与紫色向下箭头；目前没有足够证据判断箭头是 bug。旧迁移矩阵将“切换箭头”记录为 Double Hotbar 的正常显示。
- 外部研究见同目录 `UPSTREAM-RESEARCH.md`：Axiom 是 Fabric-only；Forgematica 0.4.3 + MaFgLib 0.4.3 对应 MC1.21.1 NeoForge；WorldEdit 7.3.8 支持 MC1.21–1.21.1 NeoForge。Forgematica 0.4.3 存在整合包启动崩溃报告，Easy Place 方向放置也有公开问题。

## 3. Phase A — 只读现场核查

先检查：
1. TEST / TARGET / SRC 的真实路径映射、启动 BAT 与 args.txt 的 `--gameDir`。
2. Minecraft/Java 进程是否运行；如运行，记录 PID、gameDir、启动时间，**不得关闭或终止用户游戏**。
3. TEST 的 mods 清单与 SHA-256：重点 `double_hotbar`、`forgematica`、`mafglib`、`worldedit`。
4. TEST `options.txt` 的 `resourcePacks` / `incompatibleResourcePacks` 字段；三个资源包 ZIP 存在性与 pack.mcmeta；最新日志 `Reloading ResourceManager` 的真实加载顺序。
5. 日志是否有资源包加载错误、Mixin 冲突、HUD renderer 异常、Forgematica/WorldEdit 初始化异常。
6. 查看 Double Hotbar 配置的 `shift` / `renderCrop` / `reverseBars` 等相关字段（只摘录与 HUD 有关的值，不输出整个配置）。
7. 核实当前 TEST 是否真的有 WorldEdit / Forgematica / MaFgLib JAR；不要仅凭旧 CSV 假定。
8. 核实用户已有蓝图/原理图的扩展名与来源（只列扩展名/数量，不上传文件，不打开/改写原始资产）。

若 TEST 游戏仍在运行：本阶段只读，不改 `options.txt`、JAR 或配置；等用户退出后再进入 Phase B/C。不得强制关闭游戏。

## 4. Phase B — UI 修复与验证（只在 TEST）

在确认游戏已退出、备份 TEST 当前 `options.txt` 与相关 Double Hotbar 配置后：
1. 通过游戏 UI 启用资源包，顺序从低到高：
   - CozyUI+_v1.10（底层）
   - CozyUI+_ysnEX_v1.0a（叠加）
   - L10nMods-zhCN（中文补全）
   不允许脚本直接改写 `resourcePacks` 字段。
2. 应用后检查日志 `Reloading ResourceManager` 出现三者对应 `file/` 条目，并确认无加载错误。
3. 在 TEST 的 `UX测试世界` 逐项检查：
   - 主菜单
   - 玩家 HUD（生命、饥饿、经验、双排快捷栏）
   - 背包
   - 箱子
   - JEI
   - 女仆交互 GUI
4. 逐项记录截图/日志，特别区分“箭头是 Double Hotbar 设计提示”与“紫色缺失纹理”。可在 TEST 临时切换 Double Hotbar 开/关作对照，但不要删 Mod。
5. 检查当前 Double Hotbar 版本。若为 1.2.1，官方 CurseForge 有 1.2.3 的 1.21.1 NeoForge 构建；只有当 1.2.1 的具体 UI bug 可复现且 1.2.3 的 A/B 测试能区分问题时，才在 TEST 做可回滚升级。不得直接改 TARGET。
6. 如果 UI 仍异常，使用单变量法：CozyUI only → CozyUI+ysnEX → 再加 L10nMods → Double Hotbar 开/关。一次只改变一项并留存对照。

如果游戏 UI 控制无法可靠操作（此前双击经 IPC 可能超过 250ms 阈值），不要反复盲点；交付准确的人工点击步骤，让用户接管一次即可。

## 5. Phase C — 原理图放置功能验证（只在 TEST）

### 5.1 优先核验已有 Forgematica / MaFgLib
- 若 JAR 已存在且游戏加载通过，不要重复下载/复制。
- 确认 Forgematica 菜单/快捷键能打开，能否加载小型 `.litematic` 原理图、显示 ghost/placement、移动/旋转。
- 验证 Easy Place 与 Creative Paste 两条路径，明确区分：
  - Easy Place：按蓝图逐块辅助放置，可能受服务器协议/方块朝向影响；
  - Creative Paste：创造模式快速写入世界，不等于 Axiom 全部笔刷/实体编辑能力。
- 外部 Issue #152/#151 记录 1.21.1 NeoForge Easy Place 方向错误；必须实际测试楼梯、门、朝向敏感方块，不能只测普通方块。
- 外部 Issue #163 报告 0.4.3 在部分整合包启动崩溃；当前 TEST 若能正常启动，不代表 schematic load/placement 已通过。不要盲目降级到 0.4.2，也不要忽略安全修复公告。

### 5.2 WorldEdit 作为直接粘贴备选
- 若 WorldEdit 7.3.8 已存在，先验证命令可用，不重复安装。
- 在可丢弃的 TEST 副本/临时创造世界测试：
  `//schem load <small-test>`
  `//paste -a`
  `//undo`
- 验证方块方向、容器/方块实体（若样本包含）、空气处理与撤销。
- WorldEdit 是直接粘贴/编辑命令工具，不要宣称它提供 Forgematica 的 ghost projection 或 Axiom 的完整编辑 UI。

### 5.3 测试世界隔离
- 如果 `UX测试世界` 当前游戏运行，不得在线复制世界文件。
- 游戏关闭后优先复制 `UX测试世界` 为独立 `UX-SCHEM-SANDBOX`，或新建临时创造世界。
- 只在临时世界放置/撤销测试结构；不得在 `自动化基地`、原主存档、正式 TARGET 世界或任何备份中测试。
- 如果当前没有可安全复制的原理图文件，可在临时世界建一个很小的测试结构并导出测试文件；不要改动用户原始蓝图。
- 记录支持格式：`.litematic`、Sponge `.schem`、vanilla `.nbt` 等；确认用户现有文件是否需要转换。Axiom `.axiom` 不应假定与 Forgematica 兼容。

## 6. 范围与禁止事项

允许：
- 读取 SRC/TARGET/TEST 配置与日志；
- 备份 TEST 的 options / Double Hotbar 配置 / 被替换 JAR；
- 仅在 TEST 中通过游戏 UI启用资源包；
- 在 TEST 中可回滚地测试 Double Hotbar 1.2.3；
- 在 TEST 中验证已安装的 Forgematica / WorldEdit；
- 在临时 TEST 世界放置和撤销测试结构。

禁止：
- 修改 TARGET、SRC、REF、原 Fabric 实例、正式 `自动化基地`、主存档、任何备份或 NEXT-ROUND-03 restore-test；
- 在游戏仍运行时改写其 JAR/options/config 或复制世界；
- 删除/覆盖用户原始原理图、蓝图、资源包或存档；
- 未经证据直接把 Forgematica 0.4.3 降级；
- 将 `.axiom` 文件改名冒充 `.litematic` / `.schem`；
- 上传 JAR、皮肤、世界、完整 options/config、原始日志、私有截图或原理图文件；
- 更换 Minecraft / NeoForge / Java 版本，或新增大型 UI Mod；
- 创建计划任务、自启动、服务、改防火墙；
- 合并 main、强推或越出任务目录提交。

## 7. 停止条件

- TEST gameDir 无法确认：停止。
- 游戏正在运行：只读，等待用户正常退出。
- 发现 TEST 与 TARGET/SRC 共享可写 mods/config/saves：停止并报告，不改 junction。
- 资源包提示不兼容、崩溃或严重渲染异常：回滚 TEST 当前单项变更。
- Forgematica 加载 schematic 导致 crash：保留日志，停止继续粘贴，不降级/补丁 JAR；先报告根因。
- 原理图文件格式不明或需要转换原始文件：先复制到临时测试副本，不改源文件。
- 任何步骤要求改动 TEST 以外目录：停止。

## 8. 验收标准

| ID | 验收项 | PASS 标准 |
|---|---|---|
| UX-1 | 实例与游戏状态 | TEST gameDir 明确；未在游戏运行时改写文件 |
| UX-2 | 资源包加载 | CozyUI、ysnEX、L10nMods 均在 options 与重载日志中出现 |
| UX-3 | HUD 根因 | 明确区分 Double Hotbar 箭头、主题资源包未加载、布局偏移、缺失纹理 |
| UX-4 | GUI | 背包/箱子/JEI/女仆 GUI 无明显缺图、错位、遮挡 |
| UX-5 | Double Hotbar | 两排、切换键与布局工作；若更新 1.2.3，需 A/B 证据 |
| SC-1 | Forgematica 加载 | 已有 JAR 与依赖版本确认；能加载小型 .litematic 并显示预览 |
| SC-2 | Forgematica 放置 | Creative Paste 或 Easy Place 至少一条路径实际成功；记录另一条路径的限制 |
| SC-3 | 方块方向 | 楼梯/门等朝向敏感方块方向正确，否则标 PARTIAL/FAIL |
| SC-4 | WorldEdit 备选 | 若已安装，.schem 载入、paste -a、undo 在临时世界成功 |
| SC-5 | 文件格式 | 用户现有原理图扩展名与兼容路径明确；不修改原始文件 |
| SAFE-1 | 隔离 | 只改 TEST 与临时测试世界；正式实例/主存档零写入 |
| EVD-1 | 证据 | 日志摘录、命令/退出码、配置哈希、截图索引和回滚说明齐备 |

未执行项标 UNKNOWN；只证明 JAR 在位或 Mod 加载不能标记功能 PASS。

## 9. 交付

新增 `UX-SCHEM-REPORT.md`，更新本任务 `STATE.md` 与 `EVIDENCE-INDEX.md`。
报告应给出：
- UI 当前真实状态、截图问题逐项解释；
- ysnEX/L10nMods 是否实际加载；
- Double Hotbar 当前版本及是否需要更新；
- Forgematica / MaFgLib / WorldEdit 的真实 JAR 与功能测试；
- 用户现有原理图格式与推荐工作流；
- 本轮 TEST 文件变更、备份哈希、回滚方法；
- PASS/PARTIAL/FAIL/BLOCKED/UNKNOWN 验收矩阵；
- 明确声明正式实例、原存档与备份未改动。


## 11. 用户追加要求（2026-11-30）

用户确认需要两种原理图建造模式：
- A：Axiom 式完整建筑预览、移动/旋转、创造模式整图放置；
- B：生存模式按蓝图逐块辅助建造，使用玩家实际材料。
两种都纳入本任务验收。并要求与女仆整合包共存。**共存不等于让 Touhou Little Maid 自动获得建筑 AI**；本轮只验证 Mod 共存、女仆实体可见/交互界面正常，不开发女仆建造 AI。

### Phase E — Traveler's Backpack 功能审计（只读）

固定背景：
- 迁移矩阵记录 TEST 安装 Traveler's Backpack 10.1.41 NeoForge（MC 1.21.1）。
- 用户上传的背包 GUI 截图可见左侧 6 个绿色工具槽（看起来均为空），右侧 6 个升级槽（5 个有图标、1 个空槽）。这提示可能有尚未利用的工具槽/升级槽，但截图不提供悬停名称，不能仅凭图标断言具体升级内容。
- 6 个工具槽和 6 个升级槽与最高等级背包的布局相符，但实际等级仍须读取物品数据/游戏提示确认。

执行：
1. 只读核实 TEST 实际 Traveler's Backpack JAR、NeoForge 版本和配置；不升级 10.1.41。
2. 在 TEST 只读打开背包 GUI，检查标题、存储容量、工具槽、升级槽、按钮、按键绑定与悬停 tooltip；记录每个可识别升级的准确名称/物品 ID。
3. 核实左侧 6 个工具槽是否确实为空；核实右侧升级槽实际占用数量与空位。不要移动或替换任何物品。
4. 对照 1.21.1 版本的功能升级清单，检查 Tanks、Crafting、Furnace、Smoker、Blast Furnace、Pickup、Magnet、Feeding、Refill、Void、Jukebox 等能力是否在该版本可用/是否已安装；配置关闭与未安装升级要分开。
5. 检查 CozyUI/ysnEX/L10nMods 是否遮挡背包按钮或隐藏功能。必要时在 TEST 做单变量资源包对照。
6. 检查 B 键与其他 Mod 的键位冲突；仅报告建议，不擅自改用户键位。
7. 交付一个“当前已有 / 未安装 / 被配置禁用 / 按键冲突 / 尚未验证”的功能矩阵，并按实际收益建议升级槽安排。

禁止：
- 不丢弃、转移、合成、升级、染色、放置、装备/卸下背包；
- 不修改背包 NBT、玩家存档、配置或物品数据；
- 不改动用户现有背包内容；只做只读检查。

### 新增验收项

| ID | 验收项 | PASS 标准 |
|---|---|---|
| SC-6 | 创造模式整图放置 | 在临时创造世界完成原理图预览、移动/旋转、整图放置与撤销/回滚验证 |
| SC-7 | 生存逐块辅助 | 在临时生存世界以实际材料完成小型结构逐块放置，方向正确、材料消耗可读回 |
| SC-8 | 女仆共存 | Touhou Little Maid 正常加载；女仆实体与交互 GUI 可用；不声称已实现女仆自动建造 |
| BP-1 | 背包版本/等级 | 确认 10.1.41 实际 JAR、背包等级与存储容量 |
| BP-2 | 工具槽 | 准确确认 6 个工具槽状态与工具切换功能 |
| BP-3 | 升级槽 | 准确识别所有升级槽 item ID/tooltip、占用/空位与功能 |
| BP-4 | 功能矩阵 | 区分已安装、未安装、配置禁用、键位冲突和未知 |
| BP-5 | 数据安全 | 背包物品、NBT、玩家存档与配置零写入 |

以上新验收项未实测前均为 UNKNOWN；不允许仅凭截图推断某个升级已安装或损坏。
