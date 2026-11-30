---
task_id: PIC-20261130-01
issuer: chatgpt
executor: doubao
objective: "优先优化 podcast-ielts-critique，使英文播客分析成为可靠、双语、可迁移、可选可视化的学习材料，并复用现有 Obsidian 插件及视频导出规范"
base_commit: 9297ab08051889b9e43ef91f6b573d8e1bcce817
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/9297ab08051889b9e43ef91f6b573d8e1bcce817/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/skills-inventory.json"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/40f1408ff3d703c0985ab2317d9e9cb39d5d64a0/.ai/tasks/VNE-20261130-01/TASK.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/a9e2a06200035722550f4d6284bd7cdb6102667e/.ai/tasks/YTSUB-20261130-01/TASK.md"
allowed_scope:
  - .ai/tasks/PIC-20261130-01/
  - .ai/reports/PIC-20261130-01.md
  - .ai/evidence/pic-20261130-01-validation.log
  - .ai/evidence/samples-r2/
  - .ai/tasks/index.json
  - "本机 podcast-ielts-critique 用户级 Skill 的权威文件与两个参考库、该技能的备份及隔离测试目录；只读核对已安装启用的 Obsidian 插件与现有格式规范"
forbidden_scope:
  - "公开仓中私人 Skill 全文、私人知识与原始素材、私有提案正文、个人路径、凭据、插件私人配置和真实学习记录"
  - "其他 Skill 的生产文件、真实 Obsidian 库写入、插件安装/修改配置、真实 KG 题卡/成绩/复习状态写入、全量同步、未经批准的外部传输、新付费 API"
  - "main、强推、自动合并、覆盖他端成果"
depends_on: []
deliverables:
  - "本机可回滚的 podcast-ielts-critique 改进版及更新后的参考库"
  - "脱敏输出契约、合成示例、可选 Excalidraw 可编辑论证图的隔离试验、测试矩阵、报告与回执"
acceptance:
  - "AC-1 核对三个现有文件、实际生效副本、版本及备份；不公开私人源码，不重复建设获取/导出工具"
  - "AC-2 支持带时间逐字稿、SRT/ASS、已有字幕 JSON、无时间文本、摘要及缺源状态；准确归一化时间锚点/语言/覆盖/来源，不虚构发言者、引文与时间戳；与 VNE 素材契约兼容"
  - "AC-3 关键论点英中逐项对应，区分事实主张/观点/预测/混合、说话者与分析者、事实主张与独立核验；保留四层思辨原框架，局限或反例问题必须锚定具体论断；ASR 专名校正保留不确定性"
  - "AC-4 分开 Task 2 学术表达与 Part 3 自然口语、提供跨话题迁移与可选主动提取练习；新增表达标为生成示例而非原话，不把 AI 生成材料视为用户掌握；参考库无匹配时允许从当前主题生成并标注，不强行套金句"
  - "AC-5 长素材按语义段/章节处理，兼顾覆盖与密度、合并去重、保留不同观点；检索给出可信来源等级和真实可访问链接/待查关键词区别，未实际检索不得声称已查证"
  - "AC-6 复用 VNE 输出规则、参数化路径，SYNC 默认 NONE 且按实际批准的私有交付规则判断；普通 Markdown 必须可独立阅读，落盘前自检计数/配对/四层覆盖/锚点/链接/隐私，不写真实知识库"
  - "AC-7 只读核对实际启用的 Obsidian 插件及版本，优先使用 Excalidraw 作为可选可编辑论证/概念图；用合成素材在隔离目录或合成 Vault 验证可打开与编辑；其他插件只在已具备且适合时复用，插件不可用则 Markdown/Mermaid 退化不阻塞核心功能"
  - "AC-8 合成与已授权现有材料回归：正常、多形态输入、缺源、部分源、观点分类、英中配对、Task 2/Part 3 差异、图文一致性、无插件回退及旧格式兼容；核心通过才激活本机 Skill；给出未验证项、回滚点、脱敏 diff 与固定 SHA 回读"
sync_mode: CHECKPOINT
status: CHANGES_REQUESTED
result: PARTIAL
branch: task/PIC-20261130-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-30T23:35:57+08:00"
artifact_sha: 898ec88dc0667a2e4b3bed4c2bdaa489854ed42c
receipt_sha: cbd98dc3f755a6a4564bc3ffde264d8f0f58ef82
remote_head_sha: cbd98dc3f755a6a4564bc3ffde264d8f0f58ef82
head_sha: 898ec88dc0667a2e4b3bed4c2bdaa489854ed42c
updated_at: "2026-11-30T23:57:40+08:00"
---







# PIC-20261130-01 · 英文播客思辨学习 Skill（优先主线）

## 任务定位与优先级

用户确认本任务才是核心改进目标，VNE-20261130-01 是配套基础设施，二者分别保持独立任务，不重开已结案的 YTSUB。豆包如已有 active task 先按协议完成或合法暂停，不共享索引；未开工则优先本任务。VNE 尚未验收不是阻塞本任务的硬依赖；以其固定任务书素材契约兼容，后续按实际接口回归，不假设其实现已存在。不修改 VNE 本体或任务状态。Registry 显示 podcast-ielts-critique 是本机用户级 3 文件私有 Skill，权威源码未获准共享；现场读原始文件，保留其成熟四层框架和已有产出习惯。复用 skill-creator-for-work、obsidian-markdown、video-note-exporter 与现有交付机制。先备份，局部调整，不另建系统。

## 实现与内容规范

1. 输入路由：用户提供原稿/字幕/已获授权的素材优先，调用既有 VNE 获取流程一次；缺源回传视频公开标识和分类，不自循环、不绕访问限制、不自行购买 API。上游 ChatGPT 已通过 vidIQ 实际取得先前阻塞公开视频的带时间戳英文字幕，但不意味着豆包可直接调用或跨端自动传输已实现。无正文时标 BLOCKED；二手稿仅产出明确标注的主题研究/语言练习，不能冒充原视频。真实无时间戳文本可分析但不造时间锚；摘要仅就摘要本身分析，注明来源和覆盖范围。解析实际 SRT 时间区间、已有 JSON 起始/结束字段及其单位、speaker 逐字稿；未知格式先核实，保留来源与 coverage/evidence_status，勿按文本长度估算时间。ASR 人名术语以可靠来源校验，无法核实标存疑，不静默改义。
2. 内容主干：按语义段保留原论点、说话人/来源锚点、英文概括与对应中文、事实主张/观点/预测/混合（允许多标签；事实主张不等于已证实）；作者论点、直接引文、AI 概括/评论、外部材料和用户作答严格分开。原有四层思辨按本机原规则保留；每个关键局限/反例至少绑定一条实际论断，指出证据、假设或适用范围；不强行反驳、允许开放结论。长材料先按章节/语义分段，再去重整合，保留少数意见和重要转折；按内容复杂度调整密度，禁止机械定额膨胀。
3. 英语迁移：Task 2 着重 claim→reason→example→qualification、正式但自然的搭配和跨主题迁移；Part 3 着重口语化解释、理由/例子/让步、自然连接与即兴开放问题。同一论点可给两种表达，清楚区分实际原话、忠实改写与教学生成示例，逐条英中对齐，不硬套参考库。新增跨学科/教育/文化等场景按当前素材动态选择，提供一两项可选预测、独立复述或反方练习，可把示范答案折叠/后置。无真实作答不记录分数/熟练度，不保证 IELTS 分数。遵守用户自主学习而非自动代答。
4. 研究拓展：优先原始论文、官方材料、可靠学术综述，再到可靠二手报道；明确实证联系、理论类比和待验证假设。实际检索才提供经核对链接/研究结论，否则仅给关键词和问题，不杜撰文献。回看补充注明新来源与原视频的区别。
5. 导出边界：本 Skill 专注分析与学习材料，VNE 负责统一命名、标签、时间戳链接、落盘/同步；兼容现有可用版本并引用 VNE 权威规范，去除重复硬编码，若新 VNE 未部署则保留可读 Markdown 输出及适配说明，不额外实现第二套推送逻辑。SYNC 默认 NONE；正式工程回执 CHECKPOINT 不等于私人笔记有同步授权。仅隔离输出，真实入库/私有通道传输须另外符合现行数据类别和方向授权，不自动回灌。
6. Obsidian 可视化增强：用户已明确安装 Excalidraw，允许只读检查实际启用插件清单、版本与必要的格式能力（不全库扫描、不外传配置）；按视频性质可选生成论证地图（观点→理由/证据→反例/局限→开放问题）、概念/因果图、跨学科关联图或表达迁移图。优先实际插件支持的可编辑文件格式，结合本机已有示例/规范验证；图文同一事实来源和锚点、用箭头明确关系含义、布局清晰、允许后续手动编辑。不得把静态图片冒充可编辑 Excalidraw，不依靠臆测插件格式；隔离 Vault/测试目录做一个合成样例，真实打开和编辑能验证则记录，不能验证则标 UNKNOWN，保留普通 Markdown/Mermaid 退化方案。Media Extended、Dataview、Canvas、Knowledge Garden/SR 等按实际已启用和授权能力选用，不强制为每篇生成图/附件、卡片或查询，不安装插件、不改插件配置、不写真实库。复习题卡仅候选 Markdown。
7. 自检与验收：配对计数、原有四层覆盖、来源与论断绑定、时间戳有效性、引用与生成区分、检索真实性、长文覆盖、图文一致、敏感输出及 SYNC 模式。测试样本仅合成或已获授权现有本地素材；公开仓只提交脱敏工程说明/合成数据/测试证据，私有 Skill 内容不得上传。通过核心回归后更新本机实际生效 Skill 并读回；新会话加载未验标 UNKNOWN；可选图形能力缺失不阻塞核心部署。记录最小 diff、版本、备份回滚方案和测试限制，完成即停。

## 同步授权

依据既定 AI-Hub 用户授权，CHECKPOINT 只覆盖本任务白名单脱敏工程文件。遵守 v1.2 的 precheck、history-scan、唯一 fetch/push URL、仓库可见性、-SyncVerified 领取、三 SHA 和独立分支回读。不上传完整私有 Skill、真实笔记、插件配置或字幕；不改变 main。上游通过连接器发布，不声称执行本机原生门禁。正式回执列各 AC、真实与合成证据等级、未验证事项。
| 2026-11-30 23:00 | CLAIMED | doubao |  |
| 2026-11-30 23:00 | RUNNING | doubao |  |
| 2026-11-30 23:18 | SUBMITTED | doubao |  |
| 2026-11-30 23:32 | CHANGES_REQUESTED | chatgpt | R1：仅补最小实际联调与必要安全验证；见 REVIEW.md。 |
| 2026-11-30 23:36 | RUNNING | doubao | R2 最小联调：共用合成样本、脚本隔离安全实测 |
| 2026-11-30 23:49 | SUBMITTED | doubao |  |
| 2026-11-30 23:57 | CHANGES_REQUESTED | chatgpt | R2：最小语义/安全边界修订；见 REVIEW-R2.md。 |
