---
task_id: OBWEB-20261129-01
issuer: chatgpt
executor: doubao
objective: "复用 yt-dual-subs BYO 接入 SiliconFlow OpenAI 兼容翻译，隔离验证字幕与配置持久化"
base_commit: ff77458632cf671f79f3838371229f522eb82414
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/ff77458632cf671f79f3838371229f522eb82414/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/ff77458632cf671f79f3838371229f522eb82414/.ai/tasks/OBWEB-20261128-02/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/d3951a67778e169d049881b39e79df3c0aead426/.ai/reports/OBWEB-20261128-02.md"
  - "https://gythiro.github.io/yt-dual-subs/guide.html?lang=zh"
  - "https://docs.siliconflow.cn/docs/api/chat-completions-post"
allowed_scope:
  - .ai/tasks/OBWEB-20261129-01/
  - .ai/reports/OBWEB-20261129-01.md
  - .ai/evidence/OBWEB-20261129-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "正式 Vault、原版扩展、稳定构建、他端工作区及既有凭据配置写入"
  - "私人路径、账号、密钥、Cookie、字幕原文、私人日志及第三方受限代码上传"
depends_on:
  - AH-P12-A
  - OBWEB-20261128-02
deliverables:
  - .ai/reports/OBWEB-20261129-01.md
  - .ai/evidence/OBWEB-20261129-01-validation.log
  - .ai/tasks/OBWEB-20261129-01/RECEIPT.md
acceptance:
  - "AC-1 确认 BYO 自定义接口实际参数、请求格式、宿主权限及配置能力"
  - "AC-2 最小配置方案或隔离副本适配，设置持久化及后台重启测试"
  - "AC-3 模拟服务验证字幕翻译、错误、超时、限流与缓存行为，无凭据泄露"
  - "AC-4 经用户批准费用及凭据输入后，真实 SiliconFlow 小额翻译与双语播放验证；未批准则 BLOCKED"
  - "AC-5 本地候选包、配置说明、用量估计、回滚和脱敏证据；正式环境零写入"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
branch: task/OBWEB-20261129-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-29T20:13:12+08:00"
artifact_sha: 86665718f1d2ef60201d6fb1ea09e0e95f910b74
receipt_sha: d85445f09fc5d7e8fa43376166327d21d69f9461
remote_head_sha: d85445f09fc5d7e8fa43376166327d21d69f9461
head_sha: 86665718f1d2ef60201d6fb1ea09e0e95f910b74
updated_at: "2026-11-30T15:44:08+08:00"
---


















# SiliconFlow 字幕翻译接入 · MVP

用户选择 SiliconFlow 替代不稳定的免费翻译服务。授权独立临时副本及隔离测试 Vault 内必要的最小适配与模拟测试；授权本任务脱敏 CHECKPOINT。未授权正式部署、付费调用额度、读取或转移既有密钥。前序诊断 ACCEPTED/PARTIAL，仅证明英文覆盖层工作及网络限流线索，不证明 GTX worker 根因或 tlang 可用。原任务不改。

## 实施
1. 复用现有 github-checkpoint-sync、实际可用的浏览器/电脑操作能力；先核对当前批准协议、实际 Skills Registry 及本地项目记录。真实远端领取回读后开工。定位 yt-dual-subs 3.7.0 原版、Web Extension Bridge、独立测试 Vault；记录哈希、备份、确认独立 Session，不触碰正式环境。
2. 官方资料确认扩展存在 Custom (OpenAI-compatible) BYO，SiliconFlow 支持 https://api.siliconflow.cn/v1/chat/completions。先核实本机版本 UI 需要 Base URL 还是完整 endpoint，是否自动拼接路径、动态 host permission、鉴权、请求体与响应解析。优先不改源码，通过已有配置实现。模型候选 Qwen/Qwen2.5-7B-Instruct（仅候选，实际可用性和价格须在官方模型列表核验）；选择低成本非推理模型，不强求指定模型。优先非流式，不传未经模型支持的 reasoning 参数；保留已有字幕分句、对齐、缓存。禁止默认全轨预翻译、总结、朗读等额外调用。
3. 如真实 storage.sync 读写失败或宿主无法使用现有 BYO 设置，才对独立扩展副本作最小改动。正常 Chrome 保留原 sync 键与语义；Electron 可用时使用 local 命名空间、统一读取/写入和实际 onChanged 订阅，跨 content/background/popup/options 一致，不伪造 native 事件。处理缺失 API、lastError、超时、后台重启、重复通知；BYO 密钥仍只在原本地独立存储路径，不进入同步/网页 MAIN world/日志。若需要权限，仅限定 SiliconFlow 官方 HTTPS 主机并使用宿主正常授权机制，不关闭安全机制、不扩大到 all_urls，不安装依赖或开端口。若实现受阻停止，不重写 Bridge 或翻译引擎。
4. 用本地模拟响应/测试夹具验证请求格式、中文返回、字幕对齐、配置刷新/重启持久化、401/429/超时/空响应、缓存去重与退避；不发真实收费请求。保留用户英文字幕，即使中文失败也显示可理解状态，不永久 pending。遵守服务端 Retry-After，不轮换出口、不盲目重试。若现有 BYO 已满足，不新增代码。一次修复失败停止该支线。
5. 输出实际模型 ID、官方单价、输入/输出 token 估算、预计每小时字幕成本（明确假设）、请求上限、数据去向（公开视频字幕将发送给 SiliconFlow）。真实 API 请求前让用户在本机自行输入专用 key，并明确同意测试费用上限；不从 DSH 凭据库读取、不复制或回显 key，不要求发到聊天/GitHub。未获批准先完成所有无费用项目，AC-4 BLOCKED。批准后只做约定预算内的小样本与两段公开视频短时双语测试，观察实际 usage、延迟、seek/刷新、Media Extended 共存；若原轨请求仍限流，停止，不将第三方翻译视为原轨修复。
6. 最终保留本地候选包与原版，报告实际版本、源码变更摘要/哈希、测试、配置入口、恢复和回滚步骤。正式 Vault 零写入，正式启用留上游验收后另行决定。

## 交付
公开仓只放脱敏工程摘要与模拟测试证据，不上传第三方扩展源码、原字幕、凭据、个人路径或截图。前序历史已含不必要环境标识，禁止擅自改历史；新提交人工脱敏复核并通过既有 precheck/history-scan/URL/visibility/branch 门禁，发现阻塞停止，不绕过。按 v1.2 三 SHA 交成果、标准回执（changed/evidence/artifacts/not_done/open_questions 等）、状态索引及远端回读。仅本任务分支，main 不动；返回 ID、结果、SHA、链接、阻塞。暂缓 Bilibili、沉浸式翻译及豆包扩展移植。
| 2026-11-29 00:37 | CLAIMED | doubao |  |
| 2026-11-29 00:37 | RUNNING | doubao |  |
| 2026-11-29 00:46 | SUBMITTED | doubao |  |
| 上游 R1 审查 | CHANGES_REQUESTED | chatgpt | 见 REVIEW.md，最小真机验证 |
| 2026-11-29 00:59 | RUNNING | doubao |  |
| 2026-11-29 01:09 | SUBMITTED | doubao |  |
| 2026-11-29 03:12 | BLOCKED | doubao | r3: user designated registered test vault, reopening for real-host run |
| 2026-11-29 03:12 | CLAIMED | doubao |  |
| 2026-11-29 03:12 | RUNNING | doubao | r3 real-host on designated test vault |
| 2026-11-29 03:19 | SUBMITTED | doubao |  |
| 上游 R3 审查 | CHANGES_REQUESTED | chatgpt | R4 最小可信配置入口，见 REVIEW.md |
| 2026-11-29 03:50 | RUNNING | doubao |  |
| 2026-11-29 03:51 | SUBMITTED | doubao |  |
| 2026-11-29 20:13 | BLOCKED | doubao | R5 收尾：用户已批准费用并本机自填 Key，需补 AC-4 实测证据与用量口径后重新领取 |
| 2026-11-29 20:13 | CLAIMED | doubao |  |
| 2026-11-29 20:13 | RUNNING | doubao |  |
| 2026-11-29 20:13 | SUBMITTED | doubao |  |
| 2026-11-29 20:25 | CHANGES_REQUESTED | chatgpt | 本轮审查及定向下一步见 REVIEW.md。 |
| 2026-11-30 15:03 | RUNNING | doubao | R6 begin: budget gate + stop degradation + CC triage |
| 2026-11-30 15:38 | SUBMITTED | doubao | R6 done: spend gate (cap 20), stop degradation, Retry-After consumed, CC triage done, zero paid requests |
| 2026-11-30 15:44 | SUBMITTED | doubao |  |