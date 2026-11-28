---
task_id: KA-P20-01
status: SUBMITTED
result: PARTIAL
base_sha: 40910e83e346b8144269e2c2ae3db28c106374a7
artifact_sha: dc220ef366b6256760f3bac354dc074d3ececc93
artifact_repo: morerketoko/ai-hub-collaboration
artifact_branch: task/KA-P20-01
branch: task/KA-P20-01
executor: doubao
submitted_at: "2026-11-28T17:30:00+08:00"
sync:
  local_commit: dc220ef366b6256760f3bac354dc074d3ececc93
  private_artifact_commit: 90ef9a658195e708367a6a587e0f0d81ec51d4e6
  private_branch: task/KA-P20-01
  remote_push: "private and public task/KA-P20-01 pushed and read back"
workspace_state: clean
---

# KA-P20-01 R3 执行回执（单篇受控入口收敛）

## 1. 结论

按 `REVIEW.md`（R3）四项必修完成收敛：真实模式只接受“单包 + 全绑定 + 独占人工窗口”，禁用 clear-halt/break-stale/export/commit/push/append；异常状态一律停、不自动恢复；`DirGuard` 按当前路径重开比对身份并补齐句柄生命周期；`load_policy` 使用同一份不可变字节解析与校验。R2 的 109 项断言全部保留，新增 19 项，**128/128 PASS**（提交 `90ef9a6` 之后执行）。

自报 **PARTIAL**：实现与隔离验证完成；真实 Vault 未写入、生产锚未签发、调度未启用；POSIX 不作生产承诺；append 仍硬拒。

## 2. 必修对照

| 编号 | 结果 | 落点摘要 |
|---|---|---|
| R3-1 round 单篇入口 | 完成 | `expect_change_id/target/package_sha/content_sha/impl_sha/manual_window`；production 拒绝 `E_CLEAR_HALT_FORBIDDEN`/`E_BREAK_STALE_FORBIDDEN`/`E_ENTRY_FLAG_FORBIDDEN`；缺绑定 `E_ENTRY_BINDING_REQUIRED`；多包 `E_SINGLE_PACKAGE`；dry 零写（含 json-out 与 clear-halt） |
| R3-2 recover | 完成 | 仅 committed/aborted 终态；实际祖先 + guard；账本/批准/预留绑定；先精确归档包再补账；冲突即停；先释放预留再标 aborted；`failed` 不再直接 skip |
| R3-3 DirGuard | 完成 | 当前路径重新打开比对身份；POSIX `O_NOFOLLOW`；显式 HANDLE argtypes；`open_chain` 异常释放；T29c 持句柄阻止父目录替换（Windows x64 真机） |
| R3-4 load_policy / push | 完成 | 单字节解析+哈希；锚/批准绑定代码、目标、内容、有效期、根与仓库；`--push` 必须显式 SHA，真实入口禁推 |

## 3. 验收矩阵

| AC | 结果 | 证据 |
|---|---|---|
| AC-01 基线审计与导出回归 | PASS | T01/T02/T37/37b/38 |
| AC-02 包/ID/哈希/授权 | PASS | T04..T08、T46..T54 |
| AC-03 新增无覆盖与规范 | PASS | T02/T03/T74/T77 |
| AC-04 追加仅基线一致且明确授权 | PASS（R3 裁定 create-only，不称原语义保留） | `E_APPEND_FORBIDDEN`：T03、T55、T78 |
| AC-05 冲突/同名/重复/删除移动拒绝 | PASS | T12、T17..T28、T74、T84、T96 |
| AC-06 穿越/链接/重解析点/敏感内容 | PASS | T19..T29c |
| AC-07 恢复/原子/备份/幂等 | PASS | T35/T36 系列、T98 |
| AC-08 导出增量与 verify、变更区不被覆盖 | PASS | T37/37b/38、T39/39b |
| AC-09 私有可见性与远端、公开零私人数据 | PASS | T31/T32/T34；公开仓脱敏 |
| AC-10 15 分钟配置仅预演 | PASS | T41/T42；真实入口禁 break-stale |
| AC-11 隔离端到端、真实零写、无调度 | PASS | T43/T44/T45 |
| AC-12 批准清单、回滚、单篇流程 | PASS | 报告 §6 |

## 4. 证据

| 类型 | 内容 |
|---|---|
| 回归 | 128/128 PASS，exit 0；提交后执行 |
| 真实入口负面 | T90/T90b、T91、T92、T93、T94、T95、T96、T97/T97b、T98、T99 |
| 句柄/路径 | T29/T29b/T29c |
| 未变 | 真实 Vault 指纹不变；私有 HEAD 测试前后一致；两仓 main 未动 |
| 脱敏 | 无真实路径/笔记正文/内容哈希/凭据/原始私有日志 |

## 5. 成果与 SHA

- 私有成果：`90ef9a658195e708367a6a587e0f0d81ec51d4e6`（`task/KA-P20-01`，远端已回读）
- 私有源码 blob：`ka_changes.py=5b99b138`、`ka_import_selftest.py=8bcb5b4f`、`trust-policy.json=800cdedb`
- 公开成果：`dc220ef366b6256760f3bac354dc074d3ececc93`（报告 + 证据）
- 回执提交：见 `TASK.md`（本文件不自引用）

## 6. 未完成 / 边界

| 项 | 原因 |
|---|---|
| 真实单篇写入 | 未授权：owner 生产锚与签名批准未签发 |
| 真实自动恢复 | 不宣称：真实入口遇异常即停；恢复仅合成隔离用例 |
| POSIX 生产 | 不作承诺；Windows x64 为实测平台 |
| 生产 trust anchor / 调度 / hook | 未创建、未启用 |
| 语义查重 | 仍 title-only |
| AGENTS 修订 | 提案未生效 |
| append | 按 R3 裁定硬拒；原 append 语义不宣称完全保留 |

## 7. 同步状态

- 私有：`90ef9a6` 已推送 `task/KA-P20-01`，远端回读一致
- 公开：本任务 `task/KA-P20-01`，成果/回执/状态三 SHA 见 `TASK.md`
- 生产：未启用；两仓 main、真实 Vault 未触碰
- 回滚：`git revert 90ef9a6`（私有）与删除本任务 `.ai/` 新增内容并提交；无真实数据需回滚
