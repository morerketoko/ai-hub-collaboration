# AH-P12-D 执行报告 · 豆包常驻指令升级及兼容性收尾

- 任务：`AH-P12-D`（issuer `chatgpt` / executor `doubao`），分支 `task/AH-P12-D`
- 批准基线：`534a9a024360ebd6c9bf5dc6e8651ca65d46270c`（A/B 均 ACCEPTED/PARTIAL）
- 同步模式：`CHECKPOINT`（仅本任务分支，未动 `main`、未合并、未强推）
- 结果：**PASS 10 / PARTIAL 2 / FAIL 0 / BLOCKED 0**（PARTIAL 为 AC-02、AC-10，均为"不能代测"类）
- 成果提交 `artifact_sha`：见同目录 `RECEIPT.md` §5（本报告随成果提交入库，报告内不写自身 SHA，避免自引用）

## 1. 做了什么

用户要求"自行读 TASK.md 完成常驻指令升级、兼容性修复、剩余验收测试与检查点交付"。实际执行顺序：

1. `fetch` + `ls-remote` 核对远端，确认 `task/AH-P12-D` = `796912a`，与 `HEAD` 相同后才领取；
2. `taskctl claim → 提交 → 推送 → 回读`，再 `start`（RUNNING）；
3. 定位豆包常驻指令真实机制，备份并按 5 条短规则增量写入；
4. 复现 5.1 解析故障 → 补 BOM → 双宿主实跑；
5. 给 `claim` 增加实时 `ls-remote` 核验（tracking 引用 ≠ 实时远端）；
6. 新写 11 项回归（含裸仓双 clone 竞争、NONE/普通任务零写入、敏感内容与 URL 不一致拒收）；
7. 双宿主跑新旧两套回归（31 + 11），产出证据日志；
8. 回执 → 状态/索引 → 推送 → 远端回读。

## 2. 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-01 | 定位实际常驻指令机制，备份且保留原规则 | PASS | 机制定位见 `docs/collab/DOUBAO_STANDING_RULES.md` §1；备份 `F:\AI-Hub\backups\doubao-standing-instructions-20261128-032638.json`（不入库）；原 1 条偏好未改 |
| AC-02 | 全新会话仅凭任务 ID 触发 | **PARTIAL** | 规则已写入并在本会话上下文可见（5 条 `mem://preference/...`）；**未在独立新会话实测**（自证不成立、并发开会与本任务写入冲突）。测试协议见 STANDING_RULES §4 |
| AC-03 | 已授权任务自动提交回执与成果并远端回读 | PASS | 本任务自身：claim `7a0fa4d` 推送后 `ls-remote` 回读一致；`taskctl submit` 校验三 SHA 后置 SUBMITTED；D4 用例亦全自动完成 new→claim→start→submit |
| AC-04 | 普通任务与 NONE 无远端写入 | PASS | D4（NONE 全流程，裸仓 refs 前后逐字相同）、D5（普通任务无 `.ai/tasks`、refs 不变） |
| AC-05 | 中文 PS 脚本 5.1/7 兼容 | PASS | 5.1 复现：`taskctl.ps1` 35 错、`validate-p12a.ps1` 13 错；补 BOM 后两文件 0 错；5.1 与 7 各跑完 31+11 项。**DSH 已安装副本未改**（按任务书） |
| AC-06 | 领取前实时远端 SHA 核验，推送回读后才开工 | PASS | 代码：`claim` 增加 `ls-remote` 核验（`E_SYNC_UNVERIFIED`/`E_SYNC_STALE`）；用例 D1（通过）/D2（tracking==HEAD 但 live 前进 → exit 3）/D3（远端分支被删 → exit 3）；本任务实际领取即按此流程 |
| AC-07 | 同 PENDING 基线双 clone 竞争，败方零执行 | PASS | D8：same base=true，两侧本地领取均 ok，A push exit 0、B push exit 3，远端 = A 的领取提交，标记 `exec-A.marker` 有 / `exec-B.marker` 无 |
| AC-08 | 敏感内容与 fetch/push URL 不一致分别被拒 | PASS | D6：伪造 `AKIA…` 样本 → precheck exit 3、HEAD 不变；D7：fetch≠push → exit 4、origin refs 不变、备用裸仓无写入 |
| AC-09 | 三 SHA、固定版本、任务发现与反馈回归 | PASS | 旧套件 31/31（含三 SHA、`remote` 发现、legacy v1.0）；新套件 11/11；双宿主同结果 |
| AC-10 | 真实 DSH 新会话证据 | **PARTIAL** | 不能代测（不改 DSH 配置、不假冒 DSH）。给出最小测试指令与证据要求（见 §8） |
| AC-11 | 不影响 Skills、知识库、他端与 main | PASS | 远端 `main` 仍 `0c80361`、`task/AH-P11-01` 仍 `97a66fa`；`E:\ob` 0 写入；未改 DSH 已安装副本 |
| AC-12 | 脱敏交付、回滚说明、缺口与冻结建议 | PASS | 本报告 §7–§9 + `DOUBAO_STANDING_RULES.md`；无私人指令全文、无本机敏感路径入库 |

## 3. 常驻指令（AC-01 / AC-02）

机制结论（详见 `docs/collab/DOUBAO_STANDING_RULES.md`）：

- 豆包桌面 agent_mode **没有** `AGENTS.md` 类文件常驻机制（workspace 下只有 `.skills` / `.sessions` / `conversation` / `experience`）；
- 应用内"自定义指令"为账号级、服务端存储，本机 `Preferences` 无相关键，**未改动**；
- 实际可用通道是**会话注入的偏好记忆**（每条 ≤50 字、每次新会话注入），本会话上下文即可见既有条目与新增 5 条。

写入的 5 条（原文见 STANDING_RULES §2）：任务 ID 触发读 `task/<id>`、已授权 CHECKPOINT 自行交付、不改 main/不强推、普通任务与 NONE 不上传、协作只报 ID/结果/SHA/链接。

备份与回滚：`F:\AI-Hub\backups\doubao-standing-instructions-20261128-032638.json`（改动前后全量 + ID）；回滚 `manage_preference action=deactivate preference_id=<id>`，逐条软删除、可审计。

## 4. 兼容性修复（AC-05）

复现（真实运行，5.1 = `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`）：

| 文件 | 修前 | 5.1 解析错误 | 修后 |
|---|---|---|---|
| `adapters/shared/taskctl.ps1` | 39,424 B，无 BOM，`0B107BC1…` | 35（`Unexpected token '}'` 等） | 40,498 B，BOM，`D01E014A…`，0 错 |
| `adapters/shared/tests/validate-p12a.ps1` | 30,278 B，无 BOM，`3CB97EE8…` | 13 | 31,158 B，BOM，`D1EC6C48…`，0 错 |
| `adapters/shared/tests/validate-p12d.ps1` | —（新增） | — | 22,281 B，BOM，`A6C97043…`，0 错 |

语义 diff：BOM 之外，`taskctl.ps1` 仅 `claim` 增加实时远端核验（约 14 行，见 §5）；两套测试脚本只改了夹具（裸仓 `HEAD→main`）与原生调用错误策略，**未改被测逻辑**。详见 `adapters/doubao/PROVENANCE.md` 新增段。

另外发现并规避的 5.1 坑（已写入 `DSH_ADAPTER_NOTES.md` §3）：原生命令 stderr（`git push/clone` 进度）在 `$ErrorActionPreference='Stop'` 下抛 `NativeCommandError`；`-Command` 字符串传参会被 5.1 剥引号（改用临时 `.ps1` + `-File`）；函数内 `$Args` 与自动变量冲突导致 splat 成空参。

实测结果：5.1 与 7 均跑完 `validate-p12d`（11/11）与 `validate-p12a`（31/31），退出码 0。

## 5. 领取与并发（AC-06 / AC-07）

代码改动（`taskctl.ps1` `claim` 段）：在 `HEAD == refs/remotes/<remote>/<branch>` 之后再加一步 `git ls-remote --heads <remote> <branch>`：

- 命令失败 → `E_SYNC_UNVERIFIED`（exit 4），提示"无法确认实时远端，拒绝领取"；
- 远端已无该分支 → `E_SYNC_UNVERIFIED`（exit 3）；
- 实时 SHA ≠ 本地跟踪引用 → `E_SYNC_STALE`（exit 3），提示先 fetch（跟踪引用不是实时状态）。

用例证据（沙箱，`F:\AI-Hub\test-workspace\p12d-sandbox`）：

- D1：`HEAD == tracking == live` → 领取成功（exit 0），输出 `live remote verified`；
- D2：cloneB `tracking == HEAD` 但 cloneA 又推了一笔 → exit 3 `E_SYNC_STALE`（证明只看跟踪引用会漏）；
- D3：远端分支被删、跟踪引用仍在 → exit 3 `E_SYNC_UNVERIFIED`；
- D8：同一 PENDING 基线（`raceBase == raceBaseB`）、`executor: any`，两侧先各自本地领取成功（`cA/cB` exit 0），再抢同一 ref：A `push` exit 0、远端 = A 的领取提交；B `push` exit 3（non-fast-forward 拒绝）；标记文件 `exec-A.marker` 存在、`exec-B.marker` 不存在 → **败方零执行**。
- 本任务实际流程同样走该门禁：`fetch` → `ls-remote` 796912a → `claim -SyncVerified` → 提交 `7a0fa4d` → 推送 → 回读 `7a0fa4d` 后才 `start`。

## 6. 负面测试（AC-04 / AC-08）

- D4：`sync_mode=NONE` 的任务走完 new→claim→start→成果提交→回执提交→submit（status=SUBMITTED），裸仓 refs 前后**逐字相同**（无远端写入）；
- D5：独立"普通任务"目录无 `.ai/tasks`、不触发任何协作动作，裸仓 refs 不变；
- D6：伪造样本（`AKIA` 前缀 + 16 位假串，运行时拼接）进暂存区 → precheck 拦截，`checkpoint-sync -Stage -Commit` exit 3，HEAD 不变（未产生提交），随后清理样本；
- D7：`git remote set-url --push origin <另一个裸仓>` 使 fetch≠push → `checkpoint-sync -Push` exit 4（`E_URL_MISMATCH`），origin refs 不变，备用裸仓无任何 ref（未泄漏）。

## 7. 回归（AC-09）

| 套件 | pwsh 7 | Windows PowerShell 5.1 | 覆盖 |
|---|---|---|---|
| `validate-p12a.ps1`（旧，31 项） | PASS 31 / FAIL 0，exit 0 | PASS 31 / FAIL 0，exit 0 | 角色/领取人/状态、三 SHA、dry-run、依赖、索引、非快进、远端发现、legacy |
| `validate-p12d.ps1`（新，11 项） | PASS 11 / FAIL 0，exit 0 | PASS 11 / FAIL 0，exit 0 | 实时远端核验、NONE/普通任务零写入、敏感内容、URL 不一致、竞争推送、5.1 解析、索引、main 不动 |

证据：`.ai/evidence/p12d-validation.log`（新，11 项逐条命令与退出码）、`.ai/evidence/p12a-validation.log`（旧，31 项，本轮复跑刷新）。

## 8. 未覆盖 / 需要他端做

| 项 | 状态 | 说明与下一步 |
|---|---|---|
| 全新豆包会话凭任务 ID 触发（AC-02） | PARTIAL | 需用户或另一会话执行 4 步协议（STANDING_RULES §4），证据为首轮回复 + 时间戳 |
| DSH 新会话加载与 URL 门禁（AC-10） | PARTIAL | 豆包不代测、不改 DSH 配置。最小测试：在 DSH 新会话发 `AH-P12-D`，检查是否读 `task/AH-P12-D`；再对"fetch≠push"的 clone 跑一次 `checkpoint-sync -Push`，期望 exit 4 |
| `git worktree` 双开并发 | 未覆盖 | 用两个独立 clone 做了等价竞争（D8）；worktree 共享对象库的差异未实测 |
| 身份认证 | 未做 | 与 A-R1 一致：仅逻辑角色校验（`E_ROLE`/`E_CLAIMER`），非身份认证 |
| Issue 镜像 | 未做 | 仓库未启用 Issue 流程，保持 `issue: none` |
| HTML/ZIP 写入测试 | 归属上游 | 按 A-R1 裁定 ⑤ 由 ChatGPT 负责 |

## 9. 变更清单、备份与回滚

| 文件 | 动作 | 说明 |
|---|---|---|
| `adapters/shared/taskctl.ps1` | update | BOM + `claim` 实时远端核验（新增 `E_SYNC_UNVERIFIED`） |
| `adapters/shared/tests/validate-p12a.ps1` | update | BOM + 夹具/原生调用兼容（未改断言） |
| `adapters/shared/tests/validate-p12d.ps1` | create | 11 项新回归 |
| `adapters/doubao/PROVENANCE.md` | update | AH-P12-D 段：前后哈希、语义 diff、未覆盖说明 |
| `docs/collab/DOUBAO_STANDING_RULES.md` | create | 机制、5 条规则、备份/回滚、测试协议 |
| `docs/collab/DSH_ADAPTER_NOTES.md` | update | §3 新增 3 个 5.1 坑与规避 |
| `.ai/reports/AH-P12-D.md`、`.ai/tasks/AH-P12-D/RECEIPT.md`、`.ai/evidence/p12d-validation.log` | create | 报告、回执、证据 |
| `.ai/tasks/AH-P12-D/TASK.md`、`.ai/tasks/index.json` | update | 状态、三 SHA、索引 |
| `.ai/{STATE,DECISIONS}.md`、`HANDOFF.md` | update | 状态、D-16..D-18、交接 |

回滚：脚本类改动均为 `git revert <本任务提交>` 即可；偏好记忆为 `deactivate`（逐条）；本地备份 `doubao-standing-instructions-20261128-032638.json` 保留改动前状态。旧版本文件在 git 历史中（`796912a` 为基线）。

## 10. 待上游决策

1. `claim` 的实时核验是否也应覆盖 `submit` 前（当前只在领取时强制）；
2. `E_SYNC_UNVERIFIED`（无法核验）与 `E_SYNC_STALE`（核验不一致）是否需要在协议 §13 各单列一条；
3. 常驻规则用"偏好记忆 5 条"承载是否可接受，或需应用级自定义指令支持（服务端，执行端无权限）；
4. `worktree` 并发是否必须实测（当前用双 clone 等效覆盖）；
5. `validate-p12d.ps1` 是否随 `taskctl.ps1` 一起作为共享回归基线长期维护。

## 11. 冻结建议

功能扩建到此为止。后续只按真实任务暴露的问题做维护性修复：优先 `claim`/`submit` 边界、5.1 兼容、门禁误报三类；不建议继续新增状态或 Skill。本任务不自行宣布"全面生产验收"，等待上游按 `REVIEW.md` 独立复核。
