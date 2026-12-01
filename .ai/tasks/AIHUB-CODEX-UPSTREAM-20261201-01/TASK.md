---
task_id: AIHUB-CODEX-UPSTREAM-20261201-01
issuer: chatgpt
executor: codex
objective: "在 AI Workflow / AI-Hub 项目中正式赋予 Codex 共同上游技术负责人权限，并将用户完整的项目级需求、协作理念、角色分工、工作流程、GitHub/隐私边界和当前状态交付给 Codex；由 Codex 独立审查并在任务分支内更新必要项目约定。"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
allowed_scope:
  - .ai/tasks/AIHUB-CODEX-UPSTREAM-20261201-01/
  - .ai/PROJECT.md
  - .ai/DECISIONS.md
  - .ai/STATE.md
  - HANDOFF.md
  - README.md
  - AGENTS.md
  - docs/collab/
forbidden_scope:
  - "不得修改 main、合并分支、强推、修改仓库可见性、权限、保护规则或 Secrets"
  - "不得扩大 .ai/upload-scope.txt 全局白名单；本任务只按任务级 allowed_scope 操作"
  - "不得读取、复制或上传私人知识库正文、完整历史聊天、用户记忆原文、Obsidian Vault、会话数据库、凭据、Token、Cookie、密码或 MCP 真实配置"
  - "不得将 Codex 的上游权限解释为用户最终决策权、仓库管理员权限或无限制写权限"
  - "不得创建后台监听、自动唤醒、定时任务或未授权自动化"
  - "不得覆盖其他执行端成果；不得将 AGY-RUNTIME-20261201-01 与本任务混用"
  - "不得静默推翻 .ai/DECISIONS.md 已有 D-01…D-09；若需更新必须追加新决策并解释影响"
  - "不得重复建设 taskctl、github-checkpoint-sync、Skills Registry 或其他已存在能力"
deliverables:
  - ".ai/tasks/AIHUB-CODEX-UPSTREAM-20261201-01/CONTEXT_BRIEF.md：完整脱敏项目背景、用户需求与协作理念（已由上游发布，需先阅读）"
  - ".ai/tasks/AIHUB-CODEX-UPSTREAM-20261201-01/RECEIPT.md：执行回执"
  - ".ai/tasks/AIHUB-CODEX-UPSTREAM-20261201-01/REVIEW.md：Codex 对自身共同上游角色的独立评估与设计理由"
  - "在 allowed_scope 内对 .ai/PROJECT.md、.ai/DECISIONS.md、HANDOFF.md、README.md、AGENTS.md 或 docs/collab/ 做最小必要更新"
  - "实际 Diff、校验/测试证据、artifact SHA、receipt SHA、remote head SHA"
acceptance:
  - "AC-1 阅读并准确复述 CONTEXT_BRIEF.md 的用户目标、最新角色优先级和关键约束；区分用户已决定事项与 Codex 建议"
  - "AC-2 确立 Codex 共同上游权限：可独立研究、质疑、设计、拆分任务、在授权范围内分派豆包、审查交付和形成工程决策建议"
  - "AC-3 明确 ChatGPT 与 Codex 互补且可独立判断：ChatGPT 负责跨对话上下文/用户长期目标/研究引导/独立验收；Codex 负责工程共同上游/主执行/本地环境验证；双方不需机械一致"
  - "AC-4 确认最新执行端优先级：Codex 主执行端；豆包第二执行端；DSH 最后备用；旧文档中的 DSH 主执行描述需在本任务分支内更正"
  - "AC-5 明确用户保留最终决策权；Codex 的上游权限不是管理员权限或无限制写权限"
  - "AC-6 文档权限边界可执行：任务分支、SCOPED_WRITE、CHECKPOINT/NONE、main 禁止自动合并/强推、私密数据不上传"
  - "AC-7 优先复用现有协议、Skills、taskctl、github-checkpoint-sync 和 Skills Registry，不重复建设"
  - "AC-8 只改 allowed_scope 文件，Diff 经审查；提交前检查敏感信息；只推本任务分支并回读 SHA，main 保持不变"
  - "AC-9 给用户一个简洁的 Codex 领取指令；Codex 领取后可直接读取本任务全部上下文，无需用户再搬运长篇需求"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PASS
branch: task/AIHUB-CODEX-UPSTREAM-20261201-01
claimed_by: codex
claimed_at: "2026-12-01T18:56:20+08:00"
artifact_sha: af7ccdf0311c14c5e06ce7344299e4323e61130c
receipt_sha: 3138b5e9b4b84d4d5a2e70b7d89c404b6f1aa39c
remote_head_sha: 3138b5e9b4b84d4d5a2e70b7d89c404b6f1aa39c
head_sha: af7ccdf0311c14c5e06ce7344299e4323e61130c
updated_at: "2026-12-01T19:05:35+08:00"
---




# AIHUB-CODEX-UPSTREAM-20261201-01 — Codex 共同上游权限与项目交接

## 用户明确授权

用户明确要求：
1. 在 AI Workflow 项目中给 Codex 上游权限；
2. 将用户完整的项目需求和思路发送给 Codex。

因此，本任务在指定分支和 allowed_scope 内授予 Codex 共同上游技术负责人（Co-upstream）的项目权限，不只是让 Codex 自行研究“是否应该有权限”。

## 必须先读

.ai/tasks/AIHUB-CODEX-UPSTREAM-20261201-01/CONTEXT_BRIEF.md

该文件是用户项目级需求和思路的完整脱敏交接。它总结用户的目标、AI 关系、角色演化、工作流程、权限边界、证据规则、GitHub 协作和当前项目状态。无需用户再次复制背景。

## 本任务的上游授权范围

Codex 在本项目内可以：
- 独立澄清目标、调查事实、研究技术、挑战假设、比较方案和设计架构；
- 对复杂问题设计最小实验，制定验收标准和回滚方案；
- 编写完整任务书，拆分任务，确定合适执行端；
- 在用户已授权的项目范围内，为豆包创建受控任务分支/任务书并分派常规执行工作；
- 读取相关任务的 TASK / RECEIPT / REVIEW / Diff / 测试证据；
- 独立审查豆包、DSH 或其他执行端交付，提出修订意见；
- 直接承担复杂代码实现、疑难排障、测试和本机真实环境验证；
- 在自己的任务分支中更新项目协作约定、AGENTS 与状态文档；
- 与 ChatGPT 形成独立技术意见，明确指出分歧和证据。

Codex 不可以：
- 替用户决定目标、价值取向、重大风险和根本性架构变更；
- 自动合并 main、强推、修改仓库权限/可见性/保护规则、扩大上传白名单；
- 读取或上传私人知识、凭据、完整聊天、会话数据库或 Obsidian 原始库；
- 把任务级 CHECKPOINT 授权解释为长期常开同步或后台自动化；
- 擅自覆盖其他执行端成果或将其他项目的状态混入本项目。

## 本轮要做的实际更新

请独立审查现有文件：
- .ai/PROJECT.md
- .ai/DECISIONS.md
- .ai/STATE.md
- HANDOFF.md
- README.md

以及项目现有的协议和适配层。只更新确有必要的文档；评估是否新增根目录 AGENTS.md 供 Codex 在本仓库工作时遵循，或在 docs/collab/ 中增加简短角色章程。不要为了“完整”而重复已有协议。

特别注意：当前 main 的项目文档还没有反映 2026-12-01 用户最新的 Codex 主执行端/共同上游决定。旧版 .ai/PROJECT.md 中 ChatGPT 上游、豆包下游、DSH/Codex 并行的描述必须调整为准确的新角色关系。

## 当前活跃工作

Codex 另有任务：
- AGY-RUNTIME-20261201-01
- 分支：task/AGY-RUNTIME-20261201-01
- 该任务是在真实 Windows 故障机上进行 Antigravity 只读诊断。

本任务与 AGY-RUNTIME 是两个独立工作流。不要改动 AGY-RUNTIME 分支或把其本机报告上传到本公开仓库。

## 同步授权

本任务已明确授权：
- 仓库：morerketoko/ai-hub-collaboration
- 分支：task/AIHUB-CODEX-UPSTREAM-20261201-01
- 固定 base：0c803610e3194ab359fa7877750206950064fba0
- 授权：SCOPED_WRITE
- 同步：CHECKPOINT，仅本任务分支。
- 不允许推送 main、合并、强推或更改仓库设置。

请按仓库既有检查点协议执行：核对分支/base、显式路径暂存、precheck、history-scan、push URL 与 fetch URL 一致性、提交后回读远端 SHA。若现有适配层在本机无法访问，明确报告，不要伪造门禁通过。

## 回报要求

按 02-handoff-and-report.md 的结构回报：
1. 任务 ID、环境、分支、base/head SHA；
2. 用户需求理解与角色权限模型；
3. 实际修改文件和 Diff；
4. 验收矩阵 AC-1…AC-9；
5. 测试/校验命令、退出码与证据；
6. 偏离、风险、未决问题；
7. 结论和后续建议。

Codex 可提出更好的设计，但必须区分：
- 用户明确决定；
- 当前仓库已有规则；
- Codex 的建议；
- 仍需用户决定的问题。

本任务目标是让 Codex 真正成为能独立思考和推进工作的共同上游，而不是给它贴一个新标签。请以最小必要变更建立可执行的角色约定。
| 2026-12-01 18:56 | CLAIMED | codex |  |
| 2026-12-01 18:56 | RUNNING | codex |  |
| 2026-12-01 19:05 | SUBMITTED | codex |  |