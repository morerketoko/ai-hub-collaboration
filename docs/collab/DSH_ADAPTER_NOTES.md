# DSH 适配说明（AH-P12-A / v1.2）

目标：DSH 侧接入 v1.2 的"任务层"，**不动** `github-checkpoint-sync` 的"检查点层"。正式适配暂缓，本文件只给接入口径与已知坑。

## 1. 需要 DSH 做的事（4 条）

1. **读任务**：从协作仓 `.ai/tasks/<task-id>/TASK.md` 取 `base_commit`、`allowed_scope`、`acceptance`、`depends_on`；Issue 只当通知，不当事实来源（协议 §8）。找任务用 `taskctl -Action remote -TaskId <id>`（直查远端 `task/<id>`）或 `-Action remote`（枚举 `task/*`），不要只在 `main` 上找。
2. **领任务**：`taskctl -Action claim -Executor dsh`。`sync_mode=CHECKPOINT` 的任务**必须**先 `fetch` 并确认 `HEAD == <remote>/task/<id>`，再带 `-SyncVerified`，否则被拒（`E_SYNC_REQUIRED` / `E_SYNC_STALE`）。已被他端领取只能报 BLOCKED，不许覆盖。
3. **交回执**：`RECEIPT.md` 按 `docs/collab/templates/RECEIPT.md` 填。`artifact_sha` 填**成果提交**（交付物所在 commit），必须能在本仓解析且是交付分支祖先；**不要在回执里写 `receipt_sha`**（自引用），回执自身提交由 `TASK.md` 外部记录。
4. **提交**：`taskctl -Action submit -ArtifactSha <成果> [-ReceiptSha <回执提交>]`。先校验后改状态：回执字段不符、SHA 不存在、非祖先、回执 blob 过期，都会 exit 4 且保持 RUNNING。

## 2. 不需要 DSH 做的事

- 不需要新建 Skill。`github-checkpoint-sync` v1.1 语义未变，S0–S6 照旧。
- 不需要改 `precheck.ps1`。R2（未推送历史）与 R3（push URL）都在**编排层**：DSH 若还没有 `history-scan` 环节，直接调用 `adapters/doubao/history-scan.ps1`（只依赖 git，平台中立），**不要写第二份**。
- 不需要接 Issue API。

## 3. 已知坑（与本轮实测一致）

| 坑 | 表现 | 规避 |
|---|---|---|
| PowerShell 5.1 `-File` 多值截断（R5） | `-AllowPath '.ai/','docs/'` 被拼成一个值，全部判越界（exit 3） | 用 `-Command` + `@('.ai/','docs/')`；参数名不要加引号，否则 `-Action` 会被当成值 |
| **中文脚本无 BOM（AH-P12-D 已修）** | `taskctl.ps1` / `validate-p12a.ps1` 无 BOM 时，5.1 按 ANSI 解码中文字节 → 解析错误 35 / 13 条（`Unexpected token '}'`），脚本根本跑不起来 | 已在本仓副本补 UTF-8 BOM，5.1 解析 0 错误、功能实跑通过；**DSH 已安装副本未改**，如 DSH 侧要跑这两支脚本，请用本仓版本或自行补 BOM |
| 脚本内 `exit N` 经 `-Command` 退化 | 用 `-Command` 调脚本时，脚本内 `exit N` 只让 `$?` 变 False，`-Command` 自身退出码仍为 1，非 0/1 语义丢失 | 用 `-File` 调用；或由调用方读 `$global:LASTEXITCODE` 并显式 `exit` |
| 5.1 把原生命令 stderr 当异常 | `git push` / `git clone` 的正常进度写到 stderr，在 `$ErrorActionPreference='Stop'` 下抛 `NativeCommandError` 并中断 | 调原生工具处局部降级为 `Continue`，只按退出码判断（见两套测试脚本的 `Invoke-Git`） |

## 4. 状态回写

- DSH 只写 `CLAIMED / RUNNING / SUBMITTED / BLOCKED`；`ACCEPTED / CHANGES_REQUESTED` 只能上游写。工具层会按 issuer/executor/`claimed_by` 拒绝越权动作（exit 3），这是**逻辑角色**校验，不是身份认证——真实身份靠 GitHub 账号与提交作者。
- 状态与结果分开：`status` 表流程，`result`（PASS/PARTIAL/FAIL/BLOCKED）表质量，二者冲突先报不改。
- 所有动作支持 `-DryRun`：dry-run 不落盘，可用于在对端仓库上预演一次流转。

## 5. 互操作边界

- DSH 的分支命名统一 `task/<task-id>`；同一 clone 并发用 `git worktree add`，不共享索引。
- 发现豆包侧未提交修改时：不 stash、不 checkout、不提交，记录 `git status` 摘要并另开 worktree。
- 推送被拒（non-fast-forward）说明远端已有他端提交：停止、记录远端 SHA、交 issuer，**不 force push**。
- `history-scan.ps1` 目前只有豆包适配层一份（`adapters/doubao/history-scan.ps1`，`1EA52BA2…`）。2026-11-28 复核：`F:\AI-Hub\skills\shared\github-checkpoint-sync` 里**没有** `scripts/history-scan.ps1`，SKILL.md 也未引用，因此"回流共享原件"无目标；DSH 直接调用该适配层脚本，不复制第二份。
