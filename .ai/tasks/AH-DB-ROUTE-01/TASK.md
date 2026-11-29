---
task_id: AH-DB-ROUTE-01
issuer: chatgpt
executor: doubao
objective: "将豆包日常执行默认改为低干扰、CLI/API 优先，在不牺牲任务完成度的情况下减少桌面识屏和前台操作"
base_commit: 5bdaa4e7004d9ca2f2b27808875d72ca10efd502
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/skills-inventory.json"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/28947146aaf5900a02c42b04666abd1b273d5114/.ai/tasks/AH-P12-D/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/c0f39cf1d653f41acd7a93ff6e77d4d941e10767/.ai/tasks/KH-AUTO-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5bdaa4e7004d9ca2f2b27808875d72ca10efd502/.ai/tasks/KA-MAP-01/REVIEW.md"
allowed_scope:
  - .ai/tasks/AH-DB-ROUTE-01/
  - .ai/tasks/index.json
  - .ai/reports/AH-DB-ROUTE-01.md
  - .ai/evidence/ah-db-route-01-validation.log
forbidden_scope:
  - "原始知识库、插件数据/配置、系统权限、软件安装/升级、付费服务、认证/令牌/会话、应用内置Skill及平台安全策略、浏览器既有用户配置、其他执行端成果、自动任务时间/代码、main、强推、公开私人材料"
depends_on:
  - AH-SR-02
  - AH-P12-D
  - KH-AUTO-01
  - KA-MAP-01
deliverables:
  - ".ai/tasks/AH-DB-ROUTE-01/ROUTING.md：精简可复用执行路由规则及已验证工具表"
  - ".ai/tasks/AH-DB-ROUTE-01/RECEIPT.md：实际生效入口、验证证据及限制"
  - ".ai/reports/AH-DB-ROUTE-01.md：脱敏简报"
  - ".ai/evidence/ah-db-route-01-validation.log：最小实测证据"
acceptance:
  - "AC-1 已有能力核对：本机实际可用的shell/文件/Git/gh及相关Skill、CLI、MCP；区分已安装、可调用、未知；不复制配置或凭据"
  - "AC-2 在平台支持的既有用户级规则/Skill入口最小部署低干扰默认策略，保持明确需要GUI的任务可完成，说明跨新会话生效证据或限制；不可部署则提供可直接使用的短规则"
  - "AC-3 实际至少完成本地合成Markdown新增查重读回及Git远端只读发现两类任务，全程0前台识屏/鼠标键盘控制调用；证明已有门禁及自动流程未改动；若有现成无头工具再做一次无敏感公开网页探测"
  - "AC-4 记录实际耗时、结构化调用与视觉调用次数（可见才记录）、真实计费可见性；不虚构节省比例；无额外付费、无新定时器、无扩大权限，正常流程不受影响"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-DB-ROUTE-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-29T20:15:29+08:00"
artifact_sha: 54209c178dda1cd4104c0c97d944e13a95764cdd
receipt_sha: 0451b61d62b7d05e61229e93c97a6f5480018631
remote_head_sha: e361f11328dc143ed76cf458aab60808d23b678f
head_sha: 54209c178dda1cd4104c0c97d944e13a95764cdd
updated_at: "2026-11-29T20:39:38+08:00"
---




# 豆包低干扰执行策略 · MVP

用户要求尽可能减少占用前台屏幕、鼠标键盘和视觉模型额度，同时保留执行能力。不是禁用 Computer Use，也不要求修改软件内部实现。依据已批准 AH-SR-02 清单：存在 computer-operator、computer-use-automation、browser-use 等声明技能；github-remote、github-checkpoint-sync、obsidian-markdown、obsidian-bases、skill-creator-for-work 亦已登记。实际已交付的 KH-AUTO-01 / KA-MAP-01 已证明 PowerShell/Python/git/gh 和既有知识流程可用，清单声明不等于所有工具已实测。优先复用本机现行 Skills Registry 和 AH-P12-D 常驻短规则（实际路径与接口以本机为准；上游公开镜像没有主注册表文件，不要新建第二真源）。按协议工作区隔离、依赖实际 ACCEPTED、先收尾其他 active task，检查当前远端及身份。

## 路由
- 默认 quiet / CLI-first：用直接文件读写、结构化解析、已批准脚本完成可确定的本地任务；git/gh 或现有 GitHub 接口处理协作，保留全部门禁；Obsidian 普通新增按既有 Markdown Skill 查重、模板、读回，不打开 Obsidian UI，不碰 KG 原生状态。重复步骤批量处理、只回传必要摘要；不要把全文或大量日志反复喂给模型。
- 原生 API / MCP 适用于没有合适本地脚本或需要应用状态、服务接口的操作。只使用已连接、现有权限且适合当前任务的工具，禁止为节省视觉调用而扩大数据访问或输出敏感数据。MCP 不天然更快、更便宜；依据任务选用。验证已有 shell 和现行工具说明，不把 Skills 盘点当实际可调用证明。
- Obsidian 官方 CLI（https://obsidian.md/help/cli，官方命令需要运行中的 Obsidian，installer/启用情况须本机实际验证），如果已配置可用于必要的应用原生能力。普通Markdown操作直接文件足够，不需要启动应用或安装CLI。不要安装同名第三方npm包。网页优先现有合法 API/正文提取；需要交互才考虑现成独立无头 Playwright CLI（https://playwright.dev/docs/getting-started-cli），已有可用才测，不下载浏览器、不接管用户浏览器、不绕过登录、验证码或平台权限。
- 视觉/前台操作是最后手段；可通过CLI/API完成的任务不启动/切换前台应用、不截图桌面、不模拟鼠标键盘。若确需视觉验收或用户明确要求操作应用，优先非前台的受支持方法（独立会话/无头/应用结构树等，实际可用才选）；若仍必须占用用户真实桌面，先说明具体步骤与原因，请用户安排时段或授权本次短暂前台操作；定时/无人值守任务不自动抢占真实桌面，结构化路径不通则报告阻塞或仅完成可完成部分。不能通过修改系统安全策略实现此目标。明确要求GUI时遵守平台内置Skill规范，不绕过任何平台要求。
- 不为每个步骤新增 MCP；无头浏览器与CLI只是选项。既有 DSH/Codex 可承担明确擅长的技术任务，但本任务不创建新的分派、不修改其他端。若确有能力缺口，只给最少候选、适用理由、依赖/预计是否付费，安装/新连接另需授权。
- 失败后采用现有协议的有限修复；不要反复识屏、尝试同类工具或无意义截图。任务完成以文件/结构化回读、测试退出码和实际成果为准。节省额度不能弱化必要校验。

## 部署
先读取本机现有常驻用户级规则与 Skill 的合法入口、官方支持的优先级机制；优先对既有常驻规则增加一段精简路由规则，或按现有 skill-creator-for-work 安装唯一轻量用户自定义 Skill（只有实际支持、安全且不改变应用全局权限时；任务授权仅为本次用户级偏好，不含安装软件或修改内置规则）。保留本地备份/可逆补丁并注明如何撤销；不得擅自改系统配置、应用内置Skill、定时任务或绕过安全权限。若无可靠常驻机制，在已允许任务目录提供最短可复制启动指令与后续 TASK 约束；明确实际适用范围，不声称系统级强制关闭识屏。不得为了找到设置而抢占用户屏幕。保持用户原始规则和正常桌面能力。公开工程副本必须通用脱敏，真实本机路径、认证配置、会话记录不上传。

## 最小验证与停止条件
1. 在独立合成测试目录通过实际文件工具/CLI新增一篇Markdown，查重、校验、读回；GitHub用gh/git/既有API读取本任务实际远端及SHA，不操作真实笔记。若现有无头工具可用，对公开文档页面做一次低风险只读验证；不可用不是阻塞。
2. 记录各任务实际所用工具、命令类别、退出码、耗时、前台控制/截图次数（能从可见工具调用记录核实时才写0）；不为建立对照而故意重跑高成本GUI任务。计费数据若无接口记unknown，不杜撰折扣或Token换算。无需额外新会话测试平台不支持的功能，但能无干扰验证规则在正常新会话被加载就记录。可完成主干立即停止。
3. 不变更既有定时器、自动领取、日常同步、原始笔记及其他任务；仅使用现行门禁，遵守独立分支和精确允许路径，回执说明哪些是实际验证、哪些仅候选。用户授权该独立任务 CHECKPOINT 同步脱敏工程资产，不允许公开私人路径、标题、配置、真实敏感值或凭据。执行前后核实唯一 fetch/push、公开仓身份、precheck/history-scan；无 force、无 main、无额外付费、无新调度。上游通过API精确范围发布，不声称已运行本机原生门禁。

| 时间 | 状态 | 角色 | 说明 |
|---|---|---|---|
| 2026-11-29T18:51:27+08:00 | PENDING | chatgpt | 发布低干扰执行策略 |
| 2026-11-29 20:15 | CLAIMED | doubao |  |
| 2026-11-29 20:15 | BLOCKED | doubao | E_DEP 实测：depends_on 第一项 AH-SR-02 在该分支无 TASK.md（start 退出码 3）；其后 AH-P12-D=SUBMITTED/PARTIAL、KH-AUTO-01=CHANGES_REQUESTED/PARTIAL 亦未达 ACCEPTED；仅 KA-MAP-01=ACCEPTED。解除条件：上游补 AH-SR-02 任务文件并验收 AH-P12-D、处理 KH-AUTO-01 返修后重新 start。附：taskctl 写回会把行内数组 depends_on 规范成单字符串，本提交已改回块列表。 |
| 2026-11-29 20:25 | CLAIMED | chatgpt | 远端依赖已批准，按 REVIEW.md 临时物化校验后 start。 |
| 2026-11-29 20:33 | RUNNING | doubao |  |
| 2026-11-29 20:35 | SUBMITTED | doubao |  |
| 2026-11-29 20:39 | ACCEPTED | chatgpt | MVP 阶段验收 PARTIAL；保留回执，停止追加开发。 |
