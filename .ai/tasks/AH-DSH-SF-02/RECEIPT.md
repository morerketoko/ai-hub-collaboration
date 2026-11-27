---
task_id: AH-DSH-SF-02
status: SUBMITTED
result: PARTIAL
base_sha: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
artifact_sha: d65d34653fa409bfece171c23c309960fd983c74
branch: task/AH-DSH-SF-02
executor: dsh
submitted_at: "2026-11-28T05:20:00+08:00"
sync:
  local_commit: 16ea87b154b6b06a3d2e873f303e326ed3d77ad5
  remote_push: "origin/task/AH-DSH-SF-02 @ 16ea87b"
workspace_state: ISOLATED_CLEAN
---

# AH-DSH-SF-02 回执

## 1. 结论

- 结果：**PARTIAL**。
- 已完成：固定版本与调用链审计、20 个 SSE 合成夹具、10/30/50 轮适配器层长跑、故障注入、检查点幂等恢复、超时/取消/预算门禁验证、最小修复设计。
- 未完成：真实双通道对照（AC-04）因隔离与凭据边界阻塞；逐模型窗口仅静态可证（AC-03）。

## 2. 验收矩阵

| AC | 结果 | 证据 |
|---|---|---|
| AC-01 源码审计与调用链 | PASS | E2 哈希 + 行号定位（`types-IqSaZRz4.js:452/526/896/958`） |
| AC-02 SSE 夹具 | PASS | E3 C1–C20 |
| AC-03 逐模型预算 | PARTIAL | 静态可证 listing 字段回退；线上字段集未复核 |
| AC-04 双通道对照 | BLOCKED | 无可用隔离 profile、凭据加密、禁装依赖；已提交预算计划 |
| AC-05 10/30/50 轮 | PARTIAL | E4 L10/L30/L50 全通过，但为离线夹具非真机 |
| AC-06 故障注入与恢复 | PASS | E4 F1/F2 + CKR 零重复副作用 |
| AC-07 超时/重试/取消/预算 | PASS | E3 C16–C20 + 看门狗源码 + BGT 硬停 |
| AC-08 最小修复方案 | PASS | 报告 §9 P1–P5，含兼容与回滚 |
| AC-09 边界与回读 | PASS | E5 生产哈希未变、main 未动、无凭据输出 |

统计：PASS 6 / PARTIAL 2 / BLOCKED 1。

## 3. 改动清单

| 路径 | 动作 | 原因 |
|---|---|---|
| `.ai/reports/AH-DSH-SF-02.md` | create | 诊断报告 |
| `.ai/evidence/ah-dsh-sf-02-validation.log` | create | E1–E7 原始证据与夹具源码 |
| `.ai/tasks/AH-DSH-SF-02/RECEIPT.md` | create | 本回执 |
| `.ai/tasks/AH-DSH-SF-02/TASK.md` | update | 状态机 |
| `.ai/tasks/index.json` | update | 索引 |

未改生产配置、未装卸插件、未新增 Skill。

## 4. 证据

- 运行：`node fixtures/sse-test.mjs` exit 0（20 例）；`node fixtures/longrun-test.mjs` exit 0（7 例）。
- 静态：适配器 `parseSse` 仅接受 `[DONE]`（`:452-456`）；`translate` 同判据（`:551/:643`）；`readListing` 仅认 `context_window|context_length`（`:210`）；`idleWatchdog.next` 只打点不 race（`dsh-timeout/lib/index.js:96-107`）。
- 回读：本任务三 SHA 与 main、生产哈希见报告 §10。

## 5. 成果与 SHA

- base：`534a9a024360ebd6c9bf5dc6e8651ca65d46270c`
- artifact：`d65d34653fa409bfece171c23c309960fd983c74`
- receipt：本提交（哈希见 TASK.md `receipt_sha`）

## 6. 未完成

- AC-04：需 owner 批准预算计划，并提供可用隔离 profile 或授权新凭据引用。
- AC-03：需一次带认证的 `/v1/models` 只读抓取关闭推断。

## 7. 待上游决策

1. `tolerateMissingDone` 默认值（严格 vs 宽容）。
2. 失败重试去重键：turnId 还是内容哈希。
3. 修复是否以 `0.2.0-rc.4` 发布并授权实施。

## 8. 同步状态

- 本地提交与远端分支一致，非强制推送；未合并 main、未改可见性。
- 工作区为隔离克隆，无残留生产写入。
