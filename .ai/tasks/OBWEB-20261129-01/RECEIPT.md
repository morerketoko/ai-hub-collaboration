---
task_id: OBWEB-20261129-01
status: SUBMITTED
result: PARTIAL
round: R4
base_sha: ff77458632cf671f79f3838371229f522eb82414
artifact_sha: ac610622c3f982e048f2195a12da18f02f5e75bb
branch: task/OBWEB-20261129-01
executor: doubao
submitted_at: "2026-11-29T04:10:00+08:00"
sync:
  local_commit: ac610622c3f982e048f2195a12da18f02f5e75bb
  remote_push: "pushed; ls-remote 回读记入 TASK.md remote_head_sha"
workspace_state: "clean；仅报告、证据、回执、TASK.md、index 变动；正式 Vault 与正式扩展未加载候选包；Bridge 已停用候选、正式仓库为唯一打开仓库"
---

# OBWEB-20261129-01 回执（R4 最小收尾）

## 1 结论

R4 只做上游点名的两件事，不重复研究与存储实验。

1. **调试状态已关闭，无遗留（脱敏）**：`9222` 无监听；`Obsidian.exe` 启动参数无 `remote-debugging`；Vault 注册项 `open:true` 仅正式仓库一条，试验仓库已 `open:false`，条目未增删；关闭全部用窗口 `WM_CLOSE` 后等自然退出，未强杀进程。本轮全程未使用调试端口。
2. **交付了用户可自己填 key 的本地入口**：原版「配置…」在该宿主是死按钮（无 tab host，`chrome.tabs.create` 不存在），Bridge 也无打开 options 页的受支持方式；网页跳转、建目标、内联脚本三条路实测都不通，故在隔离副本内最小实现 popup 内嵌配置面板 + 同名独立页 `setup.html`，两者共用同一个 `setup.js` 与同一份存储契约。
3. **入口已在真机走通（假值、零网络）**：读（显示既有 `engine=byo`，状态「Key 未配置」）→ 写（键入假值，界面仅掩码；保存后「已保存；Key 已配置…」，输入框清空）→ 重启留存（重开面板仍「已配置」）→ 清除（「已清除 Key；当前 Key 未配置」）。popup 面板与独立页结果一致。
4. **AC-2 由 PARTIAL 升为 PASS**（配置入口可用 + 持久化 + 重启留存）。**AC-4 仍 BLOCKED**：未获费用与专用 key 授权，本轮未发任何计费请求，也未发送假值到任何域名。
5. 回归：VM 桩复跑 `S0–S13` 14/14、`S14–S19` 6/6，合计 **20/20**。

整体 **PARTIAL**：AC-1/AC-2/AC-5 PASS；AC-3 PARTIAL；AC-4 BLOCKED。

## 2 验收矩阵

| 编号 | 条目 | R3 | R4 | 依据 |
|---|---|---|---|---|
| AC-1 | BYO 参数、请求格式、权限、配置能力 | PASS | PASS | 报告 §3 + §6.1；未新增权限、未扩 host 范围 |
| AC-2 | 最小配置方案/隔离适配、持久化与重启 | PARTIAL | **PASS** | 报告 §5 + §5.1；真机读/写/清 + 两次重启留存；证据 I.3/I.4 |
| AC-3 | 模拟验证翻译/错误/超时/限流/缓存，无泄露 | PARTIAL | PARTIAL | 20/20 复跑；`S19` 仍未消费 `Retry-After`；真实字幕渲染未做（归 AC-4） |
| AC-4 | 真实 SiliconFlow 小额翻译与双语播放 | BLOCKED | **BLOCKED** | 无费用授权与专用 key；本轮零网络请求 |
| AC-5 | 候选包、说明、用量、回滚、脱敏、零写入 | PASS | PASS | 报告 §5 全量哈希、§7、§8、§11；证据 I.1/I.6 |

统计：PASS 3 / PARTIAL 1 / BLOCKED 1 / FAIL 0。

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261129-01.md` | update | 新增 §5.1 配置入口、§10.1 改 R4 收尾、§5 全量哈希与差异统计、AC 矩阵、§8 操作步骤、§10.2 key 持久性说明 |
| `.ai/evidence/OBWEB-20261129-01-validation.log` | update | 追加 I 节（I.1 关闭确认 / I.2 入口复核 / I.3 实现 / I.4 真机 UI / I.5 回归 / I.6 恢复） |
| `.ai/tasks/OBWEB-20261129-01/RECEIPT.md` | update | 本回执（R4） |
| `.ai/tasks/OBWEB-20261129-01/TASK.md` | update | RUNNING → SUBMITTED 与三 SHA |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

候选副本新增 `setup.html`、`setup.js`、`local-setup.js`，改动 `popup.html`/`popup.css`/`popup.js`；`content.js` 与原版 SHA 相同（未改）。全量哈希见报告 §5。

## 4 本地交付物（不上传）

- `<候选包目录>`：10 文件适配副本（原 5 + R4 新增 4 + `popup.css`），哈希见报告 §5。
- `<原版目录>`：未修改副本，A/B 的 A 侧。
- `<harness 目录>`：VM 桩与 20 例用例；本轮输出落在本地 `run-r4.out`、`run2-r4.out`。
- `<指定试验仓库>`：本轮结束时 Bridge 受管扩展 `enabled:false`（候选不加载），正式仓库为唯一 `open:true`。

## 5 成果与 SHA

- artifact_sha：`ac610622c3f982e048f2195a12da18f02f5e75bb`（报告 + 证据）
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。

## 6 未完成（not_done）

- **AC-4 真实翻译与双语播放**：无授权、无 key，未做。
- `options.html` 在该宿主仍不可达（宿主限制）；其 UI 与「拉取模型列表」未实测。
- popup 视口约 320×130，内嵌面板需滚动、排版偏挤（功能不受影响）。
- 真实字幕渲染、seek/刷新、Media Extended 共存未做。

## 7 待上游决策（open_questions）

1. **是否接受 `setup.html` + popup 内嵌面板**作为 AC-2 的合格配置入口证据。
2. **费用授权**：是否按「≤20 请求 / ≤2 万 token / 两段视频各 ≤3 分钟 / 上限 ¥0.10，任一达到即停」批准 AC-4；批准后由用户本机自行填专用 key。
3. **key 持久性口径**：`storage.local` 为追加写日志，清除后实时读回为未配置但历史字节可能残留；是否需要另行说明或改用系统钥匙串（属架构变更，未经授权未动）。
4. **扩展 id 随目录变化**：正式升级时固定 id 还是做一次性迁移。

## 8 同步状态

已推送 `origin/task/OBWEB-20261129-01`（唯一授权 URL）；未推 `main`、未合并、未强推、未改历史。三 SHA 分离：成果在前、回执在后、`remote_head_sha` 为 `ls-remote` 观测值。公开仓不含第三方源码、真实字幕、key、Cookie、个人路径、Vault 名或截图。
