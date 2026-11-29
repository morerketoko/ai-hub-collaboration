# FOLLOW-UP R2 — Player2 + 4315 与女仆 TTS 统一启动

- 任务 ID：`MC-MAID-VOICE-20261130-01`
- 轮次：R2
- 执行端：DSH（Windows 本机）
- 授权：`SANDBOX_WRITE`
- 同步：`CHECKPOINT`
- 仓库：`morerketoko/ai-hub-collaboration`
- 分支：`task/MC-MAID-VOICE-20261130-01`
- R1 固定基线：`8dba54ffa912f51d0c7d6fc9c9ef4393d0cd8879`
- 允许写入：仅目标实例 `F:\Minecraft\instances\maid-trinkets\_voice\` 与目标 TLM `sites/stt.json`；仓库只同步本任务目录下脱敏报告。
- 不允许：修改旧“朋友”实例、主 Fabric 实例、任何存档、Player2 安装目录/账号、系统登录自启动、计划任务、Windows 服务、防火墙、其他实例。

## 1. 用户反馈与目标

用户反馈：R1 已交付，但 Player2 侧自动化没有随 TTS 代理一起启动。

本轮目标是把以下服务整合成**一个手动双击即可启动的女仆语音环境入口**：

1. TTS 代理 `127.0.0.1:9882`；
2. Player2 桌面端本体；
3. 适配 Player2 动态 API 端口的 `127.0.0.1:4315` 转发器及守护；
4. 在 Player2 和 4315 通过健康检查后，恢复目标 `stt.json` 的 Player2 provider；
5. 提供清晰启动顺序与状态提示。

这是“用户手动启动语音环境时自动拉起各组件”，**不是 Windows 登录后自动启动**。不得创建计划任务、服务或注册表 Run 项。

## 2. 已知事实（需按当前现场复核）

来自 R1 远端回执：
- 目标 TTS 代理文件已存在：`<TARGET>/_voice/tlm_proxy.py`。
- TTS 启动入口已存在：`<TARGET>/_voice/启动-女仆语音代理.bat`。
- 9882 曾由目标代理正常监听并完成两种音色 + 翻译代理级测试。
- R1 检查时 Player2 进程不存在；`%APPDATA%\game.player2.client\api.port` 文件存在但其监听服务不可用。
- R1 的 `stt.json.player2.enabled=false`，没有创建目标实例专属 `p2_forward.py` 或 4315 watchdog。
- 历史 DSH 对话包证明 Player2 采用随机 API 端口，写入 `%APPDATA%\game.player2.client\api.port`；女仆模组固定访问 4315。
- 历史安装路径曾为 `F:\Player2\player2.exe`，但 R2 必须现场确认该路径当前仍存在、进程名与安装位置，不得直接假设。

## 3. 期望交付

在目标实例 `_voice\` 下形成：

- `p2_forward.py`：从历史本机脚本复制/复用，或等价实现；仅监听 `127.0.0.1:4315`，每次新连接重新读取 `%APPDATA%\game.player2.client\api.port`，转发到当前 Player2 动态端口。
- `守护-Player2语音转发.bat`（或等价监督器）：转发器异常退出后约 3 秒重启；避免重复启动多个监听者；日志不写用户语音内容。
- `启动-女仆语音环境.bat`：统一入口，具备幂等性与明确状态提示：
  1. 检查 9882 是否已由目标 `tlm_proxy.py` 监听；若没有，调用现有 TTS 启动入口；若被未知进程占用则停止并报告，不杀进程。
  2. 检查 Player2 是否已运行；若未运行，启动现场确认的 `player2.exe`（历史路径 `F:\Player2\player2.exe` 仅作候选）；若已运行则复用，不重复启动、不强制重启。
  3. 等待 Player2 服务就绪：读取 `%APPDATA%\game.player2.client\api.port`，验证端口为有效数字且动态端口确实在 localhost 监听。文件存在不等于服务健康；若旧端口不可达，应等待 Player2 更新，不得盲信 stale api.port。
  4. 启动 4315 watchdog / forwarder；若 4315 已由本任务的转发器监听则复用；若被未知进程占用则停止并报告。
  5. 等待 4315 LISTEN，并通过 TCP 或无录音的 GET 请求确认能够转发到 Player2。GET 返回 2xx/4xx 均可作为“HTTP 服务已应答”的连通证据；连接拒绝/超时则失败。
  6. 只有以上步骤成功后，报告“语音环境就绪”，用户再启动 Minecraft。
- 不自动启动 Minecraft；游戏仍由用户双击既有 `启动-女仆饰品版.bat` 启动。这样可以确保游戏启动前服务已就绪。

## 4. STT 配置恢复

- 检查 R1 的 `_voice/backup/stt.json.*.bak` 与当前 `sites/stt.json`。
- 仅当 Player2 动态端口 + 4315 转发器健康检查成功后，才将 `player2.enabled` 恢复为 true，URL 使用女仆模组固定地址 `http://127.0.0.1:4315/v1/stt`。
- 优先恢复备份中的 Player2 provider 字段、header / game key 等原始结构；不要猜测、重造或打印密钥。不得将 key 放入 BAT、Python 源码或 GitHub。
- 若备份中没有有效 Player2 配置，或 Player2 服务要求用户登录/授权而现场无法完成，保持 provider disabled，报告阻塞与最短人工步骤；不得伪造可用。
- 任何配置写入前先做新备份并记录 SHA-256。

## 5. 健康检查与安全边界

- **禁止**以 POST `/v1/stt/start` 或 `/v1/stt/stop` 作为健康检查：它们会操作麦克风会话。
- 不录音、不打开麦克风、不上传任何音频；实际识别只由用户进入游戏后手动测试。
- 不清除或删除现有 `api.port`；只读轮询并验证端口，避免破坏 Player2 状态。
- 不关闭或重启用户已运行的 Player2；仅在未运行时启动。
- 不输出 `api.port` 的账号/会话内容；端口数字可仅用于本地调试，报告中不必披露。
- 不输出、不上传 API Key、Cookie、Voice URI、Authorization、Player2 登录态、语音正文、音频、原始日志。
- 不将 Player2 设为 Windows 登录自启动；用户双击统一入口才启动服务。
- 代理/转发日志只允许记录启动、端口状态、HTTP 状态码、耗时和错误类别，不记录语音文本。

## 6. 验收标准

| ID | 验收项 | PASS 标准 |
|---|---|---|
| P2-1 | Player2 安装识别 | 现场确认 exe 路径、进程名；已运行时复用，未运行时可正常启动 |
| P2-2 | 动态端口发现 | Player2 启动后 api.port 对应端口确实 LISTEN；不把旧文件存在当作成功 |
| P2-3 | 4315 转发器 | 目标 `p2_forward.py` 监听 127.0.0.1:4315，动态端口更新可被每次连接重新读取 |
| P2-4 | 守护能力 | 转发器异常退出后 watchdog 能在约 3 秒后重启；无重复端口占用 |
| P2-5 | 统一启动入口 | 单次双击启动/复用 TTS + Player2 + 4315；重复双击不会产生重复进程 |
| P2-6 | STT 配置 | 仅在健康检查成功后启用 `stt.json.player2`，地址为 4315，密钥只留本地 |
| P2-7 | 非录音健康检查 | 通过 4315 的 TCP/GET 连通测试；未触发麦克风 start/stop |
| P2-8 | 游戏内识别 | 仅由用户手动按 X 测试；未获得用户实测反馈时保持 UNKNOWN |
| P2-9 | 隔离与安全 | 旧实例、主 Fabric、所有存档零写入；无系统自启动/计划任务/服务；无秘密入仓 |

## 7. 停止条件

- Player2 安装不存在、损坏或需要用户登录/授权；
- 端口 9882 / 4315 被未知程序占用；
- api.port 内容无效或对应端口无法确认属于 Player2；
- STT 备份缺少所需字段，必须猜测凭据/接口结构；
- 需要改动任务授权路径以外的文件；
- 需要操作麦克风、录音或真实存档。

遇到以上情况，只交付已完成的启动组件和诊断证据，STT 保持 disabled，不扩大范围。

## 8. 交付报告

更新 `VOICE-REUSE-REPORT.md`、`RECEIPT.md`、`STATE.md`、`EVIDENCE-INDEX.md`：
- 新增 R2 的实际命令、退出码、文件路径代称、SHA-256；
- Player2 启动前后状态（不写出会话密钥）；
- api.port 对应端口健康状态（报告不必写端口数值）；
- 4315 PID 归属、GET/TCP 测试；
- 统一启动入口是否重复运行安全；
- stt.json 是否启用及备份哈希；
- 用户仍需手动进行的游戏内识别测试；
- 验收矩阵 P2-1…P2-9；
- 仓库只提交脱敏报告，不提交本地脚本、JSON、key、URI、音频或日志。
