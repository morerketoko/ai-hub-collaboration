---
task_id: KH-KG-01
status: SUBMITTED
result: PASS
base_sha: 14fb004eb517faeba88843afd4a5562e72fff905
artifact_sha: 568c49dc2a37a53f7d7439604f20a4f8414f3d1e
artifact_branch: task/KH-KG-01
branch: task/KH-KG-01
executor: doubao
submitted_at: "2026-11-29T00:50:00+08:00"
sync:
  claim: "claim -SyncVerified，HEAD == 远端跟踪引用，live remote 7a5fe59 一致"
  rule_doc: "KG-WRONG-ANSWER-REUSE-RULE.md（脱敏公开规则候选）"
workspace_state: clean
---

# KH-KG-01 回执

## 1. 领取

- 依赖 `KH-LIVE-01`、`KH-READY-01` 均 `ACCEPTED`
- `claim -SyncVerified`：HEAD == 远端跟踪引用，`ls-remote` 实际头 `7a5fe59` 一致

## 2. 原生能力核验（只读）

| 项 | 实测结论 |
|---|---|
| 插件版本 | `knowledge-garden 1.0.2`（桌面端专用） |
| 可用入口 | **仅 UI**：生成考试、作答、保存卡片；无 CLI、无导入 API、无脚本写入契约 |
| 数据形态 | Markdown 正本（考试 / 卡片 / 日复盘）+ `.state` 缓存（索引、队列、FSRS 状态）双写 |
| 关键约束 | 卡片必须挂在 `examId` + `examQuestionId` 上；源笔记以 `sourcePath` + `sourceVersion` 绑定，源变更即过期 |
| 只读核查 | 考试 29 条、卡片 311 条、日复盘 28 条；未写入、未触发插件动作、未改配置与调度 |

## 3. 交付内容

`KG-WRONG-ANSWER-REUSE-RULE.md`：最小复用规则候选，含

1. 原题与真实作答保持来源（含"错因待验证"标注要求）
2. 稳定来源标识（笔记层固定 `question_id`；KG 层复用现有字段，不新增 schema）
3. 三层复用与去重口径（原题 / 变式 / 卡片，同源同类跳过或关联，不覆盖历史）
4. 四种角色区分（真实作答 / 上游题目 / 参考答案 / 候选），只有真实作答形成成绩与复习证据
5. 分工边界：笔记层可自动化；KG UI 生成与作答为人工；脚本化写入需单独授权
6. 回读方式与计数校验；未验证边界清单

## 4. 合成验证说明

**未执行**：插件绑定单一 Vault，考试/卡片与 `.state` 缓存强耦合，本机无可安全试写的隔离 KG 环境；按任务要求不新造导入器、不试写真实库。已在规则文档中如实标注，并以"普通 Markdown 候选"作为当前可用形态。

## 5. 门禁与同步

- `precheck` PASS、`history-scan`（待推提交，白名单）PASS
- 公开文件仅脱敏工程文本：无真实笔记标题、正文、路径、内容哈希、成绩或个人数据
- 未改 main、未改其他任务分支、未改 KG 配置/成绩/历史/调度、未强推

## 6. 后续所需授权

1. 若要脚本化写 KG 原生考试/卡片：需先确认数据契约、提供隔离 Vault 实验方案并获明确写入授权。
2. 规则若要生效为长期约定：由上游评审后再纳入正式规范，本文件仅为候选。
