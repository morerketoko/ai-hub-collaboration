---
task_id: AH-P12-A
status: SUBMITTED
result: PASS
base_sha: 0c803610e3194ab359fa7877750206950064fba0
artifact_sha: 5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b
branch: task/AH-P12-A
executor: doubao
submitted_at: 2026-11-28T02:52:00+08:00
sync:
  local_commit: true
  remote_push: true
workspace_state: clean
---
<!-- 注意：本文件不写 receipt_sha（回执无法包含自己所在提交）；receipt_sha 由 TASK.md 记录。
     head_sha 仅旧版兼容别名，本轮回执不再输出该字段。 -->

# AH-P12-A 执行回执（R1 修订轮）

## 1. 结论

按 `REVIEW.md`（verdict `CHANGES_REQUESTED`，基线 `42228be`，固定成果 `84cdcff`）完成修订：R12-01..R12-04 四条必须修复全部落地，10 条其他裁定逐条有处置；协议升 v1.2（24 字段、三 SHA 规则、CHECKPOINT 领取门禁），`taskctl.ps1` 重写为 12 动作状态机，`checkpoint-sync.ps1` 改 fetch≠push 硬拦截，回归从 14 项扩到 31 项且全 PASS。`main` 未改，未合并，未强推。

## 2. 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-1 | 协议 v1.1 落盘并保留 v1.0 原文 | PASS | `docs/collab/COLLAB_PROTOCOL_v1.1.md` 13,461 B 原样保留；v1.2 新文件 19,763 B |
| AC-2 | 状态机与 PASS/PARTIAL/FAIL/BLOCKED 正交 | PASS | `taskctl.ps1` 分列 `status`/`result`；T12 同一提交内 `status=SUBMITTED` + `result=PASS` |
| AC-3 | 沙箱回归全 PASS（v1.1 为 14 项，R1 扩至 31 项） | PASS | `validate-p12a.ps1` exit 0，`checked 31 item(s) -> PASS 31 / FAIL 0`；日志 `.ai/evidence/p12a-validation.log` |
| AC-4 | 门禁通过且只推任务分支 | PASS | `checkpoint-sync -Stage -Commit` precheck PASS 19 文件；push 仅 `task/AH-P12-A` |
| AC-5 | R12-01 角色/领取人/状态前置校验且 dry-run 无写入 | PASS | T4/T16/T18/T20/T21/T25 + T23 九个 dry-run 全 exit 0 且树与 HEAD 不变 |
| AC-6 | R12-02 三 SHA 分离、禁止自引用、submit 先校验后改状态 | PASS | T8/T9/T10/T11/T12/T15；`taskctl.ps1` submit 顺序 L512–L650 |
| AC-7 | R12-03 CHECKPOINT 领取门禁与双 clone 并发、非快进即停 | PASS | T24/T25/T26；裸仓 ref 在拒绝前后逐字一致 |
| AC-8 | R12-04 按任务 ID 定位远端分支、依赖读批准版本 | PASS | T27 `remote` 直查/枚举/未知 ID exit 2；T5/T22 依赖读 `artifact_sha` 批次 |

统计：PASS 8 / PARTIAL 0 / FAIL 0 / BLOCKED 0

## 3. 改动清单

| 路径 | 动作 | 原因 |
|---|---|---|
| `adapters/shared/taskctl.ps1` | update（v1.1→v1.2，20,490 B） | 12 动作、角色表、三 SHA、远端直查、blob 级回执比对 |
| `adapters/shared/tests/validate-p12a.ps1` | update（14→31 项） | 补负面、并发、dry-run、远端、索引断言 |
| `adapters/doubao/checkpoint-sync.ps1` | update | fetch≠push 由 WARN 改 `E_URL_MISMATCH` exit 4 |
| `docs/collab/COLLAB_PROTOCOL_v1.2.md` | create | 协议 v1.2 镜像（权威副本 `F:\AI-Hub\protocols\`） |
| `docs/collab/COLLAB_PROTOCOL_v1.1.md` | skip（保留） | 历史版本不删不改 |
| `docs/collab/{PROTOCOL_CHANGELOG,CAPABILITY_MATRIX,DSH_ADAPTER_NOTES,README}.md` | update | v1.2 条目、矩阵 +3 行、DSH 边界、索引重写 |
| `docs/collab/templates/{TASK,RECEIPT,REVIEW}.md` | update | 三 SHA 字段与"禁止回执内 `receipt_sha`"注释 |
| `.ai/reports/AH-P12-A-R1.md` | create | 本轮报告（11 节，含 10 条裁定处置表与 7 条未覆盖） |
| `.ai/evidence/p12a-validation.log` | update | 31 项逐条命令与退出码 |
| `.ai/{STATE,DECISIONS,REPORT}.md`、`HANDOFF.md` | update | 状态、D-12..D-15、banner、交接 |
| `.ai/tasks/AH-P12-A/TASK.md`、`.ai/tasks/index.json` | update | RUNNING→SUBMITTED、三 SHA、schema 1.2 索引 |
| `.ai/tasks/AH-P12-A/RECEIPT.md` | update | 本文件 |

## 4. 证据

| 类型 | 内容 |
|---|---|
| 真实运行 | `validate-p12a.ps1` exit 0（31/31）；`taskctl` 12 动作实跑（含 `remote` 对真实 origin）；`checkpoint-sync -Stage -Commit` exit 0，19 文件 blob 与索引逐一对账一致 |
| 静态检查 | 协议权威副本与镜像同为 19,763 B；`taskctl.ps1` 12 动作 + 24 字段 KEY_ORDER 语法解析通过；`index.json` 无盘符路径（T28） |
| 设计建议 | 身份认证、worktree 并发、Issue 镜像、`CANCELLED` 语义——未实施，见报告 §6 与 §11 |

## 5. 成果与 SHA

- 成果提交 `artifact_sha`：`5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b`（分支祖先，父提交 `5a1962d`）
- 回执提交 `receipt_sha`：见 `TASK.md`（不在本文件内记录）
- 分支：`task/AH-P12-A`；`base_sha`：`0c803610e3194ab359fa7877750206950064fba0`
- 固定链接：
  - 报告 `https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/.ai/reports/AH-P12-A-R1.md`
  - 协议 `https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/docs/collab/COLLAB_PROTOCOL_v1.2.md`
  - 脚本 `https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/adapters/shared/taskctl.ps1`
  - 测试 `https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/adapters/shared/tests/validate-p12a.ps1`
  - 证据 `https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/.ai/evidence/p12a-validation.log`
  - 对比 `https://github.com/morerketoko/ai-hub-collaboration/compare/5a1962de4e0feab26336a89dee2e4ce45b8d0dff...5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b`

## 6. 未完成

| 项 | 原因 |
|---|---|
| 身份认证（签名/令牌） | OUT-OF-SCOPE：本轮只做逻辑角色校验，`REVIEW.md` 明确不要求身份认证 |
| `git worktree` 双开 | OUT-OF-SCOPE：等价的并发场景用两个独立 clone 验证（T25） |
| HTML/ZIP 写入与上游侧回读 | BLOCKED-BY-DEP：按裁定 ⑤ 由 ChatGPT 负责 |
| Issue 镜像 | NEED-CONFIRM：仓库未启用 Issue 流程，保持 `issue: none` |
| `CANCELLED` 状态 | NEED-CONFIRM：裁定 ④ 明确不新增 |
| `protocols/`、`templates/` 权威副本入库 | NEED-CONFIRM：裁定 ① 明确不扩白名单，只入脱敏镜像 |

## 7. 待上游决策

1. `receipt_sha` 记在 `TASK.md`（回执提交内、需第三笔提交回填）是否合预期，或改用"回执提交由审查端记录"。
2. `-SyncVerified` 是否要求附 `ls-remote` 原始输出作为证据。
3. fetch≠push 硬拦截是否允许"经 issuer 书面批准的例外"（当前定 D-13 无例外）。
4. `CANCELLED` 是否改设"放弃/撤回"语义（当前用 BLOCKED + `result=FAIL`）。
5. `protocols/`、`templates/` 是否正式纳入入库白名单（当前只入 `docs/collab/` 脱敏镜像）。

## 8. 同步状态

- 本地提交：是（`task/AH-P12-A`，本轮 3 个提交：成果 + 回执 + 观测回填）
- 远端推送：是（仅 `task/AH-P12-A`，fast-forward，未强推）
- `main`：未推、未合并；未自动合并、未创建 PR
- 观测口径：`remote_head_sha` 记推送前观测到的远端头（= 回执提交），推送后远端头前进到观测回填提交，符合正常前向推进
