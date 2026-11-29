# TASK — MC-MAID-VOICE-20261130-01

- 任务 ID：`MC-MAID-VOICE-20261130-01`
- 执行端：DSH（Windows 本机）
- 上游：ChatGPT
- 模式：B 协作开发（先现场核查，再局部复用）
- 授权：`SANDBOX_WRITE`
- 同步：`CHECKPOINT`
- 仓库：`morerketoko/ai-hub-collaboration`
- 分支：`task/MC-MAID-VOICE-20261130-01`
- 固定基线：`93dfa80527a0d3936e45b7c8fb33e33aa89d6ff2`
- 允许同步范围：仅 `.ai/tasks/MC-MAID-VOICE-20261130-01/` 下脱敏文本；禁止同步本地配置、脚本、密钥、Voice URI、参考音频、存档、原始日志。

## 1. 目标

将历史已验证的 Touhou Little Maid 语音链路复用到当前女仆+饰品实例：
`F:\Minecraft\instances\maid-trinkets`

根据最近项目记录，目标环境预期为 Minecraft 1.21.1 / NeoForge 21.1.267 / TLM 1.5.3（可能含 TLM Spell 1.9.1）；**这些值必须现场核实，不可当作已验证事实**。

本轮目标：
1. 为目标实例配置可用的中文 TTS，自定义音色可选；
2. 在 Player2 可用时恢复 STT；否则安全关闭 STT，避免 ConnectException；
3. 提供安全、可复用的女仆 NBT 设置数据包函数；
4. 完成代理级测试，并尽可能完成游戏内测试；没有游戏内证据不得标 PASS。

历史方案详见同目录 `VOICE-STACK-REFERENCE.md`。

## 2. 固定事实（来自已检索 DSH 对话包）

- 历史最终可用 TTS：本地代理 `127.0.0.1:9882` → SiliconFlow `FunAudioLLM/CosyVoice2-0.5B` 自定义音色 → WAV → FFmpeg Ogg Vorbis 32 kHz 单声道 → Minecraft。
- 代理需要读取 TLM 请求中的 voice URI，支持多个自定义音色。
- 代理在中文比例低于 25% 时用 DeepSeek 翻译为自然口语中文；历史 LLM 回复曾输出“中文---English”，单改 NBT 语言字段不能消除双语。
- TLM 1.5.3 客户端 TTS 超时 20 秒、非流式；Ogg Vorbis 是历史验证可播放格式。
- 9 个角色自定义音色已上传过：丹恒、符华、芙宁娜、胡桃、景流、卡芙卡、三月七、星、温迪。历史代理级实测过其中部分，不能声称九个全部游戏内通过。
- 历史本地 GPT-SoVITS CPU 推理慢于 TLM 超时，不作为本轮默认运行方案。
- STT 独立使用 Player2 动态端口转发：Player2 写 `%APPDATA%\game.player2.client\api.port`，本地 `p2_forward.py` 提供固定 4315 入口。
- TLM 站点重载命令是 `/tlm ai_chat reload`，不是原版 `/reload`。
- 女仆 NBT：`MaidAIChat.TTSSiteName`、`TTSModel`、`TTSLanguage`、`ChatLanguage`。

## 3. 目标与非目标

目标：
- 在 `maid-trinkets` 内建立独立、可启动、可验证的语音代理与 TLM 配置；
- 复用本机已有的自定义音色 URI 和 API 凭据，但凭据只留在本机；
- 默认中文语音输出；优先以景流作为默认音色，其余八个作为可选项；
- 若 Player2 可用，复用 STT；不可用时不保留一个必然报错的启用状态。

非目标：
- 不重训 GPT-SoVITS 模型；
- 不升级/替换 Minecraft、NeoForge、TLM 或其他 Mod；
- 不改动旧朋友实例、主 Fabric 实例或其他整合包；
- 不上传新参考音频到云端（除非上游另行批准）；
- 不将任何私人配置或凭据同步到 GitHub。

## 4. 固定路径与现场来源

目标（允许写入）：
- `F:\Minecraft\instances\maid-trinkets\config\touhou_little_maid\sites\`
- `F:\Minecraft\instances\maid-trinkets\_voice\`（可新建，存放目标实例专属代理副本、启动脚本、数据包模板；本地私密文件不得同步）
- 如目标实例当前有明确正在使用的世界，可只生成待安装的数据包模板；本轮不得自动写入任何存档。

历史来源（只读）：
- `F:\Minecraft\instances\朋友1.21.1\config\touhou_little_maid\sites\tts.json`
- `F:\Minecraft\instances\朋友1.21.1\config\touhou_little_maid\sites\stt.json`
- `F:\Minecraft\instances\朋友1.21.1\config\touhou_little_maid\sites\llm.json`
- `F:\Minecraft\tools\sf_tts_proxy.py`
- `F:\Minecraft\tools\p2_forward.py`
- `F:\Minecraft\tools\voice_uris.json`
- `F:\Minecraft\tools\sf_tts_proxy.log`（只读，严禁同步）
- `F:\Minecraft\instances\朋友1.21.1\saves\1\datapacks\maidtts\`（只读参考）

其他历史资产（只读）：
- `E:\GPT-SoVITS-Inference\trained\`（仅在 URI 清单缺失时用于核对，不要自动上传）
- `F:\ffmpeg\bin\ffmpeg.exe`
- DSH Python runtime（现场查找，不硬编码不存在的路径）

## 5. 执行步骤

### Phase A — 现场核查（先汇报再操作）

1. 先向用户简短汇报准备检查的范围，然后检查：
   - 目标实例是否存在、当前是否有 javaw 正在运行；
   - `mods` 中 TLM JAR 与版本，Minecraft/NeoForge 版本；
   - 目标实例的 `config/touhou_little_maid/sites/{tts,stt,llm}.json`；
   - 历史来源文件与代理脚本是否仍存在；
   - `voice_uris.json` 是否有 9 个角色的 URI；
   - `9882`、`4315` 是否已监听及进程归属；
   - Player2 是否存在、`api.port` 是否存在、麦克风是否可用（只检查状态，不录音上传）。
2. 所有 JSON 只输出站点 ID、enabled 状态、URL、模型数量等脱敏摘要；**不得输出 secret_key、Authorization、完整 Voice URI、完整用户聊天文本**。
3. 若目标实例不存在、TLM 版本不兼容或目标游戏仍运行，停止写操作并报告。

### Phase B — 复用 TTS（仅目标实例）

1. 优先复用已有 `voice_uris.json` 与历史 `tts.json` 中的 9 个 URI。若清单缺失、URI 不完整或无法确认属于当前用户账号，停止该项并报告；不要凭记忆补 URI，也不要重新上传参考 WAV。
2. 检查历史 `sf_tts_proxy.py` 是否具备：
   - 监听 localhost 9882；
   - 按请求中的 `voice` 选择音色，而不是始终使用硬编码默认音色；
   - 中文占比低时翻译；
   - 使用 CosyVoice2 输出 WAV；
   - FFmpeg 转 Ogg Vorbis 32 kHz mono；
   - 错误时返回可诊断的 HTTP 状态，不泄露密钥。
3. 历史脚本可能含硬编码 API Key / Voice URI。**不得原样上传或提交到 GitHub**。目标实例专属副本放在 `maid-trinkets\_voice\`，将凭据移到本地私密配置或环境变量；若需要读取目标实例已有的用户自有 DeepSeek/SiliconFlow 凭据，使用只读方式取值，不在控制台打印。不得从“朋友”实例复制疑似他人所有的 LLM Key；目标实例无用户自有翻译凭据时停止翻译配置并报告。
4. 不修改旧共享脚本 `F:\Minecraft\tools\sf_tts_proxy.py`；除非确认其无密钥泄露风险且用户已明确要求全局复用，否则仅复制到目标实例专属目录。
5. 在目标 `tts.json` 中配置 SiliconFlow 站点：
   - `url=http://127.0.0.1:9882/v1/audio/speech`
   - 仅启用必要的 `siliconflow`；避免无意回退 Windows system 机械音。
   - `models` 使用 9 个本地 URI 作为 key，中文角色名作为 value。
   - 保留该版本 Codec 要求的字段结构；不要改成 `sites[]` 数组，不要新增根级无效 `voice/model`。
   - 目标配置若存在不兼容结构，先备份再按现场 schema 调整。
6. 创建目标实例专属 `启动-女仆语音代理.bat`。不得创建计划任务或登录自启动；启动命令避免使用已知会被 `NO_PROXY/no_proxy` 重复键阻塞的 PowerShell `Start-Process`，优先用已验证的 `cmd /c start "" /min`。
7. 启动后检查 9882 监听进程归属；对两种不同自定义 voice URI 发测试请求，要求：
   - HTTP 200；
   - `Content-Type: audio/ogg`；
   - FFprobe `codec_name=vorbis`、32 kHz、单声道；
   - 两种 voice 的请求确实分别使用各自 URI；
   - 记录耗时，避免暴露文本或 URI。
8. 代理异常时只改目标副本，保留历史来源不变。

### Phase C — STT（语音输入）

1. 若 `F:\Player2\player2.exe` 存在且可运行，检查其 `api.port`，在目标 `_voice\` 复制/创建固定端口转发器：监听 127.0.0.1:4315，每次连接重读动态端口。
2. 只有确认 Player2 服务正常后，才在目标 `stt.json` 启用 Player2，并使用固定 TLM URL `http://127.0.0.1:4315/v1/stt`。
3. 用无录音内容的健康检查验证转发链路；实际麦克风识别需用户在游戏中完成。不得擅自录音、上传音频或打开麦克风录制。
4. 若 Player2 缺失/不可用，则关闭目标 `stt.json` 中不可用的 Player2 provider，明确报告 STT 暂不可用；不要为了“全绿”伪造成功。
5. 不修改 Player2 安装本身，不更改其账号、登录态或动态端口设置。

### Phase D — NBT 数据包模板

1. 根据历史 datapack 生成目标专属模板，放在 `maid-trinkets\_voice\maidtts-datapack\`，不直接写入任何存档。
2. 函数为女仆设置：
   - `TTSSiteName=siliconflow`
   - `TTSModel=<本地 URI 清单中的景流 URI>`
   - `TTSLanguage=zh_cn`
   - `ChatLanguage=zh_cn`
3. 使用 `MaidAIChat` CompoundTag 正确创建/更新字段；函数仅对 `touhou_little_maid:maid` 实体执行。
4. 报告给用户的游戏内命令顺序：
   - `/tlm ai_chat reload`
   - 将数据包放入用户指定世界的 `datapacks` 后执行 `/reload`（若需要加载数据包）
   - `/function fix:tts`
5. 本轮不确定用户当前世界时，不安装到 `saves\1` 或任何猜测的目录，不修改世界、存档或备份。

## 6. 允许范围与禁止事项

允许写：
- 目标实例 `maid-trinkets` 的 TLM sites 配置；
- 目标实例新建的 `_voice\` 目录与其中本地代理副本、启动脚本、datapack 模板、脱敏报告；
- 目标实例配置文件写入前必须备份，并记录备份文件名与 SHA-256。

禁止：
- 修改 `朋友1.21.1`、`F:\Minecraft\.minecraft`、其他实例或任何旧世界；
- 修改任意存档、世界、datapack 实际安装位置、备份；
- 重训、替换或删除 GPT-SoVITS 模型文件；
- 重新上传任何参考音频或皮肤；
- 输出、提交或同步 API Key、Voice URI、Cookie、Authorization、账号信息、私人路径清单、原始日志、语音样本；
- 复制“朋友”实例中可能属于他人的 DeepSeek Key；
- 更换模型供应商、产生付费 API 消耗以外的新购买、升级 Mod/Loader/Java；
- 创建计划任务、服务、登录自启动或修改 Windows 防火墙；
- 合并 main、强推、扩大仓库权限。

## 7. 停止条件

- 目标实例或 TLM 版本与预期不符；
- 目标实例正在运行且无法安全关闭；
- 目标配置结构与历史版本不兼容；
- 本机 voice URI 清单缺失/无法匹配；
- 目标实例无用户自有 DeepSeek 翻译凭据，且需要翻译代理才能正确发中文；
- 9882 端口由未知进程占用；
- 需要修改目标范围以外的配置或存档；
- 需要重新上传语音参考文件；
- 发现凭据可能泄露：停止同步与继续扩散，报告受影响凭据类型，不输出值、不自动轮换。

## 8. 验收标准

| ID | 验收项 | PASS 标准 |
|---|---|---|
| V-1 | 目标环境确认 | 路径、MC/NeoForge/TLM 版本和实例身份均有现场证据 |
| V-2 | TTS 配置 | 目标 tts.json 可解析；SiliconFlow 站点启用；9 个 URI 键存在；无无意 system fallback |
| V-3 | TTS 代理 | 9882 由目标代理监听，进程归属可确认 |
| V-4 | 音频格式 | 至少两个不同自定义音色均返回 Ogg Vorbis 32k mono |
| V-5 | 中文转换 | 混合/英文输入经代理得到中文音频；不记录完整私密文本 |
| V-6 | STT | Player2 可用时 4315 转发健康；否则 provider 明确 disabled，不能把 STT 记 PASS |
| V-7 | NBT 模板 | datapack 模板可加载，函数字段和值正确；未安装进任何世界 |
| V-8 | 配置安全 | 所有变更前备份；无秘密写入仓库或日志 |
| V-9 | 游戏内验证 | 只有用户实际启动并听到声音后才 PASS；否则 UNKNOWN，提供最短验证步骤 |
| V-10 | 隔离 | 旧实例、Fabric 主实例、存档和备份零写入 |

## 9. 交付报告

新增 `VOICE-REUSE-REPORT.md`，更新 `STATE.md`、`RECEIPT.md` 与 `EVIDENCE-INDEX.md`（仅限本任务目录）。报告包含：
- 目标环境现场证据；
- 修改文件列表、备份与 SHA-256；
- 代理/端口/音频 codec 测试命令与脱敏结果；
- STT 当前状态；
- datapack 模板实际路径；
- 游戏内尚需用户执行的命令；
- PASS/PARTIAL/FAIL/BLOCKED/UNKNOWN 验收矩阵；
- 旧实例与存档未触碰的证据；
- 未同步本机私密资产清单（只列文件类型，不列密钥/URI/原始路径中的账号内容）。

不得把本地私密代理、配置 JSON、Voice URI、API Key、参考音频或原始日志提交到仓库。
