# STATE

- 最后更新（ISO 8601，含时区）：2026-11-28T03:05:00+08:00
- 项目：AI-Hub 多 Harness 共享资产中心
- 当前阶段：**Phase 1.2A / R1 修订完成，`task/AH-P12-A` 已按审查意见返工并重新提交，等上游复审**
- 任务 ID / 轮次：`AH-P12-A` / 第 2 轮（R1 修订轮，任务 ID 不变）
- 授权等级 / SYNC 模式：`SCOPED_WRITE` / **CHECKPOINT（仅 task/AH-P12-A）**——沿用任务书授权，main 不动、不合并不强推
- 结论：协议升至 v1.2（§9 字段数 19→24 校正 + 三 SHA 规则、§10 角色/领取人校验与 dry-run、§12 回执与 submit 顺序、§13 fetch≠push 硬拦截 + CHECKPOINT 领取门禁、§14 并发与非快进即停）；`taskctl.ps1` 升 v1.2（12 动作）；回归扩到 **31 项，PASS 31 / FAIL 0**
- 最近有效操作：`validate-p12a.ps1` exit 0（31/31 PASS，日志 `.ai/evidence/p12a-validation.log`）；`taskctl` claim→start→submit 走完 R1 轮；`checkpoint-sync` 门禁通过后仅推 `task/AH-P12-A`
- 最新验收状态：审查四条必须修复 **R12-01..R12-04 全部落地**，逐条证据见 `.ai/reports/AH-P12-A-R1.md` §2–§5、§7
- 当前阻塞：无技术阻塞。未覆盖项（worktree 双开、身份认证、NONE 跨端并发、HTML/ZIP 归属上游）已写入报告 §8
- 下一步（只写一项）：等上游复审 `task/AH-P12-A`；如再 CHANGES_REQUESTED，按新 `REVIEW.md` 逐条返工，不新开建设阶段、不启动 AH-P12-B
- 恢复任务所需材料：本文件 + `.ai/reports/AH-P12-A-R1.md` + `docs/collab/COLLAB_PROTOCOL_v1.2.md`（+ v1.1 历史）+ `adapters/shared/taskctl.ps1` 与 `adapters/shared/tests/validate-p12a.ps1`
- 已验证基线：
  - git 2.47.1.windows.2；gh 2.94.0（`morerketoko`）；pwsh 7 + Windows PowerShell 5.1 双宿主
  - Base：`0c80361`（远端 `main` 未动）；审查提交 `5a1962d`（上游 REVIEW）；R1 起点 `42228be`
  - 协议：`F:\AI-Hub\protocols\EXECUTION_PROTOCOL.md` = v1.2；镜像 `docs/collab/COLLAB_PROTOCOL_v1.2.md`（v1.1 保留为历史文件）；v1.0 归档 `docs/phase1/EXECUTION_PROTOCOL.md`
  - 适配层哈希：`precheck.ps1` `1E11E028…`；`checkpoint-sync.ps1` 本轮改（URL 硬拦截）；`patterns.ps1` `E453DBF8…`；`history-scan.ps1` `1EA52BA2…`（两侧一致，未改）；`sanitize-for-upload.ps1` `31569BA3…`
  - 门禁语义：0 OK / 2 ERROR / 3 BLOCKED / 4 UNAUTHORIZED / 5 SCOPE；`taskctl.ps1` 另用 0/2/3/4（语义独立，不混用）
  - 真实库 `E:\ob`：本轮 0 次写入
  - 共享原件核查：`skills\shared\github-checkpoint-sync` **无** `scripts/history-scan.ps1`，故"回流共享原件"无目标（未创建、未覆盖）

## 更正记录

- 2026-11-28 03:05（AH-P12-A-R1）：v1.1 协议 §9 写"19 字段"是笔误，实际实现为 21；v1.2 校正为 **24 字段**（新增 `artifact_sha`/`receipt_sha`/`remote_head_sha`，`head_sha` 降为别名）。旧表述作废，见协议 §9 与 CHANGELOG v1.2。
- 2026-11-28 03:05（AH-P12-A-R1）：`SYNC` 表述统一为"**默认 NONE；本任务因任务书显式授权置 CHECKPOINT 并已实推任务分支**"。此前"SYNC=NONE 却记录 CHECKPOINT 推送"的并列表述属表述矛盾，不是事实矛盾。
- 2026-11-28 03:05（AH-P12-A-R1）：上轮"并发隔离已 EXTEND"实际只验证了分支隔离与不碰他端文件；本轮用裸仓 + 双 clone 补了 CHECKPOINT 领取门禁与非快进拒推，**worktree 双开仍未实测**。
- 2026-11-28 02:35（AH-P12-A）：`SYNC` 记为 **CHECKPOINT（仅任务分支）**——任务书 §8 已明确授权推 `task/<task-id>`、禁止合并 main；本行与 AH-P12-01 的"每次推送单独授权"不冲突，因为授权来源不同（本任务由任务书给出，非用户临场授权）。
- 2026-11-28 02:20（AH-P12-A）：审计时发现 `adapters/doubao/history-scan.ps1` 两份副本哈希不一致（平台 `1EA52BA2…` / 仓库 `3C37517B…`），本轮把已验证的修复端口同步进仓库副本，两侧现为同一哈希；此项不同于"覆盖他端修改"，因为修复属本端上一任务、且只动这一个文件。
- 2026-11-28 02:20（AH-P12-A）：`protocols/`、`skills/`、`scripts/` 实测**不在任何 git 仓库内**；此前报告中"协议文件已入库"的说法只对 `docs/phase1/` 镜像成立，对权威副本不成立。
- 2026-11-28 02:05（AH-P12-01）：`SYNC` 由 `NONE` 更新为 `CHECKPOINT`——用户在本地验收完成后明确回复"授权"，据此执行一次受控推送（`main` 与 `task/AH-P12-01` = `9b8e134`，Base `97a66fa`，2 提交 clean，无强推）。
- 2026-11-28 01:30（AH-P12-01）：
  1. 上一版写的 `SYNC = CHECKPOINT` 只对 `AH-P11-01` 成立；本轮按上游要求回到 `SYNC = NONE`，`CHECKPOINT` 是"每次推送单独授权"的状态而不是常开状态。
  2. Phase 1.1 的 `AC-3b` 在本会话复验通过，`AC-1…AC-13` 由 `PASS 12 / PARTIAL 1` 更正为 `PASS 13 / PARTIAL 0`。
  3. Phase 1 曾表述"原环境未修改"，但随后经用户授权改过 Codex `enquire` 配置（备份 `backups\codex-config.toml.20261128-004818.bak`）。时间边界：**改造前**未动，**改造后**仅此一处经授权修改。
  4. 此前"凭据扫描命中 0"的措辞已明确：只说明已知特征未命中，不构成"没有凭据泄露"的证明。
- 2026-11-28（Phase 1）：`F:\AI-Hub\README.md` 的验收统计自相矛盾，已改为"14 项验收要求 = T1–T14；证据表 16 行 = PASS 14/PARTIAL 1/BLOCKED 1"。

## 说明

- 覆盖式更新：只保留最新状态；历史结论进 `.ai/reports/`。
- 没有证据的结论不写进"已验证基线"。
- 旧结论被推翻时保留一行更正记录，不静默删除。
