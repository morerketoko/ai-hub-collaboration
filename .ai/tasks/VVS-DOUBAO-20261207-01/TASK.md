---
task_id: VVS-DOUBAO-20261207-01
issuer: chatgpt
executor: doubao
planner: chatgpt
reviewer: chatgpt
objective: "复核 Windows 视频预览和无显卡生产可用性"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs: ["https://github.com/heygen-com/hyperframes/blob/main/docs/guides/with-codex.mdx"]
allowed_scope: [".ai/tasks/VVS-DOUBAO-20261207-01/"]
forbidden_scope: ["main", "other branches", "credentials", "private content", "paid services"]
depends_on: []
deliverables: [".ai/tasks/VVS-DOUBAO-20261207-01/RECEIPT.md"]
acceptance: ["区分官方声明与本机实测","真实播放与浏览器预览/Studio 易用性记录"]
sync_mode: CHECKPOINT
planning_mode: FIXED
status: PENDING
branch: task/VVS-DOUBAO-20261207-01
issue: none
updated_at: "2026-12-07T13:55:06.985Z"
---

# VVS-DOUBAO-20261207-01 · 复核 Windows 视频预览和无显卡生产可用性

只做独立可用性 QA，不安装或更改核心工程、Skills 或系统配置。先核查官方 Windows Studio 支持与账号前置，待 Codex 位于本机的 10 秒片、预览和成片可用时验证播放、预览、中文可读性及用户操作负担。只有实测标 PASS，待构建标等待，不伪造领取。无须用户登录、购买或手动剪辑。

此为公开脱敏任务书，仅允许按现有 AI-Hub 流程向本分支快进写入任务回执。禁止公开私有素材、路径或密钥；不直接改 main。
