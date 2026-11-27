# DSH 适配说明（AH-P12-A）

目标：DSH 侧接入 v1.1 的"任务层"，**不动** `github-checkpoint-sync` 的"检查点层"。

## 1. 需要 DSH 做的事（3 条）

1. **读任务**：从协作仓 `.ai/tasks/<task-id>/TASK.md` 取 `base_commit`、`allowed_scope`、`acceptance`；Issue 只当通知，不当事实来源（协议 §8）。
2. **领任务**：在 `TASK.md` 里把自己的名字写进 `claimed_by`（可用 `adapters/shared/taskctl.ps1 -Action claim -Executor dsh`）。已被他端领取时**只能报 BLOCKED**，不许覆盖。
3. **交回执**：`RECEIPT.md` 按 `docs/collab/templates/RECEIPT.md` 填，`head_sha` 必须是成果提交的真实 SHA；`artifacts[]` 每条带 commit SHA。

## 2. 不需要 DSH 做的事

- 不需要新建 Skill。`github-checkpoint-sync` v1.1 语义未变，S0–S6 照旧。
- 不需要改 `precheck.ps1`。R2（未推送历史）与 R3（push URL）都在**编排层**：DSH 若还没有 `history-scan` 环节，直接调用 `adapters/doubao/history-scan.ps1`（只依赖 git，平台中立），**不要写第二份**。
- 不需要接 Issue API。

## 3. 已知坑（与本轮实测一致）

| 坑 | 表现 | 规避 |
|---|---|---|
| PowerShell 5.1 `-File` 多值截断（R5） | `-AllowPath '.ai/','docs/'` 被拼成一个值，全部判越界（exit 3） | 用 `-Command` + `@('.ai/','docs/')`；参数名不要加引号，否则 `-Action` 会被当成值 |
| 脚本内 `exit N` 经 `-Command` 调用的退出码会退化成 1 | 拿不到 3/4 的真实码 | 用 `try { & script } catch {}` + `$global:LASTEXITCODE` 回传；见 `validate-p12a.ps1` 的 `Invoke-Taskctl` |
| `core.quotepath` 默认开启 | 中文路径在 `diff-tree` 输出里变成八进制，白名单匹配失败 | `git -c core.quotepath=false`（已修进 `history-scan.ps1`） |

## 4. 状态回写

- DSH 只写 `CLAIMED / RUNNING / SUBMITTED / BLOCKED`；`ACCEPTED / CHANGES_REQUESTED` 只能上游写。
- 状态与结果分开：`status` 表流程，`result`（PASS/PARTIAL/FAIL/BLOCKED）表质量，二者冲突先报不改。

## 5. 互操作边界

- DSH 的分支命名统一 `task/<task-id>`；同一 clone 并发用 `git worktree add`，不共享索引。
- 发现豆包侧未提交修改时：不 stash、不 checkout、不提交，记录 `git status` 摘要并另开 worktree。
