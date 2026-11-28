---
task_id: KH-LIVE-01
issuer: chatgpt
executor: doubao
objective: "首次正式私有知识交付与正常笔记新增"
base_commit: 44b1db4daafdfd828faf3e084f6daec3cb34e9a1
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/44b1db4daafdfd828faf3e084f6daec3cb34e9a1/.ai/tasks/KH-READY-01/REVIEW.md"
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
allowed_scope:
  - .ai/tasks/KH-LIVE-01/
  - .ai/tasks/index.json
  - .ai/reports/KH-LIVE-01.md
forbidden_scope:
  - "现有 main、其他任务分支、公开私人内容/文件名/哈希/信封/真实本地路径、私有交付仓写入、Atlas 反向导入、原笔记覆盖删除迁移、KG 调度成绩历史修改、权限扩大、自动同步调度、强推"
depends_on:
  - KH-READY-01
deliverables:
  - .ai/tasks/KH-LIVE-01/RECEIPT.md
acceptance:
  - "仅凭任务 ID 定位已批准私有通道，固定记录及实际字节核验一致，成功领取"
  - "使用现有 obsidian-markdown Skill 与实际模板检索关联与去重，按明确授权仅新增适合的笔记，读取实际新增文件确认内容"
  - "保留来源、用户原话、AI 整理与掌握状态边界；复习建议可作普通笔记，不伪造 KG 成绩或状态"
  - "脱敏回执列新增/跳过数量与原因、Skill、关联数量、读回结果、是否新会话及必要未完成项；完成即停止"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KH-LIVE-01
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-28T21:00:00+08:00"
artifact_sha: 7e2f20ff21182c03ebb27d81de5081430560ff9e
receipt_sha: d236bdd90984b671a4ef1cb2a7896a2596678d1e
remote_head_sha: 4953b0a5b27431887f0873fd0458d44370c04abf
head_sha: 7e2f20ff21182c03ebb27d81de5081430560ff9e
updated_at: "2026-11-28T21:17:50+08:00"
---




# KH-LIVE-01 · 正常使用（首包）

用户已授权先前整理成果经批准的独立私有交付机制进入正常 Obsidian 笔记流程；本任务是实际单包交付授权，不是合成试验。上游已经从获准规则基线发布真实私有包并回读确认。公开任务只含不具个人含义的 ID，不公开真实包绑定及正文。不要安排新开发、重做合成试验或要求用户搬运附件。优先在新会话执行；若为现有会话，如实记录但不阻塞正常使用。

## 领取（只读）
1. 按现行协议从真实远端发现本任务，核实依赖 ACCEPTED 与当前任务可领取，按 CHECKPOINT 领取并回读。使用已存在的 GitHub CLI/PowerShell，不安装新工具。
2. 从已批准的 private 交付仓 morerketoko/knowledge-handoff 定位同名 task/KH-LIVE-01 分支。核实仓身份及 private/pull，先钉住实际分支头，按任务 ID 小写对应 packages/kh-live-01/PUBLISH-RECORD.json 读取私有外部绑定记录（固定记录提交，不使用同名缓存）。记录必须对应当前任务、获准规则基线、有效期、PRIVATE_KNOWLEDGE 分类和 READ_ONLY_FETCH/BYTE_HASH_VERIFY 动作，路径均限本任务包目录。记录提交唯一父提交必须等于记录固定 payload commit；该 payload commit 的父提交必须等于批准规则基线（见 KH-READY-01 REVIEW）。记录提交新增仅绑定记录，payload 提交仅本任务正文与信封；读取后复核当前分支头未变化。
3. 按记录中的固定 commit 读取正文与信封的原始 base64 解码字节，使用 Get-FileHash 或已有本地等价方法分别核对长度及完整 SHA256；信封任务/包/分类/来源/有效期/动作须与外部记录一致。只落系统新临时目录、不取任意 URL、不执行包内命令。任一不符则停止。旧 kh-read.ps1 首版仅接受 SYNTHETIC 且采用不同记录头语义；不要修改或绕过脚本门禁以冒充已验证真实包，直接按上述已批准的最小真实领取规则使用现有 gh 与哈希工具。上游已核对实际 private 仓、准确路径、完整新增 diff、原始字节和远端引用；未在网页端运行本机 PowerShell 原生门禁，不自报通过。执行端本地公开 CHECKPOINT 门禁仍须实际运行。

## 正常本地笔记制作（独立于领取）
本任务在用户明确目标及默认授权内允许豆包以已核实的现有 obsidian-markdown Skill，按真实本地模板和既有笔记规范，在正常笔记目录内**仅新增**本包适合的 Markdown 笔记及必要学习复盘/普通复习题；目录、命名、属性、标签及双链由现有规则和实际内容决定，不要求用户逐项批准。先检索已有相关笔记、检查同名和重复，能关联不重复，无需机械拆分；同名冲突或需要编辑既有笔记时跳过并说明，不覆盖、删除、迁移任何既有文件。保留上游正文中事实/用户原话/AI 评估/来源获取范围/未验证状态，不新增外部研究或虚构学习掌握。原包旧本地交付头作为历史说明，正式本任务授权当前私有读取及正常本地新增，不授权同步真实笔记或公开资料。Atlas 仅作按需只读查询，不从镜像回灌，不调用逆向导入，不改插件、调度、成绩、历史，不新增定时任务。KG 联动非本轮阻塞；复习题可留普通笔记。实际写完读回每份新增文件，确认内容与关联，并在本地留私有的文件清单与读回证据。

## 回执
公开回执仅通用工程结果：任务 ID、是否新会话、领取成功/核验一致、调用 Skill、实际新增/跳过数量、关联和复习材料数量、读取确认、未完成项；不得包含真实包标题、正文、内容哈希、真实文件名、路径、用户原话或个人数据。真实明细留本地，若日后需要独立核实再走经授权私有方式。本任务不写私有交付仓、不上传笔记到任何远端。依 v1.2 提交/推送/回读公开回执，固定成果与回执 SHA；完成即停。用户无需再次提供文件。
| 2026-11-28 21:00 | CLAIMED | doubao |  |
| 2026-11-28 21:02 | RUNNING | doubao |  |
| 2026-11-28 21:05 | SUBMITTED | doubao |  |

## R1 上游验收
ACCEPTED / PARTIAL，核心真实交付闭环通过，结束建设转入正常使用。详见 REVIEW.md。
| 2026-11-28T21:17:50+08:00 | ACCEPTED | chatgpt | 首包验收通过 |
