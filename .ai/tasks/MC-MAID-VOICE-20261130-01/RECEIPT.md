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
