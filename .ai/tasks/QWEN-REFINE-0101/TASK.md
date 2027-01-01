---
task_id: QWEN-REFINE-0101
issuer: chatgpt
executor: codex
objective: "在原生D稿基础上持续精修千问参考还原，保留独立候选与验证证据"
base_commit: 6c8e8f23fe482f8301dcc04b4923a725d53979a3
context_refs: []
allowed_scope:
  - .ai/tasks/QWEN-REFINE-0101/
  - .ai/tasks/index.json
  - .ai/reports/QWEN-REFINE-0101.md
forbidden_scope:
  - main
  - "覆盖D及旧版、修改原生来源、其他任务或全局设置"
  - "公开模型、参考图、私有内容、绝对路径、凭据、额外付费"
depends_on:
  - QWEN-VROID-NATIVE-0101
deliverables:
  - .ai/tasks/QWEN-REFINE-0101/RECEIPT.md
  - .ai/reports/QWEN-REFINE-0101.md
acceptance:
  - "AC-1 固定原D稿及原始VRM来源，先分析参考比例、眼白/虹膜/眼尾、下颌和鼻唇，保留真实侧颊曲面和原生骨骼；以匹配姿态固定相机灯光及像素/轮廓比对，多角度同时优化，不以单角度或数值掩盖观感。"
  - "AC-2 发型重塑优先刘海薄层和发缝、贴合头皮曲线、侧面鬓发和后侧编发松紧/卷束；实际可编辑几何及材质分层，保留衣帽配饰并排查接触，按视频可见流程区分实做与不可复现。"
  - "AC-3 持续模式如原会话支持则设置明确目标，按候选→实渲→对照→回归迭代；避免无收益循环，最多先进行至北京时间20:00，完成条件或阻塞即停，若两连续迭代无实质改进则保留最佳候选并报告。"
  - "AC-4 独立候选、可回滚、静态/闭眼/局部姿态及蒙皮检查，完整动态未测如实标注；交付实际文件、参考旧新图、剩余误差和脱敏固定回执，main不动。"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
branch: task/QWEN-REFINE-0101
issue: none
supersedes:
claimed_by: codex
claimed_at: "2027-01-01T14:25:09+08:00"
artifact_sha: b3dd3311e26ef5b2c2cceed5182093dc71fadde1
receipt_sha: 55df862432c0b2c52e560efcde1bfa0f932c89a2
remote_head_sha: 55df862432c0b2c52e560efcde1bfa0f932c89a2
head_sha: b3dd3311e26ef5b2c2cceed5182093dc71fadde1
updated_at: "2027-01-01T20:16:33+08:00"
---




# QWEN-REFINE-0101 · 在原生D稿基础上持续精修千问参考还原，保留独立候选与验证证据

## 目标

在原生D稿基础上持续精修千问参考还原，保留独立候选与验证证据

## 范围

- 允许写：.ai/tasks/QWEN-REFINE-0101/、.ai/tasks/index.json、.ai/reports/QWEN-REFINE-0101.md
- 禁止写：main、覆盖D及旧版、修改原生来源、其他任务或全局设置、公开模型、参考图、私有内容、绝对路径、凭据、额外付费

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |

## 交付物

- .ai/tasks/QWEN-REFINE-0101/RECEIPT.md
- .ai/reports/QWEN-REFINE-0101.md

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2027-01-01 14:25 | CLAIMED | codex |  |
| 2027-01-01 14:25 | RUNNING | codex |  |
| 2027-01-01 20:16 | SUBMITTED | codex |  |
