# STATE

- 项目 ID / 名称：`MC-MAID-VOICE-20261130-01` — 女仆语音链路复用（TTS 中文 + 自定义音色 + STT）
- 最后更新（ISO 8601，含时区）：2026-11-30T04:00:00+08:00
- 任务 ID / 轮次：`MC-MAID-VOICE-20261130-01` / R2 已交付，等待上游验收
- 授权等级 / SYNC 模式：SANDBOX_WRITE / CHECKPOINT（仅本任务目录脱敏文本）
- 当前阶段：
  - R1：TTS 代理、9 音色配置、翻译代理级测试完成；上游 PARTIAL 接受 TTS，Player2/STT 要求 R2 修复。
  - R2：Player2 本体 + 4315 STT 入口 + 守护并入统一入口 `启动-女仆语音环境.bat`，五步编排与健康检查实测退出码 0；`stt.json.player2` 在健康检查通过后已恢复 enabled。
  - R2 现场反转：本机 Player2 自身绑定 4315（`api.port=4315`），本机当前无需转发器；转发器与守护改在旁路 4316 完成功能与重启实测。
  - 仍 UNKNOWN：游戏内女仆发声（V-9）与游戏内按 X 语音识别（P2-8），需用户手动验证。
- 最近有效操作：R2 实测三次入口运行、一次经 BAT 运行；清理 1 个未持有端口的重复 TTS 代理；转发器/守护旁路测试；`stt.json` 备份后启用 Player2 provider；上游完成 R2 独立审查（PARTIAL）。
- 最新验收状态：R2 PARTIAL（P2-1/2/3/4/5/6/7/9 PASS，P2-8 UNKNOWN）；R1 既有 V-9 仍 UNKNOWN。
- 当前阻塞：无技术阻塞；游戏内验证需用户操作（执行端不得启动目标实例）。上游 R2 审查 PARTIAL：自动化组件接受，P2-8/V-9 UNKNOWN；另记录 Player2 监听 0.0.0.0:4315 的局域网暴露风险。
- 下一步（只写一项）：等用户双击统一入口后进游戏按 X 测试识别，并与女仆对话确认中文 TTS，回报实际结果。
- 恢复任务所需材料：`TASK.md`、`FOLLOWUP-R2-PLAYER2-STARTUP.md`、`UPSTREAM-REVIEW.md`、`VOICE-REUSE-REPORT.md`（含 R2 段）、`EVIDENCE-INDEX.md`；本机 `<TARGET>/_voice/`（`voice_env.ps1`、三个 BAT、`p2_forward.py`、`backup/`）。
- 已验证基线：
  - R1 固定基线 `eb7c5d3064c38450030d6cec781047ede354783f`；R1 交付 `8dba54ffa912f51d0c7d6fc9c9ef4393d0cd8879`；R2 基线 `178b9c65487801bf1329105733a1511e4e020967`。
  - 环境：MC 1.21.1 / NeoForge 21.1.267 / FML 4.0.45 / TLM 1.5.3。
  - TTS：两种自定义音色 + 一例翻译均 HTTP 200，Ogg Vorbis 32 kHz mono（R1 实测）。
  - STT 入口：Player2 进程持有 `4315`，`GET /` 返回 404；`stt.json.player2` enabled + url 4315（R2 实测）。
  - 转发器：旁路 4316 → `api.port` → Player2 返回 404；`target_port()` 逐次重读（40001→40002）；强杀后 4.4 s 自动重启；单实例守卫 1→1（R2 实测）。
  - 隔离：目标存档 2026-11-30 01:12:48、旧实例 sites 2026-11-27 15:56:54 未变；无新建计划任务/服务。

## 更正记录

- 2026-11-30：R1 最初报告将“Player2 未运行”处理为 STT disabled，未创建 4315 转发器；用户反馈 Player2 侧自动化未随 TTS 一起启动。R2 已补齐统一入口与 STT 配置。
- 2026-11-30：R1 报告说明翻译凭据来自本机自有工具脚本而非目标 `llm.json`。凭据未入仓；后续不得扩散或打印其值，保持该来源边界透明记录。
- 2026-11-30：**旧假设作废**——“Player2 的 API 端口必为随机端口、必须靠转发器映射到 4315”。本机实测该版本 Player2 自绑 `0.0.0.0:4315` 并写 `api.port=4315`。转发器保留为 `api.port` 变回随机端口时的兜底路径，已在旁路 4316 实测。
- 2026-11-30：R2 期间发现 BAT 若含中文且 `chcp 65001`，cmd 会在中文 `rem` 之后停止执行后续 `:loop` 行；BAT 现已改为纯 ASCII，中文输出统一交 `voice_env.ps1`（UTF-8 with BOM）。
