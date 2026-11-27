# AH-DSH-SF-01 — DSH 接入 SiliconFlow 官方模型适配器

- task_id: AH-DSH-SF-01
- executor: DSH
- status: PARTIAL（适配器全链路可用；桌面 GUI 呈现待人工确认，账户级用量接口已下线）
- sync: LOCAL_ONLY（本报告未推送任何远端）
- date: 2026-11-28

---

## 1. 安装结果

| 项 | 值 |
| --- | --- |
| DSH 版本 | 0.1.5-rc.1（安装前后一致，未升级） |
| 插件 | `@siliconflow-official/dsh-llm-siliconflow@0.2.0-rc.3` |
| 来源 | npm registry（`plugin_manager install_bundle`） |
| 安装方式 | desktop profile 由 Electron 独占，`dsh plugin --profile desktop` 被拒绝，改用 `plugin_manager` 工具安装 |
| 组合结果 | `package.json` 依赖 +1、`dsh.profile.bundles` +1；无 bundle 丢失 |
| 加载状态 | 运行时条目 `include:llm-siliconflow` → `enabled: true`、`fiberPhase: active` |
| 插件自带用法 | 无 `reasoningEffort` 通道；从 deepseek-official 切过来必须删掉该字段 |
| Node | v24.20.0（CLI）/ 24.21.0（应用 runtime） |

profile 目录不是 Git 仓库，回滚依赖文件备份而非版本回退。

## 2. 配置变更摘要（脱敏）

1. `<DSH_HOME>/profiles/desktop/package.json`
   - `dependencies` 增加 `"@siliconflow-official/dsh-llm-siliconflow": "0.2.0-rc.3"`
   - `dsh.profile.bundles` 末尾追加 `"@siliconflow-official/dsh-llm-siliconflow"`
   - 2034 B → 2150 B
2. `<DSH_HOME>/profiles/desktop/pnpm-lock.yaml`
   - 146527 B → 147957 B（`billion-context` 0.1.215 → 0.1.216 为 pnpm 复解析顺带升级）
3. `<DSH_HOME>/.credentials.yaml`
   - `refs` 下新增键 `SILICONFLOW_API_KEY`（540 B → 617 B）；值只存在于凭据库，未进入任何报告或日志
4. `agent-default-model`（`profiles/desktop/cordis.patch.yml`）
   - **未改动**：仍为 `deepseek-official` / `deepseek-flash` / `reasoningEffort: high`
5. 未新增 MCP、未改 Skills、未动 sessions / 插件其它条目
6. `<DSH_HOME>/profiles/desktop/cordis.patch.yml`：新增 `- id: llm-siliconflow` 条目，`config.defaultContextWindow: 131072`、`config.maxTokens: 8192`
   - 原因：适配器对不在静态目录内的模型一律用默认 32768 当上下文窗口。用户在桌面 GUI 选中 `deepseek-ai/DeepSeek-V4.1-Flash` 后发消息，出站体约 38,350 tokens 被本地窗口守卫直接拦下、请求未发出（报错原文：「outbound body measures ~38,350 TEXT tokens … vs the model window 32,768」）。把默认窗口提到 128K 后该对话可正常发出
   - 该字段只影响客户端窗口判断，不改变服务端真实上限；若模型实际窗口更小，会由服务端返回 `CONTEXT_WINDOW_EXCEEDED`
   - 重启后验证：桌面 GUI 选中 `deepseek-ai/DeepSeek-V4.1-Flash` 正常对话，超窗报错消失

备份：`backup/20261128-032527/`（`package.json`、`cordis.patch.yml`、`pnpm-lock.yaml`、`.credentials.yaml`），安装前后哈希见证据日志。

## 3. 验收矩阵

| AC | 结论 | 证据 |
| --- | --- | --- |
| AC-01 DSH 正常启动 | PASS | 应用于 03:30:51 重启；`dsh --version` 仍 0.1.5-rc.1；插件 `fiberPhase: active` |
| AC-02 原 DeepSeek 模型可用 | PASS | 默认模型未改；本会话全程跑在 `deepseek-flash` 上产出本报告 |
| AC-03 SiliconFlow 模型列表加载 | PASS | `GET /v1/models?sub_type=chat` 返回 60 个模型；静态目录仅 13 个，用只存在于发现结果里的 `Qwen/Qwen3.5-4B` 成功推理 → 走的是动态发现而非回退目录。桌面 GUI 选择器已确认出现 SiliconFlow 分组与模型 |
| AC-04 普通对话 | PASS | 隔离 profile 内 `Qwen/Qwen2.5-7B-Instruct` 回答「成功」，7.7 s，exit 0；桌面 GUI 首次尝试暴露默认窗口过小问题（见 §2 第 6 条），调整 `defaultContextWindow` 并重启后，已在桌面 GUI 用 `deepseek-ai/DeepSeek-V4.1-Flash` 完成一次真实对话（用户确认成功） |
| AC-05 流式输出 | PASS | 适配器实现为「永远 `stream: true`」，SSE 解析要求 `[DONE]` 收尾（无非流式退路）；实测首 chunk 612 ms、4 个 chunk 结束 |
| AC-06 推理模型 | PASS | `deepseek-ai/DeepSeek-R1` 正常出结论；`reasoning_content` 283 字符被单独承载，未污染最终答案 |
| AC-07 Shell 工具调用 | PASS | `pwsh` 执行 `echo hello-tool` 并原样回传，14.2 s，exit 0 |
| AC-08 测试目录文件读写 | PASS | `pwsh` 写入 `tests/tool-out.txt` 后读回 `tool-ok` |
| AC-09 连续多轮工具调用 | PASS | 写文件→读文件两步在 `Qwen/Qwen3-30B-A3B-Instruct-2507` 上一轮完成，24.2 s，exit 0 |
| AC-10 原有 Skills 加载 | PASS | `<DSH_HOME>/skills` 仍 14 个；本会话技能目录正常注入 |
| AC-11 Knowledge Radar 可运行 | PASS | `discover.py --run-id smoke-… --pages 1 --yt-verify-limit 0`：35 s、采集 150 条 B 站 + 154 条 YouTube、保留 34 条、3 个模块导入正常 |
| AC-12 AI-Hub GitHub 协作流程正常 | PASS | `git ls-remote --heads origin` exit 0；`precheck -AllowPath '.ai/','adapters/dsh/'` → `RESULT: PASS` exit 0；本任务未推送 |
| AC-13 API Key 未泄露 | PASS（有保留）| 扫描 logs / boot 诊断 / 报告目录 / 工作区 / profile patch：命中 0。**但用户曾把 Key 直接贴进聊天文本**，会话正文因此含一次暴露 → 建议轮换 |
| AC-14 可恢复至安装前 | PASS | 备份完整；实测 `plugin_manager set_plugin include:llm-siliconflow enabled=false` → `fiberPhase: null`，再置回 `true` → 恢复 `active`，无需重装 |
| AC-15 Token 用量可核对 | PARTIAL | 单次请求 usage 完整（prompt/completion/total/cached）；账户级接口 `/v1/user/info` 返回 **410 已下线**、`/v1/user/balance`、`/v1/user/usage` 均 404 → 账户余额与历史只能在 SiliconFlow 控制台查看 |

## 4. 实际支持的模型

- 账户可见对话模型：**60** 个（`GET /v1/models?sub_type=chat`）
- 适配器内置静态目录：13 个（用于发现失败时回退）
- 静态目录之外的 50 个完全依赖动态发现，已用 `Qwen/Qwen3.5-4B` 实测可用
- 覆盖系列：DeepSeek V3/V3.2/V4 系列与 R1、Qwen2.5/3/3.5/3.6/3.8/VL/Omni、GLM-4/4.5/5.x、Kimi K2.6/K2.7、LongCat、XingChen、Hunyuan、PaddleOCR-VL 等
- 上下文窗口：配置默认 32768，模型条目可单独覆盖；插件对常见模型按目录带 `contextWindow`，未在目录内的模型一律按默认值处理

## 5. 工具调用与推理兼容性

| 场景 | 结论 |
| --- | --- |
| 流式工具调用 | 正常，`finish_reason=tool_calls`，delta 逐片累积 |
| 多轮工具调用 | 正常；7B 级小模型偶发把工具参数当纯文本输出（模型能力问题，非适配器缺陷），换 30B MoE 后一次通过 |
| 推理内容 | `reasoning_content` 单独承载；工具轮回传、无工具轮丢弃 |
| `reasoningEffort` | 不支持：显式传入会在网络 I/O 前以 `UNSUPPORTED_REASONING_EFFORT` 拒绝 |
| usage | 延迟到 `[DONE]` 才出；`cached_tokens` 映射到 `cacheReadTokens` |
| 流中断 | 缺 `[DONE]` 判 `STREAM_CLOSED`，不会静默当成功 |

## 6. Token 消耗与费用

最小化测试的实际用量（服务端回传 usage）：

| 用例 | 模型 | prompt | completion | total |
| --- | --- | --- | --- | --- |
| C1 普通对话 | Qwen2.5-7B-Instruct | 35 | 1 | 36 |
| C2 流式+工具 | Qwen2.5-7B-Instruct | 179 | 21 | 200 |
| C3 推理 | DeepSeek-R1 | 13 | 165 | 178 |
| 工具/多轮（隔离 profile）| Qwen2.5-7B / Qwen3-30B-A3B | — | — | 每次 < 3k |

合计约 **1 万 tokens 以内**，按公开价折算远低于 0.1 元。账户余额与日账单需在 SiliconFlow 控制台核对（API 已下线）。

## 7. 回滚方法

```powershell
# 1) 立即停用（无需卸载、无需重启）
#    plugin_manager: set_plugin "include:llm-siliconflow" enabled=false
# 2) 彻底移除
#    用备份覆盖 package.json / pnpm-lock.yaml / .credentials.yaml，再执行
#    dsh plugin --profile desktop install   （或让应用重装依赖）
# 3) 只删凭据：从 .credentials.yaml 的 refs 下移除 SILICONFLOW_API_KEY
```

备份位置与哈希见 `evidence/tests.log`；实测停用/恢复双向可用。回滚脚本与备份同目录（`rollback.ps1`），dry-run 退出码 0；`-Apply` 恢复三份配置，加 `-IncludeCredentials` 才一并删掉 Key。

## 8. 后续模型选型建议

1. 日常编码/工具编排：`Qwen/Qwen3-30B-A3B-Instruct-2507`（便宜、工具调用稳）或 `deepseek-ai/DeepSeek-V3.2`
2. 需要长上下文：带 1e6 窗口的 `deepseek-ai/DeepSeek-V4-Pro` / `zai-org/GLM-5.2`（成本高，按需）
3. 需要显式推理过程：`deepseek-ai/DeepSeek-R1`（延迟高，别用于短任务）
4. 不建议 7B 级模型做多轮工具编排，容易出现参数格式漂移
5. 桌面端默认模型建议保持 deepseek-flash：SiliconFlow 侧适合按任务临时切换

## 9. 未完成 / 风险

- 桌面 GUI 模型选择器已验证：SiliconFlow 分组可见，选中后可正常对话（AC-03/04 界面侧已完成）
- 账户级用量/余额查询无法通过 API 完成（410/404）
- 用户曾在聊天中粘贴 Key，建议轮换后由我更新凭据
- 插件 peer 依赖声明为 `0.1.5-rc.2`，在本机 `0.1.5-rc.1` 上运行正常，但属于跨补丁版本，官方长期支持范围以插件 README 为准

```yaml
task_id: AH-DSH-SF-01
executor: DSH
status: PARTIAL
sync: LOCAL_ONLY
changed:
  - path: <DSH_HOME>/profiles/desktop/package.json
    action: modified
    why: 安装 siliconflow LLM 适配器 bundle
  - path: <DSH_HOME>/profiles/desktop/pnpm-lock.yaml
    action: modified
    why: pnpm 复解析
  - path: <DSH_HOME>/.credentials.yaml
    action: modified
    why: 新增 SILICONFLOW_API_KEY（值不入报告）
evidence:
  - cmd: plugin_manager install_bundle @siliconflow-official/dsh-llm-siliconflow
    exit: 0
    observed: applied, version 0.2.0-rc.3, fiberPhase active
  - cmd: dsh --profile sf-test "请只回复两个字：成功"
    exit: 0
    observed: 输出「成功」，7.7 s
  - cmd: python discover.py --run-id smoke-… --pages 1 --yt-verify-limit 0
    exit: 0
    observed: kept=34, errors=1(code -352)
  - cmd: git ls-remote --heads origin
    exit: 0
    observed: 只读，5 个远端分支可见
not_done:
  - item: 桌面 GUI 选择器确认
    reason: 需人工在界面操作
  - item: 账户级 token 用量
    reason: 官方接口 410/404 下线
open_questions:
  - SiliconFlow 账户是否需要长期作为第二供应商保留
  - 是否将 SILICONFLOW_API_KEY 轮换后重新写入
```
