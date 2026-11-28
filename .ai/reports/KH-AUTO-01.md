# KH-AUTO-01 执行报告 · 定时知识循环部署（R1 + R1-A + R2 修订版）

- 任务 `KH-AUTO-01`，issuer `chatgpt`，executor `doubao`，分支 `task/KH-AUTO-01`，base `14fb004e`；审查头 `475e1e2`（R2）
- 自报结果：**PARTIAL**（R1 三项与 R2 门禁收紧全部落地并实跑通过；R1-A 内置定时器已真实触发；真实知识包端到端在另一任务 `KH-NOTE-02` 中首次走通，本任务自身仍无真实包）
- SYNC：CHECKPOINT；时区 Asia/Shanghai（UTC+8，本机 `China Standard Time`，与墙钟一致）

## 1. 本轮范围

只做 REVIEW 要求的边界内修订，不新增任务、不改其他包、不改权限、不重造框架：

1. R1：每日导出补协议门禁（工作区先于快进、远端唯一且 fetch/push 一致、private、`secret_hits` 阻断、关键退出码、失败即停、七类派生输出全覆盖、公共文件去真实本地路径）。
2. R1-A：用豆包内置每 60 分钟定时器替代 `KnowledgeHandoff-Hourly`，按 KH-LIVE-01 流程自动领取；每日导出仍用 Windows 调度。
3. R2：把"仓身份与分支、全部 push URL、`secret_hits` 可解析性、提交后 push 前 history-scan、失败保留现场"收紧为硬门禁。

## 2. 每日导出补门禁（R1-① + R2 收紧）

脚本从**本机私有配置**读取工作副本、Python、日志目录与门禁脚本路径；**仓身份、日常分支、远端地址以脚本内批准常量绑定**，配置只能与之相等，不能改指向。门禁顺序即执行顺序，任一失败即停：

| # | 门禁 | 行为 |
|---|---|---|
| 1 | 工作区干净 | `git status --porcelain` 非空即 BLOCK（**在任何快进之前**） |
| 2 | 分支固定 | 显式拒绝 `main`；HEAD 与配置都必须等于批准分支 `task/KH-AUTO-01` |
| 3 | 仓身份绑定 | 配置里的 slug / 分支 / 远端地址必须等于脚本内批准常量，否则拒跑 |
| 4 | 远端唯一 + 全部 URL | 只允许 `origin`；`git remote get-url --all` 与 `--push --all` 各**恰好 1 条**且都等于批准地址（堵住隐藏的多 push URL） |
| 5 | 身份与可见性同仓 | `gh api user` 登录名 == URL owner；`repos/<slug>.full_name` == URL 的 owner/repo；`.private` 必须 `true` |
| 6 | 只快进 | fetch 后本地必须为远端祖先，否则 BLOCK；`--ff-only`，不 merge、不 rebase、不 force |
| 7 | 增量 + 密钥扫描 | `atlas_sync.py --dry-run` 解析 `changes` 与 `privacy`；`secret_hits` **缺失或不可解析即拒绝**，`>0` 即 BLOCK |
| 8 | 同步后复核 | 真实同步后再读 `privacy`，同一判据再判一次 |
| 9 | 导出校验 | `verify_export.py` 必须 PASS |
| 10 | 精确暂存 | `git add -- notes indexes manifests analytics garden reports` |
| 11 | 残留检查 | 只查"未暂存/未跟踪"（`??` 或第 2 位非空格），有残留即 BLOCK，杜绝半截提交 |
| 12 | precheck | 暂存内容跑 `precheck`，作用域限定 `notes/ indexes/ manifests/ analytics/ garden/ reports/ scripts/ schemas/ AGENTS.md README.md .gitignore` |
| 13 | 提交 | `git commit` 后记录 head；失败即停 |
| 14 | 待推历史扫描 | **提交之后、push 之前**按 `base..HEAD` 实际跑 `history-scan`（此前放在提交前会扫 0 提交，等于没跑） |
| 15 | 推送 / 回读 | `git push`（从不 force）→ `ls-remote` 必须等于本地 head；再读 `indexes/index.json` 打计数 |

失败处理（R2）：**保留现场**，不做 `reset` / `checkout` / `clean`，只记录阻塞原因与退出码，由人工确认后处置；避免清理他端改动。

**实跑结果**：

| 轮次 | 时间 | 结果 |
|---|---|---|
| R1 版首跑 | 00:11 | `added=3`、`staged=18`、`verify PASS`、`precheck PASS`、`history-scan PASS`、commit `b005f0fd`、回读一致；随后 `added=0` 零提交 |
| R2 版验证跑 | 00:41 | 身份行 `gh=morerketoko repo=morerketoko/knowledge-atlas private=true`；`dry-run added=1`、`secret_hits=0`；`verify PASS`、`staged=14`、`precheck PASS`、commit `a51124f`、**提交后** `history-scan PASS`、push 后回读一致；`counts` = `videos=89, exams=29, cards=311, reviews=28, permanent=3` |

R2 验证跑用的是源端真实增量（新入库笔记），未额外制造测试数据；只跑一轮。

**失败门禁实测**（隔离环境，不碰真实源库）：

- dirty 门禁：临时克隆里造 1 个未提交路径 → `BLOCK: dirty work copy (1 path(s)); refuse to continue`，exit 3
- secret 门禁：合成 Vault 放一行伪造密钥 → `secret_hits=2` → 阻断（与包装脚本同一判据）
- 修订中另修掉两个真实缺陷：脚本无 BOM 被 GBK 误读导致变量为空；`$ErrorActionPreference='Stop'` 把 git 的 stderr 升级为终止错误。现为 UTF-8 with BOM + 统一看 `$LASTEXITCODE`
- 多 push URL、`secret_hits` 缺失两条新分支按 R2"只做一轮最小验证"要求**未单独构造失败样例**，为代码级硬失败（`count -ne 1` / 正则不匹配即 `Fail`）

## 3. R1-② 七类派生输出覆盖

- 暂存范围由 `notes/indexes/manifests/analytics` 扩为 `notes indexes manifests analytics garden reports`，对应考试/卡片/复盘派生副本与报告目录
- 提交前校验完整 staged diff 数量，并确认无"未暂存/未跟踪"应提交内容；新增、修改、移除三类变更同等适用
- **非视频增量 fixture**（合成 Vault：1 篇带 `permanent-note`、1 篇无标签、1 份考试、1 份日复盘）：`added=3`、`tag_filter: skipped_by_tag=1`、导出落 `garden/exams`、`notes/permanent`、`reports/daily`；`selftest_sync` RESULT PASS；仓库内无未标注文件名引用
- fixture 也覆盖了"排除项只计数、不写源路径"：输出形如 `skipped_by_tag=N (paths not recorded)`

## 4. R1-③ 公共文件去真实路径

- 三个公开脚本：全部改为 `-ConfigPath`（默认 `%LOCALAPPDATA%\KH-AUTO\config.json`）读取；脚本内无绝对路径、无账户名
- 注册脚本：`-TaskRoot` 默认取 `$PSScriptRoot`；新增 `-Action register|enable|disable|unregister|status`
- 本机配置、运行时日志、队列、私有清单全部留在仓外，不入库、不上传
- 本报告、回执、校验日志均已去路径化（无盘符、无账户目录、无真实文件名/正文/内容哈希）

## 5. R1 · 普通永久笔记候选收口

- 候选仍为独立分支 `candidate/KH-AUTO-01-permanent-notes`，只取单层 `01 盒子` 下 frontmatter `tags` 含 `permanent-note` 的 Markdown；不含子目录、日记、书库、附件
- 两处修订：① 未命中标签的文件**只计数**，不再写源路径到任何清单/索引；② 新增日期正规化 `iso_any()`，兼容 YAML 里 `created` 为 date / datetime / int 的情况
- 两处修订以正常提交（`298a1ff`）推入候选分支；随后把候选的前两个提交 cherry-pick 到日常快照分支（`d017b84`、`8d737b9`），门禁 PASS 后推送，回读 `8d737b9f688ac8646112ebfbd50ca8625e1a0e92`
- 首批实际导出：小写普通笔记目录 `notes/permanent/` 2 篇、`notes/permanent.jsonl` 2 条、索引 `permanent=2`、`entrypoints` 含 `permanent: indexes/permanent.json`；原文副本逐篇读回，索引计数一致，无未授权文件名进入快照
- 运行参数保持同一（`--include-candidate-permanent` 由本机配置 `enablePermanentNotes` 控制），默认关闭状态在候选分支内仍可复现；main 未合并、未改动

## 6. R1-A · 内置定时器替代每小时 Windows 检查

| 项 | 实测 |
|---|---|
| 调度入口 | 豆包内置定时任务（rrule，`DTSTART:20261129T002000 / RRULE:FREQ=HOURLY`） |
| 时区 | Asia/Shanghai（UTC+8），与用户墙钟一致 |
| 频率 | 每 60 分钟，整点第 20 分 |
| 运行环境 | 本地设备（本机），非云端 |
| 创建 / 回读 | 创建于 2026-11-29 00:12:43，状态 Active，下次执行 00:20 |
| 一次真实触发 | 00:20:39 起跑 → `MODE=live scanned_branches=29` → 00:21:02 `empty queue: 0 candidate -> exit without model work, no knowledge write`，exit 0，pending 队列为空 |
| 空队列退出 | 不写笔记、不调其他工具，一句话结束 |
| 与 Windows 小时任务去重 | `KnowledgeHandoff-Hourly` 已 Disabled（仅停用，未删除），内置定时器接管 |

**有任务路径的最小隔离验证**（合成 fixture + 临时 Vault，未向真实队列投放任务、未写真实库）：一次演练全部 PASS——

1. 固定包校验：正文 SHA256 与字节长度一致；三层血缘 `task → body → publish-record → 分支头` 全部为祖先关系；授权信封 `task_id + auto_ingest: true + automation_mode: KH_NOTE_ADD_ONLY` 成立
2. 去重：写入前按标题在临时 Vault 检索，命中 0 → 允许新增
3. 新增 + 读回：按已批准模板写入（frontmatter 含 tags/created/source_task/未验证状态），读回逐字节一致，字节数 324
4. 不覆盖：既有笔记写入前后哈希不变
5. 幂等：二次运行检索命中 1 → 跳过，Vault 总数仍为 2（1 既有 + 1 新增）
6. 私有清单：本地记录任务 ID、笔记名、笔记 SHA256、包正文 SHA256（仅本机）
7. 脱敏回执自检：回执不含标题、正文、内容哈希、文件名、本地路径

**模型与收费口径（如实说明）**：内置定时任务在触发时由当前会话模型执行，工具层只返回调度表达式、时区、运行环境，**不暴露模型档位与计费口径**，因此无法核实"是否为免费/自动模型"，也不声称免费或零额度。本轮未新增订阅、未调用付费 API。

## 7. 调度现状与启停

| 任务 | 调度 | 状态 | 最近结果 / 下次 |
|---|---|---|---|
| `KnowledgeAtlas-Daily` | 每天 00:00（Windows 调度） | Enabled / Ready（R2 修复期间 Disabled，验证通过后恢复） | `LastTaskResult=0`；下次 2026-11-30 00:00 |
| `KnowledgeHandoff-Hourly` | 每 60 分钟（Windows 调度） | **Disabled**（被内置定时器替代） | `LastTaskResult=0`；不再触发 |
| 内置每 60 分钟定时任务 | 每小时第 20 分（Asia/Shanghai） | Active | 已真实触发 1 次，空队列正常退出 |

启停方式（本机，不写凭据、不提权）：

- 停 Windows 每日：`Unregister-ScheduledTask -TaskName KnowledgeAtlas-Daily -Confirm:$false`
- 单独启停某个 Windows 任务：`Disable-ScheduledTask -TaskName <名称>` / `Enable-ScheduledTask -TaskName <名称>`；批量则 `register-scheduled-tasks.ps1 -Action enable|disable|unregister`
- 停内置定时器：在豆包定时任务入口停用/删除该任务即可（不涉及仓库状态）

## 8. 验收矩阵

| AC | 结果 | 依据 |
|---|---|---|
| 两项定时任务按 00:00 与每 60 分钟配置，实际注册、查询、触发 | **PASS** | §7 回读 + 每日 `LastTaskResult=0` + 内置定时器真实触发日志 |
| 白名单增量导出 + `verify_export` PASS + 真实私有推送回读 + 无变化不重复提交 | **PASS** | §2：18 文件提交 `b005f0fd`、回读一致、`added=0` 零提交 |
| 提交/推送前补齐协议门禁（precheck、history-scan、远端唯一、private、secret_hits、退出码、工作区先于快进） | **PASS** | §2 门禁表 + 实跑 PASS 行 + 隔离失败门禁（dirty exit 3、`secret_hits=2` 阻断） |
| R2：仓身份/分支硬绑定、拒绝 main、全部 fetch/push URL 唯一、gh 身份与仓同源、`secret_hits` 不可解析即拒、提交后 push 前 history-scan、失败保留现场 | **PASS** | §2 门禁 2–6、14、失败处理；R2 实跑 `a51124f` 走完新顺序（identity 行 + 提交后 scan PASS） |
| 七类派生输出全覆盖、完整 staged diff、非视频增量 fixture | **PASS** | §3：`git add` 六类目录共 18 文件、fixture `added=3`、`selftest_sync` PASS |
| 公共脚本/报告去真实本地路径，配置留本机 | **PASS** | §4：三脚本配置化；报告/回执/日志已脱敏，仓库内无盘符与账户路径 |
| 普通笔记候选：仅计数不记路径、日期正规化、首批实际导出、入口/数量/原文/无未授权文件名 | **PASS** | §5：`298a1ff` → `d017b84`/`8d737b9`，`permanent=2`，`indexes/permanent.json` 入口可读 |
| R1-A：内置定时器替代成功、注册/时区/频率/一次真实触发/空队列退出 | **PASS** | §6：00:20 触发、29 分支、0 候选、exit 0 |
| 有任务路径最小隔离验证（临时 Vault + 合成 fixture） | **PASS（隔离）** | §6 七项演练全 PASS；真实包端到端在 `KH-NOTE-02` 中另行走通，不并入本任务自评 |
| 真实合格知识包自动领取→新增→回执端到端（本任务自身） | **PARTIAL（本任务未发生）** | 本任务筛选至今 0 候选；`KH-NOTE-02` 为手动按 ID 领取的真实包，已独立交付 |
| 不覆盖/删除/迁移笔记、不触 KG 调度与历史、不启用反向导入、不上传私人内容 | **PASS** | 本任务真实库 0 写入（候选首批 2 篇为授权新增）；KG 数据未动；Atlas main 未动 |

## 9. 未完成项与已知局限

1. **本任务自身的真实包端到端未发生**：内置定时器已能进入筛选并有模型参与，但至今 0 候选；首条真实包（`KH-NOTE-02`）由手动按 ID 领取并已交付，未验证"定时器自动领到并写入"。
2. **模型档位与计费不可核实**：调度工具不暴露模型选择与收费信息，不声称免费或零额度；未产生新增付费。
3. 多 push URL 与 `secret_hits` 缺失两条新门禁按"只做一轮最小验证"要求未构造失败样例，仅代码级硬失败。
4. 内置定时器依赖用户会话/本机可用；本地运行时被长任务占用时触发会排队，不承诺秒级准时。
5. Windows 每日任务依赖用户登录态；关机/休眠不执行，恢复后补跑一次。
6. 普通笔记索引按 `indexes/permanent.json` 读取，目前 3 篇（候选首批 2 篇 + 本轮新增 1 篇），未扩展子目录。

## 10. 回滚方法

- 撤调度：`register-scheduled-tasks.ps1 -Action unregister`（删两个 Windows 任务）；内置定时器在定时任务入口停用
- 撤脚本：删除 `.ai/tasks/KH-AUTO-01/tools/` 下三个 `.ps1` 并提交
- 撤快照入口：私有 Atlas 仓删除分支 `task/KH-AUTO-01`（不影响 main 与源库）
- 撤候选：私有 Atlas 仓删除分支 `candidate/KH-AUTO-01-permanent-notes`
- 源库全程只读；本轮唯一写入为候选首批 2 篇新笔记副本（只增不删，可单独 revert 对应提交）
