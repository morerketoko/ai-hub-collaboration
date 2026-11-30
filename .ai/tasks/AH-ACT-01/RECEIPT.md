---
task_id: AH-ACT-01
status: SUBMITTED
result: PARTIAL
base_sha: 0c803610e3194ab359fa7877750206950064fba0
artifact_sha: 6ff68298677f96aeef6cd7c287788f7b8d958519
artifact_repo: morerketoko/ai-hub-collaboration
artifact_branch: task/AH-ACT-01
branch: task/AH-ACT-01
executor: doubao
submitted_at: 2026-11-30T17:42:00+08:00
sync:
  local_commit: 6ff68298677f96aeef6cd7c287788f7b8d958519
  remote_push: task/AH-ACT-01（R1 门禁后推送，回读值见 §R1.5）
  production_sync: disabled
workspace_state: clean
---

# AH-ACT-01 回执

## 1. 结论

**PARTIAL**。私有活动收件箱已建立并跑通"无 Task ID 上报"的最小闭环；豆包端合成探针端到端通过。未完成：Codex 实际上报（本机 CLI 启动失败）、DSH 运行态验证。

- AC-1 / AC-2 / AC-3 / AC-4 / AC-6：**PASS**
- AC-5：**PARTIAL**（豆包 PASS；Codex UNVERIFIED；DSH 未实跑；未模拟任何端）

## 2. 交付元数据

| 项 | 值 |
|---|---|
| 成果提交 | `a2aedfd6ac8bfdb3746a40e8706c0ce33e52648a`（`task/AH-ACT-01`，4 文件） |
| 基线 | `0c803610e3194ab359fa7877750206950064fba0` |
| 领取提交 | `260f2cbd`（claim 前 `ls-remote` 与本地跟踪引用一致） |
| 私有活动仓 | `morerketoko/ai-hub-activity`（private，默认分支 `activity-home`） |
| 私有仓固定提交 | `1bd90d4960e36a478487e87a5c213316126ac437`（初始化）、`d5d3b54df2bac6fad97615e6dd393faef8824d57`（探针记录） |
| 合成探针 | `https://github.com/morerketoko/ai-hub-activity/issues/1`（`[TEST]`，已关闭，历史保留） |
| 公开交付 | `ACTIVITY-PROTOCOL.md`、`.ai/reports/AH-ACT-01.md`、`.ai/evidence/AH-ACT-01-validation.log` |

## 3. 验收对照

| AC | 结论 | 证据 |
|---|---|---|
| AC-1 | PASS | 建前枚举 0 命中 + API 404；建后 `private=true`、`default_branch=activity-home`、`has_issues=true`、`has_wiki/has_projects=false`；`branches=[activity-home]`；未改既有仓可见性（E3/E4/E6/E13） |
| AC-2 | PASS | `ai-hub-activity#1` 创建并逐字段回读；复用 `gh`；活动仓无分支/无提交；协作仓 `main` 未动（E7/E8/E17） |
| AC-3 | PASS | 本任务自身走 `taskctl claim/start → submit`；活动规则明示不授予领取/验收；`related_task` 仅主题关联（协议 §7） |
| AC-4 | PASS（含说明） | 豆包 2 条偏好（既有 7 条不变，备份留档）；Codex/DSH `AGENTS.md` 追加且 `prefix_intact=True`；四类行为实测：普通聊天零 Issue、敏感 exit 3、离线 exit 2 留稿、同键重试 exit 0 不重复（E9/E10/E11/E15） |
| AC-5 | PARTIAL | 豆包真实探针 PASS；Codex CLI 启动失败（模型目录 JSON 缺字段）→ UNVERIFIED，未代写、未模拟；DSH 未实跑（E16） |
| AC-6 | PASS | 仓/分支/两提交/探针 URL 固定；部署范围=3 端追加+2 条偏好；回滚见 §6；公开仓无私有正文；`main`/`task/AH-P14-01`/`task/AH-SR-02` SHA 未变（E14/E17） |

## 4. 变更清单

**公开仓（本任务分支）**

| 路径 | 动作 |
|---|---|
| `.ai/tasks/AH-ACT-01/ACTIVITY-PROTOCOL.md` | 新增（公开脱敏规则入口与边界） |
| `.ai/reports/AH-ACT-01.md` | 新增（报告与 AC 矩阵） |
| `.ai/evidence/AH-ACT-01-validation.log` | 新增（E1–E19 脱敏命令与回读） |
| `.ai/tasks/AH-ACT-01/TASK.md` | 更新（claim/start/submit 状态与 SHA） |
| `.ai/tasks/index.json` | 更新（索引生成） |

**私有仓 `ai-hub-activity`（活动内容，不复制进公开仓）**

| 路径 | 动作 |
|---|---|
| `README.md` / `ACTIVITY-RULES.md` | 新增 |
| `.github/ISSUE_TEMPLATE/activity.yml` | 新增（固定字段表单） |
| `scripts/new-activity.ps1` | 新增（创建+回读+去重+脱敏拒绝+离线留稿） |
| `probe/PROBE-20261130.md` | 新增（探针记录） |

**本机规则（不入库，带备份）**

| 端 | 变更 |
|---|---|
| 豆包 | 偏好记忆 +2（`p1_AQUaHDZ2n9c`、`p1_AQYRNZ5_npk`），既有 7 条未改 |
| Codex | 全局 `AGENTS.md` 追加 1 节（1500→1964 字符，原内容前缀保留） |
| DSH | `AGENTS.md` 追加 1 节（10083→10567 字符，原内容前缀保留） |

## 5. 推送与回读

- 公开仓：仅推 `task/AH-ACT-01`，未推 `main`；非快进即停；推送后 `ls-remote` 回读值见 §7。
- 私有仓：`activity-home` 远端 = 本地 = `d5d3b54df2bac6fad97615e6dd393faef8824d57`。

## 6. 回滚

1. 豆包：`manage_preference deactivate` 两条活动偏好。
2. Codex / DSH：按本地备份还原 `AGENTS.md` 或删除追加整节。
3. 停止向活动仓发 Issue；探针已关闭、保留历史；不删仓、不改可见性。

## 7. 未完成与待上游

1. Codex 实际上报（UNVERIFIED）：需在 Codex 新会话按报告 §5.1 的最短语句触发一次；本机 CLI 当前无法启动（模型目录 JSON 校验失败），未修该配置（超出授权）。
2. DSH 运行态未验证：只做了规则文件追加。
3. 豆包"新会话识别"未独立验证（执行端自证不成立）。
4. 上游决策：是否接受活动 Issue 不建分支/不提交 main 的最小实现；是否另定归档节奏（本任务未建自动化）。

## 8. 边界声明

未改 `main`、未合并、未强推、未删除历史、未改任何仓可见性；未扩大令牌/MCP 权限；未安装服务/依赖、未建定时任务；未上传真实路径、机器标识、账号、凭据、会话、截图或私人知识。公开仓仅脱敏工程证据。

# R1 修订回执（2026-11-30）

本轮响应 `REVIEW.md` R1（`CHANGES_REQUESTED`）：修复目标仓未锁定与拒绝草稿保存原文两项阻塞；R1-2 已由审查方 §9 撤回，仍补逐样本回归。任务整体结果保持 **PARTIAL**（跨端运行态未验证）。

## R1.1 结论

R1-AC1～R1-AC6 **6/6 PASS**；活动上报器 v0.2 已可锁定唯一私有目标并 fail-closed，拒绝草稿不再保存原文。

## R1.2 交付元数据

| 项 | 值 |
|---|---|
| 本轮成果提交 | `6ff68298677f96aeef6cd7c287788f7b8d958519`（`task/AH-ACT-01`，4 文件） |
| 本轮基线 | `e0a77d8d6005097bf35539889ca13c0cf3419a89`（R1 审查头） |
| 私有仓修复提交 | `1d874f2469b7b655f4da9eb0376a4439f2e1ae1b`（`activity-home`，6 文件） |
| R1 合成探针 | `https://github.com/morerketoko/ai-hub-activity/issues/2`（TEST，已关闭） |
| 回归测试 | `tests/run-negative-tests.ps1` → 16/16 PASS（mock gh，无网络） |

## R1.3 修改内容

1. `scripts/new-activity.ps1` v0.2：删除 `-Repo`；目标常量化；创建前 `gh api` 断言 `full_name` 精确相等且 `private=true`；失败一律 exit 4 且不创建。
2. 脱敏命中草稿改为仅元信息（event_key/时间/类别/提示），不写原文；离线草稿只保留已通过脱敏的正文。
3. 退出码统一：0/2/3/4。
4. 去重改为枚举最近 200 条 Issue 本地比对 `event_key`（新发现：搜索索引延迟会导致重复创建，实测 #3）。
5. 新增 `tests/mock-gh.ps1`、`tests/run-negative-tests.ps1`；`ACTIVITY-RULES.md`、`README.md`、`probe/PROBE-20261130-R1.md` 同步更新。

## R1.4 R1 验收对照

| 标准 | 结论 | 证据 |
|---|---|---|
| R1-AC1 非目标仓联网前拒绝 | PASS | 无 `-Repo` 参数；T1a/T1b |
| R1-AC2 发送前存在且 private | PASS | T2–T5 均 exit 4、create=0 |
| R1-AC3 路径/UNC/POSIX/邮箱/令牌拦截 | PASS | T6–T12 逐样本 exit 3，无原文 |
| R1-AC4 拒绝草稿无原文；放行草稿可重试 | PASS | T6–T12 `rawInDraft=False`；T15 |
| R1-AC5 负向无错误提交 + 固定目标探针可用 | PASS | T2–T5 create=0；#2 创建+回读；同 key DUPLICATE |
| R1-AC6 更新私有规则/脚本/探针；公开仅脱敏；不改 main/可见性/权限 | PASS | 私有 `1d874f2`；`main` 仍 `0c80361` |

## R1.5 推送与回读

- 公开仓：仅推 `task/AH-ACT-01`，门禁（白名单/precheck/history-scan/唯一 push URL）通过；`main` 未推、未合并。`ls-remote` 回读 `refs/heads/task/AH-ACT-01` = `7e4f68346693892cd22530513e18bc0742d3bd5d`（推送当场观测值，非最终 HEAD）。
- 私有仓：`activity-home` 远端 = 本地 = `1d874f2469b7b655f4da9eb0376a4439f2e1ae1b`。

## R1.6 仍未覆盖（不阻塞本轮）

1. Codex 实际上报（CLI 启动失败，未改其配置）；DSH 运行态未验证；豆包新会话识别未独立复测。
2. 仓库成员排他性 UNKNOWN（private 已确认）。
3. 真实断网测试仍为 UNKNOWN（仅做目标仓不可达负向）。
