---
task_id: AH-P00-X
issuer: chatgpt
executor: doubao
objective: 一句话，可验收
base_commit: 0000000000000000000000000000000000000000
context_refs:
  - https://github.com/morerketoko/ai-hub-collaboration/blob/<base>/README.md
allowed_scope:
  - .ai/
forbidden_scope:
  - E:\ob（只读源，禁止任何写入）
depends_on: []
deliverables:
  - .ai/reports/<task_id>.md
acceptance:
  - AC-1 可判定条目
sync_mode: NONE
status: PENDING
result:
branch: task/AH-P00-X
issue: none
supersedes:
claimed_by:
claimed_at:
artifact_sha:
receipt_sha:
remote_head_sha:
head_sha:
---

# <task_id> · <标题>

## 目标

（一句话；与 frontmatter `objective` 一致）

## 背景与已有资产

- 上游已产出（执行端不重做）：
- 相关路径/链接：

## 范围

- 允许写：
- 禁止写：
- 依赖：`depends_on` 全部 ACCEPTED 才可进入 RUNNING

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | | 命令 + 退出码 + 回读 |

## 交付物

| 形态 | 落点 |
|---|---|
| | |

## SHA 约定（v1.2）

- `artifact_sha`：成果提交（交付物所在 commit），必须是 `task/<task_id>` 的祖先。
- `receipt_sha`：回执所在 commit，**只写在 TASK.md**，不得写进 RECEIPT.md（自引用）。
- `remote_head_sha`：推送后 `ls-remote` 观测值，仅留证，不作验收判据。
- `head_sha`：兼容别名，等于 `artifact_sha`；两者同现必须相等。

## 回流条件

- 技术方案与现场事实冲突
- 验收标准不可判定
- 需要改既有架构/目录约定
- 涉及未授权的高风险操作

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| | PENDING | | 发布 |
