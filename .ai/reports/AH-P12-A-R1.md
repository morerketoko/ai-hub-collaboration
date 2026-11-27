# AH-P12-A-R1 · 审查意见修订报告

- 任务：AH-P12-A（修订轮 R1，不另建任务 ID、不新建 Skill）
- 审查输入：`task/AH-P12-A` 上的 `5a1962de4e0feab26336a89dee2e4ce45b8d0dff`（`checkpoint(AH-P12-A): publish upstream R1 review and changes requested`）
- 审查文件：`.ai/tasks/AH-P12-A/REVIEW.md`（verdict=`CHANGES_REQUESTED`，result_confirmed=`PARTIAL`）
- 审查基线：`42228be6f54f4ad9efa9e776285d449e45e479d7`；被审成果：`84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6`
- 执行端：豆包（本机 Windows / pwsh 7 + Windows PowerShell 5.1 / git 2.47.1）
- 结论：**四条必须修复全部落地并有负面/并发测试；31 项回归 PASS 31 / FAIL 0**。未改 main、未强推、未动他端修改。

## 1. 做法概览

| 环节 | 实际动作 |
|---|---|
| 取最新远端状态 | `git fetch origin --prune` → `42228be..5a1962d`；确认 `ls-remote` 头为 `5a1962d`、本地 clean |
| 读审查 | 读 `.ai/tasks/AH-P12-A/REVIEW.md` 全文 + `5a1962d` 对 TASK/index 的改动（status→CHANGES_REQUESTED、状态表追加一行） |
| 合并方式 | `git merge --ff-only origin/task/AH-P12-A`（快进，不产生合并提交、不覆盖上游提交） |
| 修订 | `taskctl.ps1` 重写为 v1.2；`checkpoint-sync.ps1` 加 URL 一致性硬拦截；协议 v1.2；模板三件套；DSH 说明；能力矩阵；变更记录 |
| 回归 | `adapters/shared/tests/validate-p12a.ps1` 扩到 31 项（正向 14 + 负面/并发 17），在 `F:\AI-Hub\test-workspace\p12a-sandbox` 全量重建 |
| 交付 | 沿 `task/AH-P12-A`，门禁（precheck + history-scan + push URL）通过后推送；不合并 main |

## 2. R12-01（P0）角色 / 领取人 / 状态前置校验 + dry-run

**实现**（`adapters/shared/taskctl.ps1`）：
- 动作角色表：`review/accept/changes = issuer`；`claim/start/submit = executor`；`block/show/index/validate/remote = any`；`new` 由 issuer 发起。
- `Assert-Role`：issuer 动作要求调用方 `-Issuer` == frontmatter `issuer`；executor 动作要求 `-Executor` == `executor`（或任务声明 `any`）。
- `Assert-Claimer`：`start` / `submit` 额外要求 `claimed_by` == 调用方；未领取或他端持有 → exit 3，文件不动。
- 顺序固定为 **角色 → 领取人 → 状态 → 业务校验 → 写文件**；任一不通过即退出，先写后报的路径已消除。
- `accept` / `changes` 不再二次起进程调用 `review`，改为同进程分支实现，`-DryRun` 天然传播（旧写法 `& $PSCommandPath -Action review ...` 既丢 `-DryRun`，又有 `exit N` 经调用退化的问题）。
- dry-run 统一走 `Write-TaskFile`，全部写点（新建、领取、状态、审查、索引）都受 `-DryRun` 约束。

**协议**：§10 硬约束增至 6 条，新增"角色与领取人前置校验"与"dry-run 无写入"，并明确写明：**这是逻辑角色校验，不是身份认证**；真实身份由 GitHub 账号、提交作者、审查留言承载，协议不引入令牌/密钥。

**证据**：T16（越权 review exit 3，且 `REVIEW.md` 未生成）、T18（非指定执行端 start exit 3）、T20（executor 自批 accept exit 3）、T21（RUNNING 状态 accept exit 3）、T4（二次领取 exit 3 且文件哈希不变）、T23（9 个 dry-run 动作码 `[0,0,0,0,0,0,0,0,0]`，任务树哈希与 HEAD 均未变）。

## 3. R12-02（P0）三 SHA 分离 + submit 先校验后改状态

**字段**：`artifact_sha`（成果提交）、`receipt_sha`（回执所在提交，**只写在 TASK.md**）、`remote_head_sha`（观测值），`head_sha` 保留为 `artifact_sha` 的兼容别名；frontmatter 由 21 项增至 24 项。

**校验链（submit，全部通过才写 SUBMITTED）**：
1. 结果枚举 → 角色 → 领取人 → 状态必须 RUNNING → 回执文件存在；
2. `artifact_sha` 能在本仓 `rev-parse --verify <sha>^{commit}` 解析（伪造直接 `E_SHA_MISSING`）；不得等于 `base_commit`（`E_SHA_SELF`）；必须是 HEAD 的祖先（`E_NOT_ANCESTOR`）；
3. 回执字段核对：`task_id` / `result` / `executor` / `branch` / `artifact_sha` 与入参逐项一致（`E_RECEIPT_FIELD`）；
4. 回执内出现 `receipt_sha` → `E_SELF_REF`（回执无法包含自己所在提交）；
5. 若给 `-ReceiptSha`：必须含该 `RECEIPT.md`、`artifact_sha` 是其祖先、它是 HEAD 祖先、且其 `RECEIPT.md` blob 必须等于当前工作副本（`E_RECEIPT_STALE`，防止指向旧版回执）；
6. 无 git 仓库 → 拒绝（`E_NO_GIT`，fail-closed，不做"看起来像 SHA 就通过"的降级）。

**validate** 同步检查：别名一致性（`head_sha` vs `artifact_sha`）、对象存在、祖先关系、回执 blob 一致、回执内 `receipt_sha` 自引用、索引状态与 TASK.md 一致。

**证据**：T8（伪造 SHA exit 4 且仍 RUNNING）、T9（`commit-tree` 造出的非祖先提交 exit 4）、T10（回执指向另一提交 exit 4）、T11（回执内 `receipt_sha` exit 4）、T12（三 SHA 落盘，`head_sha == artifact_sha`）、T14（篡改 TASK 的 artifact_sha → validate exit 4）、T15（旧回执 blob → validate exit 4；改成当前回执提交 → exit 0）。

## 4. R12-03（P1）并发（隔离 clone / CHECKPOINT 领取门禁 / 非快进即停）

**实现**：
- `claim` 读 `sync_mode`：为 `CHECKPOINT` 时**必须**带 `-SyncVerified`（否则 `E_SYNC_REQUIRED`），且 `HEAD` 必须等于 `<remote>/task/<id>` 的解析值（否则 `E_SYNC_STALE`）。`NONE` 任务不做门禁，协议明示"NONE 只保证本地协作"。
- 不引入锁服务、不加文件锁：并发冲突靠"分支 + 领取人 + 同步回读"发现。
- `checkpoint-sync.ps1` 推送被远端拒绝时不重试、不 force，退出码 2 并保留远端实际 SHA。

**证据**（裸仓 `conc/remote.git` + 两个 clone）：
- T24：CHECKPOINT 建单 → 无 `-SyncVerified` claim exit 3（`E_SYNC_REQUIRED`）；带开关且 `HEAD == origin/task/MOCK-C1` → claim 成功。
- T25：cloneB `fetch` 后把分支指到**旧提交**（任务已存在、但领取前状态）→ claim exit 3（`E_SYNC_STALE`）；不带开关 exit 3（`E_SYNC_REQUIRED`）；`reset --hard origin/...` 后 claim exit 3（`E_STATE`，他端已领，不覆盖）。
- T26：A 先推一提交，B 带着分叉提交再推 → `checkpoint-sync -Push` exit 2，`refs/heads/task/MOCK-C1` 在裸仓前后完全一致（证明没有 force）。

## 5. R12-04（P1）按任务 ID 定位远端 + 依赖读批准版本

**实现**：
- 新动作 `taskctl -Action remote [-TaskId <id>] [-Remote origin]`：`git ls-remote --heads <remote> refs/heads/task/<id>`（直查）或 `refs/heads/task/*`（枚举待办），输出纯 JSON `{remote, pattern, count, tasks[], lookup}`；未知 ID → exit 2。**不以 main 为唯一入口。**
- `start` 的依赖检查：依赖任务必须 `ACCEPTED`；其文件若在 git 工作区有未提交改动 → `E_DEP_DIRTY`（脏文件不是批准版本）；依赖的 `artifact_sha` 必须在本地可解析。
- Issue 仍为可选镜像（`issue: none`），本轮未接 Issue API。

**证据**：T27（枚举命中 `MOCK-C1`、直查 FOUND exit 0、未知 ID exit 2）；T22（依赖脏 → exit 3 `E_DEP_DIRTY`，恢复后 start exit 0）。

## 6. 其他裁定执行情况（REVIEW.md §其他裁定 1–10）

| # | 裁定 | 执行情况 |
|---|---|---|
| 1 | 不扩大整个根目录的 Git 白名单，仅脱敏协议与脚本镜像 | 遵守：`.ai/upload-scope.txt` 仍为 `.ai/ docs/ adapters/ README.md HANDOFF.md .gitignore`，`protocols/`、`skills/`、`scripts/` 未整体入库，只镜像到 `docs/collab/` |
| 2 | history-scan 中文路径修复可回流共享原件，不覆盖 DSH 已安装副本 | **执行了核查，结论是无回流目标**：`F:\AI-Hub\skills\shared\github-checkpoint-sync` 下只有 `SKILL.md`、`references/*`、`scripts/precheck.ps1`（`A91B9FAC…`），**不存在 `scripts/history-scan.ps1`**，SKILL.md 也未引用它；`F:\DSH\home\skills\github-checkpoint-sync\scripts` 同样无此文件。故未创建/未覆盖任何共享副本，只在 `DSH_ADAPTER_NOTES.md` §5 记录"DSH 直接调用 `adapters/doubao/history-scan.ps1`（`1EA52BA2…`），不复制第二份" |
| 3 | 未经授权的 fetch/push URL 不一致须阻塞同步 | 已升级为硬拦截：`checkpoint-sync.ps1` 中 fetch URL 与唯一 push URL 归一化后不等 → `E_URL_MISMATCH` exit 4；fetch URL 缺失同样 exit 4（原先只打印 WARN） |
| 4 | 不新增 CANCELLED 状态 | 遵守：仍为八态，`$STATUSES` 未扩 |
| 5 | HTML/ZIP 测试由 ChatGPT 负责 | 遵守：本轮未做 HTML/ZIP 写入测试，报告中列为"未覆盖（归属上游）" |
| 6 | 正式审查引用固定成果 SHA | 遵守：`REVIEW.md` 模板与 `taskctl -Action review/accept/changes` 生成的文件都写 `artifact_sha`，不再引用"最新 HEAD" |
| 7 | 修正协议字段数量、SYNC=NONE 与实际 CHECKPOINT 推送记录等矛盾 | 已修：§9 明确"v1.1 写 19 字段是笔误，实际 21，v1.2 为 24"；§13 新增"sync_mode 是任务级声明，默认 NONE；某任务因显式授权置 CHECKPOINT 并真实推送不矛盾，两者都要记录，历史不得回填" |
| 8 | 仓库公开，仅脱敏工程资产 | 遵守：测试数据全为 `MOCK-*` / `mock@example.invalid`；`index.json` 的 `root` 改为仓库相对路径（`schema_version 1.2`），不再写本地绝对路径 |
| 9 | 修状态索引与 TASK.md 一致性；索引不放本地绝对路径 | 已修：`-Action index` 生成 `schema_version 1.2`，`root` 相对化，字段含 `artifact_sha/receipt_sha`；T28 断言 `count`、逐任务状态与 TASK.md 一致、`root` 无盘符无反斜杠 |
| 10 | 14 项回归 + 负面与并发测试，报告实际命令、退出码、证据与未覆盖项 | 已做：31 项，逐项打印 `cmd: taskctl ... -> exit=N`，日志 `.ai/evidence/p12a-validation.log` |

## 7. 回归证据（31 项）

执行命令：

```powershell
pwsh -NoProfile -File F:\AI-Hub\collab\ai-hub-collaboration\adapters\shared\tests\validate-p12a.ps1
# checked 31 item(s) -> PASS 31 / FAIL 0
# RESULT: PASS
# exit 0
```

| 编号 | 断言 | 覆盖 |
|---|---|---|
| T1–T6 | 建单/按 ID 读/领取/二次领取拒绝/依赖未批准/启动 | 正向基线（沿用 v1.1 用例，补 `-Repo`） |
| T7 | 无回执 submit exit 2，状态仍 RUNNING | 回执强制 |
| T8–T11 | 伪造 SHA、非祖先、回执字段不符、回执自引用 | R12-02 负面 |
| T12–T13 | 三 SHA 落盘、validate 干净 | R12-02 正向 |
| T14–T15 | TASK 篡改、旧回执 blob | R12-02 负面 |
| T16–T21 | 越权审查、CHANGES 流转、非指定执行端起工、返工闭环、executor 自批、非法状态 | R12-01 |
| T22 | 依赖脏文件 `E_DEP_DIRTY`、恢复后可开工 | R12-04 |
| T23 | 9 个 dry-run 全 0 且树/HEAD 不变 | R12-01 |
| T24–T25 | CHECKPOINT 领取门禁、双 clone 并发 | R12-03 |
| T26 | 非快进拒推、远端头不变 | R12-03 |
| T27 | 远端任务直查/枚举 | R12-04 |
| T28 | 索引无绝对路径且与 TASK 一致 | 裁定 9 |
| T29 | v1.0 旧任务仍 VALID（WARN 降级） | 兼容 |
| T30–T31 | `-WhatIfOnly` 不动索引/HEAD；仅 `.ai/tasks` 有改动、HEAD 不变 | 门禁与主分支 |

证据日志：`.ai/evidence/p12a-validation.log`（1,188 B → 本轮重写，逐项含命令与退出码）。

## 8. 未覆盖与限制（如实列出）

1. **worktree 双开并发未实测**：并发验证用两个独立 clone（等价于"两个执行端不同机器"），`git worktree add` 场景未单独跑。
2. **身份认证未做**：角色校验是逻辑校验，无法阻止"冒用他人 `-Executor` 值"；协议已写明由 GitHub 账号与提交作者兜底，未引入密钥体系。
3. **`NONE` 并发无保护**：两个 clone 各自 claim 都会成功，冲突只能靠回读发现——这是协议承认的边界，已写入 §13/§14。
4. **HTML/ZIP 写入测试**：归属上游（裁定 5），本轮未做。
5. **Issue 面**：仍未建 Issue、未打标签（可选镜像，`issue: none`）。
6. **`remote_head_sha` 仅留证**：不参与验收判定，未与远端做自动比对（无网络门禁）。
7. **`F:\AI-Hub\protocols\`、`skills\`、`scripts\` 仍不在 git 内**：只有协议/模板镜像入库（裁定 1）。

## 9. 脚本改动清单

| 文件 | 大小 | 改动 |
|---|---|---|
| `adapters/shared/taskctl.ps1` | 见 git | 重写为 v1.2：12 动作（新增 `remote`）、角色/领取人校验、三 SHA、CHECKPOINT 领取门禁、依赖批准版本、索引 schema 1.2 且 root 相对化、`accept`/`changes` 同进程实现并传播 `-DryRun` |
| `adapters/shared/tests/validate-p12a.ps1` | 见 git | 14 → 31 项；新增 git 夹具（真实 commit、`commit-tree` 非祖先、裸仓 + 双 clone）；日志逐项记录命令与退出码 |
| `adapters/doubao/checkpoint-sync.ps1` | 见 git | fetch/push URL 不一致由 WARN 改硬拦截（`E_URL_MISMATCH` exit 4），fetch URL 缺失同样阻塞 |
| `adapters/doubao/history-scan.ps1` | 未改 | 沿用 `1EA52BA2…`（中文路径修复），两侧哈希一致 |

`taskctl` 退出码：`0` OK / `2` 用法或文件错 / `3` 角色、领取、状态、依赖、同步门禁 / `4` 校验或 SHA 不通过。与门禁脚本的 `0/2/3/4/5` 语义分开，未混用。

## 10. 同步与门禁

- 分支：`task/AH-P12-A`（沿用审查要求，未另开分支、未合并 main、未强推）。
- SYNC：本轮沿用任务书授权，`sync_mode` 记录为 CHECKPOINT，仅推 `task/AH-P12-A`；推送前 precheck PASS、history-scan 干净、push URL 唯一且等于授权 URL、fetch == push。
- 具体 SHA 与门禁输出见 `.ai/tasks/AH-P12-A/RECEIPT.md`（R1 轮）与回执对话消息，避免报告自指。

## 11. 待上游复审确认的点

1. 三 SHA 中 `receipt_sha` 的"外部记录"落点（当前放 `TASK.md`，提交晚于回执一个 commit）是否符合审查预期。
2. `-SyncVerified` 目前是执行端自证（工具只校验 `HEAD == <remote>/task/<id>`），是否需要改为"必须附 `ls-remote` 原始输出"。
3. fetch≠push 已硬拦截，是否保留任何"显式授权例外"通道（当前**不留**）。
4. `CANCELLED` 维持不新增，是否在下轮补 `ABANDONED` 语义。
5. 是否把 `protocols/`、`templates/` 正式纳入入库白名单（当前只镜像到 `docs/collab/`）。
