# HANDOFF-DESIGN · KH-PILOT-01

私有知识包"一次发布、按 ID 领取"的最小设计。全部结论来自本任务的真实实测，未达标处已标注。

## 1. 复用清单（零新生产工具）

| 能力 | 实际复用对象 | 版本/状态 |
|---|---|---|
| 状态机与任务包 | `adapters/shared/taskctl.ps1` | v1.2，八态，三 SHA 分离 |
| 检查点同步 | `adapters/doubao/checkpoint-sync.ps1` | 适配层 v1.1，默认 SYNC=NONE |
| 暂存门禁 | `precheck.ps1` | fail-closed，0/2/3 |
| 历史门禁 | `history-scan.ps1` | base..HEAD 逐提交扫描 |
| 身份/权限/可见性 | `gh` CLI（已认证） | 真实远端，非桩 |
| 包传输通道 | 私有仓独立分支 + 固定 commit | 真实 GitHub |
| 笔记工作流 | Obsidian Markdown 约定（frontmatter/标签/来源/待验证） | 仅在隔离 Vault |
| 反向导入 | Knowledge Garden 反向导入器 | **冻结未验收，本任务零调用** |

新增的只有任务目录内的最小隔离辅助实现 `.ai/tasks/KH-PILOT-01/tools/`（`kh-handoff.ps1`、`run-kh-tests.ps1`），不修改任何生产 Skill、适配层或配置。工具用途仅为把本设计固化成可复跑的判定器，不是新状态机。

## 2. 公开面 / 私有面边界

| 内容 | 公开协作仓 | 私有知识仓 |
|---|---|---|
| 任务、验收项、状态机 | ✅ | — |
| 设计、审批申请、脱敏证据 | ✅ | — |
| 合成包（标记 SYNTHETIC） | — | ✅ 独立分支 |
| 固定 commit / 相对路径 / 字节哈希（合成件） | ✅ 仅此三类，用于外部绑定 | ✅ |
| 真实笔记正文、主题、文件名、私有路径 | ❌ | ❌（本次不含） |
| 凭据、账号邮箱、原始日志、真实本地路径 | ❌ | ❌ |

公开面只出现无语义工程标识（`SYN-KH-01`、`pilot/kh-pilot-01/`）和合成内容，不含任何真实知识引用。

## 3. 最小数据契约（信封）

信封字段：`package_id`、`task_id`、`classification`、`repo`、`visibility`、`branch`、`commit`、`path`、`bytes`、`sha256`、`authorized_scope`、`expires_at`、`allowed_actions`、`idempotency_key`、`issuer`。

铁律：

1. **信封不自引用 commit**。固定 commit 与包哈希由包外的可信记录绑定（本任务用协作仓 `.ai/tasks/KH-PILOT-01/PUBLISH-RECORD.json`），领取方不采信包自报的权限或哈希。
2. 只读 UTF-8 Markdown 与受控 JSON；不执行包内命令、链接、嵌入代码；不下载任意 URL、不解压附件。
3. `idempotency_key = <task_id>/<package_id>/<sha256 前 8 位>`，领取与入库都以它判重。

## 4. 发布门禁（顺序固定，任一步非零即停）

1. `gh api repos/<repo>` → `private=true` 且 `permissions.push=true`；仓库标识必须与授权逐字一致。
2. 分支名必须等于任务批准的分支，且**不得为 main**。
3. 分支必须**不含目标仓既有历史**（orphan 根或独立 clone）。本次实测：以 `main` 为祖先的首推被 `history-scan` 逐条 BLOCK（命中私有仓 493 个既有文件），按任务 §2 停止并改为 orphan 分支，未放宽门禁、未强推、远端无残留。
4. `precheck.ps1` → 0；`history-scan.ps1` → clean。
5. push URL 唯一且等于 fetch URL，并与授权 URL 逐字一致。
6. push 后 `ls-remote --heads` 回读，SHA 必须等于本地 HEAD。
7. 回读包：按固定 commit 取 raw 内容，字节数与 SHA256 必须等于信封；连续多次拉取哈希一致、无额外副作用。

## 5. 领取门禁（新会话，仅凭任务 ID）

1. 由任务 ID 找到协作仓分支 `.ai/tasks/<id>/TASK.md` 与 `PUBLISH-RECORD.json`。
2. 校验 `status`、`claimed_by`、`sync_mode`、`branch` 与授权范围。
3. 按记录中的 repo/branch/commit/path 取包，**不接受**任何其它来源/镜像路径/同名文件。
4. 逐条校验：仓库标识、可见性、身份与 push 权限、commit 为完整 40 位且可解析、分支一致、路径相对且无越界、已下载内容哈希与字节数、分类为 SYNTHETIC、任务一致、未过期、动作为只读/沙箱入库。
5. 任一不符 → 拒绝并给原因码，零写入、零推送。

## 6. 幂等

- 同一 `idempotency_key` 重复领取：允许，不产生额外副作用（实测 3 次拉取字节与哈希一致）。
- 同一 `idempotency_key` 重复入库：返回 `SKIP|E_IDEMPOTENT`，不写第二份、不改既有文件。
- 同名但内容哈希不同：`REJECT|E_CONFLICT`，不覆盖。

判定必须读已入库文件的 **`pkg_sha256` 字段**，不能比对目标文件自身哈希——入库会注入 `pkg_commit`/`pkg_sha256`，目标文件哈希必然变化，比对它会误判冲突（首轮实测即踩到此坑，已修正）。

## 7. 失败处理与撤回

| 情形 | 处理 |
|---|---|
| 仓库/可见性/身份/权限不符 | 立即拒绝，不尝试降级或改权限 |
| commit 缺失、非法、非完整 SHA | `E_COMMIT` |
| 分支漂移（远端头 ≠ 记录） | 停止，报告实际 SHA，不自动对齐、不 force |
| 路径越界（`../`、绝对路径、镜像真实目录） | `E_PATH` / `E_LEAK` |
| 未知分类 | `E_CLASS`，只接受 SYNTHETIC 或经批准的正式分类 |
| 过期 / 任务不匹配 | `E_EXPIRED` / `E_TASK` |
| 远端不可达 | `E_REMOTE`，不本地兜底、不缓存副本冒充远端 |
| 已发布包需要撤回 | 删除私有试验分支（或保留分支并置 `expires_at` 到期），下发撤回通知；不回滚公开记录，不删证据，不 force 覆盖 |

撤回原则：**私有侧删分支 + 公开侧留记录**，使"曾经发布过什么、哈希是多少"可审计，但不让内容继续可取。

## 8. 已知缺口

- 上游连接器（ChatGPT）→ 私有仓的发布方向**未验证**：本次发布者是本地执行端（豆包）。需上游在独立复审后发布第二个合成挑战，再由新会话按任务 ID 领取（见 `PILOT-REQUEST.md`）。
- 新会话领取无法由本执行端自行发起，属外部动作。
- Knowledge Garden 无合法合成测试接口，本次只验证隔离 Vault 的笔记工作流，未触调度、成绩、卡片状态。
