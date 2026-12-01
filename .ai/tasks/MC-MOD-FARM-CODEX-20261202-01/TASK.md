---
task_id: MC-MOD-FARM-CODEX-20261202-01
issuer: user
executor: codex
objective: "用户委托 Codex 代行上游签发；独立 TEST 完成全量模组与农场迁移，禁止自验收"
base_commit: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
context_refs: []
allowed_scope:
  - .ai/tasks/MC-MOD-FARM-CODEX-20261202-01/
  - .ai/tasks/index.json
  - "新建独占 TEST，仅在源停写或有一致快照后复制"
forbidden_scope:
  - "原四任务分支与工作区、正式世界、现役实例、原始私人日志和凭据"
depends_on: []
deliverables:
  - .ai/tasks/MC-MOD-FARM-CODEX-20261202-01/REPORT.md
  - .ai/tasks/MC-MOD-FARM-CODEX-20261202-01/RECEIPT.md
  - .ai/tasks/MC-MOD-FARM-CODEX-20261202-01/skills/
acceptance:
  - "以372aa9a、3ef8851、785b63e、9f8b98e为前序成果，不重开他端任务；无重复副作用"
  - "78个源JAR逐项映射并实测功能；不把同名、启动或非等价替代当成功"
  - "四农场逐块和关键实体比对，94条指令逐槽核验、实际产出及重启持久性"
  - "形成可复用Skill和回退说明；正式切换须另行核准，独立人工验收"
sync_mode: CHECKPOINT
status: RUNNING
result: 
branch: task/MC-MOD-FARM-CODEX-20261202-01
issue: none
supersedes: 
claimed_by: codex
claimed_at: "2026-12-02T01:40:46+08:00"
artifact_sha: 
receipt_sha: 
remote_head_sha: 
head_sha: 
updated_at: "2026-12-02T01:40:54+08:00"
---



# MC-MOD-FARM-CODEX-20261202-01 · 用户委托 Codex 代行上游签发；独立 TEST 完成全量模组与农场迁移，禁止自验收

## 目标

用户委托 Codex 代行上游签发；独立 TEST 完成全量模组与农场迁移，禁止自验收

## 范围

- 允许写：.ai/tasks/MC-MOD-FARM-CODEX-20261202-01/、.ai/tasks/index.json、新建独占 TEST，仅在源停写或有一致快照后复制
- 禁止写：原四任务分支与工作区、正式世界、现役实例、原始私人日志和凭据

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |

## 交付物

- .ai/tasks/MC-MOD-FARM-CODEX-20261202-01/REPORT.md
- .ai/tasks/MC-MOD-FARM-CODEX-20261202-01/RECEIPT.md
- .ai/tasks/MC-MOD-FARM-CODEX-20261202-01/skills/

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-12-02 01:40 | CLAIMED | codex |  |
| 2026-12-02 01:40 | RUNNING | codex |  |