---
task_id: KA-DLV-PILOT-01
issuer: chatgpt
executor: doubao
objective: "视频笔记受控试运行准备：最小安全修正与真实私有仓合成验证"
base_commit: 479e613c607b6038dcb40e4774701bbf0c432923
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - .ai/tasks/KA-DLV-01/REVIEW.md
  - .ai/tasks/KA-DLV-01/RECEIPT.md
allowed_scope:
  - .ai/tasks/KA-DLV-PILOT-01/
  - .ai/reports/KA-DLV-PILOT-01.md
  - .ai/evidence/ka-dlv-pilot-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "真实知识上传、原库历史补推、反向写入、生产hook、15分钟生产调度、生产配置变更"
  - "公开仓私人路径、知识正文、原始日志、凭据"
depends_on:
  - KA-DLV-01
deliverables:
  - .ai/tasks/KA-DLV-PILOT-01/RECEIPT.md
  - .ai/reports/KA-DLV-PILOT-01.md
  - .ai/evidence/ka-dlv-pilot-01-validation.log
  - .ai/tasks/KA-DLV-PILOT-01/PILOT-REQUEST.md
acceptance:
  - "AC-01 当前隐私策略与确切待推送提交校验，失败零推送"
  - "AC-02 固定远端SHA与正文及索引哈希双确认"
  - "AC-03 事件版本隔离、损坏队列及人工阻塞持久化"
  - "AC-04 校验失败回滚与精确暂存，真实源不动"
  - "AC-05 真实私有GitHub身份及合成单篇端到端验证"
  - "AC-06 隔离新会话事件验证及单篇真实笔记试运行申请"
  - "AC-07 原87+14回归保留、针对性负面测试及固定SHA回读"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KA-DLV-PILOT-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T15:01:12+08:00"
artifact_sha: 6455657d1391adce7ec63b6c6785eacf8bc6c68c
receipt_sha: 82966da3fbf202256172a5c3a5e2f649f35e7760
remote_head_sha: 82966da3fbf202256172a5c3a5e2f649f35e7760
head_sha: 6455657d1391adce7ec63b6c6785eacf8bc6c68c
updated_at: "2026-11-29T00:27:01+08:00"
---




# KA-DLV-PILOT-01 · 受控试运行准备

## 授权与固定基线
用户明确授权仅修复 R2 剩余关键安全问题，以真实私有 GitHub 仓库和合成笔记验证，再提交单篇真实视频笔记试运行申请。不是批准上传真实笔记或启用生产。公开基线 479e613c607b6038dcb40e4774701bbf0c432923（KA-DLV-01 ACCEPTED/PARTIAL，仅隔离候选）；私有固定 R2 实现 262e1e1f97aa2a7f2e8c89f18215693c394cdba7；源码 blob 3bf3ee53bfe2a344d8fea5b28a95060936d62196；既有试运行方案 docs/ka-dlv/video-note-pilot.md。保留原 R2 分支及交付，不在其上继续开发。私有仓 morerketoko/knowledge-atlas 的独立 task/KA-DLV-PILOT-01 可从 R2 固定 SHA 派生，仅提交最小实现、回归、合成样本、必要索引、脱敏证据。真实测试必须使用该明确授权的私有任务分支，不使用既有 delivery 分支、不改 main。先确认 private、固定身份及 fetch/push URL、授权具体分支与祖先；首次发布审核全部新引入历史，AHEAD=5 不放宽、不绕过门禁；若基线/历史含不允许推送内容或门禁不可通过，停止真实推送并报告，不擅自另建仓库、迁移或重写历史。现有远端可达的祖先不得被误当新引入原库历史。仅允许合成数据增量，原有已授权私有镜像保持不变。先读 Skills Registry、现有视频笔记 Skill、同步脚本、R2 复审与协议；不新增重复 Skill。

## 最小安全修正
1. verify_commit / push_existing：对确切提交树及本次允许的合成笔记，使用当前策略重新分类（路径、正文、链接、属性、索引），核对待补推源状态、镜像及索引哈希；缺失、重分类、未知或敏感即停，不将非 retained 或非全文跳过等同安全。保持旧索引与现有已批准副本；旧资产若触发风险，停止发布并提出处理方案，不修改或清理历史。所有实际推送统一门禁，校验确切 commit 后推固定 commit（不是可变 HEAD），远端变更拒绝，不强推。不得将测试 gh 桩或本地 transport 用于真实验证。
2. remote_confirm：获取远端 SHA 后 fetch 并核对实际对象等于观测 SHA；若变化或对象不一致即保留事件；读取同一固定 SHA 中目标正文和索引记录、比较 SHA256 与预期及映射。真实交付需再次观测分支，漂移不确认。不能只依靠 commit 祖先或 blob 存在。
3. 队列：事件标识绑定版本/目标/预期哈希/commit，不能仅按路径合并或清除；新版替代旧版须明确可审计规则。损坏队列持久 HALT，人工处理前后续轮次不得自动清空继续；needs_manual 不能被自动补推夹带，HALT 后立即退出。验证同路径两版本、远端变化、人工阻塞、损坏重启，零误清与零误推。
4. 事务：针对校验失败、写入中断、暂存冲突修复本次镜像与索引恢复，记录明确安全恢复状态；禁止全仓 reset/checkout 或覆盖他端修改。只处理事务拥有的文件及精确 staged blob，锁内校验路径和根目录，外部修改时停。试运行仅全文视频笔记，不扩大结构/元数据范围；避免 metadata 分支 read_bytes 读取附件正文，无法确认安全则禁该入口于试运行。

## 真实私有仓端到端验证
先保留 87+14 项回归并新增上述针对性断言、退出码与故障注入。使用独立工作目录、合成 Vault（禁止回落真实 Vault）、真实已授权 gh CLI 身份和 GitHub API，不使用测试桩、URL 重写或本地裸仓冒充真实远端；不读取/导出凭据、不改认证配置。生成一篇完全虚构、非敏感、符合视频笔记规范的合成 Markdown（<=256 KB，明确 synthetic 标记），不从真实笔记摘录。只授权私有任务分支内合成试验，发布前精确 diff 确认未带真实源新增内容。使用现有安全凭据引用、最小权限。若身份、网络、首次分支或权限阻塞则 BLOCKED，不绕过或扩大授权。验证实际提交、推送、固定远端 head、正文与索引 SHA256、重复执行零新提交；至少一个安全拒绝负面场景在隔离环境证实零推送。允许在隔离新会话加载现有 Skill 的副本验证完成事件到合成入口，不改生产 Skill、不注册 hook；未能真新会话验证标 PARTIAL。真实测试与合成远端模拟分开报告。用户真实原库仅在必要时按已批准范围只读判断候选，不写入、不提交、不上传真实正文、文件名或敏感元数据；真实候选详情留本地或由用户直接指定。

## 申请与交付
提交 PILOT-REQUEST.md（公开仅脱敏参数、候选待用户指定；真实候选如需展示由用户本地确认），包含单篇范围、计划目标私有分支、固定基线、手动触发/隔离新会话、每次只一篇、预检、远端回读、异常立即停止、回滚、时窗及批准项。现有 R2 方案建议先单篇、后续最多3篇；本任务只申请第一篇，不实际上传，不自动扩大。15分钟生产调度/批量覆盖/生产 hook/长期 delivery 分支例外均需独立审批；不得改 main、强推、补推原始库、反向写入、启用生产、安装依赖。保留已有测试语义，输出真实身份校验及真实远端固定 SHA、合成正文哈希、索引哈希、负面测试证据、两仓 main 和原任务分支未变证明，真实源不动的本地证据。公开只脱敏工程数据，私有成果固定 SHA。按 CHECKPOINT 领取、回读、执行、交付回执与索引、远端回读后置 SUBMITTED；未完成如实 PARTIAL/BLOCKED。等待上游独立复审和用户单独批准真实单篇试运行。
| 2026-11-28 15:01 | CLAIMED | doubao |  |
| 2026-11-28 15:34 | RUNNING | doubao | 执行 R2 剩余安全修正与真实私有仓合成端到端 |
| 2026-11-28 15:34 | SUBMITTED | doubao | R2 剩余修正 + 真实私有仓合成端到端通过；隔离新会话验证未做 |

## R1 上游独立审查
ACCEPTED / PARTIAL，详见 REVIEW.md。保留原回执。
