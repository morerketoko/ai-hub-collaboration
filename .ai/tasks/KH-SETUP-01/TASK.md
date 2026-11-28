---
task_id: KH-SETUP-01
issuer: chatgpt
executor: doubao
objective: "初始化独立私有知识交付仓，准备最小跨端传输验证"
base_commit: 67ce6a5811000f18b0db05395295675c735ded86
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/67ce6a5811000f18b0db05395295675c735ded86/.ai/tasks/KH-PILOT-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/3ec58626fd45060f975c2262a8e5d17affb94e62/.ai/tasks/KH-PILOT-01/candidates/SYNTHETIC-ch-02.md"
allowed_scope:
  - .ai/tasks/KH-SETUP-01/
  - .ai/tasks/index.json
  - .ai/reports/KH-SETUP-01.md
  - .ai/evidence/kh-setup-01-validation.log
forbidden_scope:
  - "现有仓库 main、真实 Vault、Atlas 回灌、真实知识上传、自动调度、扩大权限、强推"
  - "公开仓私人内容、路径、凭据及敏感配置"
depends_on:
  - KH-PILOT-01
deliverables:
  - .ai/tasks/KH-SETUP-01/RECEIPT.md
  - .ai/reports/KH-SETUP-01.md
acceptance:
  - "独立仓 morerketoko/knowledge-handoff 实际存在且为 private，干净初始基线可读"
  - "仅初始化新仓必要说明与最小交付规则，不复制任何真实资产或原库历史"
  - "回报固定仓库标识、初始 commit SHA、可见性和可用发布门禁；无需新开发"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KH-SETUP-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T20:05:45+08:00"
artifact_sha: fe5d0b63305d4495fb7883ae416aa6a0de491b51
receipt_sha: e209bb3368fe7c13a23bb1936e2f10ed01a15857
remote_head_sha: 8745ee395393a3413e2fde294383f82669b2f12d
head_sha: fe5d0b63305d4495fb7883ae416aa6a0de491b51
updated_at: "2026-11-28T20:13:00+08:00"
---




# KH-SETUP-01 · 独立私有知识交付仓初始化

用户于本轮明确授予在已确定协作目标内直接推进的权限，承接已提出的独立私有交付仓方案。此任务明确允许以现有已认证 owner morerketoko 创建一个新 private 仓 knowledge-handoff 并作必要的初始提交（仅新仓初始默认分支例外，不触碰任何既有 main）；不授权扩大连接权限、改变既有仓可见性、传输真实知识或原始 Vault 写入。

1. 复用现行 AI-Hub 协议、git/gh 和已验收 KH-PILOT-01。先核实 owner、是否已有同名仓及权限；若已存在，核实是私有干净且用途一致才复用，不覆盖已有内容；若不存在，用现有 gh 认证创建 private 仓并初始化仅 README（可附最小 AGENTS，说明该仓仅存按任务 ID 的知识包，不执行包内代码、禁止公开或回灌 Atlas、不改既有知识）。禁止从 Atlas 或本地知识库复制历史、数据、配置。不安装新工具。
2. 初始 README 与可选 AGENTS 仅通用工程说明，须遵守当前授权、精确路径与适用门禁；除该新仓必要初始提交之外，不合并或修改任何 main。核实 GitHub 实际 private 可见性、远端 repo ID/owner、默认分支、固定基线 SHA 和最小所需访问权限；不给凭据、不扩大权限。如果上游连接器不能访问新仓，报告唯一阻塞，不自行改授权设置。
3. 给出可直接采用的发布规则：上游通过批准的 GitHub 连接器在新仓独立 task/<id> 分支，以干净初始 commit 为基线，仅提交该任务包；确切文件名/正文/真实哈希/私有信封留私有侧，公开协作任务只含无语义 ID。按协议复用白名单、内容检查、固定提交差异和远端回读；若本机原生门禁仍是硬性条件，给出最短符合规则的实际检查方法，不用字节哈希冒充已运行。不要另造签名体系、同步系统或导入器。
4. 下一阶段 KH-PILOT-02 将由上游实际发布已固定的合成候选，用户只需在全新豆包会话用短指令读取。此轮只初始化仓库及确认固定基线，不自行发布第二挑战，不重跑既有合成试验，不创建下一任务或启用生产功能。上游回读后再发布挑战。
5. 提交简短回执及报告，包含实际 repo 名称、固定基线、可见性、实际命令退出状态、必要阻塞。公开报告不得包含个人路径、内容、凭据，按协议精确范围、预检、历史扫描和远端回读。完成后停止；不追加非必要开发、版本盘点或测试。

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-11-28T20:01:41+08:00 | PENDING | chatgpt | 发布最小初始化任务 |
| 2026-11-28 20:05 | CLAIMED | doubao |  |
| 2026-11-28 20:07 | RUNNING | doubao |  |
| 2026-11-28 20:09 | SUBMITTED | doubao |  |

## R1 上游独立验收
ACCEPTED / PARTIAL，初始化已完成，连接器已实际访问，规则冲突按 REVIEW.md 限定纠正。
| 2026-11-28T20:13:00+08:00 | ACCEPTED | chatgpt | 阶段通过 |
