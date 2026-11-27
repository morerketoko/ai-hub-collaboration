# KA-DLV-01 执行报告（公开脱敏版）

执行端：doubao｜协议：`COLLAB_PROTOCOL_v1.2`｜`sync_mode: CHECKPOINT`
公开基线：`e63ff185dcf3d8022c97e4a370170a233431ac31`｜私有基线：`bb97a9c7713d8e066850b40d480418e3425183fe`

## 1. 结论

按"先复审、再隔离实现、只交付不启用"执行完毕。私有仓新增 `task/KA-DLV-01`（`9c9a4e07321cab4b3e521e8813b69cd52d06be7d`，远端已回读一致），内含分级策略、增量索引/检索、单篇事件交付、补偿模拟、47 项隔离测试与 5 份设计文档。

- 既有 Atlas 1.0 安全测试复跑：14/14 PASS（`selftest_sync.py` 未修改）。
- 新实现隔离套件：47/47 PASS，exit 0。
- 真实 Vault：只读盘点（20706 文件），源库 HEAD 与 `git status` 前后一致。
- 未注册计划任务、未改生产 Skill、未推原库历史、未合并 main、未改可见性、未强推。
- 结果：**PASS**（AC-04、AC-05 各含 1 项"仅隔离模拟"边界，见 §4）。

## 2. 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-01 | 现有 Skill/脚本/Atlas 1.0/R1 复审，固定版本与实际证据 | PASS | `atlas_sync.py` blob `97046fe…`、`verify_export.py` blob `758b846…`、`selftest_sync.py` blob `2acda7a…`；既有自测 14/14 PASS；静态确认 3 处缺陷（见 §5） |
| AC-02 | 完整目录隐私分级、非敏感白名单、未知默认拒绝 | PASS | 47 项中 8 项（未知目录/日记/状态快照/扩展名降级/路径穿越/未知扩展名/计数覆盖/脱敏投影）全 PASS |
| AC-03 | 正文、链接、标签、属性、资源索引与来源哈希可检索 | PASS | 13 项：索引构建、凭据隔离、标签/属性、双链/反链/未解析、哈希一致、Canvas 结构、附件元数据、旧索引兼容、幂等、按标签/标题检索、verify PASS |
| AC-04 | 视频笔记完成事件自动触发单向交付，独立新会话验证 | PASS（含边界） | 完成事件 → 精确提交 → `LOCAL_ONLY`/`DELIVERED`；未变化 `SKIPPED_UNCHANGED` 零提交；文件未稳定 `PENDING_SYNC` 入队。真实新会话 hook 未启用（§4 U1） |
| AC-05 | 15 分钟补偿隔离验证：单实例、失败补偿、离线恢复、零提交 | PASS（含边界） | 9 项：锁互斥/活锁不按年龄解除/离线 OFFLINE→RECOVERED/源消失退避重试/无变化 NO_CHANGE/日志轮转/拒绝注册生产任务 |
| AC-06 | 源只读、历史与路径门禁、私有仓身份、精确暂存 | PASS | 未授权 push URL 拒绝（`E_PUSH_URL_UNAUTHORIZED`）、禁推 main（`E_BRANCH_FORBIDDEN`）、base..HEAD 全量历史扫描、暂存 blob 扫描、仅白名单路径入 commit |
| AC-07 | 并发、文件变化、删除/重命名、凭据与敏感路径负面测试 | PASS | 凭据笔记 BLOCKED 无提交、规范不达标 BLOCKED、敏感目录拒绝、并发写至少一方拦截、默认保留派生副本/显式才删 |
| AC-08 | 隔离端到端与远端固定 SHA 回读，旧索引与旧交付可读 | PASS | 端到端 `DELIVERED`，`ls-remote` 与本地 SHA 一致，远端 blob 与本地同哈希；`videos.json` 旧条目与新索引快照共存 |
| AC-09 | 生产启用审批清单、回滚、维护方案 | PASS | 私有仓 `docs/ka-dlv/`：审批清单（A1–A7 + 8 项门禁 + 计划任务草案）、回滚方案、检索入口契约、隐私分级提案含 AGENTS diff、hook 最小 diff 提案 |

## 3. 交付物（私有仓 `task/KA-DLV-01` @ `9c9a4e0`）

| 路径 | 说明 |
|---|---|
| `scripts/ka_dlv.py` | 子命令 inventory / index / query / deliver / compensate / verify |
| `config/ka-dlv-policy.json` | `default: deny` 分层策略、排除名/glob、扩展名与体积上限 |
| `tests/test_ka_dlv_01.py` | 47 项隔离套件（合成 Vault + 临时仓 + 本地裸远端） |
| `docs/ka-dlv/privacy-classification.md` | 分级提案 + 待确认项 + AGENTS 修订 diff |
| `docs/ka-dlv/retrieval.md` | 单一检索入口与索引契约 |
| `docs/ka-dlv/production-enablement-checklist.md` | 审批清单、启用门禁、计划任务草案、停止条件 |
| `docs/ka-dlv/rollback.md` | 回滚路径、验证命令、留痕要求 |
| `docs/ka-dlv/video-note-hook-proposal.md` | Skill hook 最小 diff（不替换生产 Skill） |

固定链接：`https://github.com/morerketoko/knowledge-atlas/blob/9c9a4e07321cab4b3e521e8813b69cd52d06be7d/scripts/ka_dlv.py`

## 4. 边界与未覆盖

| 项 | 状态 | 说明 |
|---|---|---|
| U1 真实新会话 Skill 完成事件 | PARTIAL | 生产 hook 未启用，按等价调用路径验证；批准 A4 后真机复验 |
| U2 15 分钟计划任务 | 仅模拟 | 单实例/退避/离线/日志轮转均在 `--simulate` 下验证，未注册系统任务 |
| U3 真实全量导出 | 未执行 | 仅只读盘点与分类计数，正文未批量推送 |
| U4 R1 反向导入 | 未启用 | 仅静态复审，不代替上游验收 |
| U5 分类待确认 | 待批 | 详见 proposal §4：根目录 357 篇逐篇画像、第三方摘录、AI 日报、媒体桩 |

## 5. 复审发现的既有缺陷（新实现已规避）

1. `verify_export.py` 的 `--vault` 有默认值，缺省即回落真实库，隔离验证无法保证"必须显式指定合成 Vault"。
2. `atlas_sync.py` 先写派生副本（468–470）再 `privacy_scan`（485），凭据命中仅累加计数（718），**不阻断写入**。
3. 同脚本删除分支在非 dry 时直接 `unlink` 镜像，缺独立审查开关。

新实现对应改为：`--vault` 必填；先扫描后复制，命中即 `quarantined` 且不落盘；删除默认保留，`--apply-deletes` 才移除。

## 6. 真实验证摘要

- 隔离套件：`TOTAL 47  PASS 47  FAIL 0`（exit 0）。
- 既有自测：`RESULT: PASS`（14 项，exit 0）。
- 真实 Vault 只读：`files=20706 fulltext=883 structure=202 metadata=3839 deny=15782`；`HEAD=8c6a1f44…` 前后一致。
- 私有 main `c32194a` 未变动；`delivery/notes-20261128`（`bb97a9c`）未改写。

## 7. 待上游决策

1. 是否批准 A1–A7（分类生效、hook、15 分钟任务、`delivery/knowledge` 长期分支例外、首轮正式导出）。
2. `01 盒子` 根目录逐篇画像由谁执行、以何标准抽检。
3. AC-04 真机验证的验收方式（独立新会话由上游发起或授权执行端在批准后执行）。

## 8. 同步状态

- 私有仓：`task/KA-DLV-01` 已推送并 `ls-remote` 回读一致（`9c9a4e0`），`main` 未动。
- 公开仓：仅本报告、回执、脱敏证据与索引；无私人笔记、真实路径、凭据或原始日志。

---

# R1 修订（对 REVIEW 8 条必修的整改）

上游 `06a9da7`（REVIEW, verdict CHANGES_REQUESTED）的 8 条已全部落到既有实现，不另建系统。私有实现提交 `6746db6cff6ce31398fc633003bc08aa4ceb0767`（`task/KA-DLV-01`，远端已回读）；隔离套件 `TOTAL 73 PASS 73 FAIL 0`（exit 0），既有 `selftest_sync.py` 仍 14/14 PASS。

## R1-1 P0 私有仓与授权门禁

- 每次实际推送前在线校验：`gh api repos/<slug>` 读取全名、`private`、`archived`；API 失败、非法 JSON、改名、公开、归档分别返回独立错误码，全部 fail closed。
- fetch/push URL 必须唯一且归一化后一致；身份取自配置 URL，传输地址被重写不得改变身份，传输目标另需落在显式白名单。
- 分支必须精确命中 `--authorize-branch` 清单且禁止 main/master；仅有 `task/`、`delivery/` 前缀不构成授权。
- 远端 head 祖先校验；输出脱敏，不回显原始 stderr；推送不使用 `--no-verify`。

## R1-2 P0 隐私与快照

- `personal_kinds` 与 `secret_kinds` 同等阻断，命中即隔离且不复制；目录级放行不再替代逐篇扫描。
- 扫描面覆盖正文、标题、相对路径、frontmatter/属性、标签、外链、wikilink/embed 目标、Canvas 节点文本与资源元数据。
- 隔离记录只保留计数与理由；真实路径仅写本地 gitignore 日志；索引以 `vault_label` 取代真实绝对路径。
- 镜像重分类或命中秘密时 `verify` 标记 `exposure: true`，停止发布并报告风险，不改写历史。
- 扩展名与体积：支持 `.excalidraw.md`；metadata 不读正文；超限降级不复制；拒绝 reparse、穿越、Windows 保留名与大小写碰撞；拒绝 repo 与 vault 重叠。

## R1-3 P0 未推送提交补偿

- 队列三态 `pending` / `local_committed` / `needs_manual`，记录 commit、attempts、next_retry_at、last_status。
- 仅远端固定 SHA 回读一致且目标 blob 存在才清除事件；`SKIPPED_UNCHANGED` 不再清队列。
- 本地领先先门禁 + 历史扫描再补推；失败保留事件不 reset。
- 队列原子写；结束时重读并合并新入队事件；损坏队列移出并 exit 1；达到上限转人工告警。

## R1-4 P0 真实增量发现

- 每轮比对稳定清单与 sha，发现新增/修改/重命名/缺失，与完成事件共用同一流水线；非视频笔记用自身规范。
- 删除默认不发布；缺失超过 20 个或 25% 即 HALT 并报告；大附件走 metadata 不读正文。

## R1-5 P0 统一并发与事务

- deliver/index/compensate 共用同一把锁，补偿内部复用避免自死锁；持锁者身份记录，不按锁龄释放。
- 写入前完成工作区与暂存预检；已跟踪/已暂存改动必须精确命中本次范围，否则回滚。

## R1-6 P1 AHEAD 与历史扫描

- AHEAD 以授权远端分支当前 head 为基线，阈值 5；连续成功推送 ahead 实测 ≤ 1。
- 首次发布扫描全部引入历史与文件，读取失败即阻断。

## R1-7 P1 强制验证与全局索引

- verify 与索引完整性/隐私检查进入发布硬门禁，显式合成 Vault，不回落真实库。
- 每次合并后对全部允许条目重解析双链/反链/未解析；区分 retained 与 source-missing；范围内源变更阻断。

## R1-8 证据与隐私边界

- 保留原 47 项 + 14 项，新增 26 项 R1 用例，逐项记录断言、命令与退出码。
- 未验证：真实新会话 hook、生产计划任务，仍记 PARTIAL。
- 历史暴露风险：首轮公开回执曾含真实本机路径。R1 不改写历史，仅在此声明；本轮报告与证据已脱敏。

## R1 验收矩阵

| AC | 结果 | R1 证据 |
| --- | --- | --- |
| AC-01 | PASS | selftest 14/14；R1 套件复跑 |
| AC-02 | PASS | 10 项：未知目录、日记、状态快照、降级、穿越、盘符、保留名、复合扩展名、脱敏盘点 |
| AC-03 | PASS | 17 项：personal 阻断、属性/画布阻断、元数据不读、索引无绝对路径、隔离记录无路径、幂等、verify |
| AC-04 | PASS（边界：真实会话） | 8 项：本地提交、零提交、隔离、视频严格/非视频宽松、不稳定入队 |
| AC-05 | PASS（边界：未注册调度） | 16 项：锁、离线恢复、损坏队列、退避、上限、外部编辑发现、本地领先补推、推送失败不清队列、远端确认清除、批量缺失 HALT |
| AC-06 | PASS | 12 项：错误 URL、公开仓、API 失败、身份不匹配、未授权分支、禁推 main、远端 blob、非快进、AHEAD ≤ 1 |
| AC-07 | PASS | 5 项：穿越、根重叠、脏工作区、并发锁、镜像重分类暴露 |
| AC-08 | PASS | 4 项：旧索引、新条目可检索、结束 verify PASS、远端固定 SHA 回读 |
| AC-09 | PASS | 五份设计文档已补 R1 门禁/状态/回滚章节 |

统计：73/73 PASS。自报 SUBMITTED，等待上游复审，不自标 ACCEPTED。

# R2 收尾（REVIEW `29392e0` 四条必修）

本轮只做规定四项：统一发布校验、远端内容确认与持久队列、最小增量覆盖、并发回滚与精确暂存；不扩大架构、不启用生产、不上传真实全量知识。私有实现 `262e1e1f97aa2a7f2e8c89f18215693c394cdba7`（`morerketoko/knowledge-atlas` 的 `task/KA-DLV-01`，远端已回读）。

## R2-1 P0 补推与统一发布校验

- 新增 `verify_commit`：只读**待推送提交对象**，校验索引路径/ID 唯一、大小写碰撞、镜像 blob 字节 SHA256、提交内隐私重扫、旧索引存在、链接引用可落地；结构/元数据条目只核对记录形态，不复制正文。
- 首推、无变化但领先、`push_existing` 补推三条路径都先过同一门禁：锁内重检 repo/private/传输/分支/远端固定 head，再校验完整树；失败零推送并保留队列。
- 历史扫描增加 `-m` 覆盖 merge 引入的 blob，并保留全 HEAD 树扫描；读取失败一律阻断，不放行。
- `gh_repo_identity` 严格校验 `full_name`(str)、`private`/`archived`(bool)、`id`(int)，类型不符即 `E_IDENTITY_API_INVALID`。
- 验证契约：`verify_commit` 复用 `verify_export.py` 相同的“索引↔镜像↔来源哈希↔隐私”语义，但作用域为单个提交对象、只读 tree/blob，且不要求工作区镜像存在；差异已在代码注释与本节说明。

## R2-2 P0 远端文件确认与持久队列

- 新增 `remote_confirm`：`ls-remote` 取远端固定 head → `fetch` 到 `FETCH_HEAD` → 读取目标 blob 字节并比对 SHA256；结构/元数据按远端索引记录哈希比对。`ls-remote` 相等、`cat-file -e`、祖先关系均不再单独作为确认依据。
- `DELIVERED` 只在 `remote_confirm` 通过后返回；补推后逐事件核对，只有内容确证的事件才出队。
- 事件持久化 `target`（相对镜像路径或条目路径）、`blob_sha256`、`commit`、操作结果；`run_tick` 不再凭祖先关系清队列。
- `needs_manual` 持久阻塞：`discover` 不再重新排队，`push_existing` 不清理；读取失败的新文件直接进 `needs_manual` 并告警；损坏队列维持 `QUEUE_CORRUPT` fail closed。

## R2-3 P1 最小增量覆盖

- `discover_changes` 覆盖 fulltext / structure / metadata：新增、变更、缺失、重命名按类别记录；结构变更只更新结构计数与记录，元数据只读大小/时间戳，不读附件正文。
- 同大小、同 mtime 的全文/结构变更用 SHA256 复核（Windows `st_ctime` 为创建时间，不能作为变更依据，已在实现与证据中说明）。
- 隔离/敏感新文件在入队前扫描并跳过，避免每轮重复排队；无变化时零提交。
- 队列事件按类别路由到同一交付事务（`derived` 入口），不新增系统。

## R2-4 P0 并发回滚与精确暂存核查

- 门禁与预检移入统一锁内；预检拒绝任何已跟踪/已暂存改动（含允许路径上的预置修改与 `manifests/`），但保留他端暂存不动。
- 写入后复查是否出现非本事务改动；只对本次实际变化的镜像与索引文件 `git add`，并逐个比对暂存 blob 与工作区字节一致，禁止提交未知暂存/未跟踪资产。
- `_rollback` 改为按文件：先解除本次路径的暂存，删除本次新建镜像，再 `checkout <head0> -- <本次触碰的已跟踪文件>`；不再全仓 `reset --mixed`/`checkout`。
- 提交失败、提交树校验失败、暂存校验失败均恢复本次写入（含旧镜像更新），HEAD 不变。

## R2 验证

- 保留 AC-01..AC-08 的 73 项断言（未删除、未弱化）；追加 14 项负面/故障注入，合计 **87/87 PASS**（exit 0）。
- 既有 `selftest_sync.py` **14/14 PASS**（exit 0）。
- 真实运行：Windows + Python 3.13 + PyYAML 6.0.4；合成 Vault + 临时 git 仓 + 本地裸远端 + gh 桩。
- 未覆盖（如实记 PARTIAL）：真实新会话 Skill hook 未在生产启用；生产 gh 身份与真实远端仅由等价桩验证；元数据在同大小同时间戳下的内容变化无法在不读正文的前提下检出（按策略不读附件正文）；真实全量导出未执行。

## R2 验收矩阵

| AC | 结果 | R2 证据 |
| --- | --- | --- |
| AC-01 | PASS | selftest 14/14 + 87 项套件 |
| AC-02 | PASS | 分级 10 项未变；隔离文件不再被增量重复排队 |
| AC-03 | PASS | 索引/隐私 17 项；`verify_commit` 提交级重扫 |
| AC-04 | PASS（边界：真实会话） | 8 项；交付状态与远端确认解耦，`blob_ok=false` 不再报 DELIVERED |
| AC-05 | PASS（边界：未注册调度） | 16 项；远端文件删除不确认、队列持久阻塞、损坏队列 fail closed |
| AC-06 | PASS | 12 项；补推零推送负面用例、身份字段类型 fail closed |
| AC-07 | PASS | 5 项；预置暂存/manifests 夹带/提交失败回滚/双进程并发 |
| AC-08 | PASS | 4 项；旧索引与固定 SHA 回读 |
| AC-09 | PASS | 五份设计文档补 R2 收尾；新增 `docs/ka-dlv/video-note-pilot.md`（仅方案，不授权上线） |

统计：87/87 + 14/14 PASS。自报 SUBMITTED，等待上游复审，不自标 ACCEPTED。
