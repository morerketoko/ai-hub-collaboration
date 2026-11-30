# AH-CODEX-BOOT-01 执行报告

- 任务：先核实现有 Codex 真实入口是否受 `model_catalog_json` 解析故障影响；若仍阻塞，恢复版本匹配的 CLI 启动能力并验证，不重新迁移用户数据
- 模式：B / SCOPED_WRITE；sync：CHECKPOINT
- 执行端：doubao；基线 `0c80361`
- 结论：**故障仍存在，已定位到唯一根因并做最小可逆修复；CLI 配置解析与目录加载已在真实入口零费用验证通过，真实新会话启动待用户正常使用后确认（本轮 PARTIAL）**

## 1. 结论摘要

1. 故障未自愈：`codex-cli 0.142.0` 在真实入口加载 `model_catalog_json` 时仍因缺 `supports_reasoning_summaries` 反序列化失败，exit 1。
2. 分类：**特定入口 + 特定目录故障**，不是全局故障。CLI 本体可用（`--version`、`doctor`、`debug` 均能运行），只有引用该目录的配置加载失败。
3. 生效目录由 **Codex++ 生成写入**（`config.toml` 内 `model_catalog_json` 指向 `model-catalogs/relay-<relay-id>.json`，5 个 relay 模型，全部缺该字段）。
4. 修复：备份原件后，在该目录 5 个模型对象各插入一行 `"supports_reasoning_summaries": false`；未改 Home 结构、认证、会话库、路由、沙箱、MCP。
5. 修复后实测：`codex debug models` → exit 0（5 个模型全量渲染）；`codex doctor --summary` → `config ✓ loaded`、`auth ✓`、`reachability ✓`、`state ✓`。

## 2. 真实入口识别（AC-1）

| 项 | 实测值 |
|---|---|
| 入口 | `<NPM_GLOBAL>\codex.cmd` → `@openai/codex`（npm 全局安装，非沙箱内置 node 前缀） |
| CLI 版本 | `codex-cli 0.142.0`（windows-x86_64），`--version` exit 0 |
| 实际 Home | `CODEX_HOME=<CODEX_HOME>`（独立 F 盘 Home，非默认 `%USERPROFILE%\.codex`） |
| 模型目录生效来源 | `config.toml` 键 `model_catalog_json` → `<CODEX_HOME>/model-catalogs/relay-<relay-id>.json`（227,637 B，2026-11-28） |
| 目录生成者 | Codex++ 可执行文件（只读字符串扫描：`model-catalogs` ×5、`relay-` ×25、`model_catalog_json` ×9、`supports_reasoning_summaries` ×75，含 `manager.backfill_relay_*` 与 `model-catalogs/*.json` 上下文） |
| 分类 | 特定入口/特定目录故障；同机另两份目录与 CLI 本体不受影响 |

## 3. 根因与最小复现（AC-2）

最小复现（零费用）：

```
codex debug models
→ exit 1
Error: failed to parse model_catalog_json path '.../model-catalogs/relay-<relay-id>.json'
       as JSON: missing field 'supports_reasoning_summaries' at line 72 column 5
```

版本 schema 匹配结论：

- 0.142.0 的模型元数据结构体内该字段与 `default_reasoning_summary`、`support_verbosity` 同层，为**必需 bool**（缺失即反序列化失败）。
- 该字段语义为"provider 是否回传 reasoning summary"，CLI 另有同名配置级覆盖键 `model_supports_reasoning_summaries`；官方第三方接入文档（阿里云 Model Studio / Kimi / BytePlus ModelArk）对非 OpenAI 模型的目录示例统一写 `false`。
- 本目录 5 个模型既有 `default_reasoning_summary = "none"`，与 `false` 自洽；因此取 `false` 是有依据的语义值，不是"为绕过反序列化给所有模型填 false"。
- 隔离验证同时证明：取值 `true` 也能正常解析（解析层面等价），说明故障是**字段缺失**而非取值错误；取值差异留给真实会话侧观察。

对照事实：同目录 `codex-plus-gateway.json`（10 模型）同样 0 处含该字段，但当前未被 `config.toml` 引用，因此不是本次故障点，本轮未改。

## 4. 修复与隔离验证（AC-3）

| 步骤 | 内容 |
|---|---|
| 备份 | `relay-<relay-id>.json.bak-ah-codex-boot-01`，227,637 B，sha256 `6A179424…97BA6D`（原件精确副本） |
| 隔离验证先行 | 临时 `CODEX_HOME` + 目录副本补字段 → `debug models` exit 0，全量 5 模型渲染；另测 `true` 亦 exit 0 |
| 最小写入 | 仅在该目录 5 个模型对象内、`"supports_parallel_tool_calls"` 前按原缩进插入一行，共 5 处；保留原排版与字段顺序 |
| 结果 | 228,222 B，sha256 `E917DBF5…C69B`，JSON 可解析 |
| 未触碰 | Home 结构、`auth.json`、会话/历史 sqlite、`config.toml`、provider 路由、沙箱、MCP、机器级环境变量、第三方二进制 |

写入时机说明：执行时 Codex++ 进程仍在运行（未终止，未强杀）。写入后已确认文件未被再生成覆写（mtime 为本轮写入时间），但**若 Codex++ 后续重新生成该目录，会再次产出缺字段文件**，需复验。

## 5. 零费用验证结果（AC-4）

```
codex debug models      → exit 0 ; {"models":[5 条]} ; 无 Error
codex doctor --summary  → config ✓ loaded / auth ✓ configured / sandbox ✓ / reachability ✓ HTTP / state ✓ healthy
                          ✗ install / ✗ updates：npm 全局包根与运行包根不一致（沙箱内置 node 前缀所致，任务前即存在）
                          ⚠ mcp / ⚠ threads(3)：任务前即存在，与本任务无关
```

边界：未发起任何模型调用，未产生费用。真实新会话的启动与首轮响应需用户正常使用后确认，本轮记为 UNKNOWN。

## 6. 回滚与残余风险（AC-5）

回滚（一步）：

```
Copy-Item '<CODEX_HOME>/model-catalogs/relay-<relay-id>.json.bak-ah-codex-boot-01' `
          '<CODEX_HOME>/model-catalogs/relay-<relay-id>.json' -Force
```

残余风险：

1. Codex++ 重新生成目录会覆盖补丁 → 恢复原故障。复查方式：`codex debug models` 是否仍 exit 0。
2. 生成器本体未修（禁止改第三方二进制），根治应由 Codex++ 在其输出中补该字段。
3. `codex-plus-gateway.json` 存在同缺陷，一旦被 `config.toml` 引用会复现同类失败。
4. `config.toml` 活跃模型别名 `model = "gpt-5.6-sol"` 不在该目录 5 个 slug 内，元数据可能回退为默认值，影响未验证。
5. `false` 与 `true` 在真实会话中的行为差异（是否出现 summary item）未测。

## 7. 未覆盖项与待上游决策

| 项 | 状态 | 说明 |
|---|---|---|
| 真实新会话启动 | UNKNOWN | 零付费不可证；用户正常开一次会话即可闭环 |
| 字段取值语义在会话侧的效果 | UNKNOWN | 需真实调用才能观测 |
| Codex++ 生成器修复 | 未做 | 改第三方二进制被任务书禁止；建议上游另开生成器修复任务 |
| 目录与活跃模型别名不一致 | 未处理 | 需上游确认是"生成器应补活跃别名条目"还是"配置别名应改成目录内 slug" |
| 其余 doctor 失败项（install/updates） | 不处理 | PATH/npm 前缀与沙箱 node 冲突，与本任务目标无关 |

## 8. 给用户的最短操作

正常启动一次 Codex 新会话并发一句话即可；若仍提示缺 `supports_reasoning_summaries`，说明 Codex++ 覆写了目录，需先退出 Codex++ 再复验。

## 9. 同步状态

- 仅推 `task/AH-CODEX-BOOT-01`；未动 main、未合并、未强推、未清理他端改动。
- 本报告不记录自身所在提交 SHA；三 SHA 见 `TASK.md` 与回执。
- 公开仓内容已脱敏：无本机绝对路径、无账号/凭据、无配置与会话原文。
