# 能力复用矩阵（AH-P12-A）

判定口径：**REUSE** = 现有机制已足够，不改；**EXTEND** = 在现有机制上加一层，不动原语义；**GAP** = 缺实现；**BLOCKED** = 有外部依赖挡着。

| # | 能力 | 判定 | 现有载体 | v1.1 落点 | 证据 |
|---|---|---|---|---|---|
| 1 | 任务接收 | **EXTEND** | v1.0 §2 任务包（yaml 块，口头/文档传递） | `.ai/tasks/<id>/TASK.md`（**24 字段**，v1.2 校正）+ `taskctl.ps1 -Action new`；Issue 为可选镜像 | 验证 T1、T2 |
| 2 | 上下文加载 | **REUSE** | v1.0 §1「上游先给已完成的调研」+ `context_refs` 固定链接 | 任务包新增 `context_refs`、`base_commit`，执行端从 base 派生分支 | 验证 T2；`AH-P12-A/TASK.md` 的 `base_commit` |
| 3 | 成果发布 | **REUSE** | `github-checkpoint-sync`：白名单 → precheck → commit → 固定 SHA 链接 | 分支命名固定为 `task/<id>`，成果用 `blob/<sha>/<path>` 固定 | 验证 T13；HANDOFF §6 固定链接写法 |
| 4 | 执行回执 | **EXTEND** | v1.0 §3 回执 yaml（task_id/status/changed/evidence/not_done） | `RECEIPT.md` 模板（`artifact_sha` 记成果）+ `taskctl.ps1 -Action submit` 强制"先校验后改状态" | 验证 T7（无回执 exit 2）、T8/T9（伪造 SHA、非祖先 exit 4）、T10/T11（字段不符、自引用 exit 4）、T15（旧回执 blob exit 4） |
| 5 | 上游审查反馈 | **GAP → EXTEND** | 无（v1.0 只有单向回执，审查靠对话） | `REVIEW.md` 模板（固定 `artifact_sha`）+ `REVIEWING / ACCEPTED / CHANGES_REQUESTED` 三态 + `taskctl.ps1 -Action review/accept/changes`，且只认 issuer | 验证 T9（CHANGES_REQUESTED → 返工回 RUNNING）、T16/T20（越权审查/自批 exit 3） |
| 6 | 文件完整性验证 | **REUSE** | precheck（暂存区）+ history-scan（未推送历史）+ SHA256 记录 | 不新增校验器；回执里 `artifacts[]` 必须带 commit SHA | 验证 T8、T13；`p12a-validation.log` |
| 7 | Skills 注册与分发 | **REUSE** | `skills\_registry.json` + `skills\{shared,adapted,platform}` + `scripts\Sync-Skills.ps1`（默认 dry-run） | 不新增 Skill、不改分发方向；注册表只更新 `history-scan.ps1` 的哈希 | `_registry.json` `adapters.doubao.files.history-scan.ps1` = `1EA52BA2…` |
| 8 | 并发隔离 | **EXTEND** | 无显式规则（靠人记） | §14：单工作区单 active task、`task/<id>` 分支、worktree 建议、不碰他端未提交修改；`claim` 冲突 exit 3；CHECKPOINT 领取门禁；非快进即停 | 验证 T4（第二执行端被拒且文件未变）、T11（HEAD 未动、他端文件哈希不变）、**T24/T25（双 clone 并发，E_SYNC_STALE / E_STATE）**、**T26（非快进拒推、远端头不变）** |

补充两项（任务书未点名但属同一闭环）：

| # | 能力 | 判定 | 说明 |
|---|---|---|---|
| 9 | Issue 自动化（建/改标签） | **GAP（有意不补）** | 本轮不调 GitHub API：Issue 由人或上游手工建，`TASK.md` 的 `issue:` 字段记编号；协议 §8 明确 git 为唯一事实来源 |
| 10 | 无人值守轮询/自动唤醒 | **GAP（明确不做）** | 任务书 §7 禁止；协议 §11 也写明人工触发 |

R1 新增三项（对应审查意见 R12-01..R12-04）：

| # | 能力 | 判定 | 落点 | 证据 |
|---|---|---|---|---|
| 11 | 角色与领取人校验 | **EXTEND** | `taskctl.ps1` 每动作先验角色再验状态：issuer 动作只认 issuer，executor 动作只认 executor + `claimed_by`；错误一律 exit 3 且不写文件。协议 §10 明确"逻辑角色 ≠ 身份认证" | T16（越权 review exit 3 且无 REVIEW.md）、T18（非指定执行端 start）、T20（executor 自批）、T4（二次领取） |
| 12 | 三 SHA 与回执绑定 | **EXTEND** | `artifact_sha`（成果）/ `receipt_sha`（回执提交，仅 TASK.md 记）/ `remote_head_sha`（观测）；submit 校验存在性、祖先、回执 blob 一致，禁止自引用 | T12（三 SHA 落盘 + `head_sha` 别名）、T8/T9（伪造/非祖先）、T10/T11（字段不符/自引用）、T14（篡改）、T15（旧回执） |
| 13 | 远端任务发现 | **EXTEND** | `taskctl -Action remote`：`ls-remote refs/heads/task/<id>` 直查或枚举 `task/*`，不假设只有 main | T27（直查 FOUND / 未知 exit 2 / 枚举命中） |

结论：8 项主能力里 3 项 REUSE、4 项 EXTEND、1 项从 GAP 补成 EXTEND，另加 3 项 R1 扩展；不需要新 Skill，新增 2 个脚本（任务状态机 + 其验证器）与 1 个 gate 加固，职责边界见 `.ai/reports/AH-P12-A-R1.md` §3。
