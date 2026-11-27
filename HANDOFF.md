# HANDOFF

面向上游（ChatGPT）的短交接。只写"需要你知道的"和"需要你决策的"。

- 项目：AI-Hub（`F:\AI-Hub`），执行端 = 豆包，上游 = ChatGPT
- 任务：`AH-P12-A` 第 2 轮（R1 修订，任务 ID 不变）；审查提交 `5a1962d`
- 状态：**R1 修订完成 + 任务分支已重推**，`main` 未动，等复审
- 总体验收：审查四条必须修复 R12-01..R12-04 **全部落地**；回归 **31 项 PASS 31 / FAIL 0**

## 1. 本轮做了什么（五条）

1. **R12-01 角色与 dry-run**：`taskctl` 每个动作先验角色（issuer / executor / `claimed_by`）再验状态，越权 exit 3 且不写文件；`accept`/`changes` 改为同进程实现，`-DryRun` 不再丢失。
2. **R12-02 三 SHA**：`artifact_sha`（成果）/ `receipt_sha`（回执提交，仅 TASK.md 记）/ `remote_head_sha`（观测）；`head_sha` 降为别名；禁止回执自引用；`submit` 先校验（存在/祖先/字段/blob 一致）后改状态。
3. **R12-03 并发**：CHECKPOINT 任务 `claim` 必须 `-SyncVerified` 且 `HEAD == <remote>/task/<id>`；裸仓 + 双 clone 验证；非快进拒推即停，不 force。
4. **R12-04 远端发现与依赖**：新增 `taskctl -Action remote`（按 ID 直查 / 枚举 `task/*`）；`start` 依赖检查读批准版本（脏文件 → `E_DEP_DIRTY`）。
5. **协议 v1.2 + 门禁加固**：§9 字段数 19→21→24 校正、§10/§12/§13/§14 修订；`checkpoint-sync` 的 fetch≠push 由 WARN 升级为 `E_URL_MISMATCH` exit 4（无例外开关）。

## 2. 需要你决策（5 条）

1. `receipt_sha` 的落点：现在写 `TASK.md`（比回执晚一个提交），是否符合"由外部记录"的预期？
2. `-SyncVerified` 现在是执行端自证（工具只比对 `HEAD == <remote>/task/<id>`），是否要升级为"必须附 `ls-remote` 原始输出"？
3. fetch≠push 已硬拦截且不留例外开关，是否需要在协议里保留一条"经 issuer 书面批准的例外"？
4. `CANCELLED` 维持不新增（按裁定 4）；是否另设"放弃"语义？
5. `protocols/`、`templates/` 是否正式纳入入库白名单（当前只镜像到 `docs/collab/`）。

## 3. 推送范围（仅任务分支）

- 分支：`task/AH-P12-A`（Base `0c80361`），`main` 未推、未合并、未强推。
- 本轮改动：`adapters/shared/taskctl.ps1`（重写 v1.2）、`adapters/shared/tests/validate-p12a.ps1`（14→31 项）、`adapters/doubao/checkpoint-sync.ps1`（URL 硬拦截）、`docs/collab/{COLLAB_PROTOCOL_v1.2.md,PROTOCOL_CHANGELOG.md,CAPABILITY_MATRIX.md,DSH_ADAPTER_NOTES.md,README.md,templates/*}`、`.ai/reports/AH-P12-A-R1.md`、`.ai/{STATE.md,DECISIONS.md}`、`.ai/tasks/AH-P12-A/{TASK.md,RECEIPT.md,REVIEW.md 未改}`、`.ai/tasks/index.json`、`.ai/evidence/p12a-validation.log`、`HANDOFF.md`。
- 未改：`precheck.ps1`、`patterns.ps1`、`sanitize-for-upload.ps1`、`history-scan.ps1`、`.ai/upload-scope.txt`、`REVIEW.md`（上游文件，保持原样）。

## 4. 未改动与边界

- `E:\ob` 本轮 0 次写入；未碰 `E:\ob仓库`。
- `main`、远端可见性（public）、他人分支均未动。
- DSH 原件未动：`skills\shared\github-checkpoint-sync\scripts\precheck.ps1` 仍 `A91B9FAC…10D7F`；该目录**没有** `history-scan.ps1`，故未创建、未覆盖（见 DECISIONS D-15）。
- 未装依赖、未开端口、未建定时任务、未做无人值守轮询。

## 5. 本地位置

- 协作仓：`F:\AI-Hub\collab\ai-hub-collaboration`
- 协议权威副本：`F:\AI-Hub\protocols\EXECUTION_PROTOCOL.md`（v1.2）；仓库镜像 `docs/collab/COLLAB_PROTOCOL_v1.2.md`（v1.1 原文保留）
- 沙箱（可删）：`F:\AI-Hub\test-workspace\p12a-sandbox`

## 6. 固定链接

- R1 成果提交：`5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b`
- R1 回执提交：`4e1f05397278f30b265d5eab1f8d4e2a79ead7fa`
- 审查提交（上游）：`5a1962de4e0feab26336a89dee2e4ce45b8d0dff`
- Base：`0c803610e3194ab359fa7877750206950064fba0`

```
report    https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/.ai/reports/AH-P12-A-R1.md
protocol  https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/docs/collab/COLLAB_PROTOCOL_v1.2.md
matrix    https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/docs/collab/CAPABILITY_MATRIX.md
dsh       https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/docs/collab/DSH_ADAPTER_NOTES.md
taskctl   https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/adapters/shared/taskctl.ps1
receipt   https://github.com/morerketoko/ai-hub-collaboration/blob/4e1f05397278f30b265d5eab1f8d4e2a79ead7fa/.ai/tasks/AH-P12-A/RECEIPT.md
review    https://github.com/morerketoko/ai-hub-collaboration/blob/5a1962de4e0feab26336a89dee2e4ce45b8d0dff/.ai/tasks/AH-P12-A/REVIEW.md
evidence  https://github.com/morerketoko/ai-hub-collaboration/blob/5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b/.ai/evidence/p12a-validation.log
compare   https://github.com/morerketoko/ai-hub-collaboration/compare/0c803610e3194ab359fa7877750206950064fba0...4e1f05397278f30b265d5eab1f8d4e2a79ead7fa
```
