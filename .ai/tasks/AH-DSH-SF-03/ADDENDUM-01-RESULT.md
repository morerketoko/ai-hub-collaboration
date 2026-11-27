# AH-DSH-SF-03 / ADDENDUM-01 结果：DSH 内置自定义供应商（OpenAI 兼容）验证

- 关联任务：AH-DSH-SF-03（原交付保持 SUBMITTED/PARTIAL 不变，本文件为补充交付）
- 执行端：DSH（诊断/编排通道：原生 DeepSeek API）
- 日期：2026-11-28
- 预算：累计 ≈ ¥0.0135 / ¥1.00（见 §7）
- 结论：**C 路线（内置自定义供应商 `@deepseek-ai/dsh-llm-pi-ai` + `api: openai-completions`）可用，推荐作为 SiliconFlow 的主接入方式；B 路线补丁保留为可选加固。**

## 1. 范围与边界

- 只读核查宿主、包、配置 schema 与调用链；三路线对照只在隔离 profile `sf03-pi` 与独立夹具中进行。
- 未修改生产 `desktop` profile、未改默认模型、未动凭据库、未安装任何插件包、未发布、未部署、未启用定时任务。
- 未覆盖：原 `AH-DSH-SF-03.md`、`RECEIPT.md`、`ah-dsh-sf-03-validation.log`、`patch/` 均保持原样；本补充只新增任务目录内两个文件。
- 配置全部通过运行时 `--patch` 叠加，仓库外文件位于 `<WS>\addendum\`（overlay、probe），不属于交付物。

## 2. 内置自定义供应商是什么

| 项 | 值 |
|---|---|
| 包 | `@deepseek-ai/dsh-llm-pi-ai` `0.2.2-rc.3`（MIT，asar 内置，随 `dsh-base` 加载） |
| 底层 | `@earendil-works/pi-ai@^1.3.0` |
| 协议 | `openai-completions`、`openai-responses`、`anthropic-messages`、`google-generative-ai` |
| 配置面 | 仅 `providers` 字典；键即路由名（`GenerateOptions.provider`）；零路由时插件休眠 |
| 凭据 | `apiKeyEnv` 指向 harness 凭据 seam（本机 `refs` 已含 `SILICONFLOW_API_KEY`），配置内不落密钥 |
| 生效方式 | profile 层写入后即时生效，无需重启 |

可运行的最小配置（本轮实际使用，见证据 E4）：

```yaml
- id: llm-pi-ai
  config:
    providers:
      sf:
        displayName: SiliconFlow (OpenAI compatible)
        apiKeyEnv: SILICONFLOW_API_KEY
        api: openai-completions
        baseURL: https://api.siliconflow.cn/v1
        defaultContextWindow: 131072
        defaultMaxTokens: 8192
        models:
          - id: deepseek-ai/DeepSeek-V4.1-Flash
            name: DeepSeek V4.1 Flash (SF)
            contextWindow: 131072
            maxTokens: 8192
- id: agent-default-model
  config:
    provider: sf
    model: deepseek-ai/DeepSeek-V4.1-Flash
```

关键默认值（文档 77-93 行）：`defaultContextWindow` **1,000,000**、`defaultMaxTokens` **128,000**、`retryPolicy` normal（最多 5 次）、pi-ai 内部重试禁用（由 `dsh-llm-retry` 承担）。`contextWindow` 必须显式声明——SiliconFlow 的 `/models` 不返回上下文长度（原任务 E6 已证 60 个模型中 0 个带 `context_window`），否则 pi-ai 会按 1,000,000 估算，压缩与预算判断全部失真。

## 3. 三路线对照（同一夹具）

夹具：V4.1-Flash 单轮问答 + 工具读取 `probe.txt`；thinking 默认；输出预算 8192。

| 路线 | 实现 | 模型 | 单轮耗时 | 工具往返 | thinking 可见 | 异常 EOF 处理 |
|---|---|---|---|---|---|---|
| A 原生 | `dsh-llm-deepseek-api-key` / `deepseek-official` | `deepseek-flash`（原生 DeepSeek 无 V4.1-Flash） | 3745 ms | 正确 | 有 reasoning 通道 | 不在本轮范围 |
| B SF 专用适配器 | `@siliconflow-official/dsh-llm-siliconflow` rc.3 + 原补丁 | `deepseek-ai/DeepSeek-V4.1-Flash` | 482 ms（适配器层） | 399 ms，1 块 | reasoning tokens 计入 usage，不可关 | 已验证：默认严格 DONE；opt-in 仅接受 `stop`；工具 JSON 校验；挂起有界退出（14/14） |
| C 内置自定义供应商 | `dsh-llm-pi-ai` + `openai-completions` | `deepseek-ai/DeepSeek-V4.1-Flash` | 3697 ms（宿主全链路） | 4105 ms，内容正确 | 宿主打印 reasoning | **UNKNOWN**（需可控端点，本轮禁开端口） |

说明：
- A 与 C 的耗时差主要来自宿主会话启动与工具调度，不构成性能对比结论；B 的数字是适配器层，不含宿主。
- C 的"异常 EOF"无法在本轮诱发：SiliconFlow 是真实端点，无法制造"finish 后无 `[DONE]`"或半截 JSON；按边界不开本地监听端口，故只记录为 UNKNOWN，不推断 PASS。
- 三条路线均未观察到重复副作用：C 的工具只执行一次（E6 输出唯一标记）。

## 4. 分层根因（相对原交付的增量）

| 层 | 缺陷 | 是否被 C 路线规避 | 证据 |
|---|---|---|---|
| 共享宿主 | 上下文窗口默认 1,000,000（pi-ai）/ 32,768（SF 适配器） | **未规避**，必须显式声明 | E2、文档默认值 |
| 共享宿主 | `resolveCallWithInfo` 对未声明 reasoning 的适配器抛 `UNSUPPORTED_REASONING_EFFORT` | 是：pi-ai 声明 `reasoningEfforts`，且实测可出 reasoning | E5 |
| SF 专用适配器 | 缺 `[DONE]` 视为失败并丢弃已收内容 | 不适用（C 走 pi-ai） | 原 E2/C2 |
| SF 专用适配器 | 工具参数 JSON 不校验 | 不适用；pi-ai 在分派前以 `MALFORMED_RESPONSE` 拒绝 | 文档"错误码" |
| billion-context | 重试白名单未含 `MALFORMED_RESPONSE` | 已由 bundle 覆盖（`llm-deepseek*` 行） | E9 |

结论：原补丁解决的是"专用适配器把协议完整性当业务完成性"的问题；换用 C 路线后，该缺陷不再暴露，但**窗口声明**与**重试策略**成为新的显式前置条件。

## 5. 现有上下文插件检查（billion-context）

| 项 | 观察 |
|---|---|
| 版本/来源 | `billion-context@0.1.216`，npm（MIT），作为 bundle 安装于 `desktop` profile |
| 启用方式 | `dsh.bundle.patch.yml` 插入 `bili-native` + `bili-compaction-gate`，并把 `compaction-basic.auto` 置 `false` |
| 与 preset 的关系 | 向 `preset-standard/ptc/minimal/cordis` 注入 `biliBasicCompactionPolicy` 门闩，防止官方压缩与自研压缩并行 |
| 第三方模型支持 | 与供应商解耦：按请求/运行时的 `contextWindow` 学习窗口，不按厂商硬编码（`/acp` 面板显示 `window=` 与 `maxOut=`） |
| 是否在本轮 C/A 生效 | **未生效**：`sf03-pi` 是无 bundle 的 headless profile，未安装 billion-context；窗口纯由 overlay 声明 |
| 风险 | 若生产 profile 使用 pi-ai 且未声明窗口，压缩阈值会按 1,000,000 计算，导致"永不压缩"直至硬上限报错 |

## 6. 建议

1. **主路线 C**：在 GUI「设置 → 模型 → 自定义供应商」用 OpenAI 协议接入 `https://api.siliconflow.cn/v1`，模型填 `deepseek-ai/DeepSeek-V4.1-Flash`，并**显式填上下文窗口 131072**（GUI 若无该字段，需在 profile 层补 `contextWindow`）。
2. **加固 B**：若继续使用 SF 专用适配器，应用原补丁（严格 DONE 默认 + opt-in EOF + 工具 JSON 校验 + 有界退出）；补丁与 C 路线不冲突，可作为回退路径。
3. **窗口治理**：任何路由都必须显式 `contextWindow`；建议在接入检查单里加一条"请求 `/models` 无窗口字段 → 手工声明"。
4. **压缩插件**：生产已由 billion-context 接管官方压缩；给 pi-ai 路由配窗口后，需在 GUI 用 `/acp` 确认 `window=` 与实际一致。
5. **TASK.md 乱码**：见 §8，需上游修复生成链路（疑似 taskctl 以 CRLF/GBK 重写导致 UTF-8 被二次解码）。

## 7. 预算

| 项 | 值 |
|---|---|
| 原交付 6 次实网 | ¥0.01296（上限价） |
| 本轮 A/C 宿主调用 | < ¥0.0005 |
| 累计 | ≈ ¥0.0135 / ¥1.00（1.4%） |
| 付费超限 | 无；预算门仍有效（原 E5） |

## 8. 偏差与待上游决策

- **TASK.md 乱码**（不擅自重写）：当前分支 `TASK.md` 2,899 个汉字中 44 个乱码字符，集中在第 19、20、60-65 行（禁止范围、P0/P1 优先级），形如 `鐢熶骇 profile...`（UTF-8 被按 GBK 解码）。建议上游用 UTF-8 重新生成并校验。
- **C 路线异常路径未验证**：需可控 SSE 端点（本地 mock），本轮边界禁开端口，故只报 UNKNOWN。
- 本轮未修改 TASK 状态、未追加 RECEIPT（ADDENDUM 未要求变更状态）；若上游要求新的 receipt/artifact SHA，请指明后再执行。

## 9. 验收对照（ADDENDUM-01 强制项）

| 项 | 结果 | 证据 |
|---|---|---|
| 自定义供应商可见性/包/版本/schema | PASS | E1、E3、E4 |
| 凭据引用不落密钥 | PASS | E4（只经 seam 解析） |
| 三路线同夹具对照 | PASS（A/C 宿主级，B 适配器级） | E5-E8 |
| 未覆盖原成果 | PASS | 本文件仅新增，原文件未改 |
| 上下文插件检查 | PASS | E9 |
| 预算累计 ≤ ¥1 | PASS | E11 |
| 生产未修改 | PASS | E2；宿主适配器 SHA 仍 `71C5380E…` |
| 异常 EOF/取消（C） | UNKNOWN | 无可控端点 |
| TASK.md 乱码 | 已报告未修复 | E10 |

## 10. 回滚

- 删除本文件与 `ADDENDUM-01-evidence.log` 即回到原交付状态。
- 隔离 profile：`Remove-Item -Recurse -Force <DSH_HOME>\profiles\sf03-pi`（仅测试产物）。
- 运行时 overlay 与探针文件：删除 `<WS>\addendum\`。

## 11. 固定 SHA 回读

见提交后的 `git log -1 --format=%H` 与 `git ls-remote` 结果；本补充提交位于 `task/AH-DSH-SF-03` 分支，未推送 main。
