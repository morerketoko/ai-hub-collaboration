# STATE

- 项目 ID / 名称：`MC-MAID-VOICE-20261130-01` — 女仆语音链路复用（TTS 中文 + 自定义音色 + STT）
- 最后更新（ISO 8601，含时区）：2026-11-30T03:40:00+08:00
- 任务 ID / 轮次：`MC-MAID-VOICE-20261130-01` / 第 1 轮实施
- 授权等级 / SYNC 模式：SANDBOX_WRITE / CHECKPOINT（仅本任务目录脱敏文本）
- 当前目标与阶段：Phase B（TTS 复用）已完成；Phase C（STT）按"Player2 不可用"显式禁用；Phase D（数据包模板）已生成未安装；Phase E（游戏内验证）未开始，等用户手动执行
- 最近有效操作：备份并改写目标 `sites/tts.json`、`sites/stt.json`；建立 `<TARGET>/_voice/`（代理副本、BAT、datapack 模板、备份）；启动代理并完成两音色 + 翻译三例代理级实测
- 最新验收状态：PARTIAL（V-1/2/3/4/5/8/10 PASS，V-6/7 PARTIAL，V-9 UNKNOWN）
- 当前阻塞：无技术阻塞；游戏内播放未经用户验证（任务禁止执行端自行启动目标实例）；STT 需 Player2 先运行
- 下一步（只写一项）：等用户按报告 §7.3 手动执行游戏内验证并回报是否出声
- 恢复任务所需材料：本目录 `VOICE-REUSE-REPORT.md`、`EVIDENCE-INDEX.md`；本地 `<TARGET>/_voice/` 与其 `backup/`（含改前 JSON 与哈希）
- 已验证基线（版本 / commit / 日期 / 证据位置）：
  - base `eb7c5d3064c38450030d6cec781047ede354783f`（TASK 固定基线，`ls-remote` 一致）— 2026-11-30
  - 环境：MC 1.21.1 / NeoForge 21.1.267 / FML 4.0.45 / TLM 1.5.3 — `args.txt` 与 `mods` 实测（报告 §2.1）
  - 音频：两个自定义音色 + 一例翻译均 Ogg Vorbis 32 kHz mono，HTTP 200 — 报告 §4
  - 隔离：旧实例、目标存档、旧共享脚本 mtime 未变 — 报告 §6

## 说明

- 覆盖式更新：每次只保留最新状态，不堆积历史；历史进 `.ai/reports/`。
- 没有证据的结论不要写进"已验证基线"。
- 若旧结论被推翻，在本文件保留一行"更正记录"，不要静默删除。

## 更正记录

- 2026-11-30：`voice_uris.json` 的值（`@` 开头、4 段、长度 61–64）与历史可用 `tts.json` 的 `models` 键（`speech:` 开头、长度 54–56）**不是同一形态**，不可互换。本轮以历史 `tts.json` 的 9 个键为准并实测通过；"直接用 voice_uris.json 拼配置"的旧假设作废。
