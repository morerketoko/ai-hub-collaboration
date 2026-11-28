---
task_id: KH-KG-01
issuer: chatgpt
executor: doubao
objective: "在现有 Knowledge Garden 体系内制定错题来源复用为考试与复习卡片的最小规则，核验实际原生入口"
base_commit: 14fb004eb517faeba88843afd4a5562e72fff905
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/14fb004eb517faeba88843afd4a5562e72fff905/.ai/tasks/KH-LIVE-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/44b1db4daafdfd828faf3e084f6daec3cb34e9a1/.ai/tasks/KH-READY-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5fccfba00d679ec0d019131f2718e710b3645c58/.ai/tasks/AH-SR-02/skills-inventory.json"
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
allowed_scope:
  - .ai/tasks/KH-KG-01/
  - .ai/tasks/index.json
  - .ai/reports/KH-KG-01.md
forbidden_scope:
  - "main、他端任务、真实私人正文/标题/路径/哈希、真实 KG 成绩/历史/调度/插件配置写入、Atlas 反向导入、原笔记覆盖删除迁移、权限扩张、新定时器、付费调用、强推"
depends_on:
  - KH-LIVE-01
  - KH-READY-01
deliverables:
  - .ai/tasks/KH-KG-01/KG-WRONG-ANSWER-REUSE-RULE.md
  - .ai/tasks/KH-KG-01/RECEIPT.md
acceptance:
  - "检查实际现行 KG 规范、版本、已有 Skill/原生题卡创建或导入入口；说明真实支持范围，不编造字段或路径"
  - "产出可复用最小规则：原始错题和真实作答保持来源；原题/变式/复习卡片共享稳定来源关联，去重，区分候选与实际作答"
  - "若现有原生接口支持且有现成隔离环境，以合成例做一次最小验证；如无安全入口则保留普通 Markdown 候选，不开发新导入器"
  - "脱敏回执说明可用方式、真实限制、所需后续授权；不写真实 KG 或私人内容，不改变正常笔记交付与自动模式"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KH-KG-01
issue: none
claimed_by: doubao
claimed_at: "2026-11-29T00:38:32+08:00"
artifact_sha: 568c49dc2a37a53f7d7439604f20a4f8414f3d1e
receipt_sha: baa33f6bba92afa779514450f9de830a18175898
remote_head_sha: 7a5fe599175397d487193a0a38d41692775de9e2
head_sha: 568c49dc2a37a53f7d7439604f20a4f8414f3d1e
updated_at: "2026-11-29T00:58:02+08:00"
---



# 错题来源复用规则候选

本任务是用户提出的长期复用规则的独立候选与原生能力核验，不是已生效的全局配置，也不是一次真实知识包交付。用户允许在远端登记此脱敏规则提案。按现有 v1.2 协议领取、验证依赖与同步门禁。上游 GitHub API 发布核对仓库身份、公开可见性、写权限、固定基线、精确范围、正文与远端回读；不声称运行本机 PowerShell 原生门禁。

## 上游已确定的规则内容
1. 每次知识沉淀保留真实错题的原题、实际答案、作答过程（如有）、信心/用时（如有）、实际错误与待验证错因、正确解析、关联知识点、后续复测证据。不得将猜测写成实际错因，正确但低信心或低效的题另标，不冒充错题。
2. 同一错题拥有稳定来源标识，优先复用 KG 现有标识与关联字段，不强制新增 schema。由原题复测、陌生变式、最小必要知识/边界卡片复用；题面可独立作答，解析与笔记链接共享来源，不在每份题卡复制完整笔记；同源同类型/同变式重复交付应跳过或关联，不覆盖历史。
3. 真实用户作答、上游生成题目、参考答案、AI 评估和复习候选严格区分。只有实际作答才形成成绩与复测证据；不能把 AI 正解、候选或笔记入库自动计为掌握/完成复习。源错题保留，后续正确作答追加证据。
4. 优先使用现有 obsidian-markdown Skill、KG 原生规范与既有执行能力；先按实际规范找到可读的题目、考试和卡片入口，再决定映射方式。若只能生成普通 Markdown 或需用户手动选择原生导入，明确记录，避免新框架与重复建设。
5. 已批准 KH_NOTE_ADD_ONLY 仍仅普通笔记新增；此候选不得视为扩大该自动模式或授权真实 KG 数据写入。只有后续独立确认原生入口、数据契约及相应写入授权，才可在实际任务中执行题卡新增，不改成绩、历史、调度。任何合成验证必须隔离，不触真实 Vault。

## 执行与回执
只读查看已存在的本地 Skill、KG 版本、插件说明、模板及必要配置结构；不上传真实配置、样例、私人文件名、真实路径、原文、哈希。交付一份脱敏规则文档，列出经验证的接口与字段语义、重复处理、回读方式及未验证边界；现成隔离环境存在且确有必要时仅做一次合成验证，不安装依赖、不新造导入器。无原生支持则提供最小 Markdown 候选规范与限制，完成即停止。不得改变 KH-AUTO-01 或既有已验收规则。公开同步仅本任务脱敏工程产物与索引，按协议 CHECKPOINT 与本地实际门禁执行，固定成果及回执 SHA。
| 2026-11-29 00:38 | CLAIMED | doubao |  |
| 2026-11-29 00:39 | RUNNING | doubao |  |
| 2026-11-29 00:39 | SUBMITTED | doubao |  |

## R1 上游独立审查
ACCEPTED / PARTIAL，详见 REVIEW.md。保留原回执。
