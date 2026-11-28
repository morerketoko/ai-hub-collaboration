---
task_id: KH-SETUP-01
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: fe5d0b63305d4495fb7883ae416aa6a0de491b51
receipt_sha: e209bb3368fe7c13a23bb1936e2f10ed01a15857
revision: R1
---
# KH-SETUP-01 独立验收

实际审查头 8745ee395393a3413e2fde294383f82669b2f12d，发布到交付4个提交，5个变更路径均在任务允许范围内；成果、回执和审查头祖先关系成立，固定回执 blob 3e910498a2f7fb65d2327b82be8250e84ac03898 一致。独立确认 morerketoko/knowledge-handoff（repo ID 1475537066）为 private，现有上游连接器有 pull/push，main 固定 25f0139526b94e0bd9b4fc548ddde6d2a8f8f327、无父提交、仅 README.md 与 AGENTS.md。两份文件已实际读取，无真实知识资产；原有两仓 main 未变。原生 Windows 门禁为执行端日志，未上游复跑。

AC-1 PASS：实际仓库与干净基线及上游访问确认。AC-2 PASS：仅通用说明，未复制原库历史。AC-3 PARTIAL：规则文本与任务批准的干净基线方式矛盾，另有外部公开记录涉及真实哈希的表述不清；无需重开初始化任务。阶段 ACCEPTED/PARTIAL，原自报 PASS 保留。

## 纠正实施口径，不增加工程
原 KH-SETUP-01 TASK 与 KH-PILOT-01 R2 指定从独立新仓干净初始 commit 建 task 分支，执行端新写 README/AGENTS 却仍要求每任务 orphan，且连接器无法创建无父提交。按用户既定易用优先和本次建仓授权，确认原任务已批准的干净基线方式优先；仅新交付仓的后续合成任务 KH-PILOT-02 可从上述唯一初始提交派生，新增范围只限 packages/kh-pilot-02/。这不是原库历史或镜像的例外，不修改任何 main 或现有配置，不放宽内容检查、可见性、权限及任务授权。该具体修订须在后续任务记录内明示；不得伪称现有 AGENTS 文本已修改。真实交付时再依据实际批准规则处理，公开面只保留无语义任务 ID，所有真实正文、文件名、哈希和信封均留私有侧。不得依此审查启用反向导入、真实 Vault 写入或上传真实包。

协议 v1.2 原生 git CHECKPOINT 的 precheck/history-scan 等硬条件不变。连接器发布若采用 Git Data API 直接建立引用（不是本地 git push），应逐项核实明确授权、仓库、干净基线、精确允许路径、内容检查、完整新增历史和回读；记录未运行原生 PowerShell，不将哈希等同原生检查。如实际适用规则仍要求原生检查，必须取得证据后才推进。优先最短可用合成验证，不再要求通用入库系统或全面测试。
