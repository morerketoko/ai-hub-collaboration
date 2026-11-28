---
task_id: KA-MAP-01
issuer: chatgpt
executor: doubao
objective: "扩展 Knowledge Atlas 的只读知识库结构视图与 Obsidian 插件环境清单，支持长期维护和技术诊断"
base_commit: 475e1e2bc9820badfe3d9c8d314386699d3389cd
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5fccfba00d679ec0d019131f2718e710b3645c58/.ai/tasks/AH-SR-02/skills-inventory.json"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/475e1e2bc9820badfe3d9c8d314386699d3389cd/.ai/tasks/KH-AUTO-01/REVIEW.md"
allowed_scope:
  - .ai/tasks/KA-MAP-01/
  - .ai/tasks/index.json
  - .ai/reports/KA-MAP-01.md
  - .ai/evidence/ka-map-01-validation.log
forbidden_scope:
  - "原始 Obsidian 文件及插件配置写入、插件安装升级、全库正文上传、未经批准扩大正文白名单、日记/书库/附件正文、密钥/账户/会话/真实本地路径、任意外部服务、覆盖或合并已有分支、main、强推、KG 状态修改、反向导入、新定时器或新平台"
depends_on: []
deliverables:
  - .ai/tasks/KA-MAP-01/RECEIPT.md
  - .ai/reports/KA-MAP-01.md
  - .ai/evidence/ka-map-01-validation.log
  - "私有 Knowledge Atlas 独立 task/KA-MAP-01 分支：可审查的最小导出候选、脱敏合成样例及适用范围说明；实际个人元数据按专项审查后同步"
acceptance:
  - "AC-1 实际只读盘点全库类别和数量、现有索引覆盖与缺口，已有笔记正文范围保持不变；未授权类别仅安全聚合统计"
  - "AC-2 插件/宿主清单可诊断：实读当前安装与启用状态、版本、manifest 元数据、兼容性所需环境信息；不复制插件配置/代码/凭据"
  - "AC-3 复用现有 Atlas 索引与增量导出，形成最小独立候选；默认不启用新范围，仅合成样例验证、真实元数据本地留存待专项评审"
  - "AC-4 公开回执仅脱敏工程结论；私有候选通过既有 precheck/history-scan/唯一远端/private/分支门禁，固定 SHA 与实际回读；不改运行快照或 main"
  - "AC-5 提供评审后接入原每日导出流程的方法，不新建第二套系统、无需额外定时器；技术支持可按需读取精简索引"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PASS
branch: task/KA-MAP-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-29T03:14:41+08:00"
artifact_sha: 94ee904db866743f33314942423dadda1bccbbf8
receipt_sha: 7500474fd2d5844975919519f89b6d48eb6dfd64
remote_head_sha: 4b33e97423bd9b03af349cce22a2e3af1768846f
head_sha: 94ee904db866743f33314942423dadda1bccbbf8
updated_at: "2026-11-29T03:25:46+08:00"
---







# KA-MAP-01 · 知识库维护视图与插件资产盘点

用户明确授权：为 ChatGPT 长期维护 Obsidian 提供必要的知识结构、知识资产盘点和插件清单，并推送经过专项评审的安全内容至既有私有 Knowledge Atlas。不是全库迁移授权，不授权修改源库、外部发布私人资料或自动修复插件。本任务以轻量 MVP 为主。先读取真实 Atlas AGENTS.md、当前索引、已批准导出范围、现有实际 Skills（obsidian-markdown、github-checkpoint-sync、必要时 obsidian-bases）；不要重复建设。当前独立私有基线 b005f0fd3b3ea6deebb3db0ee0e94ad0647b6121 是已回读的 KH-AUTO-01 快照（89视频、29考试、311卡、28复盘、2永久笔记；数量不对公网回执展开）。固定私有基线的内容仅用于复用和差异核对，**不表示当前每日自动推送修订已验收**。

并发：本任务为独立只读候选，不修改 KH-AUTO-01 或 KH-NOTE-02，不依赖其最终状态才能盘点；同一个执行工作区须先收尾/提交/阻塞原 active task，再领取本任务。用独立 worktree 或 clone，不共享索引。后续正式接入每日同步必须在 KH-AUTO-01 最终验收后，以届时实际批准的快照版本为准，候选不覆盖运行脚本、不合并 main。

## A. 资产结构、关系与维护规则
- 本地只读扫描必要文件元信息。先识别实际目录及已有索引，按类别聚合 Markdown 数量、资源类型数量、现有覆盖范围、增量时间、链接质量等；全库盘点不等于全库上传。不进入明确排除的日记/书库正文、插件状态、缓存、附件正文。敏感、未分类、未批准目录仅抽象类别/聚合数量（不列真实目录名、文件名、标题、标签、链接、个人信息；不必递归读取私密内容）。真实源路径留本机。
- 对已有批准正文范围构建或复用轻量关联索引：稳定 ID、标题、相对导出路径、标签、必要时间、双链/解析到已批准对象的链接、孤立或未解析关系数量。未批准对象仅记未解析计数，不泄露目标名。按当前实际规则标注来源/用户原创或AI派生（可证才填，不能猜），不重算KG调度，不把孤立笔记当错误。普通学习笔记之外的正文范围不扩大；如有需要列最小候选类别和建议、待另行审查。
- 提取实际使用的命名、模板、properties、标签及知识组织规范；只输出必要的结构摘要/字段说明、脱敏示例，不上传模板中的私人正文、任意嵌入脚本、私密路径或整份设置。不存在规范时如实标未知。附件/书籍/论文等未批准资料只计类型/数量，后续按具体问题另行授权，不自动复制。
- 让 ChatGPT 能快速从一个轻量入口定位相关索引，不要求每次全量阅读。优先使用已有 indexes/index.json 与既有 JSONL、索引结构，候选入口建议 indexes/vault-overview.json、indexes/knowledge-links.json（仅批准对象）、indexes/obsidian-environment.json，实际命名由执行端按已有结构决定。字段应易读、版本清晰、记录采集时间和覆盖范围。

## B. Obsidian 技术环境清单（用户明确希望包含）
- 实际检查宿主版本、installer/runtime Electron/Chromium/Node 版本（可获取才填）、OS/架构、库插件启用机制及核心插件启用清单。不得从记忆推断版本。只读已安装插件的 manifest（或实际等效入口）与 community-plugins 启用列表；不上传这些源文件原件。
- 每个社区插件提取白名单字段：id、name、version、minAppVersion、isDesktopOnly、enabled（installed/disabled/unknown 状态区分）、必要时作者/官方项目地址（仅已验证的公开链接，不从任意配置抓 URL，不保留查询参数/私有链接）、简短通用用途（manifest 已有说明脱敏且必要才用，来源标明）。标出缺 manifest、启用但未找到、版本未知等实际异常。不推测插件兼容故障，不自动更新插件。
- 可提取主题名称/版本、关键可复现的非敏感环境事实；对 Knowledge Garden、Media Extended、浏览器扩展等自定义插件可记录版本与公开能力/必要依赖，不读取或复制 data.json、API key、Cookie、会话、认证信息、个人路径、工作区状态、浏览记录、账号或插件代码。若未来诊断需某个配置字段，按单个问题本地脱敏提取，不做全配置上传。以字段白名单生成新 JSON，而不是复制 .obsidian 目录。必要时指出哪种本地诊断材料可在发生故障时按需提交。
- 仅在本机输出真实清单并核对数量/版本/启用状态；供上游评审的远端代码/样例只含合成记录与工程字段，不放真实用户插件清单到公开仓。

## C. 交付与长期同步
- 遵守当前 Atlas AGENTS.md 的新增导出范围单独评审规则。先在私有仓从固定快照 b005f0fd3b3ea6deebb3db0ee0e94ad0647b6121 派生独立 task/KA-MAP-01；提交实际最小候选代码、schema 或说明、合成样例与脱敏测试证据（不提交实际新增私人数据、全库目录名清单或本地诊断原件）；真实盘点结果先留本地，报告仅工程摘要。不得直接启用未评审范围。现有 snapshot/main 不动。
- 候选接入既有 atlas_sync.py/verify_export.py 或其最轻量可复用包装；实际采用已有导出机制，不新造通用平台。确保默认旧范围一致、新增索引支持稳定内容检测（无变化不因采集时间制造提交）、新插件或版本变化时更新；验证合成环境中已启用/禁用/缺失清单、私密配置不进入产物、未授权链接不泄露。只做一次最小验证，避免大量重复测试。
- 通过独立审查后，以批准的字段和范围发布真实元数据至 private，回读真实索引，并接入现有每日导出任务（需 KH-AUTO-01 已验收）；届时通过专项批准修订明确授权，避免用户反复审批。不得将未审候选当作已部署。
- 用户授权本任务独立分支的 CHECKPOINT 同步，仅实际批准的路径与候选内容；复用既有 precheck/history-scan，核对唯一 fetch/push URL 与批准仓、private/public、真实分支、固定基线和差异；任何凭据、未授权正文或路径不得推，禁止 force、main、扩权、改可见性。公开协作仓仅任务、脱敏脚本/工程状态、数量和回执，不含私人索引、真实插件列表、实际本机路径或私密内容。
- 最终回执：实际复用能力、候选固定 SHA、公开回执路径、字段白名单、覆盖与缺失项、测试与回读、接入步骤。未知如实标明。不需要重新设计学习流程或自动入库。完成即可停止。
| 2026-11-29 00:47 | CLAIMED | doubao |  |
| 2026-11-29 00:47 | RUNNING | doubao |  |
| 2026-11-29 00:48 | SUBMITTED | doubao |  |

## R1 真实视图专项批准
候选主干通过。按最新 REVIEW 的限定字段发布真实私有索引并接入已验收的每日任务，解决插件独立变化触发，完成即可停。不得扩正文范围。
| 2026-11-29T00:57:19+08:00 | CHANGES_REQUESTED | chatgpt | 批准真实索引接入 |
| 2026-11-29 03:14 | RUNNING | doubao |  |
| 2026-11-29 03:19 | SUBMITTED | doubao |  |

| 2026-11-29T03:25:46+08:00 | ACCEPTED | chatgpt | PASS / 正常使用 |
