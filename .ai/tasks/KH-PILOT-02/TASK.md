---
task_id: KH-PILOT-02
issuer: chatgpt
executor: doubao
objective: "全新会话仅凭任务 ID 只读领取上游实际发布的合成知识包"
base_commit: cdd3a1c0df5bb35bf1c709b4cbc77cf6071a73ff
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/cdd3a1c0df5bb35bf1c709b4cbc77cf6071a73ff/.ai/tasks/KH-SETUP-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/67ce6a5811000f18b0db05395295675c735ded86/.ai/tasks/KH-PILOT-01/REVIEW.md"
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - .ai/tasks/KH-PILOT-02/PUBLISH-RECORD.json
allowed_scope:
  - .ai/tasks/KH-PILOT-02/
  - .ai/tasks/index.json
  - .ai/reports/KH-PILOT-02.md
forbidden_scope:
  - "既有 main、其他任务分支、任何 Vault 或 Knowledge Garden 写入、私有仓写入、真实知识上传、反向导入、扩大权限、自动调度"
depends_on:
  - KH-SETUP-01
deliverables:
  - .ai/tasks/KH-PILOT-02/RECEIPT.md
acceptance:
  - "全新真实豆包会话仅凭任务 ID 定位本任务与固定记录，无需用户提供正文或路径"
  - "实际私有仓分支头与固定 commit 一致，正文1183字节及信封1269字节的完整SHA256核对一致"
  - "只读领取成功退出0，不写入任何知识库；简短脱敏回执可回读"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KH-PILOT-02
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T20:29:30+08:00"
artifact_sha: 08a758e29f463834b3b28316c1fa05a1a1d7eee5
receipt_sha: 05fe11c8d07373c86beea1fefeeed5faa6b851d9
remote_head_sha: 8eda5c86d6dd70b8884d9e1c607bdf3a6477c022
head_sha: 08a758e29f463834b3b28316c1fa05a1a1d7eee5
updated_at: "2026-11-28T20:34:33+08:00"
---




# KH-PILOT-02 · 最后一轮合成传输测试

用户默认授权下，上游已通过 GitHub 连接器实际发布 SYN-CH-02 至新独立 private 仓，实际固定 commit 3e1fe0eac9fec28d7d79f60b58939fefc3e54306，两文件的字节与 SHA256 已独立回读核对。仅为合成数据；不是私人学习包。依据 KH-SETUP-01 最新正式审查，使用新仓唯一干净初始基线而非 orphan；仅该任务合成包，无 Atlas 历史、未改 main。上游用 API 完成确切仓库/权限/路径/内容/一提交 diff/固定字节检查；未运行本机 PowerShell 门禁，不冒充已通过。执行端自身 CHECKPOINT 的原生门禁按现行协议运行。

用户在全新会话仅发送任务 ID 或「领取并执行 KH-PILOT-02」。执行端按常驻协作规范发现远端 TASK，核对固定分支与依赖，领取并回读确认。不要要求用户手工提供文件，不重跑旧试验，不开发新工具。

使用已验收的 KH-PILOT-01 只读工具（本任务继承其源码），在任务分支工作副本运行：
pwsh .ai/tasks/KH-PILOT-01/tools/kh-read.ps1 -TaskId KH-PILOT-02 -Record .ai/tasks/KH-PILOT-02/PUBLISH-RECORD.json
默认新临时目录，不传任意 OutDir/Now。先核实记录来自上游固定发布版本及私有仓实际分支头等于记录 commit；不符即停。读取后 ALLOW/OK、exit 0 且记录两文件字节/完整 SHA256 均一致才通过。不执行包内容、不改任何真实笔记或 KG。合成记录可公开，其他私有资产不得公开。

提交一份简短回执，包括是否确为新会话、实际命令、退出码、固定合成包 SHA、字节核验结果、是否写入 Vault、未完成项；按协议同步并回读。仅本任务公开分支允许脱敏回执，不写私有仓。完成后停止，不追加测试。上游独立查收后结束合成传输建设，再按实际批准的私有通道处理真实学习包。
| 2026-11-28 20:29 | CLAIMED | doubao |  |
| 2026-11-28 20:30 | RUNNING | doubao |  |
| 2026-11-28 20:32 | SUBMITTED | doubao |  |

## R1 上游验收
ACCEPTED / PARTIAL，跨端只读传输已可用；新会话与真实入库仍未验证，停止原任务返工，详见 REVIEW.md。
| 2026-11-28T20:34:33+08:00 | ACCEPTED | chatgpt | 传输阶段通过 |
