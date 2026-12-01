---
task_id: AH-P13-A
issuer: chatgpt
executor: codex
objective: "Codex 常驻协作接入与备用接手验证"
base_commit: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/phase1/MEMORY_INTEGRATION.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/phase1/SKILLS_COMPATIBILITY.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/40910e83e346b8144269e2c2ae3db28c106374a7/.ai/reports/AH-P12-D.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/a0ea15a9aeb0a80b7b9ce6e5c5dcee42ce110654/.ai/reports/AH-SR-01.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5fccfba00d679ec0d019131f2718e710b3645c58/.ai/reports/AH-SR-02.md"
allowed_scope:
  - .ai/tasks/AH-P13-A/
  - .ai/reports/AH-P13-A.md
  - .ai/evidence/AH-P13-A-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - "main、其他任务分支及他端未提交成果"
  - "凭据、私人聊天全文、未授权会话数据库及私人知识"
  - "覆盖现有配置、批量分发技能、安装依赖、后台任务、改仓库可见性"
depends_on: []
deliverables:
  - .ai/tasks/AH-P13-A/RECEIPT.md
  - .ai/reports/AH-P13-A.md
  - .ai/evidence/AH-P13-A-validation.log
  - .ai/tasks/AH-P13-A/incremental-proposal.md
acceptance:
  - "AC-1 确认当前 Codex 实际宿主、登录方式、CODEX_HOME、全局及项目 AGENTS 加载优先级，禁止读取凭据正文"
  - "AC-2 保留全部原规则，仅经冲突检查追加可识别 AI-Hub 区块，备份及精确回滚"
  - "AC-3 盘点实际 Skills、注册表漂移及平台能力；复用现有脚本而非新建同步器"
  - "AC-4 验证 taskctl/checkpoint-sync 在当前宿主实际可用，执行真实远程领取与回读"
  - "AC-5 全新会话仅提供任务 ID，验证实际加载常驻规则与按需定位；普通任务不上传"
  - "AC-6 隔离演练备用接手：固定交付 SHA、原执行端停止写入、独立工作区、授权、无重复副作用"
  - "AC-7 负面验证错误角色、过期基线、并发领取、非快进、敏感历史、URL 不一致均安全停止"
  - "AC-8 脱敏交付、无覆盖、无 main 变更，实际测试证据和回滚说明"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
branch: task/AH-P13-A
issue: none
supersedes: 
claimed_by: codex
claimed_at: "2026-11-28T15:04:31+08:00"
artifact_sha: b46498901303d8cfd5662c1f0f88d90c53fce62a
receipt_sha: 000ee458376fa8840d3728ade410303017163b84
remote_head_sha: 000ee458376fa8840d3728ade410303017163b84
head_sha: b46498901303d8cfd5662c1f0f88d90c53fce62a
updated_at: "2026-12-01T19:01:53+08:00"
---






# AH-P13-A · Codex 常驻协作接入与备用接手验证

## 授权与基线
用户明确批准 AH-P13 三端独立接入、可迁移技能复用、脱敏重要工程聊天经验索引、备用接手演练与对应任务分支 CHECKPOINT 推送。仅 Codex A 获准对自身全局 AGENTS 做保留原文的最小追加；其他本机资产只读，隔离测试临时文件除外。远端写入严格限 allowed_scope；禁止私人内容及凭据、覆盖已有配置、改 main、扩大权限、安装软件、自动调度或自动迁移。已批准 v1.2 基线 534a9a024360ebd6c9bf5dc6e8651ca65d46270c，后续 P12-D/SR-01/SR-02 固定报告仅参考（尚未正式验收），不冒充 ACCEPTED。三任务独立并行，无未批准硬依赖；上游另行汇总，不创建第二注册表/共享记忆真源。索引是分支局部投影，任务发现以远端 task/<id> 为准。若现场规则不符，报告阻塞，不擅改协议。

## 执行
先查现有本地 AI-Hub memory/INDEX.md、AI_WORKFLOW.md、DECISIONS.md、skills/_registry.json、Sync-Skills.ps1 及已批准协议，按实际路径确认；不得将历史报告中路径或数量当作当前事实。确认 Codex CLI/desktop/第三方包装器实际生效的宿主与配置层级，仅检查 auth 文件存在性，不读取内容，不切登录或模型。允许对实际生效的用户级 AGENTS.md 做有备份的最小追加（用户已批准常驻规则接入），不覆盖原段落、项目规则或其他执行端配置；若同名区块存在，先比对冲突，不能安全追加则提交差异提案。新规则：显式任务 ID/跨端请求才进入协作，普通任务不上传；读取远端 task 分支、批准协议及固定 SHA；指定 executor=codex 且远端领取确认才可运行；按需读 registry 和 memory；只做授权范围；三 SHA、标准回执、非快进停止、不自验收。备份仅本机，远端只交脱敏新增段与哈希证明。验证新会话真实触发，不能启动新会话则 PARTIAL，不模拟宣称通过。

盘点 Codex 的用户级、项目级、平台插件 skills 及实际会话可见性，复用 AH-SR-01/02 的字段口径（声明、可见、实跑、依赖），只读核对 21/23 条 registry 版本差异及同名优先级；执行 Sync-Skills.ps1 -Check/dry-run 前先确认无写副作用，不执行全量 -Apply。优先直接从 Hub 调用已有 github-checkpoint-sync 与 taskctl；只在隔离合成工作区验证可迁移技能（至少检查点及一个安全文件测试），无须迁移已原生具备的能力，缺依赖不装、同名不替换、平台专有不搬。若确需新增缺失技能到实际宿主，先给单项计划与冲突证据，另行批准；此轮允许使用现有主副本，不授权批量安装。

接手演练用合成任务及本地隔离 bare remote（不创建真实他端任务、不冒充他端）。实际交付任务本身验证 codex 角色远程 claim、推送回读及提交。设计接手以新任务 ID 及 supersedes/固定原成果 SHA 为优先，不把已 ACCEPTED 任务重开，不更改正在执行的 executor 或 claimed_by；原端停止并保存已完成、未提交、失败、预算、权限、副作用操作 ID、剩余步骤，上游批准才可接手，无法确认原端停写则 BLOCKED。未知副作用先核验，不重复写；演练原端部分成功与中断、双 clone 同时领取、失败方零业务执行、非快进、身份错误、dry-run 零写、普通非协作任务不上传。若 taskctl 现有角色不支持 codex 或冲突，提交最小兼容差异与回归提案，不修改共享主脚本或协议。

## 安全与验收
先查已有本地规范和实际工作区状态，使用独立 clone/worktree，不触碰他端未提交修改。fetch/push URL 一致且唯一、目标公开仓、白名单、precheck 与 history-scan 必须通过；检查所有待推历史，人工复核脱敏工程摘要，不仅靠正则。不得上传真实私人路径、聊天原文、密钥、私人 Skill 正文、私有来源链接。敏感内容仅留本机，待单独授权。CHECKPOINT 领取必须与远端 HEAD 一致，先推领取并回读确认，再 RUNNING；冲突或非快进立即停，不强推。沿用 v1.2 三 SHA 和回执，真实命令、退出码、证据范围及 PASS/PARTIAL/FAIL/BLOCKED；全新会话或真实测试无法完成时明确 PARTIAL，不伪造。交付后置 SUBMITTED，等待 ChatGPT 审查，不自验收。禁止自动合并 main。报告前后对现有配置、共享主副本、main 做非敏感状态比对。
| 2026-11-28 15:04 | CLAIMED | codex |  |
| 2026-11-28 15:05 | RUNNING | codex |  |
| 2026-11-28 15:15 | SUBMITTED | codex |  |

| 上游审查 | CHANGES_REQUESTED | chatgpt | PARTIAL；见 REVIEW.md；原回执保留 |
| 2026-11-30 22:27 | RUNNING | codex |  |
| 2026-12-01 19:01 | SUBMITTED | codex |  |