---
task_id: AH-DEP-01
title: taskctl remote-first dependency verification, inline-array parsing, and read-only remote overview
status: SUBMITTED
result: PASS
issuer: chatgpt
executor: dsh
mode: CHECKPOINT
base_sha: fc0378f6a4bc710e9341f08b84e9a370831096f5
branch: task/AH-DEP-01
sync_mode: CHECKPOINT
generated_at: 2026-12-01T00:40:00+08:00
---

# AH-DEP-01 执行报告（executor: dsh）

## 1. 任务与范围

上游任务包要求对 `taskctl.ps1` 做三项增强并保持既有语义：

1. **AC-1（核心）**：`start` 的依赖校验对 `sync_mode: CHECKPOINT` 的任务改为 **remote-first** —— 以远端 `task/<dep>` 分支最新固定提交为准验证依赖（状态 ACCEPTED、task_id 一致、artifact_sha 存在且有祖先关系）；本地副本过期/缺失不得阻塞；远端缺失/无法识别/非终态/不匹配一律 fail-closed 退出码 3。
2. **AC-2**：`sync_mode: NONE` 的本地语义原样保留（含 claim 回读、dry-run 不落盘、非快进拒绝）。
3. **AC-3**：新增只读的全局任务概览能力（`remote -Overview`），不得写任何 index。
4. **AC-4**：隔离夹具测试（独立 bare 远端 + 多分支克隆）。
5. **AC-5**：标准推送门禁与 3-SHA 回执。
6. **R1**：内联 YAML 数组 `depends_on: [A, B]` 必须解析为相互独立的 ID并保留写回；`head_sha` 别名必须等于 `artifact_sha`，绝不等于 `remote_head_sha`。

## 2. 变更清单（全部在 allowed_scope 内）

| 文件 | 变更 | 说明 |
|---|---|---|
| `adapters/shared/taskctl.ps1` | 修改（854 → 977 行，约 +149/-26） | ① `Read-FrontMatter` 重构出 `Read-FrontMatterCore`，新增内联数组解析，坏格式（未闭合 `[`、空元素、元素含逗号）fail-closed 报 `E_FM_BAD_LIST`（exit 2）；新增 `Read-TaskText` 支持 git blob 文本直接解析（远端 TASK.md 读取用，不落盘）。② `start` 对 CHECKPOINT 任务改为 remote-first：`ls-remote` 定位 `task/<dep>` → `fetch --no-tags --force` 到临时 ref `refs/taskctl-dep/<dep>`（不动 origin/* 跟踪引用）→ `cat-file` 读远端 TASK.md → 校验 task_id / ACCEPTED / artifact_sha 存在 / 祖先关系，任一失败退出码 3（E_DEP_REMOTE / E_DEP_TASKFILE / E_DEP_PARSE / E_DEP_ID / E_DEP_STATE / E_DEP_FIELD / E_DEP_ARTIFACT / E_DEP_ANCESTRY）；本地副本完全不参与判定。NONE 及其他 sync_mode 分支保留原逻辑逐字未动。③ `remote` 动作新增 `-Overview` 开关：一次 `fetch '+refs/heads/task/*:refs/taskctl-overview/*'`，逐分支读 TASK.md 输出只读 JSON 概览（task_id/status/result/executor/branch/base_commit/sync_mode/artifact_sha/head_sha/receipt_sha/remote_head_sha/updated_at/legacy/read 字段，均为 ASCII），无 TASK.md 的新分支标 `legacy=true, read=NO_TASK`；输出仅 stdout，绝不写 index.json；临时 ref 用后即删（best-effort）。 |
| `adapters/shared/tests/validate-remote-deps.ps1` | 新增（374 行） | T1–T9 场景矩阵（详情见 §3）。 |
| `.ai/evidence/ah-dep-01-validation.log` | 新增（55 行） | 时间戳化的命令/退出码证据，A–G 七节。 |
| `.ai/reports/AH-DEP-01.md` | 新增 | 本报告。 |
| `.ai/tasks/AH-DEP-01/RECEIPT.md` | 新增 | 回执（单独提交）。 |

## 3. 测试证据概要

### 3.1 功能测试（validate-remote-deps.ps1，独立沙箱 F:\AI-Hub\test-workspace\ah-dep-01-sandbox）

最终一次运行 **27/27 全部通过，exit 0**：

| 场景 | 预期 | 实测 |
|---|---|---|
| T1 NONE + 本地依赖 ACCEPTED | start 成功且状态转 RUNNING | ✓ |
| T1b NONE + 本地依赖 PENDING | exit 3（E_DEP，语义不变） | ✓ |
| T2 CHECKPOINT + 本地依赖过期（PENDING）+ 远端已 ACCEPTED | exit 0，不再看本地（THE FIX） | ✓ |
| T2b CHECKPOINT + 本地依赖目录完全缺失 + 远端 ACCEPTED | exit 0 | ✓ |
| T3 远端无 task/<dep> 分支 | exit 3（E_DEP_REMOTE） | ✓ |
| T4 远端依赖状态 SUBMITTED（非终态） | exit 3（E_DEP_STATE） | ✓ |
| T5 远端 TASK.md task_id 不匹配 | exit 3（E_DEP_ID） | ✓ |
| T6 artifact_sha 非依赖分支头祖先 | exit 3（E_DEP_ANCESTRY） | ✓ |
| T7 内联数组 `depends_on: [A, B]` | 解析为独立 ID、start 成功、写回归一化为块列表且 ID 保留 | ✓ |
| T8 畸形内联数组 `[A, B`（未闭合） | show exit 2（E_FM_BAD_LIST），fail-closed | ✓ |
| T9 `remote -Overview`（含无 TASK.md 的新分支） | OK 行 read=OK legacy=False；空分支 read=NO_TASK legacy=True；index.json 字节不变；工作区干净 | ✓ |

### 3.2 原有回归（validate-p12a.ps1，原文件未改动）

通过"BOM 临时副本 + PATH shim（pwsh.cmd→powershell.exe）"运行原脚本（本机仅有 PS 5.1，无 pwsh；BOM 副本仅为规避 PS5.1 no-BOM 解析限制，内容与 worktree 原件一致）：**31/31（T1–T31）全部通过，exit 0**。T24–T31 覆盖 checkpoint-sync 协同（非快进拒绝、远端发现、旧版 v1.0 容忍、不碰 main 等）。

### 3.3 真实远端只读演示（AC-3，非夹具）

对 origin（github.com/morerketoko/ai-hub-collaboration.git）执行 `remote -Overview`：45 个 task/* 分支，readOK=38、noTask=3（legacy）、parseErr=4；状态分布 ACCEPTED=31 / CLAIMED=1 / RUNNING=2 / CHANGES_REQUESTED=4 / 空=7；依赖 AH-P12-A 为 ACCEPTED（result PARTIAL，artifact 5b5ebec0）。`index.json` 前后哈希一致，输出仅 stdout。临时 ref 清理成功。

## 4. 已知限制与说明

1. **内联数组元素含逗号**：`depends_on: [A, B]` 的元素本身不允许包含逗号（无法与分隔符区分），此类场景必须使用块列表；解析器对元素中的逗号直接报 `E_FM_BAD_LIST` fail-closed，不会静默截断。
2. **Overview 开销**：`-Overview` 需一次 fetch 全部 task/* 引用并逐分支读 blob，45 分支实测秒级完成；输出含全量 ASCII 字段，不做分页。
3. **写入规范化**：`Save-Task` 历来把 LIST_KEYS 写成块列表——内联数组在任务被 claim/submit 等写操作触及后会被重写为块列表（T7 验证 ID 语义保留），这是既有序列化行为的延续而非本次引入。
4. **R1 head_sha 别名**：submit 中 `head_sha` 一直取 `-HeadSha/`-ArtifactSha` 的值（等于 artifact_sha），与 `remote_head_sha`（推送后 ls-remote 观测值）严格区分，本次未改动该语义并在测试中覆盖。
5. **运行环境**：本机 PowerShell 5.1，无 pwsh；所有 taskctl 执行通过 UTF-8 BOM 临时副本完成（已知 PS5.1 无 BOM 中文解析限制，协议既有 workaround），被测代码与提交内容逐字一致。

## 5. 验收矩阵（AC-1..AC-5 + R1）

| AC | 结论 | 证据 |
|---|---|---|
| AC-1 remote-first 依赖校验 | PASS | T2/T2b 正例 + T3–T6 全部 fail-closed；§3.3 真实远端佐证 |
| AC-2 NONE 语义不变 | PASS | T1/T1b 与原实现逐字一致；p12a 31/31 回归 |
| AC-3 只读全局概览 | PASS | T9 + §3.3 真实远端 45 分支演示，index.json 字节不变 |
| AC-4 隔离夹具 | PASS | 独立 bare 远端 + 多分支克隆，沙箱一次性重建 |
| AC-5 门禁与 3-SHA | PASS | 预检/历史扫描/push URL 校验按协议执行（见回执） |
| R1 内联数组 + head_sha 别名 | PASS | T7/T8；submit 语义未改动并测试覆盖 |

## 6. 结论

本轮为纯工具链增强 + 测试，未执行任何账户/数据迁移类动作。所有验收标准在隔离夹具与真实远端只读演示下验证通过，RESULT: PASS。提交流程按协议执行：成果 commit → 回执 commit → `taskctl submit` 更新 TASK.md 与 index.json → 门禁 → 推送 `task/AH-DEP-01` → `ls-remote` 回读。
