---
task_id: AH-P13-B
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 32ce826b7382aabbe797e0fef8d0be8ef964070d
receipt_sha: ea6ce33ee4b9ac1003c773dc6f3da63f2cddece7
---
# 上游独立审查
固定审查 HEAD 85a6746b4a7690be9489574cc6203ed81c681b4f。已读取实际远端报告、提案、回执、证据及发布到交付 Git Diff；未独立访问本机或复跑。接受工程经验作为候选，不批准合并共享 memory 或分发技能。

AC-1 PARTIAL：10 个 memory 分册审计，历史聊天无批准入口，零读取；该限制属预期安全边界，不要求绕过。AC-2 PARTIAL：12 条经验完整，但多处仅短 SHA，E2/E2+ 不等于独立复跑；DW-03 原子 replace 不解决 no-clobber/CAS 竞争，DW-09 不宜宣称 P12-D 已有正式上游 PASS；DW-07/08 仅安全设计候选，生产未批准。AC-3 PASS（提案层）：按分册增量且未创建第二真源；未核本机原分册实际去重。AC-4 PARTIAL：迁移是声明级，checkpoint 仍有 PowerShell/脚本依赖，不能称零依赖；video-note-exporter 冲突待裁定。AC-5 PASS（模板及历史案例层，非真实接手）：不得以历史案例推定实际恢复。AC-6 FAIL：远端祖先 f891f2aeeb3b05332418eaf3c7316d0930740073 的提案含2行未经脱敏的绝对路径；后续提交脱敏并不清除历史，history-scan 的 PASS 不充分。AC-7 PARTIAL：远端实际六文件均在范围，main 未变，三 SHA 有记录；未见独立 RUNNING 状态提交（claim 后直接成果），回执部分必填结构缺失，需补齐并明确状态转换证据，不伪造历史。合计 2 PASS / 4 PARTIAL / 1 FAIL。

## R1 必须修订
1. 安全优先：暂停新增包含个人路径的公开交付；报告泄露范围与涉及 commit/blob、是否含凭据（不回显值或原路径），复核所有新增提交及当前文件；本轮不得强推、删除分支、改可见性或重写历史。原公开历史已存在，另需 owner 决策；追加脱敏文件不能宣称消除历史。提供独立脱敏修订成果，原始证据留本机，扫描所有待推历史并人工复查，必要时仅本地报告阻塞。不要把既有历史违规当作可忽略。
2. 对经验补充完整公开 SHA、证据等级、适用版本和失效条件；修正上述误导性结论。现有历史聊天访问边界不变，不扩大读取。
3. 对照 v1.2 修正回执、任务状态与分支局部索引；保留原提交，不伪造 RUNNING、同步或历史扫描。重新提交时 result PARTIAL，除非所有条目真实满足；远端回读后报告三 SHA。
4. 不直接写共享记忆、注册表、生产配置，不安装、不重复付费 API 测试；等待上游汇总及用户批准历史风险处置。
