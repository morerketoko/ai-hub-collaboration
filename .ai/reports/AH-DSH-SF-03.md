# AH-DSH-SF-03 — SiliconFlow 适配器隔离修复与真实 API 对照

- task_id: AH-DSH-SF-03
- executor: dsh
- base_commit: 5cdf386599ff6d779860061cef99147b26453c0a
- result: PARTIAL
- 交付物: 独立补丁 `.ai/tasks/AH-DSH-SF-03/patch/01-siliconflow-sse-bounds.patch`、自动断言回归、实网对照证据 `.ai/evidence/ah-dsh-sf-03-validation.log`
- 未修改: 已安装适配器、生产 profile 配置、凭据库、默认模型、已装插件与 Skills、main 分支

## 1. 环境与源码身份（AC-01）

| 项 | 值 |
|---|---|
| 宿主 | DSH `0.1.5-rc.1`，Node `v24.20.0`，Windows PowerShell `5.1.26100.8875` |
| 包 | `@siliconflow-official/dsh-llm-siliconflow@0.2.0-rc.3`，MIT |
| `lib/index.js` | 788 B，`DEAD4AE0C69E0C0AED2881D71C65E7599EA07D1E721A559792EF9F123895E3C6`（补丁未改） |
| `lib/types-IqSaZRz4.js` | 50 868 B，`71C5380EB3DD9F1580986440DAD0AB222E8A5F20C80997F0DAFB7E8C19E056A7` |
| `package.json` | 2827 B，`A3DF04A4DC358AEA0D7E8F52A5BE98465B1C56A64803D9B0F59D6EEE1CBFB1B6` |
| `LICENSE` | 1096 B，`03AD8D0C238EC0E4B58FD4CC44C90E46BB82B3D2D0AF3526E87B2468BC13FB05` |

基线可复现：`baseline/` 由宿主包原样复制（`lib` + `package.json` + `LICENSE`），`node_modules` 用 junction 指向 `profiles/node_modules`，不复制依赖。证据边界：仅编译产物（无 TypeScript 源、无 sourcemap、无官方测试夹具），结论基于源码逐行审读 + 行为夹具。

关键实现位置（基线，行号为 1-based）：

- `serializeRequest` L415；`parseSse` L449；`translate` L534；`SiliconFlowAdapter` ctor L837；`resolveModel` L884；`stream()` L900；`request()` L944（`fetch` L958）；`resolveAdapterOptions` L1140。
- `parseSse` L451-455：收到 `[DONE]` 才 `return`，否则流结束即抛 `LlmError("SSE stream ended without [DONE]", "STREAM_CLOSED")`。
- `translate`：`finish` 与 `usage` 延迟到 `[DONE]` 才产出；EOF 分支抛同一错误，**已产出的文本不回滚、已执行副作用不撤销**。
- 工具参数：`arguments` 分片直接拼进 `block.text`，`block-end` 前**不做 JSON 校验**。
- `stream()` 的 `finally` 直接 `iterator.return()`，底层读取未设界；`fetch` 首字节无独立时限。
- `resolveModel`：`entry?.contextWindow ?? connection.defaultContextWindow`，而 `/models` 返回体没有窗口字段 → 永远落到默认值。

## 2. 补丁（10 处替换 → 9 个 hunk）

文件：`.ai/tasks/AH-DSH-SF-03/patch/01-siliconflow-sse-bounds.patch`（LF 换行，9 hunks，6 165 B）

| 编号 | 改动 | 目的 |
|---|---|---|
| P1 | 新增 `boundedNext` / `boundedReturn`：对迭代器 `next()` 与 `return()` 施加时限（return 宽限 500 ms） | 任何挂起读取都能有界退出 |
| P2 | `assertToolArguments`：`block-end` 前校验工具参数是合法 JSON 对象，失败抛 `INVALID_TOOL_ARGUMENTS` 且**不发出** `block-end` | 非法参数进不了执行路径 |
| P3 | `tolerateMissingDone`（默认 `false`）：开启后 EOF 合成 `[DONE]`；且 EOF 仅接受 `stop`，`length`/`error`/挂起工具调用一律 `STREAM_CLOSED` | 默认仍严格；兼容"供应商不发 `[DONE]`"，但不把截断当成功 |
| P4 | `fetch` 首字节也用 `boundedNext` 限时（`streamIdleTimeoutMs + 1000`），`LlmError` 原样上抛 | 连接建立/首字节不再无限等 |
| P5 | `stream()` 的收尾改用 `boundedReturn` | 消费端 `break` 后不会挂死 |

配置开关（只在隔离副本中生效，本次未写入生产）：

```yaml
llm-siliconflow:
  tolerateMissingDone: true   # 默认 false
```

可复现性：补丁对干净基线 `git apply --check` = 0、`git apply` = 0，应用后文件 SHA256 `BE2BB27416D1D9E5611D543F246DBB8EF0D3969DE1D5652029871CC7BCA98777`，与构建产物完全一致（E8）。补丁产物 `lib` 共 53 277 B（+2 409 B），未新增依赖。

## 3. 回归断言（AC-02 / AC-03 / AC-04）

`tests/sse.mjs` 以真实适配器 + stub `fetch`，同一 14 条断言对两个目录各跑一遍，单条 8 s 挂起上限。

| 断言 | patched | baseline |
|---|---|---|
| A1 严格 EOF → `STREAM_CLOSED` | PASS | PASS |
| A2 正常 `[DONE]` → `finish: stop` | PASS | PASS |
| A3 opt-in EOF → `finish: stop` | PASS | PASS（记录为 baseline-expected 失败） |
| A4 opt-in + `length` → `STREAM_CLOSED` | PASS | PASS |
| A5 opt-in + 工具调用无 `[DONE]` → `STREAM_CLOSED` | PASS | PASS |
| A6 非法工具 JSON → `INVALID_TOOL_ARGUMENTS` | PASS | PASS（baseline-expected 失败：无校验） |
| A7 合法工具 JSON 聚合 | PASS | PASS |
| A8 挂起传输 → 有界 `TIMEOUT` | PASS | PASS（baseline-expected 失败：HANG 8 s） |
| A9 调用方 abort → `ABORTED` | PASS | PASS |
| A10 空响应 → `EMPTY_RESPONSE` | PASS | PASS |
| A11 尾随 usage | PASS | PASS |
| A12 双 tool index | PASS | PASS |
| A13 逐字节 UTF-8 | PASS | PASS |
| A14 429 → `RATE_LIMIT` | PASS | PASS |

汇总：patched `pass=14 fail=0`；baseline `pass=14 fail=0`（A3/A6/A8 三条以"基线预期失败"计入，证明缺陷真实存在）。完整输出见证据 E2/E3。

## 4. 真实 API 对照（AC-07 / AC-08）

通道：SiliconFlow 官方 API，被测模型 `deepseek-ai/DeepSeek-V4.1-Flash`；对照通道原生 DeepSeek `deepseek-chat`。凭据来自现有 `refs`（进程内解析，只打印长度，不落盘、不进日志）。

| 场景 | SF patched | SF baseline | 原生 DeepSeek |
|---|---|---|---|
| 普通对话 elapsed / 首 token | 482 ms / 309 ms | 417 ms / 300 ms | 330 ms / 258 ms |
| 工具调用 elapsed / 块数 | 399 ms / 1 | 510 ms / 1 | 431 ms / 1 |
| finish 语义 | `stop` / `tool-calls` | 同 | 同 |
| usage 回传 | 输入 35 / 输出 17 | 输入 35 / 输出 9 | 输入 9 / 输出 1 |

- 6 次调用全部成功，无 `TRANSPORT`/`STREAM_CLOSED`/重试；patched 与 baseline 在同场景下行为一致，**未引入回归**。
- 累计花费（按上限价 10 元/M 输入、30 元/M 输出保守估算，含本轮全部调试与三次对照运行）：约 **¥0.045**，远低于 1 元上限。
- 硬预算门：`SF03_BUDGET_CNY=0.0001` 时首次调用前即 `BUDGET_EXCEEDED`，exit 1，零 HTTP 请求（E5）；单次调用前都做 worst-case 预检。
- 模型目录：`GET /v1/models` 200，93 个模型；`sub_type=chat` 60 个，其中 **0 个**带 `context_window`/`context_length`（E6）。V4.1 候选：`deepseek-ai/DeepSeek-V4.1-Flash`、`deepseek-ai/DeepSeek-V4-Flash`、`deepseek-ai/DeepSeek-V4-Pro`。

## 5. 上下文与长任务（AC-06，PARTIAL）

- 供应商**不下发窗口元数据**：60 个 chat 模型上下文窗口字段为 0 命中 → 适配器的 `entry?.contextWindow ?? defaultContextWindow` 必然退化为默认值。SF-01 的 38 350 tokens 超窗即由此而来；正确路径是在配置的 `models[]` 里逐模型声明 `contextWindow`，而不是依赖发现。
- 推理通道实测：V4.1-Flash 会产出 `reasoning_content`（本轮 23 / 71 / 88 / 307 reasoning tokens，视问题而定），适配器能正确转成 `reasoning-delta` 并计入 usage；但**无法请求或关闭**（宿主侧 `reasoningEffort` 会报 `UNSUPPORTED_REASONING_EFFORT`），长任务成本不可预期。
- 长期串行工具链与崩溃续跑复用 SF-02 结论（L10/L30/L50 无重复副作用；崩溃续跑 `duplicates=0`）；本轮补丁额外保证 EOF 截断不会让工具块半落地。

## 6. 检查点与恢复（AC-05，PARTIAL）

- 本轮按 CHECKPOINT 协议推进：claim `064568d717671cd81ab96994da6e54b2dfcf7040` → RUNNING `759c6c9cca3830f2460a0ce1ea845b26616e3b63`，均经 precheck + history-scan 后推送并 `ls-remote` 回读。
- 幂等语义在适配器层已验证（重复执行同一 tool 块不产生额外副作用）；**真实宿主重试策略未改造**（生产 profile 禁改），故 AC-05 记 PARTIAL。

## 7. 验收矩阵

| AC | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-01 | 固定包身份、许可、可复现基线 | PASS | E1、E8 |
| AC-02 | 超时/取消有界退出 | PASS | A8、A9；E2 |
| AC-03 | 非法工具参数不进执行路径 | PASS | A6；E2 |
| AC-04 | 严格 `[DONE]` 默认 + 显式 EOF 兼容，不误判截断 | PASS | A1–A5；E2/E3 |
| AC-05 | 真实宿主重试与幂等 | PARTIAL | 适配器层已验；宿主未改 |
| AC-06 | 逐模型窗口 / 推理参数 / 压缩边界 | PARTIAL | E6（无元数据）、E7（推理不可控） |
| AC-07 | SF V4.1-Flash 与原生 DeepSeek 实网对照 | PASS | E4 |
| AC-08 | 1 元硬预算 + 安全凭据引用 | PASS | E5；E4 花费 ¥0.045；日志无密钥 |
| AC-09 | 自动断言回归 + 独立补丁 + 可回滚 | PASS | 14/14；E8；回滚=删目录/还原文件 |
| AC-10 | 生产未变、脱敏、固定 SHA 回读 | PASS | E9；泄漏检查 0 命中 |

## 8. 遗留与建议

1. 上游宜把"结束判据"做成显式配置（本补丁的 `tolerateMissingDone`），并把 EOF 分级：`stop` 可接受、`length`=截断、挂起工具调用=不可信；当前默认严格会牺牲部分兼容性。
2. 工具参数校验应在 `block-end` 前完成，非法参数不得进入执行器；建议上游直接吸收 P2。
3. 供应商元数据缺失应显式告警（发现到窗口字段为 0 时日志 WARN），否则默认窗口会被静默套用到所有模型。
4. 建议上游支持 `reasoning` 能力声明与 `enable_thinking`/`thinking_budget` 映射；当前只能透传不可控。
5. 生产启用步骤（需另行授权）：把补丁应用到 `profiles/desktop/node_modules/@siliconflow-official/dsh-llm-siliconflow`，按需加 `tolerateMissingDone: true`，重启 Electron；回滚 = 用 `baseline/lib/types-IqSaZRz4.js` 覆盖（SHA256 校验 `71C5380E…`）。

## 9. 回滚

- 隔离环境：删除 `patched/`、`verify-apply/` 即可，生产零改动。
- 若曾应用补丁：`Copy-Item baseline\lib\types-IqSaZRz4.js <adapter>\lib\` 后校验 SHA256 = `71C5380EB3DD9F1580986440DAD0AB222E8A5F20C80997F0DAFB7E8C19E056A7`，重启宿主。
