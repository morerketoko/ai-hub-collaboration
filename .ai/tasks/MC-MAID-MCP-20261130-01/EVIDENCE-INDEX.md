# EVIDENCE-INDEX — MC-MAID-MCP-20261130-01

> 取证时间 2026-11-30（UTC+8）。执行环境：Windows / PowerShell 7 + Node v22.23.2。
> 所有摘录为真实工具输出的截断/打码版本；token、配置原文、玩家名、截图、原始日志按 TASK §12 不入库。
> 调用姿势：`node mcp_cli.mjs call <tool> '<json>'`，env `MCP_SERVER_CMD=node`、`MCP_SERVER_ARGS=<sandbox-node>\node_modules\npm\bin\npx-cli.js -y mcpfabric-mcp-server@1.0.3`、`MCPFABRIC_TOOLSETS=play`。

## EV-01 版本/依赖核对
- JAR：`mcpfabric-neoforge-1.0.1+1.21.1.jar`（Modrinth 版本 ID 3T2JAtcs），349,469 B
  - SHA-256 `55ad048d33a7f339243e21acca487476cd251f24776bbd3515d16ab1423dec4f`
  - SHA-1 `58f88b7539eef4cea00330129943c055eeffa838` = Modrinth 公布值（比对命令 `Get-FileHash -Algorithm SHA1`，退出码 0）
- Node v22.23.2 / npm 10.9.8（`node -v` / `npm -v`，退出码 0；≥22.16 ✓）；npm dist-tag `mcpfabric-mcp-server@1.0.3`（engines node≥22.16）
- 游戏端：MC 1.21.1 / NeoForge 21.1.267 / FML 4.0.45（启动参数核对）

## EV-02 Mod 启动与 bridge（debug.log 摘录）
```
[mcpfabric] HTTP bridge listening on http://127.0.0.1:25599
[mcpfabric] ready (neoforge)
```
- 端口实测：`Get-NetTCPConnection -LocalPort 25599` → `127.0.0.1:25599` LISTEN（loopback，未开 LAN）
- 游戏启动无崩溃、无 Mixin 报错；mods 目录 79 JAR

## EV-03 安全配置（键清单，值不外传）
- `host=127.0.0.1, requireAuth=true, auditLog=true, enablePlayerControl=true, enableVision=true`
- `enableWorldWrite=false, enableCommands=false, enableUiControl=false, enableMenuUiControl=false, enableSupervisedControl=false, enableDevTools=false`
- 默认值曾为 `enableWorldWrite=true / enableCommands=true`，仅改这两个布尔（备份 `.bak-20261130`），其余键保持
- `writeDiscoveryFile=true`（discovery 文件仅本机，不入库）

## EV-04 STDIO 连接与工具发现（mcp_cli 通道）
- `node mcp_cli.mjs list` → **75 个工具**（play 工具组；含 get_status/join_world/get_self/get_inventory/describe_scene/surroundings/observe/map_view/travel_to/navigate_to/set_movement/jump/look_at/break_block/place_block/use_item/use_entity/open_container/container_transfer/build_plan/build_structure/build_verify/collect_blocks/craft_item/job_status/job_cancel/stop_navigation/screenshot/close_screen/get_screen 等）
- `call get_status` → `mcpfabric 1.0.1+1.21.1 · client · capabilities: control/interact/navigation/vision/perception`
- 已绕过的两个 Node 坑（均有报错原文）：`spawn EINVAL`（spawn *.cmd 需 shell:true）；`Cannot find module npm-prefix.js`（npx.cmd 的 %~dp0 解析坏，直调 npx-cli.js 解决）

## EV-05 结构化观察（真实调用，摘录）
- `list_worlds` → `sp:1`、`sp:UX测试世界`；`join_world` → `inWorld`
- `get_self` → 创造模式、overworld、坐标/朝向/速度正常（后经移动验证动态变化）
- `get_inventory` → 热栏：魂符×1、记忆中的幻想乡（任务书）×1；主栏/护甲空（全程只读，未改动）
- `describe_scene` → 射线网格命中正常（grass_block/spruce_leaves/netherrack 等，与 surroundings 互证）
- `observe` → 169 区块 POI：chest @ 12 69 64（62m）、barrel×5、crafting table、furnace 等

## EV-06 安全闸门实弹探针（关键）
- `send_chat "/time query daytime"` → 拒绝：`Commands are disabled in mcpfabric.config.json (enableCommands=false)`
- `build_structure method=set` → 拒绝：`World writes are disabled in mcpfabric.config.json (enableWorldWrite=false)`
- 远距 `place_block` → `OUT_OF_REACH`（5 格门禁）；非方块物品 `place_block_at` → `The main hand holds no block`（诚实拒绝，无绕过）

## EV-07 暂停态诊断与解除（重要操作知识）
- 症状：`set_movement {forward:true}` 返回 `input updated` 但 `get_self` 位移恒为零；`navigate_to` → `stuck:true, ticksWithoutProgress:763`
- 诊断：`get_screen` → `{"screen":"pause","paused":true}`；`close_screen` 后即刻复发
- 处置：Win32 `SetForegroundWindow` 恢复游戏窗口 + `close_screen` → `{"screen":"none","paused":false}`
- 结论：单人游戏失焦自动暂停冻结 tick 驱动控制；MCP 控制前必须确认 `paused:false`

## EV-08 移动与寻路实测
- 移动电池：`set_movement {forward:true}` 1.5s → 坐标 `(28.30,64,3.97) → (36.42,62,-5.37)`（位移 12 格，`stop_movement` → `stopped`）
- `jump` → `{"ok":true,"message":"jump"}`（y 递增实测随移动电池体现）
- `travel_to (12,69,64)` → `job #1 travel [done] 27s — arrived near 12 69 64 after 3 segments`（70m 森林穿行）
- `travel_to (39,64,-6)` ×2 → `arrived near … after 1 segment / 0 segments`
- `navigate_to` 复杂树冠区 → `not_found: No path found to target within the search budget`（如实记录；以 travel_to/手动移动补位）
- `stop_navigation` → `navigation stopped`（STOP 路径可用，MCP-6/8 之 STOP 语义 ✓）

## EV-09 破坏实测
- `break_block mode:survival` → `mining_finished … result: broken`（事件入 poll_events）
- `break_block mode:instant` → `{"mode":"instant","method":"creative","broke":true,"serverBlock":"minecraft:air"}`（服务端读回，多格一致）

## EV-10 放置与回滚实测（MCP-6 核心）
- `place_block (14,69,62)`（草地上方，手持云杉树苗）→
```json
{"result":"SUCCESS","placed":true,"target":{"x":14,"y":69,"z":62,
 "serverBlock":"minecraft:spruce_sapling","serverState":"minecraft:spruce_sapling[stage=0]"}}
```
- 反例：netherrack 上放树苗 → `result:"FAIL", placed:false`（放置合法性校验真实生效）
- 回滚：两处测试树苗 `break_block instant` → `serverBlock: minecraft:air` 读回 ✓

## EV-11 女仆共存（只读感知）
- `surroundings` 多次读到 `touhou_little_maid:maid 20hp`（近点 2.0m @ 41 64 -6；村庄 5.1m @ 16 69 65；3.6m @ 9 68 61）
- 全程 70m+ 移动中女仆自动跟随（TLM 自身 follow 行为），MCP 侧未发任何女仆指令（无 use_entity 调用；UUID 暴露面缺失）
- 旅途中 job 日志记录 `hit touhou_little_maid:fairy`（对敌对妖精的自然战斗；未碰女仆）

## EV-12 Agent runtime / job 语义
- `agent_brief`/`map_view`/`poll_events`（player_join、mining_finished 事件）正常
- `collect_blocks spruce_log` → `done: broke 2/2 spruce_log; inventory +nothing; the drop … is still on the ground`（创造模式不拾取的原版语义）
- job 日志含 `segment toward … ended: stuck`、进度行 `(poll job_status to follow it; job_cancel stops it)`；`job_cancel`/`stop_navigation` 停止路径可用
- `job_status` 按连接会话隔离（新连接显示 `no jobs yet`，非缺陷，已记录）

## EV-13 建造实测（MCP-8 核心）
- 缺料路径：`build_plan`（dirt×1）→ `missing from inventory: dirt×1`；`build_structure method=place` → `job #1 build [failed] — missing materials: dirt×1 (in creative, method set writes blocks without items)`（诚实失败，且明示禁用直写）
- 成功路径：`build_plan mcp-success2`（palette S=minecraft:spruce_sapling，草地单元）→ `materials: spruce_sapling×1 · inventory has all materials`
- `build_structure method=place` → `job #1 build [done] 0s — result: placed 1/1 · cleared 0/0` + `verify: ok 1/1 · the build matches the plan`
- `build_verify` 前置比对能力：`ok 0/1 · missing 1 · missing: 36 67 -5 dirt`（世界-计划逐格比对真实有效）

## EV-14 容器与物品保护
- `open_container (12,69,64)` → `opened chest (generic_9x3, 27 slots) · memory #1 · contents: flint_and_steel×2 golden_pickaxe×1 fire_charge×1`
- `container_transfer take` → `took … · container now: empty`；用毕 `container_transfer put` 逐项归还 → `container now: flint_and_steel×2 golden_pickaxe×1 fire_charge×1`（与原样一致）
- `screenshot {marks:true}` → MCP 返回 `type:image` 图像内容成功（图像本体按 §12 不入库）
- 装备/背包：全程只读（MCP-10 ✓）；背包内仅新增 1 个自有云杉树苗（创造模式放置不消耗的测试材料，来源为己方 collect，未取自任何用户资产）

## 未取证清单（如实列出）
- Doubao Desktop 连接器通道的 tools/list 与 get_status（MCP-4 待接入）
- .schem import/build（范围内无可用文件）
- use_entity（UUID 暴露面缺失）、craft/plan_craft、export_schematic、drop_slot、战斗自动化
- 长时稳定性（TPS/FPS 回归仅凭主观观感，无量化数据）→ UNKNOWN
