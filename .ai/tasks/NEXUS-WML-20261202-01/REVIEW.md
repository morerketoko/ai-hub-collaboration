---
task_id: NEXUS-WML-20261202-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PASS
artifact_sha: 6932c7421ba8575307dbc4a3840cd94b871e968e
receipt_sha: a207acb7535a8276116f5722413ed3e0ccc76242
reviewed_head_sha: a7aefc74326562ce775c7094b7b6329e0dadb676
revision: R1
reviewed_at: "2026-12-02T02:12:00+08:00"
---

# NEXUS-WML-20261202-01 · 上游独立审查 R1

## 结论

**CHANGES_REQUESTED。** 原型主体、任务范围和交付结构良好；但发现一处与核心验收 AC-5 冲突的信息边界问题，需要先做小幅修正，再完成最终验收。执行端的 `PASS` 保留为自报结果；本审查不把它改写成已独立复跑。

## 已独立核验

1. 远端分支 `task/NEXUS-WML-20261202-01` 存在，固定基线为 `0c803610e3194ab359fa7877750206950064fba0`。
2. 成果提交 `6932c7421ba8575307dbc4a3840cd94b871e968e`、回执提交 `a207acb7535a8276116f5722413ed3e0ccc76242` 与当前审查头 `a7aefc74326562ce775c7094b7b6329e0dadb676` 的祖先关系及差异范围一致：成果之后仅新增回执，再新增任务状态/索引更新。
3. 变更均位于本任务目录及 `.ai/tasks/index.json`；未发现对 `main` 或其他任务目录的改动。
4. 静态检查 12 个原型资源文件，未发现绝对本机路径、常见凭据形态、外部网络引用、浏览器持久化存储或远程请求 API。
5. 源码中三种 Agent、局部 observation、转移统计、预测误差、批量重放和导出实现均可读；测试文件合计 18 个测试用例，与报告/日志的数量一致。

**证据边界：** Codex 的 `node --test` 18/18、浏览器冒烟及下载测试有对应的 `validation.log`，但属于执行端证据。本审查容器无法解析 GitHub 主机名，未能重新克隆并独立运行；不把执行端运行记录冒充上游复跑。

## 验收矩阵

| AC | 独立结论 | 说明 |
|---|---|---|
| AC-0 | PASS（执行端证据） | 零费用入口检查记录完整；本审查未重新启动 Codex CLI。 |
| AC-1 | PASS（静态核验） | 本地资源引用、无第三方依赖/网络调用/持久化 API。 |
| AC-2 | PASS（源码与测试核验） | 四个固定场景、相同 scenario-seed 集和批量测试均存在。 |
| AC-3 | PARTIAL | 决策方法只使用 observation/context，但 snapshot 评估路径把完整 scenario 对象传入 Agent 类，见下方 P1。 |
| AC-4 | PASS（实现核验） | 只从连续可见位置学习转移并比较预测误差；小样本准确率为 0% 已如实披露。 |
| AC-5 | CHANGES_REQUESTED | `snapshot(scenario)` 接口接收评估器完整地图，违反严格的信息隔离边界。 |
| AC-6 | PASS（源码与执行端证据） | 单步、播放/暂停、重置、批量与 JSON/CSV 导出均有实现和测试/冒烟记录。 |
| AC-7 | PARTIAL（执行端证据） | 18 个测试用例齐全且日志记录 18/18；本审查未能独立执行。 |
| AC-8 | PASS（静态核验） | 键盘快捷键、aria 声明、观察者视图标识与窄屏冒烟记录存在。 |
| AC-9 | PASS | 页面、README 和报告均明确限定为教学 toy model。 |
| AC-10 | PARTIAL（远端核验） | 固定分支、提交祖先关系和路径范围已核实；precheck/history-scan/唯一 push URL 仅有执行端日志证据，未由本审查本机重跑。 |

## P1 · 必须修正：评估器完整地图进入 Agent snapshot 接口

定位：

- `prototype/src/agents.mjs:123`：`MemoryAgent.snapshot(scenario)` 调用 `observedCoverage(this.memory, scenario)`；该函数读取 `scenario.map`。
- `prototype/src/agents.mjs:347`：`PredictiveAgent.snapshot(scenario)` 将同一个完整 scenario 继续传给父类。
- `prototype/src/simulation.mjs:120`：`summarizeSession` 调用 `session.agent.snapshot(session.world.scenario)`。
- `prototype/src/ui.mjs:216`：渲染路径也把 `session.world.scenario` 传入 Agent snapshot。

当前 `decide()` 并未使用这份完整地图，snapshot 目前只用它计算覆盖率；因此没有证据表明当前行为结果被该信息污染。但完整评估器真值已经通过 Agent 对象的方法参数进入 Agent 类，严格意义上无法满足“评估器真值不得泄漏给 Agent”。

**修正要求：**

1. `MemoryAgent.snapshot()` / `PredictiveAgent.snapshot()` 不再接收 scenario 参数；删除 Agent 类内对 `scenario.map` 的读取。
2. 覆盖率完全由 evaluator 计算。优先复用 `simulation.summarizeSession` 已有的 `session.evaluatorObserved` 与 `walkableCount`；UI 的记忆进度条读取 evaluator summary，不从 Agent snapshot 取覆盖率。
3. 所有调用点改为 `agent.snapshot()`，不传 `world`、`scenario` 或完整地图。
4. 增加回归测试，确保 summary/UI 调用 snapshot 时不传 evaluator truth，且 Agent 的决策输入仍仅含 observation 与公开 context。
5. 更新报告和验证日志，重新运行全部自动测试及必要浏览器冒烟；修复后提交新 artifact/receipt SHA，不覆盖原提交。

## P2 · 非阻塞改进建议

1. **显示预测样本数。** `predictForward` 已保存 `sampleCount`，但预测列表只显示 confidence。当前单一样本会显示 100%，容易被理解为校准概率。建议显示 `n=1`，并把它解释为“已观察转移中的众数频率”，而非统计校准置信度。
2. **修正预测计划可视化。** `PredictiveAgent.decide` 将 `lastPlan` 设为 `best.followUpPath`，没有包含实际选择的 `best.next`；路径线可能漏掉第一步。建议把所选下一格加入可视化路径。
3. **记录状态混叠限制。** 当前转移模型只用障碍位置作为状态键；往返巡逻在同一位置具有不同运动方向，位置本身不是充分的 Markov 状态。报告中的 0% 预测准确率是有价值的负面证据。未来可增加 heading/last displacement 作为状态特征，但本轮不要求扩展算法或追求 Predictive 胜出。

## 修订范围与停止条件

只修 P1 信息边界问题并补对应回归；P2 留作后续迭代，不作为本轮阻塞。保持原任务分支和授权路径，不改 `main`、不安装依赖、不接入私人数据、不触碰 Codex 配置。完成后更新 TASK/index、报告、回执和固定 SHA，交回上游复审。
