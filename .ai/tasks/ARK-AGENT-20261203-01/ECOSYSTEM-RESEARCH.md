# GitHub 生态初查补充 — ARK-AGENT-20261203-01

检查日期：2026-12-03  
用途：为 Codex 的架构侦察提供候选项目；不是对这些项目的独立代码审计，也不代表已安装或已集成。

## 结论先行

本次检索发现，已有项目覆盖了三条不同路线：

1. **LLM 战术 Agent 原型**：`axdvgnjzxcvbnml/arknights-llm-agent`。从 README 看最接近“看、想、打、解释”的研究目标，但其不少模块明确是 mock / skeleton / TODO，不能把 README 中的规模指标直接当成真实游戏能力已经验证。
2. **MAA + Harness Agent 编排**：`mansicer/MaaPilot`。明确支持 Codex 桌面版，并基于 MAA 承担大部分确定性自动化；适合研究 Agent 如何调用成熟执行引擎，而不是重新造自动化底座。
3. **MAA MCP 接入**：`Yum0Rin/arknights-mcp`。把 MAA 识别和操作封装为 MCP，并提供账号状态读取、资源规划和执行闭环；但 README 描述的是日常/活动编排和抄作业，不等于能自主求解陌生关卡。

另有 `morandot/arknights-skill`，属于 Codex 可安装的知识/攻略 Skill；它帮助回答干员评价、技能优先级、培养规划、术语和关卡策略，但明确不内置完整游戏数据库，也不替代实时 Wiki / 计算器。它是知识层候选，不是游戏控制 Agent。

## 候选项目

### A. arknights-llm-agent — 最贴近研究目标，优先深度审计

仓库：https://github.com/axdvgnjzxcvbnml/arknights-llm-agent

README 声称/描述：
- LLM Agent + RAG + MCP；不以 RL 为前提。
- CV + VLM 双通道感知、结构化 GameState、RAG/知识图谱/MCP、策略决策、ADB 动作层、Gym 风格环境。
- 决策输出 reasoning、action、confidence，并按 fact / retrieved / inferred / estimated / cv / vlm / mock 区分证据。
- README 同时明确慢思考、快反应、部分 VLM/YOLO、ADB 与训练模块存在 skeleton、mock 或 TODO-V100。
- README 所列 SFT 数据规模、知识库规模、测试数等均是项目自述，本轮没有逐项复现。

建议 Codex：
1. 检查最近 commit、分支、CI、issues、测试和可运行路径。
2. 区分真实实现、mock、占位、TODO；重点检查是否真的能接入实时游戏画面并完成动作闭环。
3. 运行其 CPU mock smoke test；记录结果。
4. 只复用可验证的 schema / evidence taxonomy / decision-loop 设计，不直接复制整个仓库。
5. 重点对照本任务的一个真实关卡 vertical slice，避免把 mock clear 误判为真实过关。

### B. MaaPilot — 最值得研究的 Codex Harness 编排与成熟执行复用

仓库：https://github.com/mansicer/MaaPilot

README 明确：
- 基于 MAA 项目进行大部分自动化。
- 支持 Codex 桌面版（注明 Codex CLI 不支持其定时任务功能）。
- 依赖支持看图、命令执行、文件读写、AGENTS.md 和 Skills 的 Harness。
- 包含 Agent 接管、养成目标、MAA 作业站匹配、定时日常等。
- 账号数据放本机 private 目录，合成玉/源石消费设置对话确认。
- 使用 AGPL-3.0；若借用代码或分发衍生作品，需审查许可证义务。

建议 Codex：
1. 重点读 AGENTS.md、.agents/skills、docs/harnesses/codex.md、CLI 与安全防护实现。
2. 评估其 MAA 集成方式、任务恢复、故障接管、用户确认与私有数据隔离。
3. 不把“定时日常 + 作业执行”视为“陌生关卡自主规划”。
4. 仅在许可证兼容且确有必要时复用；优先通过 MAA 官方接口做松耦合集成。

### C. arknights-mcp — MCP 工具接口与状态闭环候选

仓库：https://github.com/Yum0Rin/arknights-mcp

README 描述：
- 把 MAA 的识别 + 操作封装为 MCP。
- 账号数据支持 MAA 识别和森空岛在线取数两条路径。
- 主要流程是读状态 → 按规则决策 → 调用 MAA 执行 → 回写进度 → 循环。
- 明确识别与操作使用 MAA 模板匹配/OCR，而不是让 AI 直接读图。
- 有活动作业、资源规划、基建、日常等模块；README 对账号凭证、本地状态和单一客户端驱动有边界说明。

建议 Codex：
1. 检查 MCP 工具 schema、调用边界、MAA 版本兼容、凭证处理和写回逻辑。
2. 评估是否能作为后续 action/perception adapter；优先只读工具和模拟执行。
3. 不直接引入森空岛凭证读取，除非后续目标确实需要账号数据并经过独立安全审查。
4. 确保同一时刻只有一个控制器驱动模拟器。

### D. arknights-skill — 可安装的知识 Skill 候选

仓库：https://github.com/morandot/arknights-skill

README 描述：
- Agent Skill，覆盖干员评价、技能专精优先级、培养规划、剧情、术语、关卡策略。
- 支持本地 Doctor profile，保存用户主动提供的练度/库存/资源优先级。
- 明确声明：非官方；不捆绑游戏数据库；不替代实时 Wiki / 计算器。
- MIT License；README 提供 Codex 安装方式：`npx skills add https://github.com/morandot/arknights-skill --skill arknights-skill`。

建议 Codex：
1. 阅读 SKILL.md、references、脚本和测试。
2. 对照本项目目标判断其是否能直接提供知识问答模板、profile schema 或引用规范。
3. 先在隔离环境审查，不要未经用户确认就把它安装到全局 Codex 环境。
4. 可考虑将其作为外部可选 Skill，而非本项目核心依赖。

### E. MaaAssistantArknights (MAA) — 自动化执行底座

仓库：https://github.com/MaaAssistantArknights/MaaAssistantArknights  
文档：https://docs.maa.plus/zh-cn/

README 显示：
- 以图像识别为基础，覆盖理智作战、掉落识别、基建排班、公招、肉鸽和作业 JSON 自动战斗。
- 提供多语言接口（C / Python / Java / Rust / Go / HTTP 等）和自动战斗协议。
- 关联 MaaFramework、MaaAI、作业站等项目。
- README 标示 AGPL 系列许可，需单独核验具体依赖/组件许可。

建议：优先把 MAA 当作确定性 UI 感知/动作执行候选，GPT 负责策略规划。先研究自动战斗协议和 API，不要自己重写点击、OCR、模拟器连接和任务流水线。

### F. 其他可关注项

- https://github.com/topics/arknights — GitHub topic 索引，可继续挖掘数据、地图、工具和资源仓库。
- https://github.com/Kengxxiao/ArknightsGameData — 机器可读游戏数据候选。
- https://github.com/yuanyan3060/Arknights-Tile-Pos — MAA README 致谢的地图格子识别相关项目。
- https://github.com/ZOOT-Plus/ZootPlusBackend — MAA README 所列作业站后端关联项目。

## 对当前任务的架构建议

不要从零重建所有能力。建议拆成：

- **Knowledge / planning**：参考 arknights-llm-agent 的 evidence taxonomy、decision schema、RAG/知识图谱思路；评估 arknights-skill 的 Skill 价值。
- **Perception / action adapter**：优先评估 MAA / MaaFramework 的官方 API 与自动战斗协议。
- **Harness orchestration**：参考 MaaPilot 的 Codex/Agent 接入、故障接管和用户确认机制。
- **MCP boundary**：参考 arknights-mcp 的工具化方式，但限制工具粒度、权限和副作用。
- **Independent evaluation**：建立真实关卡基准集，记录预测、操作、战果、失败原因；mock 环境只用于软件测试，不得作为真实游戏能力证据。

## 必须保持的证据边界

- README 宣称 ≠ 代码已实现 ≠ 本地可运行 ≠ 真机验证通过。
- 模拟环境过关 ≠ 真实游戏关卡过关。
- 抄作业成功 ≠ 自主理解和求解关卡。
- RAG 能检索攻略 ≠ Agent 能实时感知并执行。
- “训练数据量/测试数量/图谱规模”必须回到脚本、产物和 CI 逐项核实。
- 任何凭证、账号库存或个人配置只留本地，不进入公开协作仓库。
