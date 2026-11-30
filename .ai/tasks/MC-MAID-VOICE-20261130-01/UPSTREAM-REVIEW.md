# UPSTREAM REVIEW — MC-MAID-VOICE-20261130-01 / R1

- 审查时间：2026-11-30 03:32 +08:00
- 审查对象：远端任务分支 `task/MC-MAID-VOICE-20261130-01`
- 固定基线：`93dfa80527a0d3936e45b7c8fb33e33aa89d6ff2`
- R1 HEAD：`8dba54ffa912f51d0c7d6fc9c9ef4393d0cd8879`
- 审查方式：独立读取远端 TASK / VOICE-REUSE-REPORT / RECEIPT / STATE / EVIDENCE-INDEX / Diff；对照用户上传 DSH 对话包中的历史 Player2 / 4315 实施记录。
- 重要边界：ChatGPT 无法直接访问用户 Windows 现场。本审查能独立确认仓库交付内容、报告内部一致性和历史对话包证据；运行态证据仍来自 DSH 报告，未由上游在本机复跑。

## 1. 总体结论

**PARTIAL — 接受 TTS 代理级交付，不接受整条女仆语音链路完成。**

TTS 配置、代理、双音色和英文转中文代理级测试有较完整证据；Player2/STT 没有接入本轮启动流程，且 STT 被禁用。数据包模板未安装/加载，游戏内发声未验证。

用户已明确指出：启动语音服务时，Player2 侧自动化没有跟着启动。本问题属真实交付缺口，转入 R2 补齐。

## 2. 验收矩阵

| ID | 上游状态 | 依据与边界 |
|---|---|---|
| V-1 | PASS（依据 DSH 现场报告） | args.txt / versions / mods 记录指向 MC 1.21.1、NeoForge 21.1.267、TLM 1.5.3 |
| V-2 | PASS（依据 DSH 现场报告） | tts.json 结构与历史配置一致，9 个 speech URI，SiliconFlow enabled，system fallback disabled |
| V-3 | PASS（依据 DSH 现场报告） | 9882 LISTEN 进程命令行指向目标 tlm_proxy.py |
| V-4 | PASS（依据 DSH 现场报告） | 景流、胡桃两种音色均 HTTP 200 / audio/ogg / vorbis 32000 Hz mono |
| V-5 | PASS（依据 DSH 现场报告） | 英文输入触发 translated 标记并返回 Ogg Vorbis；代理日志不含正文 |
| V-6 | PARTIAL | Player2 进程未运行，4315 无监听，转发器未创建，stt.json.player2 disabled；STT 实际链路未验证 |
| V-7 | PARTIAL | datapack 模板已生成，但未在隔离测试世界加载；未安装进真实存档 |
| V-8 | PASS（仓库范围独立核对 + 本机部分依赖 DSH 证据） | 远端只提交脱敏文本，未见 secrets / URI / 脚本 / 音频；本机备份与密钥隔离依据 DSH 报告 |
| V-9 | UNKNOWN | 未启动目标游戏，无游戏内音频播放证据 |
| V-10 | PASS（依据 DSH 现场报告） | DSH 报告旧实例、存档及旧共享脚本 mtime 未变化；上游无法直接复核本机 mtime |

## 3. Player2 缺口的历史证据

用户上传的历史 DSH 对话包显示，旧实例曾采用以下已验证结构：

1. Player2 桌面端通过 `F:\Player2\player2.exe` 启动；启动后把动态开发者 API 端口写入 `%APPDATA%\game.player2.client\api.port`。
2. Player2 的动态端口不是固定 4315。女仆模组的 STT 地址固定为 `http://127.0.0.1:4315/v1/stt`，因此必须有本地转发器。
3. 历史 `p2_forward.py` 监听 `127.0.0.1:4315`，每次连接重新读取 `api.port` 并转发到 Player2 动态端口。
4. 历史另建过 `守护-语音转发.bat`，以循环方式运行转发器，退出后 3 秒重启；但它需要单独双击，并不会自动随 TTS 代理启动。
5. 历史 Player2 启动通过 `cmd /c start "" "F:\Player2\player2.exe"` 实测；之后等待应用启动、读取 api.port，再启动 4315 转发器。
6. 历史对 `POST /v1/stt/start` 的测试曾触发“麦克风无法打开”的返回，因此 R2 的健康检查不得调用 start/stop，也不得自动录音；仅检查 TCP / 非录音 HTTP 可达性。

以上是历史实例的证据。R2 必须重新核对当前机器的 Player2 安装路径、进程、动态端口与服务状态，不能只照抄旧 PID 或旧随机端口。

## 4. 需要记录的实现偏差

R1 报告称目标实例 `llm.json` 没有翻译凭据，但实际从本机自有工具脚本提取凭据，写入目标私密 `secrets.local.json`。这没有进入 GitHub，且报告声明不是从“朋友”实例复制；与用户“复用本机已有凭据”的总体意图相符，但比 TASK 中“目标实例已有凭据”的窄措辞更宽。

处理：保留现状，不在报告、命令输出或 GitHub 中披露任何值；后续不得继续扩展凭据来源或上传。将该来源边界如实记录，不把密钥值作为验收证据。

## 5. 审查决定

- TTS 子系统：**PARTIAL 接受**（代理级技术证据通过；游戏内播放仍 UNKNOWN）。
- Player2/STT：**不验收，要求 R2 修复**。
- datapack / NBT：**PARTIAL，待隔离加载验证及用户游戏内应用**。
- 整体任务：**PARTIAL，不得标记完成或全 PASS**。

R2 具体范围见同目录 `FOLLOWUP-R2-PLAYER2-STARTUP.md`。

---
# UPSTREAM REVIEW — MC-MAID-VOICE-20261130-01 / R2

- 审查时间：2026-11-30 14:52 +08:00
- 固定 R2 HEAD：c2cea90fb1d49388e542f547b7db7b42d867bcc2
- 当前任务分支 HEAD（审查记录更新前）：58da8b53f9d52dda27b71bcc857226aadde1facd
- R2 基线：178b9c65487801bf1329105733a1511e4e020967
- 审查方式：独立读取 R2 报告、回执、STATE、EVIDENCE-INDEX、R1 审查及 base..head Diff；未访问用户 Windows 现场或复跑命令。

## 1. 总体结论

**PARTIAL — 接受 Player2 + TTS 统一启动组件交付；游戏内 STT 与女仆发声仍待用户验证。**

R2 相对固定基线 1 commit，4 个变更文件均在本任务目录。报告、回执、状态与证据索引对 R2 结论一致：统一入口 3 次脚本运行 + 1 次 BAT 运行均 exit 0；Player2 已启动并由自身监听 4315；stt.json.player2 在健康检查后恢复 enabled；非录音 GET 返回 HTTP 404（服务有应答），未触碰麦克风。没有提交本机脚本、配置、Voice URI、密钥或音频。

## 2. R2 验收矩阵

| ID | 上游判断 | 依据与限制 |
|---|---|---|
| P2-1 | PASS（依据 DSH 现场报告） | Player2 路径、进程及自动启动后状态有记录；未由上游本机复跑 |
| P2-2 | PASS（依据 DSH 现场报告） | 旧 api.port 无监听被拒绝，新端口 LISTEN 后继续 |
| P2-3 | PASS（当前现场分支） | Player2 自身绑定 4315；转发器功能在旁路 4316 测试、逐次重读通过。不能称 4315 上的转发器本体已实测，因为该端口由 Player2 占用 |
| P2-4 | PASS（依据 DSH 现场报告） | 旁路 watchdog 4.4 秒重启、单实例 1→1 |
| P2-5 | PASS（依据 DSH 现场报告） | 统一入口四次运行 exit 0，无重复组件 |
| P2-6 | PASS（依据 DSH 现场报告） | STT provider 健康检查后启用，改前备份，headers 保留 |
| P2-7 | PASS（依据 DSH 现场报告） | GET / 返回 404，未调用 start/stop、未录音 |
| P2-8 | UNKNOWN | 游戏内按 X 的真实识别需用户操作 |
| P2-9 | PARTIAL | 目标存档/旧实例未写、无新计划任务或服务有报告证据；但 Player2 自带既有 HKCU Run 自启动仍开启，且 4315 绑定 0.0.0.0，安全边界需用户知情 |

R1 的 TTS 代理级证据按既有 R1 审查沿用：两音色及翻译均有 HTTP 200/Ogg 证据；数据包仍只是模板，未安装/加载；V-9 女仆游戏内发声 UNKNOWN。整体结果 PARTIAL，不宣称游戏内整链路完成。

## 3. 重要现场偏差与风险

1. Player2 当前版本直接监听 0.0.0.0:4315，意味着局域网接口可达。认证强度、来源限制与网络配置本轮未验证；执行端没有改防火墙或应用设置，符合授权边界，但不应把该监听当成“仅本机”。若设备处于不可信局域网，建议在确认本地访问需求前不要让 Player2 服务长时间运行；不擅自改防火墙。
2. Player2 自身既有 autostart 设置与 HKCU Run 项存在，执行端未创建。统一入口本身仍是手动启动；若用户希望彻底关闭登录自启动，应在 Player2 官方设置中自行确认，不由本任务擅改。
3. Player2 占用 4315 时，转发器仅在 4316 旁路实测。未来若 api.port 变化，转发分支有单元与旁路证据，但仍需真实环境切换场景才能完整验证。
4. R1 翻译凭据来源为本机自有工具脚本与本地私密文件，非目标仓库/公开提交；后续保持该边界，不读取、打印或上传凭据。

## 4. 用户最小验证

1. 双击统一入口 启动-女仆语音环境.bat，确认提示 Voice environment ready。
2. 用户自行启动目标实例进入 自动化基地，执行 /tlm ai_chat reload。
3. 按 X 测试 STT；与女仆对话，确认是否真实听到中文语音。只有用户现场反馈后，P2-8 与 V-9 才能转为 PASS/FAIL。
4. 数据包模板尚未安装；若要启用自定义 NBT 音色，需用户明确选择目标世界后再安排独立安装/验证，不把模板存在当成已加载。

本轮上游仅审查远端交付，未在本机复跑；保持目标存档、旧实例和私密凭据边界。
