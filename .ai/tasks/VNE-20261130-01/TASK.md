---
task_id: VNE-20261130-01
issuer: chatgpt
executor: doubao
objective: "在现有 video-note-exporter 基础上实现可回滚的素材路由、失败降级、配置与交接改进，保留既有笔记质量及格式"
base_commit: 9297ab08051889b9e43ef91f6b573d8e1bcce817
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/9297ab08051889b9e43ef91f6b573d8e1bcce817/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/179c9e6a237d62f8e2b8c147b28a8c208b26c535/.ai/reports/YTSUB-20261130-01.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/a9e2a06200035722550f4d6284bd7cdb6102667e/.ai/tasks/YTSUB-20261130-01/TASK.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/skills-inventory.json"
allowed_scope:
  - .ai/tasks/VNE-20261130-01/
  - .ai/reports/VNE-20261130-01.md
  - .ai/evidence/vne-20261130-01-validation.log
  - .ai/evidence/samples-r2/
  - .ai/tasks/index.json
  - "本机 video-note-exporter 的已确认用户级源文件及生效副本、该技能的隔离备份与合成测试目录"
forbidden_scope:
  - "公开仓中的私人知识、视频字幕原文、真实私人路径、私有提案正文、凭据、带签名 URL、原始中间产物"
  - "其他技能或执行端的生产副本、原始知识库与配置、全量同步、生产调度、系统配置、新付费 API、未批准依赖、Cookie 或访问限制规避"
  - "main、强推、合并、覆盖他端成果、自动扩大私有交付授权"
depends_on: []
deliverables:
  - "现有 Skill 的最小改进及本机备份/回滚说明；优先复用已有脚本"
  - "脱敏设计与变更清单、测试矩阵、执行报告、回执和固定 SHA"
acceptance:
  - "AC-1 核对现有 Skill 全部文件、实际生效副本、Registry/共享源及版本；保存可验证备份；不无条件覆盖冲突或传播到其他端"
  - "AC-2 素材路由区分非空字幕、用户提供材料、授权本地 ASR、上游提供材料、缺源；失败分类、有限尝试、明确回流与停止条件；不把元数据或空响应当字幕"
  - "AC-3 保留原有 Media Extended 时间戳格式、Markdown、标签、双语与知识结构；可信原话/概括/外部研究/英语思辨层明确分离；缺源不得伪造时间戳或引文"
  - "AC-4 最小参数化本机路径与仓库目标，保持现有环境可用；共享规则以单一真源维护，独立提示词如需独立运行则由真源生成/校验；无必要不重写"
  - "AC-5 默认不公开任何字幕、私人笔记、中间产物；检查可能输出或同步的成品及中间文件，脱敏合成测试覆盖凭据/签名链接；负向经验仅保留分类与证据级别"
  - "AC-6 用合成输入和现有授权的本机样本做成功与失败回归，至少包含空字幕、工具拦截、部分覆盖、无时间戳、无素材、既有输出兼容；测试通过方可在授权范围内激活本机改进，回读并给出未验证项"
  - "AC-7 独立分支提交脱敏工程资产，按既有门禁与协议回读固定 SHA；不得把真实视频字幕或私有内容入公开仓"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/VNE-20261130-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-12-01T00:21:47+08:00"
artifact_sha: 55876cf0340d7bb2340142534fa8c7b0fe33edf6
receipt_sha: 0a8142b028f026255a56493616f2d5e9467038b8
remote_head_sha: 92a9d17a0cb29d851fea69ea6635369d842d1816
head_sha: 55876cf0340d7bb2340142534fa8c7b0fe33edf6
updated_at: "2026-12-01T01:07:10+08:00"
---










# VNE-20261130-01 · video-note-exporter 素材路由与可靠性改进

## 上游研究结论与边界

既有阻塞回流任务 YTSUB-20261130-01 已 ACCEPTED/PARTIAL；本任务是独立技能改进，不重复排查、不重开原任务。上游 ChatGPT 已在会话中通过已连接的 vidIQ transcript 工具实际成功获得公开测试视频 FORdPIWOH5k 的带时间戳英文字幕（单次调用 5 credits，返回约 0:00–46:55 的字幕段，已用于内容分析）。这是上游独立成功证据，不代表豆包有同一工具、字幕完整准确性已逐句验证，或已形成自动跨端传输。不可由此推断旧失败报告虚假。此次不再次调用付费工具，不新增 API、订阅或依赖。

## 实现设计（MVP）

1. 先读已安装 Skill、共享源、独立提示词及脚本；记录当前版本与文件哈希、实际生效路径的角色（公开只列脱敏相对名）、源副本关系。复用 skill-creator-for-work、现有 video-to-srt、obsidian-markdown 与 github-checkpoint-sync；仅修改 video-note-exporter。若共享源与生效版本冲突且不能确定权威版本，先交候选补丁和差异，不覆盖。以备份和合成目录测试保障可回滚。
2. **获取与导出解耦，不另建系统**：优先使用用户已有字幕/可访问正式文字稿；已有正常获取工具在授权范围内尝试一次；识别 BOT_BLOCKED、EMPTY_TRACK、NO_AUDIO、PROVIDER_ERROR、PARTIAL_SOURCE、NO_SOURCE 等类别。仅用户明确可处理的本地音视频且已有可用 ASR 时执行转写。上游可接收公开视频 URL 与缺源状态，用其已有授权工具获取素材或形成上游分析；豆包不假装能调用 ChatGPT 插件，不自行购买服务，不继续试探 Cookie、PO token、镜像或客户端变体。不自动把私有材料发给第三方。
3. **轻量素材契约**：沿用已有输入格式，补充 source_kind、source_url/video_id（按隐私授权）、language、timestamp_available、coverage（full/partial/unknown）、provider、evidence_status、missing_reason。可用材料为 SRT/ASS/TXT/MD 或现有解析格式，不强制引入新数据库/服务。无正文时 BLOCKED；部分字幕明确 PARTIAL 和缺失段；有真实文字而无时间戳时可输出明确标为无时间锚点的笔记；仅二手公开资料时仅做另行标注的主题研究，不冒充视频笔记。时间戳仅来自真实源，不根据段落比例推断。
4. **思辨交接**：导出层负责兼容、结构与来源保留；上游分析或现有英语思辨 Skill 提供有来源的英中论点、反方、表达、开放题（明确作者/分析者/用户原话）。现有 Skill 不对上游已经生成的内容重复总结、不把 AI 分析当原视频，不把生成的练习当用户掌握。保持原有输出深度，不强制每篇增加雅思模块。
5. **配置与规则维护**：先读现行目录/配置规范；能用已有变量/探测则不增加配置文件；无法确定 vault/CLI/临时目录时明确提示，不猜路径；仓库与目标分支仍由正式授权绑定，不能因参数化绕过门禁。规则以实际 Skill 源为权威，独立提示词按现有兼容要求生成或加最轻量版本/一致性检查。不要为了 DRY 破坏独立运行。
6. **安全与经验**：字幕/JSON/音频/真实笔记等原始产物留在本地或经已批准且涵盖本次数据及方向的私有通道，公开 git 只放脱敏工程说明和合成样本；可复用已有检测与扫描，不把正则当作完整隐私保证。失败经验只存类别、可观察证据、适用范围和停止原因，不保存凭据、原始响应或受限内容。上游可提供分析，但本任务不授权传输完整字幕、自动写真实笔记、开启新调度或构建跨端后台服务。若需实际私有回传，先读有效通道规则并核实数据/方向授权，未覆盖则仅保留本地。
7. **验收与部署**：保持现有成功路径与格式，合成正常/异常样本验证，必要时使用已授权既有样本但不公开；通过后仅更新豆包当前实际使用的用户级 Skill（如同一权威本机源需要最小变更可同步该本机源，不分发其他执行端），读回版本、差异、回滚点和可调用状态；不能验证新会话加载则标明 UNKNOWN，不假报。核心功能完成即停，非必要完善列建议。

## 同步授权与回执

本任务按用户既定 AI-Hub 授权，仅将上述脱敏工程文件在本任务分支 CHECKPOINT；复用现行 v1.2 白名单、precheck、history-scan、唯一 fetch/push URL、可见性、-SyncVerified 领取及固定 SHA 门禁。不公开完整本机 Skill 文件中私人内容，不扩大权限；用户级改动仅上述范围，先备份，测试不通过不得激活。上游通过 GitHub 连接器发布，不声称执行本机门禁。完成后提供 AC 矩阵、合成验证证据、实际部署状态和回滚方法，提交并回读。
| 2026-11-30 23:20 | CLAIMED | doubao |  |
| 2026-11-30 23:21 | RUNNING | doubao |  |
| 2026-11-30 23:24 | SUBMITTED | doubao |  |
| 2026-11-30 23:32 | CHANGES_REQUESTED | chatgpt | R1：仅补最小实际联调与必要安全验证；见 REVIEW.md。 |
| 2026-11-30 23:36 | RUNNING | doubao | R2 最小联调：共用合成样本、脚本隔离安全实测 |
| 2026-11-30 23:51 | SUBMITTED | doubao |  |
| 2026-11-30 23:57 | CHANGES_REQUESTED | chatgpt | R2：最小语义/安全边界修订；见 REVIEW-R2.md。 |
| 2026-12-01 00:21 | RUNNING | doubao | R3：多 vault fail-closed、签名 URL 查询参数门禁、Excalidraw 能力有界诊断 |
| 2026-12-01 00:35 | SUBMITTED | doubao | R3: fail-closed vault selection, signed-url query gate, excalidraw four-layer diagnosis |
| 2026-12-01 01:07 | ACCEPTED | chatgpt | 见 REVIEW-R3.md |
