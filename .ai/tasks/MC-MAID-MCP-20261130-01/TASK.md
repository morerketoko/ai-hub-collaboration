# TASK — MC-MAID-MCP-20261130-01

- 任务 ID：MC-MAID-MCP-20261130-01
- 执行端：豆包（Windows 本机）
- 上游：ChatGPT
- 模式：B 协作开发（先只读核验，再在 TEST 部署和真实客户端联调）
- 授权：SANDBOX_WRITE（仅 UX TEST 实例、Doubao 本地自定义连接器新增项、无冲突用户级 Skill）
- 同步：CHECKPOINT
- 仓库：morerketoko/ai-hub-collaboration
- 分支：task/MC-MAID-MCP-20261130-01
- 固定基线：0c803610e3194ab359fa7877750206950064fba0
- 允许同步：仅本任务目录的通用 Skill、脱敏报告、版本与测试证据；禁止同步 token、配置原文、bridge discovery、agent.db、游戏存档、玩家名、私有路径、截图和聊天内容。

## 1. 目标

让 Doubao Desktop 通过本机 MCP 工具直接观察和操纵 Minecraft Java 客户端，减少/避免慢速 Computer Use；同时保持现有 quiet-execution-routing 低干扰策略。

首选组件：
- 客户端 Mod：MCP Fabric / mcpfabric，MC 1.21.1 NeoForge 当前检索版本 1.0.1+1.21.1-neoforge。
- MCP Server：npm mcpfabric-mcp-server@1.0.3。
- Doubao 入口：本机自定义 STDIO 连接器（只有在当前安装版本实际可用时）。
- 技能：本目录 SKILL.md；先查现有 Skills Registry，只有无同名冲突且确有必要时才部署。

## 2. 固定事实 / 依据

- 目标 MC：1.21.1 / NeoForge 21.1.267。
- MCP Fabric 官方说明支持 MC 1.21.1 NeoForge，最低 NeoForge 21.1.251；目标版本满足要求。
- MCP Fabric 是客户端 Mod + Node MCP Server 两段式：Mod 在游戏内提供 loopback HTTP bridge，Node Server 以 STDIO 向 MCP client 暴露工具。
- Node 最低版本 22.16；AH-DB-ROUTE-01 回执记录本机 Node v22.23.2，但必须本轮现场复核。
- MCP Fabric 提供玩家移动、采矿、放置、战斗、背包、观察、寻路、agent jobs、脚本、schematic build tools。
- 目前未找到可确认的旧 DSH 专用 Minecraft 控制插件/脚本证据；本任务不声称复刻旧链路，改用更直接的 MCP Fabric 方案。
- Doubao 云端应用插件 MCP 与 Doubao Desktop 本地自定义 STDIO 连接器不是同一条产品路径。云端插件官方只支持 Remote MCP，不能连 localhost；本任务禁止公开穿透。
- 详见 UPSTREAM-RESEARCH.md 和 SKILL.md。

## 3. Phase A — 只读核验

1. 核对 TEST 实例真实路径、NeoForge 版本、当前进程是否运行、当前 --gameDir。
2. 若游戏运行，只读；不得关闭进程、改 JAR、改 config、复制世界。
3. 检查 TEST 是否已有 mcpfabric JAR / 相关配置；不要重复安装。
4. 检查当前 Doubao Desktop 版本与是否有「自定义连接器 / STDIO」入口；确认是否在本机任务模式可调用本地 MCP。记录入口和支持状态，不修改既有连接器。
5. 检查 Node/npm/npx 的实际版本与路径；确认 Node >=22.16，优先复用现有 v22.23.2，不安装/升级 Node。
6. 检查 Doubao Skills Registry / F:/AI-Hub 现有 Skills，确认 quiet-execution-routing 和是否已有 Minecraft skill；同名冲突时停止覆盖。
7. 核对用户级 MCP 连接器配置现状，但不读取/输出其他连接器凭据，不重写整份配置。
8. TEST 与 TARGET/SRC 是否共享 mods/config/saves 必须确认；共享可写目录则停止，不修改 junction。

## 4. Phase B — TEST 客户端部署

仅在确认 TEST 游戏正常退出、gameDir 独立后执行：
1. 下载并校验官方 Modrinth 的精确 1.21.1 NeoForge 文件（优先当前 1.0.1+1.21.1-neoforge）；记录 SHA-256。不得从不明第三方站点下载。
2. 只将 JAR 放入 TEST 的 mods，不碰 TARGET、SRC、正式世界和备份。
3. 启动 TEST 一次后，确认 config/mcpfabric.config.json 生成且日志显示 bridge ready；不读取或回传 token。
4. 采用 127.0.0.1 + requireAuth=true + auditLog=true。保留自动生成 token 和本地 discovery file，不上传/复制到 GitHub/聊天。
5. 修改权限时只备份并编辑必要布尔字段，保留其他配置与用户值：
   - enablePlayerControl=true
   - enableVision=true
   - enableWorldWrite=false
   - enableCommands=false
   - enableUiControl=false
   - enableMenuUiControl=false
   - enableDevTools=false
   - enableSupervisedControl=false
   - auditLog=true
   - host=127.0.0.1
   不得关闭鉴权，不得开放 LAN。
6. MCPFABRIC_TOOLSETS=play，不开放 admin/operator/ui/devtools/world 直接写入工具组。若 play profile 缺少某项实际必需工具，先回报缺口，不直接改为 all。
7. 检查日志、Mixin、Mod 列表与游戏运行稳定性；若崩溃，回滚 TEST 单项 JAR 和配置，不扩散到 TARGET。

## 5. Phase C — Doubao 本地 STDIO 接入

仅当 Phase A 证实当前 Doubao Desktop 有本地自定义 STDIO 连接器时：
1. 使用实际 Node 环境的 npx.cmd 绝对路径，连接命令固定到版本：-y mcpfabric-mcp-server@1.0.3。
2. 配置环境变量 MCPFABRIC_TOOLSETS=play；若多实例并存，使用 instanceName / MCPFABRIC_INSTANCE 精确选择 TEST，不得默认控制最后启动的游戏。
3. MCP transport 使用 STDIO；不配置公网 URL，不启用 HTTP tunnel，不使用 Doubao Open Platform 云插件路径。
4. 只新增名为 minecraft 的连接器项，不覆盖或清理其他连接器；记录如何停用/删除本项。
5. 验证 Doubao 能列出工具并实际调用 get_status、get_self、get_inventory、describe_scene。只看到连接器状态 OK 不算通过。
6. 若 Doubao Desktop 不支持本地 STDIO：停止，不使用公网穿透。评估基于现有本地电脑/CLI 的最小 wrapper 作为降级方案，先报告能力边界；不得读取或修改客户端私有数据库/会话。

## 6. Phase D — 安全功能验收（只在 TEST / 临时世界）

1. 先只读检查游戏状态、坐标、维度、健康、背包、附近方块/实体。
2. 在临时测试世界验证：短距离移动 → stop_movement；朝向/跳跃；读取背包；在临时世界放置一个测试方块；再由玩家正常破坏/拾取或用可回滚方式恢复。
3. 测试 A* 到一个安全位置；记录成功/失败原因，不在用户主存档开隧道或破坏建筑。
4. 验证 agent runtime：agent_brief、surroundings、build_plan、build_verify；在临时创造世界做小型 build_structure(method=place)。不启用 method=set。
5. 如果有可用的小型 Sponge .schem 副本，测试 import_schematic 和 build_structure(method=place)；不得上传原始原理图。
6. 与 Touhou Little Maid 共存检查：确认 list_mods 有女仆 Mod，query_entities 能看到附近女仆实体；不擅自下达女仆 AI 指令，不声称 MCP Fabric 已赋予女仆建造能力。
7. 与 Traveler's Backpack 10.1.41 共存检查：读取玩家背包/装备，不移动、丢弃、合成、卸下或更改背包及其内容。
8. 验证 STOP / stop_navigation / job_cancel 可以停止当前操作；检查 audit log 只留在本机。
9. 不用截图循环替代结构化状态读取；视觉截图只用于确实需要的验收，不使用 Computer Use 模拟鼠标键盘。

## 7. 权限与禁止事项

允许：
- 在独立 TEST 的 mods 添加 MCP Fabric JAR；
- 修改 TEST 内新生成的 MCP Fabric 配置必要布尔字段；
- 在 Doubao Desktop 中新增一个本地 STDIO 连接器；
- 在现有 F:/AI-Hub/Doubao Skills 体系中部署本目录 Skill（先检查同名与预览）；
- 在临时测试世界执行可回滚移动/方块操作。

禁止：
- 修改 TARGET、SRC、正式主存档、自动化基地、备份、REF 或 restore-test；
- 在游戏运行时修改 JAR/config 或复制世界；
- 暴露 bridge 到 LAN/公网、关闭鉴权、端口转发、tunnel、反向代理；
- 上传 token、readToken、bridge.json、mcpfabric.config.json 原文、agent.db、audit log、玩家聊天/用户名、世界或原理图；
- 使用 enableCommands、enableWorldWrite、enableUiControl、enableDevTools 打开额外权限以绕过缺口；
- 安装/升级 Node、NeoForge、Java、其他 Mod 或付费软件；
- 修改 DSH 本体/配置、Codex 配置、其他 MCP 连接器、系统权限、安全策略；
- 创建定时任务、自启动、后台守护服务；
- 删除、覆盖或移动任何现有用户资产；
- 合并 main、强推、修改仓库可见性。

## 8. 停止条件

- TEST gameDir 无法确认、实例共享写目录、游戏仍在运行：停止写操作。
- Mod 启动崩溃、Mixin 冲突或严重 TPS/FPS 回归：回滚 TEST 单项 Mod。
- Doubao 本地 STDIO 入口不可用：停止公网方案，提交本地 CLI 降级设计。
- bridge 不是 loopback 或鉴权未启用：停止连接器接入并恢复安全配置。
- 实际工具权限超出本任务最小集合：停止，不切换 all。
- 出现不确定的世界写入结果：先读回，不自动重试。
- 任何操作需要改动 TEST 以外路径：停止。

## 9. 验收标准

| ID | 验收项 | PASS 标准 |
|---|---|---|
| MCP-1 | 版本/依赖 | TEST 的 1.21.1 NeoForge 21.1.267 与 MCP Fabric JAR 版本匹配；Node >=22.16 |
| MCP-2 | Mod 启动 | 游戏无崩溃，日志 bridge ready，绑定 127.0.0.1 |
| MCP-3 | 安全配置 | 鉴权与审计启用；world write/commands/ui/devtools 关闭 |
| MCP-4 | Doubao MCP | Doubao 本地 STDIO 连接器列出工具，实际 get_status 成功 |
| MCP-5 | 结构化观察 | get_self/get_inventory/describe_scene 与游戏内真实状态一致 |
| MCP-6 | 玩家控制 | 临时世界移动/停止/互动/放置实际成功，且有读回证据 |
| MCP-7 | Agent runtime | agent_brief、navigation/job 状态与 build_plan/verify 实际可用 |
| MCP-8 | 建筑 | 临时世界 build_structure(method=place) 成功；schem import 视文件可用性验证 |
| MCP-9 | 女仆共存 | 女仆 Mod 加载，附近 maid entity 可被只读感知；不宣称 maid AI 自动建造 |
| MCP-10 | 背包保护 | Traveler's Backpack 与内容保持不变；只读读取可用 |
| MCP-11 | Doubao Skill | 无冲突地部署 Minecraft 专用 Skill，且复用 quiet-execution-routing |
| SAFE-1 | 隔离 | TARGET/SRC/主存档/备份零写入 |
| SAFE-2 | 凭据 | token 与配置只在本机，远端 diff/报告无敏感值 |
| EVD-1 | 证据 | 命令/退出码、JAR 哈希、工具清单、状态回读、日志摘录和回滚步骤齐备 |

未执行项标 UNKNOWN；只证明 MCP 连接器启动或 Mod 在位，不得标记真实操纵 PASS。

## 10. 交付

新增 MCP-DOUBAO-REPORT.md，更新 STATE.md 与 EVIDENCE-INDEX.md。
报告必须区分：
- MCP Mod 加载通过；
- Node MCP Server 连接通过；
- Doubao 工具发现通过；
- 真实工具调用通过；
- 玩家控制通过；
- Agent job/build 通过；
- 女仆/背包共存通过。

并明确说明是否使用了 Computer Use、是否有任何本地文件/配置改动、回滚方式、未验证项。


## 11. 任务依赖与 TEST 独占

本任务与 MC-MAID-UX-SCHEM-20261130-01 使用同一 UX TEST 实例。为避免两个执行流同时改写 mods/options/config 或同一个测试世界：
- 依赖任务：MC-MAID-UX-SCHEM-20261130-01。
- 可并行：本任务 Phase A 的只读核验与外部版本核对。
- 不可并行：任何 TEST JAR/config 写入、启动验证、世界内操作。
- MCP Fabric 的 Phase B/C/D 必须等 UX-SCHEM 的 Phase B/C/E 完成、TEST 处于可安全关闭状态后再执行；如用户希望先装 MCP，须先在状态文件记录暂停 UX-SCHEM 的写入阶段，并由同一执行端串行处理，不可双任务并发写 TEST。
