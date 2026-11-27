# AH-P12-A · AI-Hub 双向协作协议升级（v1.1）执行报告

- 任务 ID：`AH-P12-A`
- 总体状态：**PASS（本地完成，任务分支已推，main 未动）**
- 执行端：豆包（Windows / PowerShell 7 + Windows PowerShell 5.1 双宿主，git 2.47.1，gh 2.94.0）
- Base：`0c803610e3194ab359fa7877750206950064fba0`（远端 `main`，与本轮起点一致）
- 成果提交 / 回执提交：见 `.ai/tasks/AH-P12-A/RECEIPT.md`（避免报告自指，SHA 只写在回执与 HANDOFF）
- 分支：`task/AH-P12-A`（未合并 main、未强推）

## 1. 本次做了什么（四点）

1. **协议升到 v1.1**：`F:\AI-Hub\protocols\EXECUTION_PROTOCOL.md` 由 v1.0（3,638 B / 103 行）扩到 v1.1（13,461 B / 256 行），保留 §0–§7 全部规则，新增 §8–§15：双向协作模型、任务 ID 与任务包 19 字段、八态生命周期（与 PASS/PARTIAL/FAIL/BLOCKED 正交）、Issue 协作面、回执/审查模板、同步安全口径（R2/R3/R5）、并发隔离、向后兼容。
2. **任务状态机落地**：新增 `adapters/shared/taskctl.ps1`（new/claim/start/submit/review/accept/changes/block/show/index/validate 共 11 个动作），把协议从"文档约定"变成"可执行约束"（非法转移 exit 3、领取冲突 exit 3、回执缺失 exit 2、回执与 head_sha 不符 exit 4）。
3. **模板三件套**：`docs/collab/templates/{TASK,RECEIPT,REVIEW}.md`（主副本 `F:\AI-Hub\protocols\templates\`）。
4. **最小验证 14 项全 PASS**：`adapters/shared/tests/validate-p12a.ps1` 在隔离沙箱跑 14 条断言，证据落 `.ai/evidence/p12a-validation.log`。

## 2. 前置审计（现场事实，均本轮实测）

### 2.1 目录与 Git 根

| 项 | 实测 |
|---|---|
| `F:\AI-Hub` 顶层 | 13 个目录（adapters/backups/collab/logs/manifests/mcp/memory/projects/protocols/reports/scripts/skills/test-workspace）+ `README.md`（5,581 B） |
| 是否 git 仓库 | **否**。`F:\AI-Hub` 本身无 `.git`；git 根只有 `F:\AI-Hub\collab\ai-hub-collaboration`（协作仓）与 `skills\shared\humanizer-zh`（第三方技能自带），另有 `test-workspace` 下 9 个沙箱仓库 |
| 协作仓 | 分支 `main`，HEAD `0c80361`，受控文件 38 个，工作区 **clean（0 项变动）**，无 stash、无未合并索引 |
| remote | 只有 `origin`：fetch 与 push 均为 `https://github.com/morerketoko/ai-hub-collaboration.git`（本轮 `ls-remote` 复核） |
| 远端 refs | `main`=`0c80361`、`task/AH-P12-01`=`0c80361`、`task/AH-P11-01`=`97a66fa`、`test/chatgpt-write-20261128`=`0ab1396` |
| 本地与远端 | **已同步**（`main` 与 `origin/main` 同为 `0c80361`，无落后/领先） |

### 2.2 协议与注册表

- `protocols\EXECUTION_PROTOCOL.md`：审计时是 v1.0 / 3,638 B / 103 行；仓库镜像 `docs/phase1/EXECUTION_PROTOCOL.md` 同为 3,638 B（v1.0 归档，本轮不动）。
- 版本差异实测：v1.1 相对 v1.0 为 **+164 / −10 行**；10 行删除全部是标题、版本行与角色标签措辞（如 `（上游 → 下游）`→`（v1.0 基线）`），**十条硬规则、状态定义、回流条件、与 github-checkpoint-sync 的衔接条款一行未删**。
- `skills\_registry.json`：`schemaVersion 1.0`，19 个技能条目，分类 A–E，`policy` 明确"AI-Hub 为共享主副本、单向同步、默认 dry-run"；`adapters.doubao.files` 记 6 个脚本哈希，`upstreamPrecheckSHA` 记上游原件哈希。

### 2.3 技能组织与脚本

| 层 | 内容 |
|---|---|
| `skills\shared\`（50 文件） | 跨端通用（obsidian-*、json-canvas、github-checkpoint-sync、humanizer-zh、frontend-design、find-skills、video-note-exporter、jiaozimianshi-jiaoan） |
| `skills\adapted\`（82 文件） | 需轻量适配（obsidian-cli、obsidian-excalidraw-cli、obsidian-headless、knap、defuddle、knowledge-radar、cut-draft、mc-blueprint-dump、dify-workflow-builder、zgks-data-refresh、memory-cleanup） |
| `skills\platform\`（7 文件） | 平台锁定（openai-codex-loop） |
| 共享版本 vs 适配版本 | `github-checkpoint-sync` 共享原件在 `skills\shared\`（SKILL.md 与 precheck.ps1 未改），豆包适配层在 `adapters\doubao\`（precheck fork + 编排 + 历史扫描 + 脱敏） |

脚本功能（读源码确认，非据历史描述）：

| 脚本 | 大小 | 实际功能 |
|---|---|---|
| `scripts\Search-Vault.ps1` | 2,074 B | 按关键词/标签在 Vault 检索，输出命中路径与片段（只读） |
| `scripts\New-CompassNote.ps1` | 6,699 B | 查重 → 建笔记 → 严格 YAML 探针 → 回读；`-Tags` 已做逗号归一 |
| `scripts\Sync-Skills.ps1` | 4,394 B | 主副本 → 各 Harness 目录的单向同步，默认 dry-run |
| `scripts\New-AssetManifest.ps1` | 11,115 B | 扫描资产生成 `ASSET_MANIFEST.json`（含 SHA256、大小、mtime） |

**发现**：`F:\AI-Hub\scripts\` 这 4 个脚本不在任何 git 仓库里（只有 `docs/manifest/ASSET_MANIFEST.summary.json` 入库）。属既有结构问题，本轮不改，列入 §9。

### 2.4 历史报告

`docs/phase1/` 9 份（EXECUTION_PROTOCOL、SHARED_ARCHITECTURE、SKILLS_COMPATIBILITY、MCP_COMPATIBILITY、MEMORY_INTEGRATION、ACCEPTANCE_TEST_REPORT、UPSTREAM_REPORT、ROLLBACK、README）；`reports/` 11 份（含 `AH-DSH-01.md`、`SECURITY_HARDENING_P12.md`、`GITHUB_CHECKPOINT_COMPATIBILITY.md`、`ASSET_MANIFEST.json` 129,165 B）。

### 2.5 R2 / R3 / R5 现状（重新验证，不引用历史结论）

| 编号 | 定义 | 本轮实测 | 判定 |
|---|---|---|---|
| R2 | precheck 只查暂存区，覆盖不到"已提交未推送"的敏感历史 | `precheck.ps1` 全文只有 `git remote -v`（L78–84），无 `ls-remote` / `rev-list` / 历史遍历；但 `checkpoint-sync.ps1` 在 push 前串了 `history-scan.ps1`（L276–283），链路已覆盖 | **仍在 precheck，链路已补**；按任务要求统一复用 `history-scan.ps1`，不新增第二实现 |
| R3 | 普通 remote URL ≠ 实际 push URL | `precheck.ps1` 只打印 `remote -v`；`checkpoint-sync.ps1` L256–273 用 `get-url --push --all` 取**全部** push URL、要求唯一、与授权 URL 归一化逐字比较，不符 exit 4 | **链路已覆盖**；判定顺序写入协议 §13 |
| R5 | PowerShell 5.1 `-File` 形参多值被截断 | 本轮再次踩到两次：①`-Acceptance a b` 第二个值变成位置参数，被绑到 `-Repo`；②`'-Action'` 带引号时被当成参数**值**而非参数名 | **仍在（PowerShell 本身行为）**；协议 §13 固化为"必须 `-Command` + 数组字面量 + 参数名不加引号"，`taskctl.ps1` 对含 `,` 的白名单条目直接 exit 2 |

### 2.6 其他执行端的未提交修改

- 协作仓工作区 clean，无他端未提交改动，无需 worktree 隔离。
- **但发现跨副本漂移**：`F:\AI-Hub\adapters\doubao\history-scan.ps1`（平台副本，`1EA52BA2…`，含中文路径修复）与仓库副本 `adapters/doubao/history-scan.ps1`（`3C37517B…`，旧版）不一致。按"不覆盖他端修改"原则，本轮只把这一个**已确认属于本端上一任务**的修复端口同步进仓库副本，其余 `precheck.ps1` / `checkpoint-sync.ps1` / `patterns.ps1` / `sanitize-for-upload.ps1` 哈希两侧一致，未动。

### 2.7 GitHub 写入测试回执

**存在，但证据等级有限**：

| 项 | 实测 |
|---|---|
| 载体 | 分支 `test/chatgpt-write-20261128`，提交 `0ab1396ae30e95cf3349c33207f6bb96060b03a4`，父 `0c80361`，+1 commit |
| 写入内容 | 仅 1 个 Markdown：`tests/chatgpt-connector-smoke-test.md`，203 B |
| 提交者 | `morerketoko`（`…@users.noreply.github.com`），时间 2026-11-27T18:17:05Z |
| 回读与哈希 | 提交里没有上游写的回读日志；本轮独立复算：下载内容 → 203 B、SHA256 `81680125…F569`、`git hash-object` = `c4dca3c7c7d30bd473035f94ff8b03785cf34d6e`，与远端 blob 一致 |
| 未覆盖 | 无 HTML 写入、无 ZIP/二进制写入、无"写入后上游自行回读"的记录、无冲突/回滚测试 |

结论：**"分支创建 + Markdown 写入"已可验证；"读回一致"由本端复算间接成立；HTML/ZIP 与上游侧回读仍属未验证**。不以用户口头确认代替该结论。

## 3. 能力复用矩阵

完整表见 `docs/collab/CAPABILITY_MATRIX.md`，摘要：

| 能力 | 判定 | 一句话 |
|---|---|---|
| 任务接收 | EXTEND | v1.0 任务包 → `.ai/tasks/<id>/TASK.md`（19 字段）+ taskctl |
| 上下文加载 | REUSE | 沿用 `context_refs` + 固定链接，新增 `base_commit` |
| 成果发布 | REUSE | 沿用白名单→precheck→commit→固定 SHA |
| 执行回执 | EXTEND | 模板 + 强制"先回执后 SUBMITTED" |
| 上游审查反馈 | GAP→EXTEND | 新增 REVIEW.md 与三态，补上原来没有的环节 |
| 文件完整性验证 | REUSE | 沿用 precheck + history-scan + SHA256 |
| Skills 注册与分发 | REUSE | 注册表只更新一个哈希，未新增技能 |
| 并发隔离 | EXTEND | 分支/worktree/领取冲突规则 |

Issue 自动化与无人值守轮询：**明确不做**（前者本轮不调 API，后者任务书禁止）。

## 4. 协议增量要点

- **§8** 任一端可同时是 issuer/executor；三通道（Issue / `.ai/tasks/` / 本地工作区），**git 为唯一事实来源**，Issue 冲突时以 git 为准。
- **§9** 任务 ID 正则 `^[A-Z][A-Z0-9]*(-[A-Z0-9]+)+$`；19 字段表；`base_commit` 不存在即 BLOCKED。
- **§10** 八态 + 转移表 + 谁能写；**`status` 与 `result` 正交**（`ACCEPTED` + `PARTIAL` 合法）；历史任务映射为 `ACCEPTED` 且注明"映射值"。
- **§11** Issue 标题/标签/四类留言格式；Issue 可缺省。
- **§12** 回执必含 12 组字段；`artifacts[]` 必须带 commit SHA。
- **§13** SYNC 三态分离；CHECKPOINT 六项条件；R2/R3/R5 口径；硬禁止（force push、自动合并 main、清他端改动、传凭据、改可见性）。
- **§14** 单工作区单 active task、`task/<id>` 分支、worktree 隔离、不碰他端未提交修改。
- **§15** v1.0 缺字段默认值；旧 Skill 语义不变。

## 5. 脚本与模板（是否新增 Skill：否）

| 文件 | 类型 | 职责边界 |
|---|---|---|
| `adapters/shared/taskctl.ps1` | 新增（共享件，非技能） | 只管任务记录的建/领/转/校验/索引；**不做** git 提交、不做网络、不做 Issue API |
| `adapters/shared/tests/validate-p12a.ps1` | 新增（测试） | 只跑沙箱断言并写证据日志 |
| `adapters/doubao/history-scan.ps1` | 更新（1 行） | 中文路径修复端口；语义不变 |
| `docs/collab/templates/*` | 新增 | 人读模板，不参与执行 |

**为何不新增 Skill**：任务要求的 8 项能力里，7 项能由既有 `github-checkpoint-sync`（提交/门禁）+ 脚本（状态机）覆盖；新增 Skill 只会把"任务层"与"检查点层"混在一起，违反"不重复建设已有 Skills"。注册表未新增条目，只更新 `history-scan.ps1` 哈希为 `1EA52BA29C42293E…`。若上游坚持要 Skill 形态，需给出"现有技能为何不能复用"的反证——本报告认为不成立。

## 6. 最小验证（14 条断言，全 PASS）

沙箱：`F:\AI-Hub\test-workspace\p12a-sandbox`（纯模拟数据，无个人资料）。证据：`.ai/evidence/p12a-validation.log`。

| 用例 | 覆盖任务书 §7 的哪条 | 结果 |
|---|---|---|
| T1 | 按 ID 建任务（TASK.md 落盘、初值 PENDING） | PASS |
| T2 | 按 ID 找到完整任务（id/base/scope/acceptance 可读） | PASS |
| T3 | 确定执行端与状态（claim → CLAIMED + claimed_by） | PASS |
| T4 | **识别他端已领取**（第二执行端领取 exit 3，文件哈希不变） | PASS |
| T5a | 识别依赖（依赖未 ACCEPTED → exit 3，BLOCKED-BY-DEP） | PASS |
| T6 | 允许范围确认后开工（RUNNING） | PASS |
| T7 | 生成标准回执（无回执 exit 2；有回执 → SUBMITTED + result） | PASS |
| T8 | 关联成果 SHA（回执 head_sha 与任务不符 → exit 4） | PASS |
| T9 | 识别待修改（CHANGES_REQUESTED → REVIEW.md → 返工回 RUNNING） | PASS |
| T10 | 同步权限不足保持本地（`-Push` 无授权 exit 4，remotes 为空） | PASS |
| T11 | 不改主分支/他端工作区（HEAD 不变、改动只在 `.ai/tasks`、他端文件哈希不变） | PASS |
| T12 | 旧版任务兼容（v1.0 风格无 base/branch → WARN，validate VALID） | PASS |
| T13 | 既有 Skill 兼容（`checkpoint-sync -WhatIfOnly` exit 0，索引与 HEAD 未变） | PASS |
| T14 | 索引生成（count/by_status 与任务一致） | PASS |

合计：**14 / 14 PASS**，`RESULT: PASS`，退出码 0。

## 7. 隐私与安全

- 沙箱与新增文件**不含个人数据**：模拟任务用 `MOCK-*`、`mock@example.invalid`，无真实姓名/路径/凭据。
- 未上传：`F:\AI-Hub\memory\`、任何会话库、任何凭据；本轮新增文件均在 `.ai/` `adapters/` `docs/` 白名单内。
- 未改：`E:\ob`（0 次写入）、`main` 分支、远端可见性、其他执行端工作区。
- 未做：force push、自动合并、stash/clean 他端改动、装依赖、开端口、建定时任务。

## 8. 偏离与限制（如实列出）

1. **未实现 Issue 自动创建/打标签**：本轮不调 GitHub API；Issue 为可选镜像，`TASK.md` 的 `issue:` 记 `none`。
2. **worktree 隔离只写规则未实测**：沙箱里验证的是"分支 + 不碰他端文件"，没有真开两个 worktree 并发跑。
3. **`F:\AI-Hub` 根不是 git 仓库**：`protocols/`、`skills/`、`scripts/`、`reports/` 均不在版本控制内，本轮只能把协议与模板镜像进协作仓 `docs/collab/` 作为版本留痕；权威副本仍在 `F:\AI-Hub\protocols\`。这是架构级问题，需上游决定是否把 `protocols/` 纳入仓库白名单。
4. **适配层双副本**：`adapters/doubao/`（仓库）与 `F:\AI-Hub\adapters\doubao\`（平台）同源但需手工同步；本轮修掉 1 处漂移，机制问题未解。
5. **`taskctl.ps1` 的 YAML 是子集解析**：只支持 `key: value` 与 `  - item`，不支持嵌套/多行字符串；模板刻意避开这些形态。
6. **`validate` 对 legacy 放宽**：`ACCEPTED` 且无 base/branch 只 WARN，不判 INVALID——否则历史任务会被误判。
7. **v1.1 有 10 行 v1.0 文本被改写**（标题/版本/角色标签），规则本体未删；严格"逐字一致"只对规则条目成立，对全文不成立。

## 9. 未解决 / 待上游决策

1. `protocols/`、`skills/`、`scripts/` 是否纳入协作仓白名单（当前只有 `.ai/` `docs/` `adapters/` 可推）。
2. `history-scan.ps1` 的中文路径修复是否回流到 DSH 上游原件（当前只改了适配层与仓库副本）。
3. R3 是否要把"fetch URL == push URL"升级为**硬拦截**（现在只有 push URL 校验，fetch 不一致仅 WARN）。
4. 生命周期是否需要 `CANCELLED`（本轮严格按任务书 8 态，没有加）。
5. GitHub 写入测试是否需要补 HTML/ZIP 与上游侧回读记录（当前只有 Markdown）。
6. 是否给 `qc`/`review` 增加"审查必须引用固定 SHA 链接"的强校验（现在是模板约定）。

## 10. 验收矩阵（对任务书 §8 交付要求）

| 要求 | 结果 | 证据 |
|---|---|---|
| 现状审计报告 | PASS | 本报告 §2 |
| 能力复用矩阵 | PASS | `docs/collab/CAPABILITY_MATRIX.md` |
| 执行协议增量修改 | PASS | `F:\AI-Hub\protocols\EXECUTION_PROTOCOL.md`（v1.1）+ 仓库镜像 `docs/collab/COLLAB_PROTOCOL_v1.1.md` |
| 任务与回执模板 | PASS | `docs/collab/templates/{TASK,RECEIPT,REVIEW}.md` |
| 脚本调整记录 | PASS | 本报告 §5（新增 2、更新 1，逐文件给出职责边界） |
| 最小验证证据 | PASS | `.ai/evidence/p12a-validation.log`（14/14） |
| DSH 适配说明 | PASS | `docs/collab/DSH_ADAPTER_NOTES.md` |
| 标准回执 | PASS | `.ai/tasks/AH-P12-A/RECEIPT.md` |

## 11. 同步状态

- 本地提交：是（`task/AH-P12-A` 分支，2 个提交：成果 + 回执）
- 远端推送：是（仅 `task/AH-P12-A`；`main` 未推、未合并、未强推）
- 门禁：precheck PASS → history-scan（首次推送扫全历史）PASS → push URL 唯一且等于授权 URL → `ls-remote` 复核一致
- 若门禁任一环失败：保持 `SYNC=NONE`，报告阻塞，不推。
