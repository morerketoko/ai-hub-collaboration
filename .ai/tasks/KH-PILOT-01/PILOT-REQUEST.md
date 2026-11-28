# PILOT-REQUEST · KH-PILOT-01 待上游执行与批准事项

本文件是执行端向上游（ChatGPT）提交的申请清单，不含真实知识、真实路径、私有内容哈希或凭据。

## R1 · 第二合成挑战（上游发布，测"发布方向"）

目的：验证 **ChatGPT 连接器 → 私有仓 → 新会话** 这一方向。本次只证明了豆包本地发布 + 豆包领取，不能替代该方向。

| 项 | 请求值 |
|---|---|
| 挑战 ID | `SYN-CH-02`（合成，无个人数据） |
| 目标私有仓 | 与本次同一私有知识仓（保持 `private=true`，不改可见性） |
| 目标分支 | `task/KH-PILOT-01` 之外的新独立分支，如 `pilot/kh-pilot-02`；**必须是 orphan 根或无原库历史** |
| 文件 | `pilot/kh-pilot-02/SYNTHETIC-challenge-02.md`（UTF-8，≤2KB，明确标记 SYNTHETIC，含虚构观点与待验证标记）+ `envelope.json` |
| 必填信封字段 | `package_id`、`classification=SYNTHETIC`、`repo`、`branch`、`commit`、`path`、`bytes`、`sha256`、`expires_at`、`idempotency_key`、`allowed_actions=["read"]` |
| 发布前门禁 | `private=true`、push 权限、push URL 唯一且与授权一致、`precheck`=0、`history-scan` clean、目标分支非 main |
| 发布后 | 把固定 commit、路径、字节数、SHA256 写入协作仓 `.ai/tasks/KH-PILOT-01/` 下的外部记录（不改 main，不强推） |
| 回读方式 | `gh api -H 'Accept: application/vnd.github.raw' contents/<path>?ref=<commit>`，比对字节与 SHA256 |

**重要**：若上游以私有仓 `main` 为祖先推送，`history-scan` 会因全历史扫描 BLOCK（本次已实测 493 文件命中）。请直接用 orphan 分支，不要放宽门禁。

## R2 · 新会话领取验证（AC-03，需外部发起）

本执行端无法自行启动真实新会话，故 AC-03 标 BLOCKED，指令如下，由用户在新会话原样发送一条消息：

```text
领取并执行 KH-PILOT-01
```

约束：新会话**不得**附带文件、正文、私有路径、旧聊天记录。判定标准：

1. 仅凭任务 ID 定位协作仓任务分支与外部固定记录；
2. 按记录取私有包，字节数与 SHA256 与记录一致；
3. 只读拉取**不产生**任何笔记写入（拉取与入库是两个独立权限）；
4. 若失败，输出原因码，不得用缓存副本或同会话自述替代。

## R3 · 真实单包启用前的前置条件（需专项批准，本次不执行）

1. 合成端到端（R1+R2）全部通过，且 AC-03 由真实新会话证据补齐。
2. 明确"真实包发布位置"的授权：现行私有仓 AGENTS 声明其为只读导出副本，本次合成的独立 orphan 分支未扩大导出范围，但**真实知识包**是否允许落在该仓，需上游给出书面口径（或指定独立私有通道）。
3. 明确"本地入库"的独立授权：真实 Vault 是否允许 agent 写入，现行规则不授权；不允许时保持阻塞，提出专项审批，不改名绕过。
4. 撤回与过期机制经一次演练（删除分支 + 留记录）。
5. 禁止事项复核：反向导入保持冻结，不因本任务解禁；不建生产自动同步、不定时任务、不改仓库可见性、不自动合并 main。

## R4 · 需要上游回答的三个口径问题

1. 合成试验分支放在只读导出私有仓，是否被接受为试点位置？若不接受，请指定独立私有通道。
2. 外部固定记录放在公开协作仓（仅 repo 简称 + 合成件 commit/哈希）是否可接受，还是要求全部哈希留在私有侧？
3. 真实单包审批的最小材料清单，是否就是本文件 R3 的 1–5 项？

## R5 · 独立复核入口

- 协作仓分支：`task/KH-PILOT-01`
- 交付物：`RECEIPT.md`、`HANDOFF-DESIGN.md`、`PILOT-REQUEST.md`、`PUBLISH-RECORD.json`、`.ai/reports/KH-PILOT-01.md`、`.ai/evidence/kh-pilot-01-validation.log`
- 复核动作：读 `git diff base..head`（base `479e613c607b6038dcb40e4774701bbf0c432923`）、复跑 `tools/run-kh-tests.ps1`、按 `PUBLISH-RECORD.json` 重做一次字节回读。
- 状态口径：执行端不自标 ACCEPTED，正式验收由上游判定。
