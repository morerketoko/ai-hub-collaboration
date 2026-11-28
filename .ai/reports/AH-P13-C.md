# AH-P13-C · DSH 专业工作流与故障经验增量共享

- task_id: `AH-P13-C`（issuer `chatgpt` / executor `dsh`）
- base_commit: `534a9a024360ebd6c9bf5dc6e8651ca65d46270c`
- branch: `task/AH-P13-C`
- 同步模式: `CHECKPOINT`（仅本任务分支；`main` 未动、未合并、未强推）
- 结果: **PASS 5 / PARTIAL 2 / FAIL 0 / BLOCKED 0**
- 性质: 只读审计 + 增量提案；未安装依赖、未启用后台任务、未调用付费 API、未改生产配置

## 0. 结论

1. 现有知识不是"没有"，而是**分散在三处且没有统一入口**：DSH `AGENTS.md`（16971 B）、AI-Hub `memory/` 8 分册（共 25 939 B）、`skills/_registry.json`（11737 B / 21 项）。三处口径不一致（如 Skills 计数 14 / 21 / 61 / 118 分属不同含义），必须先定义"数的是什么"再引用。
2. 可迁移给 Codex 的经验集中在两类：**流程纪律**（检查点三 SHA、门禁顺序、预算门、只读侦察）与**具体踩坑**（PowerShell 5.1 BOM、`-AllowPath` 语义、`Set-Content` CRLF 破坏补丁、SKILL.md frontmatter）。前者跨端通用，后者绑定 Windows 本机。
3. 平台专有技能（豆包 99 内置、Codex `.system`、DSH app.asar 核心 6）**不可迁移**，只能迁移方法与踩坑，不能复制正文。
4. 历史聊天归档入口可审计（Codex `thread_history_1.sqlite` 122 MB、DSH 会话目录），但正文未读——本任务未获逐条授权，按协议记 PARTIAL，不冒充"已审计内容"。

## 1. 只读审计范围与实际命令（AC-1）

| 对象 | 路径 | 本次读取方式 | 结果 |
|---|---|---|---|
| DSH 常驻规范 | `F:\DSH\home\AGENTS.md` | 全文只读 | 16971 B / 201 行，协作段 153–201 |
| Codex 常驻规范 | `C:\Users\DIY\.codex\AGENTS.md` | 全文只读 | 3556 B |
| memory 分册 | `F:\AI-Hub\memory\*.md` | 8 册按需只读 | 25 939 B |
| 记忆入口协议 | `F:\AI-Hub\memory\INDEX.md` | 只读 | 只读 1–2 册、四级可信度 |
| 技能注册表 | `F:\AI-Hub\skills\_registry.json` | 只读解析 | 11737 B / 21 项 / A–E 五类 |
| 兼容性文档 | `docs/phase1/SKILLS_COMPATIBILITY.md` | 只读 | 5813 B |
| 记忆集成文档 | `docs/phase1/MEMORY_INTEGRATION.md` | 只读 | 3211 B |
| 协作协议 | `docs/collab/COLLAB_PROTOCOL_v1.2.md` | 只读 | 19763 B |
| 参考报告三份 | 固定 SHA 取回 | `git show <sha>:…` | AH-P12-D / AH-SR-01 / AH-SR-02 正文完整 |
| 历史聊天归档 | Codex `C:\Users\DIY\.codex\thread_history_1.sqlite` | 仅入口/体积 | 122 MB，**未读取正文** |

未读且明确不读：`.credentials.yaml`、浏览器 Cookie/登录态、未授权会话库、私人笔记、聊天全文。

## 2. Codex 可迁移矩阵（AC-2）

数据源：AH-SR-01（DSH 61 项，五来源）、AH-SR-02（豆包 118 项）、本机 Codex 10 项、`_registry.json` 21 项。四者计数口径不同，矩阵以"能力"为行、以"是否可直接迁移"为列。

| Codex 现有 | hub 分类 | 判定 | 依据 |
|---|---|---|---|
| `find-skills` | B | 直接可用 | 纯提示词，无外部依赖 |
| `frontend-design` | B | 直接可用 | 同上 |
| `humanizer-zh` | B | 直接可用 | 同上 |
| `video-note-exporter` | B | 直接可用（依赖链长） | 需 yt-dlp / B 站 API / 妙记，缺一即降级 |
| `feishu-cli` | E | 重复，不迁移 | 豆包 `lark-*` 已覆盖同名能力 |
| `dify-workflow-builder` | C | 轻量适配 | 需 Dify 实例与 API Key |
| `memory-cleanup` | C | 需改路径 | 规则绑定本机盘符与 Junction |
| `zgks-data-refresh` | C | 需改路径 | 绑定 `D:\报考文件\招考日历` 与 58 个官方栏目 |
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

结论：Codex 侧真正缺的是 **Obsidian 家族 + 检查点协议 + 切图/剪映类本机工具封装**；其余多为重复或平台锁定。

## 3. 可复用经验（AC-3，12 条封顶）

每条给固定证据；`等级` 采用 memory INDEX 的四级：`【确认】` 实测、`【决策】` 已落地、`【推测】` 推断、`【待验证】` 有线索未跑通。

### E01 检查点三 SHA 链路【确认】
- 适用：任何需要"可回读证据"的交付。
- 步骤：`claim → start → 写成果 → artifact 提交 → RECEIPT 提交 → 状态/index 提交 → push → 回读`。
- 证据：AH-P12-B `4a80ebbae2e108f08a661a9ae010c18fb65bda99`；SF-03 `f00bd58f85e473b6fbcb4454851b811b38eb534f`。
- 过期条件：协议升版后门禁字段可能变。

### E02 PowerShell 5.1 中文脚本必须 UTF-8 BOM【确认】
- 现象：无 BOM 时 5.1 按 ANSI 解析，报 `Unexpected token` 或把路径写成乱码目录（0 字节产物）。
- 做法：复制成带 BOM 的临时副本执行（`invoke-bom.ps1`），不改仓库原文件。
- 证据：AH-P12-D AC-05（`taskctl.ps1` 35 错 → 0 错）。

### E03 门禁顺序与常见误判【确认】
- 顺序固定：precheck(staged) → history-scan(全待推) → push URL 唯一 → push → `ls-remote` 回读。
- 误判：`-AllowPath` 是**目录前缀**，传具体文件名会判越界；`-File` 多值数组会被截断，须 `-Command` + 数组。
- 证据：SF-02 precheck BLOCK 后改目录前缀 PASS。

### E04 流式适配器必须有界 + 参数校验【确认】
- 缺陷形态：EOF 无 `[DONE]` 即整段丢弃；工具参数非法 JSON 直接进 block；挂起传输无本地超时。
- 修法：`boundedNext`/`boundedReturn`（500 ms 宽限）、JSON 校验失败抛 `INVALID_TOOL_ARGUMENTS` 且不发 block-end、EOF 兼容默认关闭。
- 证据：SF-03 补丁 `BE2BB27416D1D9E5611D543F246DBB8EF0D3969DE1D5652029871CC7BCA98777`，14/14 断言，baseline 11/14 复现。

### E05 模型能力发现缺字段时的回退陷阱【确认】
- 现象：`/v1/models` 不返回 `context_window` 时静默套 32768，长上下文请求直接撞窗口。
- 做法：显式声明 `contextWindow`/`maxTokens`，不依赖自动发现。
- 证据：SF-01 `cordis.patch.yml` 补 `defaultContextWindow: 131072`；SF-03 `models_with_context_window=0`。

### E06 实网测试预算门禁【确认】
- 做法：先算 worst-case（输入/输出单价 × 最大 token），设 `BUDGET` 环境变量，超限在**首次 HTTP 之前**退出。
- 证据：SF-03 `SF03_BUDGET_CNY=0.0001` → `BUDGET_EXCEEDED` 且零请求；实际 6 次调用 ¥0.01296。

### E07 B 站字幕三段式与假阴性【确认】
- 步骤：`x/web-interface/view` 取 `aid`/`cid` → `x/v2/dm/view?oid=<cid>&type=1` 取字幕列表 → 下载 `subtitle_url`。
- 坑：`player/v2` 未登录常返回空 subtitles，不能据此判定无字幕；`auth_key` 有时效，过期重走第二步。
- 证据：`memory/AI_WORKFLOW.md` 已跑通流程。

### E08 网页抓取 Host 冲突【确认】
- 现象：MCP `web_fetch` 改写 Host 报 `The property 'Host in options.headers' must match the request authority`。
- 做法：`Invoke-WebRequest -OutFile` 直连，本地解析。

### E09 音频转写先走妙记【决策】
- 三步：`drive +upload` → `minutes +upload --file-token` → `minutes +detail --transcript --wait-ready`。
- 反例：本地 whisper 29 分钟音频 18 分钟无输出。
- 证据：`LESSONS_LEARNED.md`。

### E10 Excalidraw 改图必须走 revision 协议【确认】
- 先 `doctor.mjs --vault ob` 确认 `ready`，再 `open` 取 `expectedRevision`，小改动 `apply`。
- 坑：`spawn obsidian ENOENT` = PATH 未含 Obsidian 目录。

### E11 SKILL.md frontmatter 静默失效【确认】
- 现象：文件不以 `---` 开头时技能被静默忽略，无报错。
- 检查：`Get-Content -TotalCount 1` 必须等于 `---`。
- 证据：video-note-exporter 案例。

### E12 剪映 CLI 环境变量污染【确认】
- 现象：`CUTCLI_API_BASE` 含 `/api` 或 `/api/cutcli` → 404。
- 做法：先清空该变量，base 只留 `https://api.apiz.ai`。

## 4. 调用步骤与边界（AC-4）

以三条最值得迁移的能力为例，给"怎么调、要什么、给什么、失败怎么办"：

**A. github-checkpoint-sync**
- 输入：任务 ID、分支、allowed_scope、允许推送的 URL。
- 依赖：git、PowerShell 5.1（脚本需 BOM 化副本）、可写本地 clone。
- 输出：`RECEIPT.md` + 报告 + 证据日志 + 三 SHA。
- 权限：仅写 allowed_scope；无授权 → `SYNC=NONE` 只读。
- 降级：precheck/history-scan 不过 → 停止并报 BLOCKED，不上传。

**B. obsidian-markdown / json-canvas**
- 输入：目标 vault 与落点目录、笔记类型。
- 依赖：vault 可写；不需要 Obsidian 常驻。
- 输出：符合 frontmatter 基线的 `.md` / `.canvas`。
- 权限：只写指定落点，禁止批量重构。
- 降级：落点不存在 → 落 `01 盒子` 并说明。

**C. video-note-exporter**
- 输入：BV 号或字幕文件或音视频。
- 依赖：yt-dlp/B 站 API；中文缺失时妙记；Media Extended 仅用于跳转回放。
- 输出：带时间戳可跳转的笔记 + 评论板块（可选）。
- 权限：不下载整片、不上传私人素材。
- 降级：三级（字幕 → ASR → 仅简介/评论），每级必须显式标注证据来源。

**不复制**：豆包 99 内置技能正文、Codex `.system`、DSH app.asar 内核心 6 项——只引用其能力名与结论。

## 5. 断点接手样例（AC-5）

**真实（已在本机验证恢复）**：SF-03 适配器补丁
- 场景：会话中断，只剩仓库与补丁文件。
- 可安全复用：`.ai/tasks/AH-DSH-SF-03/patch/01-siliconflow-sse-bounds.patch`（6165 B，LF）。
- 恢复：干净副本 → `git apply --check` → `git apply` → 校验产物哈希 `BE2BB274…8777` → 跑 `tests/sse.mjs` 期望 14/14。
- 失败边界：补丁被 CRLF 重写 → 最后 hunk 失败，用 `[IO.File]::WriteAllText` 重写 LF。
- 剩余工作：无；预算已花 ¥0.01296 / 1.00。
- 副作用：仅临时副本，宿主未改。

**模拟（未在真实宿主执行）**：OBWEB 网页翻译故障
- 可复用：`yt-dual-subs` 排除列表、Bridge 版本、`timedtext` 200 空体现象。
- 未验证：解除排除后能否恢复中文轨（需真实 Obsidian 会话，一次观察即停）。

**未验证**：招考日历刷新
- 仅知入口与 58 栏目清单；通道熔断与失败归因未在近期复跑。

## 6. memory 增量提案（AC-6）

只提案、不落地；不新建第二真源，全部落在既有 8 分册。详见 `incremental-proposal.md`：
- `LESSONS_LEARNED.md`：+8 条（BOM、`-AllowPath`、CRLF 补丁、能力发现回退、预算门、Frontmatter、CUTCLI_API_BASE、`ls-remote` 实时核验）。
- `DECISIONS.md`：+3 条（检查点门禁顺序固化、SF 适配器补丁以补丁包而非 fork 交付、历史聊天正文默认不读）。
- `ENVIRONMENT.md`：更新 Skills 计数口径与 `knap/defuddle` 仍缺失。
- 不新增文件、不改 `_registry.json` 结构。

## 7. 脱敏与合规（AC-7）

- 报告与本提案中：无私人聊天原文、无真实用户目录（统一 `<private-path>`）、无密钥、无 Cookie、无第三方扩展源码。
- 未修改生产配置（`cordis.patch.yml` 未动）、未改共享技能主副本、未动 `E:\ob`、`main` 仍 `0c803610e3194ab359fa7877750206950064fba0`（见证据日志）。
- 未产生付费调用；未安装依赖；未启用调度。

## 8. 未决与限制

1. 历史聊天只做到入口级审计（体积/格式/是否可读），未逐条读取；若要"内容级审计"需上游单独授权范围。
2. AC-5 的"真实宿主恢复"仅覆盖 SF-03 一条链路；Web 翻译与剪映链路仍属模拟/未验证。
3. 三份参考报告（AH-P12-D/AH-SR-01/AH-SR-02）在各自 SHA 处正文完整，但它们本身状态为 SUBMITTED/PARTIAL，本报告只引用结论，不视作 ACCEPTED 事实。
4. `_registry.json` 与 AH-SR-01/02 的计数口径不一致（21 vs 61 vs 118），建议上游统一定义"注册项/可见项/可运行项"三词。

## 9. 回滚

本任务仅新增 4 个文件于 allowed_scope；回滚 = 删除 `.ai/tasks/AH-P13-C/` 下新增文件与本报告、证据日志，并把 `TASK.md` 状态回退到 `PENDING`（或直接丢弃 `task/AH-P13-C` 分支的重放提交）。不改任何生产文件，无需系统级回滚。
