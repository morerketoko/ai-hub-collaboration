---
task_id: OBWEB-20261129-01
status: SUBMITTED
result: PARTIAL
round: R2
base_sha: ff77458632cf671f79f3838371229f522eb82414
artifact_sha: 621319e539b9e33122e17c42fb24628403fc00e4
branch: task/OBWEB-20261129-01
executor: doubao
submitted_at: "2026-11-29T03:10:00+08:00"
sync:
  local_commit: 621319e539b9e33122e17c42fb24628403fc00e4
  remote_push: "pushed; ls-remote 回读记入 TASK.md remote_head_sha"
workspace_state: "clean；仅报告、证据、回执、TASK.md、index 变动；正式 Vault、原版扩展、既有凭据、他端工作区未修改"
---

# OBWEB-20261129-01 回执（R2）

## 1 结论

- **R2 主项（真实 Electron 宿主验证）未取得任何证据，记 BLOCKED。** 自建空白测试 Vault 无法被运行中的 Obsidian 1.15.1 打开（URI 报 `Vault not found`、直接传路径不开窗口、运行中改注册表不重读）；`--user-data-dir` 第二实例能起进程但不开窗口；改在已注册隔离测试 Vault 内追加 Bridge + 扩展后 URI 仍无新窗口；清除残留无窗口实例后重试同样无新窗口。全机仅一个可见窗口属正式 Vault，切换它会写入正式 Vault 工作区状态，故停手。
- **R1 存在一处真实设计缺口，R2 已修且只改 shim。** `content.js:451`、`popup.js:1155`、`options.js:3014/3284` 全部 `area !== "sync"` 直接 return；R1 只归一了后台事件，因此 local 前缀写入无法刷新这三端。R2 在 `settings-shim.js` 包装 `storage.onChanged.addListener`（前缀事件去前缀、以 `area="sync"` 派发；非前缀透传；`WeakMap` 支撑 `removeListener`），三端源码零改动（`content.js` 与原版 SHA-256 完全相同）。
- **模拟层已扩到 20/20：** R1 的 14 例在 shim 改动后全部复跑通过；新增 6 例覆盖三端归一、`removeListener`、正常 Chrome 无回归、初始化并发读、MAIN world 无 `chrome.storage` 不抛错、`Retry-After` 不被消费。
- **哈希改为完整 SHA-256**，含 `content.js` 对照项证明未改；差异 `5 files / +159 / −5`。
- **真实计费请求仍未发起**，AC-4 维持 BLOCKED。

整体 **PARTIAL**：AC-5 PASS；AC-1/2/3 PARTIAL（缺真机证据）；AC-4 BLOCKED。

## 2 验收矩阵

| 编号 | 条目 | R1 | R2 | 证据 |
|---|---|---|---|---|
| AC-1 | BYO 参数、请求格式、权限、配置能力 | PASS | PARTIAL | 报告 §3 源码锚点 + 官方文档成立；Electron 内 optional host permission 的实际支持与授权入口无真机证据 |
| AC-2 | 最小配置/隔离适配、持久化与重启 | PASS | PARTIAL | 报告 §4–§5；模拟 S1/S9/S10/S14–S18；真机读写/切换/刷新/重启留存未验 |
| AC-3 | 模拟验证翻译/错误/超时/限流/缓存，无泄露 | PASS | PARTIAL | 报告 §6，20/20；S11 密钥隔离；harness 未上传，模拟不等于真实渲染 |
| AC-4 | 真实 SiliconFlow 小额翻译与双语播放 | BLOCKED | BLOCKED | 未获 key 与费用上限；未发起计费请求 |
| AC-5 | 候选包、说明、用量、回滚、脱敏、零写入 | PASS | PASS | 报告 §5 完整哈希 / §7 / §8；日志 E25/E26 |

统计：PASS 1 / PARTIAL 3 / BLOCKED 1 / FAIL 0。

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261129-01.md` | update | 增补真机尝试与阻塞、R1 设计缺口与修复、完整 SHA-256、S14–S19 |
| `.ai/evidence/OBWEB-20261129-01-validation.log` | update | 追加 G 节（E21–E27） |
| `.ai/tasks/OBWEB-20261129-01/RECEIPT.md` | update | 本回执（R2） |
| `.ai/tasks/OBWEB-20261129-01/TASK.md` | update | RUNNING→SUBMITTED 与三 SHA |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

未改动：正式 Vault、原版扩展、Bridge 配置、既有凭据、他端工作区。

## 4 本地交付物（不上传）

- `<候选包目录>`：5 文件适配副本，`settings-shim.js` 138 行，哈希见报告 §5。
- `<原版目录>`：未修改原版副本，用于回滚与对照。
- `<harness 目录>`：VM 桩 + mock fetch + `run.js` / `run2.js`，可复跑 20 个用例。
- `<隔离测试 Vault>` / `<自建空白 Vault>` / `<自建 profile>`：真机尝试用，均未成功开出扩展宿主。

## 5 成果与 SHA

- artifact_sha：`621319e539b9e33122e17c42fb24628403fc00e4`（报告 + 证据）
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。

## 6 未完成（not_done）

- 真机链路全未验证：原版 sync 行为、候选加载、worker 启动、四端读写、切换/刷新、重启留存、`onChanged` 传播、Electron 内 host permission 授权入口。
- 未发起任何真实 SiliconFlow 请求；未读取任何既有 key。
- 未核实免费模型的具体 RPM/TPM 数值（需控制台）。
- 超时最坏 90 s（45 s × `withNetRetry`）未调整。

## 7 待上游决策（open_questions）

1. **真机验证的解除条件**：需用户明示「允许关闭并重启 Obsidian（接受正式 Vault 在该次开合中写入工作区状态）」，或提供一个**当前可安全打开**的已注册隔离测试 Vault 名称。
2. **密钥与费用授权**：是否批准用户在本机自行输入专用 key，并按「≤20 请求 / ≤2 万 token / 两段视频各 ≤3 分钟」执行 AC-4。
3. **适配层去向**：`settings-shim.js` 是否作为独立移植候选交上游评审（本轮只交设计与隔离验证，不改正式扩展）。
4. **超时策略**：是否另行授权把 BYO 单次超时降到 20 s 并保留一次重试。
5. **原轨限流**：`/api/timedtext` 429 属 YouTube 侧，是否另开任务处理。

## 8 同步状态

已推送 `origin/task/OBWEB-20261129-01`（唯一授权 URL）；未推 `main`、未合并、未强推、未改历史。三 SHA 分离：成果在前、回执在后、`remote_head_sha` 为 `ls-remote` 观测值。公开仓不含第三方源码、字幕、key、个人路径、Vault 名或截图。
