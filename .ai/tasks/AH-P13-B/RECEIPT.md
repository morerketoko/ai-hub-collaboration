---
task_id: AH-P13-B
status: SUBMITTED
result: PARTIAL
base_sha: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
artifact_sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
branch: task/AH-P13-B
executor: doubao
submitted_at: 2026-11-28T15:20:00+08:00
changed:
  - path: .ai/reports/AH-P13-B.md
    note: R1 修订，更正 4 处结论，新增 §8 脱敏事件与状态证据
  - path: .ai/tasks/AH-P13-B/incremental-proposal.md
    note: 全部 SHA 扩为 40 位；DW-03 补 TOCTOU/CAS 边界；证据等级与迁移依赖更正
  - path: .ai/evidence/AH-P13-B-validation.log
    note: 追加 [R1] 段：扫描范围、命中、凭据 0、基线存量 378/46
  - path: .ai/tasks/AH-P13-B/privacy-remediation.md
    note: 新增：泄漏范围（commit/blob/行）、复核方法、owner 决策选项
  - path: .ai/tasks/AH-P13-B/TASK.md
    note: 状态 SUBMITTED（生命周期由 taskctl 写入）
evidence:
  - path: .ai/evidence/AH-P13-B-validation.log
    sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
  - path: .ai/tasks/AH-P13-B/REVIEW.md
    sha: d69aaf555bd7ad0cf6e5b8710925fe4086169e66
artifacts:
  - path: .ai/reports/AH-P13-B.md
    sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
  - path: .ai/tasks/AH-P13-B/incremental-proposal.md
    sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
  - path: .ai/tasks/AH-P13-B/privacy-remediation.md
    sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
  - path: .ai/evidence/AH-P13-B-validation.log
    sha: 928dac7fd2cfa220cce1d0363a76caa577d40376
sync:
  local_commit: 928dac7fd2cfa220cce1d0363a76caa577d40376
  remote_push: task/AH-P13-B pushed; ls-remote 928dac7 读回；history-scan exit 0
workspace_state: clean
not_done:
  - 公开历史 1 提交 2 行路径仍在（未重写，需 owner 决策）
  - 基线存量 46 文件 378 处路径未处置（超出本任务 allowed_scope）
  - 经验未在第二端独立复跑，证据等级仍为 E2
  - 可迁移能力仅声明级核对，未装载、未分发、未实测
  - 真实接手演练未做（仅模板与历史案例）
  - video-note-exporter 同名不同哈希未定版
open_questions:
  - 历史暴露选 A 保留 / B 一次性重写 / C 归档分支 / D 仅前向治理，由 owner 裁定
  - 是否批准把 DW-01/04/06/09/12 合并进 memory 分册
  - DW-07/08 是否与生产启用一并批准
---

# AH-P13-B 回执（R1）

## 1. 结论

按 `REVIEW.md`（`d69aaf555bd7ad0cf6e5b8710925fe4086169e66`，CHANGES_REQUESTED）完成修订：公开历史脱敏范围已定位到 commit/blob/行并说明不可消除；12 条经验补齐 40 位 SHA、证据等级、适用版本与失效条件，更正 4 处误导性结论；回执按 v1.2 补齐 12 组字段并记录真实状态链。

结果维持 **PARTIAL**：AC-6 由 FAIL 改为 PARTIAL（补救已提交，历史暴露待 owner 决策），AC-7 亦为 PARTIAL（首周期缺独立 RUNNING 提交，已如实说明不回填），AC-5 仅模板层满足。

## 2. R1 修订对照

| REVIEW 要求 | 处置 | 证据 |
|---|---|---|
| 安全优先：报告泄露范围、commit/blob、是否含凭据，不复现原路径 | `privacy-remediation.md` §1：1 提交 / 1 文件 / 1 blob / 第 3、134 行；凭据模式 0 | 同文件；证据 [R1-1] |
| 复核所有新增提交及当前文件 | base..HEAD 8 提交逐 blob 扫描；当前 6 文件复扫 0 | 证据 [R1-1] |
| 不重写历史、不强推、不改可见性 | 无 filter/rebase/amend/force push；`main` 未变 | 证据 [R1-3] |
| 追加脱敏不能宣称消除历史 | 明确写入报告 §8.2 与 remediation §1 | `AH-P13-B.md` §8 |
| 补完整 SHA、等级、版本、失效条件 | 9 个短 SHA 扩为 40 位；删 E2+；DW-03/09/12 更正 | 提案 R1 说明 + 各条 |
| 修正误导结论（DW-03/CAS、P12-D PASS） | DW-03 增 TOCTOU/last-writer-wins；P12-D 改为执行端自评、任务 SUBMITTED | 提案 DW-03/DW-09/DW-12 |
| 核对 v1.2 回执、状态、索引 | 本回执 12 组字段齐全；状态链见 §3；执行 `taskctl index` | 本文件 §3 |
| 保留原提交、不伪造 RUNNING | 首周期 RUNNING 仅存于 `32ce826` 快照；R1 先落独立 RUNNING `2613799c36a585de54b34e706b9e52c0e6bf0a2f` | 证据 [R1] |
| result 维持 PARTIAL | 维持；AC-6/AC-7 降为 PARTIAL | 报告 §9 |

## 3. 状态链（不伪造）

1. `PENDING` — `4aa972f57ab26057719cb1927bf8403e1143e7cd`（任务发布）
2. `CLAIMED` — `8ac96a1a06930708326893cbd2e2b30371902367`（claim，含实时远端核验）
3. `RUNNING`（首周期）— 无独立提交，仅存在于成果提交 `32ce826b7382aabbe797e0fef8d0be8ef964070d` 的 TASK.md 快照
4. `SUBMITTED` — `85a6746b4a7690be9489574cc6203ed81c681b4f`
5. `CHANGES_REQUESTED` — `d69aaf555bd7ad0cf6e5b8710925fe4086169e66`（issuer 审查）
6. `RUNNING`（R1）— `2613799c36a585de54b34e706b9e52c0e6bf0a2f`，先于任何修订文件落盘
7. `SUBMITTED`（本次）— 由 TASK.md 记录

第 3 步是流程偏差：当时 `start` 未单独提交。不补造、不重排历史；R1 起改为状态提交与成果提交分离。

## 4. 三 SHA

| 角色 | 值 |
|---|---|
| 基线 `base_sha` | `534a9a024360ebd6c9bf5dc6e8651ca65d46270c` |
| 成果 `artifact_sha` | `928dac7fd2cfa220cce1d0363a76caa577d40376` |
| 回执提交 `receipt_sha` | 由 `TASK.md` 外部记录（回执内不写，避免自引用） |
| 远端观测 `remote_head_sha` | 推送后 `ls-remote` 记录于 `TASK.md` |

## 5. 边界确认

- 未上传聊天原文、凭据、私人路径、私有仓链接；公开只含 commit/blob 前缀与行号。
- 未读取任何会话库；未扩大聊天访问范围。
- 未写 `memory/`、未改 `_registry.json`、未执行 `Sync-Skills.ps1 -Apply`、未安装技能、未建定时任务。
- 未合并 `main`、未强推、未删分支、未改可见性；`main` = `0c803610e3194ab359fa7877750206950064fba0`。
- `history-scan` exit 0 仅代表"待推提交干净"，不代表历史已合规。

## 6. 待上游

1. 历史暴露处置：A 保留 / B 一次性重写并通知协作方 / C 归档分支 / D 仅前向治理，四选一由 owner 决定。
2. 是否合并 DW-01/04/06/09/12；DW-07/08 是否与生产启用一并批准。
3. `video-note-exporter` 定版（hub vs DSH 副本）。
