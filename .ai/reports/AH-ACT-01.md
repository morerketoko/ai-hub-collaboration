# AH-ACT-01 报告 — 私有活动收件箱初始化

- 执行端：豆包（Windows 本机，完全访问模式）｜授权：`SCOPED_WRITE` / `SYNC=CHECKPOINT`（仅 `task/AH-ACT-01`）
- 基线：`0c803610e3194ab359fa7877750206950064fba0`（= TASK `base_commit`）
- 领取提交：`260f2cbd`（远端 `task/AH-ACT-01` 实读；claim 前 `ls-remote` 与本地跟踪引用一致）
- 结论：**PARTIAL** —— AC-1/2/3/4/6 达成；AC-5 仅豆包端真实验证，Codex 实际上报与 DSH/该端运行时验证未完成（未伪造）
- 成果提交：见 `TASK.md` 的 `artifact_sha`（回执同值）

## 1. 做了什么

1. **核实后新建**私有仓 `morerketoko/ai-hub-activity`：建仓前以本人账号枚举 200 个仓库 0 命中 + 直接 API 404；建后回读 `private=true`、默认分支 `activity-home`、Issues 开启、wiki/projects 关闭，分支仅 `activity-home`。
2. 仓内落地**最小实现**：`README.md`、`ACTIVITY-RULES.md`、`.github/ISSUE_TEMPLATE/activity.yml`（固定字段表单）、`scripts/new-activity.ps1`（创建+回读+去重+脱敏拒绝+离线留稿）、`probe/PROBE-20261130.md`。
3. **合成探针端到端**：无 Task ID 创建 `ai-hub-activity#1`（`[TEST]`），逐字段回读；同 `event_key` 重试返回 `DUPLICATE` 且仓库 Issue 总数仍为 1；含路径/令牌样本的正文被拒（exit 3，未发送）；目标仓不可达时 exit 2 并留本地草稿；随后关闭探针保留历史。
4. **各端规则最小增量接入**：豆包（偏好记忆 2 条）、Codex（全局 `AGENTS.md` 末尾追加 1 节）、DSH（`AGENTS.md` 末尾追加 1 节）；均为追加、原内容前缀校验通过、带本地备份。
5. 公开侧只提交脱敏设计与结论；活动正文留在私有仓，未复制进公开仓。

## 2. 验收对照

| AC | 结论 | 依据 |
|---|---|---|
| AC-1 唯一目标仓 private、权限、不覆盖、仅 `activity-home` | **PASS** | 建前：枚举 0 命中 + `gh api` 404；建后回读 `private=true`、`default_branch=activity-home`、`has_issues=true`、`has_wiki/has_projects=false`、`permissions.admin=true`；`branches=[activity-home]`；未对任何既有仓改可见性（E3/E4/E6/E13） |
| AC-2 无 Task ID 用 Issue 创建并回读，得 Activity ID；不依赖任务分支/不提交 main | **PASS** | `ai-hub-activity#1` 创建→回读 `number/state/title/url/createdAt/body/author` 一致；复用已登录 `gh`；活动仓无新分支、无 commit；协作仓 `main` 仍 `0c80361`（E7/E8/E17） |
| AC-3 正式任务仍用 taskctl 与 TASK/RECEIPT/REVIEW；活动不冒充验收；可链接正式任务 | **PASS** | 本任务自身全程走 `taskctl claim/start`→`submit`，状态机未被绕过；活动规则第 7 节明确 Activity 不授予领取/验收；正文 `related_task` 仅作主题关联（`ACTIVITY-PROTOCOL.md` §7、`ACTIVITY-RULES.md` §1/§7） |
| AC-4 各端实际规则最小增量接入并验证四类行为 | **PASS（含说明）** | 豆包 2 条偏好（既有 7 条不变）；Codex/DSH `AGENTS.md` 追加，`original_prefix_intact=True`、字符 1500→1964 / 10083→10567；四类行为实测：普通聊天未产生任何 Issue（全部 Issue = 1 条 TEST）、敏感正文 exit 3 未上传、离线 exit 2 留本地稿、重试 exit 0 不重复（E9/E10/E11/E15） |
| AC-5 至少一端真实合成探针端到端；逐端标注；Codex 优先不伪造 | **PARTIAL** | 豆包端：真实创建+回读+去重+关闭（PASS）。Codex：本机 CLI 启动失败（模型目录 JSON 缺 `supports_reasoning_summaries`，exit 1），未产生会话，**实际上报 UNVERIFIED**；DSH：规则已追加，未实跑（不代端自测）。未模拟任何端 |
| AC-6 固定 SHA、探针、部署范围与回滚；公开仅脱敏；main 与他任务不变 | **PASS** | 仓 `morerketoko/ai-hub-activity`、默认分支 `activity-home`、`1bd90d4`（初始化）/`d5d3b54`（探针记录）、`issues/1`；部署范围=3 端追加节+2 条偏好；回滚见 §7；公开仓无私有正文；`main`、`task/AH-P14-01`、`task/AH-SR-02` SHA 与开工前一致（E14/E17） |

合计：**PASS 5 / PARTIAL 1 / FAIL 0 / BLOCKED 0**。

## 3. 私有仓落点

| 文件 | 作用 |
|---|---|
| `README.md` | 定位、唯一入口、五条硬边界、可见性 |
| `ACTIVITY-RULES.md` | 完整规则：类型/严重性/字段/去重/隐私/授权/升级/回滚 |
| `.github/ISSUE_TEMPLATE/activity.yml` | 固定字段的 Issue 表单（reporter/type/severity/observed_at/summary/facts/inference/actions/evidence/next/related_task/event_key/privacy） |
| `scripts/new-activity.ps1` | 上报器：脱敏拒绝→event_key 去重→创建→回读→失败留本地草稿 |
| `probe/PROBE-20261130.md` | 合成探针记录（#1、去重、脱敏、离线、关闭） |

固定提交：`1bd90d4960e36a478487e87a5c213316126ac437`（4 文件）、`d5d3b54df2bac6fad97615e6dd393faef8824d57`（探针记录）；远端 HEAD 与本地一致（`ls-remote` 回读）。

## 4. 各端接入明细

| 端 | 通道 | 实际状态 | 回滚 |
|---|---|---|---|
| 豆包 | 会话注入的偏好记忆 | 既有 7 条未改；新增 2 条（`p1_AQUaHDZ2n9c`、`p1_AQYRNZ5_npk`） | `manage_preference deactivate` 逐条停用（软删、可审计） |
| Codex | 全局 `AGENTS.md` 追加一节 | 原 1500 字符逐字保留（`prefix_intact=True`），新增 464 字符；SHA-256 前 12 位 `F4CC2E3DA941→A61D2BD87469` | 用本地备份整文件还原，或删除追加节 |
| DSH | `AGENTS.md` 追加一节 | 原 10083 字符逐字保留（`prefix_intact=True`），新增 484 字符；SHA-256 前 12 位 `2542122AD8DB→454D201DBA59` | 同上 |
| ChatGPT | 网页端设置 | 未改 | 上游自行引用 `ACTIVITY-PROTOCOL.md` |

接入未改变沙箱、登录方式、MCP 权限或任何访问范围；未安装服务、未建定时任务。DSH 侧开工前后均未观测到其进程（`AGENTS.md` 只在会话启动读取），因此追加不构成运行中干扰，但其运行时是否加载**未验证**。

## 5. 限制与未验证

1. **Codex 实际上报 UNVERIFIED**：本机 `codex` CLI 无法启动（读取模型目录 JSON 时报 `missing field supports_reasoning_summaries`），未产生新会话，故未用 Codex 的名义创建任何 Issue，也没有代写其清理结论。最短调用语句（Codex 空闲时由用户在新会话内发出即可）：
   `用 gh 在私有仓 morerketoko/ai-hub-activity 提一条 [ACTIVITY] Issue：type=completion，summary=本机临时文件清理，facts=实际清理约 889 MB、约 310 MB 因占用留置、未动用户数据，inference=unknown，related_task=none，event_key=codex-cleanup-20261130，privacy=redacted；创建后回读并回报 Activity ID。`
2. **DSH 运行时未验证**：只做了规则文件追加，未代 DSH 领任务/发 Issue。
3. **豆包"新会话识别"未独立验证**：本轮执行端就是被写入规则的会话，自证不成立；可另开豆包会话发一句"报一条活动：…"观察是否按规则上报。
4. **"普通聊天不上报"**只能以结果证明（活动仓仅 1 条 TEST Issue，无任何对话内容），无法用统计口径量化。
5. 活动仓为 private；未验证第三方连接器读取能力（无 404/权限结论可下）。未截图、未上传原始日志。

## 6. 隐私与隔离声明

- 私有仓正文全部为合成/脱敏内容；公开仓只含规则摘要、SHA、链接与统计，不含真实绝对路径、机器标识、账号邮箱、凭据或会话内容。
- 测试产生的本地草稿（含用于负向用例的样本串）已删除；本地备份文件只存在共享备份目录，未入库、未上传。
- 未触碰：协作仓 `main`、`task/AH-P14-01`、`task/AH-SR-02`；未改任何既有仓可见性；未扩大令牌/MCP 权限；未强推；未删除历史。

## 7. 回滚

1. 豆包：停用两条活动偏好（`deactivate`）。
2. Codex / DSH：按本地备份还原 `AGENTS.md`，或删除追加的 "AI-Hub Activity 上报" 整节。
3. 停止向活动仓发 Issue；探针 Issue 已关闭但保留。
4. 私有仓与历史保留，不删仓、不删 Issue、不改可见性。

## 8. 上游待办

1. 是否接受"活动 Issue 不建分支/不提交 main"的最小实现（本任务按此落地）。
2. Codex 空闲时按 §5.1 触发一次真实上报；DSH 空闲时按同规则自测一次。
3. 是否要求活动仓增加人工归档节奏（本任务按要求**未**建自动化）。

## 9. 推送与回读

- 公开仓：`checkpoint-sync` 门禁（push URL 唯一且与授权一致、precheck PASS、history-scan 3 提交 clean）后推送 `task/AH-ACT-01`，非强制；`260f2cb..76f57b6`。
- 推送回读：`git ls-remote` = `76f57b6dae1a8cd2dd571e4d6e41c45d7e67b67a refs/heads/task/AH-ACT-01`（已写入 `TASK.md` 的 `remote_head_sha`）。
- 说明：本报告 §9 与 `TASK.md` 的回读记录产生于推送之后的**记录性提交**，因此远端 HEAD 会再前进一次；`remote_head_sha` 保留的是"推送并当场回读"的观测值，不是最终 HEAD。
- `main` 未推送、未合并：仍 `0c803610e3194ab359fa7877750206950064fba0`。
- 私有仓：远端 `activity-home` = `d5d3b54df2bac6fad97615e6dd393faef8824d57`，与本地一致。

## 10. R1 修订（2026-11-30）

审查 `REVIEW.md` R1 判 `CHANGES_REQUESTED`：阻塞项为目标仓未锁定（R1-1）与拒绝草稿保存原文（R1-3）；R1-2（Windows 路径正则）已由审查方 §9 撤回，仍按 R1-AC3 补逐样本回归。

### 10.1 修复内容

| 项 | 处理 |
|---|---|
| R1-1 目标锁定 | 删除 `-Repo` 参数，目标常量为 `morerketoko/ai-hub-activity`；任何未知参数直接失败，无 gh 调用 |
| R1-1 private 断言 | 创建前 `gh api repos/<target>` 断言 `full_name` 精确相等且 `private=true`；不存在/无权限/不可达/字段缺失 → exit 4，不创建 |
| R1-1 测试方式 | 新增 `tests/mock-gh.ps1`；离线失败通过 mock 注入，不再改写生产目标仓 |
| R1-3 拒绝草稿 | 脱敏命中时草稿只含 `event_key`/时间/命中类别/重编辑提示，不写原文；离线草稿只允许放行过脱敏的正文 |
| 退出码 | 0 成功/去重/预演；2 用法或创建失败；3 脱敏命中；4 目标仓不可用（文档与实现一致） |
| 去重（新发现） | 首次真实重试因搜索索引延迟多建 #3；改为枚举最近 200 条 Issue 本地比对 `event_key` 后，重试返回 DUPLICATE |

### 10.2 R1 验收对照

| 标准 | 结论 | 依据 |
|---|---|---|
| R1-AC1 非目标仓联网前拒绝 | PASS | 无 `-Repo` 参数；T1a/T1b：传参 exit 1，无 calls.log（E22） |
| R1-AC2 发送前确认存在且 private | PASS | T2 public / T3 缺字段 / T4 API 失败 / T5 不可达 均 exit 4 且 create=0（E22） |
| R1-AC3 路径/UNC/POSIX/邮箱/令牌拦截 | PASS | T6–T12 逐样本 exit 3；草稿无原文；终端不回显（E22） |
| R1-AC4 拒绝草稿不含原文；放行草稿可重试 | PASS | T6–T12 `rawInDraft=False`；T15 创建失败留脱敏草稿（E22） |
| R1-AC5 负向无错误提交 + 固定目标探针可用 | PASS | T2–T5 create=0；#2 真实创建+回读；同 key 重试 DUPLICATE（E23/E24） |
| R1-AC6 更新私有规则/脚本/探针；公开仅脱敏；不改 main/可见性/权限 | PASS | 私有仓 `1d874f2`；公开仅报告/协议/证据/回执；`main` 仍 `0c80361`（E25/E26） |

合计 R1：**6/6 PASS**；任务整体结果仍为 **PARTIAL**（AC-4/AC-5 的跨端运行态未验证，未伪造）。

### 10.3 本轮新发现（活动器自身）

`gh issue list --search "<event_key> in:body"` 依赖搜索索引，新 Issue 建立后数秒内检索不到，导致同 key 重试再建一条（实测 #3）。已改为本地枚举比对并复测通过；#3 如实保留并关闭标注，不删除历史。该问题属活动上报器缺陷，未升级为正式任务。
