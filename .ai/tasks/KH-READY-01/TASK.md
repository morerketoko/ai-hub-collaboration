---
task_id: KH-READY-01
issuer: chatgpt
executor: doubao
objective: "一次新会话复验及首次真实知识交付使用准备，不再开发传输工具"
base_commit: 3992c57d7b31880b8d6d91f1e1c43f7e6d953cdd
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/3992c57d7b31880b8d6d91f1e1c43f7e6d953cdd/.ai/tasks/KH-PILOT-02/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/ef4fd6f75e67c9a08abbf35daede6ce7baea844c/.ai/tasks/KH-PILOT-02/PUBLISH-RECORD.json"
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
allowed_scope:
  - .ai/tasks/KH-READY-01/
  - .ai/tasks/index.json
  - .ai/reports/KH-READY-01.md
forbidden_scope:
  - "所有现有 main、其他任务分支、真实知识传输、真实 Vault 或 KG 写入、反向导入、权限扩大、生产自动调度、强推"
depends_on:
  - KH-PILOT-02
deliverables:
  - .ai/tasks/KH-READY-01/RECEIPT.md
acceptance:
  - "全新真实豆包会话仅凭当前任务 ID 获取既有固定合成包，退出0，哈希一致"
  - "独立私有规则候选固定提交，解决真实上游新产出与干净基线冲突；只读核对已有正常本地笔记新增入口"
  - "简短回执记录固定 SHA、实际结果和唯一阻塞，不再开发或重跑其他测试"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KH-READY-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T20:48:40+08:00"
artifact_sha: 424284290cdc204770c40809e45a5e123d001979
receipt_sha: b65976de5770a007d4b75b5b6f99521e138921d4
remote_head_sha: b67e30d822c755f18bd457884ca5f43072f9b874
head_sha: 424284290cdc204770c40809e45a5e123d001979
updated_at: "2026-11-28T20:54:29+08:00"
---




# KH-READY-01 · 使用准备（一次性收尾）

现有会话已实际证明 ChatGPT → private GitHub → 豆包 传输成功，KH-PILOT-02 阶段 ACCEPTED/PARTIAL，不再返工。用户希望进入真实使用，默认授权范围内进行以下最小修订；不需要新工具、签名框架、测试矩阵或全量盘点。

1. 必须在全新豆包会话仅凭本任务 ID 定位任务，诚实注明是否全新会话。按既有协议 claim 后推送回读，复用已通过的只读脚本与固定 PUBLISH-RECORD，从本任务分支工作副本运行：
pwsh .ai/tasks/KH-PILOT-01/tools/kh-read.ps1 -TaskId KH-PILOT-02 -Record .ai/tasks/KH-PILOT-02/PUBLISH-RECORD.json
先确认继承的记录与 KH-PILOT-02 上游发布版本一致、私有分支头 3e1fe0eac9fec28d7d79f60b58939fefc3e54306。预期正文1183B、信封1269B、完整哈希与记录一致、ALLOW|OK、exit 0。不要重新 claim 已 ACCEPTED 的旧任务，不写任何 Vault。若不是新会话，继续如实标记，不能冒充。

2. 私有交付仓 morerketoko/knowledge-handoff（repo id 1475537066）main 25f0139526b94e0bd9b4fc548ddde6d2a8f8f327 的 README/AGENTS 存在建仓误设：禁止真实知识正文、强制 orphan，与用户授权的上游新产出私有交付和已批准的干净初始基线冲突。用户默认授权内，本任务专项授权仅在该新私有仓独立 task/KH-READY-01 分支从固定初始基线制作 README/AGENTS 两文件的最小规则修订候选，**不改 main、不上传真实包、不改现有历史、不改权限**。候选仅修正以下口径：
- 允许经任务授权的上游新整理/创作的私有 Markdown/JSON 知识包；禁止复制原库镜像、原始日记/凭据/个人路径等未经授权资料。真实正文、真实文件名、哈希及信封全部留私有侧；公开任务仅有无语义 ID。
- 允许从经批准的干净规则基线创建 task/<id> 分支（无需 orphan，不继承其他任务知识包），仅写本任务 packages/<id>/；规则基线候选仅此次允许改两份说明。现有 main 不改，以固定审查通过的规则分支提交作为后续任务基线的方案待上游验收。
- 领取只读；独立获准的普通本地笔记 Skill 可在明确目标下新增笔记，不等同从 Atlas 镜像反向回灌；不覆盖删除既有文件、不触 KG 历史或调度。
- 保留私有身份/精确路径/内容检查/固定 commit 与字节哈希/回读，不要求网页端伪造本机原生门禁。按适用协议执行实际本机门禁并提供固定证据。
这一步使用既有工具及现行门禁，返回候选固定 commit 与仅两文件 diff；上游验收前不是正式规则，禁止自行使用真实包。

3. 只读核实已有本地 Obsidian 笔记制作 Skill 和实际本地规则：能否独立于 Atlas 在用户授权的目标内新增笔记、关联检索和回读。仅回报实际已有入口、是否支持、一个最小使用方式及真实阻塞；KG 可选，禁止新开发或试写真实源库。公开回执不含私人路径、题目、知识正文或真实包标识。

4. 简短回执包含实际新会话事实、合成包核验结果、私有规则候选 commit、现有笔记入口是否可用、阻塞。按现行协议检查并同步本任务分支。无其他工作，完成即停止。上游回读验收后在获准私有规则基线上发布首个真实知识包，后续正常本地入库仅在独立授权和实际规则允许时执行；本次不触真实资产。
| 2026-11-28 20:48 | CLAIMED | doubao |  |
| 2026-11-28 20:51 | RUNNING | doubao |  |
| 2026-11-28 20:52 | SUBMITTED | doubao |  |

## R1 上游验收
ACCEPTED / PARTIAL；私有规则基线获准，现有会话传输可用，新会话留作已知局限，正式转入使用。详见 REVIEW.md。
| 2026-11-28T20:54:29+08:00 | ACCEPTED | chatgpt | 结束使用准备 |
