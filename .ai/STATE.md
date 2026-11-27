# STATE

- 最后更新（ISO 8601，含时区）：2026-11-28T02:35:00+08:00
- 项目：AI-Hub 多 Harness 共享资产中心
- 当前阶段：**Phase 1.2A 双向协作协议升级（AH-P12-A）本地完成、任务分支已推，等上游审查**
- 任务 ID / 轮次：`AH-P12-A` / 第 1 轮
- 授权等级 / SYNC 模式：`SCOPED_WRITE` / **CHECKPOINT（仅 task/AH-P12-A）**——任务书已授权"确认远程仓库、满足 CHECKPOINT 规则后推独立任务分支"，main 不动
- 结论：协议升到 v1.1（新增 §8–§15 双向协作层）；新增任务状态机 `taskctl.ps1`；沙箱 14 项断言全 PASS；`history-scan.ps1` 中文路径修复端口同步（两侧同哈希）；写入测试回执已复核（Markdown 可验，HTML/ZIP 未验）
- 最近有效操作：`validate-p12a.ps1` exit 0（14/14 PASS）；`.ai/tasks/AH-P12-A` 走完 new→claim→start→submit；`checkpoint-sync.ps1 -Push` 门禁（precheck → history-scan → push URL → ls-remote）通过后仅推 `task/AH-P12-A`
- 最新验收状态：**PASS 14 / PARTIAL 0 / BLOCKED 0 / FAIL 0**（`AC-1…AC-14`，见 `.ai/reports/AH-P12-A.md` §10 与 §6）
- 当前阻塞：无技术阻塞。6 条待上游决策（`.ai/reports/AH-P12-A.md` §9）不阻塞收尾
- 下一步（只写一项）：等上游审查 `task/AH-P12-A`；若有 CHANGES_REQUESTED，按 `REVIEW.md` 逐条返工，不新开建设阶段
- 恢复任务所需材料：本文件 + `.ai/reports/AH-P12-A.md` + `docs/collab/`（协议/矩阵/模板/DSH 说明）+ `adapters/shared/`（`taskctl.ps1` 与其验证器）
- 已验证基线：
  - git 2.47.1.windows.2；gh 2.94.0（`morerketoko`）；pwsh 7 + Windows PowerShell 5.1 双宿主
  - 起点 Base：`0c80361`（远端 `main` = `task/AH-P12-01`）；`task/AH-P11-01` = `97a66fa`；`test/chatgpt-write-20261128` = `0ab1396`
  - 协议：`F:\AI-Hub\protocols\EXECUTION_PROTOCOL.md` = v1.1（13,461 B / 256 行）；v1.0 归档在 `docs/phase1/EXECUTION_PROTOCOL.md`（3,638 B）
  - 适配层哈希：`precheck.ps1` `1E11E028…`；`checkpoint-sync.ps1` `541011FA…`；`patterns.ps1` `E453DBF8…`；`history-scan.ps1` `1EA52BA2…`（平台副本与仓库副本已一致）；`sanitize-for-upload.ps1` `31569BA3…`
  - 门禁语义：0 OK / 2 ERROR（无法判定）/ 3 BLOCKED（有命中）/ 4 UNAUTHORIZED / 5 SCOPE；`taskctl.ps1` 另用 0/2/3/4（语义独立，不混用）
  - 真实库 `E:\ob`：本轮 0 次写入

## 更正记录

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
