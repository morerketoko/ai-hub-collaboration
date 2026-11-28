# HANDOFF-DESIGN · KH-PILOT-01（R1 修订，易用优先）

私有知识包"一次发布、按 ID 只读领取"的最小设计。以最短可用链路为目标，不建通用导入系统。

## 0. R1 修订要点

| 项 | 首版 | R1 修订后 |
|---|---|---|
| 交付入口 | `kh-handoff.ps1`（verify+ingest） | **只有 `tools/kh-read.ps1`**（只读领取） |
| 参数级校验器 | 兼作入口 | 降级为**回归夹具**，不触网、不写盘，只验证拒绝逻辑 |
| 入库脚本 | 交付入口之一 | 移入 `tools/_disabled/`，标注"非交付入口、不得用于真实 Vault"，本轮不加固 |
| 权限 | 要求 push | **只要求实际读权限 pull**，push 不作为必要条件 |
| 哈希来源 | 可比信封自报 | 一律对**外部固定记录**；信封自身哈希、字节数、字段也全部对记录 |
| 撤回 | 未区分 | 分支缺失=E_REVOKED；分支头前移只报 DRIFT，仍按固定 commit 读；不实际删分支 |

## 1. 复用清单（零新基础设施）

`taskctl v1.2`（状态机/三 SHA）、`checkpoint-sync v1.1`（暂存/提交/推送门禁）、`precheck`、`history-scan`、`gh` CLI（真实身份与远端）、GitHub 私有仓固定 commit、Obsidian Markdown 约定。反向导入器零调用且仍冻结。

## 2. 公开面 / 私有面

| 内容 | 公开协作仓 | 私有仓 |
|---|---|---|
| 任务、设计、审批申请、脱敏证据 | ✅ | — |
| 合成分支、合成信封、合成正文 | — | ✅ |
| 合成件 commit / 相对路径 / 完整哈希 | ✅（外部绑定所需） | ✅ |
| 真实笔记正文、标题、私有路径、真实哈希、凭据 | ❌ | ❌（本轮均不存在） |

## 3. 数据契约

外部记录（`PUBLISH-RECORD.json`）字段：`record_role=external-binding`、`task_id`、`package{package_id, classification, repo, branch, commit, root_path, files[{path,bytes,sha256,role}], expires_at, idempotency_key, allowed_actions, enabled_in_this_version}`。

信封只作**声明**，不作权限：`package_id`、`task_id`、`classification`、`source{repository,visibility_required,branch,path,bytes,sha256}`、`scope.allowed_actions`、`validity.expires_at`、`idempotency_key`。信封不自引用 commit。

## 4. 领取门禁（kh-read.ps1 实际执行顺序）

1. 读外部记录；`record_role` 必须是 `external-binding`，`task_id` 必须等于请求。
2. `gh api user` 取真实登录名；`gh api repos/<repo>` 校验：仓库标识一致、`private=true`、**`permissions.pull=true`**。
3. `gh api repos/<repo>/branches/<branch>`：缺失 → `E_REVOKED`（视为撤回）；头 ≠ 固定 commit → 打印 `WARN|DRIFT`，仍按固定 commit 读（commit 不可变，记录权威）。
4. 取 payload（Contents API，base64 解码为原始字节）：字节数、SHA256 必须等于**记录**。
5. 取信封：其自身字节数与 SHA256 也必须等于记录；再核对 `package_id`/`task_id`/`classification`、`allowed_actions ⊆ 记录批准集`、无禁用动作、两个有效期都未过期。
6. 输出 `ALLOW|OK` 与落盘目录；**不入库**。退出码 0/10/2。

本轮新增的两条实测负向：分支缺失 → `E_REVOKED`；记录任务不匹配 → `E_TASK`。

## 5. 发布门禁（沿用，未放宽）

私有仓 `private=true` + 写权限；分支非 main；**无原库历史**（orphan 根）；precheck 0；history-scan clean；push URL 唯一且与授权一致；push 后 `ls-remote` 回读。

实测教训：以 `main` 为祖先的首推会被 history-scan 全历史命中并 BLOCK（493 个既有私有文件），必须用 orphan 根，而不是放宽门禁。

## 6. 幂等

同一 `idempotency_key` 重复领取：允许、无副作用（已实测 3 次字节与哈希一致）。同一包重复入库：`SKIP`。同名异内容：`REJECT|E_CONFLICT`。判定必须对包哈希（`pkg_sha256`），不能对目标文件哈希。

## 7. 撤回语义（修正）

- 删除分支**不等于**内容消失：固定 commit 只要仍可被引用（其它分支、缓存、clone）就可能取到。因此撤回 = 私有侧删分支 + 公开侧保留记录（说明"曾发布、哈希是多少"），并**不声称彻底删除**。
- 领取方必须验证：批准状态（记录存在且绑定本任务）、有效期、当前分支头。分支被删 → 拒绝。
- 本任务**不实际删除**任何分支，只描述机制。

## 8. 已知缺口

1. 上游（ChatGPT）发布方向未验证：候选字节与发布步骤见 `candidates/CH-02-CANDIDATE.json`。
2. 真实新会话未触发（需用户），机器可复现的等价验证见报告 §3.4。
3. 入库环节按 R1 要求本轮禁用，未加固、未验收。
