---
task_id: OBWEB-20261128-02
status: SUBMITTED
result: PARTIAL
base_sha: 3d0651295af6a80ce1654235f7c3c0daa819da66
artifact_sha: d335b0a9c9fbc3fd9bc4edc60428844895a2e428
branch: task/OBWEB-20261128-02
executor: doubao
submitted_at: "2026-11-28T17:34:00+08:00"
sync:
  local_commit: d335b0a9c9fbc3fd9bc4edc60428844895a2e428
  remote_push: "pushed; ls-remote 回读见 TASK.md remote_head_sha"
workspace_state: "clean；仅新增报告、回执、证据；正式 Vault、原版扩展、现有插件、他端工作区未修改"
---

# OBWEB-20261128-02 回执

## 1 结论

「下方三个黄色圆点」= yt-dual-subs 译文行的 `…` 待翻译占位符（默认浅黄 `#ffe98a`），说明**译文请求已发出但未结算**，不是缺失原始字幕，也不是 YouTube 控件。英文行来自页面自抓的 `/api/timedtext` 原轨（复用播放器 pot，不经扩展后台）；中文在默认 `engine=auto` 下走后台 gtx，而当前出口 IP 实测 **HTTP 429**，且按设计 429 不触发 tlang 降级、只让 gtx 通道退避（2 s→60 s），于是译文行长期停在 `…`。第二道阻塞：扩展设置只写 `chrome.storage.sync`，本宿主无此存储，无法把引擎切成 tlang 自救。真机双语验收因主桌面会话授权超时未执行。

整体 **PARTIAL**：AC-1/AC-6 PASS，AC-2/AC-3 PARTIAL，AC-4 BLOCKED，AC-5 UNKNOWN。

## 2 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-1 | 播放器/扩展实例、英文来源、黄点含义 | PASS | 报告 §2、§3.1 R1–R4、§3.2 S1–S4/S11–S12 |
| AC-2 | 缩小中文翻译失败层 | PARTIAL | 报告 §3.1 R5（3/3 429）+ §3.2 S6–S8；缺 worker 控制台（U1/U3） |
| AC-3 | 恢复方案与可重复步骤 | PARTIAL | 报告 §6 路线 A/B 与判定条件；路线 A 未端到端真机确认，路线 B 被 S9/S10 阻塞 |
| AC-4 | 两视频双语 ≥2 分钟 + seek + 刷新 | BLOCKED | 证据 E13：主桌面独占授权两次超时；端口/DevTools 禁用 |
| AC-5 | 不干扰播放与 Media Extended | UNKNOWN | 无播放观察；仅确认本轮零改动、未新增第二套接管 |
| AC-6 | 零写入、脱敏、三 SHA 与回读 | PASS | 证据 E15/E16；TASK.md 三 SHA 与 `ls-remote` 回读 |

统计：PASS 2 / PARTIAL 2 / BLOCKED 1 / UNKNOWN 1 / FAIL 0。

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261128-02.md` | create | 调查报告（环境、证据、AC 矩阵、根因、恢复步骤、最小源码建议） |
| `.ai/evidence/OBWEB-20261128-02-validation.log` | create | 脱敏命令/退出码/观测（E1–E16） |
| `.ai/tasks/OBWEB-20261128-02/RECEIPT.md` | create | 本回执 |
| `.ai/tasks/OBWEB-20261128-02/TASK.md` | update | CLAIMED→RUNNING→SUBMITTED 与三 SHA 记录 |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

未改动：正式 Vault、原版 yt-dual-subs 扩展、现有插件与稳定构建、他端工作区、前序任务分支。**无源码改动**。

## 4 证据

- 运行证据：E7 宿主 1.15.1（日志）、E8 Bridge/扩展清单、E10 扩展 LevelDB 当日写入 `fontLangsSeen`/`menuHintsLeft`（证明内容脚本存活且英文 cues 已渲染）、E12 gtx 三次 429。
- 静态证据：S1–S11 源码锚点（占位符、配色、两条翻译路线、429 分类、退避参数、不降级判定、设置全走 sync、`fontLangsSeen` 写入条件）。
- 门禁证据：E2/E3/E5 领取与启动的 push + `ls-remote` 回读；precheck PASS（2 文件）。history-scan 以 `-Branch task/OBWEB-20261128-02` 为基线 PASS。
- **人工复核提示**：前序门禁曾漏检真实路径，本报告已逐节自查（E16），不含本地绝对路径、分区 id、账号、Cookie。

## 5 成果与 SHA

- artifact_sha：`d335b0a9c9fbc3fd9bc4edc60428844895a2e428`（报告 + 证据）
- 领取记录：`7270d208fae0025fc4a2ada49c1a585fb47a07cb`
- RUNNING 记录：`9f830e6a1ec5262e4f588768b1ad24543cee9619`
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。

## 6 未完成

- **BLOCKED（AC-4）**：本机主桌面（用户 Obsidian 画面所在会话）独占授权两次超时，无法进入真实画面；任务禁止开端口/远程调试，故不能改由 DevTools 观察。两个视频 × ≥2 分钟 + seek + 刷新**未执行**。
- **UNKNOWN（AC-5）**：Media Extended 与字幕覆盖层的层叠/接管关系未在真实播放中观察。
- **UNKNOWN（U1/U3）**：后台 `cfgReady` 在本宿主是「resolve 空对象」还是「reject/hang」未直接取证；`chrome.storage.session` 的 `ytdsGtxGate` 门控值未在分区落盘。两种情形 UI 表现相同（`…` 常驻），故 AC-2 只判 PARTIAL。

## 7 待上游决策

1. 是否接受「实测 429 + 代码路径唯一性」作为 AC-2 的收口，还是要求在有桌面会话的条件下补 worker 控制台/网络面板证据。
2. 路线选择：**A 换出口解限流（零改动，立即可能恢复）** 还是 **B 做 settings 适配层后固定 `engine=tlang`（绕开 gtx，属源码改动）**。B 的最小改动面与测试方案已在报告 §7 给出，本轮按要求未实施。
3. AC-4 需由具备主桌面会话的一方执行报告 §6 的验收步骤，或另行授权桌面独占访问后由豆包复跑。

## 8 同步状态

已推送到 `origin/task/OBWEB-20261128-02`（唯一授权 URL，fetch 与 push 一致）；未推 `main`、未建 PR、未合并、未强推、未调度。三 SHA 按 v1.2 分离：成果提交在前、回执提交在后、`remote_head_sha` 为 `ls-remote` 观测值。
