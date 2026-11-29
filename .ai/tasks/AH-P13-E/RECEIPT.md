---
task_id: AH-P13-E
status: SUBMITTED
result: PARTIAL
executor: doubao
base_sha: ab0e8d0737c14febdb0abc2f73e37aea68bb56b4
artifact_sha: 6b00983a74d39a0dc68506ef6a11803e276345ff
branch: task/AH-P13-E
---

# 回执 · AH-P13-E（R3）

## 1. 基本信息

| 字段 | 值 |
|---|---|
| task_id | `AH-P13-E` |
| round | R3 安全收尾 |
| status | `SUBMITTED` |
| result | `PARTIAL` |
| executor | `doubao` |
| base_sha | `ab0e8d0737c14febdb0abc2f73e37aea68bb56b4` |
| authorization | `aa702571a8a274887a5457c4192b47444906ee47` |
| review_sha | `55969ce852f60f584f1c24e28c668dce6018c7f5` |
| artifact_sha | `6b00983a74d39a0dc68506ef6a11803e276345ff` |
| branch | `task/AH-P13-E` |
| sync.local_commit | RUNNING `bf7ea09`、成果 `6b00983`、回执提交见下一节、状态与索引提交随后 |
| sync.remote_push | 普通推送后以 `ls-remote` 回读，不强推 |

## 2. 三 SHA 说明

- `artifact_sha`：R3 成果提交，包含 `R3-RESULT.md`、证据追加、HANDOFF 更新与旧报告指针。
- `receipt_sha`：由 `TASK.md` 外部记录的提交；本文件不自引用。
- `remote_head`：推送完成后以远端 `task/AH-P13-E` 回读为准；不把 RUNNING 期旧观测当交付头。

## 3. changed[]

- `.ai/tasks/AH-P13-E/R3-RESULT.md`（R3 报告与 AC 矩阵）
- `.ai/evidence/AH-P13-E-validation.log`（追加 R3 证据）
- `.ai/tasks/AH-P13-E/HANDOFF.md`（R3 当前状态与接手说明）
- `.ai/reports/AH-P13-E.md`（仅加 R3 指针，保留 R1/R2 原文）
- `.ai/tasks/AH-P13-E/RECEIPT.md`
- `.ai/tasks/AH-P13-E/TASK.md`（状态字段）
- `.ai/tasks/index.json`

## 4. evidence[]

| 项 | 观测 |
|---|---|
| ACL | F Codex 根/Home/旧备份关闭继承；移除 Users、Authenticated Users、RESTRICTED 及宽泛 AppContainer；保留当前用户/SYSTEM/Administrators 完全控制、`CodexSandboxUsers` 只读、secrets 显式拒绝；145,060 行扫描宽泛主体 0；所有者未改 |
| 停机 | 用户退出后 90 秒 C/F 均 0 变化；随后重启 DSH/Codex++，二者写 F，C 无新增业务写入 |
| 单活缺陷 | F 库 101 条线程中 94 条 `rollout_path` 指向 C；修复后 0 条指向 C、101 条指向 F |
| 历史 resume | 修复前写 C（963,202 → 1,070,325 B）；修复后写 F（963,202 → 1,070,379 B），C 不再增长 |
| 压缩会话 | 92 个 `.zst` 在 F 侧解压为 `.jsonl`，共 317,465,433 B，`.zst` 保留；3 条 DB 记录无对应文件，保留空引用 |
| 数据库 | 根级 SQLite C/F 各 7 个，`quick_check` 各 7 `ok`、0 bad；F 库路径修复使用事务并先备份 |
| 配置 | 6 处 C Home 引用改为 F；`sandbox_mode` 由 `danger-full-access` 收紧为 `workspace-write`；TOML 解析通过；原配置本地备份 |
| AGENTS | 3,556 B → 5,002 B；新增 8 行、删除 6 行；协议条目按要求修订；C 原文件未动 |
| 新会话 | 仅输入 `AH-P13-E`，默认 `workspace-write`；远端/本地 HEAD 均为 `bf7ea09`；识别 `executor=doubao` 后拒绝领取、未写、未推；C 新写入 0 |
| 普通会话 | 介绍杭州 + 列 Skills；无提交、无推送、无 C 写入；`video-note-exporter` frontmatter 异常 |
| 历史会话 | 修复后返回 `HISTORY-OK-2`，写 F；模型由 `GLM-5.3` 恢复为 `DeepSeek-V4.1-Flash` 仅警告 |
| 凭据 | F 53 / C 29 为历史观察计数；未读正文、未哈希、未复制、未上传、未删除、未移动 |
| main | 未修改；未强推、未合并、未改 A 分支、未改共享脚本/Registry |

## 5. artifacts[]

- `.ai/tasks/AH-P13-E/R3-RESULT.md`
- `.ai/evidence/AH-P13-E-validation.log`
- `.ai/tasks/AH-P13-E/HANDOFF.md`

## 6. workspace_state

- 交付分支：`task/AH-P13-E`；`main` 未变。
- F Home 为当前活跃 Home；C Home 保留为回滚备份。
- F 新会话、修复后的会话路径与解压产物均保留；C 原件未删除。
- 旧 F 部分副本保留。

## 7. not_done[]

- C 原会话文件在修复前被追加一次测试 turn；未回滚覆盖，新增内容保留。
- 桌面端未有启动入口，未验证。
- 登录状态、长期记忆读取未验证。
- MCP 仅观察到 OAuth 未授权错误，无成功只读样本。
- Skills 合成调用未完成，`video-note-exporter` frontmatter 异常。
- 认证副本处置未做，需用户本人重新认证或另行批准。
- Codex++ 对 DSH 的独立网关依赖未独立复测。

## 8. open_questions[]

1. 上游是否接受“DSH/Codex++ 托盘驻留但零写入”条件下完成 F 库路径修复。
2. 3 条无 rollout 文件的历史记录保留空引用，还是另行批准清理索引。
3. 桌面端、登录态、长期记忆与 MCP 成功读取是否列入 A 的后续接手验证。
4. 53 份认证副本的处置方式需用户本人决定。

## 9. 安全声明

未读取/导出/上传凭据正文，未强制终止进程，未提权，未使用卷影副本，未新建目录联接，未删除/移动认证副本，未改 `main`、未强推、未合并，未改共享脚本与 Registry，未上传私人会话正文与真实用户绝对路径。公开报告与证据仅含角色占位符、计数与脱敏观测。
