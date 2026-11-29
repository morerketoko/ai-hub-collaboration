# UX-STATE-CHECK-REPORT — 模组与 UI 当前启用状态核查（只读）

- 任务 ID：`MC-MAID-20261129-01`
- 轮次：Fabric 体验迁移轮后续核查（执行 `UX-STATE-CHECK.md`，固定基线 HEAD `34cf2b8`；执行时远端 HEAD `a3be680`）
- 执行端 / 环境：豆包执行端，Windows 11 本机
- 授权 / 同步：`READ_ONLY` / `CHECKPOINT`（仅本任务目录脱敏文本）
- 检查时间：2026-11-30 02:16–02:24（UTC+8）
- 路径代称（仅本机解析，不入仓）：`SRC`=原 Fabric 实例、`TARGET`=NeoForge 正式目标实例、`TEST`=UX 隔离测试实例、`REF`=参考实例、`MC_ROOT`=Minecraft 根目录
- 总体状态：**PARTIAL**（实例身份、模组启用状态、日志归属已确认；资源包实际加载为否已确认；Double Hotbar / Quick Skin 无持久证据，UNKNOWN）

## 1. 结论（先给答案）

1. **用户"没有完全启动所有模组"的观察成立，且极可能看到的是 TARGET**：TARGET 的 `mods` 目录只有 **31 个顶层 JAR**，无禁用目录，`resourcepacks` / `shaderpacks` 目录为空，`options.txt` 的 `resourcePacks:[]`。本轮 78 Mod 与 P0 实验全部在 `TEST`，按既定隔离策略**从未迁入 TARGET**。
2. **"UI 看起来像被关闭了"也成立，而且是双重原因**：TARGET 根本没有资源包与光影文件；`TEST` 虽有三套资源包文件，但最近实际游玩会话（01:40–01:58）与最近一次启动（01:58–02:07）的 `Reloading ResourceManager` 列表**均只有 `vanilla, mod_resources, mod/...`，没有任何 `file/` 资源包，CozyUI 关键词 0 命中**，当前 `options.txt` 亦为 `resourcePacks:[]`。
3. **据此撤回上一轮的部分结论**：上一轮 REPORT / MOD-MIGRATION-MATRIX 中"CozyUI+ 主菜单与背包深色主题游戏内实测通过"**不成立，属误判**。CozyUI+ 在 NeoForge 侧从未真正启用过，P0-UI 项应判 **UNKNOWN（文件齐备、配置未生效、未加载）**。
4. **光影与模组本体不受影响**：`TEST` 日志明确 `Using shaderpack: BSL_v10.1.8.zip`（01:40:09 与 01:58:15 两次），`iris.properties` 为 `enableShaders=true` / `shaderPack=BSL_v10.1.8.zip`；78 个顶层 JAR 全部在 `mods`，禁用目录 0 件。
5. 本轮未做任何修复（符合 READ_ONLY），修复建议见 §6。

## 2. 实例映射与证据时间戳

| 代称 | 启动入口（代称化） | 加载器/版本 | mods 顶层 JAR | 禁用目录 | options.txt | 最近 latest.log |
|---|---|---|---|---|---|---|
| `SRC` | MC_ROOT 根目录 BAT（Fabric 直启） | Fabric 1.21.11 | 78（另 2 件在 `mods-disabled`：highlighter、krypton） | 2 | 16,338 B @11-27 04:20，`resourcePacks` 含 3 个 file 包 | 11-27 04:21 |
| `TARGET` | 目标实例内 BAT（双击 javaw @args.txt） | NeoForge 21.1.267 / MC 1.21.1 | **31** | 0 | 4,926 B @11-30 01:12:47，`resourcePacks:[]` | 11-30 01:09–01:13 |
| `TEST` | 测试实例内 BAT（同上形式） | NeoForge 21.1.267 / MC 1.21.1 | **78** | 0 | 12,850 B @11-30 02:07:12，`resourcePacks:[]` | 11-30 01:58–02:07 |
| `REF` | 参考实例 BAT | NeoForge 1.21.1 | 218 | 5 | — | 11-27 03:49 |

- 两个实例的 BAT 内容结构一致（`chcp 936` → `cd /d %~dp0` → `javaw "@args.txt"`），`args.txt` 中 `--gameDir` 分别指向各自实例；日志首行 ModLauncher 参数与目录一一对应，**日志归属可确定，无跨实例混用**。
- `SRC` 的启动入口是 MC_ROOT 根目录下的独立 BAT（`--gameDir` 指向 SRC），与两个 NeoForge BAT 互不相关。

## 3. 模组启用状态核查

- `TEST`：78 个顶层 JAR，`mods-disabled` / `.disabled-mods` / `.disabled` 均不存在，**无任何文件被禁用**。
- `TARGET`：31 个顶层 JAR，无禁用目录。31 件为世界重建基线（女仆本体、饰品链、装饰与前置），不含本轮 UX 件。
- `REF`：218 件，其中 5 件位于 `.disabled-mods`（Chunky、create_archived、everyxhotpot、MuoniumPlayer、radium），与本任务无关。
- 口径说明（回答"78 / 86 / 98 三个数字"）：
  - **78** = `SRC`/`TEST` 的**顶层 JAR 数量**，且 1 JAR 对应 1 个主 modId（本轮逐件解析 fabric.mod.json / neoforge.mods.toml 实测）；
  - **98** = `TEST` 启动日志中 `Found mod file` 行数，含 jar-in-jar 内嵌模块与部分库模块；
  - **86** = 游戏标题栏/Mods 界面显示的 FML 注册模组数，含内嵌子模块。
  - 三者口径不同，此前报告混用，本轮以"顶层 JAR 78 件、modId 77 个（`mezz_config`、`kotlinforforge` 的 toml 未解析出 id）"为准。精确的 86 拆分仍为 UNKNOWN。

## 4. UI / 资源包 / 光影核查（关键证据）

- 文件层：`TEST` 的 `resourcepacks` 有 `CozyUI+_v1.10.zip`（41,002,293 B）、`CozyUI+_ysnEX_v1.0a.zip`（4,343,346 B）、`L10nMods-zhCN.zip`（16,509 B）；`shaderpacks` 有 BSL 与 Complementary 各一份。三套包 `pack.mcmeta` 格式：CozyUI 本体 `pack_format 15 / 支持 1–64`、ysnEX `min_format 15 / 支持 15–999`、L10nMods `支持 1–64`，**均兼容 1.21.1，不存在格式被拒的可能**。
- 配置层：`TEST` 当前 `options.txt` 为 `resourcePacks:[]`、`incompatibleResourcePacks:[]`（12,850 B，游戏退出时写入）。`iris.properties` 为 `enableShaders=true`、`shaderPack=BSL_v10.1.8.zip`。
- 运行层（决定性）：
  - 01:40 会话（实际建世界并游玩的会话）：`Reloading ResourceManager: vanilla, mod_resources, mod/...`，**含 `file/` 判定为 False，长度 1687 字符，全为其后 mod 资源**；`CozyUI` 关键词 0 命中。
  - 01:58 启动（最近一次）：同样只有 `vanilla, mod_resources, mod/...`；该次会话无 `Starting integrated minecraft server`、无 `Preparing spawn area`，即**只停在主菜单**，02:07:27 `Stopping!` 退出。
  - 同一会话 `Using shaderpack: BSL_v10.1.8.zip`，说明**光影生效、资源包未生效**——两者互不矛盾，Iris 与资源包选择互不影响。
- 世界层：`TEST/saves/UX测试世界` 最后保存于 01:55:41，是唯一一次建世界的证据；该世界**只存在于 TEST**，`TARGET` 与 `SRC` 未受影响。

## 5. 用户反馈最可能对应的情况

| 可能性 | 判定 | 依据 |
|---|---|---|
| 用户看的是 TARGET，未迁入符合隔离策略 | **最可能（事实级）** | TARGET 仅 31 JAR、资源包与光影目录为空、`resourcePacks:[]` |
| TEST 资源包曾启用但后续被改回 | **已排除** | 所有 TEST 会话日志均无 `file/` 包，从未启用过，不是"后来关闭" |
| 资源包文件被移动/缺失 | **已排除** | 三套包均在原位，大小与源一致 |
| 资源包版本不兼容被丢弃 | **已排除** | 三个 `pack.mcmeta` 均声明兼容 1.21.1 |
| 上一轮"CozyUI 实测通过"为误判 | **成立** | 见 §4 运行层证据 |
| `options.txt` 合并写入为何未生效 | **UNKNOWN** | 只能看到结果（空列表），无写入中间态留存；可能与手写键值未被游戏接受、或首启后被规范化覆盖有关 |

事实 / 推断边界：§4 的全部日志行、文件大小、时间戳为事实；"上一次手写 `options.txt` 未生效"为推断，未复现。

## 6. 修复建议（本轮不执行）

1. **先确认要玩哪一个**：要看 78 Mod 的完整整合包，应双击 `TEST` 的 BAT；`TARGET` 目前是世界重建基线（31 件），按 REVIEW-03 决策，体验件迁入需等世界重建验收之后。
2. **UI 恢复的正确做法是在游戏内启用**：进入 `TEST` → 选项 → 资源包，按 `CozyUI+_v1.10`（下）→ `CozyUI+_ysnEX_v1.0a`（上）→ `L10nMods-zhCN` 的顺序启用并应用，然后检查主菜单全景、背包、箱子 GUI、女仆 GUI、双排快捷栏纹理是否被覆盖。**不要再用脚本改 `options.txt`**，上一轮即为反例。
3. 若资源包列表里三套包显示为"不兼容"，记录下来发回，再判断是否需要找 1.21.1 专用构建（当前 mcmeta 显示兼容，预计不会出现）。
4. Double Hotbar 与 Quick Skin 需在同一会话内一次性复核并留存证据（进游戏后截图落盘到本机证据目录，仓内只放文件名与哈希）。
5. Complementary 光影至今未切换验证，建议在同一次复验中一并做 A/B。

## 7. 本轮证据与命令（只读）

以下命令均只读、退出码 0，未修改任何实例文件；证据只保留脱敏摘要，原始日志与截图不出仓。

| 编号 | 检查内容 | 方法（脱敏） | 结果摘要 |
|---|---|---|---|
| E-11 | 实例映射与 BAT 入口 | 枚举实例目录、读 BAT 文本、比对 args.txt 的 `--gameDir` | 4 个实例映射确定，日志归属一致 |
| E-12 | mods / 禁用目录计数 | 目录枚举 + JAR 元数据解析 | TARGET 31、TEST 78、SRC 78(+2 禁用)、REF 218(+5 禁用) |
| E-13 | 78 项源 Mod 全量清单 | 逐件解析 fabric.mod.json | 78 行，见 `source-mod-manifest.csv`（60 已迁移 / 7 未迁移 / 5 策略不迁移 / 1 非等价替代 / 1 替代 / 1 已替代 / 3 不适用） |
| E-14 | 资源包内 mcmeta 兼容性 | 只读读取 ZIP 内 `pack.mcmeta` | 三套均兼容 1.21.1 |
| E-15 | 资源包是否实际加载 | 解压历史日志检索 `Reloading ResourceManager` / `CozyUI` / `file/` | 全部会话无 `file/` 包，CozyUI 0 命中 → 从未加载 |
| E-16 | 光影是否生效 | 检索 `Using shaderpack` 与 `iris.properties` | BSL 生效，两次会话均确认 |
| E-17 | 世界是否只在 TEST | 校验 `saves` 目录与日志建世界行 | 仅 TEST，01:55:41 保存；TARGET/SRC 未变 |

## 8. 与 REVIEW-03 的关系

- 已补 REVIEW-03 §4 要求的完整源清单：`source-mod-manifest.csv`（78 条，一一对应，无遗漏）。
- 已按实际源目录解释历史清单差异：`appleskin`、`carryon`、`comforts`、`craftingtweaks`、`immediatelyfast`、`jade`、`itemswapper` 确实是源启用项，上一轮矩阵漏列；`ironchest`、`spikyspikes`、`toms_storage`、`icys-better-horses` 在源清单内，上一轮误归"目标保留（源无对应）"，本轮已修正为"已迁移"。
- `trender` 不在源 78 件内，来自 REF/TEST 的依赖链，不属源清单。
- §7 要求的"后续提交仅写任务目录"本轮遵守：新增文件全部位于 `.ai/tasks/MC-MAID-20261129-01/`。

## 9. 验收状态

| 项 | 状态 | 说明 |
|---|---|---|
| 实例身份与日志归属 | PASS | 4 实例映射、args.txt、日志三者一致 |
| 模组启用/禁用状态 | PASS | 全部启用，禁用目录为空（REF 的 5 件禁用与本任务无关） |
| 资源包文件存在性 | PASS | 三套齐备且兼容 |
| 资源包实际加载 | **FAIL（事实为未加载）** | 所有会话无 `file/` 包；对应 P0-UI 项应判 UNKNOWN 而非通过 |
| 光影实际生效 | PASS | `Using shaderpack: BSL` |
| Double Hotbar / Quick Skin 功能 | UNKNOWN | 无持久证据，仅屏幕观测被记录 |
| 世界安全 | PASS | 世界仅在 TEST；TARGET/SRC/备份零写入 |
