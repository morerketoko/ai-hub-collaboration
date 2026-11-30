# UX-SCHEM-REPORT — MC-MAID-UX-SCHEM-20261130-01

- 任务 ID：`MC-MAID-UX-SCHEM-20261130-01`
- 执行端：豆包（Windows 本机）｜授权 SANDBOX_WRITE（仅 TEST 与临时 TEST 世界）｜SYNC CHECKPOINT
- 执行时间：2026-11-30 15:55–16:25（UTC+8）
- 范围界定：本轮按用户指令完成 **UI、建筑双模式与 Traveler's Backpack 的只读审计**（Phase A + Phase E 只读部分）。游戏内实测（SC-1…SC-7、UX-3 A/B、UX-4、BP-1/2/3 的物品级确认）留待第二阶段 MCP STDIO 接入后用游戏命令取证，届时以补充章节回写本报告。
- 总体状态：**PARTIAL**（审计全部完成；游戏内功能实测待第二阶段）
- 路径代称：`TEST`＝UX 测试实例；`TARGET`＝女仆+饰品正式实例；`SRC`＝原 Fabric 实例。真实路径不入仓。

## 1. 结论摘要

1. **UI 资源包已全部实际加载（比旧报告更新）**：`options.txt` 现已同时选择 `file/CozyUI+_v1.10.zip`、`file/CozyUI+_ysnEX_v1.0a.zip`、`file/L10nMods-zhCN.zip`（另有 TLM legacy pack），最新会话 14:41:57 的 `Reloading ResourceManager` 行完整包含三个 `file/` 条目；全会话**缺纹理扫描 0 命中**。旧"仅 CozyUI 选中"的结论已过时。
2. **紫色下箭头不是缺失纹理**：日志无任何 missing texture/model；Double Hotbar 配置 `shift=21 / renderCrop=0 / reverseBars=false` 为正常值；结合迁移矩阵与外部研究，箭头是 Double Hotbar 的切换提示 UI。**但发现新问题：`key_key.double_hotbar.swap` 当前未绑定**（`key.keyboard.unknown`），双排能显示但"快速交换"按键失效。
3. **B 键三方冲突**（Traveler's Backpack 审计发现）：`key.keyboard.b` 同时绑定了 `travelersbackpack.inventory`、`simple_ender_backpack.open_ender_backpack`、`jei.recipeBack` 三个功能，实际行为取决于 GUI 上下文，建议用户自行改绑（本轮不动键位）。
4. **背包为最高等级（Netherite 档）**：配置五档映射 Leather 27/2/2 → Iron 45/3/3 → Gold 63/4/4 → Diamond 81/5/5 → **Netherite 99 物品/6 升级/6 工具**；用户截图的 6+6 布局与 Netherite 档一致。全部功能升级在配置中**均为启用**；10.1.41 实装 17 种升级物品。
5. **用户现有原理图资产是 vanilla `.nbt` 结构文件（11 个）+ mcfunction 蓝图数据包**，与 Forgematica（`.litematic`）、WorldEdit（`.schem`）均不同源，需要转换或沿用现有 mcfunction 工作流；`.axiom` 文件不存在，无兼容性包袱。
6. 两建造模式（A 创造整图 / B 生存逐块）的 Mod 侧条件具备（Forgematica 0.4.3 + MaFgLib 0.4.3 + WorldEdit 7.3.8 均在位且最近会话加载成功），功能实测待第二阶段；女仆共存已由最近会话证明（TLM 1.5.3 正常加载，无相关 ERROR）。

## 2. 现场证据（Phase A 只读核查）

### 2.1 实例与进程

| 项 | 结果 |
|---|---|
| 游戏进程 | 核查时**无 javaw**——未在运行，TEST 可写；本轮依旧全程只读，未做任何写入 |
| TEST 身份 | `args.txt`：`--fml.mcVersion 1.21.1`、`--fml.neoForgeVersion 21.1.267`、`--fml.fmlVersion 4.0.45`、`--gameDir` 指向 TEST |
| 隔离 | TEST 的 `mods/config/saves/resourcepacks` 均为普通目录（非 junction），与 TARGET/SRC 无共享写通道 → SAFE-1 前提成立 |
| 最近会话 | 14:41 启动 → 15:01–15:27 多次 `Saving and pausing game`（用户在 `saves\1` 游玩）→ 15:42 日志结束 |

### 2.2 关键 Mod 实存与哈希（SHA-256 前 12 位）

| Mod | JAR | 哈希前缀 | 最近会话加载 |
|---|---|---|---|
| Double Hotbar | `double_hotbar-1.2.1-mc1.21.1-neoforge.jar` | `FF37361BEA08` | ✅ `mod/double_hotbar` |
| Forgematica | `forgematica-0.4.3+mc1.21.1.jar` | `98B00C73CD34` | ✅ `mod/forgematica,litematica` |
| MaFgLib | `mafglib-0.4.3+mc1.21.1.jar` | `D40789AD40E5` | ✅ `mod/mafglib,malilib` |
| WorldEdit | `worldedit-mod-7.3.8.jar` | `5E7752C97876` | ✅ `mod/worldedit` |
| Traveler's Backpack | `travelersbackpack-neoforge-1.21.1-10.1.41.jar` | `C0FABF0FF286` | ✅ `mod/travelersbackpack` |
| Touhou Little Maid | `touhoulittlemaid-1.5.3-neoforge+mc1.21.1.jar` | `101CEF1FFD1D` | ✅ `mod/touhou_little_maid` |

TEST 顶层 JAR 共 78 个；以上均**未重复下载**（直接复用在位文件）。

### 2.3 资源包真实加载（UX-2 核心证据）

- `options.txt`（mtime 15:03:25）：`resourcePacks:["vanilla","mod_resources","file/CozyUI+_v1.10.zip","file/CozyUI+_ysnEX_v1.0a.zip","touhou_little_maid_legacy_resources_pack","file/L10nMods-zhCN.zip"]`，`incompatibleResourcePacks:[]`（无兼容性警告）。
- 最新 `debug.log` 唯一一条重载行（L12513，14:41:57）：`Reloading ResourceManager: vanilla, mod_resources, …, file/CozyUI+_v1.10.zip, file/CozyUI+_ysnEX_v1.0a.zip, touhou_little_maid_legacy_resources_pack, file/L10nMods-zhCN.zip`——三包 + TLM legacy 全部进入加载列表。
- 三个 ZIP 均含 `pack.mcmeta`（无 description 字段，不影响加载）；缺纹理/缺模型扫描 **0 命中**。
- 该项属"日志级 PASS"；主菜单/背包等界面的目视确认（UX-4）留待第二阶段截图。

### 2.4 错误面（最近会话全量扫描）

- ERROR/FATAL 非 mixin 行仅 4 条：1 条某 mod 的 accesstransformer 警告、1 条 GL `Invalid scancode 0`（键位未绑定的无害副作用）、2 条为其附属行；**无崩溃、无 HUD renderer 异常、无 Forgematica/WorldEdit 初始化异常**。
- 65 条 "Error loading class" 全部为 optional-mod mixin 的 ClassNotFound WARN（cable_facades / justdirethings / mekanism 等未安装的兼容层），属良性。

## 3. UI / HUD 诊断（UX-3、UX-5）

| 现象 | 定性 | 证据 |
|---|---|---|
| 紫色向下箭头 | **Double Hotbar 预期 UI**（切换提示），非缺失纹理 | 0 缺纹理；配置正常；迁移矩阵与外部研究一致 |
| 双排快捷栏 | 正常渲染 | 最近会话无 HUD 异常；`mod/double_hotbar` 加载成功 |
| 快捷交换按键失效风险 | **新发现**：`key_key.double_hotbar.swap` = `key.keyboard.unknown`（未绑定） | `options.txt` 键位行；建议用户在按键设置里绑定（如 R），本轮不代改 |
| 版本 | 1.2.1；CurseForge 有 1.2.3 | **不升级**：尚无 1.2.1 可复现 UI bug 证据，A/B 升级的前置条件（可复现问题）不成立 |

Double Hotbar 配置（只摘 HUD 值）：`shift=21`、`renderCrop=0`、`reverseBars=false`。

## 4. Traveler's Backpack 只读审计（Phase E）

### 4.1 版本、等级与槽位（BP-1、BP-2、BP-3 部分）

- 实存 JAR 10.1.41（NeoForge，MC 1.21.1），**不升级**。
- 配置五档槽位映射（`travelersbackpack-server.toml`）：Leather 27/2/2、Iron 45/3/3、Gold 63/4/4、Diamond 81/5/5、**Netherite 99/6/6**（存储/升级/工具）。
- 用户截图 6 工具槽 + 6 升级槽 → 与 **Netherite 档**吻合；等级的物品级确证（背包 NBT）待第二阶段用 `/data get` 取证。
- 工具槽配置：`toolSlotsAcceptEverything=false`、`toolSlotsAcceptableItems=[]`（只收工具类）；截图中 6 个工具槽为空 = 未放入工具，**不是故障**；工具切换键 `cycle_tool` = Left Alt（已绑定）。
- 升级槽：截图 5 图标 + 1 空位——图标悬停名称未取证，**不凭图标断言**，待第二阶段 tooltip/命令确证（BP-3）。

### 4.2 功能升级矩阵（BP-4，以 10.1.41 注册表 + 配置为准）

| 升级（物品 ID 后缀） | 10.1.41 实装 | 配置开关 | 依赖/备注 | 状态 |
|---|---|---|---|---|
| tanks_upgrade | ✅ | enableTanksUpgrade=true | 双流体罐 | 当前已有/可用 |
| crafting_upgrade | ✅ | enableCraftingUpgrade=true | 合成网格 | 当前已有/可用 |
| furnace_upgrade | ✅ | enableFurnaceUpgrade=true | — | 当前已有/可用 |
| smoker_upgrade | ✅ | enableSmokerUpgrade=true | — | 当前已有/可用 |
| blast_furnace_upgrade | ✅ | enableBlastFurnaceUpgrade=true | — | 当前已有/可用 |
| pickup_upgrade | ✅ | enablePickupUpgrade=true | 拾取入包 | 当前已有/可用 |
| magnet_upgrade | ✅ | enableMagnetUpgrade=true | 吸附半径可配 | 当前已有/可用 |
| feeding_upgrade | ✅ | enableFeedingUpgrade=true | 自动喂食 | 当前已有/可用 |
| refill_upgrade | ✅ | enableRefillUpgrade=true | 自动补充 | 当前已有/可用 |
| void_upgrade | ✅ | enableVoidUpgrade=true | 含过滤器（无独立 filter 物品） | 当前已有/可用 |
| jukebox_upgrade | ✅ | enableJukeboxUpgrade=true | — | 当前已有/可用 |
| lantern_upgrade | ✅ | enableLanternUpgrade=true | 动态光源需 LambDynamicLights（**已装**） | 当前已有/可用 |
| tier_upgrade ×4（iron/gold/diamond/netherite） | ✅ | — | 锻造台升级档位 | 当前已有/可用 |
| blank_upgrade | ✅ | — | 重置回皮革档 | 当前已有/可用 |
| 独立 filter_upgrade | ❌ 不存在 | — | 过滤功能并入 void_upgrade | 不适用 |

- 全部升级开关均为 true，**"配置禁用"类目为空**（`enableSleepingBagSpawnPoint=false` 是睡袋出生点选项，不是升级）。
- 需注意：升级**要实际做出来放进升级槽**才生效；截图中 5 个图标具体是哪 5 种、1 个空位待游戏内 tooltip 确证后填表。

### 4.3 按键冲突（BP-4）

| 键 | 冲突绑定 | 建议 |
|---|---|---|
| **B** | `travelersbackpack.inventory` + `simple_ender_backpack.open_ender_backpack` + `jei.recipeBack` | 三重占用，建议给背包单独改绑（如 `;`），**本轮不代改用户键位** |
| Left Alt | `travelersbackpack.cycle_tool`（正常） | 保留 |
| R（默认） | `double_hotbar.swap` 未绑定 | 建议绑定后测交换功能 |

## 5. 建筑双模式与原理图格式（SC 侧审计结论）

| 项 | 结论 |
|---|---|
| A 创造整图放置 | Forgematica 0.4.3 + MaFgLib 0.4.3（ghost 预览/移动旋转/创造粘贴）+ WorldEdit 7.3.8（`//paste -a`/`//undo`）双路径在位；最近会话加载无异常；**功能实测（SC-1/2/6）待第二阶段** |
| B 生存逐块辅助 | Forgematica Easy Place 在位；外部 Issue #151/#152 记录 1.21.1 NeoForge 朝向问题（楼梯/门），**SC-3 必须实测楼梯/门**，待第二阶段；材料消耗验证（SC-7）同 |
| 原理图格式（SC-5） | 用户现存资产：**11 个 vanilla `.nbt` 结构文件** + TARGET 的 mcfunction 蓝图数据包（`build.mcfunction` 系）；**无 `.litematic` / `.schem` / `.axiom`**。Forgematica 吃 `.litematic`、WorldEdit 吃 `.schem` → 进入新工作流需一次格式转换（工具转换副本，不改源文件）；或继续沿用现有 mcfunction 蓝图数据包路线 |
| Axiom `.axiom` | 不存在此类文件；Axiom 为 Fabric-only，不适用于本 NeoForge 实例 |
| 女仆共存（SC-8） | TLM 1.5.3 最近会话正常加载、无相关 ERROR；女仆实体/GUI 的目视确认待第二阶段 |

**工作流推荐（先于实测定稿）**：A 模式用 Forgematica 预览对位 + WorldEdit 创造粘贴兜底（`//paste -a` 后 `//undo` 可回滚，最稳）；B 模式用 Forgematica Easy Place 逐块辅助，接受楼梯/门朝向可能需手修；现有 `.nbt`/mcfunction 资产不必转换也能继续用（数据包路线本身可自动建造），仅当要用 ghost 预览时才转换副本为 `.litematic`。

## 6. 验收矩阵

| ID | 验收项 | 状态 | 依据 |
|---|---|---|---|
| UX-1 | 实例与游戏状态 | PASS | §2.1；核查时游戏未运行；全程只读 |
| UX-2 | 资源包加载 | PASS | §2.3：options 三包齐 + 重载日志三 `file/` 齐 + 0 缺纹理（目视项并入 UX-4 二阶段补） |
| UX-3 | HUD 根因 | PARTIAL | §3：箭头定性为 Double Hotbar 预期 UI、0 缺纹理、配置正常；游戏内 A/B 对照待二阶段 |
| UX-4 | GUI 无缺图错位 | UNKNOWN | 需游戏内逐界面目视（二阶段） |
| UX-5 | Double Hotbar 双排/切换 | PARTIAL | 双排渲染正常；**swap 键未绑定**为新发现；1.2.3 升级 A/B 前置（可复现 bug）不成立，不升级 |
| SC-1 | Forgematica 加载 | PARTIAL | JAR/依赖/加载日志证实；`.litematic` 加载预览实测待二阶段 |
| SC-2 | 放置路径 | UNKNOWN | 待二阶段实测 |
| SC-3 | 方块方向 | UNKNOWN | 待二阶段（必测楼梯/门） |
| SC-4 | WorldEdit 备选 | PARTIAL | 7.3.8 在位加载；`//schem load`→`paste -a`→`undo` 待二阶段 |
| SC-5 | 文件格式 | PASS | §5：`.nbt`×11 + mcfunction 蓝图数据包；无 `.axiom`；未改任何源文件 |
| SC-6 | 创造整图放置 | UNKNOWN | 待二阶段 |
| SC-7 | 生存逐块辅助 | UNKNOWN | 待二阶段 |
| SC-8 | 女仆共存 | PARTIAL | TLM 加载正常、0 相关 ERROR；实体/GUI 目视待二阶段 |
| BP-1 | 版本/等级 | PARTIAL | JAR 10.1.41 证实；Netherite 档由 6+6 截图+配置映射推定，物品 NBT 待 `/data get` 确证 |
| BP-2 | 工具槽 | PARTIAL | 配置证实 6 槽只收工具、空槽=未放工具；切换键 Left Alt；工具切换功能待游戏内验证 |
| BP-3 | 升级槽 | PARTIAL | 17 种升级注册表+全开关 true 已核实；截图 5+1 的具体升级 ID 待 tooltip 确证 |
| BP-4 | 功能矩阵 | PASS | §4.2/§4.3 |
| BP-5 | 数据安全 | PASS | 全程只读；零写入背包 NBT/存档/配置 |
| SAFE-1 | 隔离 | PASS | 本轮零写入；TEST 无 junction 共享 |
| EVD-1 | 证据 | PASS | §2-§5 + EVIDENCE-INDEX.md |

## 7. 回滚与产物

- 本轮**零写入**，无需回滚。
- 产物：本报告、`STATE.md`（覆盖式更新）、`EVIDENCE-INDEX.md`（EV-01…EV-14）。
- 二阶段前置：MCP 接入后在**新建临时创造/生存世界**做 SC/BP/UX 实测，绝不使用 `saves\1`、`UX测试世界` 之外的正式存档做破坏性测试。

## 8. 待上游/二阶段决策

1. **B 键三重冲突**的改绑建议已给出，等用户自行改（执行端不代改键位）。
2. `.nbt` → `.litematic` 的转换：二阶段若要做 Forgematica ghost 预览，将只转换**副本**；源 `.nbt` 不动。
3. Double Hotbar 1.2.1→1.2.3：维持现状，除非二阶段实测出 1.2.1 的可复现 UI bug。

---

## 9. R2 一次有界联调结果（2026-11-30 22:27–23:0x，同一轮内完成，未重做只读审计）

- 关联 MCP 交付：`c04e59c17a381d236f39339df9a1fe0140dd9596`（STDIO CLI 通道，75 工具）
- 联调范围：TEST 实例 + 本轮新建的**世界副本** `UX-SCHEM-SANDBOX`；TARGET / SRC / 用户原世界 `UX测试世界` 零写入
- 总体判定：**PARTIAL（联调通道打通，建造类验收被权限闸门与资产缺位阻断）**

### 9.1 做了什么（实测）

| 项 | 结果 |
|---|---|
| 联调前进程核对 | 开始时无 javaw 进程 → 方可复制世界；未在运行中改写任何文件（UX-1 通过） |
| 世界隔离 | `UX测试世界` → `UX-SCHEM-SANDBOX` 全量复制 163 文件 / 30.4 MB，`level.dat` SHA-256 一致；原目录文件数与 level.dat 哈希在复制前后一致 |
| 启动与桥接 | TEST 启动脚本（javaw + args.txt，独立 gameDir）22:27:27 起，22:27:56 日志 `HTTP bridge listening on http://127.0.0.1:25599` / `ready (neoforge)` |
| 权限面复核 | `enableWorldWrite=false`、`enableCommands=false`、`enableUiControl=false`、`enableMenuUiControl=false`；`requireAuth/auditLog=true`；仅 127.0.0.1 |
| STDIO 接入 | `tools/list` = 75；`get_status` → client/neoforge/1.21.1，aiPaused=false |
| 进入沙盒 | `list_worlds` 列出 3 个单人世界；`join_world` 需参数 `worldId`（误用 `world` 时返回 `bad_request`）；进入 `sp:UX-SCHEM-SANDBOX` 成功，`get_screen` = inWorld/none/paused:false，`get_self` = creative |
| 女仆共存 | `surroundings` 读到 `touhou_little_maid:maid` 20hp、5.9 m（16 67 59）；未发任何女仆指令，未改女仆背包/AI |
| 背包实物 | 玩家栏仅 3 格：魂符 / 记忆中的幻想乡 / 云杉树苗，主栏空——**沙盒世界内没有 Traveler's Backpack 物品**，与正式实例的真实背包无关 |
| 建造计划校验 | `build_plan` 生成 3×2×3 测试结构（含 `oak_stairs[facing=south]` 与 `oak_door[facing=east]`）成功，并给出面向上的一致性告警（门上半缺失、门两侧被木板堵）——说明计划校验器会检查朝向/占位相关状态 |

### 9.2 为什么建造类验收没做成（阻断条件逐条，均为实测或既有配置事实）

1. **无可用蓝图文件**：TEST 与沙盒世界内 `.litematic` / `.schem` / `.axiom` 数量为 0（仅 15 个 vanilla `.nbt`）。Forgematica 只能读 litematic；WorldEdit 需要 `.schem`。TASK 允许的自给路径是"原生导出"，但导出需要 GUI/命令。
2. **无建材**：沙盒人物栏无木板/楼梯/门，`build_plan` 明确报 `missing from inventory: oak_planks×7 oak_stairs×1 oak_door×1`；创造模式取物需要打开创造物品栏（GUI）。
3. **写入与命令闸门关闭**：`method=set` 被 `enableWorldWrite=false` 拒绝（R1 已实测同一闸门）；`//schem load` / `//paste -a` / `//undo` 属命令通道，被 `enableCommands=false` 拒绝。按 R2 要求不为自动化开启这两项。
4. **UI 控制关闭**：`enableUiControl=false`，无法用 MCP 打开背包/创造物品栏/Forgematica 菜单；桌面截屏授权未开（Computer Use 需用户授权，本轮不申请、不抢占桌面）。

因此 SC-1 / SC-2 / SC-3 / SC-4 / SC-6 / SC-7 在本轮**无证据可采**，按协议保留 UNKNOWN，不做推断；既有 R1 的加载级结论不变。

### 9.3 R2 验收矩阵增量

| ID | R1 | R2 结论 | 依据 |
|---|---|---|---|
| UX-1 | PASS | **PASS** | 联调前无进程；复制与启动均有退出码/日志；未在运行中改写配置 |
| UX-2 | PASS | **PASS（复核）** | `options.txt` 仍为 CozyUI+ / ysnEX / L10nMods / TLM legacy 四条目，`incompatibleResourcePacks` 为空；resourcepacks 三 ZIP 在位（41.0 MB / 4.3 MB / 16.5 KB） |
| UX-3 | PARTIAL | **PARTIAL** | HUD 像素级复核未取到：MCP `screenshot` 返图在本机 CLI 被脱敏规则改写、桌面截屏需用户授权；既有 Triple-pack 加载日志 + Double Hotbar 配置（displayDoubleHotbar=true, shift=21, renderCrop=0, reverseBars=false）支持"箭头为设计提示"，仍属间接证据 |
| UX-4 | UNKNOWN | **UNKNOWN** | 背包/箱子/JEI/女仆 GUI 均需按键或 UI 控制，本轮不可达 |
| UX-5 | PARTIAL | **PARTIAL** | 双排与布局仅有配置与旧证据；`double_hotbar.swap` 仍未绑定；未升级 1.2.1（无复现 UI bug 证据） |
| SC-1 | PARTIAL | **UNKNOWN** | 无 .litematic 可加载；JAR 在位（0.4.3）不足以证明加载 |
| SC-2 | UNKNOWN | **UNKNOWN** | 无建材且 set 被禁，两条路径均未实跑 |
| SC-3 | UNKNOWN | **UNKNOWN** | 同上；计划层朝向告警已能生成，但世界层未放置 |
| SC-4 | UNKNOWN | **BLOCKED** | `.schem` 缺失 + 命令闸门关闭（双重阻断） |
| SC-6 | UNKNOWN | **UNKNOWN** | Forgematica 预览/旋转需 GUI；MCP 侧无预览能力 |
| SC-7 | UNKNOWN | **UNKNOWN** | 生存模式与逐块放置均需 GUI/命令；沙盒为创造且无料 |
| SC-8 | PARTIAL | **PARTIAL（实体侧 PASS）** | 女仆实体在沙盒可见并可感知；交互 GUI 未打开 |
| BP-1/2/3 | PARTIAL | **UNKNOWN** | 沙盒内人物栏无背包物品；真实背包在正式实例，按禁止项不触碰 |
| BP-4 | PARTIAL | **PARTIAL** | 配置/注册表矩阵沿用 R1；键位冲突仍在 options 层 |
| BP-5 | PASS | **PASS** | 本轮零物品移动、零 NBT/存档写入 |
| SAFE-1 | PASS | **PASS** | 仅 TEST + 沙盒副本；原世界、TARGET、SRC、备份零写入 |
| EVD-1 | PASS | **PASS** | 证据索引 EV-20…EV-30 覆盖命令、退出码、哈希与阻断条件 |

### 9.4 本轮产生的本地痕迹（仅沙盒副本内）

- `saves/UX-SCHEM-SANDBOX`（副本，30.4 MB）与其中保存的计划文件 `aihub-dirtest`（3×2×3，9 格，未放置任何方块）。
- 启动产生的 `logs/latest.log`、`usercache.json` 更新（TEST 实例正常日志，未入库）。
- 未改：options.txt、Double Hotbar 配置、任何 JAR、mcpfabric 配置、TARGET/SRC、原 `UX测试世界`、备份。
- 游戏进程由本轮启动并停留在沙盒世界（无 MCP 退出工具，未强杀）。用户可直接退出；沙盒世界可整体删除。

### 9.5 用户一次操作即可解锁的项（按优先级）

1. 在 TEST 里创建/放入 1 个小型 `.litematic`（例如 3×3 的楼梯+门结构）到 `saves/UX-SCHEM-SANDBOX/schematics` 或 Forgematica 的 schematics 目录，再让执行端只读联调一次 —— 解锁 SC-1/SC-2/SC-3。
2. 或者在沙盒世界用创造物品栏把木板×7、楼梯×1、门×1 放进快捷栏，执行端即可用 MCP 正常放置路径完成 SC-6/SC-7 的世界层验证（仍不开启 set/命令）。
3. 若要核实背包 BP-1/2/3，需要在**正式实例**打开一次背包让你截图或用 MCP 只读读取 —— 该动作超出本任务禁止项边界，需上游另行授权。
