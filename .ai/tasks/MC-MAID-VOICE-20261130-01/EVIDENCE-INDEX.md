# EVIDENCE-INDEX — MC-MAID-VOICE-20261130-01

本索引只列**可复核的结论与摘录**，不含真实路径、密钥、Voice URI、原始日志或音频。
路径代称：`TARGET`＝女仆饰品实例根；`VOICE_DIR`＝`TARGET/_voice`；`HISTORY`＝历史"朋友"实例；`TOOLS`＝本机工具目录；`MC_ASSETS`＝游戏资源目录。

| 编号 | 用途 | 关键摘录（脱敏） | 对应验收项 |
|---|---|---|---|
| EV-01 | 目标版本 | `args.txt`：`--fml.mcVersion 1.21.1`、`--fml.neoForgeVersion 21.1.267`、`--fml.fmlVersion 4.0.45`、`--gameDir <TARGET>`；`versions/` = `1.21.1`、`neoforge-21.1.267` | V-1 |
| EV-02 | TLM 版本 | `mods/touhoul_little_maid-1.5.3-neoforge+mc1.21.1.jar`，24,411,272 B；未见 TLM Spell | V-1 |
| EV-03 | 起始端口态 | 起始 `9882`、`4315` 监听数均为 0；`player2` 进程不存在；`api.port` 存在且为 5 位数字 | V-3、V-6 |
| EV-04 | 改前备份 | `tts.json.20261130-031954.bak`（3,472 B，SHA-256 `AE740D0CE24566A9…3A109`）、`stt.json.20261130-031954.bak`（1,138 B，`5EC985C157181FD2…A73C`）、`llm.json.20261130-031954.bak`（4,923 B，`A883E0D89156D0C9…4907`） | V-8 |
| EV-05 | 改后配置 | `tts.json` SHA-256 `68505F48D232E472…9FE7`：`siliconflow.enabled=true`、`url=http://127.0.0.1:9882/v1/audio/speech`、`models` 9 项、`system=false`、`player2=false`；`stt.json` SHA-256 `ECC89476250B07BB…A165`：`player2=false` | V-2、V-6 |
| EV-06 | 配置形态比对 | 改后字段集合 `id, api_type, enabled, icon, url, secret_key, headers, models` 与历史可用文件完全一致；未引入 `sites[]`、未加根级 `voice/model` | V-2 |
| EV-07 | 代理副本 | `tlm_proxy.py` 6,344 B，SHA-256 `CF93AA475D0E71AA…74DA`；`ast.parse` 通过（退出码 0，无警告）；硬编码 `sk-…`/`speech:` 扫描：仅余 1 处注释文字 | V-3、V-8 |
| EV-08 | 启动脚本 | `启动-女仆语音代理.bat` 358 B，SHA-256 `A37044EE58B88A4B…309F`；`cmd` 内 `start "" /min` + 系统 Python 3.12，前置校验 `secrets.local.json` | V-3 |
| EV-09 | 端口归属 | `Get-NetTCPConnection -LocalPort 9882` → LISTEN，PID 52528；`Win32_Process` → `python.exe`（`…\Programs\Python\Python312\python.exe`），命令行指向 `<VOICE_DIR>\tlm_proxy.py` | V-3 |
| EV-10 | 音色 A | 景流：HTTP 200、`audio/ogg`、22,302 B、2,054 ms、FFprobe `vorbis,32000,1` | V-4 |
| EV-11 | 音色 B | 胡桃：HTTP 200、`audio/ogg`、37,179 B、713 ms、FFprobe `vorbis,32000,1` | V-4 |
| EV-12 | 中文转换 | 15 字英文输入 → 日志 `(translated)` → HTTP 200、27,886 B、1,214 ms、`vorbis,32000,1` | V-5 |
| EV-13 | 日志不外泄 | `proxy.log` 全文 6 行，仅含启动标记、`[req] N字 (状态)`、`[res] 200 …B audio/ogg (wav …B)`，无台词正文 | V-5、V-8 |
| EV-14 | 数据包模板 | `maidtts-datapack/pack.mcmeta`（`pack_format: 48`）+ `data/fix/function/tts.mcfunction` 924 B；含 `TTSSiteName=siliconflow`、`TTSModel=<景流 URI>`、`TTSLanguage=zh_cn`、`ChatLanguage=zh_cn`、`execute as @e[type=touhou_little_maid:maid]` | V-7 |
| EV-15 | 未安装证据 | `TARGET/saves/自动化基地` mtime 2026-11-30 01:12:48 未变；其 `datapacks/` 仅既有 `blueprints` 目录 | V-7、V-10 |
| EV-16 | 旧实例未写 | `HISTORY/sites/tts.json`、`stt.json` mtime 均 2026-11-27 15:56:54；`HISTORY/saves/1/datapacks/maidtts` 2026-11-27 03:03:55 | V-10 |
| EV-17 | 旧脚本未改 | `TOOLS/sf_tts_proxy.py` mtime 2026-11-27 03:51:48 未变 | V-10 |
| EV-18 | 仓库基线 | `rev-parse HEAD` = `eb7c5d3064c38450030d6cec781047ede354783f`；`ls-remote --heads origin task/MC-MAID-VOICE-20261130-01` 同值；`status --porcelain` 空 | 前置核对 |

## 复核方式（本机，只读）

```powershell
# 配置解析与站点开关
(Get-Content <TARGET>/config/touhou_little_maid/sites/tts.json -Raw | ConvertFrom-Json).siliconflow |
  Select-Object enabled,url,@{n='models';e={$_.models.PSObject.Properties.Count}}
# 端口与进程
Get-NetTCPConnection -State Listen -LocalPort 9882 | Select-Object LocalPort,OwningProcess
# 音频格式（对任一测试响应）
& <FFMPEG_DIR>\ffprobe.exe -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate,channels -of csv=p=0 <VOICE_DIR>\_test\A-jingliu.ogg
```

## 未提供的证据（如实声明）

- 游戏内播放音频、TLM 读取新站点配置的日志：任务禁止启动目标实例，故无。
- 数据包 `/reload`、`/function fix:tts` 执行记录：未安装，故无。
- Player2 `4315` 转发健康检查：服务未运行，故无。

---

# R2 证据（Player2 + 4315 统一启动）

| 编号 | 用途 | 关键摘录（脱敏） | 对应验收项 |
|---|---|---|---|
| EV-19 | Player2 安装 | `F:\Player2\player2.exe` 93,606,704 B；同目录 `uninstall.exe`、`generate_openapi.exe`；启动前无 `player2` 进程 | P2-1 |
| EV-20 | 启动与端口写入 | 入口启动后进程 03:48:44 出现；`api.port` mtime 03:48:47，内容为 4 位数字；启动前该文件为 11-27 旧 5 位端口且无人监听 | P2-1、P2-2 |
| EV-21 | 4315 归属反转 | `Get-NetTCPConnection -LocalPort 4315` → `0.0.0.0:4315`，PID=player2（非转发器）。与历史"随机端口 + 转发器"模型不同 | P2-3 |
| EV-22 | 非录音健康检查 | `GET http://127.0.0.1:4315/` → HTTP 404（已应答）；未调用 `/v1/stt/start|stop`，未录音 | P2-7 |
| EV-23 | 转发器旁路实测 | `P2_FORWARD_PORT=4316` 启动 `p2_forward.py`，`GET http://127.0.0.1:4316/` → HTTP 404，证明 4316→`api.port`→Player2 通 | P2-3 |
| EV-24 | 逐次重读 | 临时 `APPDATA` 下 `api.port` 写 40001，改写 40002，`target_port()` 返回 40001→40002，`重新读取生效=True` | P2-3 |
| EV-25 | 守护重启 | 旁路强杀转发器子进程 → 4.4 s 后新 PID 监听；重启后 `GET` 仍 404 | P2-4 |
| EV-26 | 守护单实例 | 守护运行中再启一份 → 4316 监听数 1→1 | P2-4、P2-5 |
| EV-27 | 入口幂等 | 连续 3 次 `voice_env.ps1` + 1 次经 BAT：均退出码 0；末态 `tlm_proxy`=1、`player2`=1、`p2_forward`=0 | P2-5 |
| EV-28 | 重复代理清理 | 发现 PID 52528（持有 9882）与 PID 50572（不持端口）并存；入口清理后者，清理后代理进程数 1、9882 归属唯一 | P2-5 |
| EV-29 | STT 配置恢复 | 改前 SHA-256 `ECC89476…A165` → 备份 `stt.json.20261130-035444.r2.bak` → 改后 `CDE47686…7C0C`；站点集合/player2 字段/headers 与 R1 备份一致（True/True/True） | P2-6 |
| EV-30 | BAT 编码陷阱 | 含中文 BAT + `chcp 65001` 时守护的 `:loop` 未执行（4316 无监听）；改纯 ASCII 后 4316 正常监听。中文输出改由 `voice_env.ps1`（UTF-8 BOM）承担 | P2-4、P2-5 |
| EV-31 | 隔离 | 目标存档 `自动化基地` 01:12:48 未变；旧实例 sites 11-27 15:56:54 未变；`Get-ScheduledTask` 无 maid/voice/player2 任务；未新增 Run 项 | P2-9 |
| EV-32 | 既有自启动（非本任务） | HKCU Run 存在 `Player2 = F:\Player2\player2.exe --autostart`，且 Player2 `state.json` 含 `autostart: true`（应用自身设置） | P2-9（说明项） |

## R2 复核方式（本机，只读）

```powershell
# 一键状态
Get-NetTCPConnection -State Listen -LocalPort 9882,4315 | Select-Object LocalAddress,LocalPort,OwningProcess
Get-Process player2 | Select-Object Id,StartTime
# STT 站点
(Get-Content <TARGET>/config/touhou_little_maid/sites/stt.json -Raw | ConvertFrom-Json).player2 | Select-Object enabled,url
# 非录音连通（不触碰麦克风）
try { (Invoke-WebRequest 'http://127.0.0.1:4315/' -UseBasicParsing).StatusCode } catch { $_.Exception.Response.StatusCode.value__ }
# 入口日志
Get-Content <VOICE_DIR>/voice_env.log -Tail 20
```

## R2 未提供的证据

- 游戏内语音识别（按 X）与女仆出声：执行端未启动目标游戏，需用户手动验证。
- 4315 端口上的转发器实跑：该端口被 Player2 自身占用，功能验证改在旁路 4316。

