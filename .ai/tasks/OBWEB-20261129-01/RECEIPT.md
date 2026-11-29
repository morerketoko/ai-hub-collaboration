---
task_id: OBWEB-20261129-01
status: SUBMITTED
result: PARTIAL
round: R5
base_sha: ff77458632cf671f79f3838371229f522eb82414
artifact_sha: 851b697b6b933712a19dfc90a5638cca27c92c51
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
