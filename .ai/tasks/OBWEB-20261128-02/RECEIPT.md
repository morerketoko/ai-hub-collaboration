---
task_id: OBWEB-20261128-02
status: SUBMITTED
result: PARTIAL
round: R2
base_sha: 3d0651295af6a80ce1654235f7c3c0daa819da66
artifact_sha: d3951a67778e169d049881b39e79df3c0aead426
branch: task/OBWEB-20261128-02
executor: doubao
submitted_at: "2026-11-28T21:20:00+08:00"
sync:
  local_commit: d3951a67778e169d049881b39e79df3c0aead426
  remote_push: "pushed; ls-remote 回读记入 TASK.md remote_head_sha"
workspace_state: "clean；仅报告、证据、回执、TASK.md、index 变动；正式 Vault、原版扩展、现有插件、他端工作区未修改"
---

# OBWEB-20261128-02 回执（R2）

## 1 结论

R2 在用户真实 Obsidian 窗口中完成了上游点名的运行补验，静态面不再重复调查：

1. **「三个黄色圆点」运行级坐实**：页面内 `__ytdsInjected=true`，`[class*=ytds]` 共 7 个元素；译文行文本为 `…`、计算色 `rgb(255, 233, 138)`（源码 `#ffe98a`），英文行白字，总开关 `ytds-on`，`body.ytds-active` 带 `lang="zh-Hans"`。行随 cue 清空（cue 间隙两行皆空）。
2. **中文失败层已缩到「取轨/翻译被 429 拦」**：播放页调试器直接出现 `429` 指向 `/api/timedtext?...&lang=zh-Hans&...`，调用栈为 `window.fetch @ inject.js:1246`。即 **tlang 路线当前也 429**，所以「切到 tlang 就恢复」不成立、不能作为已验证恢复路径；配合源码 S6–S8，可解释 429 不触发降级、只让通道退避。
3. **worker 侧证据仍未取得 → UNKNOWN**：宿主只允许 Obsidian 自带 DevTools，禁止开调试端口；扩展 isolated world 在上下文下拉可见（证明内容脚本已注入），但未能稳定选中，一次探测落在 MAIN world（`chrome.runtime` 为假），已判定无效且不引用；按「同类探测最多两次」停止。**未用终端探测冒充 worker 证据。**
4. **设置面**：运行级只确认「目标语言 zh-Hans 与开关已生效」，**未**验证写入路径与刷新留存（无已授权隔离 Vault 可测）。因此 AC-3 保持 PARTIAL。
5. **探测纪律**：R1 的三次端点观测已确认超限，R2 外部端点请求 0 次、出口轮换 0 次、调试端口 0 个，仅 1 次页面访问的只读观察。

整体 **PARTIAL**：AC-1/AC-6 PASS，AC-2/AC-3/AC-5 PARTIAL，AC-4 BLOCKED。

## 2 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-1 | 播放器/扩展实例、英文来源、黄点含义 | PASS | 报告 §3.4 R7–R9；单一 `<video>` `{t:25,paused,rs:4}`；7 元素覆盖层；`…` + `rgb(255,233,138)`；S1–S4/S12 |
| AC-2 | 缩小中文翻译失败层 | PARTIAL | R10 页面级 429 指向 tlang `/api/timedtext`，栈落 `inject.js:1246`；S6–S8；worker 侧 U1 = UNKNOWN |
| AC-3 | 已有配置与恢复方案 | PARTIAL | R8 目标语言/开关生效；写入与刷新留存未验（无隔离 Vault），tlang 亦 429（R10）故自救路线未成立 |
| AC-4 | 两视频双语 ≥2 分钟 + seek + 刷新 | BLOCKED | 授权已获（R6），但连续播放会实际触发受限端点，与「尊重 429、停止连续探测」冲突；未观察到中文正常显示 |
| AC-5 | 不干扰播放与 Media Extended | PARTIAL | R13 Media Extended 会话激活日志并存；覆盖层仅一套；功能级与长时播放未做 |
| AC-6 | 零写入、脱敏、三 SHA 与回读 | PASS | E15/E16/E25；已删除非必要本机端点；新三 SHA 见 §5 |

统计：PASS 2 / PARTIAL 3 / BLOCKED 1 / UNKNOWN 0 / FAIL 0。

## 3 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/OBWEB-20261128-02.md` | update | 新增 §3.4 运行补验与 §9 修订记录；AC 矩阵、根因、恢复路线同步更新；§7 重写为不落代码的「最小适配设计」；删除本机端点表述 |
| `.ai/evidence/OBWEB-20261128-02-validation.log` | update | 新增 G 节 E17–E25（授权、窗口/播放器、覆盖层、cue 生命周期、页面 429、扩展 world、Media Extended、探测纪律、零写入）；E12 补自我更正 |
| `.ai/tasks/OBWEB-20261128-02/RECEIPT.md` | update | 本 R2 回执 |
| `.ai/tasks/OBWEB-20261128-02/TASK.md` | update | `start`（RUNNING）与 `submit`（SUBMITTED + 三 SHA）由 taskctl 写入 |
| `.ai/tasks/index.json` | update | 由 taskctl 同步 |

未改动：正式 Vault、原版 yt-dual-subs 扩展、现有插件与稳定构建、他端工作区、前序任务分支。**无源码改动**（R2 明确只交设计）。

## 4 证据

- 运行：E17 主桌面授权成功；E18 真实窗口与播放器状态；E19 覆盖层七元素与 `rgb(255,233,138)`；E20 cue 间隙清空；E21 页面级 429 + `inject.js:1246` 栈；E22 扩展 world 可见但探测失败（UNKNOWN）；E23 Media Extended 并存；E24 四 webview 一致、探测纪律。
- 静态（沿用 R1，不重复调查）：S1–S12。
- 门禁：precheck PASS（2 文件，显式 `-AllowPath` 数组）；history-scan 以 `-Branch task/OBWEB-20261128-02` 为基线；`ls-remote` 回读见 `TASK.md`。

## 5 成果与 SHA

- artifact_sha：`d3951a67778e169d049881b39e79df3c0aead426`（报告 + 证据）
- receipt_sha 与 remote_head_sha 依 v1.2 只记录在 `TASK.md`，本回执不自引用。

## 6 阻塞与未完成

- **BLOCKED（AC-4）**：连续 ≥2 分钟播放会真实触发受限端点，与「尊重 429、停止连续探测」直接冲突；在限流解除前不做强行驱动，也不轮换出口规避。两视频 × ≥2 分钟 + seek + 刷新**未执行**。
- **UNKNOWN（worker 面）**：`cfgReady` 结果、`translate` 消息回包错误类别、gtx/tlang 请求的 status 与 length 均未取到（不能开端口，扩展 world 未能稳定选中）。
- **UNKNOWN（tlang 有效性）**：唯一相关运行观测是 tlang 请求 429，故「tlang 有有效字幕」**尚未证实**；按上游要求不预设切换即可恢复。
- **未做**：隔离 Vault 内的引擎选择、设置读写与刷新留存测试（未确认存在已授权可加载该扩展的测试 Vault）。

## 7 待上游决策

1. **恢复路线优先级**：当前 gtx 与 tlang 均 429，任何「换引擎」方案都需先在限流解除后复测 tlang 有效性；是否把「等出口/限流恢复后一次性复测」作为下一步，而不是立刻做源码适配。
2. **是否授权源码适配任务**：报告 §7 已给出最小适配设计（命名空间、能力探测、content/background/popup/options 调用点、消息与 `onChanged`、错误处理、BYO 密钥隔离、正常 Chrome sync 语义、隔离测试与回滚），本任务未实施。
3. **AC-4 执行条件**：需明确「允许在受限窗口内做一次 2 分钟播放观察」或指定他端执行，否则该项维持 BLOCKED。
4. **测试 Vault 授权**：如需 AC-3 完整闭环，请指定可加载扩展的隔离 Vault 及其授权范围。

## 8 同步状态

已推送至 `origin/task/OBWEB-20261128-02`（唯一授权 URL，fetch 与 push 一致）；未推 `main`、未建 PR、未合并、未强推、未调度。三 SHA 依 v1.2 分离：成果提交在前、回执提交在后、`remote_head_sha` 为 `ls-remote` 观测值，不参与验收。
