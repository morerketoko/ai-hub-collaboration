# 统一执行协议（EXECUTION_PROTOCOL v1.3）

适用：ChatGPT / Codex / 豆包 / DSH 之间的平台中立协作，不绑定具体 Harness。
版本关系：v1.3 保留 v1.2 的检查点、安全与生命周期规则，新增共同规划端、动态计划修订、独立复核角色及协商回路。v1.2 以前任务保持原义，不追溯改变既有授权或状态。

## 0. 一句话

用户保留最终目标与重大决策权；共同规划端可在授权范围内持续调整计划，执行端对实际发生的事提供证据；没有证据的结论不算结论。

## 1. 角色边界：共同规划、分工执行、独立验收

**最终决策者：用户**
- 决定目标、价值取向、可接受风险，以及权限扩大、重大不可逆操作、私人数据流向、额外费用等事项。
- AI 的共同规划权不取代用户最终决策权。

**共同规划端：ChatGPT 与 Codex**
- ChatGPT：维护跨对话目标与背景，负责跨领域研究、问题框定、外部证据、方案比较、知识引导及独立验收。
- Codex：负责工程研究、真实本机环境侦察、架构设计、任务拆分、技术路线选择、计划动态修订、实现与测试；可在已授权范围内向豆包/DSH 分派子任务。
- 两者可以分别提出方案、质疑对方假设、保留不同意见；不要求机械达成一致。以证据、可区分方案的实验和用户目标为讨论基础。
- ChatGPT 与 Codex 可以在同一任务中分别承担 issuer、planner、executor、reviewer，但具体权限以 TASK.md 的角色字段为准。

**执行端：Codex / 豆包 / DSH**
- Codex 同时是共同规划端和主工程执行端，不再被定义为“仅下游执行端”。
- 豆包为第二执行端；DSH 为最后备用，按任务明确分派，不默认并行。
- 任一执行端只对实际执行、真实验证和证据负责；规划端身份不自动授予本机管理员、仓库管理员或无限写权限。

**正式验收**
- 每个任务在 TASK.md 指定 reviewer；未指定时由 issuer 复核。
- 执行者不得自我验收。ChatGPT 可作为 Codex 的独立 reviewer，Codex 也可作为 ChatGPT/其他执行端的独立 reviewer。

**任务规划要求**
1. 任务目标、已知事实、硬边界、验收标准和交付物必须明确。
2. 技术方案可以固定，也可以明确开放为协作规划。
3. 动态调整仅限任务授权范围；越过目标、范围、权限、数据边界、预算或重大风险时，必须提出变更请求。
4. 规划调整、执行事实、验收结论必须分开记录。

**默认不越界**：不扩大 allowed_scope、不更改 forbidden_scope、不替用户作重大决定、不擅自安装依赖/开端口/改系统配置。

## 2. 任务包格式（v1.0 基线）

```yaml
task_id: 2026-11-28-ai-hub-phase1
goal: 一句话目标
context:
  research_done: 上游已完成的知识（执行端不要重做）
  prior_artifacts: 已有文件/链接
constraints:
  must_not: [路径, 动作]
  budget: 额度/时间/范围上限
acceptance:
  - 可判定条目 1
  - 可判定条目 2
deliverables:
  - 形态 + 落点
escalate_if: 触发回流上游的条件
```

v1.1 起任务包按 §9 的字段表落地为 `.ai/tasks/<task-id>/TASK.md`；§2 的 `goal/context/constraints/acceptance/deliverables` 与 §9 字段一一对应，旧字段名继续可读。

## 3. 执行端回执格式（v1.0 基线）

```yaml
task_id: ...
status: PASS | PARTIAL | FAIL | BLOCKED
changed:
  - path: ...
    action: create | update | skip
    why: ...
evidence:
  - cmd: ...
    exit: 0
    observed: ...
not_done:
  - item: ...
    reason: BLOCKED-BY-DEP | NEED-CONFIRM | OUT-OF-SCOPE
open_questions:
  - ...
```

状态定义（这是**验收结果**，不是任务生命周期，见 §10）：
- **PASS**：验收条目全部达成且有证据
- **PARTIAL**：主干达成，有明确未覆盖部分
- **FAIL**：尝试过，结果不成立
- **BLOCKED**：缺依赖/缺授权/被平台限制，未开始或无法继续

## 4. 十条硬规则

1. 上游已产出的知识内容，执行端**不做二次总结**，直接使用。
2. 先查已有规范（`F:\AI-Hub\memory\`、目标目录 README），再动手。
3. 机械性操作优先脚本，不靠模型逐条处理。
4. 写之前先读：目标路径已存在的内容一律先看再说。
5. 不覆盖既有资产；冲突时停下报告，不"顺手修好"。
6. 推测必须标注，不得写成已验证结论。
7. 一次修复尝试失败即停，汇报后等指令，不进入自循环试错。
8. 高风险动作（删除、迁移会话库、改凭据、开端口、装软件）单独列出，等用户确认。
9. 交付即证据：说"改了"就要给路径，说"跑通"就要给命令与回读。
10. 局部阻塞不影响其他独立子任务继续，能做的先做完。

## 5. 回流上游的条件

- 技术方案与现场事实冲突（如依赖根本不存在、平台不允许）
- 验收标准自相矛盾或不可判定
- 需要改变既有架构/目录约定
- 涉及用户未授权的高风险操作
- 发现上游知识内容本身有错

## 6. 与现有机制的衔接

- 本协议与 DSH 的 `github-checkpoint-sync` 技能同源：该技能是"执行 + 验收矩阵 + 检查点固化"的具体实现，可作为本协议的参考实现，不必另造一套。
- 检查点固化（commit/push）默认关闭，需用户显式授权。

---

# v1.1 增量（双向协作）

## 8. 双向协作模型

v1.0 假设"上游只发、下游只做"。v1.1 承认任一端口可同时是 issuer 与 executor；v1.3 进一步加入 planner / reviewer 角色，使 ChatGPT 与 Codex 可以共同规划、动态调整计划并相互复核。

三条通道，职责不重叠：

| 通道 | 载体 | 作用 | 权威性 |
|---|---|---|---|
| 协作面 | GitHub Issue（可选） | 分配、领取、状态留言、审查意见 | 弱（人读，可缺省） |
| 审计面 | `.ai/tasks/<task-id>/`（git） | 任务包、回执、审查记录、索引 | **强（唯一事实来源）** |
| 执行面 | 执行端本地工作区 | 实际改文件、跑命令 | 不入库 |

规则：
1. Issue 与 `.ai/tasks/` 冲突时，以 `.ai/tasks/` 为准，并在回执 `open_questions` 里记一条不一致。
2. Issue 不可用（无网/无权限）不阻塞执行：`TASK.md` 的 `issue:` 字段写 `none`。
3. 不发 Issue 也合法；发了 Issue 就必须在 `TASK.md` 记 issue 编号。

## 9. 任务 ID 与任务包

**ID 规范**：`^[A-Z][A-Z0-9]*(-[A-Z0-9]+)+$`，例 `AH-P12-A`、`KA-001`。要求：
- 全局唯一，一经发布**不得因重命名而改 ID**（写错另发新 ID 并标 `supersedes:`）。
- 同一任务的所有分支、提交、回执、Issue 都用同一 ID。
- 提交信息格式 `checkpoint(<task-id>): <摘要>`（沿用 github-checkpoint-sync）。

**任务包字段（TASK.md frontmatter）—— 共 27 项**（v1.2 为 24 项；v1.3 新增 `planner`、`reviewer`、`planning_mode` 三项）：

| 字段 | 必填 | 说明 |
|---|---|---|
| `task_id` | 是 | 见上 |
| `issuer` | 是 | `chatgpt` / `codex` / `dsh` / `doubao` / `user`；负责发布任务与维护任务授权 |
| `executor` | 是 | 指定执行端；`any` = 先到先得 |
| `planner` | 否 | `chatgpt` / `codex` / `dsh` / `doubao` / `user` / `joint`；默认等于 issuer，负责任务计划与授权范围内的计划修订 |
| `objective` | 是 | 一句话，可验收；执行中不得由 planner 单方面改写 |
| `base_commit` | 是 | 执行端必须从此提交派生分支；不存在则 BLOCKED |
| `context_refs` | 是 | 固定链接/路径（含 base 的 README、报告、commit 链接） |
| `allowed_scope` | 是 | 允许写的路径前缀，逐条列出 |
| `forbidden_scope` | 是 | 明确禁区（路径 + 动作） |
| `depends_on` | 否 | 前置 task_id 列表；未 ACCEPTED 不得进入 RUNNING |
| `deliverables` | 是 | 形态 + 落点 |
| `acceptance` | 是 | 可判定条目，编号 AC-1..n；planner 可提出修改，但须 issuer / user 正式批准 |
| `sync_mode` | 否 | 默认 `NONE`；可选 `CHECKPOINT`（见 §13） |
| `planning_mode` | 否 | `FIXED` / `COLLABORATIVE`；旧任务缺失时按 `FIXED` 解释；新 Codex 任务建议显式设为 `COLLABORATIVE` |
| `status` | 是 | 见 §10，初值 `PENDING` |
| `result` | 否 | 见 §3，仅 SUBMITTED 之后写 |
| `branch` | 否 | 约定 `task/<task-id>` |
| `issue` | 否 | Issue 编号或 `none` |
| `reviewer` | 否 | 独立复核者；默认等于 issuer。不得与 executor 相同；若因工具限制相同，其自检不得触发 ACCEPTED，最终由 issuer 或用户指定独立方验收 |
| `supersedes` | 否 | 被替代的 task_id |
| `claimed_by` | 否 | 领取端；仅本人可 `start` / `submit` |
| `claimed_at` | 否 | 领取时间（ISO 8601 带时区） |
| `artifact_sha` | 否 | **成果提交**：交付物所在 commit（v1.2） |
| `receipt_sha` | 否 | **回执提交**：RECEIPT.md 所在 commit，由外部（TASK.md）记录（v1.2） |
| `remote_head_sha` | 否 | **观测值**：推送后 `ls-remote` 读到的远端头（v1.2，不参与验收判定） |
| `head_sha` | 否 | 兼容别名 = `artifact_sha`；两者同时存在必须相等（v1.2） |
| `updated_at` | 是 | 最后状态变更时间 |

`base_commit` 语义：执行端 push 前必须能 `cat-file -e <base>^{commit}`；远端基线解析失败 → 停，不猜。

**三 SHA 规则（v1.2，§9 新增）**：
1. `artifact_sha` 必须能在本仓解析为 commit，且是交付分支 HEAD 的祖先；`== base_commit` 视为无成果。
2. `receipt_sha` 必须含有该任务的 `RECEIPT.md`，其 blob 必须等于当前回执内容（防止指向旧版回执），且 `artifact_sha` 是它的祖先。
3. **禁止 SHA 自引用**：`receipt_sha` 不得写在 `RECEIPT.md` 内部（回执无法包含自己所在提交），只能由外部记录在 `TASK.md`。
4. `remote_head_sha` 只是观测值，与 `artifact_sha` 不同不构成错误（远端可能已含回执提交）。
5. 无 git 仓库时 `submit` 拒绝（fail-closed），不做"看起来像 SHA 就通过"的降级。

## 10. 生命周期状态机

八态，**与 §3 的验收结果正交**：`status` 说"这件事走到哪一步"，`result` 说"做得怎么样"。两者不得互相替代（`ACCEPTED` + `PARTIAL` 是合法组合）。

```
PENDING ──claim──> CLAIMED ──start──> RUNNING ──submit──> SUBMITTED
                                          │                   │
                                          │            review ├──> REVIEWING ──> ACCEPTED
                                          │                   │            └──> CHANGES_REQUESTED
                                          └──block──> BLOCKED <─┘                   │
                                                             CHANGES_REQUESTED ──start──> RUNNING
```

| 状态 | 含义 | 谁能写 | 允许转出 |
|---|---|---|---|
| `PENDING` | 已发布，未领取 | issuer | CLAIMED, BLOCKED |
| `CLAIMED` | 已领取，未开工 | executor | RUNNING, PENDING（释放）, BLOCKED |
| `RUNNING` | 执行中 | executor | SUBMITTED, BLOCKED |
| `SUBMITTED` | 已交回执，等审查 | executor | REVIEWING, CHANGES_REQUESTED, ACCEPTED, BLOCKED |
| `REVIEWING` | 独立复核中 | reviewer（若缺省则 issuer） | ACCEPTED, CHANGES_REQUESTED, BLOCKED |
| `ACCEPTED` | 终态：验收通过 | reviewer（若缺省则 issuer） | （不改；返工另发新任务） |
| `CHANGES_REQUESTED` | 需修改 | reviewer（若缺省则 issuer） | RUNNING, BLOCKED |
| `BLOCKED` | 阻塞 | 任一方 | 回原状态（须写明解除条件） |

硬约束：
1. 领取即冲突检查：`executor` 已被他端 `claimed_by` 时，后到者只能 `BLOCKED` + 报告，不得覆盖。
2. `SUBMITTED` 必须有 `RECEIPT.md`，且其中 `artifact_sha`（或兼容别名 `head_sha`）能在本仓解析、是交付分支 HEAD 的祖先（v1.2 取代"与 HEAD 一致"的旧写法）。
3. `ACCEPTED` / `CHANGES_REQUESTED` 只能由指定 reviewer 写；若 `reviewer` 缺省则由 issuer 写。reviewer 与 executor 相同时，executor 的自检只能作为建议，最终状态仍须由 issuer 或用户指定的独立方写入。
4. 状态与结果不同步时，以 `status` 为流程判据、`result` 为质量判据，冲突先报不改。
5. **角色与领取人前置校验（v1.2/v1.3）**：每个动作先验证调用方身份再验证状态——
   - issuer 动作（发布、修改授权、变更 reviewer）：`issuer` 必须等于任务 `issuer`；
   - reviewer 动作（`review` / `accept` / `changes`）：`reviewer` 必须等于调用方；若字段缺失则 reviewer=issuer；
   - planner 动作（新增/修订 `PLAN.md`）：调用方必须等于 `planner`；当 planner 与 executor 不同时，executor 只能提交 `PLAN_PROPOSAL.md`，由 planner 采纳或驳回；
   - executor 动作（`claim` / `start` / `submit`）：`executor` 必须等于任务 `executor`（或任务声明 `any`），且 `start` / `submit` 还要求 `claimed_by` 等于调用方；
   - 违反一律拒绝（退出码 3），且不得先写文件再报错。
   - 这是**逻辑角色**校验，不是身份认证：真实身份由 GitHub 账号、提交作者与审查留言承载。协议不引入密钥或令牌。
6. **dry-run 必须无写入（v1.2）**：所有写动作支持 `-DryRun`，dry-run 下状态、索引、REVIEW/RECEIPT 一律不落盘；`accept` / `changes` 必须与 `review` 同等传播 dry-run（不得二次起进程丢掉开关）。

**与 v1.0 的映射（不新建第二套状态）**：

| v1.0 事实 | v1.1 status | result |
|---|---|---|
| 已发未做 | PENDING | （空） |
| 有报告且验收全过 | ACCEPTED | PASS |
| 有报告且有未覆盖项 | ACCEPTED（或 CHANGES_REQUESTED） | PARTIAL |
| 尝试过但结论不成立 | ACCEPTED | FAIL |
| 缺依赖未开始 | BLOCKED | BLOCKED |

历史任务（`AH-P11-01`、`AH-P12-01`）不回填状态机，按上表视为 `ACCEPTED`，仅在报告里注明"映射值，非当时记录"。

## 11. Issue 协作面（可选）

- 标题：`[TASK] <task-id> — <objective 短句>`
- 标签：`ai-hub/task`、`ai-hub/status:<小写状态>`、`ai-hub/executor:<名字>`
- 正文：直接贴 §12 的 TASK 模板填充版。
- 领取留言：`CLAIMED by <executor> | base <sha7> | branch task/<id>`
- 提交留言：`SUBMITTED by <executor> | head <sha7> | result <PASS|PARTIAL|FAIL|BLOCKED> | receipt <repo 路径>`
- 审查留言：`REVIEW <ACCEPTED|CHANGES_REQUESTED> by <reviewer> | items <n> | next <一句话>`
- 标签变更滞后于 `TASK.md` 时不追责：以 git 里的 frontmatter 为准。

## 12. 任务与回执模板

见 `docs/collab/templates/`：
- `TASK.md` — 任务包
- `RECEIPT.md` — 执行端回执（v1.0 §3 字段 + v1.1 增补）
- `REVIEW.md` — 独立验收审查
- `PLAN.md` — 协作规划任务的初始计划与修订日志（`planning_mode: COLLABORATIVE` 时使用）
- `PLAN_PROPOSAL.md` — executor 与 planner 不同时，执行端提出的计划变更建议

回执必含 12 组字段：`task_id, status, result, base_sha, artifact_sha, branch, changed[], evidence[], artifacts[], sync{local_commit, remote_push}, workspace_state, not_done[], open_questions[]`。
`artifacts[]` 每条给"仓库相对路径 + commit SHA"，缺 SHA 视为未交付。

v1.2 增补：
1. 回执用 `artifact_sha` 指成果提交；`head_sha` 仅作旧版兼容，出现时按 `artifact_sha` 解释。
2. **回执内不得出现 `receipt_sha`**（自引用）；回执自身的提交由 `TASK.md` 的 `receipt_sha` 记录，属外部记录。
3. `submit` 的顺序固定：先校验回执字段（`task_id` / `result` / `executor` / `branch` / `artifact_sha` 与入参一致）与 SHA（存在、祖先、回执提交含该文件），全部通过后才写 `SUBMITTED`；任一不通过保持 `RUNNING`。
4. 审查文件 `REVIEW.md` 记录 `artifact_sha`（被审成果）与 `verdict`，正式审查意见引用固定 `artifact_sha` 的链接，不引用"最新 HEAD"。

## 13. 同步与安全（R2 / R3 / R5 口径）

**三态分离**，任一动作不隐含另一动作：

| 动作 | 触发 | 默认 |
|---|---|---|
| 本地导出/改文件 | 任务允许范围 | 开 |
| 本地 git 提交 | 完成任务包 | 开（分支内） |
| 远端 push | 用户显式授权 + `sync_mode: CHECKPOINT` | **关（NONE）** |

`CHECKPOINT` 授权条件（全部满足才可推）：白名单存在且路径全在其中；precheck PASS；history-scan PASS（含首次推送全历史）；push URL 唯一且等于授权 URL；**fetch URL 与 push URL 一致**（v1.2 起为硬条件，见 R3）；目标仓库可见性符合授权（AI-Hub 协作仓为 public，知识类导出仓必须 private）；分支为 `task/<task-id>`，**不得直接推 main**。

**sync_mode 与实际推送的关系（v1.2 澄清，修 v1.1 表述矛盾）**：`sync_mode` 是**任务级声明**，默认 `NONE`（只做本地提交，绝不联网写远端）。任务书写明授权、且上面六项条件全部满足时，执行端才可把该任务置为 `CHECKPOINT` 并产生一次真实推送；推送必须在回执与 `remote_head_sha` 里留证。**"协议默认 NONE" 与 "某任务实际发生过 CHECKPOINT 推送" 不矛盾**——前者是缺省值，后者是该任务的显式授权记录，两者都要写清楚，历史不得回填。

**CHECKPOINT 的领取门禁（v1.2，R12-03）**：`sync_mode=CHECKPOINT` 的任务，`claim` 必须带同步证据——先 `fetch` 并确认 `HEAD == <remote>/task/<id>`，再以 `-SyncVerified` 领取；无证据 → 拒绝（`E_SYNC_REQUIRED` / `E_SYNC_STALE`）。`NONE` 任务只保证本地协作，**跨端并发不在 NONE 的保护范围内**，这一点必须写进回执。

**R2（已提交未推送的敏感历史）**：统一复用 `adapters/doubao/history-scan.ps1`，不写第二份实现。该脚本只依赖 git，平台中立，DSH/Codex 可直接调用。`precheck.ps1` 职责不变（只查暂存区），两者串联而非互相替代。

**R3（fetch URL ≠ push URL）**：判定顺序固定为
1. `git remote get-url --push --all <remote>` 取全部 push URL；多于一条 → 拒绝。
2. 唯一 push URL 与授权 URL 归一化比较（去 `.git`、去尾斜杠、小写）；不等 → exit 4。
3. `git remote get-url <remote>` 取 fetch URL；**与 push URL 不一致 → exit 4 阻塞**（v1.2 由 WARN 升级为硬拦截：不一致会让"以为推到 A、实际推到 B"成立；杜绝方式是把 remote 配好，而不是加免责开关）。
4. **目标仓库以 push URL 为准**，不以 remote 名称（`origin`）判断；重写规则：只认显式授权的那一条 URL，`insteadOf` 之类的隐式重写一律视为不可信。
5. 推送被远端拒绝（non-fast-forward）→ 停止，记录远端实际 SHA，**不 force、不 reset 他端提交**；由 issuer 决定后续。

**R5（PowerShell 5.1 `-File` 多值截断）**：多值白名单**必须**用 `-Command` + 数组字面量（`-AllowPath @('.ai/','docs/')`）。`-File` 形态会把 `'.ai/','docs/'` 拼成单值，表现为反向误判（全部越界）。脚本入口若发现单个白名单条目含 `,`，直接 exit 2，不静默降级。

**硬禁止**（v1.1 继续有效，且对任一端成立）：force push；自动合并 main；清除他端未提交修改（`reset --hard` / `checkout -- .` / `clean -fd`）；上传凭据与个人敏感数据；改仓库可见性。

## 14. 并发隔离

1. 同端同工作区同一时刻只允许一个 active task；切任务必须先把当前任务推到 `SUBMITTED` 或 `BLOCKED`。
2. 跨端并发用**独立分支**（`task/<task-id>`）隔离；同一 clone 内并发用 `git worktree add`，不共享索引。
3. 发现他端未提交修改：记录路径与 `git status` 摘要，**不 stash、不 checkout、不 commit**；必要时另开 worktree。
4. 分支合并由 issuer 在人工审查后决定；执行端不合并 main、不删他人分支。

v1.2 增补（R12-03，已验证口径）：
5. **双执行端同时领取**：用隔离 clone（或 worktree）验证，不用锁服务、不加文件锁。
   - `NONE` 任务：两个 clone 各自 `claim` 可能都成功，属预期——NONE 只保证本地协作，冲突靠 `claimed_by` 回读发现。
   - `CHECKPOINT` 任务：`claim` 必须带 `-SyncVerified`，且 `HEAD == <remote>/task/<id>`；未同步 → `E_SYNC_STALE`；已同步但他端已领 → `E_STATE`（拒绝，不覆盖）。
6. **非快进即停**：推送被拒说明远端已有他端提交。停止 → 记录远端实际 SHA → 交 issuer 决定（重开分支或在任务分支上合并），**不得 force push、不得 reset 他端提交**。
7. **远端任务发现**：按任务 ID 直接定位 `refs/heads/task/<id>`（`taskctl -Action remote -TaskId <id>`），或枚举 `refs/heads/task/*` 找待办（`taskctl -Action remote`）。不得假设只有 `main` 上有事务。
8. **依赖读批准版本**：`start` 检查 `depends_on` 时，依赖任务必须是 `ACCEPTED`，且其工作区文件不得脏（脏 = 未提交改动，不是批准版本）；依赖的 `artifact_sha` 必须在本地可解析。

## 15. 版本与兼容

- v1.3 向后兼容 v1.2：旧任务缺少 `planner` / `reviewer` 时分别默认为 issuer；缺少 `planning_mode` 时按 `FIXED` 处理，不追溯赋予动态计划权限。
- v1.2 及以前任务包缺失字段按原规则读（`sync_mode=NONE`、`depends_on=[]`、`status=PENDING`、`result=空`）。
- 旧 Skills 不受影响：`github-checkpoint-sync` 语义未改，v1.1 只增加"任务层"（谁发给谁、走到哪一步），不改"检查点层"（怎么提交/推送）。
- 修改协议需在 `memory\DECISIONS.md` 追加记录，并同步本文件版本号与 `protocols/CHANGELOG.md`。


---

## 17. 共同规划与动态计划修订（v1.3）

### 17.1 适用方式

- `planning_mode: FIXED`：计划按 TASK.md 固定执行；发现问题可报告，但不得自行改变关键路线。
- `planning_mode: COLLABORATIVE`：允许 planner 与 executor 在执行中根据现场证据调整计划。新建 Codex 工程任务时建议显式启用。
- `planner` 是计划维护者；`executor` 是实际执行者。两者可以是同一个端口（例如 Codex 同时规划和执行），也可以不同。
- ChatGPT 与 Codex 是项目级共同规划端，但单个任务的正式权限仍由 TASK.md 明确分配。不得仅凭“共同上游”称谓推断写入、推送或系统权限。

### 17.2 planner / executor 可自主调整的事项

在 objective、allowed_scope、forbidden_scope、acceptance、预算和数据边界均不变的前提下，planner / executor 可：
1. 调整执行顺序、子任务拆分、工具选择、实验设计和实现路径；
2. 根据新证据替换不成立的技术假设或候选方案；
3. 增加、合并或取消低风险、可逆且仍在授权范围内的工作项；
4. 更新里程碑、预计耗时、验证方法与回滚步骤；
5. 先推进不受阻的独立子任务，不因单个局部问题冻结整个任务。

上述调整不需要逐项向用户申请，但必须留有计划修订记录并及时通知协作方。

### 17.3 必须请求正式变更的事项

以下内容不得由 planner / executor 单方面修改：
- 用户目标、价值取向或任务 objective；
- allowed_scope / forbidden_scope、数据来源、隐私等级及对外传输范围；
- 权限、凭据、系统设置、网络暴露、额外费用或资源预算；
- 删除、迁移、覆盖、合并 main、强推等高风险或不可逆操作；
- 验收标准、成功定义、对用户承诺的交付物；
- 项目全局架构、长期自动化行为或其他任务的既有授权。

遇到上述事项，先记录 `CHANGE_REQUEST`（原因、证据、影响、替代方案、待决策项），继续可独立完成的授权内工作；不得把计划提案当作已获批准。

### 17.4 计划更新与协商回路

`planning_mode: COLLABORATIVE` 的任务在任务分支内维护 `PLAN.md`，建议包含：
- 当前目标与固定约束；
- 已知事实、假设及其证据等级；
- 当前方案、备选方案及选择理由；
- 工作项、负责人、依赖、验收点；
- 风险、回滚与待决策项；
- 追加式修订日志。

每次实质计划变化追加一条记录：版本 / 时间 / 触发证据 / 原计划 / 新计划 / 范围与验收影响 / 风险 / 是否需要批准。不得静默覆盖旧决策。

协作步骤：
1. Codex 或指定 planner 发现新事实后，先更新任务分支中的 `PLAN.md`，标注 `PLAN_UPDATE`；若超出授权则标注 `CHANGE_REQUEST`。
2. 通过任务分支固定链接向 ChatGPT 报告变化、证据、取舍与具体问题；不要求用户搬运长报告。
3. ChatGPT 独立评估，可接受计划、提出反例/替代方案、要求补充证据或指出需要用户决策的事项；意见写入 `PLAN-REVIEW.md` 或正式 `REVIEW.md`。
4. planner 结合反馈继续讨论并更新计划；不同意见可以并列保留，不强制制造共识。
5. 实际完成后，executor 按原协议提交 RECEIPT；reviewer 独立验收。计划被接受不等于执行成果已验收。

### 17.5 证据与状态标记

计划文档必须区分：
- `PROPOSED`：提出，尚未采纳；
- `ADOPTED`：在原授权内采纳；
- `IMPLEMENTED`：已实施，但未必验证；
- `VERIFIED`：已有实际证据验证；
- `CHANGE_REQUESTED`：超出授权，等待 issuer / user 决定。

Codex 可以主动质疑 ChatGPT 的研究结论；ChatGPT 也可以质疑 Codex 的工程判断。双方均应引用固定提交、Diff、日志或可复现实验，不以模型身份或“上游/下游”标签替代证据。

### 17.6 角色权限不等于权限扩张

- Codex 获得共同规划权、任务拆分权和授权范围内的计划调整权；不因此自动获得仓库管理员、系统管理员、凭据管理或用户最终决策权。
- Codex 可在任务明确授权范围内向豆包 / DSH 分派子任务；每个子任务仍须独立 TASK、范围、依赖、验收与同步授权。
- ChatGPT 保留跨对话研究引导和独立验收角色；可与 Codex 讨论并共同优化方案，不要求 Codex 对 ChatGPT 的方案机械服从。
- 用户可随时调整角色、规划模式和授权范围；当前明确指令优先。

## 18. 版本

- v1.3 / 2026-12-04：建立 ChatGPT / Codex 共同规划模式；新增 planner / reviewer / planning_mode 角色字段；允许任务范围内动态计划修订；明确变更请求边界、PLAN.md 协商回路及向后兼容规则。


## 19. 历史版本记录

- v1.2 / 2026-11-28 / AH-P12-A-R1：§9 字段数修正（19→21→24）与三 SHA 规则（`artifact_sha` / `receipt_sha` / `remote_head_sha`，`head_sha` 降为别名，禁止自引用）；§10 增加角色/领取人前置校验与 dry-run 无写入；§12 回执字段与 submit 顺序；§13 fetch≠push 升级为硬拦截、CHECKPOINT 领取门禁、sync_mode 与实推关系澄清；§14 并发（双 clone、非快进即停、远端任务发现、依赖批准版本）。
- v1.1 / 2026-11-28 / AH-P12-A：新增 §8–§15（双向协作、任务包、生命周期、Issue 面、模板、同步安全口径、并发隔离、兼容）；§0–§7 与 v1.0 一致。
- v1.0 / 2026-11-28 / 依据 AI-Hub Phase 1 实践制定。
