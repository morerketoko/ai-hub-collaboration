# STATE

- 项目 ID / 名称：`MC-MAID-VOICE-20261130-01` — 女仆语音链路复用（TTS 中文 + 自定义音色 + STT）
- 最后更新（ISO 8601，含时区）：2026-11-30T03:34:00+08:00
- 任务 ID / 轮次：`MC-MAID-VOICE-20261130-01` / R1 已交付、R2 待执行
- 授权等级 / SYNC 模式：SANDBOX_WRITE / CHECKPOINT（仅本任务目录脱敏文本）
- 当前阶段：
  - R1：TTS 代理、9 音色配置、翻译代理级测试已完成；
  - R1：Player2 未运行，4315 转发器未创建，STT disabled；
  - R1：datapack 模板已生成但未加载；游戏内发声 UNKNOWN；
  - 上游审查：PARTIAL；TTS 代理级部分接受，整条语音链路未验收。
- 最近有效操作：上游读取 R1 报告、回执、证据索引与 Diff；核对历史 DSH 对话包中的 Player2 动态端口方案；新增 `UPSTREAM-REVIEW.md` 与 `FOLLOWUP-R2-PLAYER2-STARTUP.md`。
- 最新验收状态：R1 PARTIAL（V-1/2/3/4/5/8/10 PASS；V-6/7 PARTIAL；V-9 UNKNOWN）。
- 当前阻塞：Player2 进程未运行；当前任务缺少 Player2 启动 + 动态端口 4315 转发守护的一键入口。
- 下一步（只写一项）：DSH 执行 `FOLLOWUP-R2-PLAYER2-STARTUP.md`，创建并验证 TTS + Player2 + 4315 统一启动入口；仅在服务健康后恢复 STT provider。
- 恢复任务所需材料：`TASK.md`、`VOICE-STACK-REFERENCE.md`、`VOICE-REUSE-REPORT.md`、`EVIDENCE-INDEX.md`、`UPSTREAM-REVIEW.md`、`FOLLOWUP-R2-PLAYER2-STARTUP.md`；本机目标实例 `_voice/` 与其配置备份。
- 已验证基线：
  - R1 固定基线 `eb7c5d3064c38450030d6cec781047ede354783f`；R1 交付 HEAD `8dba54ffa912f51d0c7d6fc9c9ef4393d0cd8879`。
  - 环境（依据 DSH 报告）：MC 1.21.1 / NeoForge 21.1.267 / FML 4.0.45 / TLM 1.5.3。
  - TTS（依据 DSH 报告）：两种自定义音色 + 一例翻译均 HTTP 200，Ogg Vorbis 32 kHz mono。
  - Player2 历史架构（依据用户上传 DSH 对话包）：Player2 动态端口写入 `%APPDATA%\game.player2.client\api.port`；TLM 固定请求 4315；转发器每次连接重读端口。
  - 隔离（依据 DSH 报告）：旧实例、目标存档、旧共享脚本 mtime 未变化；上游未直接访问本机复核。

## 更正记录

- 2026-11-30：R1 最初报告将“Player2 未运行”处理为 STT disabled，未创建 4315 转发器；用户反馈 Player2 侧自动化未随 TTS 一起启动。此项转为 R2 明确交付要求，不再视为完成。
- 2026-11-30：R1 报告说明翻译凭据来自本机自有工具脚本而非目标 `llm.json`。凭据未入仓；后续不得扩散或打印其值，保持该来源边界透明记录。
