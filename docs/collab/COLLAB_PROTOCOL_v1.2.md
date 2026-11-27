# 统一执行协议（EXECUTION_PROTOCOL v1.2）

适用：任意执行端之间（ChatGPT 网页端 / DSH / 豆包 / Codex）的双向任务协作。平台中立，不绑定具体 Harness。
版本关系：v1.2 = v1.1 全文保留（§0–§15）+ §9/§10/§12/§13/§14 修订（对应 AH-P12-A-R1 的 R12-01..R12-04）。未标注 v1.2 的条款与 v1.1 逐字一致。
v1.1 = v1.0 全文保留（§0–§7）+ 新增 §8–§15。v1.0 的十条硬规则一字未删。

## 0. 一句话

上游定义"什么算做完"，执行端只对"实际发生了什么"负责；没有证据的结论不算结论。

## 1. 角色边界

**上游（issuer）必须给出**
1. 任务目标（一句话，可验收）
2. 已完成的调研/知识内容（执行端不重复研究）
3. 技术方案或明确开放给执行端决定
4. 风险与禁区（不能碰的路径/不能做的动作）
5. 验收标准（可判定的条目）
6. 交付物形态与落点

**执行端（executor）负责**
1. 环境侦察（路径是否存在、工具是否可用、版本）
2. 文件与脚本操作
3. 技能调用
4. 实际执行与真实验证（命令、退出码、回读）
5. 执行报告（PASS/PARTIAL/FAIL/BLOCKED + 证据）

**默认不越界**：不扩范围、不替上游改验收标准、不擅自安装依赖/开端口/改系统配置。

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

v1.0 假设"上游只发、下游只做"。v1.1 承认**任一端口可同时是 issuer 与 executor**（ChatGPT 已具备仓库写入能力，DSH 与豆包也可发布任务）。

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

**任务包字段（TASK.md frontmatter）—— 共 24 项**（v1.1 文档写"19 字段"是笔误，实际为 21；v1.2 增 3 项，`head_sha` 降为兼容别名）：

| 字段 | 必填 | 说明 |
|---|---|---|
| `task_id` | 是 | 见上 |
| `issuer` | 是 | `chatgpt` / `dsh` / `doubao` / `user`；只有 issuer 能写审查类状态 |
| `executor` | 是 | 指定执行端；`any` = 先到先得 |
| `objective` | 是 | 一句话，可验收 |
| `base_commit` | 是 | 执行端必须从此提交派生分支；不存在则 BLOCKED |
| `context_refs` | 是 | 固定链接/路径（含 base 的 README、报告、commit 链接） |
| `allowed_scope` | 是 | 允许写的路径前缀，逐条列出 |
| `forbidden_scope` | 是 | 明确禁区（路径 + 动作） |
| `depends_on` | 否 | 前置 task_id 列表；未 ACCEPTED 不得进入 RUNNING |
| `deliverables` | 是 | 形态 + 落点 |
| `acceptance` | 是 | 可判定条目，编号 AC-1..n |
| `sync_mode` | 否 | 默认 `NONE`；可选 `CHECKPOINT`（见 §13） |
| `status` | 是 | 见 §10，初值 `PENDING` |
| `result` | 否 | 见 §3，仅 SUBMITTED 之后写 |
| `branch` | 否 | 约定 `task/<task-id>` |
| `issue` | 否 | Issue 编号或 `none` |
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
| `REVIEWING` | 上游审阅中 | issuer | ACCEPTED, CHANGES_REQUESTED, BLOCKED |
| `ACCEPTED` | 终态：验收通过 | issuer | （不改；返工另发新任务） |
| `CHANGES_REQUESTED` | 需修改 | issuer | RUNNING, BLOCKED |
| `BLOCKED` | 阻塞 | 任一方 | 回原状态（须写明解除条件） |

硬约束：
1. 领取即冲突检查：`executor` 已被他端 `claimed_by` 时，后到者只能 `BLOCKED` + 报告，不得覆盖。
2. `SUBMITTED` 必须有 `RECEIPT.md`，且其中 `artifact_sha`（或兼容别名 `head_sha`）能在本仓解析、是交付分支 HEAD 的祖先（v1.2 取代"与 HEAD 一致"的旧写法）。
3. `ACCEPTED` / `CHANGES_REQUESTED` 只能由 issuer 写，executor 不得自判。
4. 状态与结果不同步时，以 `status` 为流程判据、`result` 为质量判据，冲突先报不改。
5. **角色与领取人前置校验（v1.2）**：每个动作先验证调用方身份再验证状态——
   - issuer 动作（`review` / `accept` / `changes`）：`issuer` 必须等于任务 `issuer`；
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
- 审查留言：`REVIEW <ACCEPTED|CHANGES_REQUESTED> by <issuer> | items <n> | next <一句话>`
- 标签变更滞后于 `TASK.md` 时不追责：以 git 里的 frontmatter 为准。

## 12. 任务与回执模板

见 `protocols/templates/`（仓库镜像 `docs/collab/templates/`）：
- `TASK.md` — 任务包
- `RECEIPT.md` — 执行端回执（v1.0 §3 字段 + v1.1 增补）
- `REVIEW.md` — 上游审查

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

- v1.1 向后兼容 v1.0：v1.0 任务包缺失的新字段按默认值读（`sync_mode=NONE`、`depends_on=[]`、`status=PENDING`、`result=空`）。
- 旧 Skills 不受影响：`github-checkpoint-sync` 语义未改，v1.1 只增加"任务层"（谁发给谁、走到哪一步），不改"检查点层"（怎么提交/推送）。
- 修改协议需在 `memory\DECISIONS.md` 追加记录，并同步本文件版本号与 `protocols/CHANGELOG.md`。

## 16. 版本

- v1.2 / 2026-11-28 / AH-P12-A-R1：§9 字段数修正（19→21→24）与三 SHA 规则（`artifact_sha` / `receipt_sha` / `remote_head_sha`，`head_sha` 降为别名，禁止自引用）；§10 增加角色/领取人前置校验与 dry-run 无写入；§12 回执字段与 submit 顺序；§13 fetch≠push 升级为硬拦截、CHECKPOINT 领取门禁、sync_mode 与实推关系澄清；§14 并发（双 clone、非快进即停、远端任务发现、依赖批准版本）。
- v1.1 / 2026-11-28 / AH-P12-A：新增 §8–§15（双向协作、任务包、生命周期、Issue 面、模板、同步安全口径、并发隔离、兼容）；§0–§7 与 v1.0 一致。
- v1.0 / 2026-11-28 / 依据 AI-Hub Phase 1 实践制定。
