# AH-P13-B · 豆包历史工程经验与本地环境决策增量共享

- task_id: AH-P13-B ｜ executor: doubao ｜ issuer: chatgpt
- base_commit: `534a9a024360ebd6c9bf5dc6e8651ca65d46270c`
- branch: `task/AH-P13-B` ｜ sync_mode: CHECKPOINT
- 模式：只读审计 + 增量提案；未上传聊天原文、未覆盖配置、未分发技能、未建定时任务、`main` 未动
- 结果：**PARTIAL**（AC-1 的"历史聊天归档"部分无入口，标 BLOCKED；其余按只读口径满足）

## 1. 结论

1. 本机长期记忆由 **8 个分册 + 2 个项目页**构成（约 1.1 万字），机制是"索引 + 按需读 1–2 篇"，不是全文库；本轮**一字节未写**。
2. 从豆包侧工程过程里提炼出 **12 条**可复用经验，全部去重后定位到具体分册：3 条进 `DECISIONS`、5 组进 `LESSONS_LEARNED`、2 处进 `ENVIRONMENT`、1 条流程进 `AI_WORKFLOW`，另有 2 条为"已存在，仅加判定行"。
3. 12 条里 **9 条**属"执行端自报且可复现"（E2），**2 条**有上游 PASS 记录（E2+，AH-P12-D），**1 条**为用户在场确认（E1）。无一条达到 E3 上游验收（相关任务尚未正式验收），报告不冒充 ACCEPTED。
4. **不存在已批准的聊天归档流水线**：豆包会话库、Codex `thread_history_1.sqlite`、DSH `storages` 均未打开（读取 0 字节）。因此聊天侧只能以"未授权/无入口"记录，经验来源改为 memory 分册 + 公开固定报告 + 本机实测。
5. 可安全迁移给 Codex 的能力集中在 4 个零依赖技能（checkpoint-sync、humanizer-zh、find-skills、frontend-design）；`video-note-exporter` 存在**同名不同哈希**冲突，迁移前必须先定版，不允许自动覆盖。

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
| DW-09 | PowerShell 5.1 | 中文脚本需 UTF-8 BOM；35/13 错 → 0，双宿主 31+11 一致 | E2+ | LESSONS + ENVIRONMENT |
| DW-10 | 技能不生效 | 查 frontmatter 三件事（首行 `---`、YAML 可解析、编码） | E1+E2 | 已存在，仅加三查行 |
| DW-11 | 已装≠可见 | 118 项中 49 项本会话未披露，能力矩阵按披露集合算 | E2 | ENVIRONMENT 加口径 |
| DW-12 | 并行任务 | 独立 worktree + 实时 `ls-remote`，不看 tracking 引用 | E2+ | AI_WORKFLOW 加流程 |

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
| `github-checkpoint-sync` | 可迁移 | 仅需 `git`，协议与任务包已在公开仓 |
| `humanizer-zh` | 可迁移 | 纯文本规范，零依赖 |
| `find-skills` | 可迁移 | 只读发现，零依赖 |
| `frontend-design` | 可迁移 | 设计规范，零依赖 |
| `obsidian-markdown` / `-bases` / `json-canvas` | 条件迁移 | 零依赖，但须同时带入"单向交付/不写真实库"边界 |
| `video-note-exporter` | 条件迁移 + **冲突** | DSH 侧与 hub 同名不同哈希（SR-01 DRIFT 1），先 `-Check` 定版 |
| `jiaozimianshi-jiaoan` | 条件迁移 | 与豆包 `doubao-lesson-plan` 互补，不合并 |
| `knap` / `defuddle` / `obsidian-headless` | 不可迁移 | 外部 CLI 未装，装了也只能读不能用 |
| `memory-cleanup` | 不建议 | 直接操作 Codex 会话库，属其原生能力 |
| `feishu-cli` | 不建议 | 豆包 `lark-*` 已覆盖且更新 |
| `cut-draft` | 不建议 | 绑定本机 cutcli 与草稿目录 |

冲突三条：`video-note-exporter` 未定版；豆包侧 9 个 hub 同内容副本只能作"主副本稳定"旁证，不构成分发授权；Codex 已有 9 项原生技能，直接分发会形成同名双份。本轮**未执行任何分发**，裁定权归 `AH-P13-A` 与上游。

## 6. 接手模板与脱敏案例（AC-5）

模板与案例全文见 `incremental-proposal.md` §6/§7。案例为 `KA-P20-01 R1`：上游 `CHANGES_REQUESTED` 后按 5 P0 + 1 P1 修订，公开成果 `572f805`、回执 `0eb6c28`、状态 `23bea61`（SUBMITTED/PARTIAL），自测 84/84；剩余工作为 append 降级裁定与生产信任锚，无技术阻塞。案例只写分支、SHA 与结论，不含私有仓链接与路径。

模板覆盖：状态/结果、固定成果、回执与基线、已完成带证据、剩余工作、阻塞、未提交内容、权限边界、原执行端停止确认、复跑入口。

## 7. 边界与未覆盖

| 项 | 状态 | 说明 |
|---|---|---|
| 历史聊天归档 | **BLOCKED** | 无已批准导出入口；未读取任何会话库 |
| 12 条经验的跨端普适性 | UNKNOWN | 仅 Windows + 本机版本实测 |
| `video-note-exporter` 定版 | 未决 | 需上游在 hub 与 DSH 副本间裁定 |
| 提案合并 | 未执行 | 等上游审核，避免第二真源 |
| 上游验收 | 未取得 | P12-D/SR-01/SR-02 均未 ACCEPTED，本报告只引用不冒充 |

## 8. 验收对照

| AC | 结论 | 证据 |
|---|---|---|
| AC-1 | PARTIAL / 聊天侧 BLOCKED | 证据 §1 §3；memory 10 文件哈希；会话库 0 读取 |
| AC-2 | 满足 | 12 条去重，等级标注，缺证据写"未证实" |
| AC-3 | 满足 | 提案 §3 对照 8 分册，只追加不覆盖 |
| AC-4 | 满足 | 提案 §4 迁移表 + 3 条冲突，未执行分发 |
| AC-5 | 满足 | 模板 + KA-P20-01 R1 脱敏案例 |
| AC-6 | 满足 | 人工复核 + precheck PASS；history-scan 于推送时执行 |
| AC-7 | 满足 | 独立 worktree/分支、回读 SHA、`main` = `0c80361` 未变 |

## 9. 建议

上游可先合并 **DW-01/04/06/09/12** 五条（纯工程、可复现、与现有分册无冲突）；DW-07/08 涉及安全策略，建议与生产启用一并裁定；DW-02/03/05 适合并入"测试设计"统一章节，避免碎片化。
