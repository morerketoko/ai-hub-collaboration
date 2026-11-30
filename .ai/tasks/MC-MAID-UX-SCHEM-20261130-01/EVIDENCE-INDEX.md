# EVIDENCE-INDEX — MC-MAID-UX-SCHEM-20261130-01

- 取证时间：2026-11-30 15:55–16:25（UTC+8）｜执行端：豆包（Windows 本机）
- 取证方式：PowerShell 只读命令（进程/文件/日志/JAR 解压清单）；游戏未运行；本轮零写入
- 路径代称：TEST＝UX 测试实例，TARGET＝女仆+饰品正式实例，SRC＝原 Fabric 实例；真实路径不入仓
- 原始输出（完整日志、options.txt、JAR）不入仓，只存哈希、行号与摘录

| ID | 证据 | 取证命令/来源 | 关键结果 | 关联验收 |
|---|---|---|---|---|
| EV-01 | 游戏进程状态 | `Get-Process javaw` | 核查时无 javaw，游戏未运行，TEST 可写 | UX-1, SAFE-1 |
| EV-02 | TEST 实例身份 | `args.txt` | MC 1.21.1 / NeoForge 21.1.267 / FML 4.0.45；gameDir=TEST | UX-1 |
| EV-03 | 隔离结构 | `Get-Item` mods/config/saves/resourcepacks | 均为普通目录（非 junction），与 TARGET/SRC 无共享写通道 | SAFE-1 |
| EV-04 | Mod 实存清单 | `Get-ChildItem mods` + SHA-256 | 顶层 78 JAR；重点 6 个哈希前 12 位见报告 §2.2 | UX-1, SC-1, BP-1 |
| EV-05 | 资源包选中状态 | `options.txt`（mtime 15:03:25） | resourcePacks 含 CozyUI+_v1.10 + ysnEX_v1.0a + L10nMods-zhCN + TLM legacy；incompatible 为空 | UX-2 |
| EV-06 | 资源包真实加载 | `logs\debug.log` L12513（14:41:57） | `Reloading ResourceManager` 末尾含三 `file/` 条目 | UX-2 |
| EV-07 | 缺纹理扫描 | `Select-String`（missing texture/model/Unable to load） | 0 命中 | UX-2, UX-3 |
| EV-08 | 错误面扫描 | `Select-String` ERROR/FATAL 非 mixin | 4 行：AT 警告 1 + GL Invalid scancode 2 行 + 附属 1；无崩溃/HUD 异常 | UX-3 |
| EV-09 | Double Hotbar 配置 | `config\double_hotbar.json5` | shift=21, renderCrop=0, reverseBars=false | UX-3, UX-5 |
| EV-10 | 键位绑定 | `options.txt` 键位行 | `double_hotbar.swap`=unknown（未绑）；B 键三重冲突（TB/ender backpack/JEI） | UX-5, BP-4 |
| EV-11 | 背包等级/槽位 | `config\travelersbackpack-server.toml` | 五档 27/2/2→99/6/6；Netherite 档与用户 6+6 截图吻合 | BP-1, BP-2 |
| EV-12 | 背包升级注册表 | JAR `en_us.json` + `models/item/*upgrade*` | 17 种升级物品（含 4 档 tier/blank）；无独立 filter 物品（并入 void）；tooltip 全文已核 | BP-3, BP-4 |
| EV-13 | 背包配置开关 | `travelersbackpack-server.toml` enable 行 | 全部升级 enable=true；toolSlotsAcceptEverything=false；enableSleepingBagSpawnPoint=false | BP-4 |
| EV-14 | 原理图格式盘点 | `Get-ChildItem -Recurse -Include *.litematic,*.schem,*.axiom,*.nbt` | `.nbt`×11（TEST/TARGET saves + tools）；TARGET 另有 mcfunction 蓝图数据包；无 `.litematic/.schem/.axiom` | SC-5 |

## 未取证（待第二阶段）

- UX-3 A/B 对照、UX-4 全 GUI 目视（需游戏内截图）
- SC-1/2/4 的 `.litematic` 加载·放置·`//undo` 实测、SC-3 楼梯/门朝向、SC-6/7 两种建造模式
- BP-1 背包物品 NBT（`/data get`）、BP-3 升级槽 5+1 具体 ID（tooltip/命令）
- 女仆实体/GUI 目视（SC-8 后半）

## 复现指引

- 重取 EV-05/10：读 TEST `options.txt` 对应行。
- 重取 EV-06：在 TEST `logs\debug.log` 中检索 `Reloading ResourceManager`。
- 重取 EV-12：对 TB JAR 用 `ZipFile.OpenRead` 列 `models/item/*upgrade*` 与 `en_us.json`。
- 全部命令为只读；游戏运行时不得改写 JAR/options/config 或复制世界。
