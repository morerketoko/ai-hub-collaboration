---
task_id: OBWEB-20261128-02
issuer: chatgpt
executor: doubao
objective: "优先恢复 Obsidian 内原有 yt-dual-subs YouTube 中英双语字幕，定位中文不显示原因"
base_commit: 3d0651295af6a80ce1654235f7c3c0daa819da66
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/3d0651295af6a80ce1654235f7c3c0daa819da66/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/3d0651295af6a80ce1654235f7c3c0daa819da66/.ai/tasks/OBWEB-20261128-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/985e2d9b8d1067a1a8045164740889e964e768cd/.ai/reports/OBWEB-20261128-01.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b5a725ac78463d68c1ac39284203489bd70f7936/.ai/tasks/AH-SR-02/skills-inventory.json"
allowed_scope:
  - .ai/tasks/OBWEB-20261128-02/
  - .ai/reports/OBWEB-20261128-02.md
  - .ai/evidence/OBWEB-20261128-02-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "正式 Vault、现有插件及稳定构建写入；他端工作区及前序任务分支"
  - "私人路径、账号、凭据、Cookie、私人截图及第三方受限代码"
depends_on:
  - AH-P12-A
deliverables:
  - .ai/reports/OBWEB-20261128-02.md
  - .ai/tasks/OBWEB-20261128-02/RECEIPT.md
  - .ai/evidence/OBWEB-20261128-02-validation.log
acceptance:
  - "AC-1 核实当前播放器及扩展实例、英文字幕来源、黄色圆点实际含义"
  - "AC-2 定位或以真实运行证据缩小中文翻译失败层"
  - "AC-3 验证已有配置及翻译引擎恢复方案，给出可重复步骤或明确阻塞"
  - "AC-4 两个有英文字幕的公开视频实际双语显示，至少连续播放两分钟，seek 与刷新恢复"
  - "AC-5 不干扰播放及 Media Extended，无双字幕接管冲突"
  - "AC-6 正式环境零写入，脱敏交付，三 SHA 与远端回读"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/OBWEB-20261128-02
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T17:14:00+08:00"
artifact_sha: d3951a67778e169d049881b39e79df3c0aead426
receipt_sha: 3483983d926020076ba582f353e8444d39b6f54f
remote_head_sha: cee87474e6e5637a0475d4b23dcbaca1d2aeb1bd
head_sha: d3951a67778e169d049881b39e79df3c0aead426
updated_at: "2026-11-28T18:02:03+08:00"
---






# OBWEB-20261128-02 · 豆包接续：原有 YouTube 双语字幕恢复

## 授权与任务边界
用户明确要求改由豆包执行并通过 GitHub 交接。READ_ONLY + SANDBOX_WRITE；仅本任务分支 CHECKPOINT 脱敏交付。前序 OBWEB-20261128-01 仍归 DSH，CHANGES_REQUESTED，不领取、不修改、不覆盖；本任务只接续其字幕子目标，不以未批准的前序成果为依赖。若 DSH 正在操作同一环境，先隔离工作区或停止冲突实验。复用批准 v1.2 协议及 github-checkpoint-sync；豆包技能清单和常驻规则成果尚未正式验收，按实际可调用性使用 browser-use-automation / computer-use-automation / github-checkpoint-sync，不新增 Skill。不采用未批准的共享脚本变更。先真实远端领取、门禁推送、固定 SHA 回读确认 CLAIMED 后才 RUNNING；竞争失败即停。

## 现场与历史
用户最新截图：视频画面及英文字幕可见，下方三个黄色圆点，中文缺失。英文来源与圆点含义待源码和运行验证，不能认定已经取得原始字幕或翻译 pending。历史 yt-dual-subs 3.7.0 曾实现双语显示，但 timedtext 200 空体间歇出现。Web Extension Bridge 0.1.0 历史基线 961d8c8925fe630ea79c4334cfe8b6b0e2ab96bb；Media Extended 4.2.9。定制 immersive-youtube 0.2.0-IMT-20261127-08 的 YouTube 排除仅属于该 Bridge，非 yt-dual-subs 加载器的排除。历史版本与路径不等于当前事实。通过既有项目记录定位正式及隔离 Vault、扩展目录与稳定构建；公开报告不写真实本地路径或分区 ID。

## 执行顺序
1. 正式环境只读：确认实际窗口/Vault、宿主版本、Web Viewer 或 Media Extended、扩展加载状态、运行版本、非敏感目标语言及引擎设置；先确认截图中英文来源及三个圆点对应源码状态。不得仅凭历史加载日志或 exe 文件版本判断当前运行情况。不得用可能误路由的 obsidian eval vault= 单独判定窗口身份。
2. 隔离测试：只启用 yt-dual-subs 字幕接管，使用已知有英文字幕的公开视频；确认英文字幕获取、实际 timedtext 请求/状态/长度、解析 cues、中文请求/响应、缓存/时间轴对齐及渲染。检查等待是否超时或 Promise 未结算。分别判断 tlang、gtx、auto 及实际 fallback；检查 storage.sync 是否真实抛错、是否有回退，不能凭静态矩阵定根因。只记录脱敏状态、长度、错误类别和必要安全片段。
3. 最小恢复：在隔离环境优先用现有设置检查 zh-CN，比较 auto/tlang/gtx（仅实际支持的模式），不使用收费 API 或新账号。已有配置可恢复即停止额外开发，提供设置入口、操作顺序、回滚步骤。若需源码改动，仅定位最小改动点及测试方案，本轮不改正式或稳定源码。每个关键组合最多两次观察，一次修复尝试失败即停该分支；独立实验可继续。
4. 真机验收：两个具英文字幕的公开视频实际显示中英双语；连续至少两分钟、拖进度、刷新；检查播放器正常及 Media Extended 基本功能（不写正式笔记）。截图本地保留，公开仅在人工确认完全脱敏后按任务白名单提供文字证据。无法安全隔离或平台风控时具体记录 BLOCKED，未测试标 UNKNOWN，不把历史或静态证据写 PASS。
5. 本轮暂停完整沉浸式翻译 Chrome 扩展、Bilibili、豆包 Chrome 扩展移植及通用兼容层，不修 SiliconFlow/taskctl/共享协议。若需要正式修改、依赖安装、开端口、扩大权限或登录，先回流，不自行执行。

## 安全和交付
正式 Vault、原版扩展、现有稳定插件、其他端工作区零写入。禁止复制登录态、读取凭据、关闭安全机制、批量清缓存、公开原始日志或私人路径。复用既有门禁，推送前核验白名单、precheck、history-scan、唯一授权 URL、fetch/push 一致、public 可见性、独立分支；人工脱敏复核（前序门禁曾漏检真实路径）。报告给出实际环境、AC-1～6、真实证据、根因/未知、可重复恢复步骤、变更及回滚、最小源码建议（如必要）。先成果 commit 再回执 commit 再合法状态与索引；三 SHA 遵照 v1.2，不自引用，不回退状态绕过工具；推送并固定 SHA 回读，置 SUBMITTED 等上游审查。不合并 main、不强推、不调度。完成后只返回任务 ID、结果、SHA、链接、阻塞。

## 上游交接约定（本任务适用）
已授权远程任务必须先真实发布或写回并回读验证，再提供一条可复制的接单指令。更换执行端时独立任务、保留前序归属；不要求用户搬运完整报告。无法发布则明确报错及未完成项。不将该约定视为修改其他任务或全局配置的授权。
| 2026-11-28 17:14 | CLAIMED | doubao |  |
| 2026-11-28 17:14 | RUNNING | doubao |  |
| 2026-11-28 17:25 | SUBMITTED | doubao |  |
| 上游 R1 审查 | CHANGES_REQUESTED | chatgpt | 见 REVIEW.md，最小运行补验 |
| 2026-11-28 17:44 | RUNNING | doubao |  |
| 2026-11-28 18:00 | SUBMITTED | doubao |  |
| 上游 R2 终审 | ACCEPTED | chatgpt | PARTIAL；诊断阶段收口，功能未恢复，见 REVIEW.md |
