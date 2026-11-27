# STATE（覆盖式更新，保留更新时间）

- 项目 ID / 名称：`AI-HUB-COLLAB` / AI-Hub 上游协作仓库
- 最后更新（ISO 8601，含时区）：2026-11-28T00:58:00+08:00
- 任务 ID / 轮次：`AH-P11-01` / 第 1 轮（Phase 1.1 适配与首次材料准备）
- 授权等级 / SYNC 模式：`SCOPED_WRITE` / **NONE**（未获仓库创建与推送授权，仅本地准备与本地提交）
- 当前目标与阶段：继承 DSH AI Workflow v1.1 检查点机制，建立豆包可调用入口并完成 Phase 1 材料脱敏与门禁自测；阶段=本地就绪、等推送授权
- 最近有效操作：本地 `git init` + 按 `.ai/upload-scope.txt` 白名单暂存 13 个文件；precheck（上游原文 + 适配 fork）均返回 0；本地 commit 完成，未配置远端
- 最新验收状态：**PARTIAL**（`AC-1…AC-13` 共 13 项：PASS 10 / PARTIAL 1 / BLOCKED 2，详见 `.ai/REPORT.md` §3）
- 当前阻塞：**推送授权缺失**——缺仓库 URL、可见性、远端名、分支、上传数据范围的用户确认；未 `git remote add`、未 `gh repo create`、未 push
- 下一步（只写一项）：拿到用户对仓库 URL/可见性/远端/分支/数据范围的明确授权后，配置远端并执行首次推送（`checkpoint-sync.ps1 -Push -AllowPush ...`）
- 恢复任务所需材料：本文件 + `.ai/REPORT.md` + `HANDOFF.md`；门禁脚本 `F:\AI-Hub\adapters\doubao\checkpoint-sync.ps1`；白名单 `.ai/upload-scope.txt`
- 已验证基线（版本 / commit / 日期 / 证据位置）：
  - git 2.47.1.windows.2、gh 2.94.0（登录 `morerketoko`，scopes `gist, read:org, repo`）— 2026-11-28 实测
  - DSH `github-checkpoint-sync/SKILL.md` SHA256 `9592CF68…7EFF`，与 AI-Hub 主副本一致 — `.ai/evidence/`
  - precheck 上游原文 exit 0（`.ai/`+`docs/` 子集）、适配 fork exit 0（全量 13 文件）— `.ai/evidence/precheck-*.log`
  - 沙箱负向测试：敏感文件/越界文件/未授权 push 均被拦截（exit 3 / 5 / 4）— `.ai/evidence/negative-tests.log`

## 更正记录

- 2026-11-28 01:25：首次提交时 STATE/HANDOFF 写的"17 项中 15 PASS / 1 PARTIAL / 1 BLOCKED"是按草稿估算，与 `.ai/REPORT.md` 的实际矩阵不一致。实际为 `AC-1…AC-13` = **PASS 10 / PARTIAL 1 / BLOCKED 2**，两处已按报告更正（报告为准）。

- 2026-11-28：`F:\AI-Hub\README.md` 原写"15 项验收（PASS 12 / PARTIAL 1 / BLOCKED 1）"，12+1+1=14 与 15 不符。核对真实记录后改为：**16 行证据（T1–T16）= PASS 14 / PARTIAL 1 / BLOCKED 1**，另追加复验 T17–T19 全 PASS；用户 Phase 8 的 14 项验收要求对应 T1–T14。数据未改，仅纠正计数与口径。

## 说明

- 覆盖式更新：每次只保留最新状态，不堆积历史；历史进 `.ai/reports/`。
- 没有证据的结论不要写进"已验证基线"。
- 若旧结论被推翻，在本文件保留一行"更正记录"，不要静默删除。
