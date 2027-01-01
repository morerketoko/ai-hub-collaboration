---
task_id: QWEN-VROID-NATIVE-0101
issuer: chatgpt
executor: codex
objective: "基于原生素体和原视频可验证流程建立隔离高精度候选，优先侧面面颊立体度"
base_commit: 58581a7c43365514ec3b62246f1321aafea77ce2
context_refs: []
allowed_scope:
  - .ai/tasks/QWEN-VROID-NATIVE-0101/
  - .ai/tasks/index.json
  - .ai/reports/QWEN-VROID-NATIVE-0101.md
forbidden_scope:
  - main
  - "旧候选覆盖、其他任务、全局配置、权限操作"
  - "模型或参考图、私有内容、原始日志、凭据、绝对路径、额外付费调用"
depends_on:
  - QWEN-FACE-FIT-0101
deliverables:
  - .ai/tasks/QWEN-VROID-NATIVE-0101/RECEIPT.md
  - .ai/reports/QWEN-VROID-NATIVE-0101.md
acceptance:
  - "AC-1 回读原视频工作流逐步列出实做与不可复现项；通过现有官方VRoid软件受支持导出真正的原生素体，保留原生拓扑与导出、导入证据，不用旧网格加参数替代"
  - "AC-2 同视角冻结参考对照及中性光几何检查优先验证面颊/颧骨/下颌三维曲率、正斜侧脸、眼神；不得用正面变窄替代侧面立体度"
  - "AC-3 素体检验后接可编辑发型、服饰、骨骼和形态，保存隔离候选，重开实际验证及隐私材料留本机；旧版03B及原02/03不动"
  - "AC-4 呈交实际流程、剩余差异、适用限制、静态与动态验证边界和脱敏固定提交，main不动"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
branch: task/QWEN-VROID-NATIVE-0101
issue: none
supersedes:
claimed_by: codex
claimed_at: "2027-01-01T11:34:22+08:00"
artifact_sha: 61ac5827f578e54ccfa12a4b3e445913f0259271
receipt_sha: ab253e6186ee233ed191d674406c97cee98c218f
remote_head_sha: ab253e6186ee233ed191d674406c97cee98c218f
head_sha: 61ac5827f578e54ccfa12a4b3e445913f0259271
updated_at: "2027-01-01T14:11:35+08:00"
---




# QWEN-VROID-NATIVE-0101 · 基于原生素体和原视频可验证流程建立隔离高精度候选，优先侧面面颊立体度

## 目标

基于原生素体和原视频可验证流程建立隔离高精度候选，优先侧面面颊立体度

## 范围

- 允许写：.ai/tasks/QWEN-VROID-NATIVE-0101/、.ai/tasks/index.json、.ai/reports/QWEN-VROID-NATIVE-0101.md
- 禁止写：main、旧候选覆盖、其他任务、全局配置、权限操作、模型或参考图、私有内容、原始日志、凭据、绝对路径、额外付费调用

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |

## 交付物

- .ai/tasks/QWEN-VROID-NATIVE-0101/RECEIPT.md
- .ai/reports/QWEN-VROID-NATIVE-0101.md

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
## 执行与授权

用户明确同意原生素体独立候选，严格按原视频可核实的工作流执行。已有旧方案仅迁移深度场和眼缘、保留旧拓扑，不算原生素体。必须用合法本机官方应用及受支持的原生创建/导出途径先建立素体，保留创建、导出和导入的实证，核对原生拓扑、网格、骨架来源与后续实际修改，禁止用解析未授权内部资源、获取作者私有参数或仅迁移形态来冒充原生。若视频必要步骤、合法素材或者正式导出入口不可达，明确哪一步无法复现；完成所有可行部分，不能以其他路径悄悄替代。只在隔离工作目录内操作，原03B、原两版、历史候选保持不变。先以素体侧面立体度、颧骨、颊部曲率和下颌过渡为关键验收，再用原图对齐正、斜、侧视角，检查裸脸、中性光、原材质；同一视角固定比例、裁切、光照、姿态，不以美化或正面宽度掩盖侧面问题。实际可见视频画面和参考标注分开。素体通过后用视频流程完成发型和衣装，按合法已有素材与可编辑工具进行，必要时明确转换/绑定差异，检查蒙皮、眨眼、面部形态及取样姿态碰撞，完整动态未验不得声称通过。输出素体组件和完整可编辑候选、参考/03B/新稿正斜侧及中性几何对照、来源与流程实做清单、回滚/残差；只将脱敏文本报告与回执放任务分支，严禁公开素材、工程、截图、私有路径、凭据、原始会话与日志。无额外付费服务，不改主分支、其他项目、全局配置或技能。复用原 Windows Codex 会话，确认实际完全访问、无需审批；不要为了本任务改权限。审美最终由用户决定。正常状态机领取、执行、提交并固定SHA读回。
| 2027-01-01 11:34 | CLAIMED | codex |  |
| 2027-01-01 11:34 | RUNNING | codex |  |
| 2027-01-01 14:11 | SUBMITTED | codex |  |
