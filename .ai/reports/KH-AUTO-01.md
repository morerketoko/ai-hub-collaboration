# KH-AUTO-01 执行报告 · 定时知识循环部署

- 任务 `KH-AUTO-01`，issuer `chatgpt`，executor `doubao`，分支 `task/KH-AUTO-01`，base `14fb004e`
- 自报结果：**PARTIAL**（每日导出 + 每小时低成本发现已实跑并投入运行；自动入库因无非交互 Agent 入口未启用）
- SYNC：CHECKPOINT（两份脚本 + 校验日志 + 报告 + 回执）；时区 Asia/Shanghai（本机 `China Standard Time`，UTC+8，与墙钟一致，未做换算）

## 1. 复用与能力实测

| 能力 | 实际结论 |
|---|---|
| `doubao-cron-scheduler` | 可用，但触发即唤起模型；用于每小时检查会每小时空转一次模型，不符合"空队列不调用模型"，故未采用 |
| `github-checkpoint-sync` | 复用其门禁顺序与精确暂存口径（precheck / history-scan / 提交后回读） |
| `obsidian-markdown` | 本轮不写笔记（自动入库未启用），故未实际调用 |
| 非交互豆包执行入口 | **不存在**：无 CLI、无后台 runner、无已安装的非模型 Agent 启动器。Windows 计划任务只能跑脚本，不能唤醒 Agent |
| 调度入口 | 采用 Windows 任务计划程序（当前用户、最小权限、不存明文凭据） |
| 导出脚本 | 复用 Atlas 既有 `scripts/atlas_sync.py`（先 `--dry-run` 再增量）与 `scripts/verify_export.py`，未改其逻辑 |

## 2. A · 每日 00:00 → Knowledge Atlas

- 私有仓核对：`private=true`、`default_branch=main`，批准起点 main 未变
- 已有增量分支核查：`delivery/notes-20261128` 是单篇笔记交付分支，不是日常快照入口，**不可复用**；故新建独立 `task/KH-AUTO-01` 快照分支（从批准 main 派生，非 orphan，未推 main、未合并）
- 首次快照：真实增量（新增 4 篇视频笔记副本），`verify_export` **PASS**，推送后 `ls-remote` 回读一致
- 后续两次自动运行：检测到源端真实更新（一篇笔记内容扩写）后提交推送，回读一致；索引 `generated_at` 为当日 23:47
- **无变化不提交**：单独验证 dry-run `added=0` 时脚本直接退出，不因 `generated_at`/日志时间戳制造提交
- 范围：维持既有 7 类白名单，未扩大；TXT/日记/书库/附件/插件状态零读取
- 普通学习笔记覆盖：**不在**现有范围（白名单只到 `01 盒子\视频笔记` 与 KG 目录）。已提出最小候选（见 §4），未启用

## 3. B · 每 60 分钟 → Knowledge Handoff

脚本仅用 `gh` + 本地文本解析，**不调用模型**：

- 扫描**实际远端任务分支**（不是 main、不是历史索引），只处理 `KH-` 命名空间
- 硬筛选：`issuer=chatgpt` + `executor=doubao` + `status=PENDING` + `auto_ingest: true` + `automation_mode: KH_NOTE_ADD_ONLY`
- 依赖逐个回读已提交版本，必须全部 `ACCEPTED`
- 私有侧前置：私有交付仓存在同名分支 + 本包发布记录，否则跳过（不信任正文自报）
- 命中后只入本地待处理队列并写通知文件（"领取并执行 <任务ID>"），**不自行领取、不写笔记**
- 单实例锁、同任务去重（pending/done 标记）、每次最多处理一项、失败不重试
- 实跑：28 个分支 → 0 候选 → 正常退出，`model_calls=0`、`note_writes=0`
- 隔离合成验证（本地 fixture，未向真实队列投放任何任务）：正例命中入队；`auto_ingest: false` 跳过；依赖未 ACCEPTED 跳过；重复触发去重
- 已结束任务（如首包）不会被重领：状态非 PENDING 即跳过

## 4. 普通永久笔记白名单候选（未启用）

- 分支 `candidate/KH-AUTO-01-permanent-notes`（独立分支，与运行快照隔离，未并入 main、未推快照分支）
- 改动最小：新增候选组（`01 盒子` → `notes/permanent`，仅 `tags` 含 `permanent-note`）+ 标签过滤 + 记录构建 + `notes/permanent.jsonl` + `indexes/permanent.json` + `verify_export` 兼容
- **默认关闭**，仅 `--include-candidate-permanent` 生效；默认运行计数与基线完全一致（`added=4/skipped=451`）
- 候选模式实测：新增 2 篇永久笔记、索引 count=2、`verify_export` PASS、`selftest_sync` PASS（临时根目录，未污染快照分支）
- 状态：待上游按"扩大白名单单独评审"流程验收；**本轮不启用**

## 5. C · 实际部署与调度证据

| 项 | KnowledgeAtlas-Daily | KnowledgeHandoff-Hourly |
|---|---|---|
| 计划 | 每天 00:00（本地墙钟） | 每 60 分钟（`PT1H`，持续 3650 天） |
| 状态 | Ready | Ready |
| 主体 | 当前用户、`LogonType=Interactive`、`RunLevel=Limited` | 同左 |
| 条件 | 错过则补跑、实例忽略新建、超时 1 小时、电池上仍运行 | 同左 |
| 下次执行 | 2026-11-29 00:00 | 当日 23:52（每小时顺延） |
| 手动触发结果 | `LastTaskResult=0`，真实增量提交 + 回读一致 | `LastTaskResult=0`，0 候选、无模型调用 |

- 启动前提：用户已登录该 Windows 账户、机器不休眠/关机、`gh` 保持已登录（keyring）、Python 3.12 路径可用、Obsidian 库在本机
- 休眠/关机不承诺执行；已开启"错过则补跑"，恢复后补跑一次
- 停用/删除（只需一条命令）：`Unregister-ScheduledTask -TaskName KnowledgeAtlas-Daily -Confirm:$false`；小时任务同名替换；或运行 `register-scheduled-tasks.ps1 -Unregister`
- 未新增付费服务、未写凭据、未提权、未建通用同步平台

## 6. 验收矩阵

| AC | 结果 | 依据 |
|---|---|---|
| 两项定时任务按 00:00 与每 60 分钟配置，实际注册、查询并触发验证 | **PASS** | §5：注册回读 + 手动触发 `LastTaskResult=0` + 实际执行日志 |
| Atlas 白名单增量导出与 `verify_export` PASS，真实推送及回读，无变化不重复提交 | **PASS** | §2：三次真实运行，PASS，回读一致；`added=0` 时零提交 |
| 每小时先低成本检查真实远端，仅符合明确自动授权的 PENDING 知识任务才领取；空队列无模型调用；不重领已完成 | **PASS（发现与筛选）/ PARTIAL（领取动作未自动执行）** | §3：live 0 候选零模型；fixture 正反例与去重；已结束任务跳过。领取未由脚本执行（无非交互入口） |
| 隔离合成任务验证自动发现、非交互启动、正常新增与回执 | **PARTIAL** | 自动发现+筛选已用隔离 fixture 验证；非交互启动**不可用**；因此"自动新增+回执"未执行，如实标注，不冒充 |
| 复用现有脚本、最小修改；公开回执脱敏；仅已验证部分启用 | **PASS** | 仅 2 个包装脚本 + 1 个注册脚本；候选分支隔离且默认关闭；公开面无正文/文件名/内容哈希 |

## 7. 未完成项与已知局限

1. **自动入库未启用**（唯一实质缺口）：本机无合法可调用的非交互豆包入口；不新造 Harness、不绕过交互权限。当前闭环为"每小时脚本发现 → 本地队列 + 一条可复制领取指令 → 用户/会话手动领取"。
2. 自动路径的端到端（领取→私有核验→新增笔记→回执）未在本轮实际跑通，未用合成结果替代。
3. 计划任务依赖用户登录态；关机/休眠期间不执行（仅补跑一次）。
4. 普通笔记白名单候选待上游评审，未启用；因此普通学习笔记目前仍不可在 Atlas 查询。
5. 快照分支为持续追加历史，未做历史压缩；如需瘦身由上游另行决策。

## 8. 回滚方法

- 撤调度：上述 `Unregister-ScheduledTask` 两条命令
- 撤脚本：删除 `.ai/tasks/KH-AUTO-01/tools/` 下三个 `.ps1` 并提交
- 撤快照入口：私有仓删除分支 `task/KH-AUTO-01`（不影响 main 与源库）
- 撤候选：私有仓删除分支 `candidate/KH-AUTO-01-permanent-notes`
- 源库 `E:\ob` 全程只读，无回滚需求
