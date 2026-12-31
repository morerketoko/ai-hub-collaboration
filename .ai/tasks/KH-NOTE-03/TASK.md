---
task_id: KH-NOTE-03
issuer: chatgpt
executor: codex
objective: "按同号私有绑定只读领取，复用既有本地普通笔记流程，查重后新增并逐项读回。"
base_commit: b5955a667e9cfb5ea382cdab959a8cf5e11389d8
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/44b1db4daafdfd828faf3e084f6daec3cb34e9a1/.ai/tasks/KH-READY-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/14fb004eb517faeba88843afd4a5562e72fff905/.ai/tasks/KH-LIVE-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b5955a667e9cfb5ea382cdab959a8cf5e11389d8/.ai/tasks/KH-NOTE-02/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/commit/875026a7c442b6510d45b3c9332d821d0437d9f3"
allowed_scope:
  - .ai/tasks/KH-NOTE-03/
  - .ai/tasks/index.json
  - .ai/reports/KH-NOTE-03.md
forbidden_scope:
  - "其他任务、主分支、强推、权限或配置调整、公开私有标识或数据、改写私有仓、镜像回灌、覆盖删除移动旧笔记、修改插件状态"
depends_on:
  - KH-READY-01
  - KH-LIVE-01
deliverables:
  - "在用户指定的本机现有 Obsidian 库内新增一篇普通 Markdown 或核验相同来源的既有成品"
  - .ai/reports/KH-NOTE-03.md
  - .ai/tasks/KH-NOTE-03/RECEIPT.md
acceptance:
  - "AC-1 私有授权范围、提交链、原始字节、有效期、动作与领取前后分支一致性通过"
  - "AC-2 真实库内按任务号和标题查重，新增一篇或核实已有内容一致，未改动旧资料"
  - "AC-3 从本机最终文件读回，核对正文完整、属性、来源、标题和内部锚点，未将手动操作误报成定时任务"
  - "AC-4 本地结果和公开回执分开，按既有协议提交脱敏证据，远端读回"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PASS
branch: task/KH-NOTE-03
issue: none
claimed_by: codex
claimed_at: "2026-12-31T08:16:54+08:00"
artifact_sha: d7dfccec0a91bf84063b742660891da28e288083
receipt_sha: 95232677547b8b3ccfc146948efc6de05a38062b
remote_head_sha: 95232677547b8b3ccfc146948efc6de05a38062b
head_sha: d7dfccec0a91bf84063b742660891da28e288083
updated_at: "2026-12-31T08:26:57+08:00"
---


# KH-NOTE-03 · 指定执行端领取

本次用户明确授权指定桌面 Codex 在原有项目会话完成单次普通笔记新增。由用户的协调端按 ID 传达，手动领取，不加入自动队列，不并发执行，不改调度。先按 ID 从远端定位任务，确认当前状态和依赖，按协议 claim 后回读再 start。重复调用复用已有结果，不重复入库。

## 只读取得

沿用 KH-READY-01 正式批准的私有基线和 KH-LIVE-01 的真实包流程。在私有 morerketoko/knowledge-handoff 中固定同名分支当前头，读取 packages/kh-note-03/PUBLISH-RECORD.json。确认记录提交的唯一父为记录指定的包提交，包提交唯一父为批准基线。核对两次变更仅涉及本任务授权目录，执行端、分类、幂等键、有效期和路径有效，记录与信封一致，逐件复核原始长度与 SHA256，复查分支未漂移。缺失或不符时停止，不用旧缓存。只读处理，不执行包内代码或打开链接。私有仓内无写入授权。

## 本地新增与验收

上一步与本地新增分别授权。确认本机真实 Vault 后，复用现有 obsidian-markdown 及库内模板与目录规范。新建一篇普通笔记，采用正文标题，保留来源任务、原文、分节、表格、引用、链接及内容边界。无需二次总结。仅在必要时适配本地元数据，内容不发送给外部服务。针对本次来源及标题查重，同源同文只读核实后跳过，同名异文或同源已编辑版本保留并报告冲突。只在确定新文件时新增，禁止覆盖、删除、迁移、镜像回灌、调整知识插件及其数据。

读回本地成品，核对正文与原件、属性及全部内部标题链接。只在私人回复中告知实际落点和读回结果。无法访问真实入口时报告最后成功步骤，不以领取代替完成。

## 同步范围

本任务的 CHECKPOINT 同步仅限上述公开白名单的脱敏报告、状态和回执。只写通用计数、核验结果、必要限制及本任务公开提交引用。禁止泄露真实正文、主题、标题、私有文件名、私有提交号、内容摘要值、路径、原始日志或图片。按现有协议运行本机检查、记录成果与回执的独立提交、置 SUBMITTED 并读回，交上游复核。上游通过连接器核对私有发布的范围、提交差异和固定字节，未运行 Windows 原生检查。
| 2026-12-31 08:16 | CLAIMED | codex |  |
| 2026-12-31 08:18 | RUNNING | codex |  |
| 2026-12-31 08:22 | SUBMITTED | codex |  |
| 2026-12-31 08:26 | ACCEPTED | chatgpt | 固定远端提交头 a4cbdd88770f982520ed36f25c1ce22f5687edcf。独立核验领取、启动、成果、回执、提交状态五级提交链及四条变更路径均在白名单，主分支未变。重新从私有远端只读取固定记录及两件原始字节，确认私有可见性、批准基线和唯一父链、仅授权目录两次变更、执行端与动作、幂等键、有效期、原始字节与摘要、分支前后引用均一致。独立读取真实本机成品，确认正文逐字节一致；原有属性保留，原有标签全保留且仅为模板增加标签和两项属性，标题、来源标记、14 个标题及 5/5 内部链接通过。当前普通 Markdown 查重三个维度均唯一，新增证据与执行端报告一致；历史旧笔记的路径、大小和修改时间未变化为执行端快照证据，未逐篇比对历史正文，未重跑生产写入。仅单次手动领取，不算自动任务。公开成果及回执独立读回，无私有内容、文件名、真实摘要、私有提交号或落点；AC-1 至 AC-4 PASS。保留既有产物与原始提交，不改 main 或私有仓。 |
