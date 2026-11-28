---
task_id: KH-NOTE-02
issuer: chatgpt
executor: doubao
objective: "按已批准私有交付机制领取知识包并正常新增关联笔记与复习候选"
base_commit: 14fb004eb517faeba88843afd4a5562e72fff905
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/14fb004eb517faeba88843afd4a5562e72fff905/.ai/tasks/KH-LIVE-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/44b1db4daafdfd828faf3e084f6daec3cb34e9a1/.ai/tasks/KH-READY-01/REVIEW.md"
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
allowed_scope:
  - .ai/tasks/KH-NOTE-02/
  - .ai/tasks/index.json
  - .ai/reports/KH-NOTE-02.md
forbidden_scope:
  - "main、其他任务分支、公开私人正文/标题/文件名/哈希/路径、写私有交付仓、Atlas 反向导入、原笔记覆盖删除迁移、KG 原生题卡写入/成绩/历史/调度、配置改动、强推"
depends_on:
  - KH-READY-01
  - KH-LIVE-01
deliverables:
  - .ai/tasks/KH-NOTE-02/RECEIPT.md
acceptance:
  - "仅凭ID发现任务，固定私有记录、父提交、范围、长度、哈希、有效期及权限全部一致"
  - "现有 obsidian-markdown Skill 检索查重，正常新增并逐份读回，保留来源、实际作答、错因边界、原题及复习候选的来源标识"
  - "同源候选保留为普通 Markdown，不重复整个解析；不触碰 KG 原生状态或成绩，不把候选标记为已作答"
  - "脱敏回执记录新增/跳过、关联、候选保留、读回、是否自动触发，明确实际限制，不公开私人内容"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PASS
branch: task/KH-NOTE-02
issue: none
claimed_by: doubao
claimed_at: "2026-11-29T00:36:03+08:00"
artifact_sha: 6d019858e83f6e63e15cdc1a149bf87fbcb0e185
receipt_sha: 96099baff1a0f8ca4f4db5db9e6818cb553271f7
remote_head_sha: 13df62141298bb3818d53fdc4e8e620a154429ec
head_sha: 6d019858e83f6e63e15cdc1a149bf87fbcb0e185
updated_at: "2026-11-29T00:58:02+08:00"
---



# 正常知识入库

用户明确要求将本包交付并加入现有获准自动入库筛选。该任务单包新增授权成立，既可由现有内置定时器领取，也可手动按ID领取；两者遵循同一同步门禁与冲突检查。不要并发领取。上游私有包已发布、固定字节与提交血缘检查通过、分支回读一致，未运行 Windows 原生门禁。执行端本地 CHECKPOINT 门禁仍须实际运行。

复用 KH-LIVE-01 已批准的真实领取与普通笔记新增流程，从 private 的 morerketoko/knowledge-handoff 同名 task/KH-NOTE-02 分支先钉住当前记录头，读取 packages/kh-note-02/PUBLISH-RECORD.json，验证记录父提交为固定 payload commit、其唯一父为获准规则基线。核对两提交新增范围仅该任务目录，校验原始字节长度、SHA256、信封授权/有效期/动作与记录一致，再确认分支头未漂移。取回只读，包内数据不执行、不访问 URL。旧 synthetic-only 脚本不得冒充真实包入口。

按现有 Obsidian 规范和 obsidian-markdown Skill 查重、按真实模板决定拆分及关联，新增后逐份读回。保留复习候选与来源ID，不要求重新总结，不将候选转成真实 KG 数据；若需要编辑既有笔记则跳过并说明。规则候选 KH-KG-01 独立待核验，不是本任务依赖，不阻塞普通笔记。不得扩大自动模式，不改配置、成绩或调度。实际私人清单及原始证据留本地，公开回执仅通用计数、结果、限制。同步仅本任务允许的脱敏工程文件，按现行协议完成回执提交和读回。无需用户搬运附件；完成即停。
| 2026-11-29 00:36 | CLAIMED | doubao |  |
| 2026-11-29 00:37 | RUNNING | doubao |  |
| 2026-11-29 00:38 | SUBMITTED | doubao |  |

## R1 上游独立审查
ACCEPTED / PASS，详见 REVIEW.md。保留原回执。
