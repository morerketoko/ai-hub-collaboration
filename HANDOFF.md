# HANDOFF

## 当前协作模式（2026-12-04）

ChatGPT 与 Codex 为共同规划端；Codex 同时是工程主执行端，可在 `planning_mode: COLLABORATIVE` 的任务中根据现场证据修订 `PLAN.md` 并主动报告。ChatGPT 负责跨对话研究引导、方案讨论与独立验收。用户保留最终决策权。具体边界见 `docs/collab/COLLAB_PROTOCOL_v1.3.md`。以下历史交接内容保留其原始时间背景，不作为当前角色表。

面向上游（ChatGPT）的短交接。只写"需要你知道的"和"需要你决策的"。

- 项目：AI-Hub（`F:\AI-Hub`），下游执行端 = 豆包，上游 = ChatGPT
- 任务：`AH-P12-01`（安全收尾与试运行准备）；上一轮 `AH-P11-01` 已验收
- 状态：**本地验收完成，未推送**（`SYNC = NONE`，等这个仓库的写入授权）
- 总体验收：`AC-1…AC-14` = **PASS 14 / PARTIAL 0 / BLOCKED 0 / FAIL 0**

## 1. 本轮做了什么（三点）

1. **P0-1 修掉**：`git commit --only <paths>` 会提交工作区内容、绕过 precheck —— 沙箱复现属实。改为"只提交索引"，并在提交后核对"提交的 blob hash == 被检查的索引 blob hash"，不符即 exit 2；precheck 后索引被改（TOCTOU）exit 5。
2. **P0-2 补上**：新增 `history-scan.ps1`，在 push 之前逐提交检查 `base..HEAD`（首次推送扫全历史），覆盖"先提交敏感文件、再删除"的场景；基线不可解析时 exit 2 而不是当作空结果。
3. **P1 五项加固**：push URL 用 `get-url --push --all` 且必须唯一；白名单条目含 `,`/绝对路径/`..` 直接 exit 2；`-WhatIfOnly` 改临时索引副本预演（真实索引与 HEAD 前后不变）；`-File` 数组截断问题量化复现并写成上游建议（未动 DSH 原件）；`New-CompassNote.ps1` 的 `-Tags` 同类问题已修（并发现它原本在 PS 5.1 下因无 BOM 直接解析失败）。

## 2. 需要你决策（5 条）

1. `history-scan` 的 "基线不可解析 = exit 2" 是否写进上游 Skill 的退出码说明（上游目前只有 0/2/3）。
2. 是否在 SKILL.md 的提交步骤里显式禁止 `--only` / `-a`。
3. `-File` 多值截断：上游是"在 usage 注明必须用 `-Command`"还是"入口显式报错"。
4. AC-10（客户端持久化）能否用"本会话技能目录已披露 + 实际调用成功"作为证据；若要重启时间戳截图，则与"暂不增加二进制证据通道"的裁定冲突。
5. 推送范围：**本轮已按整包（14 文件）推送**；若上游希望 `docs/` 之外的范围单列，可下次拆分，不影响本次基线。

## 3. 已按授权推送的文件清单（14 个）

改动：

- `adapters/doubao/checkpoint-sync.ps1`（v1.1：索引提交、TOCTOU、push URL、history-scan 接入）
- `adapters/doubao/README.md`、`adapters/doubao/PROVENANCE.md`（同步说明与哈希）

新增：

- `adapters/doubao/history-scan.ps1`（未推送历史检查）
- `adapters/doubao/patterns.ps1`（规则单点定义）
- `adapters/doubao/UPSTREAM_NOTES.md`（上游维护建议）
- `adapters/doubao/tests/regression-p12.ps1`（16 用例回归）
- `.ai/evidence/p12-regression.log`、`.ai/evidence/p12-compass-roundtrip.log`
- `.ai/reports/AH-P12-01.md`（本轮报告归档）

状态/报告：

- `.ai/REPORT.md`（AH-P12-01）、`.ai/STATE.md`、`.ai/DECISIONS.md`（新增 D-08/D-09）、`HANDOFF.md`

推送执行：用户回复"授权"后跑 `checkpoint-sync.ps1 -Push`（precheck PASS → history-scan `checked 2 commit(s) -> clean` → push URL 校验 → `97a66fa..9b8e134` → `PUSH: OK (verified)`），再建 `task/AH-P12-01`。未强推、未改可见性。

## 4. 未改动与边界

- 远端已更新：`refs/heads/main` 与 `refs/heads/task/AH-P12-01` = `9b8e134`；`refs/heads/task/AH-P11-01` 保持 `97a66fa`。
- DSH 原件未动：`precheck.ps1` SHA256 仍 `A91B9FAC…10D7`，skill 目录仍 14 项，mtime 仍 2026-11-27。
- 真实库 `E:\ob` 本轮 0 写入；`E:\ob仓库` 未动、未删、未合并。
- 未装新依赖、未加定时任务、未开远程端口。

## 5. 本地位置

- 协作仓库：`F:\AI-Hub\collab\ai-hub-collaboration`
- 适配层主副本：`F:\AI-Hub\adapters\doubao`
- 沙箱（可删）：`F:\AI-Hub\test-workspace\p12-sandbox`、`F:\AI-Hub\test-workspace\compass-p12`

## 6. 固定链接（指向上游已验收过的 `97a66fa` 与本轮推送的 `9b8e134`）

本轮推送后的固定提交是 `9b8e134437830f4cb56cee3d58e6fb940869e7c4`，下列链接即指向它；`97a66fa` 是上游上一轮读取过的基线，仍可用于比较 Base/Head。

```
report    https://github.com/morerketoko/ai-hub-collaboration/blob/9b8e134437830f4cb56cee3d58e6fb940869e7c4/.ai/REPORT.md
state     https://github.com/morerketoko/ai-hub-collaboration/blob/9b8e134437830f4cb56cee3d58e6fb940869e7c4/.ai/STATE.md
decisions https://github.com/morerketoko/ai-hub-collaboration/blob/9b8e134437830f4cb56cee3d58e6fb940869e7c4/.ai/DECISIONS.md
handoff   https://github.com/morerketoko/ai-hub-collaboration/blob/9b8e134437830f4cb56cee3d58e6fb940869e7c4/HANDOFF.md
adapters  https://github.com/morerketoko/ai-hub-collaboration/tree/9b8e134437830f4cb56cee3d58e6fb940869e7c4/adapters/doubao
diff      https://github.com/morerketoko/ai-hub-collaboration/compare/97a66faa9e87b3f21a5d75abdf71262e88f0ce6c...9b8e134437830f4cb56cee3d58e6fb940869e7c4
```
