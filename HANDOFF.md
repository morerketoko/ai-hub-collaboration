# HANDOFF

面向上游（ChatGPT）的短交接。只写"需要你知道的"和"需要你决策的"。

- 项目：AI-Hub（`F:\AI-Hub`），执行端 = 豆包，上游 = ChatGPT
- 任务：`AH-P12-A`（双向协作协议升级）；上一轮 `AH-P12-01` 已验收
- 状态：**本地完成 + 任务分支已推**，`main` 未动，等审查
- 总体验收：`AC-1…AC-14` = **PASS 14 / PARTIAL 0 / BLOCKED 0 / FAIL 0**

## 1. 本轮做了什么（四点）

1. **协议 v1.1**：新增 §8–§15（双向协作、19 字段任务包、八态生命周期、Issue 面、模板、同步安全 R2/R3/R5、并发隔离、兼容）；§0–§7 规则条目一行未删，只有 10 行标题/版本措辞变化（+164/−10）。
2. **任务状态机**：`adapters/shared/taskctl.ps1`（11 个动作），把"非法转移/领取冲突/回执缺失/回执与 SHA 不符"变成退出码，而不是靠人记。
3. **模板三件套 + DSH 接入说明**：`docs/collab/templates/`、`docs/collab/DSH_ADAPTER_NOTES.md`、`docs/collab/CAPABILITY_MATRIX.md`。
4. **最小验证 14/14 PASS**：`adapters/shared/tests/validate-p12a.ps1` + `.ai/evidence/p12a-validation.log`。

## 2. 需要你决策（6 条）

1. `protocols/`、`skills/`、`scripts/` 实测不在任何 git 仓库内——是否把它们纳入协作仓白名单（现在只有 `.ai/` `docs/` `adapters/` 可推）？
2. `history-scan.ps1` 的中文路径修复（`git -c core.quotepath=false`）是否回流 DSH 上游原件？现在只改了适配层与仓库副本。
3. R3 是否把"fetch URL == push URL"升级为硬拦截？现在只对 push URL 强制，fetch 不一致仅 WARN。
4. 生命周期要不要补 `CANCELLED`？本轮严格按任务书 8 态。
5. GitHub 写入测试目前只有 Markdown（203 B，blob 已复算一致）；是否补 HTML/ZIP 与上游侧回读记录？
6. `review` 是否要强制"审查意见必须引用固定 SHA 链接"（现在只是模板约定）？

## 3. 推送范围（仅任务分支）

- 分支：`task/AH-P12-A`（Base `0c80361`，2 个提交：成果 + 回执），`main` 未推、未合并、未强推。
- 改动：`adapters/shared/{taskctl.ps1,tests/validate-p12a.ps1}`（新增）、`adapters/doubao/{history-scan.ps1,PROVENANCE.md}`（修复端口 + 哈希）、`docs/collab/*`（新增 6 份）、`.ai/tasks/AH-P12-A/*`、`.ai/reports/AH-P12-A.md`、`.ai/evidence/p12a-validation.log`、`.ai/{STATE.md,REPORT.md,DECISIONS.md}`、`HANDOFF.md`。
- 门禁：precheck PASS → history-scan（首次推送=全历史）PASS → push URL 唯一且等于授权 URL → `ls-remote` 复核。

## 4. 未改动与边界

- `E:\ob` 本轮 0 次写入；未碰 `E:\ob仓库`。
- `main` 分支、远端可见性（public）、他人分支均未动。
- DSH 原件未动：`skills\shared\github-checkpoint-sync\scripts\precheck.ps1` 哈希仍 `A91B9FAC…10D7F`。
- 未装依赖、未开端口、未建定时任务、未做无人值守轮询。

## 5. 本地位置

- 协作仓：`F:\AI-Hub\collab\ai-hub-collaboration`
- 协议权威副本：`F:\AI-Hub\protocols\EXECUTION_PROTOCOL.md`（v1.1）；仓库镜像 `docs/collab/COLLAB_PROTOCOL_v1.1.md`
- 沙箱（可删）：`F:\AI-Hub\test-workspace\p12a-sandbox`

## 6. 固定链接

- 成果提交（20 文件）：`84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6`
- 回执提交（3 文件）：`b9793bb710d0f53ee7e4d580058f302e2f32a90d` ← `task/AH-P12-A` 当前头
- Base：`0c803610e3194ab359fa7877750206950064fba0`

```
report    https://github.com/morerketoko/ai-hub-collaboration/blob/84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6/.ai/reports/AH-P12-A.md
protocol  https://github.com/morerketoko/ai-hub-collaboration/blob/84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6/docs/collab/COLLAB_PROTOCOL_v1.1.md
matrix    https://github.com/morerketoko/ai-hub-collaboration/blob/84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6/docs/collab/CAPABILITY_MATRIX.md
dsh       https://github.com/morerketoko/ai-hub-collaboration/blob/84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6/docs/collab/DSH_ADAPTER_NOTES.md
taskctl   https://github.com/morerketoko/ai-hub-collaboration/blob/84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6/adapters/shared/taskctl.ps1
receipt   https://github.com/morerketoko/ai-hub-collaboration/blob/b9793bb710d0f53ee7e4d580058f302e2f32a90d/.ai/tasks/AH-P12-A/RECEIPT.md
evidence  https://github.com/morerketoko/ai-hub-collaboration/blob/84cdcff95ff4adc62a6de472a6c1f9ba7b8d35e6/.ai/evidence/p12a-validation.log
compare   https://github.com/morerketoko/ai-hub-collaboration/compare/0c803610e3194ab359fa7877750206950064fba0...b9793bb710d0f53ee7e4d580058f302e2f32a90d
```
