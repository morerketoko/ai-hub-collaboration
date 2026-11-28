---
task_id: KA-VL-01
issuer: chatgpt
executor: doubao
objective: "单篇研究材料私有交付、只读查重与隔离导入预览；生产写入待安全门禁"
base_commit: d1422157024511d37bad21cbdd633a2d6e0f4a4d
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - .ai/tasks/KA-P20-01/REVIEW.md
allowed_scope:
  - .ai/tasks/KA-VL-01/
  - .ai/reports/KA-VL-01.md
  - .ai/evidence/ka-vl-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "真实 Vault 写入、批准代签、生产 hook/调度、白名单扩大、自动追加、真实知识镜像推送"
  - "公开仓私人内容、真实文件路径、私有原始日志、凭据"
depends_on: []
deliverables:
  - .ai/tasks/KA-VL-01/RECEIPT.md
  - .ai/reports/KA-VL-01.md
  - .ai/evidence/ka-vl-01-validation.log
acceptance:
  - "AC-01 固定私有分支及草案 SHA 回读，内容字节哈希确认"
  - "AC-02 实际 Skills 复用、真实库只读查重及候选格式/路径合规"
  - "AC-03 隔离目录/合成 Vault 试验，无真实写入，无生产锚、调度"
  - "AC-04 真实入库门禁检查、单篇 owner 审批申请，未批准则 BLOCKED"
  - "AC-05 固定 SHA、脱敏报告、回执与远端回读"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KA-VL-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T16:07:19+08:00"
artifact_sha: 707869e7abb9dc66fe4d098883bb58a17ebf005c
receipt_sha: dcf0a8307d27d7b91611f701c9313b0b77742bbe
remote_head_sha: dcf0a8307d27d7b91611f701c9313b0b77742bbe
head_sha: 707869e7abb9dc66fe4d098883bb58a17ebf005c
updated_at: "2026-11-28T16:52:28+08:00"
---



# 单篇研究交付 · 受控试运行准备
用户明确授权推进知识研究入库试运行、复用现有 Skills、远端任务交付；不得绕过安全门禁或擅自启用生产调度。公共任务只包含脱敏工程信息。
## 固定输入
私有 repo morerketoko/knowledge-atlas（先验证 private、身份、唯一正确 fetch/push URL）；独立 task/KA-VL-01 的固定草案提交 a161a69abefd36b892e4a28934d3f9bac30f4aaf、blob 275e72fa686b53486907c90ae8b2ebe3b84696e6，changes/inbox/KA-VL-01.draft.md。现有 importer 仅扫描 *.json，该 .md 草案刻意不可执行、未签名；不改草案原文，不转换为可执行请求或上传私人内容到公共仓。私有基线 9133126ab9a176016f128d5162501d1226b1f12f。R2 审查 d1422157024511d37bad21cbdd633a2d6e0f4a4d，KA-P20-01 尚 CHANGES_REQUESTED，真实入库强依赖其安全复审及 owner 专项批准；本任务只做独立准备，不要求该依赖先通过才领取。不要抢占原任务或用旧代码做真实写盘。
## 执行
1. 按 v1.2 CHECKPOINT 领取、提交推送、固定 SHA 回读 claimed_by 后才 RUNNING。先读当前 AGENTS、变更区规则、任务回执、Skills Registry AH-SR-02 固定 5fccfba00d679ec0d019131f2718e710b3645c58（inventory）及实际本地 github-checkpoint-sync、obsidian-markdown、video-note-exporter。仅复用现有能力；不安装、不新增重复 Skill。豆包为唯一执行端；不唤醒 DSH，不重复上游学术研究。
2. 在独立工作区 fetch 固定私有 SHA，验证草案 blob/UTF-8 SHA256、内容大小、来源证据边界；不把 AI 观点当用户掌握、不编造视频字幕/时间戳。保持原草案，必要排版调整仅在本地另存预览，说明差异及哈希。按已批准白名单和实际 Skills 只读查询重复标题、来源、主题，拟定唯一目标路径；真实文件名/路径/内容及哈希细节只在本地或私有专项审批材料，公开仅脱敏状态。现行策略仅允许视频笔记根；若主题研究草案不适用该目录，报告冲突、停止，不扩大白名单或错误分类。
3. 若具备明确隔离条件，在独立合成 Vault/临时仓使用现有导入器测试副本和合成授权（不得用真实库、生产信任锚或真实审批；不得把真实研究草案自动导入真实库），验证单篇 create、字节一致、重复零写、目标已存在/拒绝无写、父目录置换拒绝；仅测试能够安全验证的项，R2 未修的路径不得宣称通过。可使用非敏感完全合成同结构数据，真实草案只读预览。真实写入零，原库/插件/现行规则/生产配置不改；禁止 auto append、真实全量导出或镜像推送，禁止 break-stale-lock。真实私有远端仅 fetch/回读，无私有分支新写权限。
4. 提交下一阶段单篇申请：拟定目标、内容 SHA256、change_id、固定实现与草案 SHA、现有规则的受控例外、owner 仓外信任锚与签名、独占人工窗口、写前/后验证、失败停止、无覆盖、无自动追加/调度、无自动导出/推送、回滚由 owner 确认。私人申请留本地，公共报告只写脱敏摘要；后续必须由用户确认确切目标及哈希并自行控制签名，且 R2 修订通过后另行授权。若无批准则 BLOCKED，不生成假授权。不能以合成证据替代真实验收。
5. 回执区分只读/合成/实际写入三类，列命令（脱敏）、退出码、哈希与门禁状态，报告新增/更新/跳过（真实库均应为零），固定提交与回读。提交公共任务独立分支，不碰 main，不强推，不覆盖其他任务。结束 SUBMITTED，结果 PARTIAL/BLOCKED（真实链路未通过不能 PASS），等待上游复审。只允许本任务 public CHECKPOINT；私有草案已由上游发布，不再推送真实内容。
| 2026-11-28 16:07 | CLAIMED | doubao |  |
| 2026-11-28 16:07 | RUNNING | doubao |  |
| 2026-11-28 16:14 | SUBMITTED | doubao |  |
| 上游复审 | ACCEPTED | chatgpt | REVIEW.md；PARTIAL，真实写入仍禁止 |
