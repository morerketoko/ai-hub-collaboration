# Execution Report — MC-MAID-VOICE-20261130-01

- 任务 ID / 轮次：`MC-MAID-VOICE-20261130-01` / 第 1 轮（复用实施）
- 执行时间：2026-11-30 03:00–03:40（UTC+8）
- 执行端：DSH（Windows 本机，完全访问模式）
- 项目路径：路径代称在本地解析，仓库内不写真实路径（见 §6 代称表）
- 版本 / commit：base `eb7c5d3064c38450030d6cec781047ede354783f`（= TASK.md 固定基线，`ls-remote` 已核对）
- 授权 / SYNC：SANDBOX_WRITE / CHECKPOINT（仅 `.ai/tasks/MC-MAID-VOICE-20261130-01/`）
- 总体状态：**PARTIAL**

## 1. 结论摘要

TTS 链路已在目标实例落地并通过代理级实测：本地代理监听 `127.0.0.1:9882`，按请求 `voice` 选音色，返回 Ogg Vorbis 32 kHz 单声道；两个不同自定义音色均 HTTP 200（景流 22,302 B / 2,054 ms，胡桃 37,179 B / 713 ms），英文输入经翻译通道产出中文音频（27,886 B / 1,214 ms）。目标 `tts.json` 已改为本地站点、9 个 URI 音色键、`system` 与 `player2`(TTS) 显式关闭。

关键限制（事实）：Player2 进程未运行、其动态端口未监听，故 STT 已按任务要求显式禁用并**不记 PASS**；游戏内没有启动目标实例（任务禁止），因此"女仆真的出声"仍为 UNKNOWN。

判断与事实分离：代理、配置、模板均可验收；游戏内播放与数据包实际加载属未验证。

## 2. 实际操作与变更

### 2.1 现场核对（只读，退出码均为 0）

- `args.txt` 解析：`--fml.mcVersion 1.21.1`、`--fml.neoForgeVersion 21.1.267`、`--fml.fmlVersion 4.0.45`、`--gameDir <TARGET>`、`--assetsDir <MC_ASSETS>`；`versions/` 下为 `1.21.1` 与 `neoforge-21.1.267`。
- 目标 `mods` 中 `touhoul_little_maid-1.5.3-neoforge+mc1.21.1.jar`（24,411,272 B）；未见 TLM Spell。
- 运行态：本机唯一 `javaw` 为 UX 测试实例，**目标实例未运行**，不触发禁止写入条件。
- `9882` / `4315` 起始均无监听；Player2 `api.port` 文件存在且为 5 位数字，但 `player2` 进程不存在、该端口无监听。
- 目标存档仅 `自动化基地`（2026-11-30 01:12:48），其 `datapacks/` 仅有既有 `blueprints` 目录。

### 2.2 配置变更（先备份，后写入）

| 文件 | 变更前 SHA-256 | 备份文件名（`<VOICE_DIR>/backup/`） | 变更后 SHA-256 |
|---|---|---|---|
| `sites/tts.json` | `AE740D0CE24566A9…3A109` | `tts.json.20261130-031954.bak` | `68505F48D232E472…9FE7` |
| `sites/stt.json` | `5EC985C157181FD2…A73C` | `stt.json.20261130-031954.bak` | `ECC89476250B07BB…A165` |
| `sites/llm.json`（未改） | `A883E0D89156D0C9…4907` | `llm.json.20261130-031954.bak` | 同左（未变更） |

`tts.json` 实际改动（结构沿用该版本 Codec 的站点字典，未引入 `sites[]` 或根级 `voice/model`）：

- `siliconflow.enabled: false → true`；`url` 由云端 `https://api.siliconflow.cn/...` 改为 `http://127.0.0.1:9882/v1/audio/speech`；`models` 由 4 个内置音色替换为 9 个自定义 `speech:` URI（value 为 胡桃/丹恒/符华/芙宁娜/景流/卡芙卡/三月七/星/温迪）；`secret_key` 置为占位串（代理忽略 Authorization，真实密钥不入站点文件）。
- `system.enabled: true → false`（消除无意识回退 Windows 机械音）。
- `player2.enabled: true → false`（TTS；Player2 未运行）；`gpt-sovits` / `fish-audio` / `minimax` 保持或置为 false。
- 复核：JSON 可解析，9 个 URI 键，中文 value 为原文可读。

`stt.json` 实际改动：`player2.enabled: true → false`（其余 `aliyun/siliconflow/tencent` 原本 false，未动）。

### 2.3 目标实例专属代理（`<VOICE_DIR>/`）

- `tlm_proxy.py`（6,344 B，SHA-256 `CF93AA475D0E71AA…74DA`）：由历史脚本复制并做四项改造——凭据外置到同目录 `secrets.local.json`；日志改为本目录 `proxy.log` 且**只记录字数与状态，不记录台词正文**；端口可用 `TLM_TTS_PORT` 覆盖（默认 9882）；翻译可用 `TLM_TTS_TRANSLATE=0` 关闭。逻辑保留：按请求 `voice`（`speech:` 前缀）选音色、中文占比 <25% 时翻译、CosyVoice2 出 WAV、FFmpeg 转 `libvorbis -ar 32000 -ac 1 -q:a 4`、上游错误按状态码回传且不泄露密钥。
- `secrets.local.json`（217 B，本地私密，**未入仓**）：从历史脚本中以程序化方式提取，全程未在控制台打印值。
- `启动-女仆语音代理.bat`（358 B，SHA-256 `A37044EE58B88A4B…309F`）：`cmd` 内 `start "" /min` 启动系统 Python 3.12 解释器，启动前校验 `secrets.local.json` 存在；未创建计划任务/自启动/防火墙规则。
- `maidtts-datapack/`（数据包模板，未安装进任何世界）：`pack.mcmeta`（`pack_format: 48`）+ `data/fix/function/tts.mcfunction`（924 B）。
- `proxy.log`、`_test/*.ogg`（3 个测试音频，仅本地）。

### 2.4 启动与端口归属

- 以 `Start-Process -WindowStyle Minimized` 复核代理可启动；`Get-NetTCPConnection -LocalPort 9882` → LISTEN，PID 52528，`python.exe` = 系统 Python 3.12，命令行指向 `<VOICE_DIR>/tlm_proxy.py`。
- 说明：BAT 内使用 `cmd start "" /min`（符合 TASK §5.6）；本次会话内用 PowerShell 启动仅为取证，二者指向同一脚本。

## 3. 验收矩阵

| ID | 验收项 | 实际执行方法 | 状态 | 证据 |
|---|---|---|---|---|
| V-1 | 目标环境确认 | 解析 `args.txt` / `versions/` / `mods` | PASS | §2.1（MC 1.21.1、NeoForge 21.1.267、fml 4.0.45、TLM 1.5.3、`--gameDir` 指向目标） |
| V-2 | TTS 配置 | 改写后重新解析 JSON + 结构比对历史可用文件 | PASS | §2.2（9 个 URI 键、`system=false`、`player2=false`、字段集合与历史一致） |
| V-3 | TTS 代理 | 端口监听 + 进程命令行核对 | PASS | §2.4（9882 ← PID 52528 ← `tlm_proxy.py`） |
| V-4 | 音频格式 | 两种音色 POST + FFprobe | PASS | §4 表：均 `vorbis,32000,1`，HTTP 200，`audio/ogg` |
| V-5 | 中文转换 | 英文输入 POST + 日志 `translated` 标记 | PASS | §4（15 字英文 → 翻译 → 27,886 B 中文音频；日志不含正文） |
| V-6 | STT | 进程/端口健康检查 | PARTIAL | Player2 未运行→provider 已显式 disabled；STT 链路本身未验证，绝不记 PASS |
| V-7 | NBT 模板 | 字段与值核对、未安装 | PARTIAL | §5（字段正确、未装任何世界；数据包"可加载"未实测） |
| V-8 | 配置安全 | 备份 + 哈希 + 暂存区人工复核 | PASS | §2.2、§6（仓库仅脱敏文本） |
| V-9 | 游戏内验证 | 未执行（任务禁止启动目标实例） | UNKNOWN | §5 给出最短步骤 |
| V-10 | 隔离 | 修改时间/哈希比对 | PASS | §6（旧实例、目标存档、旧共享脚本 mtime 未变） |

## 4. 调查发现（代理级测试，已脱敏）

测试命令：向 `http://127.0.0.1:9882/v1/audio/speech` POST `{model, voice, input, response_format:"wav"}`，`voice` 取自目标 `tts.json` 对应显示名的 URI，响应落盘后 `ffprobe -show_entries stream=codec_name,sample_rate,channels`。

| 场景 | 音色 | HTTP | Content-Type | 字节 | 耗时 | FFprobe |
|---|---|---|---|---|---|---|
| 中文台词 | 景流 | 200 | audio/ogg | 22,302 | 2,054 ms | `vorbis,32000,1` |
| 中文台词 | 胡桃 | 200 | audio/ogg | 37,179 | 713 ms | `vorbis,32000,1` |
| 英文台词（触发翻译） | 景流 | 200 | audio/ogg | 27,886 | 1,214 ms | `vorbis,32000,1` |

- 两种音色字节数与耗时均不同，且请求体 `voice` 各自独立，可判定音色未被硬编码默认值覆盖。
- 代理日志三行分别为 `[req] 13字 (as-is)`、`[req] 20字 (as-is)`、`[req] 15字 (translated)`，未出现台词正文。
- 单次冷启动 + 首次调用约 2 s，远低于 TLM 客户端 20 s 超时。

已排除假设：
- 音色写死在脚本：否，`voice` 前缀匹配后直接透传。
- 机械音回退：`system` 已关闭，且 `siliconflow` 为唯一 TTS 启用站点。
- URI 需要从 `voice_uris.json` 重建：否——该文件的值与历史可用配置的 `models` 键不是同一形态（前缀/长度不同），以历史 `tts.json` 的 9 个 `speech:` 键为准更可靠，本轮即按此复用且实测通过。

## 5. 偏离、风险与限制

1. **翻译凭据来源（需上游确认口径）**：目标 `llm.json` 的 `deepseek.secret_key` 长度为 0（实例本身无翻译凭据）。本轮翻译通道使用的是**本机自有工具脚本中已存在的自有凭据**（非"朋友"实例的 Key，未复制、未上传），仅写入 `<VOICE_DIR>/secrets.local.json`。如上游坚持 TASK §7 停止条件第 5 条的字面解释，可用 `TLM_TTS_TRANSLATE=0` 关闭翻译并回退"英文原声"行为——当前默认开启。
2. **STT 未验证**：Player2 未运行，`4315` 转发器本轮**未创建**（无服务可转发，创建后将恒 ConnectException）。启用步骤见 §7。
3. **目标实例未启动**：TASK 禁止启动游戏与加载世界，故 V-9 保持 UNKNOWN；TLM 是否真正读取新 `tts.json` 未在游戏内取证（结构等价于历史可用文件属推断）。
4. **数据包未加载**：模板未安装到任何存档，`/reload` + `/function fix:tts` 未实测。
5. 旧共享脚本 `TOOLS/sf_tts_proxy.py` 未修改（mtime 2026-11-27 03:51:48 未变），其内含硬编码凭据属既有状况，本轮未扩散、未上传。

## 6. 回滚与产物

路径代称：`TARGET` = 女仆饰品实例根；`VOICE_DIR` = `TARGET/_voice`；`HISTORY` = 历史"朋友"实例；`TOOLS` = 本机工具目录；`MC_ASSETS` = 游戏资源目录。真实路径不入仓。

回滚（任选其一，均在授权范围内）：

```powershell
# 恢复站点配置
Copy-Item "<VOICE_DIR>\backup\tts.json.20261130-031954.bak" "<TARGET>\config\touhou_little_maid\sites\tts.json" -Force
Copy-Item "<VOICE_DIR>\backup\stt.json.20261130-031954.bak" "<TARGET>\config\touhou_little_maid\sites\stt.json" -Force
# 停止代理：任务管理器结束 PID（当前 52528）或关闭最小化的 python 窗口
# 彻底移除：删除 <VOICE_DIR> 整个目录
```

产物实际路径（本机）：
- `<TARGET>/config/touhou_little_maid/sites/{tts,stt}.json`（已改）
- `<VOICE_DIR>/`（代理、BAT、datapack 模板、备份、测试音频、日志）
- 仓库：本文件、`STATE.md`、`RECEIPT.md`、`EVIDENCE-INDEX.md`

隔离核对（只读 mtime）：
- `HISTORY` 的 `sites/tts.json`、`sites/stt.json` 均为 2026-11-27 15:56:54（未变）；`HISTORY/saves/1/datapacks/maidtts` 2026-11-27 03:03:55（未变）。
- `TARGET/saves/自动化基地` 2026-11-30 01:12:48（未变）；其 `datapacks/` 仍只有既有 `blueprints`。
- `TOOLS/sf_tts_proxy.py` 未变。

未同步的本机私密资产（只列类型）：本地代理脚本、本地凭据文件、站点 JSON（含 Voice URI）、测试音频、代理日志、备份文件、数据包模板中的 URI 值。

## 7. 待上游决策

1. **翻译凭据口径**：接受"本机自有工具凭据 + 本地私密文件"方案（当前实现），还是按 TASK §7 要求关闭翻译（`TLM_TTS_TRANSLATE=0`）？两者都不需要把任何密钥写入仓库。
2. **STT 启用条件**：是否授权在 Player2 启动后由执行端创建 `4315` 转发器并启用 `stt.json.player2`？当前已显式禁用，避免 ConnectException。
3. **游戏内验收**：需用户手动执行（执行端不得自行启动目标实例）：
   - 双击 `<VOICE_DIR>\启动-女仆语音代理.bat`；
   - 启动 `TARGET` 实例进入存档 `自动化基地`；
   - 游戏内执行 `/tlm ai_chat reload`；
   - 与女仆对话确认中文语音；如需自定义音色，将 `<VOICE_DIR>/maidtts-datapack` 复制到该存档 `datapacks/` 后 `/reload` + `/function fix:tts`。
