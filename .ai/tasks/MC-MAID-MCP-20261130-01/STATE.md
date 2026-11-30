# STATE — MC-MAID-MCP-20261130-01

- 项目 ID / 名称：女仆+饰品 NeoForge / Doubao Minecraft MCP 控制
- 最后更新（ISO 8601，含时区）：2026-11-30T18:45:00+08:00
- 任务 ID / 轮次：MC-MAID-MCP-20261130-01 / R1
- 授权等级 / SYNC 模式：SANDBOX_WRITE（仅 UX TEST、Doubao 本地 STDIO 新连接器、无冲突用户级 Skill）/ CHECKPOINT
- 当前目标与阶段：Phase A–D 已执行完毕；交付 MCP-DOUBAO-REPORT.md + EVIDENCE-INDEX.md + mcp_cli.mjs 并提交检查点，等待 ChatGPT 上游独立验收。
- 最近有效操作：游戏内实测全链路（移动/寻路/破坏/放置/建造/容器/女仆感知/安全闸门）+ 报告成文；`build_structure(method=place)` 成功读回（EV-13）、`place_block` SUCCESS 服务端读回（EV-10）。
- 最新验收状态：PARTIAL（MCP-1/2/3/5/6/7/8/9/10/11、SAFE-1/2、EVD-1 = PASS；MCP-4 = BLOCKED）
- 当前阻塞：Doubao Desktop「自定义 STDIO 连接器」项 `minecraft` 未创建（需 GUI 一步手动操作或授权一轮 Computer Use）；参数卡与停用/删除方法已写入 MCP-DOUBAO-REPORT.md §7。
- 下一步（只写一项）：由上游/用户决策 MCP-4 接入方式后完成连接器创建并在连接器通道复测 tools/list + get_status。
- 恢复任务所需材料：本目录 TASK.md / MCP-DOUBAO-REPORT.md / EVIDENCE-INDEX.md / mcp-cli/mcp_cli.mjs；桥接调用姿势见 EVIDENCE-INDEX 索引头；游戏启动命令与 TEST 实例路径见任务执行记录（不入库）。
- 已验证基线（版本 / commit / 日期 / 证据位置）：
  - mcpfabric-neoforge-1.0.1+1.21.1（SHA-256 55ad04…dec4f，SHA-1=Modrinth 公布值）/ 2026-11-30 / EV-01
  - mcpfabric-mcp-server@1.0.3 + Node v22.23.2 / 2026-11-30 / EV-01、EV-04
  - bridge 127.0.0.1:25599 ready（loopback + 鉴权 + 审计）/ 2026-11-30 / EV-02、EV-03
  - 游戏内行为实测（放置/建造成功读回、安全闸门拒绝读回）/ 2026-11-30 / EV-06、EV-10、EV-13

## 说明

- 更正记录：Phase A 初判"Doubao 连接器入口存在即可接入"，实际执行确认连接器项创建仍需应用内 GUI 操作，已按 BLOCKED 上报并给出降级 CLI 通道。
- 重要禁止（沿用）：不改 TARGET/SRC/正式存档/备份；不开放公网；不上传 token/config/bridge/agent.db/audit log/截图/玩家名/聊天内容。
- 任务依赖：MC-MAID-UX-SCHEM-20261130-01 已先行完成并提交检查点（head 7cccb70682c0af9325254252ffba99195e96bb20），本任务按串行约束在其之后写入 TEST。
