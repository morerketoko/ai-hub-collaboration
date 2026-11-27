---
task_id: AH-P12-A
issuer: chatgpt
executor: doubao
objective: "双向协作协议升级（v1.1→v1.2）与任务状态机落地"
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
  - .ai/reports/AH-P12-A-R1.md
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - docs/collab/COLLAB_PROTOCOL_v1.1.md
  - docs/collab/templates/
  - adapters/shared/taskctl.ps1
  - adapters/shared/tests/validate-p12a.ps1
acceptance:
  - "AC-1 协议 v1.1 落盘并保留 v1.0 原文"
  - "AC-2 状态机与 PASS/PARTIAL/FAIL/BLOCKED 正交"
  - "AC-3 沙箱回归验证全 PASS（v1.1 为 14 项；R1 扩至 31 项）"
  - "AC-4 门禁通过且只推任务分支"
  - "AC-5 R12-01 角色/领取人/状态前置校验且 dry-run 无写入"
  - "AC-6 R12-02 三 SHA 分离、禁止自引用、submit 先校验后改状态"
  - "AC-7 R12-03 CHECKPOINT 领取门禁与双 clone 并发、非快进即停"
  - "AC-8 R12-04 按任务 ID 定位远端分支、依赖读批准版本"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-P12-A
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T02:43:06+08:00"
artifact_sha: 5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b
receipt_sha: 4e1f05397278f30b265d5eab1f8d4e2a79ead7fa
remote_head_sha: 5a1962de4e0feab26336a89dee2e4ce45b8d0dff
head_sha: 5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b
updated_at: "2026-11-28T02:46:27+08:00"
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
| 2026-11-28 02:43 | RUNNING | doubao |  |
| 2026-11-28 02:44 | SUBMITTED | doubao |  |
| 2026-11-28 02:46 | ACCEPTED | chatgpt | Conditional: DSH controlled pilot only; see REVIEW.md |
