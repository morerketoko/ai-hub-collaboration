# NEXUS World Model Lab · 交付报告

任务：`NEXUS-WML-20261202-01`

执行端：`codex`

固定分支：`task/NEXUS-WML-20261202-01`
固定基线：`0c803610e3194ab359fa7877750206950064fba0`

## 1. 结论

交付一个可直接由本地静态服务器运行的浏览器实验台。原型使用原生 HTML、CSS 和 JavaScript ES modules，无框架、包管理器、CDN、远程字体、遥测、账号或付费 API。

实现包含四个手工场景和三种策略。核心逻辑先于 UI 完成，自动测试覆盖确定性、可达性、部分观测隔离、记忆更新、转移学习、预测误差、碰撞顺序、批量公平性与导出。浏览器手工验证覆盖控制按钮、状态重置、观察者视图、批量对照、预测改动作、JSON/CSV、桌面与窄屏布局。

结果判定为 **PASS**。预测型 Agent 没有在所有场景或 seed 中胜出；`prediction-junction / seed 18` 提供了一个可复现的预测影响动作案例，同时批量样本显示其预测准确率为 0%，该负面结果被如实保留，而不是用于宣称预测普遍有效。

## 2. 验收矩阵

| AC | 结果 | 证据 |
| --- | --- | --- |
| AC-0 | PASS | 领取前只执行零费用、只读运行时检查；`codex-cli 0.142.0`、当前会话、Git 基线与远端分支可用。未修改启动配置、主题或认证。 |
| AC-1 | PASS | 静态原型由本地服务器运行；HTML 仅引用本地 `styles.css` 与 `src/ui.mjs`，源码无 `http(s)://`、`fetch(`、`localStorage` 或 `sessionStorage`；干净页面控制台无错误。 |
| AC-2 | PASS | 四个固定场景均为 16 × 12；T-01/T-02/T-03 验证重建、seed 差异与全图可达；批量运行对相同场景-seed 集使用同一 Agent 规则。 |
| AC-3 | PASS | Reactive 无跨回合状态；Memory 只写入 observation；Predictive 只从连续真实观察建立转移样本；T-04/T-05/T-06/T-08 和 simulation 输入隔离测试通过。 |
| AC-4 | PASS | 预测面板显示 1-4 步占用、置信度、样本数、误差与模型更新；T-09/T-10 通过；`prediction-junction / seed 18` 在 T12 记录 `up → right`，最终 15 步成功。 |
| AC-5 | PASS | UI 展示局部观察、记忆、计划、预测轨迹、事件日志、步数、覆盖率、碰撞、成功率与预测准确率；观察者视图明确标为 `OBSERVER TRUTH · 展示层`。 |
| AC-6 | PASS | 单步、播放/暂停、重置、场景/seed/Agent 切换、批量对照、JSON/CSV 均实测；UI 批量对照生成 5 个 seed × 3 Agent = 15 episodes。 |
| AC-7 | PASS | `node --test` 为 18 passed / 0 failed；`node --check` 覆盖 10 个源码模块；浏览器冒烟记录见 `validation.log`。 |
| AC-8 | PASS | 47 个 HTML ID 唯一；键盘 `S`、`Space`、`R`、`B` 与 `aria-keyshortcuts` 存在；390px 视口滚动宽度 375px，无横向溢出，按钮约 113 × 36px。 |
| AC-9 | PASS | 本报告、README 与页面文案明确称为教学用 toy model / model-based planning 演示，不宣称通用 AI、神经世界模型或普遍认知结论。 |
| AC-10 | PASS | 仅使用固定任务分支；claim/start 已推送并回读；提交前执行 taskctl validate、precheck、未推送历史敏感扫描与唯一 push URL 核验；推送后执行 `ls-remote` 回读。未改 `main` 或其他任务分支。 |

## 3. 实现结构

| 模块 | 职责 |
| --- | --- |
| `src/rng.mjs` | 确定性随机数与平局顺序 |
| `src/scenarios.mjs` | 四个固定场景、可达性辅助 |
| `src/world.mjs` | 网格、障碍巡逻、回合顺序与碰撞判定 |
| `src/observation.mjs` | 5 × 5 局部 observation 和信息裁剪 |
| `src/memory.mjs` | 已观察地图、访问计数与覆盖 |
| `src/planner.mjs` | BFS、frontier 与时间扩展风险规划 |
| `src/agents.mjs` | Reactive、Memory、Predictive 策略 |
| `src/simulation.mjs` | 单局、批量、统计与公平重放 |
| `src/exporter.mjs` | JSON/CSV 序列化与转义 |
| `src/ui.mjs` | 画布、面板、控制、事件与下载 |

## 4. 自动测试

命令：

```powershell
node --test
```

结果：`18 passed / 0 failed`。覆盖项对应 TEST-PLAN：

- T-01/T-02：世界重建与 seed 行为。
- T-03/T-04/T-05：可达性、5 × 5 边界、只更新已观察格。
- T-06/T-07：Reactive 无状态、Memory BFS 与 frontier。
- T-08/T-09/T-10：连续观察门槛、置信度、预测误差更新。
- T-11/T-11b：预测占用影响规划，固定自然场景可复现。
- T-12/T-13/T-14/T-15：碰撞优先级、批量公平、指标边界与导出。
- 额外测试：episode 只报告一个终态，simulation 不向 Agent 暴露真值。

## 5. 浏览器与导出

- 干净桌面页面：1280px 视口，`#worldCanvas` 为 Canvas，界面无错误或警告。
- 390px 视口：`innerWidth=390`，`bodyScrollWidth=375`，前三控制按钮约 113 × 36px。
- 控制与状态：Reset、单步、播放/暂停、观察者视图、场景/seed/Agent 切换均实际触发 UI 状态变化。
- 批量对照：`prediction-junction`、seed 18-22、3 Agent，共 15 episodes。
- JSON 实测可解析，batch episodes 为 15。
- CSV 实测 15 条数据、12 列，三个 Agent 均存在；逗号文本通过标准转义。
- 浏览器测试下载文件已删除。

## 6. 三 Agent 对照

固定集合：`prediction-junction`，seed `18,19,20,21,22`，每个 Agent 5 局。

| Agent | 样本 | 成功 | 碰撞 | 超时 | 成功率 | 碰撞率 | 平均步数 | 平均覆盖 | 预测样本 | 预测准确率 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Reactive | 5 | 3 | 2 | 0 | 60% | 40% | 12.4 | 46% | 0 | N/A |
| Memory | 5 | 4 | 1 | 0 | 80% | 20% | 12.8 | 47% | 0 | N/A |
| Predictive | 5 | 4 | 1 | 0 | 80% | 20% | 12.8 | 47% | 10 | 0% |

结论边界：该集合中 Memory 与 Predictive 的成功率和碰撞率相同，Predictive 的 10 个可核对预测均未命中。不能据此说预测模型无效，也不能说它普遍更好。它展示的是少量样本下模型可能误导或暂时没有收益。

## 7. 预测影响动作的固定证据

场景 `prediction-junction`，seed `18`，Agent Predictive：

- 第 11 步观察到障碍从 `(11,5)` 移到 `(10,5)`，形成连续转移样本。
- 第 12 步原先倾向 `up`；1 步预测为 `(11,5)`、置信度 1，未来占用改变选择为 `right`。
- 事件日志记为 `prediction-changed-action`，风险从 16 降至 0。
- 第 13 步模型样本不足，明确退回 Memory 规划。
- episode 最终 `SUCCESS`，共 15 步。

## 8. 未覆盖与限制

- 场景和 seed 样本很小，不能推出普遍规律。
- 转移模型是离散频次表，不是 POMDP belief solver、Dyna-Q、RNN 或神经世界模型。
- 预测准确率为 0% 的小样本结果已保留；没有为了让 Predictive 胜出而调参。
- 浏览器下载在自动化浏览器中验证了文件结构与解析，未对用户实际下载目录做持久管理。
- 没有进行隐私数据、账号、云同步或外部服务集成，因为任务明确禁止。

## 9. 复现

```powershell
python -m http.server 8000 --directory .ai/tasks/NEXUS-WML-20261202-01/prototype
cd .ai/tasks/NEXUS-WML-20261202-01/prototype
node --test
```

详细命令与结果见 `validation.log`。
