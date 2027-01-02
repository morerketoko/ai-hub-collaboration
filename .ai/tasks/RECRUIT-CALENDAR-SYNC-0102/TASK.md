---
task_id: RECRUIT-CALENDAR-SYNC-0102
issuer: chatgpt
executor: codex
objective: "建立已有招考周历的私有远端同步入口，加入全年重要考试持续更新区"
base_commit: b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82
context_refs: []
allowed_scope:
  - .ai/tasks/RECRUIT-CALENDAR-SYNC-0102/
  - .ai/tasks/index.json
  - .ai/reports/RECRUIT-CALENDAR-SYNC-0102.md
forbidden_scope:
  - main
  - "私人内容、面试资料、凭据、绝对路径、真实日志、公开数据包"
  - "改现有调度周期、额外收费、重复日历系统"
depends_on: []
deliverables:
  - .ai/tasks/RECRUIT-CALENDAR-SYNC-0102/RECEIPT.md
  - .ai/reports/RECRUIT-CALENDAR-SYNC-0102.md
acceptance:
  - "AC-1 复用原周历和原有周一自动更新，保留历史和原有筛选，自有私有仓独立任务分支只发布脱敏官方事项HTML、当期JSON、按周历史与全年JSON、入口说明及同一版本清单；普通Chat可通过GitHub连接器稳定读取。"
  - "AC-2 全年大考常驻顶部，教师招聘联考、各主要教师招聘/事业单位教师岗、国考、省考和事业单位联考等湖北优先；官方确定与历史推算明确分列，保留来源、核验时间、报名缴费考试节点及资格考试类型，不臆造日期，全年跨周保留。"
  - "AC-3 首次实发、远端文件逐项读回与哈希/条目/链接验证，后续既有自动化在生成后同步检查点，失败不污染旧版、回读后才报告；已有历史周次不得覆盖丢失，未实测未来周更明确标记，避免公开私有数据。"
  - "AC-4 私有分支稳定链接和固定发布SHA，正式脱敏回执仅含结果、范围和验证，不披露个人信息，主分支不动。"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
branch: task/RECRUIT-CALENDAR-SYNC-0102
issue: none
supersedes:
claimed_by: codex
claimed_at: "2027-01-02T07:52:56+08:00"
artifact_sha: 0f3144485f55052b9c399114e8e24fcef6054d69
receipt_sha: d09c5076ae9f9e8059b610b350ffe4f356e76a59
remote_head_sha: d09c5076ae9f9e8059b610b350ffe4f356e76a59
head_sha: 0f3144485f55052b9c399114e8e24fcef6054d69
updated_at: "2027-01-02T08:04:39+08:00"
---




# RECRUIT-CALENDAR-SYNC-0102 · 建立已有招考周历的私有远端同步入口，加入全年重要考试持续更新区

## 目标

建立已有招考周历的私有远端同步入口，加入全年重要考试持续更新区

## 范围

- 允许写：.ai/tasks/RECRUIT-CALENDAR-SYNC-0102/、.ai/tasks/index.json、.ai/reports/RECRUIT-CALENDAR-SYNC-0102.md
- 禁止写：main、私人内容、面试资料、凭据、绝对路径、真实日志、公开数据包、改现有调度周期、额外收费、重复日历系统

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |

## 交付物

- .ai/tasks/RECRUIT-CALENDAR-SYNC-0102/RECEIPT.md
- .ai/reports/RECRUIT-CALENDAR-SYNC-0102.md

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2027-01-02 07:52 | CLAIMED | codex |  |
| 2027-01-02 07:54 | RUNNING | codex |  |
| 2027-01-02 08:04 | SUBMITTED | codex | Remote verified. First scheduled run pending. |
