---
task_id: AH-P13-B
issuer: chatgpt
executor: doubao
objective: "豆包历史工程经验与本地环境决策增量共享"
base_commit: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/phase1/MEMORY_INTEGRATION.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/phase1/SKILLS_COMPATIBILITY.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/40910e83e346b8144269e2c2ae3db28c106374a7/.ai/reports/AH-P12-D.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/a0ea15a9aeb0a80b7b9ce6e5c5dcee42ce110654/.ai/reports/AH-SR-01.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5fccfba00d679ec0d019131f2718e710b3645c58/.ai/reports/AH-SR-02.md"
allowed_scope:
  - .ai/tasks/AH-P13-B/
  - .ai/reports/AH-P13-B.md
  - .ai/evidence/AH-P13-B-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - "main、其他任务分支及他端未提交成果"
  - "凭据、私人聊天全文、未授权会话数据库及私人知识"
  - "覆盖现有配置、批量分发技能、安装依赖、后台任务、改仓库可见性"
depends_on: []
deliverables:
  - .ai/tasks/AH-P13-B/RECEIPT.md
  - .ai/reports/AH-P13-B.md
  - .ai/evidence/AH-P13-B-validation.log
  - .ai/tasks/AH-P13-B/incremental-proposal.md
acceptance:
  - "AC-1 审计现有 memory 分册及本机获准的历史归档入口，不读取未授权会话库"
  - "AC-2 提取少量高价值工程决策、失败教训、环境兼容与操作流程，去重并按来源分级"
  - "AC-3 与现有 memory/INDEX、DECISIONS、LESSONS_LEARNED、PROJECT_INDEX 对照，输出增量提案而非第二真源"
  - "AC-4 核对现有 Skills Registry 与 AH-SR-02，识别可迁移给 Codex 的安全能力与冲突"
  - "AC-5 提供可接手工作摘要模板及至少一个脱敏历史案例"
  - "AC-6 公开材料人工复查及 precheck/history-scan 零违规，私人内容仅本地待授权"
  - "AC-7 远程回读、无原始聊天上传、无配置覆盖、无 main 改动"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-P13-B
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T14:48:44+08:00"
artifact_sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
receipt_sha: b7f18d6fdc0a64aba50a3ceab350b9a1aff54b59
remote_head_sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
head_sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
updated_at: "2026-11-28T15:16:46+08:00"
---






# AH-P13-B · 豆包历史工程经验与本地环境决策增量共享

## 授权与基线
用户明确批准 AH-P13 三端独立接入、可迁移技能复用、脱敏重要工程聊天经验索引、备用接手演练与对应任务分支 CHECKPOINT 推送。仅 Codex A 获准对自身全局 AGENTS 做保留原文的最小追加；其他本机资产只读，隔离测试临时文件除外。远端写入严格限 allowed_scope；禁止私人内容及凭据、覆盖已有配置、改 main、扩大权限、安装软件、自动调度或自动迁移。已批准 v1.2 基线 534a9a024360ebd6c9bf5dc6e8651ca65d46270c，后续 P12-D/SR-01/SR-02 固定报告仅参考（尚未正式验收），不冒充 ACCEPTED。三任务独立并行，无未批准硬依赖；上游另行汇总，不创建第二注册表/共享记忆真源。索引是分支局部投影，任务发现以远端 task/<id> 为准。若现场规则不符，报告阻塞，不擅改协议。

## 执行
只读侦察现有本地 AI-Hub memory/INDEX.md、DECISIONS.md、LESSONS_LEARNED.md、ENVIRONMENT.md、PROJECT_INDEX.md、projects/ 等与已存在的聊天导出机制（包括用户此前自行完善的笔记交付机制，但不启动新同步）。仅使用当前会话可访问的、用户允许共享的工程聊天片段或现有已批准的技术摘要；不破解、迁移或全量导出聊天数据库，不读私人日记/账号/凭据/真实学习笔记。无访问能力就标 BLOCKED 并优先使用已有公开任务和已授权本地摘要。dsh-chrono-archive 经上游远程核实是 UI 主题项目，不是聊天归档，不要误用。

优先主题：Windows 环境与 Git 安全、Obsidian 单向交付及 AHEAD_LIMIT 风险、技能同步冲突、已完成的 AI-Hub 协作检查点；按重要性精选最多 12 条，不追求全量。每条含稳定 ID、主题、工程问题、已经验证的原因/正确做法、未证实事项、适用版本、失效条件、证据等级、来源日期和获准的公开固定 SHA；私有来源只用匿名本地索引，不上传可识别聊天 ID、个人路径或原文。明确区分用户确认、执行端自报、上游验收、推测，证据不足不写成事实。已有同义内容仅引用或提出追加差异，不覆盖现有 memory 分册，本轮输出独立增量提案供上游审核，不创建另一套永久记忆库。

复核 AH-SR-02 可迁移技能与实际 registry 版本，尤其 checkpoint、precheck、history-scan、PowerShell BOM/5.1/7 兼容、笔记交付的安全边界；只读记录，不运行分发 Apply、不安装、不修改现有上传脚本。交付一个真实历史工程接手案例（脱敏）和接手摘要模板，包含固定成果、剩余工作、阻塞、未提交内容处理、权限与原执行端停止确认；不实际领取他端任务。涉及私人上下文只在本机形成待批准清单，不提交公开仓，不自动导出私有仓。

## 安全与验收
先查已有本地规范和实际工作区状态，使用独立 clone/worktree，不触碰他端未提交修改。fetch/push URL 一致且唯一、目标公开仓、白名单、precheck 与 history-scan 必须通过；检查所有待推历史，人工复核脱敏工程摘要，不仅靠正则。不得上传真实私人路径、聊天原文、密钥、私人 Skill 正文、私有来源链接。敏感内容仅留本机，待单独授权。CHECKPOINT 领取必须与远端 HEAD 一致，先推领取并回读确认，再 RUNNING；冲突或非快进立即停，不强推。沿用 v1.2 三 SHA 和回执，真实命令、退出码、证据范围及 PASS/PARTIAL/FAIL/BLOCKED；全新会话或真实测试无法完成时明确 PARTIAL，不伪造。交付后置 SUBMITTED，等待 ChatGPT 审查，不自验收。禁止自动合并 main。报告前后对现有配置、共享主副本、main 做非敏感状态比对。
| 2026-11-28 14:48 | CLAIMED | doubao |  |
| 2026-11-28 14:49 | RUNNING | doubao |  |
| 2026-11-28 14:53 | SUBMITTED | doubao |  |

| 上游审查 | CHANGES_REQUESTED | chatgpt | PARTIAL；见 REVIEW.md；保留原始回执 |
| 2026-11-28 15:12 | RUNNING | doubao |  |
| 2026-11-28 15:16 | SUBMITTED | doubao |  |

| 上游审查 | ACCEPTED | chatgpt | PARTIAL；见 REVIEW-R2.md；原回执保留 |
