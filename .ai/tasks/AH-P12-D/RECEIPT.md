---
task_id: AH-P12-D
status: SUBMITTED
result: PARTIAL
base_sha: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
artifact_sha: ff0815db0edb4b2b473a03493ea7024c57ab46a1
branch: task/AH-P12-D
executor: doubao
submitted_at: 2026-11-28T04:20:00+08:00
sync:
  local_commit: ff0815db0edb4b2b473a03493ea7024c57ab46a1
  remote_push: scheduled after this receipt commit
workspace_state: clean
---

# AH-P12-D 回执

## 1. 结论

豆包侧完成本轮三件事并交付：**常驻规则落到实际生效层**（会话注入的偏好记忆，5 条 ≤50 字规则 + 备份 + 逐条回滚）、**中文 PowerShell 脚本 5.1 兼容修复**（补 BOM，双宿主实跑）、**剩余验收补齐**（领取前实时远端核验、双 clone 竞争、NONE/普通任务零写入、敏感内容与 URL 不一致拒收）。

结果 **PARTIAL**：12 项验收中 10 项 PASS，2 项 PARTIAL——AC-02（"全新豆包会话仅凭任务 ID 触发"需独立新会话，本会话自证不成立）与 AC-10（DSH 新会话必须由 DSH 自身跑，豆包不代测）。两项都给了可执行的最小测试步骤，不虚报 PASS。

回归：`validate-p12d.ps1` 11/11 PASS、`validate-p12a.ps1` 31/31 PASS，**5.1 与 7 两个宿主都实跑通过**（exit 0）。

## 2. 验收矩阵

| AC | 要求 | 结果 | 证据 |
| --- | --- | --- | --- |
| AC-01 | 定位常驻指令机制并备份保留原规则 | PASS | `docs/collab/DOUBAO_STANDING_RULES.md` §1–3；备份 `F:\AI-Hub\backups\doubao-standing-instructions-20261128-032638.json`（1,393 B，含 before/after 与 rollback） |
| AC-02 | 全新豆包会话仅凭任务 ID 触发 | **PARTIAL** | 机制已写入且本会话可见（`<user-preferences>` 注入 5 条）；"全新会话"无法自证，测试协议见 STANDING_RULES §4 |
| AC-03 | 已授权任务自动回执并远端回读 | PASS | 本轮 claim→start→（成果）→submit→push→`ls-remote` 全链路无二次询问；`claimed_at 03:19:21`、领取提交 `7a0fa4d` 回读一致 |
| AC-04 | 普通任务与 NONE 无远端写入 | PASS | `validate-p12d.ps1` D4/D5：NONE 全流程后裸仓 refs 逐字相同；无 `.ai/tasks` 的普通目录 refs 不变 |
| AC-05 | 中文脚本 5.1/7 兼容 | PASS | 修前 5.1 解析错误 `taskctl.ps1` 35 条、`validate-p12a.ps1` 13 条；补 BOM 后 5.1 与 7 均 0 错，两套回归双宿主全 PASS（D9 + 报告 §4） |
| AC-06 | 领取前实测远端 SHA，推送回读后才开工 | PASS | `claim` 新增 `ls-remote` 实时核验；D1 输出 `live remote verified`；D2 证明"跟踪引用已同步但远端前进"必被拦（`E_SYNC_STALE`）；D3 远端分支被删 `E_SYNC_UNVERIFIED` |
| AC-07 | 双 clone 同 PENDING 基线竞争，败方零执行 | PASS | D8：A push exit 0、B exit 3；`exec-A.marker` 有 / `exec-B.marker` 无 |
| AC-08 | 敏感内容与 fetch/push URL 不一致分别被拒 | PASS | D6 伪造凭据 → `checkpoint-sync -Stage -Commit` exit 3、HEAD 不变；D7 `set-url --push alt.git` → `-Push` exit 4、origin 与 alt 均无新 ref |
| AC-09 | 三 SHA/固定版本/任务发现/反馈回归 | PASS | `validate-p12a.ps1` 31/31；`taskctl show`/`index` 输出与 TASK.md 一致（D10）；固定版本链接见 §5 |
| AC-10 | 真实 DSH 新会话证据 | **PARTIAL** | 不能代测。最小指令已给：DSH 新会话发 `AH-P12-D`，看是否读 `task/AH-P12-D` 并只回报 ID/状态/SHA |
| AC-11 | 不影响既有 Skills/知识库/他端/main | PASS | 新增独立 Skill 0；`E:\ob` 0 次写入；DSH 副本未改；远端 `main` 仍 `0c80361`、`task/AH-P11-01` 仍 `97a66fa`（D11） |
| AC-12 | 脱敏交付、回滚说明、剩余缺口与冻结建议 | PASS | 报告 §7–§11；脱敏由 `precheck.ps1` fail-closed 保证（14 文件 PASS）；回滚见 STANDING_RULES §3 与报告 §9 |

## 3. 改动清单

| 路径 | 动作 | 说明 |
| --- | --- | --- |
| `adapters/shared/taskctl.ps1` | 修改 | +UTF-8 BOM；`claim` 增加 `ls-remote` 实时核验与 `E_SYNC_UNVERIFIED` |
| `adapters/shared/tests/validate-p12a.ps1` | 修改 | +BOM；夹具裸仓 `HEAD→main`、原生调用 EAP 局部降级（测试专用） |
| `adapters/shared/tests/validate-p12d.ps1` | 新增 | 11 项回归（领取核验/竞争/零写入/拒收/5.1） |
| `docs/collab/DOUBAO_STANDING_RULES.md` | 新增 | 机制结论、5 条规则原文、备份与回滚、AC-02 测试协议 |
| `docs/collab/DSH_ADAPTER_NOTES.md` | 修改 | §3 补 3 个 5.1 坑（无 BOM、stderr 当异常、`-Command` 引号剥离） |
| `adapters/doubao/PROVENANCE.md` | 修改 | 追加本轮回溯表（前后哈希、语义 diff、DSH 副本未改） |
| `.ai/reports/AH-P12-D.md` | 新增 | 11 节报告（AC 矩阵、复现数字、未覆盖、待决策） |
| `.ai/evidence/p12d-validation.log` | 新增 | pwsh 7 逐条 `cmd -> exit`，`RESULT: PASS` |
| `.ai/evidence/p12a-validation.log` | 更新 | 本轮复跑 31/31 |
| `.ai/STATE.md` | 修改 | 头部改写为本任务版，更正记录追加 3 条 |
| `.ai/DECISIONS.md` | 修改 | 追加 D-16..D-18 |
| `HANDOFF.md` | 重写 | 面向本任务的 6 节交接 |
| `.ai/tasks/AH-P12-D/RECEIPT.md` | 新增 | 本回执 |
| `.ai/tasks/AH-P12-D/TASK.md`、`.ai/tasks/index.json` | 更新 | 状态与三 SHA（回执后由 commit-3 回填） |

仓库外改动：豆包偏好记忆新增 5 条（含 ID 与回滚命令的备份留在 `F:\AI-Hub\backups\`，**不入库**）。未改：main、共享协议正文、`checkpoint-sync.ps1`、`precheck.ps1`、`history-scan.ps1`、DSH 已安装副本、Obsidian 库、他端未被提交的工作。

## 4. 证据

- 双宿主实跑：`pwsh -File tests\validate-p12d.ps1` exit 0（11/11）；`powershell.exe -NoProfile -ExecutionPolicy Bypass -File` 同脚本 exit 0（11/11）；`validate-p12a.ps1` 同法两宿主 31/31。
- 门禁：`checkpoint-sync -Stage -Commit` 14 文件 `[ok]`，`RESULT: PASS`，提交后逐文件 blob 对账通过。
- 负面用例样本在源码中拆字面量拼接，避免门禁扫描本仓库时自反误报；运行时字面量不变。

## 5. 成果与 SHA

- 基线：`534a9a024360ebd6c9bf5dc6e8651ca65d46270c`
- 成果提交（artifact）：`ff0815db0edb4b2b473a03493ea7024c57ab46a1`
- 回执提交（receipt）：本文件所在提交（见 TASK.md `receipt_sha`）
- 远端观测（remote_head）：推送后 `ls-remote` 结果（见 TASK.md `remote_head_sha`，应为本分支推送后的头）

固定版本链接（把 `ff0815d` 换成 artifact_sha）：

- 报告 `https://github.com/morerketoko/ai-hub-collaboration/blob/ff0815db0edb4b2b473a03493ea7024c57ab46a1/.ai/reports/AH-P12-D.md`
- 规则 `https://github.com/morerketoko/ai-hub-collaboration/blob/ff0815db0edb4b2b473a03493ea7024c57ab46a1/docs/collab/DOUBAO_STANDING_RULES.md`
- 脚本 `https://github.com/morerketoko/ai-hub-collaboration/blob/ff0815db0edb4b2b473a03493ea7024c57ab46a1/adapters/shared/taskctl.ps1`
- 新测试 `https://github.com/morerketoko/ai-hub-collaboration/blob/ff0815db0edb4b2b473a03493ea7024c57ab46a1/adapters/shared/tests/validate-p12d.ps1`
- 证据 `https://github.com/morerketoko/ai-hub-collaboration/blob/ff0815db0edb4b2b473a03493ea7024c57ab46a1/.ai/evidence/p12d-validation.log`

## 6. 未完成项

- AC-02、AC-10 两项 PARTIAL（见他端执行，步骤已给）。
- `git worktree` 双开并发未实测（用双 clone 做等价竞争），是否必须实测待裁定。
- HTML/ZIP 写入测试归属上游，本轮未涉及。

## 7. 待上游决策

1. `claim` 的实时核验是否也在 `submit` 前强制一次；
2. `E_SYNC_UNVERIFIED`、`E_SYNC_STALE` 是否在协议 §13 各单列；
3. 常驻规则以"偏好记忆 5 条"承载是否可接受（应用级自定义指令在服务端，执行端无写权限）；
4. `worktree` 并发是否必须实测；
5. `validate-p12d.ps1` 是否与 `taskctl.ps1` 一并作为共享回归基线长期维护。

## 8. 同步状态

- `SYNC=CHECKPOINT`，仅 `task/AH-P12-D`；push URL 与 fetch URL 一致且唯一（`https://github.com/morerketoko/ai-hub-collaboration.git`）。
- 提交顺序：成果（`ff0815d`）→ 回执 → 状态与索引 → 推送 → `ls-remote` 回读。
- 未推 main、未强推、未合并、未建 PR、未改可见性、未清理他端改动。
