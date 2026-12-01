# NEXUS · Research Grounding
## What the MVP demonstrates — and what it does not

状态：上游研究注记，作为 DESIGN.md 的概念边界与后续学习路线。  
本文件不把教学原型包装成已完成的学术实验。

## 1. 部分可观测：为什么需要记忆

真实环境状态并不总能被 Agent 直接观察到。POMDP 研究把这类问题形式化为部分可观测马尔可夫决策过程：Agent 依据有限观察与历史信息决定行动，理论上需要维护关于隐藏状态的不确定性，而不是假定自己知道完整世界。

本 MVP 只采用一个便于观察的简化方案：
- 局部视野外的格子对 Agent 保持 unknown；
- Memory Agent 保存已经观察过的静态地图；
- Predictive Agent 额外维护动态障碍的经验转移统计。

这不是完整 POMDP 求解器，也没有显式维护严格的 belief state。它只把“当前观察不等于完整状态”这一关键条件变成可交互体验。

## 2. 模型学习与规划：为什么要让 Agent 预测

Sutton 的 Dyna 架构把学习、规划和反应式执行联系起来：Agent 从真实交互中更新环境模型，再使用模型生成的假想经验辅助规划；模型本身也可能不完整或不准确。

本 MVP 的简化对应关系：
- 真实环境交互：观察动态障碍在相邻时间步的位置变化；
- 模型学习：维护 `position_t → position_t+1` 的经验转移计数；
- 模型式规划：在时间扩展搜索中考虑未来几步可能被障碍占据的位置；
- 误差反馈：将预测位置与实际观察比较，更新命中/误差与转移统计。

边界：这不是完整 Dyna-Q，不包含奖励函数学习、Q-learning、随机模型采样或多步虚拟经验训练。它只抽取“从经验学习一个环境模型，再用模型帮助规划”的最小闭环。

## 3. 神经世界模型：与 Ha & Schmidhuber (2018) 的区别

《World Models》提出的框架包含视觉表征模型 VAE、预测未来潜在表征的 MDN-RNN，以及使用这些表征的控制器；论文还研究了在模型生成的“dream”环境中训练 Agent 并迁移回真实环境。

本 MVP 与其区别很大：
- 使用离散、显式的网格状态，而不是从图像学习压缩潜在表示；
- 使用表格化转移频次，而不是训练 RNN/概率生成模型；
- 使用有限步规划，而不是在生成式梦境中训练控制策略；
- 不涉及 GPU、神经网络训练或强化学习。

因此项目名称中的“World Model”应按广义的环境内部模型/预测模型理解。界面与报告必须称其为“符号式教学原型”或“model-based planning demo”，不能声称复现了论文中的神经世界模型。

## 4. 本实验真正要比较的变量

| Agent | 可用信息 | 关键能力 | 刻意缺少的能力 |
|---|---|---|---|
| Reactive | 当前局部 observation | 即时反应 | 跨回合地图与动态模型 |
| Memory | observation + 已观察地图 | 记忆与已知地图规划 | 动态障碍未来预测 |
| Predictive | observation + 地图 + 经验转移模型 | 预测与模型式规划 | 完整世界状态、神经生成模型 |

这不是对“智能高低”的总排名，而是对三种信息使用机制在特定导航任务中的受控比较。

## 5. 必须保留的反例：模型也会误导行动

模型式规划依赖模型质量。若转移样本少、观察间隔不连续、环境发生变化，预测可能错误；如果 Agent 对错误模型过度自信，预测型策略可能比只依赖当前观察的策略更差。

因此：
- 预测准确率必须与样本数、置信度一起显示；
- 未观察到的转移不能补造样本；
- 模型错误必须进入日志，并影响后续估计；
- 不要求 Predictive Agent 在所有场景获胜；
- 至少设计一个模型失配或样本不足的案例，观察它何时应该退回保守策略。

这比单纯证明“预测总是更好”更有学习价值。

## 6. 后续可扩展路线（不属于本轮交付）

1. **符号状态模型（本轮）**：离散地图 + 经验转移计数 + 短视野规划。
2. **不确定性模型**：显式估计转移分布、置信区间与模型失配。
3. **动作条件模型**：学习 `P(s_{t+1} | s_t, a_t)`，而不仅是障碍自身运动。
4. **模型预测控制**：对多个候选动作序列做 rollout，比较期望收益与风险。
5. **潜在动态模型**：从图像/传感器输入学习压缩状态与时间演化，进一步研究生成式模型和 imagined rollouts。

每一阶段都应先回答一个可检验的问题，再决定是否增加复杂度。本轮只完成第 1 阶段。

## 7. 原始研究与阅读入口

1. Leslie Pack Kaelbling, Michael L. Littman, Anthony R. Cassandra (1998), *Planning and acting in partially observable stochastic domains*, Artificial Intelligence 101(1–2), 99–134. DOI: https://doi.org/10.1016/S0004-3702(98)00023-X 。论文讨论 MDP/POMDP、部分可观测环境中的规划，以及有限记忆控制器。
2. Richard S. Sutton (1990), *Integrated Architectures for Learning, Planning, and Reacting Based on Approximating Dynamic Programming*, ICML 1990, 216–224. DOI: https://doi.org/10.1016/B978-1-55860-141-3.50030-4 。Dyna 将真实交互、模型更新与基于模型的增量规划结合。
3. Richard S. Sutton (1991), *Dyna, an integrated architecture for learning, planning, and reacting*, ACM SIGART Bulletin 2(4), 160–163. DOI: https://doi.org/10.1145/122344.122377 。
4. David Ha, Jürgen Schmidhuber (2018), *World Models*, arXiv:1803.10122. https://arxiv.org/abs/1803.10122 。神经网络式视觉表征、时间预测与控制器分解的代表性工作；可结合交互版 https://worldmodels.github.io/ 阅读。

## 8. 给本项目的结论

本 MVP 的价值不在于做出一个“很聪明”的 Agent，而在于让使用者看见一个机制链条：

有限观察 → 记忆形成 → 动态规律估计 → 未来预测 → 行动规划 → 预测误差 → 模型修正。

当模型越复杂时，错误也可能越复杂。下一阶段是否值得继续，应该由可复现实验和模型误差证据决定。
