---
task_id: OBWEB-20261129-01
status: SUBMITTED
result: PARTIAL
round: R3
base_sha: ff77458632cf671f79f3838371229f522eb82414
artifact_sha: 2108444b5149e3b90e5b5ceb2c8512605c8b3dca
branch: task/OBWEB-20261129-01
executor: doubao
submitted_at: "2026-11-29T04:20:00+08:00"
sync:
  local_commit: 2108444b5149e3b90e5b5ceb2c8512605c8b3dca
  remote_push: "pushed; ls-remote 回读记入 TASK.md remote_head_sha"
workspace_state: "clean；仅报告、证据、回执、TASK.md、index 变动；正式 Vault 与正式扩展未加载候选包"
---

# OBWEB-20261129-01 回执（R3）

## 1 结论

- **真机链路已打通（用户指定试验仓库）**：用「设为下次打开 + 重启」开窗，DevTools 协议直连真实扩展上下文，完成**原版 vs 候选 A/B**。
- **原版在真机被证实失效**：`chrome.storage.sync.get/set` 回调 `lastError = "sync" is not available in this instance of Chrome`，写入不落盘，后台 `cfg.engine` 恒为 `auto`，用户选的 BYO 被静默改为免费 gtx。
- **候选包在真机成立**：`sync.area = "local"`；写 `ytds.cfg.*` 到 `storage.local`；读回剥离前缀；内容脚本与后台 worker 读到同一份值；`onChanged` 以 `area="sync"` + 裸键名送达且 `removeListener` 生效；**重启 Obsidian 后配置留存**；`translate()` 只差 `noKey`。
- **宿主权限真相**：该宿主 `chrome.permissions` 不存在（两个上下文均 undefined），`ensureHostPermission()` 直接放行、真机未出现 `noPerm`；扩展上下文 `fetch` 到 `api.siliconflow.cn` 返回 `401 + cors`，证明可达可读。
- **仍缺**：真实 key 与计费调用（AC-4 BLOCKED）；`popup.html`/`options.html` 页面本身打不开（CDP 不支持建目标、网页禁止跳 `chrome-extension://`），这两处 UI 未实测。

整体 **PARTIAL**：AC-1/AC-5 PASS；AC-2/AC-3 PARTIAL；AC-4 BLOCKED。

## 2 验收矩阵

| 编号 | 条目 | R2 | R3 | 证据 |
|---|---|---|---|---|
| AC-1 | BYO 参数、请求格式、权限、配置能力 | PARTIAL | **PASS** | 报告 §3 + §6.1；E31/E32 |
| AC-2 | 最小配置/隔离适配、持久化与重启 | PARTIAL | PARTIAL | 真机读写、跨上下文一致、重启留存、`onChanged` 全通过（E31/E33）；popup/options 页面本身未打开 |
| AC-3 | 模拟验证翻译/错误/超时/限流/缓存，无泄露 | PARTIAL | PARTIAL | S1–S19 20/20；Z9 真机到 `noKey`；无真实计费调用 |
| AC-4 | 真实 SiliconFlow 小额翻译与双语播放 | BLOCKED | BLOCKED | 未获 key 与费用上限；仅一次无 key `GET /v1/models`，401 |
| AC-5 | 候选包、说明、用量、回滚、脱敏、零写入 | PASS | PASS | 报告 §5 完整哈希 / §7 / §8；E34 |

统计：PASS 2 / PARTIAL 2 / BLOCKED 1 / FAIL 0。

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261129-01.md` | update | 新增 §6.1 真机 A/B、改 AC 矩阵、改写 §10.1 为剩余限制 |
| `.ai/evidence/OBWEB-20261129-01-validation.log` | update | 追加 H 节（E28–E34） |
| `.ai/tasks/OBWEB-20261129-01/RECEIPT.md` | update | 本回执（R3） |
| `.ai/tasks/OBWEB-20261129-01/TASK.md` | update | BLOCKED→claim→RUNNING→SUBMITTED 与三 SHA |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

未改动：正式 Vault 内容、原版扩展目录、既有凭据；候选包仅以 Bridge 加载于指定试验仓库，验证后已把 Bridge 指回原版。

## 4 本地交付物（不上传）

- `<候选包目录>`：5 文件适配副本，`settings-shim.js` 138 行，哈希见报告 §5。
- `<原版目录>`：未修改原版副本，A/B 的 A 侧。
- `<harness 目录>`：VM 桩 + mock fetch + `run.js` / `run2.js`（20 例）。
- `<指定试验仓库>`：Bridge 已启用、`data.json` 指回原版；社区插件列表有 `.bak-obweb`/`.bak-r3` 备份。

## 5 成果与 SHA

- artifact_sha：`2108444b5149e3b90e5b5ceb2c8512605c8b3dca`（报告 + 证据）
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。

## 6 未完成（not_done）

- `popup.html` / `options.html` 未打开，UI 层读写与刷新未实测。
- 真实 SiliconFlow 翻译、双语渲染、seek/刷新、Media Extended 共存未做。
- 免费模型具体 RPM/TPM 未取（需控制台）。
- 扩展 id 随目录变化导致设置分区隔离，迁移策略未定。

## 7 待上游决策（open_questions）

1. **popup/options 覆盖方式**：是否接受「用同款过滤代码在内容脚本/后台真实上下文验证」作为这两处的等价证据，或要求另行提供可打开扩展页的宿主。
2. **密钥与费用授权**：是否批准用户在本机输入专用 key，按「≤20 请求 / ≤2 万 token / 两段视频各 ≤3 分钟」执行 AC-4。
3. **权限策略**：宿主无 `chrome.permissions`，当前实现选择「放行」；是否需要在 Bridge 侧另设主机白名单以便显式声明。
4. **id 与迁移**：正式升级时固定扩展 id 还是做一次性设置迁移。
5. **超时策略**：是否授权把 BYO 单次超时降到 20 s 并保留一次重试。
6. **原轨限流**：`/api/timedtext` 429 是否另开任务。

## 8 同步状态

已推送 `origin/task/OBWEB-20261129-01`（唯一授权 URL）；未推 `main`、未合并、未强推、未改历史。三 SHA 分离：成果在前、回执在后、`remote_head_sha` 为 `ls-remote` 观测值。公开仓不含第三方源码、字幕、key、个人路径、仓库名或截图。
