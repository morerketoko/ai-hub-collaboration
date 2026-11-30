---
task_id: OBWEB-20261129-01
status: SUBMITTED
result: PARTIAL
round: R5
base_sha: ff77458632cf671f79f3838371229f522eb82414
artifact_sha: 86665718f1d2ef60201d6fb1ea09e0e95f910b74
branch: task/OBWEB-20261129-01
executor: doubao
submitted_at: "2026-11-29T20:15:00+08:00"
sync:
  local_commit: 851b697b6b933712a19dfc90a5638cca27c92c51
  remote_push: "pushed; ls-remote 回读记入 TASK.md remote_head_sha"
workspace_state: "clean；仅报告、证据、回执、TASK.md、index 变动；正式 Vault 与正式扩展未加载候选包；恢复项已按文件回读复位，运行实例未强杀"
---

# OBWEB-20261129-01 回执（R5 真实调用收尾）

## 1 结论

R5 只做一件事：把 AC-4 从「BLOCKED」推进到「有真实证据」，并如实上报新发现的现场问题。

1. **真实双语播放已实测**：用户批准费用口径后，由**用户在本机 popup 面板自行输入专用 Key**（执行端从未接触明文，只见「已配置」布尔）。在隔离试验仓库内以 `deepseek-ai/DeepSeek-V4.1-Flash` @ `api.siliconflow.cn` 播放两段 YouTube 公开视频，双语字幕**真实输出中文译文**（原句 + 译文双行），seek 与刷新后继续生效；播放至 10:45 主动暂停控费。样例与逐条观察见证据 J.3。
2. **用量无法计量，只能估算，且估算上界越过授权预算**：扩展不暴露请求计数、不计 token、无用量日志；按播放时长与批处理参数反推 **33–90 次请求 / 1.0 万–2.6 万 token / ¥0.03–¥0.13**。授权的「≤20 请求」上界已被估算越界，**不声称未超预算**；精确账单记 UNKNOWN，须由用户在控制台核对（报告 §7.1）。
3. **AC-4 由 BLOCKED 改判 PASS（附限制）**：真实调用与真实渲染均有观察证据；限制为「无计量、无预算硬熔断、样本两段视频、原轨本身存在取不到的情形」。
4. **新现场问题上交上游**：OB 内 YouTube **原生 CC 轨经常刷不出**（间歇性取不到轨/长时间空白），与本链路无因果，本候选不修；原轨缺失时双语只能显示单侧。是否把「原轨获取鲁棒性」另立任务，交上游决策（报告 §10.2）。
5. 回归未动：`S0–S19` 20/20 结论沿用 R4；本轮未改候选包任何文件（候选目录哈希与报告 §5 表一致），故不重跑。

整体 **PARTIAL**：AC-1/AC-2/AC-4/AC-5 PASS；AC-3 PARTIAL。

## 2 验收矩阵

| 编号 | 条目 | R4 | R5 | 依据 |
|---|---|---|---|---|
| AC-1 | BYO 参数、请求格式、权限、配置能力 | PASS | PASS | 报告 §3 + §6.1；本轮补无 key 401 与 CORS 预检旁证（证据 J.2） |
| AC-2 | 最小配置方案/隔离适配、持久化与重启 | PASS | PASS | 报告 §5/§5.1；本轮用户以真实 Key 走同一入口完成配置并生效，属该入口的端到端实证 |
| AC-3 | 模拟验证翻译/错误/超时/限流/缓存，无泄露 | PARTIAL | PARTIAL | 20/20 沿用；`S19` 仍未消费 `Retry-After`；本轮未改源码 |
| AC-4 | 真实 SiliconFlow 小额翻译与双语播放 | BLOCKED | **PASS（附限制）** | 证据 J.3：真实译文双行出现、seek/刷新继续；限制见 §1 第 2、3 条 |
| AC-5 | 候选包、说明、用量、回滚、脱敏、零写入 | PASS | PASS | 报告 §5/§7/§7.1/§8/§11；证据 J.1/J.4/J.6 |

统计：PASS 4 / PARTIAL 1 / BLOCKED 0 / FAIL 0。

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261129-01.md` | update | 头部结论、§1 第 8/9 条、§7 价目（改为实际模型）、新增 §7.1 真实用量与偏离声明、AC-4 矩阵行、§10.2 新增两条 |
| `.ai/evidence/OBWEB-20261129-01-validation.log` | update | 追加 J 节（J.1 前置与凭据隔离 / J.2 连通性旁证 / J.3 真实渲染 / J.4 用量估算 / J.5 CC 字幕问题 / J.6 环境恢复回读） |
| `.ai/tasks/OBWEB-20261129-01/RECEIPT.md` | update | 本回执（R5） |
| `.ai/tasks/OBWEB-20261129-01/TASK.md` | update | BLOCKED→CLAIMED→RUNNING→SUBMITTED 与三 SHA |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

**候选包零改动**：`F:\tmp\ytds-byo-20261129\adapt` 内 10 文件未改，哈希沿用报告 §5 表。本轮未提交任何第三方源码、真实字幕文本、凭据或截图。

## 4 本地交付物（不上传）

- 候选适配副本（10 文件）与原版副本：本地保留，哈希见报告 §5。
- 试验仓库内恢复前状态已留 `.bak-r5final` 副本（Bridge `data.json`、`appearance.json`、`obsidian.json`），snippet 改为 `.bak-r5final` 移出 `snippets/`。

## 5 成果与 SHA

- artifact_sha：`851b697b6b933712a19dfc90a5638cca27c92c51`（报告 + 证据）
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。

## 6 未完成（not_done）

- **用量精确值**：无计数器、无计费接口，只有估算区间（§7.1）。
- **预算硬熔断**：源码内没有请求计数与自动停止，需单独授权改动。
- **CC 字幕刷不出**：未复现到失败率、未统计、未改抓取逻辑（超本任务范围）。
- `options.html` 在该宿主仍不可达；popup 视口约 320×130 需滚动；Media Extended 共存样式未测；长视频稳定性未测。
- 运行中的 Obsidian 实例未能关闭（`taskkill` 被拒），恢复项自下次启动生效。

## 7 待上游决策（open_questions）

1. **用量偏离是否接受**：估算请求数上界越过「≤20 请求」授权，原因是没有运行时熔断；是否要求加计数熔断后再进入下一轮。
2. **AC-4 判定**：真实译文双行已出现但有上述限制，是否按 PASS 接受。
3. **CC 字幕问题归属**：OB 内 YouTube 原生 CC 轨间歇取不到，是否需要单独立任务处理（重试/备用轨/延迟取轨），还是接受「原轨缺失即降级」。
4. **key 持久性口径**：`storage.local` 为追加写日志，清除只保证读回未配置，非物理擦除；是否另行说明或用系统钥匙串。
5. **是否接受 `setup.html` + popup 内嵌面板**作为 AC-2 合格配置入口证据（R4 遗留，本轮已由真实 key 端到端验证，建议一并确认）。
6. **扩展 id 随目录变化**：正式升级固定 id 还是一次性迁移（R4 遗留）。

## 8 同步状态

已推送 `origin/task/OBWEB-20261129-01`（唯一授权 URL）；未推 `main`、未合并、未强推、未改历史。三 SHA 分离：成果在前、回执在后、`remote_head_sha` 为 `ls-remote` 观测值。公开仓不含第三方源码、真实字幕、key、Cookie、个人路径、Vault 名或截图。

---

# OBWEB-20261129-01 回执（R6 预算门收尾）

## 1 结论

R6 按 R5 审查指令完成最小收尾，全程零真实收费请求：

1. **请求硬计数已实现**：`SPEND_CAP=20` 构建期常量，计数器存 `storage.session`（跨 worker 重启持久）；`chargePaid()` 在每次付费 fetch 发出前调用，覆盖 LLM `/chat/completions`、DeepL `/translate`、TTS synthesis、`byoTest`/`ttsTest` 探针；重试与批二分的每次子请求单独计费；`GET /models`、`/languages`、voices 目录读取免费。达 cap 发送前抛 `spendCapped`、`enqueue` 拒新任务、`pump` 清空存量队列。
2. **显式停止/错误降级**：content.js 收到 `spendCapped` 后停止一切 BYO 翻译请求，active cue 显示原字幕行（单行原文，无残留"…"），已译句子保留缓存显示；导出循环立即中止（cancelled + code=spendCapped）。
3. **Retry-After 已消费**：`throwForStatus()`（LLM/DeepL 共同 choke point）在 429 读取该头、钳制 ≤60s，pump 采用（不低于既有指数退避）；无头 429 保持 3s 起步。TTS 侧未动（不影响主干不扩展）。
4. **usage 可得性**：扩展无计数器/无 token 计量（R5 J.4 结论复核不变）；保守门禁方案已上报（请求侧硬停 + token 按批上界估算 + 用户控制台对账），原授权不自动延长。
5. **CC 只读定位完成**：4 公开样本，1 个 OK + timedtext 两次 200 空 body，3 个 LOGIN_REQUIRED（bot 门控）。**取轨失败成立**——平台对无会话上下文请求拒绝返回字幕内容（非 429、非轨道不存在、非渲染失败）；未绕过（无 Cookie 注入/PO token/重试轰炸）；最小方案三选一已上报待决策。
6. **测试配置恢复确认**：Obsidian 已正常退出，`obsidian.json` 正式 Vault open:true、试验仓库无 open 键；Bridge disabled、snippet 未启用——R5"下次启动生效"已落地，无需回置备份。
7. **实现中修复 1 个缺陷**：`chargePaid` 曾在 try 块内，`spendCapped` 被 catch 改写为 `netfail` 触发重试；已移出 try（R6-D1 覆盖）。

整体 **PARTIAL**：AC-3 升至 PASS（离线口径）、AC-4 改善（预算门补齐、真机部分维持 R5）、AC-5 恢复项确认；正式部署仍未批准。

## 2 验收矩阵（R6 增量）

| 编号 | R5 | R6 | 依据 |
|---|---|---|---|
| AC-3 | PARTIAL | **PASS（离线口径）** | Retry-After 消费 + 钳制（R6-C3）；离线 S3–S5（R6-D1）；真机口径维持 R5 |
| AC-4 | PARTIAL | PARTIAL（改善） | 预算门补齐（R6-C1/C2/D1）；零真实请求，真机部分与正式部署待上游 |
| AC-5 | PARTIAL | PARTIAL（恢复确认） | 恢复回读（R6-B1/B2）；候选包 R6 哈希（R6-F1）；回滚点 bak-r6pre |

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261129-01.md` | update | R6 报告（AC 增量、实现细节、CC 定位、恢复确认、哈希） |
| `.ai/evidence/OBWEB-20261129-01-validation.log` | update | 追加 R6 前缀条目（B/C/D/E/F/G），R5 历史原样保留 |
| `.ai/tasks/OBWEB-20261129-01/RECEIPT.md` | update | 本回执追加 R6 节 |
| `.ai/tasks/OBWEB-20261129-01/TASK.md` | update | CHANGES_REQUESTED→RUNNING→SUBMITTED 与三 SHA |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

**候选包（本机留存，不上传）**：`background.js`（spend gate + Retry-After，SHA-256 `5AC962A06AB00392FCC0690175E7D1BFFC5B89F6036347F2262FA26945820C61`）、`content.js`（停止降级，`9E71882F6FE5727B2549D111949597461E6BD8F58C9267ABB33F8C4E77834A91`）；回滚点 `background.js.bak-r6pre`（`54FD061DB4F999715DC03ADA98D5475863333F87B910741DDAB65872536FF23B`）。

## 4 验证证据（全部离线，零真实请求）

- `harness/run-r6.js`（新增）8/8 PASS：硬计数恰 20 次 HTTP、重试/二分计数、Retry-After 12s 消费 / 3600s 钳 60s / 无头保持 3s、缓存命中不计费、跨重启持久、`/models` 免费。
- 原有回归：`run.js` 14/14、`run2.js` 6/6（S19 断言按 R6 新行为更新，旧断言记录 R5 行为，见 R6-D2）。
- CC 定位：零付费只读 GET，每样本端点请求 ≤2 次。
- 环境回读：无 Obsidian 进程、9222 无监听、Bridge disabled、正式 Vault open:true。

## 5 未完成（not_done）

- 真实请求验证与正式部署（待上游批准；本轮按指令零真实请求）。
- Media Extended 共存、长视频稳定性（超范围）。
- CC 修复方案实施（先报方案待决策，不动抓取代码）。

## 6 待上游决策（open_questions）

1. CC 最小方案三选一：timedtext 空 body 退避重试并如实报"轨道空" / 引导宿主登录 YouTube / 接受降级单语并 UI 明示。
2. 保守 token/费用门禁方案（报告 §3.4）是否采纳；真实请求验证与正式部署授权时点。

### R6 三 SHA（修正提交）

- artifact_sha：`86665718f1d2ef60201d6fb1ea09e0e95f910b74`（R6 报告 + 证据 + R6 回执节）。front-matter 的 artifact_sha 已由 `851b697…`（R5 轮次值，误留）修正为本值；R5 正文历史原样保留不改写。
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。
