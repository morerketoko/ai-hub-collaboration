# STATE

- 最后更新（ISO 8601，含时区）：2026-11-28T02:05:00+08:00
- 项目：AI-Hub 多 Harness 共享资产中心
- 当前阶段：**Phase 1.2 安全收尾（AH-P12-01）已完成并推送，等上游复核；基础设施建设已冻结**
- 任务 ID / 轮次：`AH-P12-01` / 第 1 轮
- 授权等级 / SYNC 模式：`SCOPED_WRITE` / **CHECKPOINT**（本轮以 `NONE` 起步，本地验收后由用户单独授权推送一次；`main` 与 `task/AH-P12-01` 均 = `9b8e134`）
- 结论：上游点出的两个 P0 均复现并修复；P1 五项加固完成；回归 16/16 PASS；Compass 测试 Vault 闭环通过；真实库 0 写入
- 最近有效操作：`tests\regression-p12.ps1` exit 0（16 用例）；两次本地提交经门禁校验；`checkpoint-sync.ps1 -Push` exit 0（`97a66fa..9b8e134`），`task/AH-P12-01` 已建；`ls-remote` 复核三条分支
- 最新验收状态：**PASS 14 / PARTIAL 0 / BLOCKED 0 / FAIL 0**（`AC-1…AC-14`，见 `.ai/REPORT.md` §5）
- 当前阻塞：无技术阻塞。上游 5 条待决策（见 `HANDOFF.md` §2）不影响冻结状态
- 下一步（只写一项）：等上游复核 `9b8e134`；若需修正，只做维护性修复，不新开建设阶段
- 恢复任务所需材料：本文件 + `.ai/REPORT.md` + `HANDOFF.md` + `adapters/doubao/`（`checkpoint-sync.ps1` / `history-scan.ps1` / `patterns.ps1` / `precheck.ps1` / `tests/regression-p12.ps1`）
- 已验证基线：
  - git 2.47.1.windows.2；gh 2.94.0（`morerketoko`）；pwsh 7 + Windows PowerShell 5.1 双宿主
  - 远端 `main` / `task/AH-P12-01` = `9b8e134`；`task/AH-P11-01` = `97a66fa`（未强推、未改可见性）
  - DSH 原件未改：`precheck.ps1` SHA256 `A91B9FAC…10D7`，skill 目录 14 项，mtime 2026-11-27
  - 适配层哈希：`precheck.ps1` `1E11E0280BB8D8E2…`；`checkpoint-sync.ps1` `541011FAD974B596…`；`history-scan.ps1` `3C37517BBE258740…`；`patterns.ps1` `E453DBF8DDA5AEC8…`；`tests/regression-p12.ps1` `AF9C0751D007B055…`
  - 门禁语义：0 OK / 2 ERROR（无法判定）/ 3 BLOCKED（有命中）/ 4 UNAUTHORIZED / 5 SCOPE
  - 真实库 `E:\ob`：本轮 0 次写入（最新 md 仍为 2026-11-28 00:20:29）

## 更正记录

- 2026-11-28 02:05（AH-P12-01）：`SYNC` 由 `NONE` 更新为 `CHECKPOINT`——用户在本地验收完成后明确回复"授权"，据此执行一次受控推送（`main` 与 `task/AH-P12-01` = `9b8e134`，Base `97a66fa`，2 提交 clean，无强推）。下条 01:30 的"回到 NONE"是对**推送前**状态的记录，不撤回，按时间顺序读。
- 2026-11-28 01:30（AH-P12-01）：
  1. 上一版写的 `SYNC = CHECKPOINT` 只对 `AH-P11-01` 成立；本轮按上游要求回到 `SYNC = NONE`，`CHECKPOINT` 是"每次推送单独授权"的状态而不是常开状态——措辞已改。
  2. Phase 1.1 的 `AC-3b`（技能出现在已加载清单）在本会话复验通过，`AC-1…AC-13` 由 `PASS 12 / PARTIAL 1` 更正为 **`PASS 13 / PARTIAL 0`**；同时把 AC-3 拆成"主验收（可实际调用）"与"子验收 AC-3b（持久化可见）"，避免两项混在一格里。
  3. Phase 1 曾表述"原环境未修改"，但随后经用户授权改过 Codex `enquire` 配置（备份 `backups\codex-config.toml.20261128-004818.bak`）。时间边界：**改造前**未动，**改造后**仅此一处经授权修改；今后引用该结论须带此边界。
  4. 此前"凭据扫描命中 0"被当成较强结论使用；现明确措辞：**扫描命中 0 只说明已知特征未命中，不构成"没有凭据泄露"的证明**。
- 2026-11-28 01:55（AH-P11-01）：`SYNC` 由 `NONE` 改为已推送（`1493dcf`），AC-12/AC-13 由 `BLOCKED` 转 `PASS`。
- 2026-11-28 01:25（AH-P11-01）：`AC-1…AC-13` 由草稿估算的 10/1/2 更正为与报告矩阵一致。
- 2026-11-28（Phase 1）：`F:\AI-Hub\README.md` 的 "15 项（PASS 12/PARTIAL 1/BLOCKED 1）" 自相矛盾，改为"14 项验收要求 = T1–T14；证据表 16 行 = PASS 14/PARTIAL 1/BLOCKED 1"，另 T17–T19 单独统计。

## 说明

- 覆盖式更新：只保留最新状态；历史结论进 `.ai/reports/`。
- 没有证据的结论不写进"已验证基线"。
- 旧结论被推翻时保留一行更正记录，不静默删除。
