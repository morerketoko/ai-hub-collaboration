---
task_id: AH-P00-X
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PASS
reviewed_at: 2026-01-01T00:00:00+08:00
artifact_sha: 0000000000000000000000000000000000000000
head_sha: 0000000000000000000000000000000000000000   # 仅旧版兼容，等于 artifact_sha
---

# <task_id> 审查

审查基线固定为 `artifact_sha`（被审成果提交），不写"最新 HEAD"：正式意见引用 `https://github.com/.../blob/<artifact_sha>/<path>`。

## 1. 结论

`ACCEPTED` 或 `CHANGES_REQUESTED` 或 `BLOCKED`，一句话理由。

## 2. 逐条核对

| 编号 | 上游判定 | 依据 |
|---|---|---|
| AC-1 | 通过 / 不通过 | 读了哪个链接、哪份证据 |

## 3. 修改意见（CHANGES_REQUESTED 时必填）

| # | 位置 | 问题 | 期望 |
|---|---|---|---|
| 1 | | | |

## 4. 下一步

- 回 `RUNNING` 需重跑的验收项：
- 是否需要新任务（返工范围超出原任务时另发 ID）：
