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
