---
task_id: OBWEB-20261128-01
issuer: chatgpt
executor: dsh
objective: "调查 Obsidian Web Viewer 网页及视频翻译故障、原版浏览器扩展复用能力"
base_commit: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/.ai/tasks/AH-P12-B/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/collab/CAPABILITY_MATRIX.md"
  - "https://github.com/tlatndms2-droid/obsidian-immersive-youtube/tree/1db366845eac86927ba170c1d8f2ec28b308fe6e"
  - "https://www.electronjs.org/docs/latest/api/extensions"
  - "https://immersivetranslate.com/zh-Hans/docs/CHANGELOG/"
  - "https://www.doubao.com/browser-extension/landing"
allowed_scope:
  - .ai/tasks/OBWEB-20261128-01/
  - .ai/reports/OBWEB-20261128-01.md
  - .ai/evidence/OBWEB-20261128-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "生产 Vault、现有插件及稳定产物写入"
  - "私人绝对路径、知识资产、账号、凭据、Cookie、原始敏感日志、第三方受限代码"
depends_on:
  - AH-P12-B
deliverables:
  - .ai/reports/OBWEB-20261128-01.md
  - .ai/tasks/OBWEB-20261128-01/RECEIPT.md
  - .ai/evidence/OBWEB-20261128-01-validation.log
acceptance:
  - "AC-1 核对正式环境实际版本、构建和故障状态"
  - "AC-2 定位或缩小 yt-dual-subs 中文字幕失败链路"
  - "AC-3 分别验证 Bilibili 网页和视频字幕"
  - "AC-4 验证现有 userscript 的 YouTube 能力边界"
  - "AC-5 完整沉浸式翻译扩展 API 兼容矩阵"
  - "AC-6 豆包官方扩展 API 兼容矩阵"
  - "AC-7 至少两条后续路线及相对成本"
  - "AC-8 正式环境及既有插件无修改；脱敏交付与固定 SHA 回读"
sync_mode: CHECKPOINT
status: CHANGES_REQUESTED
result: PARTIAL
branch: task/OBWEB-20261128-01
issue: none
supersedes: 
claimed_by: dsh
claimed_at: "2026-11-28T04:43:28+08:00"
artifact_sha: 985e2d9b8d1067a1a8045164740889e964e768cd
receipt_sha: 1312f7f71f54271eb0d7c9c2709f5aa48b277777
remote_head_sha: 24efe299482e9af26fc3d5bc949e18bcf25e09be
head_sha: 985e2d9b8d1067a1a8045164740889e964e768cd
updated_at: "2026-11-28T04:54:46+08:00"
---





# OBWEB-20261128-01 · 浏览器扩展兼容性调查

## 授权及依赖
用户明确授权发布本任务给 DSH，允许本任务独立分支 CHECKPOINT 脱敏交付；本地 READ_ONLY + SANDBOX_WRITE。依赖 AH-P12-B 已 ACCEPTED/PARTIAL，批准审查固定于 534a9a024360ebd6c9bf5dc6e8651ca65d46270c，仅受控试运行。使用现有 github-checkpoint-sync 和 taskctl；先检查实际生效技能及本地注册表，AH-SR-01 的清单尚未正式批准，仅作候选发现，不作为批准依赖。不新建 Skill。真实远端领取回读成功才开工，竞争失败即停。所有执行端推送须满足 v1.2 白名单、precheck、history-scan、唯一授权 URL、fetch/push 一致、public 可见性及独立分支条件。仅授权本任务，不授权其他上传。

## 已有工程基线
历史值须现场复核，不假定正式部署成功：
- Obsidian 1.15.1 / Electron 43.8.4 / Chromium 150.0.7871.250 / Windows x64。
- Web Extension Bridge 基线 961d8c8925fe630ea79c4334cfe8b6b0e2ab96bb；yt-dual-subs 3.7.0；Media Extended 4.2.9。
- 定制 Immersive YouTube Bridge 0.2.0-IMT-20261127-08，main.js SHA256 33076A82C74F19857C5CE08F966487269106D5C9A962ED1B58339EB0215978DB；官方 userscript 1.34.4 SHA256 b90582707852e28562498dc25697bf6168d30eda6a9a8c269b0018eaf4c1682d。
- 历史测试普通英文文档按需翻译通过；配置 autoTranslate=false,onDemand=true,forceAutoTranslate=false,zh-CN/google/dual。YouTube 顶层及 iframe 被主动排除，避免字幕接管冲突；Bilibili 未列入该排除策略。旧字幕曾遇 timedtext 200 空体；MV3 worker 与 MAIN world 曾通过。现有用户故障：YouTube/Bilibili 翻译不可用，旧字幕中文不显示。
- 本地路径从现有项目记录定位（正式 Vault、隔离测试 Vault、两 Bridge 工作副本、Phase 1.5 交付包）；公开报告统一使用占位符，不上传私人绝对路径。若无法可靠定位则 BLOCKED，不猜测。

## 执行顺序
A 正式环境只读诊断：核对版本、插件启用状态、安装哈希、非敏感配置、播放器是否核心 Web Viewer。只观察已有公开页面；触发可能写入缓存或配置的实验转隔离 Vault。不得用已知路由不可靠的 obsidian eval vault= 单独确定窗口身份。
B 字幕链路：使用异常公开视频或已知可用英文字幕视频，记录原轨道、原字幕实际显示、timedtext 状态及长度、解析片段、中文请求与响应、渲染、冲突；200 不代表非空。对照实验仅在隔离环境，区分旧故障和新增插件影响。
C Bilibili：选含外语正文的公开网页及确认具外语字幕的公开视频，分别检查 Web Viewer、注入、popup、dual、候选正文、请求、语言识别、滚动、SPA；另检查原字幕、识别、请求、译文渲染。无字幕换样本，不新增 ASR。
D userscript YouTube 上限：隔离副本临时解除排除，不覆盖稳定产物，不同时启用 yt-dual-subs。分别测试标题/简介/评论和视频字幕，检查 MAIN world、注入时机、字幕请求、导航释放。官方日志关于 Chrome 油猴字幕限制需核对对应版本及 Electron 实际行为，不假定适用；平台明确阻断即停止。官方脚本不改。
E 完整官方沉浸式翻译扩展：从现有合法安装或官方渠道取得，检查 manifest、权限、host、content scripts、run_at/world、worker、实际 Chrome API（runtime/storage/tabs/scripting/webRequest/DNR/action/sidePanel/offscreen 等按实际使用）、配置入口。对照现有 Bridge 与 Electron 支持，必要时只读参考 Surfing。安全条件满足才在隔离 Vault 加载原版，验证普通网页/YouTube 网页/YouTube 和 Bilibili 字幕、后台及生命周期。记录具体不支持 API、调用位置和影响，不模拟全部接口。
F 豆包官方扩展：核对身份与版本，预审 manifest、权限、worker、消息、划词、popup/side panel、网页及视频总结、登录及外部传输。无需扩大权限即可安全加载时，隔离环境最小实验；登录功能 BLOCKED，不复制 Chrome 登录态、不发送私人内容。不得绕过付费或认证。
G 汇总：逐项给出 PASS/PARTIAL/FAIL/BLOCKED/UNKNOWN、可重复证据及两条以上路线和成本；优先原版复用，既有方案保底。不开发通用平台。

## 边界与停止
本地只允许独立临时副本、测试 Vault、必要可撤销诊断及报告；不得写正式 Vault 或修改现有 Bridge、yt-dual-subs、Media Extended、官方脚本、原版扩展、账号、系统配置或共享技能。禁止安装新依赖、开端口、关闭安全机制、批量清缓存、读取凭据、复制 partition、上传第三方扩展源码或二进制。不同字幕接管机制不得同页并行。每关键组合最多两次观察；一次修复尝试失败即停止该分支，独立子任务继续。需要权限扩大或架构修改即回流。公开证据仅脱敏状态、长度、错误类别、必要安全片段及哈希，不上传私人路径、日志原件、截图中的账号或个人信息。

## 交付
报告包含 A–G、AC-1～8、实际版本和哈希、API 矩阵、故障层、命令/退出码、证据、未完成及原因、备份回滚、建议路线。完整本地日志留本地。按 v1.2 先成果 commit，再回执 commit，再状态及索引；artifact_sha 指成果，receipt_sha 仅外部记录，remote_head_sha 为真实观测，固定 SHA 回读。仅本任务分支提交，完成置 SUBMITTED，等上游审查。不合并 main、不发布、不调度。
| 2026-11-28 04:43 | CLAIMED | dsh |  |
| 2026-11-28 04:46 | RUNNING | dsh |  |
| 2026-11-28 04:52 | SUBMITTED | dsh |  |
| 2026-11-28 04:53 | SUBMITTED | dsh |  |
| 上游 r1 审查 | CHANGES_REQUESTED | chatgpt | 见 REVIEW.md，定向补验 |
