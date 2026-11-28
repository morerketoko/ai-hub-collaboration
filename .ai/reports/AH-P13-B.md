# AH-P13-B · 豆包历史工程经验与本地环境决策增量共享

- task_id: AH-P13-B ｜ executor: doubao ｜ issuer: chatgpt
- base_commit: `534a9a024360ebd6c9bf5dc6e8651ca65d46270c`
- branch: `task/AH-P13-B` ｜ sync_mode: CHECKPOINT
- 模式：只读审计 + 增量提案；未上传聊天原文、未覆盖配置、未分发技能、未建定时任务、`main` 未动
- 结果：**PARTIAL**（R1 修订后维持；AC-1 聊天侧无入口、AC-6 曾因历史提交脱敏问题判 FAIL 已补救但历史不可消除）
- R1 修订：2026-11-28，回应 `REVIEW.md`（CHANGES_REQUESTED，2 PASS / 4 PARTIAL / 1 FAIL）。新增 `privacy-remediation.md`，修正 4 处误导性结论，补齐 40 位 SHA 与回执 12 组字段；未重写历史、未强推、`main` 未动。

## 1. 结论

1. 本机长期记忆由 **8 个分册 + 2 个项目页**构成（约 1.1 万字），机制是"索引 + 按需读 1–2 篇"，不是全文库；本轮**一字节未写**。
2. 从豆包侧工程过程里提炼出 **12 条**可复用经验，全部去重后定位到具体分册：3 条进 `DECISIONS`、5 组进 `LESSONS_LEARNED`、2 处进 `ENVIRONMENT`、1 条流程进 `AI_WORKFLOW`，另有 2 条为"已存在，仅加判定行"。
3. 12 条证据等级：**11 条 E2**（执行端自报、可复现但未经上游复跑）、**1 条 E1**（用户在场确认，DW-10）。**0 条 E3**——`AH-P12-D` 报告里的 "PASS" 是执行端自评，该任务仍为 `SUBMITTED`，不构成上游验收。
4. **不存在已批准的聊天归档流水线**：豆包会话库、Codex `thread_history_1.sqlite`、DSH `storages` 均未打开（读取 0 字节）。因此聊天侧只能以"未授权/无入口"记录，经验来源改为 memory 分册 + 公开固定报告 + 本机实测。
5. 可迁移能力评估为**声明级**：`github-checkpoint-sync` 依赖 `git` + PowerShell 适配脚本，不是零依赖；`humanizer-zh`/`find-skills`/`frontend-design` 无外部 CLI 依赖。`video-note-exporter` 存在**同名不同哈希**冲突，迁移前必须先定版，不允许自动覆盖。

## 2. 审计范围与方法（AC-1）

| 对象 | 方式 | 结果 |
|---|---|---|
| `memory/` 8 分册 + 2 项目页 | 只读，逐文件哈希 | 10 个文件，哈希见证据 §1 |
| `skills/_registry.json` | 只读解析 | 23 条（B 9 / C 11 / D 1 / E 2） |
| `scripts/Sync-Skills.ps1` | 只读源码，不执行 | 存在前置守卫；本轮未跑 `-Check`/`-Apply` |
| 豆包会话库 | 未打开 | 0 字节读取 |
| Codex 会话库 | 未打开 | 0 字节读取 |
| DSH 工作区登记 | 未读 | — |
| 笔记交付机制 | 读源码 | `New-CompassNote.ps1`：正文哈希 + 标题双判、`SKIP`/`POSSIBLE_OVERLAP` |
| 公开任务报告 | `git show <sha>:<path>` 只读 | P12-D / SR-01 / SR-02 / KA-P20-01 |
| 私有实现证据 | 只读，不发布 | quotepath 修复点 2 处；自测 `84/84` |

判定口径：**"文件存在"≠"可用"≠"已验证运行"**。本轮不调用任何有副作用技能证明可用。

## 3. 增量提案概览（AC-2 / AC-3）

完整条目（含未证实事项、失效条件、证据等级、固定 SHA、落点差异）见 `incremental-proposal.md`。摘要：

| ID | 主题 | 一句话 | 等级 | 落点 |
|---|---|---|---|---|
| DW-01 | Git 中文路径 | `core.quotepath=true` 让 `git add`/范围校验失真，必须 `-c core.quotepath=false ... -z` | E2 | LESSONS 新组 |
| DW-02 | 空提交断言 | "无变化"要拆成 `--no-export` 与允许导出两态 | E2 | LESSONS 新组 |
| DW-03 | 原子写 | `os.replace` 替换链接本体，不写穿 symlink | E2 | LESSONS 新组 |
| DW-04 | 状态目录 | 预留/账本/隔离区/日志必须 gitignore，否则永 dirty | E2 | DECISIONS 追加 |
| DW-05 | 判定顺序 | 新增强校验前置会静默改写错误码契约 | E2 | LESSONS 新组 |
| DW-06 | 退出码 | 错误收集与退出码必须同源（缺 `exit` 会把 4 变成 3） | E2 | LESSONS 新组 |
| DW-07 | 在线校验 | 生产 preflight 不得默认 offline，短路会掩盖远端漂移 | E2 | DECISIONS 追加 |
| DW-08 | 信任锚 | 授权锚在仓外 + HMAC + 一次性预留，仓内审批不可信 | E2 | DECISIONS 追加 |
| DW-09 | PowerShell 5.1 | 中文脚本需 UTF-8 BOM；35/13 错 → 0，双宿主 31+11 一致 | E2 | LESSONS + ENVIRONMENT |
| DW-10 | 技能不生效 | 查 frontmatter 三件事（首行 `---`、YAML 可解析、编码） | E1+E2 | 已存在，仅加三查行 |
| DW-11 | 已装≠可见 | 118 项中 49 项本会话未披露，能力矩阵按披露集合算 | E2 | ENVIRONMENT 加口径 |
| DW-12 | 并行任务 | 独立 worktree + 实时 `ls-remote`，不看 tracking 引用 | E2 | AI_WORKFLOW 加流程 |

去重结论：`DECISIONS` 现有 6 条决策 + 3 条待决策、`LESSONS_LEARNED` 现有 7 组，与上述 12 条**无重复正文**；DW-10 属既有结论，只提"追加判定行"，不新建条目。

## 4. 与现有分册的对照（AC-3）

| 分册 | 动作 | 是否覆盖原文 |
|---|---|---|
| INDEX | 不改 | — |
| DECISIONS | 追加 3 条（DW-04/07/08） | 否 |
| LESSONS_LEARNED | 追加 5 组 + 2 行 | 否 |
| ENVIRONMENT | 追加 2 处口径 | 否 |
| AI_WORKFLOW | 追加 1 条流程 | 否 |
| PROJECT_INDEX / VAULT_RULES / USER_PREFERENCES / projects | 不改 | — |

本轮**不建第二记忆库**、不建并行索引、不改 `_registry.json`，提案文件只存在本任务路径，等上游审核后择条合并。

## 5. 可迁移能力与冲突（AC-4）

| 能力 | 判定 | 关键理由 |
|---|---|---|
| `github-checkpoint-sync` | 可迁移（非零依赖） | 需 `git` + `taskctl/checkpoint-sync/precheck/history-scan` 四个 PowerShell 脚本，且要兼容 5.1/7 |
| `humanizer-zh` | 可迁移 | 纯文本规范，无外部 CLI 依赖 |
| `find-skills` | 可迁移 | 只读发现，无外部 CLI 依赖 |
| `frontend-design` | 可迁移 | 设计规范，无外部 CLI 依赖 |
| `obsidian-markdown` / `-bases` / `json-canvas` | 条件迁移 | 无外部 CLI 依赖，但须同时带入"单向交付/不写真实库"边界 |
| `video-note-exporter` | 条件迁移 + **冲突** | DSH 侧与 hub 同名不同哈希（SR-01 DRIFT 1），先 `-Check` 定版 |
| `jiaozimianshi-jiaoan` | 条件迁移 | 与豆包 `doubao-lesson-plan` 互补，不合并 |
| `knap` / `defuddle` / `obsidian-headless` | 不可迁移 | 外部 CLI 未装，装了也只能读不能用 |
| `memory-cleanup` | 不建议 | 直接操作 Codex 会话库，属其原生能力 |
| `feishu-cli` | 不建议 | 豆包 `lark-*` 已覆盖且更新 |
| `cut-draft` | 不建议 | 绑定本机 cutcli 与草稿目录 |

> 表内全部为**声明级**判断：只读 `SKILL.md` 与注册表，未在任何一端实际装载/执行；"可迁移"不等于"已验证可运行"。

冲突三条：`video-note-exporter` 未定版；豆包侧 9 个 hub 同内容副本只能作"主副本稳定"旁证，不构成分发授权；Codex 已有 9 项原生技能，直接分发会形成同名双份。本轮**未执行任何分发**，裁定权归 `AH-P13-A` 与上游。

## 6. 接手模板与脱敏案例（AC-5）

模板与案例全文见 `incremental-proposal.md` §6/§7。案例为 `KA-P20-01 R1`：上游 `CHANGES_REQUESTED` 后按 5 P0 + 1 P1 修订，公开成果 `572f8059e3c5fe3468dbaf274f397c811a06c846`、回执 `0eb6c28363942b9513e1a7d717b57e1c41b67f78`、状态 `23bea61e84b028e9e1e8afa45f3e0bf3764a9535`（SUBMITTED/PARTIAL），自测 84/84；剩余工作为 append 降级裁定与生产信任锚，无技术阻塞。案例只写分支、SHA 与结论，不含私有仓链接与路径。

模板覆盖：状态/结果、固定成果、回执与基线、已完成带证据、剩余工作、阻塞、未提交内容、权限边界、原执行端停止确认、复跑入口。

## 7. 边界与未覆盖

| 项 | 状态 | 说明 |
|---|---|---|
| 历史聊天归档 | **BLOCKED** | 无已批准导出入口；未读取任何会话库 |
| 12 条经验的跨端普适性 | UNKNOWN | 仅 Windows + 本机版本实测 |
| `video-note-exporter` 定版 | 未决 | 需上游在 hub 与 DSH 副本间裁定 |
| 提案合并 | 未执行 | 等上游审核，避免第二真源 |
| 上游验收 | 未取得 | P12-D/SR-01/SR-02 均未 ACCEPTED，本报告只引用不冒充 |
| 公开历史路径暴露 | **已知，未处置** | 本分支 `f891f2aeeb3b05332418eaf3c7316d0930740073` 有 1 文件 2 行；基线树另有 46 文件 378 处，均未改写，需 owner 决策（见 §8） |

## 8. R1 修订：脱敏事件、补正与状态证据

### 8.1 泄漏范围（AC-6 FAIL 的直接对象）

| 项 | 值（不回显原路径） |
|---|---|
| 提交 | `f891f2aeeb3b05332418eaf3c7316d0930740073` |
| 文件 | `.ai/tasks/AH-P13-B/incremental-proposal.md` |
| Blob | `b5494a2349fe…`（该提交内的旧版） |
| 命中 | 第 3 行、第 134 行，各 1 处盘符路径前缀（类别：本地绝对路径） |
| 敏感值 | **无**。同批扫描 `AKIA`/`ghp_`/`sk-`/`PRIVATE KEY`/`xox*` 模式在 base..HEAD 全部 8 个提交命中 0 |
| 为何仍不合格 | 脱敏提交 `32ce826b7382aabbe797e0fef8d0be8ef964070d` 只改当前文件；旧 blob 仍在公开历史中，`history-scan` 只查"待推提交"故 PASS 不充分 |

### 8.2 已做的补救（不声称消除历史）

1. 当前工作树全部任务文件重扫：6 个文件命中 **0**（提案、报告、回执、REVIEW、TASK、证据）。
2. 全部新增提交重扫（8 个）：仅上述 1 提交 2 处路径，无凭据。
3. 未执行任何重写：无 `filter-branch`、无 `rebase`、无 force push、未删分支、未改可见性；`main` 仍为 `0c803610e3194ab359fa7877750206950064fba0`。
4. 完整记录与 owner 决策选项见 `.ai/tasks/AH-P13-B/privacy-remediation.md`。

### 8.3 需 owner 决策的历史暴露

- 本任务引入：1 提交 / 1 blob / 2 行。
- **基线已存在**：`534a9a024360ebd6c9bf5dc6e8651ca65d46270c` 树内 46 个文件 378 处同类路径（多为证据日志与 Phase 1 报告），非本任务引入，本轮未修改这些文件。
- 两条都只能由 owner 决定：保留并接受、授权一次性历史重写并通知协作方、或归档该分支。执行端不得自行选择。

### 8.4 结论补正

| 原表述 | R1 更正 |
|---|---|
| DW-03"原子替换 + no-clobber 即可" | 原子替换只解决写穿与半截文件；`exists→replace` 仍有 TOCTOU，无 CAS/文件锁，并发下 last-writer-wins |
| DW-09/DW-12 标 "E2+ 上游 PASS" | 降为 E2；P12-D 的 PASS 是执行端自评，任务 `SUBMITTED` 未验收 |
| "4 个零依赖技能" | 改为"无外部 CLI 依赖"；checkpoint-sync 依赖 4 个 PowerShell 脚本 |
| AC-5"满足" | 仅"模板 + 历史案例"层满足，未做真实接手演练 |
| AC-6"满足" | 改判 **PARTIAL**：补救已提交，历史暴露未消除 |

### 8.5 状态与三 SHA（不伪造 RUNNING）

真实链：`PENDING`（`4aa972f57ab26057719cb1927bf8403e1143e7cd`）→ `CLAIMED`（`8ac96a1a06930708326893cbd2e2b30371902367`）→ `RUNNING`（首个周期未单独提交，仅存在于成果提交 `32ce826b7382aabbe797e0fef8d0be8ef964070d` 的 TASK.md 快照）→ `SUBMITTED`（`85a6746b4a7690be9489574cc6203ed81c681b4f`）→ `CHANGES_REQUESTED`（`d69aaf555bd7ad0cf6e5b8710925fe4086169e66`）→ **`RUNNING`（R1，独立提交 `2613799c36a585de54b34e706b9e52c0e6bf0a2f`）** → 本次重新 SUBMITTED。

首个周期缺独立 RUNNING 提交是流程偏差，不回填、不重建；R1 已按要求先落 RUNNING 再改文件。三 SHA 由 `TASK.md` 外部记录，回执内部不写 `receipt_sha`。

## 9. 验收对照

| AC | 结论 | 证据 |
|---|---|---|
| AC-1 | PARTIAL / 聊天侧 BLOCKED | 证据 §1 §3；memory 10 文件哈希；会话库 0 读取 |
| AC-2 | 满足 | 12 条去重，40 位 SHA + 等级 + 版本 + 失效条件；误导结论已更正 |
| AC-3 | 满足 | 提案 §3 对照 8 分册，只追加不覆盖 |
| AC-4 | PARTIAL | 声明级迁移表 + 3 条冲突；checkpoint 依赖已更正；未执行分发、未实测 |
| AC-5 | 满足（模板层） | 模板 + 历史案例，明确不构成接手验证 |
| AC-6 | **PARTIAL** | 当前文件与新增提交已复扫；历史 1 提交 2 行仍在，需 owner 决策；凭据 0 |
| AC-7 | PARTIAL | 独立 worktree/分支、回读 SHA、`main` 未变；首周期无独立 RUNNING 提交（已说明，不回填） |

## 10. 建议

上游可先合并 **DW-01/04/06/09/12** 五条（纯工程、可复现、与现有分册无冲突）；DW-07/08 涉及安全策略，建议与生产启用一并裁定；DW-02/03/05 适合并入"测试设计"统一章节，避免碎片化。脱敏历史问题请先给 owner 决策，不在执行端自行处置。
