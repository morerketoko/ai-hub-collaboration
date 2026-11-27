# 能力复用矩阵（AH-P12-A）

判定口径：**REUSE** = 现有机制已足够，不改；**EXTEND** = 在现有机制上加一层，不动原语义；**GAP** = 缺实现；**BLOCKED** = 有外部依赖挡着。

| # | 能力 | 判定 | 现有载体 | v1.1 落点 | 证据 |
|---|---|---|---|---|---|
| 1 | 任务接收 | **EXTEND** | v1.0 §2 任务包（yaml 块，口头/文档传递） | `.ai/tasks/<id>/TASK.md`（19 字段）+ `taskctl.ps1 -Action new`；Issue 为可选镜像 | 验证 T1、T2 |
| 2 | 上下文加载 | **REUSE** | v1.0 §1「上游先给已完成的调研」+ `context_refs` 固定链接 | 任务包新增 `context_refs`、`base_commit`，执行端从 base 派生分支 | 验证 T2；`AH-P12-A/TASK.md` 的 `base_commit` |
| 3 | 成果发布 | **REUSE** | `github-checkpoint-sync`：白名单 → precheck → commit → 固定 SHA 链接 | 分支命名固定为 `task/<id>`，成果用 `blob/<sha>/<path>` 固定 | 验证 T13；HANDOFF §6 固定链接写法 |
| 4 | 执行回执 | **EXTEND** | v1.0 §3 回执 yaml（task_id/status/changed/evidence/not_done） | `RECEIPT.md` 模板 + `taskctl.ps1 -Action submit` 强制「先有回执再置 SUBMITTED」 | 验证 T7（无回执 exit 2）、T8（回执 head_sha 不符 exit 4） |
| 5 | 上游审查反馈 | **GAP → EXTEND** | 无（v1.0 只有单向回执，审查靠对话） | `REVIEW.md` 模板 + `REVIEWING / ACCEPTED / CHANGES_REQUESTED` 三态 + `taskctl.ps1 -Action review` | 验证 T9（CHANGES_REQUESTED → 返工回 RUNNING） |
| 6 | 文件完整性验证 | **REUSE** | precheck（暂存区）+ history-scan（未推送历史）+ SHA256 记录 | 不新增校验器；回执里 `artifacts[]` 必须带 commit SHA | 验证 T8、T13；`p12a-validation.log` |
| 7 | Skills 注册与分发 | **REUSE** | `skills\_registry.json` + `skills\{shared,adapted,platform}` + `scripts\Sync-Skills.ps1`（默认 dry-run） | 不新增 Skill、不改分发方向；注册表只更新 `history-scan.ps1` 的哈希 | `_registry.json` `adapters.doubao.files.history-scan.ps1` = `1EA52BA2…` |
| 8 | 并发隔离 | **EXTEND** | 无显式规则（靠人记） | §14：单工作区单 active task、`task/<id>` 分支、worktree 建议、不碰他端未提交修改；`claim` 冲突 exit 3 | 验证 T4（第二执行端领取被拒且文件未变）、T11（HEAD 未动、他端文件哈希不变） |

补充两项（任务书未点名但属同一闭环）：

| # | 能力 | 判定 | 说明 |
|---|---|---|---|
| 9 | Issue 自动化（建/改标签） | **GAP（有意不补）** | 本轮不调 GitHub API：Issue 由人或上游手工建，`TASK.md` 的 `issue:` 字段记编号；协议 §8 明确 git 为唯一事实来源 |
| 10 | 无人值守轮询/自动唤醒 | **GAP（明确不做）** | 任务书 §7 禁止；协议 §11 也写明人工触发 |

结论：8 项里 3 项 REUSE、4 项 EXTEND、1 项从 GAP 补成 EXTEND；不需要新 Skill，新增 2 个脚本（任务状态机 + 其验证器），职责边界见 `.ai/reports/AH-P12-A.md` §5。
