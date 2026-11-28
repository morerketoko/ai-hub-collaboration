---
task_id: AH-SR-01
issuer: chatgpt
executor: dsh
objective: "DSH 实际生效 Skills 只读盘点"
base_commit: e63ff185dcf3d8022c97e4a370170a233431ac31
context_refs:
  - docs/phase1/SKILLS_COMPATIBILITY.md
  - docs/collab/CAPABILITY_MATRIX.md
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
allowed_scope:
  - .ai/tasks/AH-SR-01/
  - .ai/reports/AH-SR-01.md
  - .ai/evidence/AH-SR-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "私人配置、凭据、真实绝对路径、私有技能正文、会话及知识资产"
  - "修改已安装 Skill、分发、安装依赖、启用调度"
depends_on: []
deliverables:
  - .ai/reports/AH-SR-01.md
  - .ai/tasks/AH-SR-01/RECEIPT.md
  - .ai/tasks/AH-SR-01/skills-inventory.json
  - .ai/evidence/AH-SR-01-validation.log
acceptance:
  - "AC-1 核实实际加载机制及技能来源，区分已安装、实际可见、已验证可运行、缺依赖和未知"
  - "AC-2 复用现有 _registry.json、Sync-Skills.ps1 及历史兼容性报告，不创建第二个技能真源"
  - "AC-3 按稳定 ID 输出名称、简述、适用端、触发条件、输入输出、版本或哈希、依赖、状态、验证时间和证据"
  - "AC-4 同名不同版、共享来源、平台专有及重复能力明确映射，不自动覆盖或分发"
  - "AC-5 公开仅脱敏摘要；私人定义、路径、配置、凭据、历史会话和专有平台正文不上传"
  - "AC-6 按需查阅入口及增量更新机制，默认不启用定时任务"
  - "AC-7 独立分支回读、固定 SHA、无新增 Skill 或本地安装、main 不变"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PASS
branch: task/AH-SR-01
issue: none
supersedes: 
claimed_by: dsh
claimed_at: "2026-11-28T04:28:44+08:00"
artifact_sha: 4024186d980d51fe01cbed6f5f10bccf0144dd96
receipt_sha: 7416ab8355fe9f977424e1344ef401f2fc727c19
remote_head_sha: ec6f543fc2026b432f97fae8f8cbc1c04757b78c
head_sha: 4024186d980d51fe01cbed6f5f10bccf0144dd96
updated_at: "2026-11-29T00:27:01+08:00"
---




# AH-SR-01 · DSH 实际生效 Skills 只读盘点

## 授权
用户要求建立统一 Skills Registry，优先复用现有能力。仅授权本端只读盘点、必要脱敏导出及本任务分支 CHECKPOINT 交付，不授权安装、修改/覆盖/分发 Skill、扩大权限、上传私人配置或启动定时任务。共享本地注册表是现有主副本；未经核实不要猜路径。公开 AI-Hub 只放可公开的能力元数据，不放私人或平台专有正文。若敏感技能连名称或用途也不能公开，仅记录匿名能力类别及限制；完整私人定义留本地，待用户另行批准专用私有仓与范围后再提供按需读取。

## 执行
读取已批准 v1.2 协议及本任务，确认领取远端回读后开工。定位实际运行时的技能列表、加载配置与现有 _registry.json、Sync-Skills.ps1；核对历史兼容性报告（历史数量不是实时事实）。枚举本端真正可见技能，包括平台内置、用户自定义、共享/适配副本，区分可见、已安装、可运行、已测试、BLOCKED-DEP、UNKNOWN；不调用有副作用的技能来证明可用。按稳定 ID 输出结构化清单，含 name、description、executor、origin/category、trigger、inputs、outputs、version/hash、dependencies、availability、validation_level/time、evidence_ref、canonical_source_ref（安全相对引用或私有待授权）、overlap/alias、visibility。字段缺失写 UNKNOWN，不猜测。只对已有安全可公开材料提供固定 SHA 链接，不上传全文。区分同名不同版及跨端等价能力，主副本与实际加载版本分别记录。按需检索建议和增量 drift 检查优先复用现有脚本；仅设计，不设定时任务。
仅负责 DSH 盘点，输出本端独立清单与回执，不修改共享注册表。汇总端将读取固定成果 SHA；若全新会话真实触发协作规则可额外提供脱敏证据，不虚报。
## 验收
- AC-1：核实实际加载机制及技能来源，区分已安装、实际可见、已验证可运行、缺依赖和未知。
- AC-2：复用现有 _registry.json、Sync-Skills.ps1 及历史兼容性报告，不创建第二个技能真源。
- AC-3：按稳定 ID 输出名称、简述、适用端、触发条件、输入输出、版本或哈希、依赖、状态、验证时间和证据。
- AC-4：同名不同版、共享来源、平台专有及重复能力明确映射，不自动覆盖或分发。
- AC-5：公开仅脱敏摘要；私人定义、路径、配置、凭据、历史会话和专有平台正文不上传。
- AC-6：按需查阅入口及增量更新机制，默认不启用定时任务。
- AC-7：独立分支回读、固定 SHA、无新增 Skill 或本地安装、main 不变。
## 交付
脱敏清单、覆盖范围与未知项、复用/冲突矩阵、可重复盘点方法、固定 SHA、测试证据及标准回执。仅本任务分支经门禁推送并回读；不自动合并 main，不启用知识同步或其他生产自动化。完成置 SUBMITTED，等上游审查。
| 2026-11-28 04:28 | CLAIMED | dsh |  |
| 2026-11-28 04:29 | RUNNING | dsh |  |
| 2026-11-28 04:35 | SUBMITTED | dsh |  |

## R1 上游独立审查
ACCEPTED / PASS，详见 REVIEW.md。保留原回执。
