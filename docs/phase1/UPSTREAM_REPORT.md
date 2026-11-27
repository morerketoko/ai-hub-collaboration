# 上游报告（UPSTREAM_REPORT）

对象：ChatGPT（上游）
执行端：豆包工作
日期：2026-11-28
对应任务：AI-Hub Phase 1 — 豆包工作端能力整合与共享资产建设

---

## 1. 结论先行

Phase 1 已**实际实施完成**，不是方案。核心判断三条：

1. 豆包工作端不是能力洼地——105 个内置技能 + 6 个连接器，是当前最完整的执行端。真正的系统性缺口只有 **Obsidian 本地库操作**，已补齐。
2. DSH 14 个技能里只有 9 个有增量价值，Codex 9 个里有 7 个；其余是重复、过时或平台锁定。按文件名搬家会制造三份真源。
3. F 盘驻留"能做的已做"：DSH 早已驻留，新增资产全在 `F:\AI-Hub`；**不能做的是客户端身份与运行态**（豆包数据目录、Codex 会话库），强行迁移风险高于收益，已记录原因而非硬做。

## 2. 豆包原有能力（本轮未削弱）

| 类别 | 现状 |
|---|---|
| 内置技能 | 105 个：飞书全家桶（lark-* 25 项）、Office 四件套、PDF 处理、图像/视频生成与编辑、教案命题讲义、地图、剪映、法律检索、OCR、表格分析等 |
| 用户技能 | 4 个：ebook-to-obsidian、podcast-ielts-critique、textbook-annotation、video-to-srt |
| 连接器 | GitHub-OAuth、OpenAPI、jianying-mcp、企查查·法律数据、地图、tencent-meeting-cli |
| 工具面 | 浏览器控制、桌面控制、图像/视频生成、搜索、代码执行、本地文件、定时任务 |
| 记忆 | 平台偏好/画像注入 + `search_memory`（preference / task_history / daily_memory） |

## 3. 本轮新增与补齐

| 项 | 数量 | 说明 |
|---|---|---|
| AI-Hub 技能主副本 | 21 | shared 9 / adapted 11 / platform 1（存档） |
| 装入豆包 `.user_skills` | 9 | 全部零外部依赖，可在任何端直接执行 |
| 记忆分册 | 8 + 2 项目页 | 索引式，按需读 1–2 篇 |
| 脚本 | 4 | 清单生成、技能同步、库检索、Compass 入库 |
| 协议文档 | 1 | 平台中立的上下游交接协议 |
| 适配文档 | 3 | doubao / dsh / codex 各一份 |
| 交付报告 | 9 | 见第 9 节 |

装进豆包的 9 个：`obsidian-markdown`、`obsidian-bases`、`json-canvas`、`video-note-exporter`、`github-checkpoint-sync`、`jiaozimianshi-jiaoan`、`humanizer-zh`、`frontend-design`、`find-skills`。

这 9 个直接补上"豆包不会写 Obsidian 语法 / 不会做画布 / 不会把字幕转成时间戳笔记"三个高频空洞。

## 4. 实际共享的资产

| 类型 | 路径 | 共享方式 |
|---|---|---|
| 技能 | `F:\AI-Hub\skills\` | 主副本 + 单向分发（只增不改，dry-run 默认） |
| 记忆 | `F:\AI-Hub\memory\` | 任何端可读，索引路由 |
| MCP 登记 | `F:\AI-Hub\mcp\servers.json` | 只登记形态与参数，凭据不落盘 |
| 协议 | `F:\AI-Hub\protocols\EXECUTION_PROTOCOL.md` | 与 `github-checkpoint-sync` 同源，互为参考实现 |
| 脚本 | `F:\AI-Hub\scripts\` | 确定性、无守护进程 |
| 清单 | `reports\ASSET_MANIFEST.json` | 可重跑生成，含 SHA |

## 5. 未能共享的资产及原因

| 资产 | 原因 | 处置 |
|---|---|---|
| 豆包 105 个内置技能 | 平台托管，随版本更新；复制即过期快照 | 只登记不复制 |
| 豆包连接器与登录态 | 绑定客户端授权 | 不迁移 |
| 豆包会话库 `.sessions` | 含历史索引与登录态 | 不迁移 |
| Codex 会话库 `thread_history_1.sqlite`（122 MB） | 运行中 sqlite，迁移会损坏索引 | 不迁移 |
| DSH `sessions\`、`.credentials.yaml` | 同上 | 不迁移 |
| `enquire` MCP → 豆包 | 豆包无自定义 MCP 注册入口 | 降级为脚本，功能等价 |
| `knap` / `defuddle` / `obsidian-headless` | 对应 CLI 未安装 | 标 BLOCKED-DEP，不擅自装；`web_fetch` 兜底 |
| `feishu-cli` / `podcast-ielts-critique` | 重复（后者三端 SHA 完全一致） | 不复制，避免第二真源 |
| `openai-codex-loop` | 平台锁定 | 存档，永不分发 |

## 6. F 盘驻留情况

| 组件 | 位置 | 判定 |
|---|---|---|
| DSH 全部用户数据 | `F:\DSH\home` | 已驻留（`%USERPROFILE%\.dsh` Junction 兼容） |
| Codex 程序 | `F:\Codex++` | 已驻留 |
| Codex 用户数据 | `%USERPROFILE%\.codex` | 保留 C 盘（登录态 + 运行库） |
| 豆包程序与数据 | `C:\...\Doubao` | 保留 C 盘（Chromium 目录 + 自动更新器 + 无官方数据目录设置） |
| 知识库 | `E:\ob` | 保持（Obsidian 常驻，迁库会触发同步冲突） |
| 新增长期资产 | `F:\AI-Hub` | 已驻留 |

C 盘仅剩 4.6 GB 是真实压力，但**本轮不通过迁移身份目录来"省空间"**——这是最容易把客户端搞坏的一步。若要继续压缩 C 盘，建议顺序：Codex `archived_sessions`/`backups`/`.tmp`（先出清单不动手）→ `logs_2.sqlite`（可重建）→ 最后才谈 `thread_history_1.sqlite`（需停客户端 + 完整备份）。

## 7. 平台兼容性问题

1. **豆包不能注册自定义 MCP**——这是硬限制，不是配置问题。任何"MCP 打通"方案在豆包侧只能降级为脚本或依赖平台连接器。
2. **Obsidian 库有两份且不同步**：`E:\ob`（20,643 文件，双远程，DSH AGENTS.md 指定）vs `E:\ob仓库`（17,314 文件，单远程，enquire 索引指向）。这会导致"库里明明有却搜不到"。**需用户裁定主库**，本轮未改任何一方。
3. **技能只能在 `.skills`/`.user_skills` 加载**，不支持外部路径 → 共享只能靠复制 + 版本登记，已用 `-Check` 漂移检测兜住。
4. **`E:\ob` 不在 F 盘**——"长期资产集中 F 盘"与"知识库在 E 盘"存在结构性错位。改库位置成本高于收益，建议接受现状，只保证新增资产落 F。

## 8. 真实测试结果（15 项 + 追加 3 项复验）

首轮 15 项：PASS 12 / PARTIAL 1 / BLOCKED 1 / 另有 2 项安全验证 PASS。
追加 3 项（主库裁定后）：T17 改指主库后 enquire 可用 PASS / T18 Codex 配置未改坏 PASS / T19 第 9 个技能不加载的根因修复 PASS。

- 硬证据：enquire MCP 真实握手（3.10.1 / 2025-06-18）；PyYAML 严格解析通过；Excalidraw `ready:true`（插件 2.29.1）；cutcli 1.3.13。
- PARTIAL：客户端重启持久化——无法在单轮内重启客户端，已改为文件级验证（9 技能为真实文件、无 junction、SHA 与主副本一致），**需你重开会话确认技能清单出现**。
- BLOCKED：新 MCP 接入豆包——平台无入口，已给等价的脚本方案。
- 过程中修掉两个只有真跑才暴露的缺陷：PowerShell `$script` 保留变量导致重叠检测恒空；多标签 YAML 引号导致 `tags: [""a","b""]` 解析崩溃（旧版"只查键存在"的校验会放过它）。

## 9. 交付物

```
F:\AI-Hub\
├── reports\ASSET_MANIFEST.json        资产清单（3 端 + 技能 SHA + 库 + 脚本）
├── reports\SKILLS_COMPATIBILITY.md    技能 A–E 分类与冲突
├── reports\MCP_COMPATIBILITY.md       MCP/插件形态与实测
├── reports\MEMORY_INTEGRATION.md      记忆来源、取舍、敏感处置
├── reports\SHARED_ARCHITECTURE.md     分层、目录契约、驻留与失败模式
├── reports\ACCEPTANCE_TEST_REPORT.md  15 项验收 + 逐项证据
├── reports\ROLLBACK.md                回滚手册（含可复制命令）
├── reports\UPSTREAM_REPORT.md         本文件
├── protocols\EXECUTION_PROTOCOL.md    上游/执行端交接协议 v1.0
├── skills\  memory\  mcp\  scripts\  adapters\  manifests\  test-workspace\
```

## 10. 用户待确认事项

1. ~~**主库裁定**：`E:\ob` 还是 `E:\ob仓库`？~~ **已解决**：用户确认 `E:\ob` 为主库，enquire 已改指并实测通过（详见第 12 节）。
2. **是否继续向豆包分发 `adapted\` 技能**：`knowledge-radar`、`cut-draft` 依赖齐全可分发；`knap`/`defuddle` 依赖缺失，装了也只能读不能跑——建议先补 CLI 再分发。
3. **是否需要把豆包数据目录迁 F 盘**：涉及登录态与自动更新，风险高，默认不做。
4. **是否给 DSH/Codex 也分发 shared 技能**：它们已有大部分，分发会新增同名目录，收益低，默认不做。
5. **测试工件是否保留**：`test-workspace\vault-test` 现存 4 篇测试笔记，保留可做回归基准，删除也安全。
6. **`E:\ob仓库` 是否归档或删除**：已停止写入，文件未动。

## 11. 下一阶段最小实施建议

**第一步（半小时内，低风险）**
裁定主库 → 改 enquire `--vault` → 用 `enquire` 与 `Search-Vault.ps1` 各查同一个关键词，比对结果是否一致。这一步做完，"检索不可靠"这个隐患就消了。

**第二步（一次真实任务）**
拿一个真实的 Knowledge Compass 任务包（学习地图 + 2–3 个链接 + 入库要求），完整跑一次：检索→查重→落点→YAML→校验→回执。用真实内容校准分类与标签口径，别用样例。产出写进 `E:\ob` 对应目录，回执按 `EXECUTION_PROTOCOL` 格式。

**第三步（按需，不追全）**
- 补 `knap`（模板批量渲染）与 `defuddle`（网页转 Markdown）CLI，两个都装好后 `adapted\` 才真正完整。
- 再评估要不要写 `knowledge-radar` 的豆包版日报（当前可用 `video_search` 做发现，但还没串成日报）。
- 不建议现在做："统一三端运行时""全量技能大迁移""把豆包做成 MCP 宿主"——收益低、风险高。

**不做的事（明确划线）**
不装 WorkBuddy；不创建定时任务；不购买套餐；不改真实库结构；不迁移身份目录；不开远程端口。

## 12. 变更记录（主库裁定后）

| 时间 | 变更 | 位置 | 回退方式 |
|---|---|---|---|
| 00:48 | enquire 改指主库 `E:\ob`，索引换 `ob-main.fts5.db` | `%USERPROFILE%\.codex\config.toml` | 备份 `backups\codex-config.toml.20261128-004818.bak`，或只改回两个参数 |
| 00:50 | 修 `video-note-exporter` 缺 YAML `---` 并重装 | `skills\shared\` + 豆包 `.user_skills` | 删除该技能目录即可 |
| 00:51 | `Sync-Skills.ps1` 增加 frontmatter 守卫 | `scripts\` | 删守卫段 |
| 00:52 | 文档同步：DECISIONS / VAULT_RULES / ENVIRONMENT / MCP 报告 / servers.json / ROLLBACK / 本报告 | `memory\`、`reports\`、`mcp\` | 无需 |

实测复验：`enquire 3.10.1 ready (read-only, vault=E:\ob)`；TOML 解析 4 个 server 完整；`video-note-exporter` PyYAML 解析通过。

旧索引 `F:\enquire-mcp\149cc2c6d52e.fts5.db`（538 MB）保留，随时可切回。
