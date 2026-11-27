---
task_id: AH-P12-A
issuer: chatgpt
executor: doubao
objective: "双向协作协议升级（v1.1）与任务状态机落地"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs: []
allowed_scope:
  - .ai/
  - adapters/
  - docs/
forbidden_scope:
  - "E:\ob"
  - "main 分支直推"
depends_on: []
deliverables:
  - .ai/reports/AH-P12-A.md
  - docs/collab/COLLAB_PROTOCOL_v1.1.md
  - docs/collab/templates/
  - adapters/shared/taskctl.ps1
  - adapters/shared/tests/validate-p12a.ps1
acceptance:
  - "AC-1 协议 v1.1 落盘并保留 v1.0 原文"
  - "AC-2 状态机与 PASS/PARTIAL/FAIL/BLOCKED 正交"
  - "AC-3 沙箱 14 项断言验证全 PASS"
  - "AC-4 门禁通过且只推任务分支"
sync_mode: NONE
status: CHANGES_REQUESTED
result: PASS
branch: task/AH-P12-A
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T02:25:37+08:00"
head_sha: 84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6
updated_at: "2026-11-28T02:33:03+08:00"
---




# AH-P12-A · 双向协作协议升级（v1.1）与任务状态机落地

## 目标

双向协作协议升级（v1.1）与任务状态机落地

## 范围

- 允许写：.ai/、adapters/、docs/
- 禁止写：E:\ob、main 分支直推

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |

## 交付物

- 

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-11-28 02:25 | CLAIMED | doubao |  |
| 2026-11-28 02:25 | RUNNING | doubao |  |
| 2026-11-28 02:27 | SUBMITTED | doubao |  |
| 2026-11-28 02:33 | CHANGES_REQUESTED | chatgpt | AH-P12-A-R1: see REVIEW.md |
