---
task_id: AH-P00-X
status: SUBMITTED
result: PASS
base_sha: 0000000000000000000000000000000000000000
head_sha: 0000000000000000000000000000000000000000
branch: task/AH-P00-X
executor: doubao
submitted_at: 2026-01-01T00:00:00+08:00
sync:
  local_commit: true
  remote_push: false
workspace_state: clean
---

# <task_id> 执行回执

## 1. 结论

一句话：做完了什么、结果是什么、卡在哪。

## 2. 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-1 | | PASS | `cmd` exit 0，回读… |

统计：PASS n / PARTIAL n / FAIL n / BLOCKED n

## 3. 改动清单

| 路径 | 动作 | 原因 |
|---|---|---|
| | create / update / skip | |

## 4. 证据

| 类型 | 内容 |
|---|---|
| 真实运行 | 命令 + 退出码 + 回读 |
| 静态检查 | 解析/比对/哈希 |
| 设计建议 | 未实施，仅建议 |

## 5. 成果与 SHA

- 分支：`task/<task_id>`
- Head：`<sha>`
- 固定链接：`https://github.com/.../blob/<sha>/<path>`

## 6. 未完成

| 项 | 原因 |
|---|---|
| | BLOCKED-BY-DEP / NEED-CONFIRM / OUT-OF-SCOPE |

## 7. 待上游决策

1.

## 8. 同步状态

- 本地提交：是/否
- 远端推送：是/否（`sync_mode`、门禁结果）
- 未推送原因：
