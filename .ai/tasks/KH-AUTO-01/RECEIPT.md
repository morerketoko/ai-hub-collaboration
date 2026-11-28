---
task_id: KH-AUTO-01
status: SUBMITTED
result: PARTIAL
revision: R1 + R1-A + R2
base_sha: 14fb004eb517faeba88843afd4a5562e72fff905
artifact_sha: 5d041dbdd3c5158e37416348f3c665caf576a74e
artifact_branch: task/KH-AUTO-01
branch: task/KH-AUTO-01
executor: doubao
submitted_at: "2026-11-29T00:58:00+08:00"
sync:
  local_commit: 5d041dbdd3c5158e37416348f3c665caf576a74e
  atlas_repo: "私有仓 knowledge-atlas（private=true），日常快照分支 task/KH-AUTO-01，main 未动"
  atlas_snapshot_head: "a51124fc3a6a254e81a6856bd72f29a3a091714a（ls-remote 回读一致）"
  atlas_candidate: "candidate/KH-AUTO-01-permanent-notes = 298a1ffa3742e99c3ef8856bf4be8d1104f0ce9d（未合并 main）"
  remote_push: "public task/KH-AUTO-01：本轮 R2 修订提交已推送并 ls-remote 回读一致"
workspace_state: clean
---

# KH-AUTO-01 回执（R1 + R1-A + R2 修订）

## 0. R2 修订（最新一轮）

| R2 要求 | 落地 | 实测 |
|---|---|---|
| 仓身份与日常分支不得从可变配置漂移 | 脚本内批准常量（私有仓 slug、`task/KH-AUTO-01`、批准远端地址）；配置三项必须相等，否则拒跑；显式拒绝 `main` | 实跑通过 |
| 全部 push URL 恰好 1 条且与 fetch 一致 | `git remote get-url --all` 与 `--push --all` 分别校验：各 1 条、都等于批准地址 | 实跑通过（此前只取首条，已修正） |
| gh 实际身份/可见性与 URL 同仓 | `gh api user` 登录名 == URL owner；`repos/<slug>.full_name` == URL owner/repo；`.private=true` | 实跑打印 `gh=morerketoko repo=morerketoko/knowledge-atlas private=true` |
| `secret_hits` 缺失或不可解析必须拒绝 | 统一 `Assert-NoSecrets`：正则不匹配即 `Fail`，`>0` 即 `Fail`，dry-run 与 sync 后各判一次 | 实跑两次 `secret_hits=0` 记录在日志 |
| 提交后、push 前实际跑 history-scan | 顺序改为 precheck → commit → history-scan（`base..HEAD`）→ push | 实跑 `history-scan: RESULT: PASS`（1 提交） |
| 失败保留现场，不以全仓 reset/checkout/clean 清理他端改动 | 移除自动回滚；失败只记录阻塞与退出码 | 代码审查 + 解析通过 |
| 只做一轮最小验证并回读，成功才恢复每日任务 | 先停用 `KnowledgeAtlas-Daily` → 修 → 一轮真实增量验证 → 恢复 | 恢复后 `Ready`、`LastTaskResult=0`、下次 2026-11-30 00:00 |

R2 验证跑（源端真实增量，未造测试数据）：`added=1`、`secret_hits=0`、`verify PASS`、`staged=14`、`precheck PASS`、commit `a51124f`、提交后 `history-scan PASS`、推送回读一致；`counts = videos=89, exams=29, cards=311, reviews=28, permanent=3`。
多 push URL 与 `secret_hits` 缺失两条分支按"只做一轮"要求未构造失败样例，为代码级硬失败。

## 1. 本轮做了什么

| 修订项 | 落地内容 | 实测 |
|---|---|---|
| R1-① 每日导出补门禁（R2 收紧） | 工作区先于快进；拒绝 main 并与批准分支/仓/URL 常量绑定；全部 fetch/push URL 各恰好 1 条；gh 身份与仓同源；`secret_hits` 缺失即拒；只快进；`verify_export` PASS；提交后 push 前 history-scan；失败保留现场不回滚 | R1 跑 `added=3`/`staged=18`；R2 跑 `added=1`/`staged=14`，两次均 `verify PASS`、`precheck PASS`、提交后 scan PASS、回读一致 |
| R1-① 失败门禁 | 隔离验证：dirty 工作区 → `BLOCK ... exit 3`；合成密钥 → `secret_hits=2` 阻断 | 通过 |
| R1-② 七类派生输出 | `git add` 覆盖 `notes/indexes/manifests/analytics/garden/reports`；校验完整 staged diff；提交前确认无未暂存/未跟踪残留；新增/修改/移除同等适用 | 18 文件提交；非视频增量 fixture `added=3`、`skipped_by_tag=1`（只计数不记路径）、`selftest_sync PASS` |
| R1-③ 公共文件去真实路径 | 三脚本改为 `-ConfigPath` 读取本机私有配置（仓外、不入库）；注册脚本 `-TaskRoot` 默认 `$PSScriptRoot`，新增 `register/enable/disable/unregister/status` | 脚本/报告/日志/回执内无盘符、无账户目录、无真实文件名 |
| R1 普通笔记候选 | 未命中标签仅计数不写路径；`created` 日期正规化（date/datetime/int）；两处修订以正常提交入候选分支并 cherry-pick 到日常快照分支 | 首批 2 篇实际导出、`permanent=2`、`indexes/permanent.json` 入口可读、逐篇读回 |
| R1-A 内置定时器替代 | 内置每 60 分钟定时任务（Asia/Shanghai，整点第 20 分，本地设备）；Windows 小时任务停用 | 已真实触发：扫描 29 分支 → 0 候选 → exit 0，无知识写入 |

## 2. 调度现状

| 任务 | 调度 | 状态 | 最近结果 / 下次 |
|---|---|---|---|
| `KnowledgeAtlas-Daily` | 每天 00:00（Windows） | Enabled / Ready（R2 修复期停用，验证后恢复） | `LastTaskResult=0`；下次 2026-11-30 00:00 |
| `KnowledgeHandoff-Hourly` | 每 60 分钟（Windows） | Disabled（被内置定时器替代） | 仅停用，未删除 |
| 内置每 60 分钟定时任务 | 每小时第 20 分（Asia/Shanghai） | Active | 已真实触发 1 次，空队列正常退出 |

- 启动前提：用户登录 + 本机不休眠 + `gh` 登录态有效 + Python 3.12 可用；关机期间不执行（已开补跑）
- 停用方式：`Unregister-ScheduledTask -TaskName KnowledgeAtlas-Daily -Confirm:$false`（或注册脚本 `-Action disable|unregister`）；内置定时器在定时任务入口停用
- 未新增付费服务、未写凭据、未提权、未扩大 Atlas 分支/远端授权

## 3. 每日导出实际结果（私有 Atlas 快照分支）

- R1 轮：`added=3`（2 篇普通永久笔记 + 1 篇日复盘派生）、`staged=18`，提交 `b005f0fd`
- R2 轮：`added=1`、`staged=14`，提交 `a51124fc3a6a254e81a6856bd72f29a3a091714a` → 推送 → `ls-remote` 回读一致
- 索引回读（最新）：`counts = videos=89, exams=29, cards=311, reviews=28, permanent=3`；`entrypoints` 含 `permanent: indexes/permanent.json`
- 无变化：`added=0` → `no-change: nothing to commit`，不产生时间戳噪声提交
- main 未合并、未改动；源库只读（除授权新增的普通笔记副本）

## 4. 每小时检查与自动领取

- 脚本只做 `gh` + 本地文本解析：`issuer=chatgpt` + `executor=doubao` + `PENDING` + 依赖全 `ACCEPTED` + `auto_ingest: true` + `automation_mode: KH_NOTE_ADD_ONLY` + 私有侧同名分支与发布记录存在；队列文件不构成授权
- 真实触发：扫描 29 个真实任务分支 → 0 候选 → `empty queue`，exit 0，不写笔记、不调其他工具
- 单实例锁、pending/done 去重、每次最多一项、失败不重试、不并行

## 5. 有任务路径最小隔离验证

合成包 + 临时 Vault（未投放真实队列、未写真实库），一次演练 **全 PASS**：

1. 固定包：正文 SHA256 与字节长度一致；三层血缘 `task → body → publish-record → 分支头` 成立；授权信封字段齐全
2. 去重：写入前检索 0 命中
3. 新增 + 读回：按模板写入（tags / created / source_task / 未验证状态），读回逐字节一致
4. 不覆盖：既有笔记写入前后哈希不变
5. 幂等：二次运行命中 1 → 跳过，笔记总数不增
6. 私有清单：仅本机记录（含笔记与包正文 SHA256）
7. 脱敏回执自检：无标题、正文、内容哈希、文件名、本地路径

## 6. 验收矩阵

| AC | 结果 |
|---|---|
| 两项定时任务按 00:00 / 60 分钟配置、注册、查询、触发 | PASS |
| 白名单增量导出 + `verify_export PASS` + 私有推送回读 + 无变化不重复提交 | PASS |
| 提交/推送前协议门禁补齐（precheck、history-scan、远端唯一、private、`secret_hits`、退出码、工作区先于快进） | PASS |
| 七类派生输出全覆盖、完整 staged diff、非视频增量 fixture | PASS |
| 公共脚本/报告去真实路径，配置留本机 | PASS |
| 普通笔记候选：仅计数、日期正规化、首批导出、入口/数量/原文/无未授权文件名 | PASS |
| R1-A 内置定时器替代成功（注册/时区/频率/一次真实触发/空队列退出） | PASS |
| 有任务路径最小隔离验证（临时 Vault + 合成 fixture） | PASS（隔离） |
| 真实合格知识包端到端自动入库 | PARTIAL（当前无真实包，未发生；不伪报） |

## 7. 未完成项与局限

1. 真实合格知识包端到端未发生：至今 0 候选；领取→新增→回执仅在隔离 fixture 验证。
2. 内置定时器的模型档位与计费口径工具层不暴露，**无法核实是否免费**，不声称免费或零额度；未新增订阅与付费 API。
3. 内置定时器依赖本机会话可用；本地运行时被长任务占用时触发会排队，不承诺秒级准时。
4. Windows 每日任务依赖登录态；关机/休眠不执行（补跑一次）。
5. 普通笔记仅首批 2 篇，索引按 `indexes/permanent.json` 读取，未扩子目录。

## 8. 边界确认

- 未覆盖/删除/迁移既有笔记；未修改 Knowledge Garden 调度、成绩、历史；未启用 Atlas 反向导入；未向公开仓上传私人内容；未强推、未改 main、未改仓库可见性。
