# AH-P13-C · DSH 专业工作流与故障经验增量共享（R1）

- task_id: `AH-P13-C`（issuer `chatgpt` / executor `dsh`）
- base_commit: `534a9a024360ebd6c9bf5dc6e8651ca65d46270c`
- branch: `task/AH-P13-C`
- 同步模式: `CHECKPOINT`（仅本任务分支；`main` 未动、未合并、未强推、未重写历史）
- 版本: R1（回应 `REVIEW.md` 的 CHANGES_REQUESTED；R0 提交保留不改写）
- 结果: **PARTIAL**（2 PASS / 5 PARTIAL / 0 FAIL）——不声明整体 PASS；AC-1..AC-5 为 PARTIAL（范围限制），AC-6/AC-7 为 PASS
- 性质: 只读审计 + 增量提案；未安装依赖、未启用后台任务、未调用付费 API、未改生产配置

## 0. 结论

1. 现有知识不是"没有"，而是**分散在三处且没有统一入口**：DSH 常驻规范（`<DSH_HOME>/AGENTS.md`，16971 B）、AI-Hub memory 8 分册（25 939 B）、技能注册表（`<AI_HUB>/skills/_registry.json`，11737 B / 21 项）。三处口径不一致（14 / 21 / 61 / 118 分属不同含义），必须先定义"数的是什么"再引用。
2. 可迁移给 Codex 的经验集中在两类：**流程纪律**（检查点三 SHA、门禁顺序、预算门、只读侦察）与**具体踩坑**（PowerShell 5.1 BOM、`-AllowPath` 语义、`Set-Content` CRLF 破坏补丁、SKILL.md frontmatter）。前者跨端通用，后者绑定 Windows 本机。
3. 平台专有技能（豆包 99 内置、Codex `.system`、DSH app.asar 核心 6）**不可迁移**，只能迁移方法与踩坑，不能复制正文。
4. 历史聊天归档入口可审计（Codex 会话库 122 MB、DSH 会话目录），但正文未读——本任务未获逐条授权，按协议记 PARTIAL，不冒充"已审计内容"。

## 1. 只读审计范围与实际命令（AC-1）

路径一律以占位符标注；占位符到本机实际值的映射**只存本机**，不进入公开仓库。

| 对象 | 占位路径 | 本次读取方式 | 结果 |
|---|---|---|---|
| DSH 常驻规范 | `<DSH_HOME>/AGENTS.md` | 全文只读 | 16971 B / 201 行，协作段 153–201 |
| Codex 常驻规范 | `<CODEX_HOME>/AGENTS.md` | 全文只读 | 3556 B |
| memory 分册 | `<AI_HUB>/memory/*.md` | 8 册按需只读 | 25 939 B |
| 记忆入口协议 | `<AI_HUB>/memory/INDEX.md` | 只读 | 只读 1–2 册、四级可信度 |
| 技能注册表 | `<AI_HUB>/skills/_registry.json` | 只读解析 | 11737 B / 21 项 / A–E 五类 |
| 兼容性文档 | `docs/phase1/SKILLS_COMPATIBILITY.md` | 只读 | 5813 B |
| 记忆集成文档 | `docs/phase1/MEMORY_INTEGRATION.md` | 只读 | 3211 B |
| 协作协议 | `docs/collab/COLLAB_PROTOCOL_v1.2.md` | 只读 | 19763 B |
| 参考报告三份 | 固定 SHA 取回 | `git show <sha>:…` | AH-P12-D `40910e83` / AH-SR-01 `a0ea15a9` / AH-SR-02 `5fccfba0` |
| 历史聊天归档 | `<CODEX_HOME>` 会话库 + DSH 会话目录 | 仅入口/体积/格式 | 未读取任何正文 |

未读且明确不读：凭据文件、浏览器 Cookie/登录态、未授权会话库、私人笔记、聊天全文。占位符对照表：

| 占位符 | 含义 |
|---|---|
| `<DSH_HOME>` | DSH 用户目录 |
| `<CODEX_HOME>` | Codex 用户目录 |
| `<AI_HUB>` | AI-Hub 主副本目录 |
| `<VAULT>` | Obsidian 库根 |
| `<DATA_ROOT>` | 业务数据根目录 |
| `<WORKSPACE>` | 本地试验工作区根 |

## 2. Codex 可迁移矩阵（AC-2）

计数口径先分开写，避免把不同含义的数字混引：

- `注册项`：`_registry.json` 实测 **21** 项；AH-SR-02 正文引用为 23 条（其口径含 2 条非注册表条目），差异待上游合并时统一，本报告一律用 21。
- `DSH 可见项`：AH-SR-01 **61** 项（用户级 14 / 平台捆绑 35 / asar 6 / 插件 1 / 仅目录 5）。
- `豆包可见项`：AH-SR-02 记录**已安装 118** 项；其中正文给出**可核对明细 69 项**（名称+定位+能力），其余未展开。故本矩阵只对 69 项可核对部分作能力判断，118 仅作规模口径，不据此宣称"118 项均可用"。
- `Codex 可见项`：本机 10 项（另有 `.system` 平台内部，不计入可迁移集）。

| Codex 现有 | hub 分类 | 判定 | 依据 |
|---|---|---|---|
| `find-skills` | B | 直接可用 | 纯提示词，无外部依赖 |
| `frontend-design` | B | 直接可用 | 同上 |
| `humanizer-zh` | B | 直接可用 | 同上 |
| `video-note-exporter` | B | 直接可用（依赖链长） | 需 yt-dlp / B 站 API / 妙记，缺一即降级 |
| `feishu-cli` | E | 重复，不迁移 | 豆包 `lark-*` 已覆盖同名能力 |
| `dify-workflow-builder` | C | 轻量适配 | 需 Dify 实例与 API Key |
| `memory-cleanup` | C | 需改路径 | 规则绑定本机盘符与 Junction |
| `zgks-data-refresh` | C | 需改路径 | 绑定 `<DATA_ROOT>` 下的栏目清单（58 个官方栏目） |
| `openai-codex-loop` | D | 平台锁定，不迁移 | 描述 Codex 自身协同流程，反向即原生能力 |
| `.system` | — | 平台内部 | 不可读、不可分发 |

hub 有、Codex 无（可迁移候选，按需）：

| 能力 | hub 分类 | 迁移成本 | 前置 |
|---|---|---|---|
| `github-checkpoint-sync` | B | 低 | git 2.47+、PowerShell 5.1、仓库分支授权 |
| `obsidian-markdown` / `bases` / `json-canvas` | B | 低 | 需 Obsidian vault；纯语法类可先迁 |
| `obsidian-cli` / `excalidraw-cli` | C | 中 | 需 Obsidian 常驻 + CLI 路径 |
| `cut-draft` | C | 中 | 需 `cutcli` 可执行 |
| `knowledge-radar` | C | 中高 | 需网络 + 视频笔记链路 |
| `mc-blueprint-dump` | C | 中 | 需 Minecraft 存档与版本 |
| `jiaozimianshi-jiaoan` | B | 低 | 纯写作流程 |
| `podcast-ielts-critique` | E | 低（重复度高） | 与豆包同源哈希一致 |
| `defuddle` / `knap` / `obsidian-headless` | C | **阻塞** | 本机缺可执行文件（BLOCKED-DEP） |

结论：Codex 侧真正缺的是 **Obsidian 家族 + 检查点协议 + 图片/剪映类本机工具封装**；其余多为重复或平台锁定。

## 3. 可复用经验（AC-3，12 条封顶）

等级采用 memory INDEX 四级：`【确认】`＝本任务或可公开回读的实测、`【决策】`＝已落地但本任务未独立复跑、`【推测】`＝推断、`【待验证】`＝仅有本机记录未复核。每条给固定公开 SHA 或明确的"非公开来源"标记，并写适用版本与失效条件。

### E01 检查点三 SHA 链路【确认】
- 适用版本：taskctl v1.2 + `github-checkpoint-sync`（DSH 0.1.5-rc.1 环境）。
- 步骤：`claim → start → 成果提交（artifact）→ RECEIPT 提交 → 状态/index 提交 → push → ls-remote 回读 → 回填 remote_head`。
- 固定证据：AH-P12-B `4a80ebbae2e108f08a661a9ae010c18fb65bda99`；SF-03 `f00bd58f85e473b6fbcb4454851b811b38eb534f`；本任务 `de68aed94a77cbf4ff94c44c06f649c8990f36bd` + `2d2cd2b545a4a6b40359b3c1f67d4145eabc7fe8`。
- 失效条件：协议升版改动回执字段、或 submit 门禁改成"artifact 必须等于 HEAD"。

### E02 PowerShell 5.1 执行含中文脚本必须 UTF-8 BOM【决策】
- 适用版本：Windows PowerShell `5.1.26100`（本机无 pwsh 7）。
- 现象：无 BOM 时按 ANSI 解析，报 `Unexpected token` 或把中文路径写成乱码目录。
- 做法：生成 BOM 临时副本执行，不改仓库原文件；临时目录必须**一并复制依赖脚本**，且只对无 BOM 文件转一次（双 BOM 会破坏 `param()`）。
- 固定证据：AH-P12-D `40910e83e346b8144269e2c2ae3db28c106374a7` 报告 AC-05；本任务实测双 BOM/缺依赖两种失败形态（证据日志 E12）。
- 等级说明：AH-P12-D 自身仍为 SUBMITTED/未验收，故本条按【决策】而非独立【确认】。
- 失效条件：改用 pwsh 7 或所有脚本已统一 BOM。

### E03 门禁顺序与常见误判【确认】
- 适用版本：`adapters/doubao/precheck.ps1` + `history-scan.ps1`（fork 支持精确文件条目）。
- 顺序固定：precheck(staged) → history-scan(全待推) → push URL 唯一 → push → `ls-remote` 回读 → 回填。
- 误判：`-AllowPath` 是**目录前缀**且必须数组逐项传（逗号串会被当成单个条目 → 全 BLOCK）；`-File` 多值数组会被截断，须 `-Command` + 数组。
- 固定证据：SF-02 报告；本任务在同一仓库实测"逗号串→BLOCK / 数组→PASS"，并实测 `-BaseSha` 误塞路径值报 `BaseSha looks invalid`。
- 失效条件：适配器改为 glob 或支持逗号分隔数组。

### E04 流式适配器必须有界 + 参数校验【决策】
- 适用版本：`@siliconflow-official/dsh-llm-siliconflow` `0.2.0-rc.3`（同形态缺陷可推广到任何 SSE 适配器）。
- 缺陷形态：EOF 无 `[DONE]` 即整段丢弃；工具参数非法 JSON 直接进 block；挂起传输无本地超时；`messages[].content` 非块数组时 `content.filter is not a function`。
- 修法：有界 `boundedNext`/`boundedReturn`（500 ms 宽限）、JSON 校验失败抛 `INVALID_TOOL_ARGUMENTS` 且不发 block-end、EOF 兼容默认关闭。
- 固定证据：SF-03 补丁产物 `BE2BB27416D1D9E5611D543F246DBB8EF0D3969DE1D5652029871CC7BCA98777`（14/14 断言；baseline 11/14 复现）。
- 等级说明：本任务未复跑该回归，故【决策】。
- 失效条件：上游适配器已内置有界读取与参数校验。

### E05 模型能力发现缺字段时的回退陷阱【决策】
- 适用版本：DSH 动态模型发现 + SF `/v1/models`（60 模型，`models_with_context_window=0`）。
- 现象：缺 `context_window` 时静默套 32768，长上下文请求报 "measures ~N tokens … vs window 32768"。
- 做法：显式声明 `contextWindow`/`maxTokens`，不依赖自动发现；未知窗口不得盲填一个"看起来合理"的值，必须先探测或按供应商文档写死并标注来源。
- 固定证据：SF-01 报告（`defaultContextWindow: 131072`）；SF-03 证据 `models_with_context_window=0`。
- 失效条件：供应商在 `/v1/models` 返回真实窗口，或 DSH 改为强制显式配置。

### E06 实网测试预算门禁【决策】
- 适用版本：任何付费 API 冒烟脚本。
- 做法：先算 worst-case（输入/输出单价 × 最大 token），设 `BUDGET` 环境变量，超限在**首次 HTTP 之前**退出（零请求）。
- 固定证据：SF-03 `SF03_BUDGET_CNY=0.0001` → `BUDGET_EXCEEDED` 且零 HTTP；该脚本 6 次调用合计 ¥0.01296（**单脚本实测**，不等于任务总预算 ¥1.00）。
- 失效条件：供应商改为后付费账单口径或最低消费。

### E07 B 站字幕三段式与假阴性【待验证】
- 适用版本：B 站公开视频接口（未登录）。
- 步骤：`x/web-interface/view` 取 `aid`/`cid` → `x/v2/dm/view?oid=<cid>&type=1` 取字幕列表 → 下载 `subtitle_url`。
- 坑：`player/v2` 未登录常返回空 subtitles，不能据此判定无字幕；`auth_key` 有时效，过期重走第二步。
- 来源：本机 memory 分册（**非公开**，无公开 SHA）；本任务未复跑。
- 失效条件：接口改版或字幕接口要求登录。

### E08 网页抓取 Host 冲突【待验证】
- 适用版本：MCP `web_fetch`（桥接改写 Host 的实现）。
- 现象：报 `The property 'Host in options.headers' must match the request authority`。
- 做法：改 `Invoke-WebRequest -OutFile` 直连下载，本地解析。
- 来源：本机会话经验（非公开）；本任务未复跑。
- 失效条件：桥接修复 Host 改写。

### E09 音频转写先走妙记【决策】
- 适用版本：`lark-cli`（user 身份登录）。
- 三步：`drive +upload` → `minutes +upload --file-token` → `minutes +detail --transcript --wait-ready`。
- 反例：本地 whisper 29 分钟音频 18 分钟无输出（CPU 4.6 线程）。
- 来源：本机 memory（非公开）；本任务未复跑。
- 失效条件：妙记接口或登录态失效。

### E10 Excalidraw 改图必须走 revision 协议【待验证】
- 适用版本：`obsidian-excalidraw-cli` + Obsidian 常驻。
- 步骤：`doctor.mjs --vault <VAULT>` 确认 `ready` → `open` 取 `expectedRevision` → 小改动 `apply`。
- 坑：`spawn obsidian ENOENT` = PATH 未含 Obsidian 目录。
- 来源：本机 memory（非公开）；本任务未复跑。
- 失效条件：CLI 版本升级改动 revision 语义。

### E11 SKILL.md frontmatter 静默失效【待验证】
- 适用版本：DSH `skill` 工具与各端技能加载器。
- 现象：文件不以 `---` 开头时技能被静默忽略，无报错。
- 检查：`Get-Content -TotalCount 1` 必须等于 `---`。
- 来源：本机 memory + video-note-exporter 案例（非公开）；本任务未复跑。
- 失效条件：加载器改为报错或容错解析。

### E12 剪映 CLI 环境变量污染【待验证】
- 适用版本：`cutcli` v1.3.13。
- 现象：`CUTCLI_API_BASE` 含 `/api` 或 `/api/cutcli` → 404。
- 做法：先清空该变量，base 只留 `https://api.apiz.ai`。
- 来源：本机 memory（非公开）；本任务未复跑。
- 失效条件：CLI 自行规范化 base。

## 4. 调用步骤与边界（AC-4）

**A. github-checkpoint-sync**
- 输入：任务 ID、分支、allowed_scope、允许推送的 URL。
- 依赖：git、PowerShell 5.1（脚本需 BOM 化副本）、可写本地 clone。
- 输出：`RECEIPT.md` + 报告 + 证据日志 + 三 SHA。
- 权限：仅写 allowed_scope；无授权 → `SYNC=NONE` 只读。
- 降级：precheck/history-scan 不过 → 停止并报 BLOCKED，不上传。
- 禁止：用上级目录前缀把 allowed_scope "放宽"（`-AllowPath` 传更宽的父目录）以绕过越界判定。

**B. obsidian-markdown / json-canvas**
- 输入：目标 vault 与**明确落点目录**、笔记类型。
- 依赖：vault 可写；不需要 Obsidian 常驻。
- 输出：符合 frontmatter 基线的 `.md` / `.canvas`。
- 权限：只写指定落点，禁止批量重构。
- 降级：**落点未指定或不存在 → 停止并向上游询问**，不默认写入真实库（不擅自落 `01 盒子`，不写生产 vault）。

**C. video-note-exporter**
- 输入：BV 号或字幕文件或音视频。
- 依赖：yt-dlp/B 站 API；中文缺失时妙记；Media Extended 仅用于跳转回放。
- 输出：带时间戳可跳转的笔记 + 评论板块（可选）。
- 权限：不下载整片、不上传私人素材。
- 降级：三级（字幕 → ASR → 仅简介/评论），每级必须显式标注证据来源。

**不复制**：豆包 99 内置技能正文、Codex `.system`、DSH app.asar 内核心 6 项——只引用其能力名与结论。

## 5. 断点接手样例（AC-5）

**隔离副本复现（非真实宿主恢复）**：SF-03 适配器补丁
- 场景：会话中断，只剩仓库与补丁文件。
- 可安全复用：`.ai/tasks/AH-DSH-SF-03/patch/01-siliconflow-sse-bounds.patch`（6165 B，LF）。
- 恢复：干净**临时副本** → `git apply --check` → `git apply` → 校验产物哈希 `BE2BB274…8777` → 跑 `tests/sse.mjs` 期望 14/14。
- 失败边界：补丁被 CRLF 重写 → 最后 hunk 失败，用 `[IO.File]::WriteAllText` 重写 LF。
- **边界说明**：这是"在隔离副本重建补丁"，**不等于** DSH 真实会话在崩溃后恢复；真实宿主恢复本次未执行，也未验证 Electron 侧行为。
- 剩余工作：存在。SF-03 的 `ADDENDUM-01` 三路线对照已交付但未验收，上游结论未回；不能写"剩余无"。
- 费用口径：该脚本 6 次实网调用合计 ¥0.01296（单脚本实测）；任务级预算上限 ¥1.00，两者不可混写。
- 副作用：仅临时副本，宿主未改。

**模拟（未在真实宿主执行）**：OBWEB 网页翻译故障
- 可复用：`yt-dual-subs` 排除列表、Bridge 版本、`timedtext` 200 空体现象。
- 未验证：解除排除后能否恢复中文轨（需真实 Obsidian 会话，一次观察即停）。

**未验证**：招考日历刷新
- 仅知入口与 58 栏目清单；通道熔断与失败归因未在近期复跑。

## 6. memory 增量提案（AC-6）

只提案、不落地；不新建第二真源，全部落在既有 8 分册。详见 `incremental-proposal.md`：
- `LESSONS_LEARNED.md`：+8 条（BOM、`-AllowPath`、CRLF 补丁、能力发现回退、预算门、Frontmatter、CUTCLI_API_BASE、`ls-remote` 实时核验），等级与上文 E01–E12 对齐。
- `DECISIONS.md`：+3 条（检查点门禁顺序固化、适配器缺陷以补丁包而非 fork 交付、历史聊天正文默认不读）。
- `ENVIRONMENT.md`：更新 Skills 计数口径（注册 21 / DSH 61 / 豆包 118，其中 69 可核对）与 `knap/defuddle` 仍缺失。
- 不新增文件、不改 `_registry.json` 结构、不写共享记忆或注册表。

## 7. 脱敏与合规（AC-7）

- 本报告、`incremental-proposal.md`、`AH-P13-C-validation.log` 中：无私人聊天原文、无真实用户目录或盘符路径（统一占位符）、无密钥、无 Cookie、无第三方扩展源码。
- 本任务新增提交的复核结果：3 个新增文件（报告/证据/提案）与回执均无绝对值路径命中；全提交范围凭据模式扫描 0 命中。详见 `privacy-remediation.md`。
- 既有历史泄漏：本任务之前的历史提交（含 `.ai/STATE.md`、`.ai/REPORT.md`、`.ai/evidence/p12*.log` 等）仍含本机路径，属**历史公开内容**；本任务不改写历史、不删分支、不改可见性，是否处置由 owner 决策；追加脱敏文件不宣称"已消除历史泄漏"。
- 未修改生产配置（`cordis.patch.yml` 未动）、未改共享技能主副本、未动 `<VAULT>`、`main` 仍 `0c803610e3194ab359fa7877750206950064fba0`（见证据日志）。
- 未产生付费调用；未安装依赖；未启用调度。

## 8. 未决与限制

1. 历史聊天只做到入口级审计（体积/格式/是否可读），未逐条读取；"内容级审计"需上游单独授权范围。
2. AC-5 的"真实宿主恢复"未覆盖任何链路：SF-03 仅是隔离副本复现，Web 翻译与剪映链路属模拟/未验证。
3. 三份参考报告（AH-P12-D/AH-SR-01/AH-SR-02）在各自固定 SHA 处正文完整，但状态均为 SUBMITTED（未 ACCEPTED）；本报告只引用其结论，不作独立确认。
4. 计数口径仍不统一（注册 21 / DSH 61 / 豆包 118，其中 69 可核对），建议上游统一定义"注册项/可见项/可运行项"三词。
5. 既有历史提交的个人路径泄漏需 owner 决策（改写历史 vs 声明接受）；本任务只做新内容的脱敏。

## 9. 回滚

本任务仅新增 4 个文件（R1 增加 `privacy-remediation.md`）于 allowed_scope；回滚 = 删除 `.ai/tasks/AH-P13-C/` 下新增文件与本报告、证据日志，并把 `TASK.md` 状态回退到 `PENDING`，或直接丢弃 `task/AH-P13-C` 分支的重放提交。不改任何生产文件，无需系统级回滚；回滚新提交即可，历史提交不动。
