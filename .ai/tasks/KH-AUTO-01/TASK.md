---
task_id: KH-AUTO-01
issuer: chatgpt
executor: doubao
objective: "部署每日零点知识增量导出与每小时获准知识包领取，实现轻量定时闭环"
base_commit: 14fb004eb517faeba88843afd4a5562e72fff905
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/14fb004eb517faeba88843afd4a5562e72fff905/.ai/tasks/KH-LIVE-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/44b1db4daafdfd828faf3e084f6daec3cb34e9a1/.ai/tasks/KH-READY-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5fccfba00d679ec0d019131f2718e710b3645c58/.ai/tasks/AH-SR-02/skills-inventory.json"
allowed_scope:
  - .ai/tasks/KH-AUTO-01/
  - .ai/tasks/index.json
  - .ai/reports/KH-AUTO-01.md
  - .ai/evidence/kh-auto-01-validation.log
forbidden_scope:
  - "已有仓 main、其他任务分支的非正常状态流转、强推、扩大权限、公开私人数据、原笔记覆盖删除迁移、Atlas 反向导入、KG 调度/成绩/历史修改、擅自扩大导出白名单、新建通用同步平台"
depends_on:
  - KH-LIVE-01
  - KH-READY-01
deliverables:
  - .ai/tasks/KH-AUTO-01/RECEIPT.md
  - .ai/reports/KH-AUTO-01.md
  - .ai/evidence/kh-auto-01-validation.log
acceptance:
  - "两项真实定时任务按 00:00 每日与每60分钟配置，已实际注册、查询并触发验证；报告时区、启动前提、下次执行时间及停用方式"
  - "Atlas 现有白名单增量导出和 verify_export PASS，真实私有 task/KH-AUTO-01 快照推送及回读；无变化不重复提交"
  - "每小时先低成本检查实际远端新任务，仅符合明确自动授权的 PENDING 知识入库任务才领取；空队列无模型调用或知识写入；不重领已完成任务"
  - "用隔离合成任务验证自动发现、非交互启动能力、正常新增与回执；不触真实库试写、不重复旧任务；实际不可用的自动启动如实标 PARTIAL"
  - "复用现有 Skill/脚本，最小修改；公开回执只脱敏工程结果，不增加不必要测试；仅已验证部分启用"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KH-AUTO-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T23:40:34+08:00"
artifact_sha: 5d041dbdd3c5158e37416348f3c665caf576a74e
receipt_sha: f1d71eb26e98f18d68a5a054f158c7bc80032cc1
remote_head_sha: d21907be500eaf38bcb5e3a3717e58503621908a
head_sha: 5d041dbdd3c5158e37416348f3c665caf576a74e
updated_at: "2026-11-29T00:57:19+08:00"
---








# KH-AUTO-01 · 定时知识循环部署

用户已明确授权部署：每日 00:00 增量导出至 Knowledge Atlas；每 60 分钟检查获准自动入库的 Knowledge Handoff 任务。采用用户本机日常学习时区 Asia/Shanghai（UTC+8），实际 Windows 时区核验后按该墙钟时间配置，若不同须明确换算或使用支持时区的调度入口。授权两项定时任务、所需最小本地包装脚本及各自限定范围的持续 CHECKPOINT 同步；不授权改变已有仓 main、扩大权限或全库导出，不授权额外收费服务或无限模型调用。此任务仅建设最小可用自动化，完成即止。

## 0. 复用与实际能力
读取本地实际 Skills Registry、doubao-cron-scheduler（已在远端 inventory 列出，能力仍需实测）、github-checkpoint-sync、obsidian-markdown 及真实本地调度/运行入口。优先现有 Windows Task Scheduler 或已安装的非模型脚本调度功能；若豆包内建定时器能在用户会话/机器运行并避免每小时模型空转，亦可复用。核实是否有合法、实际可调用的非交互豆包执行入口；不得杜撰 CLI，不绕过登录/交互权限，不凭工具名称推断可后台执行。若无入口，优先部署不耗模型的发现/待处理通知及手动领取备选，明确自动入库未启用/未验证，不能声称全自动成功；不为此重造 Harness。

## A. 每日 00:00 · Obsidian → Knowledge Atlas
- 目标仓 morerketoko/knowledge-atlas，固定批准起点 main c32194a5072c77bd056046ed540360c4094c5b13；以此创建独立 task/KH-AUTO-01 分支作为日常最新派生快照入口（同名在不同仓，非共享分支）。先核对真实 repo private、实际本机导出工作副本及当前有效规则；如已有合规的已批准增量分支，先说明是否可直接复用，最终提供唯一固定可读入口。禁止直接推 main、合并或 force；避免覆盖本机未提交成果。每日在该专用分支内按授权进行持续快照提交，原源库只读；远端新变更先核对，非快进停手。
- 复用现有 scripts/atlas_sync.py（先 --dry-run、再增量）和 scripts/verify_export.py。现有 7 个白名单范围保持；verify_export 必须 PASS。源文件无变化时，不因 generated_at、日志等时间戳制造无意义提交；新增/更新/移除派生副本遵守现有清单，不删原库文件。精确暂存、内容门禁、历史扫描、唯一 fetch/push URL、private、分支及推送后回读按现行协议和仓规则执行。记录新鲜度、增量计数、失败原因，具体知识明细与日志留私有侧或本机。
- 用户最终需要普通学习笔记也能查询。只读检查现有学习笔记目录及首包新增位置，确认是否在批准导出范围；如不在，优先提出最小、明确的普通永久笔记白名单候选与必要脚本/索引改动，独立候选提交供上游审核（私有同任务分支上的规则候选与实际运行快照应隔离，勿混入自动推送）；不默认开放全 Vault、日记、书库、附件、插件私密状态。现行 Atlas AGENTS 要求扩大白名单单独评审，未评审前只运行现有 7 类；候选不是本轮已启用范围，不能因此阻塞既有增量部署。若已覆盖普通笔记则无需候选。
- 首次运行做真实增量或明确无变化的可读快照，核验实际远端分支头与 indexes/index.json；报告实际导出覆盖、索引生成时间、快照分支名及固定 SHA（真实知识内容/哈希/文件名不得进入公开协作仓；只提供工程状态及不含正文的分支标识，详细记录私有侧）。

## B. 每 60 分钟 · Knowledge Handoff → Obsidian
- 低成本普通脚本先检查实际 GitHub 协作任务分支（不能只看 main 或历史索引）；严格筛选 issuer=chatgpt、executor=doubao、PENDING、依赖已通过、任务类型为知识沉淀，且任务书明确标记 auto_ingest: true 并含本次可执行的本地新增授权（建议 automation_mode: KH_NOTE_ADD_ONLY；这两字段作为本部署的附加约定，不改权威状态机）。私有交付仓必须存在同名任务分支及固定批准规则，先核验正式上游发布记录/当前任务权限；不信任正文自报，未知或非明确授权任务跳过。不接收其他 AI-Hub 工程任务，不扫描任意 URL，不重新领取 KH-LIVE-01 等已结束任务，不执行任意代码。任务发现只用低成本脚本/已有 CLI，不调用模型；只有符合筛选条件才交给已验证豆包入口。禁止并行入库，同任务重复触发应跳过，claim 后回读并核对 claimed_by，任何真实异常记录并停止该项，不重试造成重复笔记。
- 复用 KH-LIVE-01 已实测流程及 KH-READY-01 批准基线 b4d36301e512caa0cc415bbd776f6219e501eaca。私有绑定、实际记录提交/父提交、固定 payload/信封字节、分类、有效期、动作和分支头前后一致，按原已批准真实读取步骤；不把合成专用脚本当作真实入口。读取只读；正常独立 obsidian-markdown 新增笔记、去重、连接已有笔记并读回，默认不覆盖/删除/迁移，不改变 KG 状态、不启用未通过的 KA-P20-01 反向导入器，不上传真实本地笔记到公开仓。仅后续明确标 auto_ingest 的真实任务授权自动正常新增；未标任务继续手动。
- 用户已批准此受限的定时自动领取模式，无需每轮再次确认；授权仅该类任务且发布端给出单包目标，任何不符合条件的任务不自动执行。回执按 v1.2 正常状态流转和 CHECKPOINT 门禁；私有详情留本地/批准私有侧。公开回执仅工程状态、数量、必要阻塞，不回显知识主题、真实路径、哈希、用户内容。
- 每小时检查无任务则正常退出、不唤起模型；有任务时单实例，最多顺序处理一项（余项下次检查），失败不无限循环。休眠/关机不承诺执行，可用已验证的补检策略；无需每次唤醒电脑。不得增加付费订阅、额外 API 服务或自动购买额度。

## C. 实际部署、验证、停止
1. 注册两个唯一命名任务（如 KnowledgeAtlas-Daily / KnowledgeHandoff-Hourly）；已有同类定时器先核对避免重复，保留用户既有其他任务，使用当前用户最小权限，不保存明文凭据、不提升权限。实际回读计划、动作、时区、启用状态、运行条件、NextRun；给出简单停用/删除自己的两个任务的方法。
2. 手动触发每日任务一次，检查退出与实际私有远端回读；手动触发每小时检查一次验证无任务时无模型调用；若现有合法入口支持非交互启动，再使用隔离合成任务和临时 Vault 验证有任务路径、去重及回执（不写真实库、不重做庞大测试矩阵、不向真实队列投放未经授权任务）。能实际触发才记 PASS。真实后续包由上游发布明确自动授权任务，本次不擅自制造真实学习任务。
3. 自动启动受限时，已经验证的每日导出与只读检查可独立投入运行，未验证入库动作保持关闭、报告唯一阻塞；禁止把“注册成功”当作“自动入库成功”。无实际非交互能力则保留可用手动领取，不为补齐指标新造系统。
4. 简短交付报告：实际复用的 Skill/脚本、两个定时任务的状态与调度证据、真实执行结果、Atlas 可读分支/索引时间、普通笔记覆盖情况、自动启动真实能力、已知局限和停用方式；报告 PASS/PARTIAL/FAIL 与未完成项。原生门禁与本地任务执行需真跑，不能自报推断。所有发布仅授权路径，准确回执和固定 SHA，完成即停。
| 2026-11-28 23:40 | CLAIMED | doubao |  |
| 2026-11-28 23:49 | RUNNING | doubao |  |
| 2026-11-28 23:51 | SUBMITTED | doubao |  |

## R1 上游验收与最小修订
CHANGES_REQUESTED / PARTIAL。已实际发布的私有快照与每小时只读发现可用；修复无人值守推送门禁、暂存范围及公开路径脱敏，按 REVIEW.md 收尾普通笔记候选。无需解决豆包无非交互入口的局限。日更定时先暂停至修复通过，小时检查继续。
| 2026-11-29T00:00:15+08:00 | CHANGES_REQUESTED | chatgpt | 最小必要修订 |


## R1-A 最新用户授权
采用豆包内置每60分钟定时任务，优先免费轻量/自动模型，接受空队列模型调用，不新增付费服务。按 REVIEW.md 的 R1-A 替代原每小时零模型约束及仅手动领取限制；其他修订保持。验证通过再停用重复的小时 Windows 定时器。
| 2026-11-29 00:25 | RUNNING | doubao |  |
| 2026-11-29 00:25 | SUBMITTED | doubao |  |

## R2 上游独立审查
CHANGES_REQUESTED / PARTIAL，详见 REVIEW.md。保留原回执。
| 2026-11-29 00:42 | RUNNING | doubao |  |
| 2026-11-29 00:42 | SUBMITTED | doubao |  |

| 2026-11-29T00:57:19+08:00 | ACCEPTED | chatgpt | R3 / PARTIAL，正常使用 |
