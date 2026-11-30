---
task_id: AH-DEP-01
issuer: chatgpt
executor: dsh
objective: "修复现有 taskctl 对独立远端任务分支的依赖校验与全局只读任务发现，消除陈旧快照导致的 E_DEP"
base_commit: fc0378f6a4bc710e9341f08b84e9a370831096f5
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/adapters/shared/taskctl.ps1"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/1e91c46ba7c89fa56b719cad19079243c357be5f/.ai/tasks/AH-DB-ROUTE-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/c73242dc605d8ecc610bcd297d7ee9f3bde7ae5b/.ai/evidence/kl-init-01-validation.log"
allowed_scope:
  - adapters/shared/taskctl.ps1
  - adapters/shared/tests/validate-remote-deps.ps1
  - .ai/tasks/AH-DEP-01/
  - .ai/tasks/index.json
  - .ai/reports/AH-DEP-01.md
  - .ai/evidence/ah-dep-01-validation.log
forbidden_scope:
  - main
  - "其他任务分支写入、改动已批准协议或降低现有门禁、生产安装或全局部署、新服务/定时器、私人资料与凭据、额外付费 API"
depends_on:
  - AH-P12-A
deliverables:
  - adapters/shared/taskctl.ps1
  - adapters/shared/tests/validate-remote-deps.ps1
  - .ai/reports/AH-DEP-01.md
  - .ai/evidence/ah-dep-01-validation.log
  - .ai/tasks/AH-DEP-01/RECEIPT.md
acceptance:
  - "AC-1 CHECKPOINT start 依据唯一批准远端独立 task/<dep> 最新固定提交核验 ACCEPTED、任务ID、成果SHA存在且祖先关系正确；陈旧本地副本不阻塞合法依赖，远端缺失/未知/非终态/不匹配 fail-closed"
  - "AC-2 保持 NONE 现有本地语义、角色及领取人校验、领取回读、dry-run 无写入、非快进即停；不覆盖任何依赖 TASK 或工作区"
  - "AC-3 复用现有 remote/index 能力，提供一次只读全局任务状态摘要（远端各自 TASK，固定头与时间、legacy或未知显式标记）；不把任意单分支 index 当全局、不新增数据库或服务"
  - "AC-4 真实隔离裸仓/多分支夹具覆盖缺失本地依赖但远端ACCEPTED、陈旧本地状态、远端未验收或缺失、错误SHA/脏工作区，以及正常旧语义；运行原回归及新增最小断言"
  - "AC-5 只推本任务授权工程文件，保持生产未变，预检/历史扫描/远端回读、三SHA与标准回执"
sync_mode: CHECKPOINT
status: CHANGES_REQUESTED
result: PARTIAL
branch: task/AH-DEP-01
issue: none
claimed_by: dsh
claimed_at: "2026-11-30T23:13:22+08:00"
artifact_sha: 493b8f33de977d42027ba0d77275bdcfe27080f1
receipt_sha: 199529f26a93be02218369f56fb4f8b29b968bd2
head_sha: 493b8f33de977d42027ba0d77275bdcfe27080f1
updated_at: "2026-12-01T01:07:10+08:00"
---



# 实际问题与最小修复
本轮枚举32个既有任务分支，发现 taskctl start 在共享基线约470行依赖仅查当前工作树 TASK.md。AH-DB-ROUTE-01 因其他分支已批准、当前工作树无文件或旧状态而 E_DEP；KL-INIT-01 亦曾发生，临时物化依赖根是现有缓解手段而非生产长期方案。先复核本机实际 taskctl 版本/批准 SHA，若已有等价修复仅交证据，不重复开发。否则以固定基线在独立工作树做最小补丁；优先已有 remote 枚举、git fetch/固定 ref 读取，不 checkout/合并他端分支，不写依赖 TASK，不新增基础设施。远端不可核实时拒绝 start，不用陈旧状态降级。批准远端身份、唯一 URL、fetch=push、现有授权与角色边界均保留；拒绝未通过的依赖，不能靠伪造物化目录。现有 index 仍为分支内快照；全局摘要只读，以远端真实分支为准（历史任务无 TASK 时标 legacy 而非猜状态）。输出一次真实远端摘要可脱敏为任务ID/状态/固定SHA；不包含任何私人数据。
本任务仅授权候选补丁、隔离测试及脱敏 CHECKPOINT；不部署到其他端，不改共享协议正式版本，不自行发布/合并。上游审查后再决定部署。只做必要测试，完成即停止；无额外付费。上游API精确发布，未运行本机门禁，执行端仍须完整门禁。

## R1 新增现场回归证据（AH-DB-ROUTE-01 已验收）
固定日志：https://github.com/morerketoko/ai-hub-collaboration/blob/b8e3c744ac37b8602356b46cc9f64cf3d674cf9c/.ai/evidence/ah-db-route-01-validation.log 。E03 另证实行内 YAML 数组 depends_on 被现有 taskctl 写回为单字符串（把多个 ID 当作一个），块列表可用；X 节证实本地 index 整表重写会引入分支陈旧状态。纳入既有 AC-2/3/4 的最小回归：解析/写回合法行内数组与块列表均保持独立 ID，不把合法列表串成单值；错误格式明确拒绝；全局只读摘要不覆盖既有索引。顺带确认 v1.2 head_sha 兼容别名仍等于 artifact_sha，不把 remote_head_sha 写入别名（仅在复用现有相关写回逻辑时修复，非新增功能）。沿用原任务范围、预算与门禁，不新增任务或生产部署。
| 2026-11-30 23:13 | CLAIMED | dsh | DSH claim: HEAD==origin/task/AH-DEP-01 8ee5a5a |
| 2026-11-30 23:17 | RUNNING | dsh | DSH start: claimed, local dep AH-P12-A ACCEPTED, begin remote-dep verification patch |
| 2026-12-01 00:44 | SUBMITTED | dsh |  |
| 2026-12-01 01:07 | CHANGES_REQUESTED | chatgpt | 见 REVIEW.md |
