---
task_id: AH-CO-PLAN-20261204-01
issuer: user
executor: chatgpt
planner: chatgpt
reviewer: codex
objective: "将 AI-Hub 协作模式升级为 ChatGPT 与 Codex 共同规划、Codex 可在授权范围内动态修订计划并与 ChatGPT 持续协商"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - https://github.com/morerketoko/ai-hub-collaboration/blob/0c803610e3194ab359fa7877750206950064fba0/.ai/PROJECT.md
  - https://github.com/morerketoko/ai-hub-collaboration/blob/14fb004eb517faeba88843afd4a5562e72fff905/docs/collab/COLLAB_PROTOCOL_v1.2.md
  - https://github.com/morerketoko/ai-hub-collaboration/blob/af7ccdf0311c14c5e06ce7344299e4323e61130c/.ai/tasks/AIHUB-CODEX-UPSTREAM-20261201-01/REVIEW.md
allowed_scope:
  - .ai/tasks/AH-CO-PLAN-20261204-01/
  - .ai/PROJECT.md
  - .ai/DECISIONS.md
  - README.md
  - HANDOFF.md
  - docs/collab/
forbidden_scope:
  - "main、其他任务分支、自动合并、强推、仓库可见性/权限/保护规则/Secrets"
  - "私人 Obsidian 笔记正文、私人聊天、用户记忆原文、会话数据库、凭据、Token、Cookie、本机敏感路径"
  - "扩大全局上传白名单、改变私有知识数据流向、创建后台监控或新定时任务"
  - "改变用户最终决策权、既有任务 issuer/executor/claimed_by 或历史授权"
depends_on: []
deliverables:
  - docs/collab/COLLAB_PROTOCOL_v1.3.md
  - docs/collab/templates/PLAN.md
  - docs/collab/CHANGELOG.md
  - .ai/PROJECT.md
  - .ai/DECISIONS.md
  - README.md
  - HANDOFF.md
  - .ai/tasks/AH-CO-PLAN-20261204-01/RECEIPT.md
acceptance:
  - "AC-1 明确 ChatGPT 与 Codex 为共同规划端；Codex 同时承担工程主执行与授权范围内的计划修订"
  - "AC-2 增加 planner、reviewer、planning_mode 字段及兼容规则，旧任务不被追溯改变"
  - "AC-3 明确 Codex 可自主调整任务内顺序、拆分、工具、实验与低风险可逆实现路径，并通过 PLAN.md 留证报告"
  - "AC-4 明确目标、授权范围、隐私/数据流向、预算、验收标准和重大风险变化须正式 CHANGE_REQUEST"
  - "AC-5 明确 ChatGPT 可独立接受、质疑、提出替代方案并与 Codex 持续讨论；不同意见可并列保留"
  - "AC-6 更新项目角色、决策记录、README 与当前 HANDOFF；不修改 main 或其他任务分支"
  - "AC-7 复用现有检查点协议和 Skills，不建设重复系统；远端任务分支提交并回读"
sync_mode: CHECKPOINT
planning_mode: COLLABORATIVE
status: SUBMITTED
result: PASS
branch: task/AH-CO-PLAN-20261204-01
issue: none
artifact_sha: 32105afac878ed38ac54783fe0c2404d550d054d
receipt_sha: ac98c6920f818c12472f0e9cc2690b90fa96e404
remote_head_sha: ac98c6920f818c12472f0e9cc2690b90fa96e404
receipt_sha: ac98c6920f818c12472f0e9cc2690b90fa96e404
remote_head_sha: ac98c6920f818c12472f0e9cc2690b90fa96e404
head_sha: 32105afac878ed38ac54783fe0c2404d550d054d
updated_at: "2026-12-04T15:28:00+08:00"
---

# AI-Hub 协作模式升级

用户明确授权本轮将协作模式和协议写入 AI-Hub 远端任务分支。Codex 从“仅执行端”升级为“工程共同规划端 + 主执行端”；ChatGPT 保留跨对话研究引导、方案讨论与独立验收职责；用户保留最终决策权。

本任务基于 main 固定提交 0c803610e3194ab359fa7877750206950064fba0 建立独立分支。所有修改限于 allowed_scope，未改 main、未合并、未强推、未扩大数据权限。

旧的 AIHUB-CODEX-UPSTREAM-20261201-01 是先前 Codex 共同上游设计提案，本轮依据用户 2026-12-04 的明确要求，将动态计划修订与 ChatGPT 协商回路正式纳入 v1.3。
