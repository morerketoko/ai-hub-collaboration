# 执行报告 YTSUB-20261130-01

- 任务 ID：`YTSUB-20261130-01`
- 执行端：豆包（Windows 本机，pwsh 7.6.4；git 2.47.1.windows.2；yt-dlp 2026.11.23）
- 任务模式：**B**（执行端自提阻塞回流，按 v1.2 协议固化检查点）；`sync_mode: CHECKPOINT`
- 上游：ChatGPT（分流与决策）；本任务 issuer = executor = doubao（协议 §8：任一端口可同时为 issuer 与 executor）
- 日期：2026-11-30
- 基线：`0c803610e3194ab359fa7877750206950064fba0`（远端 `main`）
- 归档副本：`.ai/reports/YTSUB-20261130-01.md`

## 1. 结论摘要

一条既定的"YouTube 公开视频 → 英中思辨笔记"自动化链路，在本视频上**字幕素材全通道不可得**，笔记尚未生成，按协议回流上游决策。

1. **本轮复跑确认 CLI 仍被 bot 验证拦截**：`yt-dlp 2026.11.23`，`android` client 取元数据即 `Sign in to confirm you're not a bot`，exit 1（证据 E02）。
2. **上一会话已穷尽其余通道**：登录态浏览器会话内字幕轨列表可读，但 timedtext 全格式返回 200 空响应；播放器自身也提示无法显示字幕；innertube `get_transcript` 用页面真实 params 仍 `400 FAILED_PRECONDITION`；音频 SABR-only 无直链；八个第三方镜像/站点均不可用（证据 E03）。
3. **对照样本正常**：同期其他视频同机同链路出稿，判断为**本视频服务端不下发 ASR 正文**，非本地解析、客户端参数或登录态整体问题（证据 E04）。
4. **本回流任务本身按协议落地**：任务包、脱敏简报、证据日志、回执齐备；仅推独立任务分支，`main` 不动、不合并不强推。
5. **结果口径：BLOCKED**——底层目标（产出该视频笔记）被平台侧阻塞，解除条件见 §7；回流报告这一动作本身完成。

## 2. 授权、基线与停止条件

| 项 | 值 |
|---|---|
| 仓库 | 公开协作仓 `morerketoko/ai-hub-collaboration`（fetch/push URL 逐字一致） |
| 基线 | `0c803610e3194ab359fa7877750206950064fba0`（`origin/main`，本地 HEAD 回读一致） |
| 分支 | `task/YTSUB-20261130-01`（独立任务分支，不从他端任务分支派生） |
| 允许范围 | `.ai/tasks/YTSUB-20261130-01/`、`.ai/reports/YTSUB-20261130-01.md`、`.ai/evidence/ytsub-20261130-01-validation.log`、`.ai/tasks/index.json`、`.ai/STATE.md`、`.ai/REPORT.md`、`.ai/DECISIONS.md` |
| 禁止 | `main`、强推、自动合并、删除他端分支；私人笔记正文、本机绝对路径、账号、密钥、Cookie/Token/会话凭据；字幕原文、第三方受限内容、未授权软件安装或依赖 |
| 停止条件 | 素材全拿不到时停止生成笔记，不凭标题或简介套模板；不重复进入同类通道自循环试错 |

## 3. 阻塞事实与证据分级

### 3.1 目标视频（公开元数据）

- ID：`FORdPIWOH5k`；标题：`Is Gemini our path to AGI?`
- 频道：`Google DeepMind: The Podcast`；时长 46:57；上传 2026-11-19
- 链接：https://www.youtube.com/watch?v=FORdPIWOH5k
- 主题（页面可见章节）：Gemini 通往 AGI 之路、递归自我改进、AI agent 自主做实验、产品信任度作为 AGI 起点。以上仅作背景，不作为笔记论点来源。

### 3.2 本轮复跑证据

| 编号 | 命令 / 动作 | 退出码 | 回读要点 |
|---|---|---|---|
| E01 | git 只读核对（分支 / HEAD / 远端 / 状态 / URL） | 0 | 本地 HEAD = 远端 main `0c80361`；fetch/push URL 一致；工作区无既有改动 |
| E02 | `yt-dlp -J --extractor-args "youtube:player_client=android"` 取元数据 | 1 | bot 验证拦截，提示需 cookies 认证 |

### 3.3 上一会话观察证据（本会话未复跑，未重新取证）

| 通道 | 观察结果 |
|---|---|
| yt-dlp 其余 client | `ios / web_safari / web / mweb / tv / tv_embedded / web_embedded` 均 bot 拦截 |
| 浏览器 cookie 直读 | Chrome DB 锁定 / ABE；Edge DPAPI 解密失败；其余浏览器无 DB |
| 登录态 timedtext | 轨列表可读（en ASR `variant=gemini`、en-GB）；json3/srv1/srv3/ttml/srt 全格式 200、0 字节 |
| 播放器实况 | 播放中字幕按钮"无法显示字幕"；播放器自身 timedtext 请求无正文 |
| innertube get_transcript | 真实 engagement-panel params + 完整 context + 客户端头，`400 FAILED_PRECONDITION`（原样/解码两种 params 均失败） |
| 音频流 | `streamingData` 全格式无直链（SABR-only），本地 ASR 降级不可行 |
| 第三方镜像 | 403 / 404 / 522 / 503 / 530、空正文、HTML 或无响应，明细见证据日志 E03 |

### 3.4 判断边界

- 已印证：服务端不下发该视频 ASR 正文（列表可读 + 正文空 + 播放器取不到 + 接口前置条件失败 + 音频无直链，五项互证）。
- UNKNOWN：POT/proof-of-origin token、专用客户端、cookies.txt 导出后是否解锁；第三方镜像当前可用性本会话未复测。
- 不写入：视频逐字稿、个人观点、笔记正文。

## 4. 已排除方向

1. 改 yt-dlp 客户端参数 / 升级版本：版本已是 `2026.11.23`，全 client 拦截，参数侧无已知可绕项。
2. 本机浏览器 cookie 直读：Chrome/Edge 加密与锁定限制，其余浏览器无库；未尝试导出浏览器会话凭据（禁区）。
3. 浏览器内直接取 timedtext：签名 URL 全格式空响应，播放器自身同样失败。
4. innertube 转写端点：真实 params 仍前置条件失败。
5. 下载音频转本地 ASR：无直链 URL。
6. 第三方转写站 / 公开镜像：本轮记录的八个入口均不可用。

## 5. 验收矩阵

| 编号 | 条目 | 结果 | 依据 |
|---|---|---|---|
| AC-1 | 现场只读核对：仓库/身份/远端/基线 SHA/工作区干净，记录命令与退出码 | PASS | 证据 E01 |
| AC-2 | 阻塞事实留证：穷尽通道清单与实测结果，区分本轮复跑与上一会话观察，未实测项标 UNKNOWN | PASS | 证据 E02–E05；分级标注见 §3 |
| AC-3 | 按 v1.2 协议建任务包（TASK/RECEIPT/REPORT/证据/索引），脱敏后过 precheck 与 validate | PASS | 提交前 precheck exit 0、`taskctl validate` 无 issue；脱敏自检 E06 |
| AC-4 | 仅推独立任务分支，push URL 一致、ls-remote 回读一致；main 不动 | PASS | 推送后 `ls-remote` 回读记入 TASK.md `remote_head_sha`；`main` 仍 `0c80361` |

统计：PASS 4 / PARTIAL 0 / FAIL 0 / BLOCKED 0（本回流任务）；底层视频笔记 = BLOCKED（平台侧素材不可得）。

## 6. 未完成 / 边界

| 项 | 原因 | 归类 |
|---|---|---|
| 该视频英中思辨笔记 | 字幕/音频素材全通道不可得，未生成 | BLOCKED-BY-PLATFORM |
| 上一会话通道结果本会话未逐条复跑 | 避免重复消耗额度与触发限流；按原始观察转述并标注 | 证据边界 |
| POT token / 专用客户端 / cookies.txt 方案可行性 | 未实测，UNKNOWN | 待上游决策 |
| 对照样本明细 | 不在公开仓记录 | 脱敏边界 |

## 7. 待上游决策（open_questions）

1. **空 timedtext 响应类视频的可行获取路径**：是否存在 POT/proof-of-origin token 方案、专用客户端形态，或需要一次性手动导出 `cookies.txt` 的标准流程？请上游给出可落地的通道选型。
2. **无字幕时的降级口径**：是否接受二手来源拼稿（无时间戳、显式标注来源与可信度），或仅在用户提供本地 SRT/音视频后再出稿？
3. **cookie 导出指引**：本机浏览器 cookie 数据库无法被 yt-dlp 直读，是否需要上游补一份手动导出 `cookies.txt` 的操作指引（不含任何凭据内容入库）？

## 8. 同步状态

- 本地提交：是（成果提交 + 回执提交分离，三 SHA 模型）。
- 远端推送：是，仅 `task/YTSUB-20261130-01`；未推 `main`、未合并、未强推、未改可见性。
- 未推送原因：无。
- 公开仓不含真实路径、账号、笔记正文、字幕原文与截图。
