# PROJECT — AI-Hub 上游协作仓库

## 这是什么

`F:\AI-Hub`（个人多 AI 共享资产中心）与外部上游（ChatGPT）之间的**唯一检查点通道**。
本地执行端把"做了什么、证据、待决策"写成固定结构，按授权推送到这里，上游只读即可验收。

- 项目 ID：`AI-HUB-COLLAB`
- 本地工作目录：`F:\AI-Hub\collab\ai-hub-collaboration`
- 资产中心（只读来源）：`F:\AI-Hub`
- 协议继承：DSH `github-checkpoint-sync`（AI Workflow v1.1），见"协议来源"
- 当前协议版本：v1.1（继承，不新增冲突协议）

## 角色

| 角色 | 谁 | 职责 |
|---|---|---|
| 上游 | ChatGPT | 分流、定验收标准、验收检查点、决定下一轮 |
| 下游执行端 | 豆包工作（本机 Windows） | 执行、留证、写报告、按授权提交检查点 |
| 并行执行端 | DSH / Codex | 各有原生目录，产物经 AI-Hub 汇入，不直接写本仓库 |

## 协议来源（唯一权威）

- Skill：`F:\DSH\home\skills\github-checkpoint-sync\SKILL.md`
  （SHA256 `9592CF683EBEC24E0C33FCA39A5ECFA361D97A1814FBD5C9AA7EA645C68F7EFF`）
- 模板：`references\state-template.md`、`references\report-template.md`
- 门禁：`scripts\precheck.ps1`（fail-closed，退出码 0/2/3）
- 豆包侧适配：`F:\AI-Hub\adapters\doubao\`（precheck fork 仅新增文件级白名单；编排脚本不外扩权限）
- AI-Hub 副本：`F:\AI-Hub\skills\shared\github-checkpoint-sync\`（与源逐字一致）

## 目录契约

```
.ai/                 # 机器可读状态与报告（唯一允许的同步面）
  PROJECT.md         # 本文件：项目是什么、谁负责、边界
  STATE.md           # 覆盖式当前状态
  REPORT.md          # 最近一次任务报告（七节）
  DECISIONS.md       # 已决策事项与待决事项
  upload-scope.txt   # 上传白名单（脚本据此暂存）
  reports/           # 历史任务报告，按任务 ID 归档
  evidence/          # 脱敏证据：命令输出、检查日志
docs/phase1/         # Phase 1 交付材料脱敏副本（9 份）
HANDOFF.md           # 给上游的交接单：状态 + 待决策 + 固定链接
README.md            # 仓库入口
.gitignore
```

## 数据边界

允许（需授权后）：项目架构说明、脱敏执行报告、脱敏验收证据、通用协议、通用 Skills/脚本、经授权的配置模板。

禁止：AI-Hub 整个 `memory\` 目录、真实 Obsidian 库、私人笔记正文、完整历史对话、会话数据库、API Key/Token/Cookie/密码、MCP 真实凭据、无关本地文件、第三方受限内容、含敏感信息的原始日志。

**私有仓库 ≠ 数据安全带**：可见性只降低曝光面，不改变上面的清单；`precheck` 与人工复核都不可跳过。

## 同步规则

默认 `SYNC = NONE`。不监听文件变化、不定时推送。一次推送 = 一个任务 + 一次明确授权 + 一份白名单。
禁止 `git add -A/-u`、`commit -a`、`push --force`、自动合并、改仓库可见性、发布 release、建定时任务。

## 非目标

- 不做 AI-Hub 整库镜像（只挑白名单文件）
- 不混入 Knowledge Garden 等产品代码仓库
- 不承担知识库写入（知识成果仍走 `E:\ob`）
- 不替代上游判断：本仓库只提供事实与证据
