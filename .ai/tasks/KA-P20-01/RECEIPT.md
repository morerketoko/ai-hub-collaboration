---
task_id: KA-P20-01
status: SUBMITTED
result: PARTIAL
base_sha: 40910e83e346b8144269e2c2ae3db28c106374a7
artifact_sha: 0fd0df443f8694bbc1139944321746e4fc0288a2
artifact_repo: morerketoko/ai-hub-collaboration
artifact_branch: task/KA-P20-01
branch: task/KA-P20-01
executor: doubao
submitted_at: "2026-11-28T16:35:00+08:00"
sync:
  local_commit: 0fd0df443f8694bbc1139944321746e4fc0288a2
  private_artifact_commit: 08e7ed56cd89bb416ec9f0257a7fd56443c57d01
  private_branch: task/KA-P20-01
  remote_push: "private and public task/KA-P20-01 pushed and read back"
workspace_state: clean
---

# KA-P20-01 R2 执行回执（安全修订）

## 1. 结论

按 `REVIEW.md`（R2）的 4 项 P0 + 1 项 P1 完成隔离修订：仓外策略绑定、祖先不可变与仅 create、逐阶段恢复与持久停机、提交/推送门禁、dry-run 全隔离。全部 84 项既有回归保留，新增 R2 专项 25 项，**109/109 PASS**。

自报 **PARTIAL**：修订与隔离验证完成；按裁定未做真实 Vault 写入、未启用生产/调度，生产 `policy-anchor` 未签发（真实模式 fail-closed `E_POLICY_ANCHOR`），语义查重仍为 title-only。

## 2. 必修对照

| 编号 | 结果 | 落点摘要 |
|---|---|---|
| P0-1 load_policy | 完成 | 仓外 `ka-policy-anchor-v1`（`KA_POLICY_ANCHOR`）+ `ka-anchor-v1` HMAC 验签；强制策略哈希/mode/repo/根/有效期/字段类型；synthetic 指向真实根 `E_POLICY_SYNTHETIC_REAL` |
| P0-2 apply_plan | 完成 | `DirGuard` 持住全部祖先句柄（Windows `CreateFileW` + file index，POSIX dev/ino）；仅 create；append `E_APPEND_FORBIDDEN`；父目录必须已存在；写前复核祖先/包/批准/目标 |
| P0-3 recover_journal / lock | 完成 | journal 分阶段 `advance_journal`；只归档字节哈希==`package_sha256` 的包；written/ledger 遇 before 即冲突；冲突写 `halt.json` 持久 `E_HALT`；破锁需策略允许且进程已死 |
| P0-4 round/push/commit | 完成 | 默认不 export/不推送；拒绝即停；`--push-sha` 固定 SHA；回读不符抛异常；预暂存 `E_PRE_STAGED`、精确暂存、`E_RACE`、`git show` 复核 |
| P1-5 dry-run | 完成 | 无锁、无 fetch、无恢复、零写盘；剥离 `membership`/`content`；有拒绝 `DRY-RUN-BLOCKED`；标注 title-only ≠ 语义查重 |

## 3. 验收矩阵

| AC | 结果 | 证据 |
|---|---|---|
| AC-01 基线审计与导出回归 | PASS | T01/T02/T37/37b/38 |
| AC-02 包/ID/哈希/授权 | PASS | T04..T08、T46..T54（授权类统一 exit 4） |
| AC-03 新增无覆盖与规范 | PASS | T02/T03/T74/T77 |
| AC-04 追加仅基线一致且明确授权 | PASS（R2 裁定 create-only） | `E_APPEND_FORBIDDEN`：T03-1/2/3、T55、T78 |
| AC-05 冲突/同名/重复/删除移动拒绝 | PASS | T12、T17..T28、T74、T84 |
| AC-06 穿越/链接/重解析点/敏感内容 | PASS | T19..T21、T27、T29、T73 |
| AC-07 恢复/原子/备份/幂等 | PASS | T35/T36 系列、T31/T85/T86 |
| AC-08 导出增量与 verify、变更区不被覆盖 | PASS | T37/38/39/39b |
| AC-09 私有可见性与远端、公开零私人数据 | PASS | T31/T32/T34；公开仓脱敏 |
| AC-10 15 分钟配置仅预演 | PASS | T41/T42；`allow_break_stale=false` |
| AC-11 隔离端到端、真实零写、无调度 | PASS | T43/T44/T45 |
| AC-12 批准清单、回滚、试运行方案 | PASS | 报告 §6 + KA-VL-01 私有申请 |

## 4. 证据

| 类型 | 内容 |
|---|---|
| 回归 | 109/109 PASS，exit 0；含真实 Windows 隔离负例（junction、并发、锁活进程） |
| 关键负例 | T65/T67/T68/T69/T70/T70b/T71/T72/T73/T74/T75/T76/T77/T78/T79/T80/T81/T82/T83/T84 |
| 未变 | 真实 Vault 指纹不变；私有 HEAD 测试前后一致；两仓 main 未动 |
| 脱敏 | 无真实路径/笔记正文/内容哈希/凭据/原始私有日志 |

## 5. 成果与 SHA

- 私有成果：`08e7ed56cd89bb416ec9f0257a7fd56443c57d01`（`task/KA-P20-01`，远端已回读）
- 私有源码 blob：`ka_changes.py=94eaea7c`、`ka_import_selftest.py=37db9fc1`、`trust-policy.json=800cdedb`
- 公开成果：`0fd0df443f8694bbc1139944321746e4fc0288a2`（报告 + 证据）
- 回执提交：见 `TASK.md`（本文件不自引用）

## 6. 未完成 / 边界

| 项 | 原因 |
|---|---|
| 真实单篇写入 | 未授权：R2 仅隔离修订；owner 生产锚与签名批准未签发 |
| 生产 trust anchor / 调度 / hook | 未创建、未启用 |
| 语义查重 | 仍 title-only，需人工或后续规则 |
| AGENTS 修订 | 提案未生效 |
| append | 按 R2 裁定永久拒绝；原 AC-04 追加路径不可达 |

## 7. 同步状态

- 私有：`08e7ed5` 已推送 `task/KA-P20-01`，`ls-remote` 一致
- 公开：本任务 `task/KA-P20-01`，成果/回执/状态三 SHA 见 `TASK.md`
- 生产：未启用；两仓 main、真实 Vault 未触碰
- 回滚：`git revert 08e7ed5`（私有）与删除本任务 `.ai/` 新增内容并提交；无真实数据需回滚
