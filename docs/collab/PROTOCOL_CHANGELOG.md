# AI-Hub 协议变更记录

## v1.2 — 2026-11-28（AH-P12-A-R1，对应 REVIEW.md R12-01..R12-04）

修订（§0–§7 一字未动，§8/§11/§15 未动）：

- §9：字段表按实际实现校正为 **24 项**（v1.1 写"19 字段"是笔误，实际 21）；新增 `artifact_sha` / `receipt_sha` / `remote_head_sha`，`head_sha` 降为 `artifact_sha` 的兼容别名；新增"三 SHA 规则"5 条（存在性、祖先关系、回执 blob 一致、禁止自引用、无 git fail-closed）。
- §10：硬约束由 4 条增至 6 条。新增角色与领取人前置校验（issuer 动作只认 issuer；executor 动作只认 executor + `claimed_by`，并声明这是**逻辑角色**而非身份认证），以及 dry-run 无写入（`accept`/`changes` 必须传播 `-DryRun`）。`SUBMITTED` 判据由"head_sha 等于分支 HEAD"改为"`artifact_sha` 可解析且为分支祖先"。
- §12：回执字段表换为 12 组并新增 4 条 v1.2 说明（`artifact_sha` 指成果提交；回执内禁止 `receipt_sha`；`submit` 先校验后改状态；审查引用固定 `artifact_sha` 而非"最新 HEAD"）。
- §13：R3 第 3 步由"fetch≠push 打印 WARN"升级为 **exit 4 硬拦截**；新增 CHECKPOINT 领取门禁（`-SyncVerified` 且 `HEAD == <remote>/task/<id>`）；新增"sync_mode 与实际推送关系"澄清（默认 NONE 与某任务实推 CHECKPOINT 不矛盾，历史不得回填）；新增 non-fast-forward 即停条款。
- §14：新增 4 条并发口径（双 clone/worktree 验证、非快进即停、按任务 ID 定位远端分支与枚举 `task/*`、依赖须读批准版本）。
- §16：新增 v1.2 版本条目。

适配层同步：`checkpoint-sync.ps1` 增加 fetch/push URL 不一致硬拦截；`taskctl.ps1` 升至 v1.2（12 动作、角色校验、三 SHA、同步门禁、远端发现）；回归 31 项（正向 14 + 负面/并发 17）。

## v1.1 — 2026-11-28（AH-P12-A）

新增章节（§0–§7 与 v1.0 逐字一致）：

- §8 双向协作模型：任一端可同时是 issuer / executor；三通道（Issue / `.ai/tasks/` / 本地工作区），git 为唯一事实来源。
- §9 任务 ID 规范与任务包字段表（19 个字段，含 `base_commit`、`allowed_scope`、`depends_on`、`sync_mode`）。
- §10 八态生命周期状态机 + 与 PASS/PARTIAL/FAIL/BLOCKED 正交的规则 + v1.0 映射表（历史任务不回填）。
- §11 Issue 协作面（标题/标签/四类留言格式，Issue 可缺省）。
- §12 回执与审查模板（`protocols/templates/`）。
- §13 同步与安全：三态分离、CHECKPOINT 六项条件、R2 复用 history-scan、R3 push URL 判定顺序、R5 `-Command` 强制形态、硬禁止清单。
- §14 并发隔离：单工作区单 active task、分支/worktree 隔离、不碰他端未提交修改。
- §15 兼容性：v1.0 任务包缺字段默认值、旧 Skill 语义不变。

未改动：§0–§7（角色边界、任务包基线、回执基线、十条硬规则、回流条件、与 github-checkpoint-sync 的衔接）。

## v1.0 — 2026-11-28

初版：单向执行协议（上游定义验收、下游执行并出 PASS/PARTIAL/FAIL/BLOCKED 证据），依据 AI-Hub Phase 1 实践制定。
