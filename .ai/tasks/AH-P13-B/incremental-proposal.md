# AH-P13-B · 增量提案（豆包侧）

- 性质：**提案，不是第二真源**。不覆盖 `ai-hub:memory/` 任何分册，不建新记忆库；批准后由上游按条目择一合并。
- 审计对象：`memory/` 8 分册 + 2 项目页、`skills/_registry.json`（23 条）、`scripts/Sync-Skills.ps1`、已存在的笔记交付机制（`New-CompassNote.ps1`、`video-note-exporter`）。
- 历史聊天：**未读取任何会话数据库或原始聊天全文**。本机不存在已批准的聊天归档导出流水线（见 §5），因此来源限定为：用户确认的偏好/决策、本机实测记录、公开任务分支的固定报告、脱敏后的执行过程。
- 精选上限 12 条，已去重：已有同义条目的只给"追加差异"，不重复建条。

> **R1 修订（2026-11-28，回应 REVIEW CHANGES_REQUESTED）**：① 全部引用改为 40 位完整 SHA；② 证据等级去掉"E2+"这一自造档，`AH-P12-D` 的报告 PASS 属执行端自评、任务仍是 SUBMITTED，不得称上游 PASS；③ DW-03 补"原子替换不解决 no-clobber/CAS 竞争"的边界；④ 可迁移能力改为"声明级"，`github-checkpoint-sync` 依赖 PowerShell 适配脚本，不是零依赖；⑤ 模板与案例加"不构成实际接手验证"声明。原有条目编号与结论不删改，只在原位修正。

## 1. 证据分级口径

| 级别 | 含义 | 可否当事实用 |
|---|---|---|
| E1 用户确认 | 用户在会话中明确要求/裁定 | 是 |
| E2 执行端自报（可复现） | 本机命令、退出码、自测计数可重跑 | 是，注明"执行端自报" |
| E3 上游已验收 | 审查记录标 ACCEPTED | 是 |
| E4 推测 | 从行为或文档推断，未实测 | 否，仅线索 |

> 本轮所有条目最高到 **E2**（执行端自报，未由上游独立复跑）。`AH-P12-D` 报告里的 "AC-05 PASS" 是执行端自评，该任务状态为 `SUBMITTED`，**不构成上游验收**；`AH-SR-01/SR-02/P12-D` 均未 ACCEPTED，引用只作线索。无 E3 条目。

## 2. 12 条增量

### DW-01 Git 中文路径被 quotepath 转义，导致 `git add` 与范围校验双双失真

- **问题**：自动提交脚本对含中文的路径执行 `git status --porcelain` 后直接 `git add`，报 `pathspec ... did not match`；改用暂存复查 `git diff --cached --name-only` 又误报越界。
- **已证原因/做法**：Git 默认 `core.quotepath=true` 把非 ASCII 路径转义为 `\350\247...`。改为 `git -c core.quotepath=false status --porcelain -z --untracked-files=all`，按 `\0` 切分并跳过 rename 的第二 token；复查同样加 `-c core.quotepath=false ... -z`。
- **未证实**：Git for Windows 之外（Linux/macOS）是否同样触发——按文档属跨平台行为，但本机未实测。
- **适用**：Git ≥ 2.x + Windows + 非 ASCII 路径；**失效条件**：脚本改用 `git status --porcelain=v2 -z` 并自解析，或仓库强制 `core.quotepath=false`。
- **证据**：E2。来源 2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`（报告 §9）、`23bea61e84b028e9e1e8afa45f3e0bf3764a9535`（状态）。
- **落点**：`LESSONS_LEARNED.md` 新增「Git / Windows」组（现无该组）。

### DW-02 "无变化不提交"不能当绝对断言，必须分层

- **问题**：断言"0 变更包 → 绝不产生提交"，实测必然失败——导出器每轮都会写 `manifests/sync-<时间戳>.json` 与索引。
- **已证做法**：拆两层——`--no-export` 时断言"绝对无提交"；允许导出时断言"提交只含白名单镜像文件、且不产生空提交"。
- **未证实**：其他导出器是否也有隐含时间戳产物；需按实现核对。
- **适用**：幂等/无副作用类自动化测试；**失效条件**：导出器改为内容寻址命名且不写时间戳。
- **证据**：E2。2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`。
- **落点**：`LESSONS_LEARNED.md`「测试设计」组（新增）。

### DW-03 原子写能避免"写穿链接"，但**不能**替代 no-clobber / CAS

- **问题**：append 前校验目标为普通文件，但校验与写入之间目标可能被换成 symlink 或被并发写者替换。
- **已证做法**：用 `os.replace(tmp, target)` 原子替换——替换的是链接本体，链接目标字节不变；实测 `wrote=True other=b'base'`。写入前另做"已存在即拒绝（no-clobber）+ base 哈希相等"的门禁。
- **边界（R1 补正）**：`os.replace` 只保证单次替换的原子性与"不写穿链接"。`exists → 校验 → replace` 之间仍有 **TOCTOU 窗口**：并发写者可在窗口内替换目标，最后写入者获胜（last-writer-wins），本实现**没有** inode 级 CAS，也没有强制文件锁。真正的 no-clobber 需要 `O_CREAT|O_EXCL` 创建或跨进程锁；若要"校验后目标未变才提交"，需比较 (dev, ino) 或内容哈希并用 `renameat2(RENAME_NOREPLACE)` 一类原语（Windows 无等价语义）。
- **未证实**：Windows 上非特权创建 symlink 的可用性因策略而异；本机 `os.symlink` 可用，未覆盖禁用场景（测试已留 PARTIAL 分支）；也未做多进程竞争实测。
- **适用版本**：Python 3.12.0 / Windows 11（本机）。**失效条件**：改用 `open(target,'wb')` 直写（会写穿）；或目标位于网络文件系统（原子语义不保证）。
- **证据**：E2。2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`。
- **落点**：`LESSONS_LEARNED.md`「文件与原子性」组（新增），标题按本条修正。

### DW-04 运行态目录必须与产物目录分离，否则仓库永远 dirty

- **问题**：导入器把预留、账本、隔离区、日志写在仓库内，`git status` 长期非空，自动化无法判断"本轮是否有真实变更"。
- **已证做法**：`changes/reservations/`、`applied/`、`ledger.jsonl`、`rejected/`、`quarantine/`、`logs/`、`.ka-stop`、`.ka-backoff.json` 全部 gitignore；只让镜像产物与源码受版本控制。
- **未证实**：多进程并发下 gitignore 是否足够（并发安全靠锁与账本，不靠 git）。
- **适用**：带本地状态机的自动化仓；**失效条件**：状态目录外置到用户数据区。
- **证据**：E2。2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`。
- **落点**：`DECISIONS.md` 追加一条「本地自动化：状态目录不入库」；`LESSONS_LEARNED.md` 交叉引用，不重复正文。

### DW-05 新增的强校验若前置于旧错误码，会静默改变对外契约

- **问题**：加入内容哈希强校验后，3 个原本期望"过期/目标存在/查重"错误码的用例改报 `E_APPROVAL_MISMATCH`，红灯 5 项。
- **已证做法**：明确判定顺序（格式 → 签名 → 内容哈希 → 过期 → 目标存在 → 查重），并在测试夹具里补齐 `content` 字段；契约变更必须同步测试与文档，不允许"新校验顺手覆盖旧语义"。
- **未证实**：外部调用方是否依赖旧顺序（无外部调用方记录）。
- **适用**：任何"加一道校验"的改造；**失效条件**：错误码合并为单一失败。
- **证据**：E2。2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`。
- **落点**：`LESSONS_LEARNED.md`「接口契约」组（新增）。

### DW-06 退出码必须与错误收集同源

- **问题**：期望 exit 4（未授权）实得 3（阻塞），因为写入 `apply_errors` 时未带 `exit` 字段，主流程只统计 `plan.rejects`。
- **已证做法**：错误对象统一携带 `exit`，退出码统计同时合并 `apply_errors` 与 `plan.rejects`；新增用例覆盖"部分成功 + 一条未授权"。
- **未证实**：其他分支路径是否仍有遗漏（当前 84 项覆盖）。
- **适用**：多类别错误聚合的 CLI；**失效条件**：改用异常冒泡统一出口。
- **证据**：E2。2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`。
- **落点**：`LESSONS_LEARNED.md`「CLI 与退出码」组（新增）。

### DW-07 校验模式不得默认 offline；短路会掩盖远端漂移

- **问题**：`preflight --offline` 走合成短路，远端已前进也不报 `E_REMOTE_STALE`，测试 T64 假绿。
- **已证做法**：生产策略写死 `mode: production`，offline 一律拒绝；preflight 必须在线 fetch；测试里用在线 preflight 才断言漂移。
- **未证实**：离线场景下的降级策略（本轮直接拒绝，未做只读缓存方案）。
- **适用**：依赖远端状态的提交门禁；**失效条件**：引入可信的远端快照缓存。
- **证据**：E2（设计决策，已落策略文件）。2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`。
- **落点**：`DECISIONS.md` 追加「生产门禁默认在线，离线只作显式例外」。

### DW-08 授权信任锚放仓外，仓内审批一律视为不可信

- **问题**：审批 JSON 存在仓库里，谁能改仓谁就能伪造授权。
- **已证做法**：owner 在仓外生成密钥（`~/.ka/trust-anchor.json`），审批带 `key_id` + HMAC `sig` + `content_sha256` + `expires_at` + `change_id`，校验时只读仓外锚；审批一次性预留（reservation），append 需 `base_sha256`、create 禁止带 base。
- **未证实**：真实 owner 锚尚未生成（刻意未启用生产），仅用合成锚跑通往返（`sig=8296b84f…`（HMAC 值前缀，非 commit SHA） 校验通过）。
- **适用**：本地自动化授权链；**失效条件**：改用操作系统凭据库/硬件密钥。
- **证据**：E2。2026-11-28。公开 SHA：`572f8059e3c5fe3468dbaf274f397c811a06c846`。
- **落点**：`DECISIONS.md` 追加「授权锚在仓外、绑定字段、一次性」；并记"生产锚未落地"为待决策。

### DW-09 Windows PowerShell 5.1 解析中文脚本需 UTF-8 BOM

- **问题**：同一批中文 `.ps1` 在 pwsh 7 正常，在 5.1 报大量解析错误，任务门禁直接失败。
- **已证原因/做法**：5.1 按 ANSI 代码页读取无 BOM 文件。给脚本补 UTF-8 BOM 后，`taskctl.ps1` 35 错 → 0、`validate-p12a.ps1` 13 错 → 0；5.1 与 7 各跑 31+11 项结果一致。写入方式：`[IO.File]::WriteAllText(path, text, New-Object Text.UTF8Encoding($true))`。
- **未证实**：非中文注释脚本是否也需 BOM（推测：含任何非 ASCII 字符即需，E4）。
- **适用版本**：Windows PowerShell 5.1（build 19041 实测）+ pwsh 7（同一批脚本 0 错）。**失效条件**：全端统一 pwsh 7 且强制 UTF-8。
- **证据**：E2（执行端自报：复现 35/13 个解析错误、补 BOM 后为 0、双宿主各跑 31+11 项；未由上游复跑）。`AH-P12-D` 报告中的 AC-05 为执行端自评 PASS，任务仍 `SUBMITTED`，不称上游 PASS。2026-11-28。公开 SHA：`40910e83e346b8144269e2c2ae3db28c106374a7`（报告）。
- **落点**：`LESSONS_LEARNED.md`「PowerShell」组；`ENVIRONMENT.md` 增加"5.1 可用性以 BOM 为前提"一行。

### DW-10 技能"装了没生效"先查 frontmatter 三件事

- **问题**：装 9 个技能只出现 8 个，客户端无报错。
- **已证原因/做法**：`SKILL.md` 首行必须是 `---`；`name`/`description` 必须可被 YAML 解析；文件不得带异常 BOM 或编码错乱。判定命令：`Get-Content SKILL.md -TotalCount 1` 必须等于 `---`；`Sync-Skills.ps1` 已加前置守卫告警。
- **未证实**：不同客户端对 `name` 与目录名不一致时的取舍（未系统测）。
- **适用**：豆包/DSH/Codex 任一端安装技能；**失效条件**：客户端改为严格 schema 校验并报错。
- **证据**：E1（用户在场确认现象）+ E2（实测修复）。2026-11-28。公开 SHA：无（本地经验，已在 `DECISIONS.md` 记录）；不附私有路径。
- **落点**：**已存在**于 `DECISIONS.md` 与 `LESSONS_LEARNED.md`；本条只建议追加"三查清单 + 判定命令"一行，不新建条目。

### DW-11 "已安装"不等于"本会话可见"，能力盘点要以披露集合为准

- **问题**：按目录统计技能数会高估可用能力，导致"这个端能做 X"的结论失真。
- **已证数据**：豆包本端 118 项（内置 99 / 用户 13 / 插件 6），本会话披露 69 项，**49 项已安装未披露**；全部含 `SKILL.md`；与 hub 同名 10 项、同内容 9 项。
- **未证实**：未披露项是否仍可被路由命中（平台未披露规则），故一律记 `UNKNOWN`。
- **适用**：跨端能力矩阵与迁移评估；**失效条件**：平台提供稳定的"会话可用技能"接口。
- **证据**：E2。2026-11-28。公开 SHA：`b5a725ac78463d68c1ac39284203489bd70f7936`（清单+报告）、`5fccfba00d679ec0d019131f2718e710b3645c58`（状态）。
- **落点**：`ENVIRONMENT.md` 追加"技能计数口径"三行；`PROJECT_INDEX` 不新增项目。

### DW-12 并行任务用独立 worktree + 实时远端核验，不靠本地 tracking 引用

- **问题**：多任务并行时在同一工作副本切分支，会碰到他端未提交改动；只看 `origin/<branch>` 本地引用会漏掉远端新提交。
- **已证做法**：每任务一个 `git worktree`（独立路径、独立分支），领取前 `git fetch` 后比对 `HEAD` 与 `ls-remote` 实时值；不一致即停（`E_SYNC_STALE`）；推送后 `ls-remote` 回读。
- **未证实**：worktree 数量上限与 Windows 路径长度限制（本机 3 个并存无异常，E4 扩展性）。
- **适用版本**：CHECKPOINT 协议 v1.2（`534a9a024360ebd6c9bf5dc6e8651ca65d46270c`）+ Git 2.47.1 + Windows。**失效条件**：改用服务端分配工作副本。
- **证据**：E2（执行端自报：本轮实际创建独立 worktree、`claim` 时比对 `HEAD` 与实时 `ls-remote`、推送后回读；`AH-P12-D` 的 AC-06 为执行端自评 PASS，任务未验收）。2026-11-28。公开 SHA：`40910e83e346b8144269e2c2ae3db28c106374a7`、`534a9a024360ebd6c9bf5dc6e8651ca65d46270c`。
- **落点**：`AI_WORKFLOW.md` 追加「并行任务：worktree + 实时核验」小节。

## 3. 与现有分册的去重对照（AC-3）

| 分册 | 现有覆盖 | 本提案动作 |
|---|---|---|
| `INDEX.md` | 只做入口与可信度分级 | 不改；新增条目不改变"按需读 1–2 篇"原则 |
| `DECISIONS.md` | DSH 迁 F 盘、Obsidian 主库裁定、cutcli、AI-Hub Phase 1、主库裁定 | **追加 3 条**（DW-04/07/08），不删旧条 |
| `LESSONS_LEARNED.md` | 视频/音频/OB/剪映/MC/平台/本轮 七组 | **追加 5 组**（Git、测试设计、文件原子性、接口契约、CLI 退出码），并给 DW-09/10 加行 |
| `ENVIRONMENT.md` | 磁盘、三端、CLI、库 | **追加** 2 处（5.1 BOM 前提、技能计数口径） |
| `PROJECT_INDEX.md` | 活跃/休眠项目 | 不改（本轮不产生新项目） |
| `AI_WORKFLOW.md` | 角色分工 + 5 条流程 | **追加** 1 条流程（DW-12） |
| `VAULT_RULES.md` / `USER_PREFERENCES.md` | 库规范 / 用户偏好 | 不改（无新增证据） |
| `projects/*.md` | AI-Hub、Obsidian 运营 | 不改（细节归本提案） |

不新建 `MEMORY_V2.md`、不建独立索引、不改 `_registry.json`。

## 4. 可迁移给 Codex 的安全能力与冲突（AC-4）

只读核对 `_registry.json`（23 条）与 `AH-SR-02`（118 项）：**不做分发**，只给建议与冲突记录。**本表全部为声明级判断**：只读 `SKILL.md` 与注册表字段，未在任何一端实际装载或执行，不能当作"已验证可运行"。

| 能力 | 判定 | 理由 |
|---|---|---|
| `github-checkpoint-sync` | 可迁移（**非零依赖**） | 依赖 `git` + 自带 PowerShell 适配脚本（`taskctl.ps1` / `checkpoint-sync.ps1` / `precheck.ps1` / `history-scan.ps1`），且脚本须兼容 5.1/7（见 DW-09）；无私人数据 |
| `humanizer-zh` | 可迁移 | 纯文本改写规范，无外部 CLI 依赖 |
| `find-skills` | 可迁移 | 只读技能发现，无外部 CLI 依赖 |
| `frontend-design` | 可迁移 | 设计规范类，无外部 CLI 依赖 |
| `obsidian-markdown` / `obsidian-bases` / `json-canvas` | 条件可迁移 | 无外部 CLI 依赖，但需 Codex 侧明确"是否允许写库"；`VAULT_RULES` 的单向交付边界须一并带入 |
| `video-note-exporter` | 条件可迁移 + **有冲突** | 需 Media Extended 时间戳约定；`AH-SR-01`（`a0ea15a9aeb0a80b7b9ce6e5c5dcee42ce110654`）记录 DSH 侧与 hub **同名不同哈希（DRIFT 1）**，迁移前必须 `Sync-Skills.ps1 -Check` 定版，禁止直接覆盖 |
| `jiaozimianshi-jiaoan` | 条件可迁移 | 初中语文题型结构，与豆包 `doubao-lesson-plan` 属补充关系，不合并 |
| `knap` / `defuddle` / `obsidian-headless` | **不可迁移（BLOCKED-DEP）** | 外部 CLI 未安装，装了技能也只能读不能用 |
| `memory-cleanup` | **不建议迁移** | 直接操作 Codex 会话库，属 Codex 原生能力，外部分发会重复且危险 |
| `feishu-cli` | **不建议迁移** | 豆包 `lark-*` 已更新覆盖，迁移等于造旧副本 |
| `cut-draft` | **不建议迁移** | 绑定本机 `cutcli` 与草稿目录，跨端不可移植 |

> 更正（R1）：原文把前 4 项写成"零依赖"不成立——`github-checkpoint-sync` 的可用性由脚本层决定；`obsidian-*` 需要 Obsidian 语境的读写策略。注册表 `deps` 字段为空只表示"无外部可执行文件依赖"，不等于"无运行时依赖"。

冲突清单：

1. `video-note-exporter` 同名不同版（hub vs DSH），未定版前任何一端都不得自动覆盖。
2. `AH-SR-02` 显示豆包已有 9 个与 hub 哈希一致的同内容副本 → 可作为"主副本内容稳定"的旁证，但不构成分发授权。
3. Codex 侧已有 9 项原生技能（含 `video-note-exporter` 等 4 项同名候选），迁移会形成"同名双份"，需先做覆盖矩阵再动手（归 `AH-P13-A` 执行端裁定）。

## 5. 聊天归档与笔记交付机制的审计结论（AC-1）

| 入口 | 实测 | 结论 |
|---|---|---|
| 豆包会话库 `<doubao>/workspace/.sessions` | 存在，Chromium/会话索引结构 | **未读取**；不迁移、不导出 |
| Codex `thread_history_1.sqlite`（122 MB） | 仅从既有报告得知大小 | **未打开**；禁止整库读取 |
| DSH `storages/workspace.json` | 只读登记，未读正文 | 未使用 |
| 笔记交付机制 `scripts/New-CompassNote.ps1` | 只读源码确认：查重（正文哈希 + 标题）、YAML 基线、`SKIP`/`POSSIBLE_OVERLAP` | 可复用的**交付**机制，不是聊天归档 |
| `video-note-exporter` | 字幕 → Media Extended 时间戳笔记 | 内容加工，不是聊天归档 |
| `dsh-chrono-archive` | 上游已核实为 UI 主题项目 | **不误用**为聊天归档 |

结论：本机**不存在已批准的聊天归档流水线**，也没有可安全引用的聊天导出目录 → AC-1 中"历史聊天"部分标 **BLOCKED（无归档入口）**，改用 memory 分册 + 公开任务报告 + 本机实测，不破解、不全量导出会话库。

## 6. 接手摘要模板（AC-5）

> 适用范围：**只作为填写格式**。模板本身不证明任何任务可被接手；真实接手必须由接手端独立读取远端固定 SHA、复跑入口并确认原执行端已停止。本轮**未做**这样的演练，AC-5 只到"模板 + 历史案例"层。

```
## 接手摘要 · <task_id> · <一句话目标>
- 状态：<PENDING|RUNNING|SUBMITTED|CHANGES_REQUESTED|ACCEPTED> / 结果：<PASS|PARTIAL|FAIL|BLOCKED>
- 固定成果：<branch>@<artifact_sha 40 位>（公开）；私有侧：<已脱敏：有无私有提交>
- 回执：<receipt_sha 40 位>　基线：<base_commit>　远端头：<remote_head_sha>（回读时间）
- 已完成：<3–5 条，带证据文件相对路径 + 来源 commit>
- 剩余工作：<逐条，标明是否需要上游批准>
- 阻塞：<无 / 具体阻塞 + 已尝试>
- 未提交内容：<无 / 本机草稿位置类别（不入库）>
- 权限与边界：<禁止项：main、他端配置、凭据、私人库>
- 原执行端停止确认：<已停止 / 仍在运行（勿并行）> + 判定依据
- 复跑入口：<命令 + 期望退出码>
```

## 7. 脱敏案例：KA-P20-01 R1（豆包侧真实接手场景）

> 声明：以下为**历史案例**，用于示范字段怎么填；未经接手端独立复跑，不能据此推定"该任务可安全恢复"。私有仓只给分支名，不给链接与路径。

- **背景**：公开仓任务被上游判 `CHANGES_REQUESTED`（5 项 P0 + 1 项 P1），要求修订后重新交付。
- **固定成果**：公开 `task/KA-P20-01` @ `23bea61e84b028e9e1e8afa45f3e0bf3764a9535`（成果 `572f8059e3c5fe3468dbaf274f397c811a06c846`、回执 `0eb6c28363942b9513e1a7d717b57e1c41b67f78`）；私有实现仓 `task/KA-P20-01` @ `9133126`（私有仓短 SHA，公开侧不可解析，不公开链接）。
- **已完成**：判定顺序重排 + git 中文路径修复 + 原子写/no-clobber + 信任锚签名 + 在线 preflight；自测 84/84 PASS（原 60 + 24 负面/故障注入）。
- **剩余工作**：append 降级方案待裁定；生产信任锚未生成（刻意未启用）；上游复审。
- **阻塞**：无技术阻塞；`PARTIAL` 因两项能力未落地，不宣称 PASS。
- **未提交内容**：测试沙箱与跑分日志在本机工作区（已 gitignore），不入库。
- **权限与边界**：未改 `main`、未合并、未强推、未启用生产同步。
- **原执行端停止确认**：本任务由豆包连续执行，无并行他端；判定依据为分支头与远端一致、工作区干净。
- **可复制点**：先读 REVIEW 再改代码；每个失败用例定位到"最底层原因"（引号转义 → 三层递进）；测试拆绝对断言与条件断言。

## 8. 不做与待批准

- 不写 `memory/` 任何文件，不改 `_registry.json`，不执行 `Sync-Skills.ps1 -Apply`。
- 不建 `AH-SR-01` 式的第二注册表；跨端统一汇总由上游另定。
- 私人来源仅以"存在/不可读"记录，不列路径、链接或 ID。
