# MCP 与插件兼容性报告（MCP_COMPATIBILITY）

生成时间：2026-11-28
实测方式：配置解析 + 真实进程握手（非纸面推断）

## 1. 三端 MCP 形态差异

| 端 | MCP 承载方式 | 用户可否自建 server | 结论 |
|---|---|---|---|
| Codex | `config.toml` 的 `[mcp_servers.*]`，stdio + http 皆可 | 可以 | 唯一真正可自由编排 MCP 的端 |
| 豆包工作 | 平台连接器（connector）+ 内置工具，配置在 `connector_runtime\packages` 与插件体系 | 不可以（无自定义入口） | 只能用官方连接器，外部 MCP 走脚本/CLI 兜底 |
| DSH | `profiles\desktop` 的 bundle/plugin 机制（`cordis.yml` + `cordis.patch.yml`），未见 `mcpServers` 配置 | 通过插件包间接 | 不按 MCP 配置迁移，按插件资产登记 |

## 2. Codex 侧 4 个 MCP 服务

| 名称 | 传输 | 启动 | 职责 | 迁移判断 |
|---|---|---|---|---|
| `node_repl` | stdio | `Codex\runtimes\cua_node\...\node_repl.exe` | Codex 内置运行时 REPL，兼浏览器后端 | **D 类平台锁定**，不迁 |
| `notebooklm` | stdio | `npx notebooklm-mcp@latest` | NotebookLM 笔记本访问 | B 类可复用，依赖 npx 与 Google 登录态；豆包侧等价物是官方 NotebookLM 插件，**暂不迁** |
| `enquire` | stdio | `F:\npm-global\enquire-mcp.cmd serve --vault E:/ob仓库 --persistent-index --index-file F:/enquire-mcp/149cc2c6d52e.fts5.db --tokenize trigram` | Obsidian 库全文/语义检索 MCP | **A 类高价值**，已实测可用（见第 4 节）；豆包无法注册自定义 MCP，改用脚本适配 |
| `chatcut` | http | `https://api.chatcut.io/api/external-mcp/mcp` | 远程视频剪辑 | 远程服务，需授权；豆包已有 `chatcut-video-editor` 技能与 jianying 官方插件，**不迁** |

## 3. 豆包侧连接器与插件（平台托管，不迁移）

已启用连接器：GitHub-OAuth、OpenAPI、jianying-mcp、企查查·法律数据、地图、tencent-meeting-cli
对应技能：`github-remote`、`openapi-tools`、`jianying-create`、`qcc-legal`、`doubao-map-moa`、`tencent-meeting-cli`

这些由客户端登录态与平台授权维持，**复制到别处只会得到一堆失效引用**，故只在 `reports\ASSET_MANIFEST.json` 登记名字，不做任何搬运。

## 4. 实测：enquire MCP 握手（PASS）

对 `enquire-mcp 3.10.1` 发标准 JSON-RPC `initialize`，指向测试库：

```
请求  {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18",...}}
返回  enquire 3.10.1 ready (read-only, vault=F:\AI-Hub\test-workspace\vault-test) (transport=stdio)
      {"result":{"protocolVersion":"2025-06-18","capabilities":{"tools":{...},"resources":{...},"prompts":{...}},
       "serverInfo":{"name":"enquire","version":"3.10.1"}}}
```

结论：服务本身健康，stdio 可用，具备 tools/resources/prompts 三类能力，且是 **read-only** 模式，符合"不擅自改库"的约束。
版本与协议：`enquire 3.10.1` / MCP `2025-06-18`。

## 5. 两个 Obsidian 库（已裁定并处置）

| 项 | 值 |
|---|---|
| 主库（用户 2026-11-28 裁定） | `E:\ob`（20,643 文件 / 2.67 GB，双远程 jihulab + github） |
| 历史副本 | `E:\ob仓库`（17,314 文件 / 2.18 GB，单远程 github），停止写入 |

原风险：enquire 索引指向 `E:\ob仓库`，与用户实际在写的 `E:\ob` 不同步，会出现"库里明明有却搜不到"。

**已执行的处置**（2026-11-28 00:48）：

1. `%USERPROFILE%\.codex\config.toml` 的 `[mcp_servers.enquire]` 改为
   `--vault E:/ob --persistent-index --index-file F:/enquire-mcp/ob-main.fts5.db --tokenize trigram`。
2. 改前备份：`F:\AI-Hub\backups\codex-config.toml.20261128-004818.bak`。
3. TOML 解析校验通过，`mcp_servers` 仍是 `node_repl / notebooklm / enquire / chatcut` 四个，未误伤。
4. 对 `E:/ob` 实测握手：`enquire 3.10.1 ready (read-only, vault=E:\ob)`，`protocolVersion 2025-06-18`。
5. 旧索引 `149cc2c6d52e.fts5.db`（538 MB + 52 MB WAL）**保留未删**，回退只需把两个参数改回去。

剩余事项：`E:\ob仓库` 本体是否归档/删除，等用户决定；本轮只停止写入，未动其文件。

## 6. 适配方案（不新增服务）

豆包不能注册自定义 MCP，因此把 enquire 的能力降级为**确定性脚本**，功能等价、无守护进程：

```
F:\AI-Hub\scripts\Search-Vault.ps1   # rg 全文检索 + 标题加权 + 按文件聚合
F:\AI-Hub\scripts\New-CompassNote.ps1 # 入库前查重（正文哈希 + 标题 + 主题邻近）
```

两者已实测（见 `ACCEPTANCE_TEST_REPORT.md` 的 T9–T12），覆盖 Knowledge Compass 所需的"检索 → 查重 → 写入"链路；`enquire` 保留在 Codex 侧继续用其索引能力，不重复建设。

如果后续需要在豆包用 HTTP 形态的 MCP，`enquire serve-http --bearer-token` 可起 Streamable HTTP，但**需要用户先授权开端口并确认 token 存放方式**，本轮不做。

## 7. 凭据与安全

- `%USERPROFILE%\.codex\auth.json`、`F:\DSH\home\.credentials.yaml`：仅登记存在性，**未读取、未复制**。
- AI-Hub 内无任何 `*key*`、`*token*`、`*secret*` 文件；`enquire` 的 bearer token 未生成。
- 未开启任何远程控制、未监听端口、未安装新依赖。
