---
task_id: OBWEB-20261129-01
status: SUBMITTED
result: PARTIAL
base_sha: ff77458632cf671f79f3838371229f522eb82414
artifact_sha: cbbbbd1e0fa05f6973781f76b6526b3747e35ca8
branch: task/OBWEB-20261129-01
executor: doubao
submitted_at: "2026-11-29T02:25:00+08:00"
sync:
  local_commit: cbbbbd1e0fa05f6973781f76b6526b3747e35ca8
  remote_push: "pushed; ls-remote 回读记入 TASK.md remote_head_sha"
workspace_state: "clean；仅报告、证据、回执、TASK.md、index 变动；正式 Vault、原版扩展、既有凭据、他端工作区未修改"
---

# OBWEB-20261129-01 回执

## 1 结论

- **SiliconFlow 是内置提供方，不需要自定义端点**：`providers.js` 187–211 给出 `.cn` / `.com` 两站与服务地址，两个 origin 已在 `manifest.json` 的 `optional_host_permissions`；请求为标准 `POST {base}/chat/completions`，`Bearer` 鉴权，体为 `{model, messages, temperature:0.2, stream:false}`。
- **实际阻塞是设置持久化**：配置只写 `chrome.storage.sync`，Electron 宿主无该后端。模拟宿主已复现：原版在 sync 不可用时丢弃全部配置（`engine:"auto"`、`resolveByo → noProvider`）。
- **最小适配已做并验证**：新增 `settings-shim.js`（105 行，sync 失败回落到 `storage.local` 的 `ytds.cfg.` 前缀）+ 后台 `onChanged` 一处入参归一 + 三处加载点；合计 5 文件 `+126/−5`，调用点零改动，正常 Chrome 仍走原生 sync。
- **模拟服务 14/14 通过**：请求格式、中文对齐、401/429/5xx/空内容/仅推理、45 s 超时（含一次重试，最坏 90 s）、缓存去重、重启留存、变更刷新、密钥隔离。
- **真实调用未做**：无 key、无费用上限批准，AC-4 BLOCKED，不冒充通过。

整体 **PARTIAL**：AC-1/2/3/5 PASS，AC-4 BLOCKED。

## 2 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-1 | BYO 参数、请求格式、权限、配置能力 | PASS | 报告 §3；日志 E5–E9、E16 |
| AC-2 | 最小配置/隔离适配、持久化与重启 | PASS | 报告 §4–§5；日志 E10–E12、S1/S9/S10 |
| AC-3 | 模拟验证翻译/错误/超时/限流/缓存，无泄露 | PASS | 报告 §6；日志 E14（S0–S13，14/14）、S11 |
| AC-4 | 真实 SiliconFlow 小额翻译与双语播放 | BLOCKED | 未获 key 与费用授权；未发起计费请求 |
| AC-5 | 候选包、说明、用量、回滚、脱敏、零写入 | PASS | 报告 §5/§7/§8；日志 E12/E13/E19 |

统计：PASS 4 / BLOCKED 1 / FAIL 0。

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261129-01.md` | create | 接入分析、适配设计、模拟验证、成本与回滚 |
| `.ai/evidence/OBWEB-20261129-01-validation.log` | create | 脱敏证据 E1–E20 |
| `.ai/tasks/OBWEB-20261129-01/RECEIPT.md` | create | 本回执 |
| `.ai/tasks/OBWEB-20261129-01/TASK.md` | update | CLAIMED→RUNNING→SUBMITTED 与三 SHA（taskctl 写入） |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

未改动：正式 Vault、原版扩展、Bridge 配置、既有凭据、他端工作区。

## 4 本地交付物（不上传）

- `<候选包目录>`：可加载的适配副本，`settings-shim.js` + 4 文件改动，哈希见报告 §5。
- `<原版目录>`：未修改的原版副本，用于回滚与对照。
- `<harness 目录>`：VM 桩 + mock fetch + `run.js`，可复跑 14 个用例（`node run.js`）。

## 5 成果与 SHA

- artifact_sha：`cbbbbd1e0fa05f6973781f76b6526b3747e35ca8`（报告 + 证据）
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。

## 6 未完成（not_done）

- 未在隔离 Vault 实际加载候选包，未做播放/seek/刷新/Media Extended 验证（隔离 Vault 是否具备 Bridge + 扩展加载条件未核实）。
- 未发起任何真实 SiliconFlow 请求；未读取任何既有 key。
- 未核实免费模型的具体 RPM/TPM 数值（需控制台，报告不写死）。
- 超时最坏 90 s（45 s × `withNetRetry`）未调整；改动它属源码变更，未获授权。

## 7 待上游决策（open_questions）

1. **密钥与费用授权**：是否批准用户在本机自行输入专用 key，并按「≤20 请求 / ≤2 万 token / 两段视频各 ≤3 分钟」执行 AC-4。
2. **适配层去向**：是否把 `settings-shim.js` 作为独立移植候选交给上游评审（本轮只交设计与隔离验证，不改正式扩展）。
3. **超时策略**：是否另行授权把 BYO 单次超时降到 20 s 并保留一次重试（当前最坏 90 s，对播放体验不友好）。
4. **原轨限流**：`/api/timedtext` 的 429 属 YouTube 侧，是否另开任务处理；否则 BYO 可用也可能缺英文原轨。

## 8 同步状态

已推送 `origin/task/OBWEB-20261129-01`（唯一授权 URL）；未推 `main`、未合并、未强推、未改历史。三 SHA 分离：成果在前、回执在后、`remote_head_sha` 为 `ls-remote` 观测值。公开仓不含第三方源码、字幕、key、个人路径或截图。
