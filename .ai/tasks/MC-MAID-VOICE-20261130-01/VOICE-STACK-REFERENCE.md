# VOICE-STACK-REFERENCE — 从 DSH 对话包提取的已验证方案

- 来源：用户上传的 DSH 会话包 `dsh-session-session-11ed8a00-d190-4ef4-80ab-a77b13da0241.zip`，内部记录 `session.v4.jsonl`
- 历史配置实例：`F:\Minecraft\instances\朋友1.21.1`
- 历史环境：Minecraft 1.21.1 / NeoForge 21.1.267 / Touhou Little Maid 1.5.3
- 历史完成日期：2026-11-27（Asia/Shanghai）
- 本文件只记录脱敏后的架构、字段、实验结论；**不包含 API Key、Voice URI、参考音频、原始日志或私人路径中的账号数据**。

## 1. 最终工作链路

### TTS（最终实际可听的方案）

`Touhou Little Maid` → `http://127.0.0.1:9882/v1/audio/speech` → 本地代理 →（必要时 DeepSeek 翻译成中文）→ SiliconFlow `FunAudioLLM/CosyVoice2-0.5B` 自定义音色 → WAV → FFmpeg 转 Ogg Vorbis → Minecraft 播放。

代理最终具备以下行为：
1. 接收 TLM 的 OpenAI 风格 `/v1/audio/speech` 请求。
2. 读取请求中选定的 `voice`，而不是把所有请求硬编码到同一个音色。
3. 当文本中文字符比例低于 25% 时，通过 DeepSeek 翻译为自然口语中文；保留角色语气，避免把英文原文直接念出。
4. 调用 SiliconFlow `FunAudioLLM/CosyVoice2-0.5B`，使用已上传的自定义 voice URI，要求 `response_format=wav`。
5. 用 FFmpeg 转成 **Ogg Vorbis**：`libvorbis`、32 kHz、单声道、q4；以 `Content-Type: audio/ogg` 返回。
6. 只记录必要的字数、状态码、音频大小和耗时；日志不记录 API Key、Authorization Header 或完整个人文本。

历史实测：
- 本地代理 `127.0.0.1:9882` 返回 200。
- FFprobe 确认 `codec_name=vorbis`、`sample_rate=32000`、`channels=1`。
- 最终样本约 1.49 秒完成、58,639 B；后续自定义音色胡桃与卡芙卡的代理请求分别约 1.97 秒、1.72 秒，返回 Ogg Vorbis。
- 用户在游戏内确认最终链路“能听到了”。

### 为什么不能直接复用本地 GPT-SoVITS 推理

历史确实启动过本地 FastAPI 后端：
- `E:\GPT-SoVITS-Inference\Inference\src\tts_backend.py`
- `127.0.0.1:5000`
- 通过兼容层 `127.0.0.1:9881` 把 TLM api_v2 请求转换为本地后端的 `{character,text,text_language,format}`。

但现场实测为 CPU 推理（i5-12400F、无 NVIDIA GPU）：
- 默认线程：20 字约 40.8 秒；
- 6 线程：6 字 13.8 秒、14 字 18.2 秒；
- 10 线程并未改善。
TLM 的 TTS HTTP 请求超时为 **20 秒**，且客户端不支持边生成边播放。故本地 GPT-SoVITS 虽可合成 WAV，但自由对话长句容易超时。最终改用 SiliconFlow CosyVoice2 云端推理，并将自训角色的参考 WAV 上传为自定义音色；运行时并不是直接加载本地 `.ckpt/.pth`。

### 音频格式是硬约束

历史失败实验：
- MP3/WAV 返回：Minecraft 播放链路出现 `AudioStream.getFormat() is null`，静音。
- Ogg Opus：出现 `Next ogg packet header not found`。
- 最终仅 Ogg Vorbis 通过。因此不得把“文件扩展名是 .ogg”误当成 Vorbis；需用 FFprobe 检查 codec。

## 2. TLM 配置结构与 NBT

历史确认 TLM 1.5.3 的站点配置位于：
`config/touhou_little_maid/sites/tts.json`
（同目录另有 `stt.json`、`llm.json`）。

`tts.json` 顶层是以站点 ID 为键的对象，不是 `sites[]` 数组。历史最终配置原则：
- 只启用 `siliconflow`；
- 其 `url` 指向 `http://127.0.0.1:9882/v1/audio/speech`；
- `models` 是字典，**自定义 voice URI 必须作为 key**，显示名称作为 value；
- 根级 `voice` / `model` 不被该版本的配置 Codec 使用；
- 不要让 TLM 在目标站点缺失或禁用时静默回退到 Windows `system` 朗读。

TLM 客户端源码核对结论：
- SiliconFlow client 固定使用模型 `FunAudioLLM/CosyVoice2-0.5B`；
- 实际音色来自女仆的 `TTSModel`，即站点 `models` 字典中的 key；
- 站点不存在/禁用会回退到 `system`，不是回退到 GPT-SoVITS；
- `MAX_TIMEOUT=20s`、connect timeout 10s，不能从站点 JSON 配置；
- 客户端用 `BodyHandlers.ofByteArray()`，不支持流式播放。

每只女仆实体的 NBT 字段（均位于 `MaidAIChat` CompoundTag）：
- `MaidAIChat.TTSSiteName`
- `MaidAIChat.TTSModel`
- `MaidAIChat.TTSLanguage`
- `MaidAIChat.ChatLanguage`

历史已验证的命令顺序：
1. `/tlm ai_chat reload`：重新加载站点 JSON；普通 `/reload` 不会重读 TLM 站点配置。
2. `/function fix:tts`：通过数据包函数为已有女仆设置站点、音色 URI 和语言。语言值最终用 `zh_cn`。

注意：`ChatLanguage=zh_cn` / `TTSLanguage=zh_cn` 并不能保证模型不输出双语；历史上 LLM 仍输出“中文---English”。翻译代理是最终有效的兜底。

## 3. 自定义音色资产

历史在 `E:\GPT-SoVITS-Inference\trained\` 找到 9 个角色目录：
`danheng`、`fuhua`、`funingna`、`Hutao`、`jingliu`、`kafka`、`march7`、`stella`、`venti`。

每个目录有模型文件、`infer_config.json` 与参考 WAV。随后将参考 WAV 上传到 SiliconFlow 自定义音色接口，得到 9 个 voice URI，并加入 `tts.json` 的 `models` 字典。历史已把 9 个中文显示名称加入选择列表；代理后来也改为读取请求传来的 voice，以支持逐个选择。

历史只对其中部分音色做了代理级音频测试（例如胡桃、卡芙卡）；不要把“9 个 URI 已上传”说成“9 个音色都已完成游戏内逐项验收”。

复用时优先从本机 `F:\Minecraft\tools\voice_uris.json` 与旧实例 `tts.json` 读取 URI；不要重复上传，不要把 URI 写入 GitHub。若本机清单不存在或无法匹配，不得凭记忆重建 URI。

## 4. STT（语音输入）是另一条独立链路

历史 STT 使用 Player2：
- TLM 配置固定请求 `http://127.0.0.1:4315/v1/stt`；
- Player2 实际 API 端口是动态的，写在 `%APPDATA%\game.player2.client\api.port`；
- `p2_forward.py` 监听 `127.0.0.1:4315`，每次连接重读 `api.port` 并 TCP 双向转发；
- Player2 重启换端口无需改 TLM 的 4315 地址；
- 历史 POST `/v1/stt/start` + `/stop` 最终成功，用户接入耳机/麦克风后返回识别文本。

若 Player2 不可用，不要让 STT 保持 enabled 并持续报 ConnectException；应明确标注语音输入未启用，或在 Player2 已安装且可运行时复用转发器。

## 5. 安全注意

上传的 DSH 会话包历史工具命令/脚本包含硬编码凭据。不得将原始 ZIP、原始 transcript、旧脚本、完整 JSON、Voice URI、API Key、参考音频、皮肤或完整日志提交到公开协作仓库。新实例使用本地私密配置/环境变量；日志与报告只写脱敏状态和哈希。不要在终端输出或报告中回显密钥。密钥轮换/撤销会影响其他应用，未经用户批准不得代为执行。
