---
task_id: KA-P20-01
status: SUBMITTED
result: PARTIAL
base_sha: 40910e83e346b8144269e2c2ae3db28c106374a7
artifact_sha: ad7edb4342079b98480453418673d68c085facb2
artifact_repo: morerketoko/ai-hub-collaboration
artifact_branch: task/KA-P20-01
branch: task/KA-P20-01
executor: doubao
submitted_at: "2026-11-28T19:10:00+08:00"
sync:
  local_commit: ad7edb4342079b98480453418673d68c085facb2
  private_artifact_commit: 592292ee7d7b920522e43cda7fbc920b727045e6
  private_branch: task/KA-P20-01
  remote_push: "private and public task/KA-P20-01 pending read-back at submit time"
---

# KA-P20-01 R4 执行回执（仅修两项放行缺口）

## 1. 结论

按 `REVIEW.md`（R4）只修两项 P0 缺口，未扩大架构、未重构同步系统：

1. 所有入口输出只走 stdout，`--json-out` 一律忽略；成功、拒绝、异常、dry-run verify 均不落盘；测试用直接 subprocess 证明文件不创建/哨兵字节不变。
2. 新增 owner 线下 `ka-entry-manifest-v1` 清单，分离固定实现基线 `impl_sha` 与审批后 `head_sha`；核验源码 blob 三处一致、审批提交范围、单包、目标/内容/包哈希、策略哈希、仓库/真实根、窗口与有效期；production 不自动恢复，dry-run 只读报告 pending/halt。

回归 **142/142 PASS**（提交 `592292e` 之后执行）。自报 **PARTIAL**：真实 Vault 未写入、生产锚未签发、调度未启用；owner 现场审批流程已准备但未执行。

## 2. 必修对照

| 编号 | 结果 | 落点摘要 |
|---|---|---|
| R4-1 输出绕过写入门禁 | 完成 | `_dump` 仅 stdout；main 全分支不传 `json_out`；`verify --dry-run` 跳过写报告校验器；T105 成功不创建、T106 拒绝哨兵不变、T107 异常 `E_UNEXPECTED` 哨兵不变、T108 preflight/plan/verify 零写 |
| R4-2 owner 批准绑定实现 | 完成 | `ka-entry-manifest-v1`；`_assert_entry_binding` 校验仓库/根/policy 哈希、`impl_sha` 祖先与源码 blob 三处一致、`HEAD==head_sha`、审批提交只含批准文件且未漂移、单包/包哈希、计划项 ID/目标/内容/批准、签名与有效期；production 不调用恢复，dry 只读 pending/halt |

## 3. 验收矩阵

| AC | 结果 | 证据 |
|---|---|---|
| AC-01 基线审计与导出回归 | PASS | T01/T02、T37/37b/38 |
| AC-02 包/ID/哈希/授权 | PASS | T04..T08、T46..T54 |
| AC-03 新增无覆盖与规范 | PASS | T02/T03、T74、T77 |
| AC-04 追加仅基线一致且明确授权 | PASS（create-only 裁定，不称原语义保留） | `E_APPEND_FORBIDDEN`：T03、T55、T78 |
| AC-05 冲突/同名/重复/删除移动拒绝 | PASS | T12、T17..T28、T74、T84、T96 |
| AC-06 穿越/链接/重解析点/敏感内容 | PASS | T19..T29c |
| AC-07 恢复/原子/备份/幂等 | PASS | T35/T36 系列；T98/T98b/T98c |
| AC-08 导出增量与 verify、变更区不被覆盖 | PASS | T37/37b/38、T39/39b、T108 verify dry |
| AC-09 私有可见性与远端、公开零私人数据 | PASS | T31/T32/T34；公开日志脱敏 |
| AC-10 15 分钟配置仅预演 | PASS | T41/T42；真实入口禁 break-stale |
| AC-11 隔离端到端、真实零写、无调度 | PASS | T43/T44/T45 |
| AC-12 批准清单、回滚、单篇流程 | PASS | 报告 §5；owner 流程已准备 |

## 4. 证据

| 类型 | 内容 |
|---|---|
| 回归 | 142/142 PASS，exit 0；提交 `592292e` 之后执行 |
| 输出门禁 | T90/T90b、T99d、T105、T106、T107、T108 |
| owner 绑定 | T92..T96、T100..T102、T109 |
| 只读/停机 | T103、T98/T98b/T98c、T91、T97 |
| 未变 | 真实 Vault 指纹不变；真实 Atlas HEAD 测试前后一致；两仓 main 未动 |
| 脱敏 | 无真实路径/笔记正文/内容哈希/凭据 |

## 5. 成果与 SHA

- 私有成果：`592292ee7d7b920522e43cda7fbc920b727045e6`（`task/KA-P20-01`）
- 私有源码 blob：`ka_changes.py=1e80e069`、`ka_import_selftest.py=68ba35b2`、`trust-policy.json=800cdedb`
- 公开成果：`ad7edb4342079b98480453418673d68c085facb2`（报告 + 脱敏证据 + R3 回执归档）
- 回执提交：见 `TASK.md`（本文件不自引用）

## 6. 未完成 / 边界

| 项 | 原因 |
|---|---|
| 真实单篇写入 | 未授权：owner 生产锚与签名批准未签发；需 owner 现场按清单流程执行 |
| 真实自动恢复 | 不宣称：真实入口遇异常即停；恢复仅合成隔离用例 |
| POSIX 生产 | 不作承诺；Windows x64 为实测平台 |
| 生产 trust anchor / 调度 / hook | 未创建、未启用 |
| 语义查重 | 仍 title-only |
| AGENTS 修订 | 提案未生效 |
| append | 仍硬拒；原 append 语义不宣称完全保留 |

## 7. 同步状态

- 私有：`592292e` 在 `task/KA-P20-01`；提交后回归 142/142 PASS
- 公开：本任务 `task/KA-P20-01`，成果/回执/状态三 SHA 见 `TASK.md`
- 生产：未启用；两仓 main、真实 Vault 未触碰
- 回滚：`git revert 592292e`（私有）与删除本任务 `.ai/` 新增内容并提交；无真实数据需回滚
