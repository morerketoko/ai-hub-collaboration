# AH-P13-C · memory 增量提案（只提案，不落地）

- 目标：把本任务实测到的可复用经验，增量并入既有 memory 分册；**不新建文件、不建第二真源、不改 `_registry.json` 结构**。
- 状态：`PROPOSED`，待上游审核后由具备写权限的一端执行。
- 去重原则：与既有条目同义者只补证据链接，不重复正文；`【推测】/【待验证】` 不得升级为 `【确认】`。

## 1. `LESSONS_LEARNED.md` 追加（8 条）

| # | 条目 | 证据 | 等级 |
|---|---|---|---|
| L-01 | PowerShell 5.1 执行含中文的 `.ps1` 必须带 UTF-8 BOM；否则按 ANSI 解析，报 `Unexpected token` 或把路径写成乱码目录（0 字节产物）。做法：生成 BOM 临时副本执行，不改仓库原文件。 | AH-P12-D AC-05（taskctl.ps1 35 错 → 0 错） | 【确认】 |
| L-02 | `precheck.ps1 -AllowPath` 是**目录前缀**匹配；传具体文件名会被判 `outside allowed scope`。`-File` 多值时数组会被截断成单值，须 `-Command` + 数组传递。 | SF-02 precheck BLOCK → 改前缀后 PASS | 【确认】 |
| L-03 | 生成 Git 补丁必须用 `[IO.File]::WriteAllText` 写纯 LF；`Set-Content` 的 CRLF 会让 `git apply` 在最后一个 hunk 失败。校验：干净副本 `git apply --check` + 应用后哈希比对。 | SF-03 补丁 `BE2BB274…8777` | 【确认】 |
| L-04 | 模型供应商 `/v1/models` 不返回 `context_window` 时，适配器会静默套默认窗口（如 32768），长上下文请求直接撞窗口并报 "measures ~N tokens vs window M"。须显式声明 `contextWindow`/`maxTokens`。 | SF-01 `cordis.patch.yml` 补 131072；SF-03 `models_with_context_window=0` | 【确认】 |
| L-05 | 付费 API 测试前先算 worst-case 成本并设预算环境变量，超限必须在**首次 HTTP 之前**退出（零请求），不要"先跑再算账"。 | SF-03 `SF03_BUDGET_CNY=0.0001` → `BUDGET_EXCEEDED`，零 HTTP | 【确认】 |
| L-06 | SKILL.md 不以 `---` 开头时技能被**静默忽略**，无任何报错。检查：`Get-Content -TotalCount 1` 必须等于 `---`。 | video-note-exporter 案例（memory 已记，本任务复核） | 【确认】 |
| L-07 | `CUTCLI_API_BASE` 含 `/api` 或 `/api/cutcli` 会 404；执行前 `unset`/清空该变量，base 只留 `https://api.apiz.ai`。 | cut-draft 实测（memory 已记，本任务复核） | 【确认】 |
| L-08 | `claim -SyncVerified` 只比对本地 remote-tracking ref；要证明"已推"必须 `git ls-remote` 实时读远端并比对 SHA。只读 `origin/*` 会把本地领先误判为已同步。 | AH-P12-D `claim` 增加实时核验（`E_SYNC_UNVERIFIED`/`E_SYNC_STALE`） | 【决策】 |

## 2. `DECISIONS.md` 追加（3 条）

| # | 决策 | 理由 |
|---|---|---|
| D-01 | 检查点门禁顺序固定为：`precheck(staged)` → `history-scan(全待推)` → push URL 唯一等于授权 URL → push → `ls-remote` 回读 → 回填 `remote_head_sha` → 再提交推送。 | 任一环提前会让"证据可回读"失效；顺序固化后 8 个任务复用同一判据。 |
| D-02 | 供应商适配器缺陷以**独立补丁包 + 自动断言回归**交付，不在已安装宿主上直接改文件（不做 fork 替换）。 | 宿主由 Electron 独占、升级即覆盖；补丁可 `git apply`/可回滚、哈希可校验。 |
| D-03 | 历史工程聊天的正文默认**不读**，只做入口级审计（体积/格式/可读性）；内容级审计须上游单独授权范围。 | 会话库含私人内容；本机无逐条授权，按协议记 PARTIAL 而非冒充已审计。 |

## 3. `ENVIRONMENT.md` 更新项（2 条，仅改数值/口径，不新增章节）

| # | 字段 | 建议值 |
|---|---|---|
| E-01 | Skills 计数口径 | 明确区分：`注册项`（`_registry.json` 21）、`DSH 可见项`（AH-SR-01 61，五来源）、`豆包可见项`（AH-SR-02 118）。三者不可混用。 |
| E-02 | 依赖状态 | `knap`、`defuddle`、`obsidian-headless` 仍 `BLOCKED-DEP`（本机无可执行文件）；`defuddle` 以 `web_fetch` 兜底。 |

## 4. 明确不做

- 不新增 `memory/` 文件，不改 `INDEX.md` 结构（避免第二真源）。
- 不修改 `_registry.json` 的 schema 与条目哈希（属主副本，改动需上游授权 + 回归）。
- 不把本提案内容写进 `E:\ob`（知识库只收用户已确认的知识型成果）。

## 5. 落地方式（供上游选择）

1. 由上游在 `F:\AI-Hub\memory\` 三条目末尾按上表追加，保持现有 `【等级】` 标注与来源格式。
2. 追加后跑一次 `memory/INDEX.md` 的"分册数/字节数"统计更新。
3. 若上游认为 L-08、D-01 已由 AH-P12-D 覆盖，可只做引用链接，不重复正文。
