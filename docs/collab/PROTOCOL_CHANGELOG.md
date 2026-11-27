# AI-Hub 协议变更记录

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
