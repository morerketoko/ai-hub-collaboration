# RECEIPT — MC-MAID-VOICE-20261130-01

- 任务：`MC-MAID-VOICE-20261130-01`（分支 `task/MC-MAID-VOICE-20261130-01`）
- 基线：`eb7c5d3064c38450030d6cec781047ede354783f`（= TASK 固定基线）
- 执行端：DSH（Windows 本机）｜授权 SANDBOX_WRITE｜SYNC CHECKPOINT
- 执行时间：2026-11-30 03:00–03:40 +08:00
- 本轮结论：**PARTIAL**（TTS 全链路代理级通过；STT 显式禁用；游戏内验证未做）

## 已完成

1. 目标环境现场核实：MC 1.21.1 / NeoForge 21.1.267 / FML 4.0.45 / TLM 1.5.3，`--gameDir` 指向目标实例，目标实例当时未运行。
2. 变更前备份 `sites/{tts,stt,llm}.json` 到 `<TARGET>/_voice/backup/`，记录改前 SHA-256。
3. `sites/tts.json` 改写：`siliconflow` 启用并指向 `http://127.0.0.1:9882/v1/audio/speech`；9 个自定义 `speech:` URI 作为 `models` 键；`system`、`player2`(TTS)、`gpt-sovits`、`fish-audio`、`minimax` 全部 false。
4. `sites/stt.json`：`player2` 显式禁用（Player2 进程未运行、动态端口未监听）。
5. `<TARGET>/_voice/` 建成：`tlm_proxy.py`（凭据外置、日志去正文、端口/翻译可开关）、`secrets.local.json`（本地私密）、`启动-女仆语音代理.bat`（`cmd start /min`）、`maidtts-datapack/`（模板，未安装）、`backup/`、`proxy.log`、`_test/`。
6. 代理级实测：景流 22,302 B/2,054 ms、胡桃 37,179 B/713 ms、英文输入翻译后 27,886 B/1,214 ms；三者均 HTTP 200、`audio/ogg`、FFprobe `vorbis,32000,1`。
7. 数据包模板：`pack_format 48` + `data/fix/function/tts.mcfunction`，字段 `TTSSiteName=siliconflow`、`TTSModel=<景流 URI>`、`TTSLanguage=zh_cn`、`ChatLanguage=zh_cn`，仅对 `touhou_little_maid:maid` 生效，**未写入任何存档**。

## 未完成 / 未验证

- 游戏内是否真的出声（V-9 UNKNOWN）：任务禁止执行端启动目标实例与加载世界。
- 数据包实际加载（`/reload` + `/function fix:tts`）未实测（V-7 PARTIAL）。
- STT 链路未验证（V-6 PARTIAL）：Player2 未运行，故未创建 `4315` 转发器。

## 隔离声明

只写 `<TARGET>/config/touhou_little_maid/sites/{tts,stt}.json` 与新建 `<TARGET>/_voice/`。旧"朋友"实例、主 Fabric 实例、目标存档 `自动化基地`、全部备份与旧共享脚本 `TOOLS/sf_tts_proxy.py` 的 mtime 均未变化（详见报告 §6）。

## 未入仓的本机私密资产（只列类型）

本地代理脚本、本地凭据文件、含 Voice URI 的站点 JSON、测试音频、代理日志、配置备份、模板内 URI 值。

## 待上游

1. 翻译凭据口径确认（本机自有工具凭据 + 本地私密文件，是否接受）。
2. 是否授权在 Player2 启动后创建 `4315` 转发器并启用 STT。
3. 用户手动执行游戏内验证后，凭其回报将 V-9 改为 PASS/FAIL。

---

# R2 回执（Player2 + 4315 统一启动）

- 轮次基线：`178b9c65487801bf1329105733a1511e4e020967`
- 执行时间：2026-11-30 03:44–04:00 +08:00
- 本轮结论：**PARTIAL**（组件与启动链路实测通过；游戏内识别 P2-8 待用户按 X）

## 已完成

1. `_voice/p2_forward.py`：4315 → `api.port` 动态端口转发；每次连接重读；不可达回 503；日志无正文。
2. `_voice/守护-Player2语音转发.bat`：约 3 s 重启（实测 4.4 s）、`netstat` 单实例守卫、端口被他人占用即停。
3. `_voice/启动-女仆语音环境.bat` + `voice_env.ps1`：统一入口，五步编排（9882 → Player2 → 动态端口 → 4315 → 非录音 GET 健康检查），幂等、不杀未知进程、不创建自启动/计划任务/服务。
4. `sites/stt.json`：健康检查通过后恢复 `player2.enabled=true`（url 4315，headers 原样，无新增密钥）；改前备份 `backup/stt.json.20261130-035444.r2.bak`，改后 SHA-256 `CDE47686A21DFE31…7C0C`。
5. 清理 R1 遗留的重复 TTS 代理 1 个；给 `启动-女仆语音代理.bat` 增加 9882 单实例守卫。

## 关键现场发现（与上游预期不同）

- 本机 Player2 启动后**自身绑定 `0.0.0.0:4315`** 且 `api.port=4315`，不是历史记录的随机端口；本轮 4315 无需转发器，入口按"Player2 自占 4315"分支复用。
- 转发器与守护仍在旁路 4316 完成实测（转发返回 404、逐次重读、强杀后 4.4 s 重启、单实例 1→1），保留作为 `api.port` 变回随机端口时的兜底。

## 实测摘要

| 项 | 结果 |
|---|---|
| 入口运行（3 次 + 1 次经 BAT） | 均退出码 0，全部复用、无重复进程 |
| 9882 / 4315 归属 | python(52528) / player2(43032)，各 1 个 |
| `GET http://127.0.0.1:4315/` | HTTP 404（已应答），未调用 `/v1/stt/start|stop` |
| 转发器旁路 4316 | HTTP 404 通；重读 40001→40002；重启 4.4 s；单实例 1→1 |

## 未完成 / 限制

- P2-8 游戏内按 X 识别：UNKNOWN（执行端不启动目标游戏）。
- V-9 游戏内女仆发声：UNKNOWN（同上）。
- Player2 自带开机启动（应用自身 `state.json: autostart=true` 与 HKCU Run 项 `--autostart`）为既有设置，**非本任务创建**，未改动。
- `4315` 由 Player2 绑在 `0.0.0.0`，局域网可达；属应用行为，未改（任务禁止动防火墙）。

## 隔离声明

只写 `<TARGET>/_voice/` 与 `sites/stt.json`。目标存档 `自动化基地`（01:12:48）与旧实例 sites（11-27 15:56:54）mtime 未变；无新建计划任务、服务或自启动项。

