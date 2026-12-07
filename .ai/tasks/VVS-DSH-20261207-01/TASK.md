---
task_id: VVS-DSH-20261207-01
issuer: chatgpt
executor: dsh
planner: chatgpt
reviewer: chatgpt
objective: "把公开样片文案转成可复用分镜与字幕输入"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs: ["https://github.com/heygen-com/hyperframes/blob/main/docs/guides/with-codex.mdx"]
allowed_scope: [".ai/tasks/VVS-DSH-20261207-01/"]
forbidden_scope: ["main", "other branches", "credentials", "private content", "paid services"]
depends_on: []
deliverables: [".ai/tasks/VVS-DSH-20261207-01/RECEIPT.md"]
acceptance: ["公开原始研究核对","分镜与字幕数据可读且明确时间只是预估"]
sync_mode: CHECKPOINT
planning_mode: FIXED
status: PENDING
branch: task/VVS-DSH-20261207-01
issue: none
updated_at: "2026-12-07T13:55:06.985Z"
---

# VVS-DSH-20261207-01 · 把公开样片文案转成可复用分镜与字幕输入

只做公开脚本文案与数据，不改本机 HyperFrames 安装、不改 Codex 源工程。产出简体中文旁白、按句字幕/分镜 JSON（时长和字幕标为预估，真正音频对齐交给制作端）、实验数据和可核对引用。原始实验 1：5 分钟重读 81%、回忆练习 75%；1 周重读 42%、回忆练习 56%。来源：https://psychnet.wustl.edu/memory/wp-content/uploads/2018/04/Roediger-Karpicke-2006_PsychSci.pdf 。复用已有字幕/视频笔记能力；不抓私有笔记，不使用未经授权素材，不购买。Codex 不等待此端即可用上游脚本继续。

此为公开脱敏任务书，仅允许按现有 AI-Hub 流程向本分支快进写入任务回执。禁止公开私有素材、路径或密钥；不直接改 main。
