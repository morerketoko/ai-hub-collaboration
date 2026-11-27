---
task_id: AH-P12-A
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
head_sha: 84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6
---
# AH-P12-A-R1 — 上游正式审查与修订任务

审查基线：42228be6f54f4ad9efa9e776285d449e45e479d7
固定成果：https://github.com/morerketoko/ai-hub-collaboration/tree/84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6

执行端：doubao。R1 是原任务的修订轮次，不另建任务状态或独立 Skill。保留原有执行回执及历史。主体架构、复用方案及 14 项执行端测试证据认可，但未独立复跑。

## 必须修复
- R12-01 P0：claim/start/submit/review/accept/changes/block 验证 issuer、executor、claimed_by 与状态；逻辑角色校验不等于身份认证。accept/changes 传播 DryRun；所有 dry-run 无写入。负面测试覆盖错误角色、错误领取人、非法状态。
- R12-02 P0：区分 artifact_sha（成果）、receipt_sha（回执所在提交，由外部记录）、remote_head_sha（观测值）。验证对象存在、成果是交付分支历史中的祖先；禁止 SHA 自引用。submit 必须在状态更新前验证回执字段和 SHA，不仅检查存在。保留 head_sha 兼容映射，补缺失、伪造、非祖先和多次回执提交测试。
- R12-03 P1：用隔离 worktree/clone 验证两个执行者同时领取；CHECKPOINT 领取需成功同步并回读后方可开工；非快进拒绝时停止，不覆盖、不强推。NONE 只保证本地协作。不得引入锁服务。
- R12-04 P1：按任务 ID 直接定位远端 task/<id>；枚举远程任务分支发现待办，不局限 main；依赖检查读取批准版本。Issue 仅作可选镜像。

## 其他裁定
1. 不扩大整个根目录的 Git 白名单；仅脱敏的协议与脚本镜像。
2. history-scan 中文路径修复经版本对比和回归后可回流共享原件，不覆盖 DSH 已安装副本。
3. 未经明确授权的 fetch/push URL 不一致须阻塞同步。
4. 不新增 CANCELLED 状态。
5. HTML/ZIP 测试由 ChatGPT 负责。
6. 正式审查引用固定成果 SHA。
7. 修正协议字段数量、SYNC=NONE 与实际 CHECKPOINT 推送记录等矛盾；历史记录不得伪造。
8. 仓库公开，仅脱敏工程资产；禁止个人数据、凭据、知识库内容。
9. 修复状态索引与 TASK.md 一致性；避免将本地绝对路径写入公开索引。
10. 原有 14 项回归加上述负面与并发测试，报告实际命令、退出码、证据及未覆盖项。

## 交付
沿用 task/AH-P12-A 分支，先读取最新远端头与本审查，保留已有成果及其他执行端修改。仅在现有授权和 CHECKPOINT 门禁满足后提交独立任务分支；禁止修改 main、自动合并、强推。更新协议、适配说明、模板、脚本、回执、测试日志及 HANDOFF；重新提交后等待上游复审。DSH 正式适配暂缓。
