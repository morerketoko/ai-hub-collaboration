# Execution Report — MC-MAID-MCP-20261130-01

- 任务 ID / 轮次：MC-MAID-MCP-20261130-01 / R1
- 执行时间：2026-11-30 16:10–18:40（UTC+8，Asia/Shanghai）
- 执行端：豆包（Windows 本机）；上游：ChatGPT
- 仓库/分支：morerketoko/ai-hub-collaboration，task/MC-MAID-MCP-20261130-01
- 固定基线：0c803610e3194ab359fa7877750206950064fba0（用户固定 HEAD：bf227313dc6d0ec205acc6fb6b1d603ff8098351）
- 授权等级 / SYNC：SANDBOX_WRITE（仅 TEST 实例 + 任务目录 + 无冲突用户级 Skill）/ CHECKPOINT
- 总体状态：**PARTIAL**（核心游戏内行为验收全部实测通过；Doubao Desktop 连接器项待接入，见 §7）

## 1. 结论摘要

**已完成（事实）**：MCP Fabric 1.0.1+1.21.1-neoforge 按固定版本装入 TEST，安全配置按最小权限收口（worldWrite/commands/ui/devtools 全关，鉴权与审计开），Node MCP Server（mcpfabric-mcp-server@1.0.3）经 STDIO 实测列出 **75 个工具**并完成 **30+ 次真实调用**。游戏内真实行为全部实测：移动（1.5s 位移 12 格）、段式寻路（70m/27s/3 段）、停止、跳跃、破坏（服务端读回 air）、放置（`SUCCESS, serverBlock: minecraft:spruce_sapling[stage=0]`）、建造（`placed 1/1 … the build matches the plan`）、缺料诚实失败、安全闸门实弹探针（commands 与 worldWrite 两个闸门均返回拒绝）、容器开/取/还（箱子内容物复原）、女仆只读感知（全程跟随移动）。

**受阻（事实）**：Doubao Desktop「自定义 STDIO 连接器」项 `minecraft` 未创建——该步骤需在豆包应用设置界面手动操作，本轮未抢占桌面 GUI（历史 Computer Use 会话曾被用户 Esc 取消，按"不强试"处理）。已提供一键参数卡与停用/删除方法（§7）。降级通道（本机 STDIO CLI 客户端 `mcp_cli.mjs`）已完成等效的连接、工具发现与真实调用验证。

**关键发现（推断已标注）**：① 单人游戏失焦自动暂停会冻结一切 tick 驱动控制，表现为零位移/卡 job；恢复窗口焦点 + `close_screen` 即解除（实测前后对比）。② 创造模式下玩家不能拾取掉落物、放置不消耗物品（原版行为），因此放置/建造测试材料只能取自容器或既有掉落。③ `job_status` 按连接会话隔离，CLI 每次新建连接看不到旧 job（工具语义，非缺陷）。

## 2. 实际操作与变更（命令原文 + 退出码；截断处已注明）

**Phase A 只读核验**（全部退出码 0）：
- `git rev-parse / status / ls-remote` 核对分支与基线；确认游戏未运行后才写入。
- Node/npm 现场复核：Node v22.23.2（≥22.16 ✓）、npm 10.9.8，位于既有 sandbox Node 目录，未安装/升级任何运行时。
- npm 元数据核对：`mcpfabric-mcp-server` 最新版 1.0.3（engines node≥22.16）。
- Skills 查重：无同名 minecraft 技能；quiet-execution-routing 在位未改动。
- TEST/TARGET/SRC 的 mods/config/saves 均为独立普通目录，无共享写路径。

**Phase B 部署**：
- 从 Modrinth 官方 CDN 下载 `mcpfabric-neoforge-1.0.1+1.21.1.jar`（版本 ID 3T2JAtcs）。
- SHA-256 `55ad048d33a7f339243e21acca487476cd251f24776bbd3515d16ab1423dec4f`；SHA-1 `58f88b7539eef4cea00330129943c055eeffa838` = Modrinth 公布值（退出码 0）。
- JAR 仅入 TEST mods（现 79 个 JAR）。首次启动生成 `config/mcpfabric.config.json`，先备份 `.bak-20261130` 再改写 2 个布尔：`enableWorldWrite: true→false`、`enableCommands: true→false`；其余键（含 token，值不外传）保持原样。日志实测（debug.log 摘录）：
  - `[mcpfabric] HTTP bridge listening on http://127.0.0.1:25599`
  - `[mcpfabric] ready (neoforge)`
- 端口监听实测 `127.0.0.1:25599`（loopback，未暴露 LAN）。

**Phase C STDIO 接入（降级 CLI 通道）**：
- 自建通用 MCP STDIO 客户端 `mcp_cli.mjs`（list/schema/call 三模式，输出自动打码长 ID/敏感值；无 token、无本地路径硬编码）。
- 已记录并绕过的两个 Node 坑：Node 22 spawn `*.cmd` 报 `EINVAL` → `shell:true`；`npx.cmd` 经 cmd 调用时 `%~dp0` 解析错误 → 直接以 node 调 `<sandbox-node>\node_modules\npm\bin\npx-cli.js -y mcpfabric-mcp-server@1.0.3`。
- `tools/list` 实测 **75 个工具**（play 工具组，MCPFABRIC_TOOLSETS=play）。

**Phase D 游戏内实测**（TEST · sp:UX测试世界（临时测试世界）· 创造模式；全部为 MCP 工具调用，样例摘录见 EVIDENCE-INDEX EV-05…EV-14）：
- 只读：get_status / list_worlds / join_world / get_self / get_inventory / describe_scene / surroundings / agent_brief / observe / map_view / poll_events / screenshot。
- 控制：set_movement / stop_movement / jump / look_at / travel_to / navigate_to / stop_navigation。
- 交互：break_block（survival 与 instant 两种 mode）、place_block、build_plan / build_structure / build_verify / job_status。
- 容器：open_container / container_transfer（take 与 put）/ close_screen。
- 安全探针：send_chat 命令、build_structure method=set（详见 EV-06）。

**本地文件/配置改动清单（全量）**：
1. TEST mods 新增 1 个 JAR（上述哈希）。
2. TEST config 新增 `mcpfabric.config.json`（+ `.bak-20261130` 备份），仅 2 个布尔被改。
3. 任务目录新增 `mcp-cli/mcp_cli.mjs`、`MCP-DOUBAO-REPORT.md`、`EVIDENCE-INDEX.md`，覆盖更新 `STATE.md`。
4. 用户级 Skills 新增 `minecraft-agent`（任务目录 SKILL.md 原样部署 + 一行 quiet-execution-routing 互引），无同名冲突，未动任何既有技能。
5. 临时测试世界内可回滚的方块变动（已全部回滚，见 §6）。

**未使用 Computer Use**：本轮所有游戏操纵均经 STDIO MCP 完成；唯一桌面级操作是用 Win32 `SetForegroundWindow` 恢复游戏窗口焦点（非鼠标键盘模拟，用于解除失焦自动暂停）。历史任务中曾有一次 Computer Use 会话被用户取消，此后未再尝试。

## 3. 验收矩阵

| 验收项 ID | 实际执行方法 | 状态 | 证据位置/摘录 |
|---|---|---|---|
| MCP-1 版本/依赖 | JAR 哈希比对 Modrinth；node -v/npm -v 现场复核 | PASS | EV-01；SHA-1 与 Modrinth 公布值一致；Node v22.23.2≥22.16 |
| MCP-2 Mod 启动 | 启动 TEST 读 debug.log + 端口实测 | PASS | EV-02：`HTTP bridge listening on http://127.0.0.1:25599`、`ready (neoforge)`，无崩溃 |
| MCP-3 安全配置 | 读 config 键 + 两个实弹探针 | PASS | EV-03/EV-06：`Commands are disabled…(enableCommands=false)`；`World writes are disabled…(enableWorldWrite=false)`；鉴权/审计开，ui/devtools 关 |
| MCP-4 Doubao MCP | 连接器项未创建；STDIO 通道经 mcp_cli 验证 | **BLOCKED** | EV-04（CLI 通道 tools/list=75 + get_status 成功）；连接器待接入，参数卡见 §7 |
| MCP-5 结构化观察 | get_self/get_inventory/describe_scene 与 surroundings/screenshot 交叉比对 | PASS | EV-05/EV-11：热栏物品、坐标、射线命中与实体清单互相印证 |
| MCP-6 玩家控制 | 移动电池 + travel_to + stop + 破坏 + 放置 | PASS | EV-07/EV-08/EV-09/EV-10：位移 28.3→36.4；70m/27s 抵达；`place_block → SUCCESS, serverBlock: minecraft:spruce_sapling[stage=0]` |
| MCP-7 Agent runtime | agent_brief/navigate_to/travel_to/jobs/build_plan/build_verify | PASS | EV-12：job 日志真实（含卡段报告）、build_plan 逐格材料分析、build_verify 世界比对 |
| MCP-8 建筑 | build_structure(method=place) 成功 + verify | PASS | EV-13：`placed 1/1 · cleared 0/0 … the build matches the plan`；.schem import 因范围内无可用文件未测（标 N/A，见 §5） |
| MCP-9 女仆共存 | surroundings/observe 只读感知；未发任何女仆指令 | PASS | EV-11：maid 实体多点可见且随行 70m；未调用任何女仆 AI 动作，不宣称 MCP 赋予女仆建造能力 |
| MCP-10 背包保护 | 仅 get_inventory/get_screen 只读；装备/背包零改动 | PASS | EV-05：仅读取热栏/主栏/护甲；未移动/丢弃/卸下任何物品 |
| MCP-11 Doubao Skill | 查重后部署 minecraft-agent，互引 quiet-execution-routing | PASS | §2 改动清单 4；技能目录无同名冲突 |
| SAFE-1 隔离 | 全程路径白名单；TARGET/SRC/saves\1 零写入 | PASS | §2 变更清单仅含 TEST/任务目录/授权技能目录 |
| SAFE-2 凭据 | token 仅在本机 config 与 discovery；报告/仓库零敏感值 | PASS | 全文无 token/配置原文/玩家名/聊天内容；mcp_cli 输出自带打码 |
| EVD-1 证据 | 命令+退出码+摘录+哈希+回滚步骤 | PASS | EVIDENCE-INDEX EV-01…EV-14 + §6 |

## 4. 调查发现

1. **失焦自动暂停是移动类测试的头号假阴性源**：`set_movement` 返回 "input updated" 但位移恒为零，`navigate_to` 报 `stuck:true ticksWithoutProgress:763`。`get_screen` 显示 `screen:"pause", paused:true`，单次 `close_screen` 后即刻复发。根因：单人游戏窗口失焦自动暂停（推断，与现象完全吻合）。处置：Win32 恢复窗口焦点 + `close_screen` → `screen:"none", paused:false`，随后 1.5s 移动电池位移 12 格，全部控制恢复。建议写入 Skill：MCP 控制前先确认 `paused:false`。
2. **创造模式物品语义**：玩家不拾取掉落物（collect job 明确报告 `inventory +nothing; the drop … is still on the ground`，站上落点 8s 无拾取）；放置/使用物品不消耗堆叠（1 个树苗连续放置 2 次并用于 build）。测试材料只能取自容器（实测可行）或已掉落物。
3. **诚实失败路径全部实测**：缺料 `missing from inventory: dirt×1` → build job `[failed] missing materials` 且明确提示"creative 下 method set 可直写但本配置禁用"；`method=set` 被配置闸门拒绝；`send_chat` 命令被拒绝；远距放置 `OUT_OF_REACH`（5 格门禁）；非方块物品放置被拒。无一例静默绕过。
4. **job 语义**：travel/collect/build 三类 job 均产出真实日志（含 `segment ended: stuck`、`hit touhou_little_maid:fairy` 等意外事件的如实记录）；`job_status` 按 MCP 连接会话隔离，跨 CLI 进程查询显示 `no jobs yet`。
5. **已排除**：MCP Fabric JAR 版本不匹配（哈希核对排除）；Node 版本不足（v22.23.2 排除）；bridge 非 loopback（端口实测排除）；mods 目录共享（逐目录核对排除）。

## 5. 偏离、风险与限制

- **MCP-4 未完成**：Doubao Desktop 连接器项需 GUI 操作，本轮不抢占桌面（用户历史 Esc 取消 CU）；已交付降级 CLI 通道与参数卡。
- **`.schem` import/build 未测**：任务允许范围内无可用 Sponge .schem 文件（UX-SCHEM 审计结论：现有原理图资产为 vanilla .nbt + mcfunction 蓝图，无 .schem/.litematic/.axiom）。不伪造兼容性，标 N/A。
- **use_entity 未测**：该工具需要实体 UUID 参数，play 组的观察工具只输出实体类型/坐标，无 UUID 暴露面；未做女仆交互（任务本就要求不发女仆指令）。
- **方法集未全量遍历**：75 个工具实测 30+，craft/plan_craft、export/import_schematic、drop_slot、map_view 深层功能、战斗自动化未逐项验证，标 UNKNOWN。
- **测试世界痕迹**（已回滚主体，残留如实列出）：破坏云杉原木 4 段、树叶 3 片（无法回种）；村民箱子内容物已逐项原样归还；玩家位置改变（属预期）。
- travel 途中 job 自动击打 2 只敌对妖精（TLM 实体），属移动过程的自然战斗，未攻击女仆。

## 6. 回滚与产物

**回滚方式（均可执行）**：
- 移除 Mod：关闭游戏后删除 TEST `mods/mcpfabric-neoforge-1.0.1+1.21.1.jar`。
- 还原配置：关闭游戏后以 `.bak-20261130` 覆盖 `mcpfabric.config.json`。
- 移除技能：删除用户技能目录 `minecraft-agent/`。
- 仓库回退：`git revert <checkpoint-sha>` 或删除任务目录三个产物文件。
- 世界内测试方块：已即时回滚（`break_block instant` + `serverBlock: minecraft:air` 读回，EV-10）。

**产物**（本仓库内）：
- `.ai/tasks/MC-MAID-MCP-20261130-01/MCP-DOUBAO-REPORT.md`（本文件）
- `.ai/tasks/MC-MAID-MCP-20261130-01/EVIDENCE-INDEX.md`
- `.ai/tasks/MC-MAID-MCP-20261130-01/STATE.md`（覆盖式更新）
- `.ai/tasks/MC-MAID-MCP-20261130-01/mcp-cli/mcp_cli.mjs`（通用 STDIO 测试客户端，无敏感值）

**未入库（按 §12 禁止项）**：token/配置原文/discovery 文件/游戏截图/原始日志/玩家名/聊天内容——均只留在本机。

## 7. 待上游决策

1. **MCP-4 连接器接入方式**（唯一阻塞）：请决策——(a) 用户按参数卡手动点一次（约 1 分钟）；或 (b) 授权一轮桌面 Computer Use 完成。参数卡：
   - 入口：豆包 Desktop → 技能·连接器·伙伴 → 连接器 → 新建自定义连接器 → STDIO
   - 名称：`minecraft`（只新增此项，不动其他连接器）
   - 命令：`<sandbox-node>\node\node_modules\npm\bin\npx-cli.js`，参数：`-y mcpfabric-mcp-server@1.0.3`
   - 环境变量：`MCPFABRIC_TOOLSETS=play`
   - 验收：连接器列出 75 工具并实际调用 `get_status` 成功才算通过
   - 停用/删除方法：同入口选中 `minecraft` 项 → 停用（保留配置）或删除（移除配置）；两种操作均不影响其他连接器
2. MCP-4 落地后是否补测：schem import（需上游提供小型 .schem 测试文件副本）、craft 链、use_entity UUID 暴露面。
3. 失焦自动暂停问题是否写入 minecraft-agent Skill 的"开测前检查"（建议：是）。

---
规则确认：本文件不含自身提交 SHA；所有 PASS 均可回溯到 EVIDENCE-INDEX 的命令与摘录；未验证项已标 BLOCKED/UNKNOWN/N/A。
