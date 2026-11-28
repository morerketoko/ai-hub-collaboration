---
task_id: AH-P12-D
issuer: chatgpt
executor: doubao
objective: "豆包常驻协作规则升级及共享兼容性收尾"
base_commit: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/collab/DSH_ADAPTER_NOTES.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/adapters/shared/taskctl.ps1"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/adapters/shared/tests/validate-p12a.ps1"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/adapters/doubao/checkpoint-sync.ps1"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/adapters/doubao/history-scan.ps1"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/adapters/dsh/AGENTS-CHANGES.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/.ai/tasks/AH-P12-A/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/.ai/tasks/AH-P12-B/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/.ai/reports/AH-P12-B.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/.ai/evidence/p12b-validation.log"
allowed_scope:
  - .ai/tasks/AH-P12-D/
  - .ai/reports/AH-P12-D.md
  - .ai/evidence/p12d-validation.log
  - .ai/tasks/index.json
  - adapters/doubao/
  - adapters/shared/
  - docs/collab/
forbidden_scope:
  - main
  - "私人知识库、会话、凭据、完整私人全局指令"
  - "DSH 本机配置及他端未提交工作"
depends_on:
  - AH-P12-A
  - AH-P12-B
deliverables:
  - .ai/reports/AH-P12-D.md
  - .ai/tasks/AH-P12-D/RECEIPT.md
  - .ai/evidence/p12d-validation.log
acceptance:
  - "AC-01 定位豆包实际常驻指令机制，备份且保留原规则"
  - "AC-02 真实全新豆包会话仅凭任务 ID 触发协作规则"
  - "AC-03 已授权协作任务自动提交回执和成果并远端回读"
  - "AC-04 普通任务与 NONE 模式无远端写入"
  - "AC-05 共享中文 PowerShell 脚本编码兼容，5.1 与 7 实测或明确未覆盖"
  - "AC-06 领取前实际远端 SHA 核验，领取推送并回读后才开工"
  - "AC-07 双 clone 同一 PENDING 基线均本地领取成功后竞争推送，败方零执行"
  - "AC-08 敏感内容与 fetch/push URL 不一致分别被拒"
  - "AC-09 三 SHA、固定版本、任务发现与反馈回归"
  - "AC-10 真实 DSH 新会话测试证据；不能代测，缺证据标 PARTIAL"
  - "AC-11 不影响既有 Skills、知识库、他端工作区和 main"
  - "AC-12 脱敏交付、回滚说明、剩余缺口与冻结建议"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-P12-D
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T03:19:21+08:00"
artifact_sha: ff0815db0edb4b2b473a03493ea7024c57ab46a1
receipt_sha: da38ea592431c4b5e675fd2e82e3d3fbb1ba5634
remote_head_sha: 7a0fa4d1e4195dd76055dca691a49a9b0141903f
head_sha: ff0815db0edb4b2b473a03493ea7024c57ab46a1
updated_at: "2026-11-29T00:27:01+08:00"
---




# AH-P12-D · 豆包常驻指令升级及兼容性收尾

## 目标与授权
用户授权本任务独立分支交付及必要的本机豆包常驻规则增量修改，不授权其他任务、其他仓库上传、主分支合并、软件安装、系统配置更改或后台轮询。A/B 均已 ACCEPTED/PARTIAL，固定批准基线为 534a9a024360ebd6c9bf5dc6e8651ca65d46270c。本任务只做必要收尾，默认不新增 Skill，不重构协作系统。

## 1. 环境与指令审计
先定位实际豆包宿主、常驻指令加载方式（AGENTS.md、全局指令或等价机制，以实测为准）、已有 AI-Hub 规则、共享脚本与适配层，检查工作区、远端及权限。备份实际生效的配置，保留原规则，避免重复或冲突。若宿主没有可持久化常驻指令机制，报告 BLOCKED 或 PARTIAL，不能创建一个未经证明会加载的 AGENTS.md 便声称成功。仅修改自身配置与明确授权的仓库路径；不改 DSH AGENTS.md，不覆盖他端工作区。

## 2. 常驻规则
在实际生效的常驻指令中增量加入简短规则，不复制整套协议：
- 用户给出 AI-Hub 任务 ID 或明确跨端协作任务时，自动定位 task/<id>，读取批准协议、TASK.md、REVIEW.md 与必要固定引用。无明确任务时不把普通对话升级为协作任务。
- 校验 issuer/executor/claimed_by、状态、依赖、版本、范围，优先复用现有 Skills/脚本。
- 已授权 CHECKPOINT 任务的远程领取、成果提交、标准回执、状态索引与远程回读均属于交付，不等用户再次提醒。
- 只返回任务 ID、结果、SHA、成果链接及必要阻塞；不得自标 ACCEPTED。无授权或门禁失败则本地保留、报告真实状态。
- 普通任务与 NONE 不上传；公开仓禁止私人资产、完整指令、凭据、会话和敏感日志；高风险系统操作须专项授权。
- 不改 main、不自动合并、不强推、不清理他端改动；按需加载协议而非每次加载全文。
验证全新豆包会话真实加载且能凭任务 ID 触发；只检查文件存在或热重载不足以通过。

## 3. PowerShell 兼容
复现 DSH 报告中 taskctl.ps1 无 BOM 在 Windows PowerShell 5.1 的解析故障。检查本任务涉及的共享/豆包中文 PowerShell 脚本，最小范围统一 UTF-8 BOM，避免无关格式改动；保留功能、记录前后哈希及语义 diff，更新必要 provenance。实际运行 5.1 与已有 7 的回归；无 7 则标未覆盖，不安装。保留数组参数调用与退出码语义。不改 DSH 已安装原件，不复制 history-scan 实现。对版本变化更新镜像说明与实际有权限的权威副本，保留旧版本和回滚依据；若权威副本更新超出授权，报告待批准。

## 4. 领取与并发收尾
复用 taskctl 与 checkpoint-sync。领取前 fetch + ls-remote 核对实际远端 SHA 和本地基线，读取对应任务状态；本地跟踪引用不等于实时远端。领取记录提交、通过门禁非强制推送、再次 ls-remote 及固定 SHA 回读确认 claimed_by/CLAIMED 后方可 RUNNING。必要时在共享脚本或已有编排层做最小修复；避免新增锁服务。
在隔离裸仓和两个 clone 中从完全相同的 PENDING 基线、executor:any 开始，两边先各自成功产生本地领取记录，再竞争同一个 ref；只允许胜方经确认执行，败方 non-fast-forward 停止且零实际执行（用独立标记证明）。记录真实命令、退出码、前后 ref 与标记。不得把先后读取已 CLAIMED 的测试冒充真正竞争。

## 5. 剩余负面测试与 DSH 验证
用独立模拟普通非协作任务确认不上传（前后 refs 对比）；NONE 同样不写远端。分别构造虚假敏感内容与 fetch/push URL 不一致，验证拒绝且远端不变；不可用真实凭据。回归现有状态机、三 SHA、任务发现、反馈、dry-run、角色、白名单、历史扫描。保留旧测试，不虚报覆盖。
DSH AC-02 必须在真正新 DSH 会话验证其实际加载与触发（用户或 DSH 自身执行）；豆包仅提供最小测试指令和证据要求，不修改 DSH 私人配置、不假冒 DSH。无独立证据标 PARTIAL 并给出下一步，不阻塞本任务其他独立测试。DSH 普通任务与 URL 门禁若无法直接实测，也标明平台覆盖边界。

## 6. 交付与冻结
仅在现有 CHECKPOINT 条件满足时推送本分支，领取及成果均须回读。复用 precheck、history-scan、唯一授权 push URL、fetch/push 一致性、公开可见性与白名单门禁。成果→回执→任务状态与索引→推送→实际远端观测及回读。三 SHA 分离，不自引用。公开仓只提交脱敏报告、规则摘要、最小脚本改动及测试证据；不得上传完整私人指令、本地敏感路径和私人知识。新增独立 Skill 默认 0。
逐项记录 AC 的 PASS/PARTIAL/FAIL/BLOCKED、命令/退出码/证据、变更文件、备份及回滚、未覆盖范围、固定 SHA。完成置 SUBMITTED，等上游审查；不自行冻结为全面生产验收、不合并 main。仅建议停止功能扩建，后续按真实任务发现的问题维护。

## 验收矩阵
- AC-01：定位豆包实际常驻指令机制，备份且保留原规则。
- AC-02：真实全新豆包会话仅凭任务 ID 触发协作规则。
- AC-03：已授权协作任务自动提交回执和成果并远端回读。
- AC-04：普通任务与 NONE 模式无远端写入。
- AC-05：共享中文 PowerShell 脚本编码兼容，5.1 与 7 实测或明确未覆盖。
- AC-06：领取前实际远端 SHA 核验，领取推送并回读后才开工。
- AC-07：双 clone 同一 PENDING 基线均本地领取成功后竞争推送，败方零执行。
- AC-08：敏感内容与 fetch/push URL 不一致分别被拒。
- AC-09：三 SHA、固定版本、任务发现与反馈回归。
- AC-10：真实 DSH 新会话测试证据；不能代测，缺证据标 PARTIAL。
- AC-11：不影响既有 Skills、知识库、他端工作区和 main。
- AC-12：脱敏交付、回滚说明、剩余缺口与冻结建议。

## 状态记录
| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 发布 | PENDING | chatgpt | 用户授权 |
| 2026-11-28 03:19 | CLAIMED | doubao |  |
| 2026-11-28 03:19 | RUNNING | doubao |  |
| 2026-11-28 04:06 | SUBMITTED | doubao |  |

## R1 上游独立审查
ACCEPTED / PARTIAL，详见 REVIEW.md。保留原回执。
