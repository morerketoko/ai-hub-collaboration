---
task_id: AH-ACT-01
issuer: chatgpt
executor: doubao
objective: "初始化独立私有 AI-Hub Activity 活动收件箱，允许 Agent 不依赖正式 Task ID 上报有价值的自主发现及临时成果，复用现有 GitHub 能力，不削弱正式任务门禁"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/skills-inventory.json"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/38dfe0c7748f80b58f6a3d0264e36af333ab6f05/.ai/tasks/AH-P14-01/TASK.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/1c16719e9225cf0345f200f6113ecb0d3a1b91e4/.ai/tasks/AH-P13-E/TASK.md"
allowed_scope:
  - .ai/tasks/AH-ACT-01/
  - .ai/reports/AH-ACT-01.md
  - .ai/evidence/AH-ACT-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - "既有仓库 main、其他任务分支、正式 taskctl 状态机、原任务记录；不修改 AH-P14-01"
  - "普通聊天正文、私有知识、会话、凭据、真实本机绝对路径、机器标识、未脱敏原始日志/截图；即使活动仓私有也禁止上传"
  - "现有仓库可见性修改、扩大令牌/MCP权限、强推、删除、批量 Skill Apply、安装新服务、付费、定时器、常驻监控"
depends_on: []
deliverables:
  - .ai/tasks/AH-ACT-01/RECEIPT.md
  - .ai/tasks/AH-ACT-01/ACTIVITY-PROTOCOL.md
  - .ai/reports/AH-ACT-01.md
  - .ai/evidence/AH-ACT-01-validation.log
  - "独立 private morerketoko/ai-hub-activity：轻量 README、活动规则、Issues 收件箱、合成探针，固定提交及 issue URL"
acceptance:
  - "AC-1 核实唯一目标仓 private、现有账号及访问权限；如同名存在不得覆盖或改可见性；新仓只初始化专用默认分支 activity-home"
  - "AC-2 无 Task ID 的脱敏活动用 GitHub Issue 创建并回读，获得 Activity ID；复用 gh/MCP，不依赖任务分支或提交 main"
  - "AC-3 正式任务仍用原 taskctl 与 TASK/RECEIPT/REVIEW；活动不冒充验收或执行授权；能通过链接关联正式任务"
  - "AC-4 现有各端实际规则最小增量接入，保持原规则；验证普通聊天不上报、敏感内容不上传、网络失败本地保留、不重复提交"
  - "AC-5 至少一个执行端真实合成探针端到端创建与回读；逐端标注实际可用/未验证，Codex 实际上报优先，不伪造调用"
  - "AC-6 固定私有仓及规则 SHA、探针 issue、部署范围和回滚说明；公开仅脱敏工程证据；原主分支和其他任务不变"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
branch: task/AH-ACT-01
issue: none
claimed_by: doubao
claimed_at: "2026-11-30T17:09:40+08:00"
artifact_sha: 6ff68298677f96aeef6cd7c287788f7b8d958519
receipt_sha: 0dc9d1750ec95626ce4037e7f644fa94a5842984
remote_head_sha: 7e4f68346693892cd22530513e18bc0742d3bd5d
head_sha: 6ff68298677f96aeef6cd7c287788f7b8d958519
updated_at: "2026-11-30T17:48:00+08:00"
---







# AI-Hub Activity v0.1（上游设计与授权）

## 目标与事实

用户明确希望建立活动仓，使 Agent 可以在没有正式任务 ID 的情况下主动上报新问题、技术发现、临时工作及阻塞。实际案例：Codex 在用户直接委托的本地清理工作结束后，因原协议无正式任务 ID 而拒绝上报。该行为符合现有正式任务门禁，但不应妨碍独立活动上报。现有正式协作仓为 public；新的活动收件箱必须 private。上游查询目标活动仓返回 404，不能据此绝对断定不存在；由执行端核实本人账号和实际可见性。连接器没有创建仓库动作，复用已验收的 gh/GitHub Remote 和现有注册表能力；不开发第二套任务管理器。AH-P14-01 目前在执行中，本任务不修改其分支、不将已发生的其他端清理行为冒充该任务的交付。

## 决策与最小实现

1. 新建且仅限明确不存在的 private morerketoko/ai-hub-activity。新空仓初始代码/文档提交使用 activity-home 作默认分支（允许新仓首次初始化，不修改任何既有 main），启用自身 Issues，README 指向已批准的规则。禁止自动公开发布、创建 token、增加访问范围。若已存在，先只读核对内容和规则，兼容时复用；冲突停止。
2. 活动使用 GitHub Issues 作为唯一收件箱：每项获得 Activity ID = ai-hub-activity#<issue number>。标题前缀 [ACTIVITY] [codex|dsh|doubao|chatgpt] [类型]，不依赖自定义标签，不需要 taskctl claim/start/submit，不建 activity 分支，不为每次报告 git commit。现有官方 gh issue create / view / list 或已连接 GitHub Remote/MCP 即可；先验证目标仓私有、账号权限、准确 repo 名，再发送。Issue 正文有固定精简字段。必要时同一 issue 评论补充，重复发现优先关联，避免反复创建。
3. 活动类别：discovery（发现）、incident（故障/风险）、completion（临时成果）、proposal（改进建议）、blocker（阻塞）。严重性 high/normal/low 仅用于上游筛选，不赋予执行权限。
4. 最小正文：reporter（逻辑端）、type、severity、observed_at（带时区）、summary、facts/observed（亲眼/实测）、inference（推断或 unknown）、actions_already_taken（实际已完成的用户授权动作）、evidence_summary（脱敏统计或固定允许的工程链接）、next_suggestion（可空）、related_task（可空，不自称交付）、privacy=redacted。使用稳定 event_key（本地生成并保留一次，重试复用；搜索最近同 key 或已知 issue number 防重），无需上传原始证据。
5. 明确用户的常驻授权：有价值的技术发现、风险、阻塞，以及用户明确要求上报的临时成果，可以在无 Task ID 时向这个唯一 private 收件箱提交最小脱敏摘要，无需每次再问。普通聊天、常规动作流水、普通学习/私人信息不自动上报；普通任务只有实际出现值得上游关注的工程发现时才可按上述最小范围上报。不得上传原始对话、源码私密内容、账号信息、真实绝对路径、Cookie、密钥、私人知识、附件、截图。不能安全脱敏就仅本地记录并告知用户，不改权限。没有网络或权限，保留本地脱敏草稿并明确未上报；不得另投公开仓或自动轮询。
6. 活动上报不是新任务授权，不允许以 Activity ID 领取、修改、验收正式任务，不把已有任务交付改投活动仓。已有正式任务仍按原协议交付；发现与任务无关可单列 Activity 并链接相关任务。Agent 可以提出下一步，但未经授权不自行扩大执行范围。上游按需读取 open issues 进行归档、建议、关联已有任务或发新 Task ID。只有需要后续执行才升级为正式任务，避免每个发现都新增任务。已处理 issue 可以正常关闭并写明原因/正式任务链接；发现端不能替上游验收正式任务。
7. 上游日报/周报未来可按现有授权读取此仓活动，不新建自动化、不修改现有定时任务；先完成手工/按需读取闭环。

## 接入与验证

执行端先核对现有本机实际生效的 AI-Hub 规则入口及 registry。优先复用既有共享规则引用，新增独立 activity-report 规则文档或在已存在 AI-Hub 区块追加简短入口，保留原有 Task ID 门禁与所有非协作规则；不修改 taskctl、共享执行脚本或其他项目资产。用户本轮授权仅限该活动上报规则的可逆最小接入：备份原规则、精确追加、验证内容、可恢复；不得覆盖其他端已有修改或正在使用的配置。若实际加载方式要求另一端自己接入，由该端按活动规则领取/验证，不能伪称批量生效。当前 DSH 正执行其他任务，禁止干扰它；待空闲再由用户正常调用验证。不得为接入而改变沙箱、登录方式、MCP 权限或提供全访问。

真实测试：先由豆包用合成无私人信息活动创建 Issue 并立即回读，验证无 Task ID、私有目标与字段、重复重试不产生第二条；明确标记 TEST 并在完成后关闭探针 issue（保留历史）。再验证真实 Codex 新会话能在现有默认权限下识别活动规则与目标，用户明确要求上报一个最小安全活动时可成功回读，不能模拟 Codex。没有可用入口/许可就标 PARTIAL 并提供最短调用语句；其他端同理。截图中的清理结果是 Codex 自报，并非上游独立验证；不代 Codex 伪造真实活动，可由 Codex 自己上报脱敏摘要（约 889 MB 清理、约 310 MB 占用中留置、保护用户数据），明确来源、实际未知、与 AH-P14-01 仅主题相关，不登记为该任务成果。禁止上传截图或具体本机路径、文件名清单；不在本任务进行任何清理、迁移。

## 交付

按原 CHECKPOINT 协议领取、回读、提交报告与回执。只提交脱敏设计/规则与结果统计到公共任务分支；私有活动内容留在活动仓；公开记录可以包含仓库及合成探针链接、固定 SHA，不复制私人 Issue 内容。复用原 precheck/history-scan、白名单和唯一远端门禁；非快进停，不强推。明确两个仓的权限、实际端口、未验证事项、最小回滚（撤销新追加规则，停止活动发送；不删除仓/历史）。如发现连接器无法读取新私有仓，记录真实 404/权限状态，不自动扩权。完成即停止，不开发 Dashboard、数据库、消息队列、额外 bot 或新自动化。
| 2026-11-30 16:35 | CLAIMED | doubao |  |
| 2026-11-30 16:35 | RUNNING | doubao |  |
| 2026-11-30 16:40 | SUBMITTED | doubao |  |
| 2026-11-30 16:49 | CHANGES_REQUESTED | chatgpt | R1：锁定私有目标、修复路径脱敏与草稿留存门禁 |
| 2026-11-30 17:09 | RUNNING | doubao | R1 rework start |
| 2026-11-30 17:13 | SUBMITTED | doubao |  |