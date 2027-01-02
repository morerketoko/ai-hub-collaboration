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
status: ACCEPTED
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
updated_at: "2027-01-02T08:18:38+08:00"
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
| 2027-01-02 08:18 | ACCEPTED | chatgpt | ACCEPTED/PARTIAL，仅关闭首次发布及配置阶段，确认私有数据分支固定版本已通过独立核验。独立全新取远端提交，10个授权文件，清单9/9 SHA256一致；5期404事项、最新108、年度17项（已公告6、待公告11），latest与最新周相同，年度内嵌JSON与独立文件相同；待公告无confirmed节点、所有来源为HTTP(S)，未见本机绝对路径或常见密钥模式。独立本地Chrome无外网模式1280/390宽，两组5/5周次切换时17项年度保持、各7日、无横向溢出及页面错误；筛选为执行端报告。抽核湖北2026教师统招、省直事业单位、省考官方公告的历史报名日期吻合，宜昌原文此入口受阻，不将所有日期及未来覆盖宣称通过；历史日期不作为2027提醒，24:00按翌日00:00理解。现存heartbeat原线程、ACTIVE、周一08:00和原提示词保留，新增年度核验、预检、同分支正常快进与读回规则已独立读回；下一次1月4日真实调度端到端未发生，AC-3 PARTIAL。AC-1/AC-4 PASS，AC-2功能与抽核PASS但全量公告持续核实，AC-3 PARTIAL。公开从发行到当前五次提交、仅4条允许路径，未附私人文件，默认分支/可见性未改。之后只验证首次自然周更，不重复发布。 |