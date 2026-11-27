# STATE

- 最后更新（ISO 8601，含时区）：2026-11-28T04:05:00+08:00
- 项目：AI-Hub 多 Harness 共享资产中心
- 当前阶段：**Phase 1.2D 收尾完成，`task/AH-P12-D` 已交付（SUBMITTED），等上游审查；A/B 已 ACCEPTED/PARTIAL，进入冻结建议阶段**
- 任务 ID / 轮次：`AH-P12-D`（独立任务，非返工轮）
- 授权等级 / SYNC 模式：`SCOPED_WRITE` / **CHECKPOINT（仅 `task/AH-P12-D`）**——任务书授权，main 不动、不合并不强推
- 结论：常驻规则写入（5 条偏好记忆，含备份/回滚）；`taskctl.ps1` 补 BOM + `claim` 实时远端核验；新增 `validate-p12d.ps1`（11 项）；旧套件 31 项保持；**双宿主（5.1 / 7）全 PASS：31+11**
- 最近有效操作：`validate-p12d.ps1` exit 0（11/11）、`validate-p12a.ps1` exit 0（31/31），日志 `.ai/evidence/p12d-validation.log` / `.ai/evidence/p12a-validation.log`；`taskctl` claim→start→submit 走完；`checkpoint-sync` 门禁后仅推 `task/AH-P12-D`
- 最新验收状态：**PASS 10 / PARTIAL 2 / FAIL 0 / BLOCKED 0**；PARTIAL = AC-02（需独立新会话）、AC-10（DSH 不能代测）
- 当前阻塞：无技术阻塞。未覆盖项（worktree 双开、身份认证、Issue 镜像、HTML/ZIP 归属上游）见报告 §8
- 下一步（只写一项）：等上游审查 `task/AH-P12-D`；不再扩建功能，只按真实任务暴露的问题做维护性修复
- 恢复任务所需材料：本文件 + `.ai/reports/AH-P12-D.md` + `docs/collab/DOUBAO_STANDING_RULES.md` + `docs/collab/COLLAB_PROTOCOL_v1.2.md` + `adapters/shared/taskctl.ps1` 与两套 `adapters/shared/tests/validate-p12*.ps1`
- 已验证基线：
  - git 2.47.1.windows.2；gh 2.94.0（`morerketoko`）；pwsh 7 + Windows PowerShell 5.1 双宿主
  - Base：`534a9a0`；`task/AH-P12-D` 领取提交 `7a0fa4d`（推送后 `ls-remote` 回读一致）；远端 `main` 仍 `0c80361`、`task/AH-P11-01` 仍 `97a66fa`
  - 脚本哈希：`taskctl.ps1` `D01E014A…`（BOM，40,498 B）；`validate-p12a.ps1` `D1EC6C48…`（31,158 B）；`validate-p12d.ps1` `A6C97043…`（BOM，22,281 B）；`checkpoint-sync.ps1` `A2FC86C3…`（未改，16,168 B）
  - 5.1 兼容：`taskctl.ps1` 修前解析 35 错、修后 0 错；`validate-p12a.ps1` 修前 13 错、修后 0 错
  - 常驻规则通道：会话注入的偏好记忆（5 条，ID 见 `docs/collab/DOUBAO_STANDING_RULES.md` §2），备份 `F:\AI-Hub\backups\doubao-standing-instructions-20261128-032638.json`
  - 门禁语义：0 OK / 2 ERROR / 3 BLOCKED / 4 UNAUTHORIZED / 5 SCOPE；`taskctl.ps1` 另用 0/2/3/4
  - 真实库 `E:\ob`：本轮 0 次写入；DSH 已安装副本未改

## 更正记录

- 2026-11-28 04:05（AH-P12-D）：此前"5.1 可用"只验证过脚本能跑，**没验证解析**；实测无 BOM 的 `taskctl.ps1` 在 5.1 有 **35 个解析错误**（`validate-p12a.ps1` 13 个）。补 BOM 后双宿主实跑通过，旧结论作废。
- 2026-11-28 04:05（AH-P12-D）：`claim -SyncVerified` 原只比对 `HEAD == 本地跟踪引用`，**跟踪引用不是实时远端**（cloneB 在远端已前进时仍通过）。本轮加 `ls-remote` 实时核验 + `E_SYNC_UNVERIFIED`。
- 2026-11-28 04:05（AH-P12-D）：常驻指令结论修订——豆包 agent_mode 无 `AGENTS.md` 类机制，"自定义指令"在服务端不可写；实际生效层为**会话注入的偏好记忆**（每条 ≤50 字），故规则拆 5 条。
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