---
task_id: QWEN-FACE-FIT-0101
issuer: chatgpt
executor: codex
objective: "基于用户参考与相同视角精修人物头脸发束并真实验收"
base_commit: b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82
context_refs: []
allowed_scope:
  - .ai/tasks/QWEN-FACE-FIT-0101/
  - .ai/tasks/index.json
  - .ai/reports/QWEN-FACE-FIT-0101.md
forbidden_scope:
  - main
  - "其他任务"
  - "模型或参考图、私有内容、原始日志、凭据、绝对路径、额外付费调用"
depends_on: []
deliverables:
  - .ai/tasks/QWEN-FACE-FIT-0101/RECEIPT.md
  - .ai/reports/QWEN-FACE-FIT-0101.md
acceptance:
  - "AC-1 原02/03和本地候选保留，正确使用用户参考及视频工作流，不伪造不可见细节"
  - "AC-2 冻结旧/新相同相机、裁切、姿态和光照，针对眼尾、双颊、眼睑、刘海厚薄、编发层次和卷度做逐处实渲检验，测量误差与视觉判断分列"
  - "AC-3 新候选单独存放，重开验证原骨骼权重与关键形态键，报告实际姿态碰撞检查与未验范围"
  - "AC-4 公开脱敏回执，明确旧轮为非正式本地候选，固定提交读回，main不变"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
branch: task/QWEN-FACE-FIT-0101
issue: none
supersedes:
claimed_by: codex
claimed_at: "2027-01-01T11:09:06+08:00"
artifact_sha: 3cbfe889473820a8605b62e19518dda15c0c23e6
receipt_sha: 6b32ce498ec40248cd78102c3542ea2b6aa86819
remote_head_sha: 6b32ce498ec40248cd78102c3542ea2b6aa86819
head_sha: 3cbfe889473820a8605b62e19518dda15c0c23e6
updated_at: "2027-01-01T11:20:14+08:00"
---




# QWEN-FACE-FIT-0101 · 基于用户参考与相同视角精修人物头脸发束并真实验收

## 目标

基于用户参考与相同视角精修人物头脸发束并真实验收

## 范围

- 允许写：.ai/tasks/QWEN-FACE-FIT-0101/、.ai/tasks/index.json、.ai/reports/QWEN-FACE-FIT-0101.md
- 禁止写：main、其他任务、模型或参考图、私有内容、原始日志、凭据、绝对路径、额外付费调用

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |

## 交付物

- .ai/tasks/QWEN-FACE-FIT-0101/RECEIPT.md
- .ai/reports/QWEN-FACE-FIT-0101.md

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
## 执行边界与阶段

既有 Windows Codex 原会话手动领取；实际权限仅在完全访问、无需逐项审批入口下继续。第一次本地候选已形成，不追认它为正式领取或验收。此正式任务仅要求在保留原始参考、历史版本与当前候选的前提下，针对已观察到的残余偏差做有限的一轮高精度局部修正和独立可核验对照交付。用户要求参考保真优先于美化：脸颊轮廓、上下眼睑开口和眼尾、刘海分缝与薄厚、鬓发遮挡、后发多层卷度与材质。以既有合规参考和实际视频工作流为依据，先用固定同视角对照定位残差，避免独立重对齐掩盖错误。只对有证据差距作局部修复；保留已通过的项。对未见参考的视角只评价合理性、碰撞和连续性。可合理多次试渲后选最好候选，不承诺百分百还原。真实候选与私有证据留本机，禁止公开原图、模型、截图、私有路径、聊天、凭据、原始日志、未经授权外部项目材料；仅同步脱敏文本报告与状态机回执。不得改 main、其他任务、全局配置、技能或权限，不新增付费外部调用。不擅自覆盖或删除旧工程。回执须明确真实检查与未验证项及剩余差距，禁止自称代表用户接受审美结果。
| 2027-01-01 11:09 | CLAIMED | codex |  |
| 2027-01-01 11:09 | RUNNING | codex |  |
| 2027-01-01 11:20 | SUBMITTED | codex |  |
