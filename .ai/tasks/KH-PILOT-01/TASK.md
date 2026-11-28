---
task_id: KH-PILOT-01
issuer: chatgpt
executor: doubao
objective: "Knowledge Handoff 私有知识包传输隔离验证，不启用反向导入"
base_commit: 479e613c607b6038dcb40e4774701bbf0c432923
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - docs/collab/CAPABILITY_MATRIX.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/.ai/tasks/AH-P12-A/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/.ai/tasks/AH-P12-B/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5fccfba00d679ec0d019131f2718e710b3645c58/.ai/tasks/AH-SR-02/skills-inventory.json"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/635bc709eca49d9ab3dfad405cdca0587b4fddce/.ai/tasks/KA-P20-01/REVIEW.md"
allowed_scope:
  - .ai/tasks/KH-PILOT-01/
  - .ai/reports/KH-PILOT-01.md
  - .ai/evidence/kh-pilot-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "真实知识正文、真实源库写入、反向导入、生产自动同步、计划任务、生产配置变更"
  - "公开仓私人知识、私有内容哈希、真实路径、凭据及原始日志"
depends_on:
  - AH-P12-A
  - AH-P12-B
deliverables:
  - .ai/tasks/KH-PILOT-01/RECEIPT.md
  - .ai/tasks/KH-PILOT-01/HANDOFF-DESIGN.md
  - .ai/tasks/KH-PILOT-01/PILOT-REQUEST.md
  - .ai/reports/KH-PILOT-01.md
  - .ai/evidence/kh-pilot-01-validation.log
acceptance:
  - "AC-01 复用现有协议及 Skills，核实真实身份、版本、权限和批准边界"
  - "AC-02 合成包私有传输，固定仓库、分支、commit、相对路径、字节哈希"
  - "AC-03 新会话仅凭任务 ID 获取合成包，无用户搬运正文"
  - "AC-04 错仓、公开仓、错误哈希、漂移、越界、未知分类及未授权操作均拒绝"
  - "AC-05 合成笔记工作流验证，不接触真实 Vault，不调用反向导入器"
  - "AC-06 远端固定证据与回执、上游独立复核入口及真实单包审批申请"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KH-PILOT-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T19:48:34+08:00"
artifact_sha: 3ec58626fd45060f975c2262a8e5d17affb94e62
receipt_sha: 9a7f9bc328f5df150384cf9058081644c4bd8549
remote_head_sha: e6b4bcee45b99fd7e9e754a122a54abe8c700eed
head_sha: 3ec58626fd45060f975c2262a8e5d17affb94e62
updated_at: "2026-11-28T19:54:31+08:00"
---







# KH-PILOT-01 · Knowledge Handoff 私有知识交付试验

## 授权及目标

用户明确授权设计并隔离验证私有知识包传输能力，优先复用 AI-Hub 协议及 Skills，先独立验收、后交付真实知识包。本任务的远端同步仅限脱敏任务工程资产与经门禁允许的合成测试资产；不授权上传真实知识包，不授权任何生产部署、真实 Vault 写入或反向导入。后续真实单包发布和本地写入须满足现行规则及专项批准；不以本次试验代替该批准。用户无需搬运正文是目标，不等于授权后台运行。

## 1. 复用及边界

先读实际生效的本地权威协议、master Skills Registry、现有 github-checkpoint-sync、taskctl、GitHub Remote、Obsidian Markdown 与可用笔记制作/知识检验接口及私有仓 AGENTS；记录实际版本、能力、缺失和固定证据。远端 inventory 只是 L0 声明投影，未证明全部能力。协议 v1.2 及 A/B 条件验收仅支持受控任务试验；检查依赖和实际远端批准状态。现有 KA-P20-01 反向导入未验收，独立冻结，不能调用或把本任务当作解禁。KA-DLV 系列单向同步也不是本任务依赖。不创建第二套状态机、注册表或调度器。若现有 Skills 足够，零新工具；若不足，只提交最小隔离辅助实现候选，不修改生产 Skill 或配置。

## 2. 最小架构

公开协作面只保存本工程任务、无个人内容的设计和脱敏证据。真实包及含主题、文件名、私有路径、个人观点、内容哈希的任务信封必须留在批准的私有通道；公开任务仅用无语义 ID，不暴露真实包引用细节。私有信封候选字段：task_id、issuer、executor、固定仓库标识、分支、commit SHA、包相对路径、字节数、SHA256、分类、授权范围、有效期、允许动作、幂等标识。信封自身不可自引用；以外部可信任务/批准记录绑定固定 commit 与信封、包哈希，不能信任包自报的权限。只读取 UTF-8 Markdown 与受控 JSON；不执行包中的命令、链接或嵌入代码。不下载任意 URL，不解压附件，不自动接触原库。

优先评估现有已授权私有知识仓中的独立 task/KH-PILOT-01 合成试验分支、非镜像路径；固定远端实际基线、仓库 private、身份、权限、唯一 fetch/push URL 和白名单。其主分支和正式 AGENTS 不改，源镜像白名单不扩大；若现行规则不允许该试验位置，仅提交专项例外/独立私有通道提案并 BLOCKED，不能绕过、另建仓库或改权限。不得把试验路径冒充正式已批准入口。私有试验仅允许新建无个人数据的合成 Markdown、信封及最小测试证据，不复制真实笔记、原始路径、知识索引或凭据，不推原库历史。若既有祖先或新引入历史触发门禁，停止，不放宽。

## 3. 隔离验证

使用明确标记 SYNTHETIC 的虚构中性笔记，包含简单 Markdown、来源占位、虚构观点和待验证标记；不得用真实会话或私人材料代替。现有脚本 precheck、history-scan、精确暂存、身份、可见性、URL、分支、固定字节及远端回读门禁均必须真实执行，不能用桩代替真实 GitHub 身份。保留原始日志于本机，公开仅脱敏的命令类别、退出码、结果和合成资产证据，私有完整证据也按现行规则。领取 CHECKPOINT 任务必须先 fetch 与远端一致，再推送领取并固定 SHA 回读确认 claimed_by；非快进即停，不覆盖他端成果。

测试 A：以真实已授权私有 GitHub 和合成包验证发布、固定 commit 读取、逐字节哈希、远端回读、重复拉取无额外副作用；明确发布者是本地执行端还是 ChatGPT 连接器。若只完成本地发布，不得称上游连接器到豆包方向已验证；给出具体最小上游合成发布请求（固定基线、目标私有分支、文件、哈希、合规发布与回读方法），由 ChatGPT 在独立复审后真实发布第二个合成挑战，再由新会话按任务 ID 读取验证。不得擅自用真实包代替第二挑战。

测试 B：用全新独立豆包会话，仅发送任务 ID，不提供文件、正文、私有路径或旧聊天，按现有机制定位公开任务和获准私有信封、读固定包并核验。若不能自行启动真实新会话，提交精确的一句话测试指令及阻塞；不得用同会话模拟或自述替代。读取私有包与本地入库为两个独立权限，必须证明只读拉取不产生笔记写入。

测试 C：仅在明确独立合成 Vault 中复用已有笔记 Skills，测试检索、去重、属性、链接、原始观点/AI 分析/待验证分类、回读、重复执行和冲突拒绝。合成环境不得回落真实目录；Knowledge Garden 仅在合法测试接口可用时验证，不写真实调度、成绩或卡片状态。真实笔记流程仍需现行规范和单包目标授权，禁止借 Atlas 回灌；如规则不允许 agent 写真实源，保持阻塞，提出专项审批而非改名绕过。

测试 D：在隔离环境负面测试错误仓库/公开可见性、错误身份或缺权限、错误固定 SHA、错误内容哈希、分支漂移、路径穿越、链接/junction/重解析点、未知分类、过期或错任务授权、重复或同名冲突、远端失败、公开泄露风险。拒绝时零实际知识写入、零未授权推送；区分真实远端验证与模拟负面测试。不得故意将敏感测试串或真实秘密发布到公开仓。

## 4. 验收与后续真实单包

提交 HANDOFF-DESIGN.md，明确复用清单、公开/私有边界、最小数据契约、发布与领取的逐步门禁、幂等、失败处理与撤回原则。提交 PILOT-REQUEST.md，列出待上游执行的第二合成挑战（如需要）、新会话验证步骤、批准范围、实际私有位置的安全传递方式、真实单包启用前所有前置条件及必要审批。公开文件只用无语义工程标识和合成数据；真实包详情不得出现在公共指令、报告、索引、日志或历史中。不要要求用户再手工搬运真实正文。

提交实际固定 SHA、变更清单、脱敏证据、AC 矩阵、回执及分支局部索引。保证两仓 main、生产配置、真实源库和其他任务分支不动；未完成条目如实 PARTIAL/BLOCKED，不自行标 ACCEPTED。正式验收由 ChatGPT 独立读取 Git Diff、实际文件、回执及测试证据；真实知识包只在合成端到端及必要审批通过后另发任务。禁止自动合并、强推、生产调度、真实反向导入、修改仓库可见性、擅自安装依赖。

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-11-28T18:54:22+08:00 | PENDING | chatgpt | 隔离验证任务发布 |
| 2026-11-28 19:05 | CLAIMED | doubao |  |
| 2026-11-28 19:06 | RUNNING | doubao |  |
| 2026-11-28 19:13 | SUBMITTED | doubao |  |

## R1 上游独立审查
见 REVIEW.md。限定接受合成私有回读证据；CHANGES_REQUESTED / PARTIAL，真实发布仍冻结。remote_head_sha 为审查前实际远端观测，不是本审查提交自身。
| 2026-11-28T19:43:23+08:00 | CHANGES_REQUESTED | chatgpt | R1 最小只读传输修订 |
| 2026-11-28 19:51 | RUNNING | doubao |  |
| 2026-11-28 19:53 | SUBMITTED | doubao |  |

## R2 上游复审
ACCEPTED / PARTIAL，仅隔离只读传输阶段；停止原任务返工，真实发布待后续独立批准位置与新会话闭环。详见 REVIEW.md。
| 2026-11-28T19:54:31+08:00 | ACCEPTED | chatgpt | R2 阶段通过 |
