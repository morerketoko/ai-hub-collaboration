---
task_id: AH-ACT-01
status: SUBMITTED
result: PARTIAL
base_sha: 0c803610e3194ab359fa7877750206950064fba0
artifact_sha: a2aedfd6ac8bfdb3746a40e8706c0ce33e52648a
artifact_repo: morerketoko/ai-hub-collaboration
artifact_branch: task/AH-ACT-01
branch: task/AH-ACT-01
executor: doubao
submitted_at: 2026-11-30T16:52:00+08:00
sync:
  local_commit: a2aedfd6ac8bfdb3746a40e8706c0ce33e52648a
  remote_push: task/AH-ACT-01（门禁后推送，回读值见 §5）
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
