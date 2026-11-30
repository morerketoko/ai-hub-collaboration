# STATE — MC-MAID-MCP-20261130-01

- 项目：女仆+饰品 NeoForge / Doubao Minecraft MCP 控制
- 任务 ID：MC-MAID-MCP-20261130-01
- 最后更新：2026-11-30（Asia/Shanghai）
- 执行端：豆包（Windows 本机）
- 授权：SANDBOX_WRITE（仅 UX TEST、Doubao 本地 STDIO 新连接器和无冲突用户级 Skill）
- SYNC：CHECKPOINT（仅本任务目录脱敏文本）
- 固定基线：0c803610e3194ab359fa7877750206950064fba0
- 当前状态：任务已发布；尚无本轮本机安装、连接或游戏控制测试。
- 首选技术：MCP Fabric 1.0.1+1.21.1 NeoForge + npm mcpfabric-mcp-server 1.0.3 + Doubao Desktop 本地 STDIO。
- 已知环境线索：AH-DB-ROUTE-01 回执记录 Node.js v22.23.2、PowerShell 7.6.4、quiet-execution-routing 用户级 Skill；本轮必须复核实际版本和 Doubao 连接器入口。
- 最小权限：loopback 127.0.0.1 + bearer auth + audit log；允许玩家控制与视觉读取；默认关闭 world write、commands、UI、menu UI、devtools。
- 目标使用：Doubao 以本地玩家执行观察、移动、采集、合成、建造和寻路；首轮仅 TEST 与临时世界。
- 建筑格式：MCP Fabric importer 支持 Sponge .schem（最大 64×64×64），不直接读取 .litematic/.axiom；Forgematica 继续负责 Litematica 生态投影。
- 女仆边界：先验证实体可见与共存；MCP Fabric 不自动赋予 Touhou Little Maid 建造 AI。
- 当前阻塞：TEST 是否正在运行未知；Doubao Desktop 当前版本是否提供本地 STDIO 连接器待现场确认。
- 下一步：先执行 TASK.md Phase A 只读核验；确认游戏退出和 TEST 独立后再部署。
- 重要禁止：不改 TARGET/SRC/正式存档/备份；不开放公网；不上传 token/config/bridge/agent.db/audit log。

- 任务依赖：MC-MAID-UX-SCHEM-20261130-01；与其共用 TEST，MCP 安装/世界内测试不得并发，先完成 UX UI/原理图/背包审计再执行 MCP 写入。
