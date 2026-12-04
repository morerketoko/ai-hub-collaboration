# PROJECT — AI-Hub 共同规划与协作仓库

## 这是什么

本仓库是 ChatGPT、Codex、豆包与 DSH 之间的版本化协作与检查点通道。它记录任务授权、动态计划、执行证据、独立审查和待决策事项；不承载私人知识库正文。

- 项目 ID：`AI-HUB-COLLAB`
- 本地工作目录：`F:\AI-Hub\collab\ai-hub-collaboration`
- 资产中心（只读来源）：`F:\AI-Hub`
- 当前协作协议：[`docs/collab/COLLAB_PROTOCOL_v1.3.md`](../docs/collab/COLLAB_PROTOCOL_v1.3.md)
- 检查点工具继续复用 DSH `github-checkpoint-sync` 与现有适配层；不重复建设第二套同步系统。

## 角色与决策权

| 角色 | 谁 | 职责 |
|---|---|---|
| 最终决策者 | 用户 | 确定目标、价值取向、重大风险、权限与数据边界；保留最终决定权 |
| 共同规划端 | ChatGPT | 跨对话目标与背景、跨领域研究、问题框定、外部证据、方案比较、学习引导、独立验收 |
| 工程共同规划端 / 主执行端 | Codex | 工程研究、本机环境侦察、架构与技术路线、任务拆分、动态修订计划、实现与测试；可在明确授权内分派豆包 / DSH 子任务 |
| 第二执行端 | 豆包 | 接受明确任务，执行、留证、回执；不覆盖其他端成果 |
| 最后备用 | DSH | 在能力缺口或明确移交时接手，不默认并行执行 |

ChatGPT 与 Codex 是平等的共同规划端，可以独立研究、相互质疑、讨论并优化方法，不要求意见机械一致。Codex 不再仅是下游执行端：它可以担任 issuer、planner、executor；ChatGPT 可以担任 issuer、planner、reviewer。具体任务权限以该任务的 TASK.md 字段为准。

共同规划权不等于仓库管理员、本机系统管理员、凭据管理权限，也不取代用户最终决策权。

## 动态规划与协商

- 新建 Codex 工程任务，默认建议显式使用 `planning_mode: COLLABORATIVE`，并指定 `planner: codex`、`reviewer: chatgpt`（如需独立复核）。
- Codex 可根据现场证据调整任务顺序、子任务拆分、工具、实验、实现路线和低风险可逆步骤；无需为每个实现细节等待用户批准。
- 实质计划变化必须更新任务分支中的 `PLAN.md`，记录触发证据、原计划、新计划、范围/验收影响与风险，并向 ChatGPT 提交固定链接。
- ChatGPT 可以接受计划、提出反例或替代方案、要求补证据，并与 Codex 保持讨论；不同意见可以并列保留。
- 不得单方面改变目标、allowed_scope、forbidden_scope、验收标准、预算、隐私/数据流向、权限或重大风险。此类变化必须形成 CHANGE_REQUEST，等待 issuer / user 正式批准。
- 计划获接受不等于执行成果已验收；执行端仍须提供实际证据，reviewer 独立验收。

## 协议来源（唯一权威）

- 当前协议：`docs/collab/COLLAB_PROTOCOL_v1.3.md`
- 计划模板：`docs/collab/templates/PLAN.md`
- 变更记录：`docs/collab/CHANGELOG.md`
- 检查点基础能力：`github-checkpoint-sync`；现有 precheck / history-scan / 适配层按任务复用。
- 不因角色升级而复制或重建 taskctl、Skills Registry、检查点工具或调度系统。

## 目录契约

```
.ai/
  PROJECT.md         # 项目角色、目标与边界
  STATE.md           # 覆盖式当前状态
  REPORT.md          # 最近一次任务报告
  DECISIONS.md       # 已定 / 待决事项
  upload-scope.txt   # 全局上传白名单
  tasks/<task-id>/   # TASK / PLAN / RECEIPT / REVIEW / 证据索引
  reports/           # 历史任务报告
  evidence/          # 脱敏工程证据
docs/collab/         # 协作协议、计划模板与变更记录
HANDOFF.md           # 当前交接
README.md            # 仓库入口
```

## 数据边界

允许（需任务级授权）：通用项目架构、脱敏执行报告、脱敏验收证据、协作协议、通用 Skills / 脚本、经授权的配置模板。

禁止：AI-Hub 整个 `memory\\` 目录、真实 Obsidian 原始库正文、私人笔记正文、完整历史对话、会话数据库、API Key / Token / Cookie / 密码、MCP 真实凭据、无关本地文件、第三方受限内容、含敏感信息的原始日志。

私有仓库不等于数据安全带；公开协作仓只允许脱敏工程资产。私人知识应通过已经建立并验收的私有交付通道读取，不得复制到公开任务书、报告或日志。

## 同步与权限规则

默认 `SYNC = NONE`。本地修改、Git 提交、远端 push 三态分离；远端 push 必须有任务级明确授权和 `sync_mode: CHECKPOINT`，并通过 precheck、history-scan、唯一且一致的 fetch/push URL、仓库可见性与分支检查。

禁止 `git add -A/-u`、`commit -a`、`push --force`、自动合并 main、清除他端未提交修改、改仓库可见性、发布 release、创建未授权定时任务。任何角色都不得越过任务 allowed_scope。

## 非目标

- 不做 AI-Hub 整库镜像。
- 不混入 Knowledge Garden 等产品代码仓库。
- 不承担私人知识库写入；知识成果仍以用户原库为源。
- 不以模型身份替代证据、用户决策或独立验收。
