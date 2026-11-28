---
task_id: AH-SR-02
issuer: chatgpt
executor: doubao
objective: "豆包实际生效 Skills 盘点与统一注册表汇总"
base_commit: e63ff185dcf3d8022c97e4a370170a233431ac31
context_refs:
  - docs/phase1/SKILLS_COMPATIBILITY.md
  - docs/collab/CAPABILITY_MATRIX.md
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
allowed_scope:
  - .ai/tasks/AH-SR-02/
  - .ai/reports/AH-SR-02.md
  - .ai/evidence/AH-SR-02-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "私人配置、凭据、真实绝对路径、私有技能正文、会话及知识资产"
  - "修改已安装 Skill、分发、安装依赖、启用调度"
depends_on: []
deliverables:
  - .ai/reports/AH-SR-02.md
  - .ai/tasks/AH-SR-02/RECEIPT.md
  - .ai/tasks/AH-SR-02/skills-inventory.json
  - .ai/evidence/AH-SR-02-validation.log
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
result: PARTIAL
branch: task/AH-SR-02
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T04:49:37+08:00"
artifact_sha: b5a725ac78463d68c1ac39284203489bd70f7936
receipt_sha: 31b18dd54a57deb5f32d3cd05b92047002161cf4
remote_head_sha: 26fcb7d0fdf1d0ca5a2c48a3b1951a30e48ce901
head_sha: b5a725ac78463d68c1ac39284203489bd70f7936
updated_at: "2026-11-29T00:27:01+08:00"
---




# AH-SR-02 · 豆包实际生效 Skills 盘点与统一注册表汇总

## 授权
用户要求建立统一 Skills Registry，优先复用现有能力。仅授权本端只读盘点、必要脱敏导出及本任务分支 CHECKPOINT 交付，不授权安装、修改/覆盖/分发 Skill、扩大权限、上传私人配置或启动定时任务。共享本地注册表是现有主副本；未经核实不要猜路径。公开 AI-Hub 只放可公开的能力元数据，不放私人或平台专有正文。若敏感技能连名称或用途也不能公开，仅记录匿名能力类别及限制；完整私人定义留本地，待用户另行批准专用私有仓与范围后再提供按需读取。

## 执行
读取已批准 v1.2 协议及本任务，确认领取远端回读后开工。定位实际运行时的技能列表、加载配置与现有 _registry.json、Sync-Skills.ps1；核对历史兼容性报告（历史数量不是实时事实）。枚举本端真正可见技能，包括平台内置、用户自定义、共享/适配副本，区分可见、已安装、可运行、已测试、BLOCKED-DEP、UNKNOWN；不调用有副作用的技能来证明可用。按稳定 ID 输出结构化清单，含 name、description、executor、origin/category、trigger、inputs、outputs、version/hash、dependencies、availability、validation_level/time、evidence_ref、canonical_source_ref（安全相对引用或私有待授权）、overlap/alias、visibility。字段缺失写 UNKNOWN，不猜测。只对已有安全可公开材料提供固定 SHA 链接，不上传全文。区分同名不同版及跨端等价能力，主副本与实际加载版本分别记录。按需检索建议和增量 drift 检查优先复用现有脚本；仅设计，不设定时任务。
先独立盘点豆包，提交本端清单；统一汇总阶段读取 AH-SR-01 的固定成果及上游批准记录，未批准时仅交付豆包清单和汇总方案并标记待依赖，不自行采用未审核数据。优先复用现有 _registry.json 的 schema 与稳定 ID，提出只读远程投影（不成为第二真源），提供索引、版本/能力/执行端/状态检索和按需查阅入口；若需新增字段或修改现有本地注册表，先提供兼容差异方案，未经另行批准不覆盖主副本。汇总文件留本任务路径；不创建新仓、不复制私人技能正文。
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
| 2026-11-28 04:49 | CLAIMED | doubao |  |
| 2026-11-28 04:51 | RUNNING | doubao |  |
| 2026-11-28 04:51 | SUBMITTED | doubao |  |

## R1 上游独立审查
ACCEPTED / PARTIAL，详见 REVIEW.md。保留原回执。
