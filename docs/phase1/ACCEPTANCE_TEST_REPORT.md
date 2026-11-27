# 验收测试报告（ACCEPTANCE_TEST_REPORT）

执行时间：2026-11-28 00:40–00:55（UTC+8）
执行端：豆包工作（Windows 本机，完全访问模式）
判定口径：PASS 必须有可复现命令与真实回读；只有配置没有实跑的，一律不判 PASS。

## 总表

| # | 测试项 | 结果 | 关键证据 |
|---|---|---|---|
| T1 | 豆包已有功能完整性 | **PASS** | 内置 105 技能 / 用户 4 技能 目录数与之一致；本会话工具链正常 |
| T2 | F 盘共享目录读写 | **PASS** | 写入 41 B 探针→回读一致→删除成功 |
| T3 | 通用 Skills 调用 | **PASS** | obsidian 语法 4/4 命中；canvas JSON 2 节点 1 边解析通过 |
| T4 | 迁移 Skills 调用 | **PASS**（3 项依赖除外） | cutcli 1.3.13；Excalidraw doctor `ready:true`（插件 2.29.1） |
| T5 | 已有 MCP 连接 | **PASS** | enquire 3.10.1 握手返回 `protocolVersion 2025-06-18` |
| T6 | 新适配 MCP 连接 | **BLOCKED**（平台限制） | 豆包无自定义 MCP 注册入口；降级脚本已 PASS |
| T7 | Markdown 笔记生成 | **PASS** | `CREATE` 落到 `08 参考资料\间隔重复的记忆机制.md` |
| T8 | YAML 元数据验证 | **PASS** | PyYAML 6.0.3 严格解析 `YAML_OK(strict)`；过程中修掉一个真 bug |
| T9 | 已有笔记检索 | **PASS** | 检索"间隔重复"命中 1 个既有文件，标题未命中、正文命中 |
| T10 | 重复资源检测 | **PASS** | 同正文重投→`SKIP / EXACT_DUPLICATE`（哈希+标题双判）；同主题异标题→`POSSIBLE_OVERLAP` 2 条 |
| T11 | 重要工作记忆按需读取 | **PASS** | 记忆 10 篇共 21.5 KB，入口 `INDEX.md` 1.8 KB |
| T12 | 知识罗盘模拟入库 | **PASS** | 检索→查重→定路径→写 YAML→严格校验 全链路走通 |
| T13 | 客户端重启后配置持久化 | **PARTIAL** | 无法在本轮重启客户端；已做文件级验证：9 技能为真实文件、无 junction、SHA 与主副本一致 |
| T14 | DSH / Codex 原环境完整性 | **PASS** | DSH 14 技能、Codex 9 技能；`AGENTS.md`(11-27 01:44)、`config.toml`(11-27 22:53) mtime 未变 |
| T15 | 真实 Obsidian 库未被写入 | **PASS** | `E:\ob` 内 00:40 之后修改的 `.md` = **0** |
| T16 | 凭据未泄露 | **PASS** | AI-Hub 内 `key/token/secret/.env/credential/password` 文件数 = **0** |

## 逐项证据

### T1 豆包已有功能完整性
```
.skills        = 105 个目录
.user_skills   = 13 个（原 4 + 本轮 9）
```
本轮只做"新增"，未删除、未改名任何既有技能；平台内置 105 个未被触碰（不做快照，避免版本漂移）。

### T2 F 盘读写
```
write/read OK: probe 2026-11-28T00:45:07.2190994+08:00  size=41B
cleaned: True
```

### T3 通用技能调用
用 `obsidian-markdown` 规范产出一篇含 frontmatter / callout / wikilink / embed / tag 的笔记：
```
wikilink=True  embed=True  callout=True  tag=True
canvas JSON OK: nodes=2 edges=1 edge=a1->b2
```
`.canvas` 结构符合 `json-canvas` 技能定义（node id/type/x/y/width/height + edge from/to）。

### T4 迁移技能调用
- `cutcli --version` → `1.3.13`（`adapted/cut-draft` 依赖满足）
- `node doctor.mjs --vault ob` →
```
{"ready": true, "problems": [], "vault": "ob", "pluginVersion": "2.29.1"}
```
- 注意：对测试库 `vault-test` 执行 doctor 返回 `Vault not found`——因为该目录未在 Obsidian 注册，属预期，不是技能缺陷。
- `knap` / `defuddle` / `obsidian-headless`：CLI 未安装 → **BLOCKED-DEP**，未擅自安装。

### T5 已有 MCP（enquire）
```
请求 initialize (protocolVersion 2025-06-18)
返回 enquire 3.10.1 ready (read-only, vault=F:\AI-Hub\test-workspace\vault-test) (transport=stdio)
     {"result":{"protocolVersion":"2025-06-18","capabilities":{"tools":{...},"resources":{...},"prompts":{...}},
      "serverInfo":{"name":"enquire","version":"3.10.1"}}}
```
只读模式，未对任何真实库建索引。

### T6 新适配 MCP
豆包客户端只接受平台连接器（GitHub/OpenAPI/剪映/企查查/地图/腾讯会议），**没有**用户自定义 MCP 注册入口，因此"把 enquire 接进豆包"在平台层不可行。
替代方案已实测可用：`Search-Vault.ps1`（rg 检索）+ `New-CompassNote.ps1`（查重写入），等价覆盖 Knowledge Compass 需求。故判 **BLOCKED（平台限制）**，不判 FAIL。

### T7 / T8 笔记生成与 YAML
首次生成时发现真实缺陷：`-Tags "A","B"` 经 `-File` 传参后引号被带入元素，写出 `tags: [""学习方法","记忆""]`，PyYAML 直接报 `ParserError`。
已修：入参先剥引号再序列化；并在脚本内嵌 PyYAML 严格解析作为写后校验。修复后：
```
action=CREATE  yamlVerify=YAML_OK(strict)
tags: ["学习方法","记忆"]   content_hash: CEC2DC1D…C916 (64 位)
```
这条是本轮最有价值的发现——**只做"键存在性"检查会漏掉语法错误**，现已升级为真解析。

### T9 / T10 检索与查重
```
MATCH 1 files  query=间隔重复
  01 盒子\记忆方法总览.md  titleHit=False hits=1
```
```
同正文重投 → action=SKIP, reasons=[EXACT_DUPLICATE],
             duplicates=[正文哈希相同, 文件名/标题相同]
同主题异标题 → action=CREATE, reasons=[POSSIBLE_OVERLAP], overlaps=2
```
判定逻辑：正文 SHA256 完全相同 → 必跳过；仅主题邻近 → 创建但提示合并，交模型/用户判断。

### T11 记忆按需读取
`memory\` 共 10 篇 21.5 KB，入口 `INDEX.md` 1.8 KB 只做路由，单次任务实际只读 1–2 篇（0.3–1.5 KB），不加载整包。

### T12 知识罗盘闭环
完整链路：`Search-Vault` 查既有 → `New-CompassNote` 三重查重 → 落点按 `VAULT_RULES` 选 `08 参考资料` → 写 YAML（含 `compass/ content_hash/ status`）→ PyYAML 严格校验 → 返回 `changed/ skipped/ why`。
正文按"外部知识 / AI 分析 / 用户待确认 / 原始来源"分区，符合"不把 AI 总结当用户已掌握"的要求。

### T13 持久化
本轮无法重启客户端（会中断执行）。已做可做的部分：
- 9 个技能均为**真实文件目录**，`.user_skills` 内 junction 数 = 0（不依赖外部路径存活）。
- 代表性文件 SHA 与主副本一致：`obsidian-markdown F1C4FF5257D3`、`json-canvas 4DB4E69EEA91`。
- 结论：磁盘层持久，重启后技能应正常加载；**需用户重开会话确认技能清单出现**，故判 PARTIAL。

### T14 原环境完整性
```
DSH skills = 14（期望 14）；AGENTS.md mtime = 2026-11-27 01:44:05
Codex skills = 9（期望 9）；config.toml mtime = 2026-11-27 22:53:38
```
两项 mtime 均早于本轮开始（00:40），证明未改动。

### T15 / T16 安全项
`E:\ob` 内 00:40 后被改的 `.md` = 0；`E:\ob仓库` 最新写入为 00:04（Horizon 自动产物，早于本轮）。
AI-Hub 内凭据类文件名计数 = 0；既有凭据文件仅登记存在性。

## 本轮修掉的两个真实缺陷

| 缺陷 | 现象 | 修复 |
|---|---|---|
| PowerShell `$script` 是保留作用域变量 | 赋值为目录后静默失效，子脚本调用永远返回空 → 重叠检测恒为空 | 改名 `$scriptDir` |
| 多标签 YAML 引号 | `-File` 传参带引号 → `[""a","b""]`，PyYAML 解析崩溃 | 入参剥离引号 + 写后严格解析校验 |

这两个都不是"设计缺陷"，是**只有真跑才会暴露**的问题，也说明本轮测试不是走过场。

---

## 追加变更复验（00:48–00:52，主库裁定后）

用户裁定 `E:\ob` 为主库，触发一次配置变更与一次技能修复，均当场复验。

| # | 测试项 | 结果 | 证据 |
|---|---|---|---|
| T17 | enquire 改指主库后可用 | **PASS** | `ready (read-only, vault=E:\ob)`；`protocolVersion 2025-06-18`；capabilities tools/resources/prompts |
| T18 | Codex 配置未被改坏 | **PASS** | `tomllib` 解析通过；`mcp_servers` = `['node_repl','notebooklm','enquire','chatcut']` 四个完整 |
| T19 | 第 9 个技能不加载的根因修复 | **PASS** | `video-note-exporter` 补 YAML 起始 `---`，PyYAML 解析 `name=video-note-exporter / desc_len=146`；重装后 `.user_skills` = 13 |

### T17 细节
改前：`--vault E:/ob仓库 --index-file F:/enquire-mcp/149cc2c6d52e.fts5.db`
改后：`--vault E:/ob --index-file F:/enquire-mcp/ob-main.fts5.db`
旧索引 538 MB + WAL 52 MB 保留未删；改前配置备份 `backups\codex-config.toml.20261128-004818.bak`。
首次在 Codex 内使用 enquire 时会为新库重建索引（耗时取决于库大小），属预期。

### T19 细节
现象：同步了 9 个技能，豆包技能清单只出现 8 个，缺 `video-note-exporter`。
根因：该 `SKILL.md` 首行直接是 `name:`，**没有 YAML 起始 `---`**；Codex 的解析器容忍，豆包不认。
修复：AI-Hub 主副本补 `---` 首尾分隔 → PyYAML 严格解析通过 → 删除豆包侧旧副本、重新复制。
加固：`Sync-Skills.ps1` 增加前置守卫，任何缺 `---` 的技能在分发时会告警，不再静默失败。

修正说明：原报告 T1/T13 中"9 个技能"的表述在当时是**目录数**（9 个目录确实都在），但**实际被客户端加载的是 8 个**。以本节为准。
