# Execution Report

- 任务 ID / 轮次 / 执行时间（含时区）：`AH-P11-01` / 第 1 轮 / 2026-11-28 00:54–01:20（UTC+8）
- 执行端、项目路径、版本/commit、环境：豆包工作（Windows 本机，完全访问模式）；仓库 `F:\AI-Hub\collab\ai-hub-collaboration`；git 2.47.1.windows.2、gh 2.94.0（`morerketoko`）；协议源 `github-checkpoint-sync` SHA256 `9592CF68…7EFF`
- 模式（假设）、授权等级 / SYNC：模式 **B**（执行 + 出报告 + 按授权固化检查点，A/B/C 语义 Skill 未枚举，按"报告模板 02-B"推定）/ `SCOPED_WRITE` / **NONE**
- 总体状态：**PARTIAL**

## 1. 结论摘要

**已完成（事实）**：DSH 的 `github-checkpoint-sync` 被原样继承——SKILL.md、两份模板、`precheck.ps1` 全部读懂并实跑；该 Skill 已作为豆包 `.user_skills` 条目落盘（4 个文件，与源逐字节同哈希）；适配层只加了"文件级白名单"一种匹配能力，其余检查逐字保留；9 份 Phase 1 材料脱敏后进入 `docs/phase1/`；本地检查点按白名单暂存并提交，未配置远端。

**关键证据**：上游 `precheck.ps1` 原文在 `.ai/` 子集上 `exit 0`；适配 fork 在含根文件的 20 文件全量上 `exit 0`；负向用例 `.env` / 假 token / png / 越界文件 → `exit 3`，未授权推送与授权 URL 不符 → `exit 4`，越界暂存 → `exit 5`；沙箱远端无任何推送记录。

**阻塞**：仓库创建与首次推送**未执行**（缺用户对 URL / 可见性 / 远端 / 分支 / 数据范围的授权），故 `SYNC = NONE`，无 Commit 链接可给。

**推断（非事实）**：技能在豆包"已加载技能列表"中的出现时机需重启会话确认——本轮只验证了文件落盘、哈希一致、YAML 严格解析通过、脚本可被执行，未验证平台二次加载。

## 2. 实际操作与变更

命令均为原文摘录（`<repo>` = `F:\AI-Hub\collab\ai-hub-collaboration`，`<sb>` = `F:\AI-Hub\test-workspace\git-sandbox`）。

| # | 命令（要点） | 退出码 | 结果 |
|---|---|---|---|
| 1 | `git init -b main`（`<repo>`） | 0 | 新建本地仓库，未设远端 |
| 2 | `git rm -r --cached -- .` | 0 | unborn HEAD 下清索引（`git restore --staged` 在此状态报 `could not resolve HEAD`） |
| 3 | `powershell -File <DSH>/precheck.ps1 -Repo <repo> -AllowPath '.ai/'` | 0 | `RESULT: PASS`（13 文件），上游原文可用 |
| 4 | `powershell -Command "& precheck(FORK) -AllowPath @('.ai/','docs/','README.md','HANDOFF.md','.gitignore')"` | 0 | `RESULT: PASS`（20 文件），文件级白名单生效 |
| 5 | 上游原文 + 根文件在暂存区（只给 `.ai/`） | 3 | 根文件被判越界 → 证明必须 fork |
| 6 | `sanitize-for-upload.ps1`（dry-run / `-Apply`） | 0 / 0 | 9 文件 14 处替换，残留 0，`RESULT: CLEAN` |
| 7 | `checkpoint-sync.ps1 -Stage -WhatIfOnly`（`<sb>`） | 0 | 白名单内 3 文件入索引，`.env`/`secret.md`/`img.png` 未动 |
| 8 | fork precheck，清单全放开（`<sb>`，6 文件） | 3 | `.env`（文件名+内容）、`secret.md`（文件名+token）、`img.png`（二进制+媒体）全拦 |
| 9 | fork precheck，仅 `.ai/`（`<sb>`） | 3 | 4 个越界文件被拦 |
| 10 | fork precheck，干净子集（`<sb>`） | 0 | 对照项 PASS，非"全拦" |
| 11 | `checkpoint-sync.ps1 -Push`（无 `-AllowPush`） | 4 | `UNAUTHORIZED … SYNC=NONE` |
| 12 | `checkpoint-sync.ps1 -Push -AllowPush -AuthorizedRepoUrl <不符>` | 4 | `remote url … != authorized …` |
| 13 | 暂存 `.env` 后 `checkpoint-sync.ps1`（`<sb>`） | 5 | `index contains out-of-scope files` |
| 14 | `git ls-remote --heads origin`（`<sb>`） | 128 | `repository not found` —— 从头到尾没有发生推送 |

**新增文件**（`<repo>`）：`.ai/PROJECT.md`、`.ai/STATE.md`、`.ai/DECISIONS.md`、`.ai/REPORT.md`、`.ai/upload-scope.txt`、`.ai/evidence/*.log`（5 份）、`docs/phase1/*.md`（9 份）、`README.md`、`HANDOFF.md`、`.gitignore`。

**新增文件**（`F:\AI-Hub`）：`adapters/doubao/precheck.ps1`（fork）、`adapters/doubao/checkpoint-sync.ps1`、`adapters/doubao/sanitize-for-upload.ps1`、`adapters/doubao/README.md`、`adapters/doubao/PROVENANCE.md`、`reports/GITHUB_CHECKPOINT_COMPATIBILITY.md`；`manifests/sync-backup-doubao-20261128-0110-github-checkpoint-sync.json`。

**豆包侧**：`.user_skills/github-checkpoint-sync/`（SKILL.md + 2 模板 + precheck，4 文件，mismatch=0）。

**未改动（实测）**：`F:\DSH\home\skills\github-checkpoint-sync\` 4 文件 mtime 均为 2026-11-27、哈希与改动前一致；`F:\DSH\home\skills` 仍 14 个目录；豆包内置 `.skills` 仍 105 个；AI-Hub `skills` 21 目录 / 140 文件、`memory` 10 文件、`scripts` 4 个；`E:\ob` 内 00:54 之后被修改的 `.md` = 0（最新一次为 00:20:29，早于本轮）。

## 3. 验收矩阵

| 验收项 ID | 实际执行方法 | 状态 | 证据位置/摘录 |
|---|---|---|---|
| AC-1 找到并理解原 Skill | 通读 SKILL.md（9 铁律 / S0–S6 / 退出码）、2 模板、precheck 全文；比对 SHA | **PASS** | SHA256 `9592CF68…7EFF`（DSH 与 AI-Hub 副本一致） |
| AC-2 AI-Hub 已含该能力，优先复用 | 检查 `skills/shared/github-checkpoint-sync`（4 文件） | **PASS** | 与源逐字节一致，未复制新建第二套 |
| AC-3 豆包可实际调用 | 装入 `.user_skills`；用豆包 PowerShell 实跑 precheck/编排脚本共 14 次 | **PASS** | mismatch=0；YAML `name=github-checkpoint-sync desc_len=267`；§2 全部命令由豆包执行 |
| AC-3b 平台加载清单可见 | 需重启客户端后确认技能列表出现 | **PARTIAL** | 仅验证落盘与解析，未重启 |
| AC-4 原 DSH Skill 不受影响 | 比 mtime、哈希、目录数 | **PASS** | 4 文件 mtime 2026-11-27；skills 目录 14 |
| AC-5 原有安全检查可运行 | 上游原文跑 `.ai/` 子集 | **PASS** | `RESULT: PASS` exit 0 |
| AC-6 模拟敏感文件被阻止 | `.env`（含假 API_KEY）、`secret.md`（假 `ghp_` token）、`img.png` 暂存后跑 fork | **PASS** | exit 3，6 条 BLOCK 明细见 `.ai/evidence/negative-tests.log` |
| AC-7 越界文件被阻止 | ①清单只给 `.ai/` ②暂存 `.env` 后跑编排脚本 | **PASS** | ①exit 3 四条 outside allowed scope ②exit 5 `index contains out-of-scope files` |
| AC-8 未授权推送被阻止 | ①`-Push` 无 `-AllowPush` ②授权 URL 不符 | **PASS** | 均 exit 4；`git ls-remote` 证明远端无记录 |
| AC-9 报告可正确生成 | 按七节模板写本文件并归档 | **PASS** | 本文件 + `.ai/reports/AH-P11-01.md` |
| AC-10 AI-Hub 原有资产不受影响 | 计数与 mtime 比对 | **PASS** | skills 21/140、memory 10、scripts 4；`ASSET_MANIFEST.json` mtime 00:46 未改 |
| AC-11 Phase 1 统计口径纠正 | 复核 T1–T19 真实记录 | **PASS** | 16 行证据 = PASS 14 / PARTIAL 1 / BLOCKED 1，追加 T17–T19 全 PASS（见 AI-Hub README 与验收报告更正说明） |
| AC-12 GitHub 仓库创建与首次推送 | 未执行（缺授权） | **BLOCKED** | `SYNC = NONE`，无 `gh repo create`、无 `git remote add`、无 push |
| AC-13 上游可读的固定 Commit 链接 | 依赖 AC-12 | **BLOCKED** | 无链接，仅本地路径 |

状态口径：PASS 10 / PARTIAL 1 / BLOCKED 2。

## 4. 调查发现

1. **上游 precheck 的多值 `AllowPath` 在 `-File` 调用形态下会被静默截断**（本轮最值得上报的一条）。
   `-AllowPath '.ai/','docs/'` 与 `-AllowPath .ai/ docs/` 两种写法，实际只生效了第一个前缀，脚本不报错、返回 `BLOCKED` 或 `PASS` 都按单前缀算。表现为"范围悄悄变窄"——**fail-closed，安全上不坏事**，但会让多前缀场景误判为越界。规避：用 `-Command` + 显式数组字面量调用（本适配层已改用此形态）。
2. **UTF-8 无 BOM 的 .ps1 在 Windows PowerShell 5.1 下会被按 ANSI 解码，可能吃掉下一行代码**。
   本轮 fork 首次运行时 `$scopeDir` 恒为 null，报 `You cannot call a method on a null-valued expression`；根因不是类型写法，而是中文注释的字节被误读后吞掉了紧随其后的赋值行。加 BOM 后同一文件 `PARSE-OK` 且行为正确。三个适配脚本已统一转 UTF-8 BOM。
3. **unborn 分支上 `git rev-parse HEAD` 会报 fatal 并污染输出**。`checkpoint-sync.ps1` 已改为按退出码判断并回落到 `(no commit yet)` / `(unborn)`；`git restore --staged` 在无 HEAD 时不可用，改用 `git rm -r --cached`。
4. **"有点就是文件"的启发式会让 `.ai` 这类点开头目录被当成文件**（本轮自身踩到并改掉）——最终采用"每条都当目录前缀 + 不带结尾 `/` 的条目再按精确文件匹配"的双重语义，`README.md`、`.gitignore`、`.ai/` 三种写法都能命中，无需猜测。
5. **已排除的假设**：不是权限问题（`gh` 已登录、scope 含 `repo`）；不是 git 版本过低；不是编码 BOM 之外的解析错误（`PSParser` 三脚本均 `PARSE-OK`）。

## 5. 偏离、风险与限制

- **偏离 1**：仓库根目录要放 `README.md` / `HANDOFF.md` / `.gitignore`，而上游 scope 只支持目录前缀，故必须 fork 出文件级白名单。差异仅此一处，退出码语义未变，上游原文仍并行跑作为对拍。
- **偏离 2**：`checkpoint-sync.ps1` 的编排（暂存→门禁→提交→推送四段式 + 证书式授权）是适配层新增，属"编排"而非"协议"；它不给协议加任何新状态或新字段。
- **假设**：任务包"模式 A/B/C"在 Skill 中未枚举，本轮按"B = 执行 + 出报告 + 按授权固化"推定，若上游另有定义需更正。
- **限制 1**：`ASSET_MANIFEST.json`（127,608 B，全量路径清单）未上传，只提交 9 份 md；如需可复算清单要另出摘要。
- **限制 2**：`precheck` 是辅助检查，不保证识别所有敏感值；本轮在其后仍人工过了一遍 `git diff --cached`（20 文件，逐条确认无凭据、无私人正文）。
- **限制 3**：二进制/图片证据当前无法同步（门禁默认拦截且无豁免），后续如需截图证据须上游另设授权路径。
- **风险**：仓库一旦推送，文件即离开本机磁盘。撤销只能靠删除远端提交（force 属禁区）或重建仓库，因此首次推送前必须由用户确认白名单与可见性。
- **未做**：未建远端、未 `gh repo create`、未推送、未设定时任务、未装任何新工具、未写 `E:\ob`。

## 6. 回滚与产物

| 对象 | 回滚方法 |
|---|---|
| 协作目录 | `Remove-Item -Recurse -Force 'F:\AI-Hub\collab\ai-hub-collaboration'`（仅删本轮新建目录，不含 AI-Hub 其他资产） |
| 豆包 `.user_skills\github-checkpoint-sync` | `Remove-Item -Recurse -Force '<doubao>\.user_skills\github-checkpoint-sync'`；登记见 `manifests\sync-backup-doubao-20261128-0110-github-checkpoint-sync.json` |
| 适配层脚本 | 删除 `F:\AI-Hub\adapters\doubao\`（不影响 DSH 原件） |
| 沙箱 | `Remove-Item -Recurse -Force 'F:\AI-Hub\test-workspace\git-sandbox'` |
| 材料脱敏副本 | 删 `docs/phase1/`，可从 `F:\AI-Hub\reports\` 原件重跑 `sanitize-for-upload.ps1 -Apply` 重建 |

产物实际路径：`F:\AI-Hub\collab\ai-hub-collaboration\`（本地已提交，无远端）；`F:\AI-Hub\adapters\doubao\`；`F:\AI-Hub\test-workspace\git-sandbox\`（测试夹具，可删）。

## 7. 待上游决策

1. **Phase 1 验收口径**：是否接受"16 行证据（PASS 14 / PARTIAL 1 / BLOCKED 1）+ 追加复验 T17–T19 全 PASS"这一口径，替代原"15 项"表述。
2. **材料范围**：9 份 md 是否足够；`ASSET_MANIFEST.json` 是否需要以"计数 + SHA 摘要"形态补上。
3. **BLOCKED 项（T6 自定义 MCP）**：平台无注册入口，已用脚本等价替代并实测通过，是否认可该替代。
4. **发现 1 是否要回写上游**：`precheck.ps1` 多值 `AllowPath` 静默截断，建议上游在 usage 里注明"多前缀请用 `-Command` 数组形式"，或让脚本对含逗号/引号的条目显式报错（当前是静默按单值执行）。
5. **二进制证据通道**：是否由上游定义一条受限授权路径。

---

规则：本文件不写自身提交 SHA；每个 PASS 都指了证据；本地路径只作索引。
