---
task_id: KH-PILOT-01
status: SUBMITTED
result: PARTIAL
revision: R1-rework
base_sha: 479e613c607b6038dcb40e4774701bbf0c432923
artifact_sha: 3ec58626fd45060f975c2262a8e5d17affb94e62
artifact_branch: task/KH-PILOT-01
branch: task/KH-PILOT-01
executor: doubao
submitted_at: "2026-11-28T19:52:34+08:00"
reviewed_head: 7a5e920cc6f024fdfd956b9715f5340a55f9ebd4
sync:
  local_commit: 3ec58626fd45060f975c2262a8e5d17affb94e62
  private_artifact_commit: 231217c8a98199056f0d69f6333e9258549c58ee
  remote_push: "public task/KH-PILOT-01 298f6d4..3ec5862 已推送并 ls-remote 回读；private task/KH-PILOT-01 本轮未改动"
workspace_state: clean
---

# KH-PILOT-01 回执（R1 返工 · 易用优先）

## 1. 结论

按 R1 审查 + 易用优先补充做了最小收尾：把私有包传输收敛成**一个只读入口、一条命令**，入库入口禁用归档，回归判定改为原因码+退出码，第二挑战候选字节已固定。传输链路可用；真实发布与真实新会话仍待外部动作。自报 **PARTIAL**。

## 2. 变更（changed）

| 路径 | 变更 |
|---|---|
| `tools/kh-read.ps1` | **新增，唯一交付入口**：从外部记录定位 repo/branch/commit/path，校验 private + pull 权限、分支撤回、payload 与信封的字节数/SHA256、任务/分类/动作/有效期，落盘到临时目录后停手 |
| `tools/kh-handoff.ps1` | 降级为参数级回归夹具；移除 ingest 模式与 VaultRoot/SourceFile；只读/不写盘 |
| `tools/_disabled/kh-ingest.ps1` | 入库脚本移出交付入口，加"非交付入口、禁用于真实 Vault"声明（历史证据保留） |
| `tools/_disabled/run-ingest-tests.ps1` | 4 个入库用例归档，不再计入交付 |
| `tools/run-kh-tests.ps1` | 判定改为"决定+原因码+退出码"三者比对；任一 FAIL 驱动退出 1；路径改为相对定位，无本机硬编码 |
| `tools/tests/fixtures/envelope.json` | 合成信封夹具 |
| `candidates/SYNTHETIC-ch-02.md` | 第二挑战候选字节（1183B / `2b539242…1211`） |
| `candidates/CH-02-CANDIDATE.json` | 发布步骤（Git Data API 无父提交）、记录模板、新会话指令 |
| `PUBLISH-RECORD.json` | 增加批准动作集合与"本版本启用集合"；动作词汇与信封对齐 |
| `HANDOFF-DESIGN.md` / `PILOT-REQUEST.md` / `reports/KH-PILOT-01.md` / `evidence/…log` | 按 R1 重写并追加证据 |
| `TASK.md` / `index.json` | 状态流转（claim → start → submit），未改历史 |

未改动：两仓 main、私有仓既有分支与文件、`PUBLISH-RECORD` 指向的合成 commit、生产 Skill/适配层/配置、真实 Vault、Knowledge Garden。

## 3. 证据（evidence）

| 项 | 结果 |
|---|---|
| 只读领取（真实远端） | `ALLOW\|OK`，payload 1248B / `c42207aa…0bb163d`，信封也已对记录核对，退出 0 |
| 全新工作副本仅凭任务 ID | 复制仓库到全新目录后 `kh-read.ps1` → `ALLOW`，退出 0 |
| 撤回信号 | 记录指向不存在分支 → `REJECT\|E_REVOKED`，退出 10 |
| 错任务 | 记录 task_id 不符 → `REJECT\|E_TASK`，退出 10 |
| 门禁回归 | 16 例 `SUMMARY\|16\|16\|0`，驱动退出 0；判定含原因码与退出码 |
| 隔离 | 真实 Vault `.md` 4723 → 4723；两仓 main 未变；KG 零写入；反向导入零调用 |

原始日志（含账号/邮箱/本机路径）留本地；公开仅脱敏版本见 `.ai/evidence/kh-pilot-01-validation.log`。

## 4. 交付物（artifacts）

- 分支：https://github.com/morerketoko/ai-hub-collaboration/tree/task/KH-PILOT-01/.ai/tasks/KH-PILOT-01
- 报告：https://github.com/morerketoko/ai-hub-collaboration/blob/task/KH-PILOT-01/.ai/reports/KH-PILOT-01.md
- 脱敏证据：https://github.com/morerketoko/ai-hub-collaboration/blob/task/KH-PILOT-01/.ai/evidence/kh-pilot-01-validation.log

## 5. 验收矩阵

| AC | 本轮判定 | 依据 | 缺口 |
|---|---|---|---|
| AC-01 | PARTIAL | 入口 1 个、协议/适配层零修改、真实身份与权限实测 | 本地 Skill 版本盘点未做全 |
| AC-02 | PASS | 固定 commit + 外部记录 + 字节回读一致 | 发布者仍为本地执行端 |
| AC-03 | BLOCKED | 机器等价验证通过（全新副本） | 真实新会话需用户触发 |
| AC-04 | PARTIAL | 哈希/字节/任务/撤回对记录判定；16 例含原因码退出码 | 链接/重解析点未测（本轮无任意路径写入器） |
| AC-05 | PARTIAL | 入库入口禁用归档，不声称可用 | 无合法 KG 测试接口 |
| AC-06 | PARTIAL | 回执补 v1.2 结构；申请集中一次 | 真实单包审批未获 |

## 6. 未完成（not_done）

1. 上游发布第二合成挑战（未执行，候选已固定）。
2. 真实新会话领取（未触发）。
3. 真实 Vault 入库（未授权，保持阻塞；入库端未加固）。
4. 链接/重解析点、并发与恢复类测试（按 R1 推迟）。

## 7. 待决（open_questions）

1. `task/<id>` orphan 私有分支作为合成包位置是否批准；不批准请指定替代通道。
2. 第二挑战是否按"本地固定字节 + 上游搬运同一字节"执行。
3. 公开仓保留合成件 commit 与完整哈希是否可接受。

## 8. 观测（remote_head_sha）

- 接收审查时的观测头：`230cecde16a63b7d14323f6a28030db14cc1e103`（TASK.md 记录）
- 本轮审查头：`7a5e920cc6f024fdfd956b9715f5340a55f9ebd4`
- 本轮成果提交：`3ec58626fd45060f975c2262a8e5d17affb94e62`，推送后 `ls-remote` 一致

## 9. 时间口径说明

上一轮回执 `submitted_at` 写的是写作时间（19:35），实际状态提交在 19:13。本轮以状态提交时间为准（见 frontmatter），不修改过往记录。

## 10. 撤回

本轮不删除任何分支。机制：私有侧删分支 + 公开侧保留记录；固定 commit 可能仍被其它引用取到，因此不声称彻底删除；领取方以 `E_REVOKED`（分支缺失）识别撤回。
