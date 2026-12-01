---
task_id: NEXUS-WML-20261202-01
issuer: chatgpt
executor: codex
objective: "交付一个纯本地、无付费 API、无新增依赖的浏览器端二维部分可观测世界实验室，公平比较反应式、记忆型与预测模型型 Agent。"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/0c803610e3194ab359fa7877750206950064fba0/.ai/PROJECT.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/15cd2d3341d6efa50f337ddc43c6538618b7cc14/.ai/tasks/AH-CODEX-BOOT-01/RECEIPT.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/d1ec1dde456559dd7f20460ee625d8583856b584/.ai/tasks/AH-SKILLS-THEME-20261201/REPORT.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b5a725ac78463d68c1ac39284203489bd70f7936/.ai/tasks/AH-SR-02/skills-inventory.json"
allowed_scope:
  - .ai/tasks/NEXUS-WML-20261202-01/
  - .ai/tasks/index.json
forbidden_scope:
  - "main、其他任务分支、既有任务成果；禁止合并、强推、覆盖或删除其他分支"
  - "真实 Obsidian Vault、Knowledge Atlas 私有仓库、私人笔记/文件/会话、用户目录及任何本机私人数据"
  - "Codex/Codex++ 启动配置、主题备份、model catalog、认证、MCP、系统设置、共享 Skills Registry 或已安装 Skill 的修改"
  - "安装依赖、使用付费 API、外部 CDN/字体/脚本、联网采集、遥测、账号或云端同步"
  - "将真实路径、用户名、凭据、Cookie、Token、私人数据或原始敏感日志写入公开仓库"
depends_on: []
deliverables:
  - .ai/tasks/NEXUS-WML-20261202-01/TASK.md
  - .ai/tasks/NEXUS-WML-20261202-01/DESIGN.md
  - .ai/tasks/NEXUS-WML-20261202-01/RESEARCH-NOTES.md
  - .ai/tasks/NEXUS-WML-20261202-01/TEST-PLAN.md
  - .ai/tasks/NEXUS-WML-20261202-01/prototype/index.html
  - .ai/tasks/NEXUS-WML-20261202-01/prototype/styles.css
  - .ai/tasks/NEXUS-WML-20261202-01/prototype/src/
  - .ai/tasks/NEXUS-WML-20261202-01/prototype/tests/
  - .ai/tasks/NEXUS-WML-20261202-01/README.md
  - .ai/tasks/NEXUS-WML-20261202-01/REPORT.md
  - .ai/tasks/NEXUS-WML-20261202-01/RECEIPT.md
  - .ai/tasks/NEXUS-WML-20261202-01/validation.log
acceptance:
  - "AC-0 领取前只做零费用运行时自检；Codex CLI/当前执行会话不可用时立即 BLOCKED，不修复启动配置、不改主题、不绕过门禁"
  - "AC-1 原型在本地浏览器运行，无需登录、网络、付费 API、构建工具或第三方依赖；所有资源本地提供"
  - "AC-2 至少三个可复现的手工场景；同一场景与 seed 对所有 Agent 使用相同地图、起终点、局部观测范围和步数上限"
  - "AC-3 实现反应式、记忆型、预测模型型三种策略；严格限制各自可访问的信息，不允许 Agent 读取隐藏全图"
  - "AC-4 预测模型在线学习动态障碍的状态转移，展示预测、置信度、实际结果、误差与更新；未知/非连续观测不得伪造转移样本"
  - "AC-5 显示局部观察、Agent 记忆、预测轨迹、事件日志及成功率/步数/碰撞/探索覆盖/预测准确率；评估器真值不得泄漏给 Agent"
  - "AC-6 支持单步、播放/暂停、重置、场景/seed 切换、批量对照和 JSON/CSV 导出；批量对照对所有 Agent 使用相同场景-seed 集"
  - "AC-7 自动测试覆盖确定性、地图可达性、部分观测隔离、记忆更新、转移模型、预测误差更新、碰撞顺序、批量统计与导出；附浏览器手工冒烟记录"
  - "AC-8 UI 清晰、响应式、键盘可操作，隐藏全图/观察者视图若提供必须明确标为仅供实验者查看，不得成为 Agent 输入"
  - "AC-9 交付说明明确这是教学用 toy model / model-based planning 演示，不声称代表通用 AI 世界模型、真实认知机制或普遍实验结论"
  - "AC-10 仅在本任务分支提交；完成 precheck、未推送历史扫描、唯一 push URL 核验、固定 SHA 与远端回读；main 与其他任务分支保持不变"
sync_mode: CHECKPOINT
status: CHANGES_REQUESTED
result: PASS
branch: task/NEXUS-WML-20261202-01
issue: none
claimed_by: codex
claimed_at: "2026-12-02T01:37:10+08:00"
artifact_sha: 6932c7421ba8575307dbc4a3840cd94b871e968e
receipt_sha: a207acb7535a8276116f5722413ed3e0ccc76242
remote_head_sha: fa9f045442c56fb67a5c237abefa2d0226b55f43
head_sha: 6932c7421ba8575307dbc4a3840cd94b871e968e
updated_at: "2026-12-02T02:12:00+08:00"
---




# NEXUS-WML-20261202-01 · NEXUS World Model Lab

执行端：Codex。上游设计与验收：ChatGPT。独立复核可在 Codex 提交后另行委派 DSH；本轮不要求 DSH 并行改写同一工作区。

## 开工前置检查
1. 固定基线为 `0c803610e3194ab359fa7877750206950064fba0`，确认当前任务分支与远端跟踪引用一致。
2. 只做零费用、只读的 Codex 当前入口/会话可用性检查。AH-CODEX-BOOT-01 仅证明特定 CLI 解析检查通过，真实新会话当时仍待补验；因此不得据此假设当前会话必然可用。
3. 若当前执行会话不可用，或必须修改 Codex++ 配置/主题备份才能继续，立即将任务置为 BLOCKED 并提交最小非敏感证据；不要自行修复或扩大任务范围。
4. 若可执行，先读取本任务 DESIGN.md 与 TEST-PLAN.md。可复用现有 Codex `frontend-design` Skill（AH-SKILLS-THEME-20261201 记录了本地文件 parity，但未验证运行时调用）；仅在当前环境确实可用时使用。不得安装、覆盖或分发 Skill；不可用时使用原生 HTML/CSS/JS 完成。

## 实现约束
- 所有实现、测试、报告和证据均留在本任务目录；仅允许为 taskctl 更新 `.ai/tasks/index.json`。
- 使用原生 HTML/CSS/JavaScript ES modules；不得引入框架、包管理器或外部资源。
- 先完成核心逻辑与确定性测试，再完成 UI。不要为视觉效果牺牲实验公平性或可解释性。
- 预测 Agent 必须从自身可观察到的连续障碍位置学习转移；不能直接读取隐藏路线或未来真值。
- 不要求预测 Agent 在所有场景都胜出；要求提供至少一个可复现的场景，证明其预测确实影响规划决策，并诚实报告负面/无差异结果。
- 不写浏览器 localStorage、不上传实验记录、不连接 Knowledge Atlas 或任何个人数据源。

## 状态记录
| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-12-02 01:15 | PENDING | chatgpt | 已发布固定基线任务包，等待 Codex 领取 |
| 2026-12-02 01:37 | CLAIMED | codex |  |
| 2026-12-02 01:38 | RUNNING | codex |  |
| 2026-12-02 02:05 | SUBMITTED | codex | PASS: 18/18 tests, browser and export smoke complete |
| 2026-12-02 02:12 | CHANGES_REQUESTED | chatgpt | P1: remove evaluator scenario truth from Agent snapshot interface; see REVIEW.md |