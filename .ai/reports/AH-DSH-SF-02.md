# AH-DSH-SF-02 · SiliconFlow 适配器长任务可靠性专项诊断

- task_id: `AH-DSH-SF-02`
- 基线: `534a9a024360ebd6c9bf5dc6e8651ca65d46270c`
- 执行端: DSH `0.1.5-rc.1`（原生 DeepSeek 通道承担诊断、编排、分析与交付；SiliconFlow 仅为被测对象）
- 被测: `@siliconflow-official/dsh-llm-siliconflow@0.2.0-rc.3`（MIT，已安装）
- 结论: **PARTIAL**（协议层与运行期行为已实测；真实双通道对照受隔离约束阻塞）

## 1. 结论摘要

| 层 | 判断 | 依据 |
|---|---|---|
| 流式协议解析（SSE 分帧、UTF-8、工具分片、usage） | 稳健 | 20 个合成夹具全部符合设计 |
| 结束判据（缺 `[DONE]`） | **设计性数据丢失** | 已见 finish 仍抛 `STREAM_CLOSED`，整轮作废、已发送文本不回滚 |
| 工具参数校验 | **缺失** | 非法 JSON 原样进入 `tool-call.arguments`，交下游执行器兜底 |
| 推理档位 | **能力未声明** | 任何显式 reasoningEffort 被核心以 `UNSUPPORTED_REASONING_EFFORT` 拒绝（B2 根因） |
| 逐模型窗口 | **统一回退** | listing 无窗口字段时全部落到 `defaultContextWindow`（现为 131072） |
| 空响应 | 被识别为错误 | `EMPTY_RESPONSE` 以 error finish 结束（B5 现象的另一面） |
| 超时/取消看门狗 | 依赖传输层配合 | 看门狗只 abort 信号、不 race 读操作；传输不响应信号时无限挂起 |
| 长任务 10/30/50 轮 | 适配器层通过 | 50 轮零失败，但为离线夹具，非真机模型 |

一句话根因：**适配器把「协议完整性」当成「业务完成性」的唯一判据**——既没有把 `finish_reason` 视为可用结束证据，也没有对模型能力（窗口、推理档、工具参数）做逐模型声明，导致少数非标准响应直接升级为整轮失败，并在长任务里放大成不可恢复的中断。

## 2. AC-01 固定版本与调用链审计

实测身份（证据 E2）：

```
package : @siliconflow-official/dsh-llm-siliconflow@0.2.0-rc.3
license : MIT
entry   : lib/index.js  DEAD4AE0C69E0C0AED2881D71C65E7599EA07D1E721A559792EF9F123895E3C6
bundle  : lib/types-IqSaZRz4.js 50868 B  71C5380EB3DD9F1580986440DAD0AB222E8A5F20C80997F0DAFB7E8C19E056A7
manifest: package.json 2827 B  A3DF04A4DC358AEA0D7E8F52A5BE98465B1C56A64803D9B0F59D6EEE1CBFB1B6
peers   : dsh-llm / credentials / settings / timeout 均为 0.1.5-rc.1，cordis 4.0.2
```

实际调用链（行号为 `lib/types-IqSaZRz4.js`）：

1. 核心校验：`dsh-llm/lib/types/index.js:683-706 resolveCallWithInfo` —— 依据 `info.reasoning` 与 `info.context` 做参数裁决，缺能力即抛 `UNSUPPORTED_REASONING_EFFORT`。
2. 适配器取配置：`:900 stream(options)` → `config.options()` → 连接事实（baseURL、窗口、maxTokens、idle timeout）。
3. 发请求：`:958 fetch(/chat/completions)`，`stream:true`、`stream_options.include_usage:true`。
4. 分帧：`:452 parseSse` —— 用 `eventsource-parser` 解析，仅 `data: [DONE]` 正常返回，否则 `:455` 抛 `STREAM_CLOSED`。
5. 翻译：`:526 translate` —— 文本/推理/工具块按 index 聚合，finish 与 usage 延迟到 `[DONE]` 才发出（`:551`），同样以 `STREAM_CLOSED` 收尾（`:643`）。
6. 窗口来自 `:896` `entry?.contextWindow ?? connection.defaultContextWindow`。

**证据边界**：npm 包只发布编译产物（`lib/*.js`、`lib/types/*.d.ts`），无 TS 源、无 sourcemap、无测试夹具；因此本报告所有结论都建立在「实际加载的 JS + 行为夹具」上，不对未发布的源码结构做断言。

## 3. AC-02 SSE 合成夹具

夹具 `fixtures/sse-test.mjs` 直接驱动已安装适配器，`fetch` 用本地构造的字节流替换，无网络、无依赖。逐例结果（证据 E3）：

| 用例 | 行为 | 判定 |
|---|---|---|
| C1 正常 stop + usage | 文本块 + finish.stop + usage | 符合 |
| C2 finish 后无 `[DONE]` | **抛 STREAM_CLOSED，blocks 为空** | 数据丢失 |
| C3 JSON 中途截断 | STREAM_CLOSED，部分文本不回滚 | 安全但丢结果 |
| C4 工具参数跨 chunk 分片 | 拼接完整，`{"text":"ok"}` | 符合 |
| C5 两个 tool index | 两块独立 id/name/args | 符合 |
| C6 工具参数非法 JSON | **原样输出 `{not json`**，不校验 | 缺陷 |
| C7 仅 reasoning | reasoning 块，finish.stop | 符合 |
| C8 空内容 stop | finish=error `EMPTY_RESPONSE` | 符合（错误可见） |
| C9 无 usage | 正常结束，usage 缺失 | 可接受 |
| C10 finish=length | `max-tokens` | 符合 |
| C11 finish=content_filter | finish=error `CONTENT_FILTER` | 符合 |
| C12 429 | `RATE_LIMIT`，带 provider message | 符合 |
| C13 500 | `SERVER` | 符合 |
| C14 UTF-8 每 3 字节切分 | 中文完整 | 符合 |
| C15 finish 后独立 usage 块 | 正确扣除 cacheRead | 符合 |
| C16 空闲无数据 | **不触发超时，挂起** | 缺陷（见 §7） |
| C17 消费者提前 break | 无错误，静默停止 | 可接受 |
| C18 调用方 abort（开流） | **不返回，挂起** | 缺陷（同上） |
| C19 同 C16 但传输响应 abort | `TIMEOUT`「idle timeout after 300ms」 | 映射正确 |
| C20 同 C18 但传输响应 abort | `ABORTED`「aborted by caller」 | 映射正确 |

结论：分帧与翻译层质量高；风险集中在**结束判据过严**（C2/C3）与**看门狗对被读方不设防**（C16/C18）。

## 4. AC-03 逐模型上下文与输出预算

静态事实：

- `readListing`（`:205-227`）只认 `context_window` / `context_length` 与 `max_output_tokens` / `max_tokens`；listing 行缺这些字段时该模型不带窗口。
- `resolveModel`（`:896`）与 `modelInfo` 因此回退到 `connection.defaultContextWindow`、`connection.maxTokens`。
- 生产 profile 现配置 `defaultContextWindow: 131072`、`maxTokens: 8192`（`profiles/desktop/cordis.patch.yml:166-170`）。

推断与边界：SiliconFlow 的 `/v1/models` 在此前的实测中只返回 `id/object/created/owned_by`（AH-DSH-SF-01 观测），本次无法在不使用密钥的前提下复核字段集，因此「所有动态发现模型共用 131072」属**静态可证、线上未复核**。

风险：131072 是客户端估算。对真实窗口 32k/64k 的模型，超窗请求会由服务端返回错误（可接受），但压缩阈值与「上下文剩余」提示会系统性偏乐观，长任务里表现为**压缩过晚**、随后整轮失败。

## 5. AC-04 原生 DeepSeek 与 SiliconFlow 同任务对照

**BLOCKED**，未执行任何付费调用。原因与门禁计划：

1. 生产 `desktop` profile 属 forbidden_scope，不能在其中跑测试会话。
2. 唯一可用的隔离 profile `sf-test` 只剩 `node_modules`、无 `package.json`，`dsh` 判定不存在；重建它需要安装插件包 = 违反「不安装依赖」。
3. 凭据存于 `.credentials.yaml` 的加密 payload（`kind/payload` 结构），无法在不经宿主解密的前提下取得；读取或复制整份凭据配置亦被禁止。

预算计划（待 owner 批准后执行，预计 < ¥0.5）：

| 项 | 设定 |
|---|---|
| 任务 | 合成三步骤：读文件 → 计算 → 写隔离目录；固定 2 个工具 |
| 轮次 | 每通道 1 次，先 10 轮，通过后再 30 轮 |
| 模型 | SF: `Qwen/Qwen2.5-7B-Instruct`；原生: 会话默认 flash |
| 硬上限 | 每通道 ≤ 60 次请求、≤ 200k input tokens、≤ 20k output tokens |
| 停机 | 触顶或单轮 > 120 s 即停并记录 |
| 指标 | 成功率、实际轮数、首 token、总耗时、失败阶段、HTTP 码、usage、重试次数 |

## 6. AC-05 10/30/50 轮工具调用

适配器层离线夹具（证据 E4）：

```
L10  rounds=10  ok=10  failures=0  uniqueEffects=10
L30  rounds=30  ok=30  failures=0  uniqueEffects=30
L50  rounds=50  ok=50  failures=0  uniqueEffects=50
```

每轮请求包含唯一 `tool_call.id`，断言 id/name/arguments 与当轮一致，且块索引每轮从 0 重开（无状态泄漏）。**PARTIAL**：这是传输层可靠性，不是真机模型的长任务能力；真机部分被 §5 的门禁阻塞。

## 7. AC-06 故障注入与检查点恢复

故障注入（F1/F2）：

```
F1  第 7 轮流截断 → STREAM_CLOSED，前 6 轮机具副作用，第 7 轮未产出 tool-call 块
F2  缺 [DONE] → STREAM_CLOSED，已发出 1 个 text-delta（对上层是「有部分输出但整轮失败」）
```

F1 表明截断不会执行半成品工具调用——这是正确的安全取向；F2 表明失败发生在内容已流出之后，若上层重试会产生**重复文本**，需按键去重或整轮丢弃。

检查点恢复（CKR）：以 `base + step` 的 SHA-256 派生副作用 id，写入 `ledger.json`；在第 4 步模拟崩溃，重启后从第 5 步继续：

```
crashedAt=4  stepsAfterResume=6  uniqueEffects=6  duplicates=0  replayNoop=true
```

结论：**按副作用 id 幂等 + 只认已落盘状态**即可安全续跑；DSH 侧已有 session resume（`--resume <session>`）与 AI-Hub 的 TASK/RECEIPT 作为上层检查点，无需新增调度系统。

## 8. AC-07 超时、重试、取消与预算门禁

- 看门狗实现（`dsh-timeout/lib/index.js:85-125`）：`next(iterator)` 只 `arm()` 一个定时器，到点 `abort(signal)`；它**不 race** `iterator.next()`。因此能否解脱完全取决于被读流是否响应 signal。
- C19/C20 证明：传输响应 abort 时语义正确（`TIMEOUT` / `ABORTED`）。
- C16/C18 证明：传输不响应时无限挂起——真实网络下 native fetch 通常响应，但代理/中间层、被包装的 stream 或半开连接不保证。
- 重试：适配器暴露 `providerRetryPolicy`，429 带 `retryAfter`，5xx 归 `SERVER`；核心按 policy 重试，重试是**整轮**重发，故必须与「已流出内容」去重（见 §7 F2）。
- 预算门禁（BGT）：硬上限 `maxCalls=50 / 5000 in / 1000 out`，第 50 次后抛 `BUDGET_EXCEEDED`，不再发起请求——可作为长任务的外层熔断。

## 9. AC-08 最小修复建议（未实施）

按影响/成本排序，均只涉及适配器发布产物或配置，不改宿主：

**P1 结束判据分级**（修 C2/F2）

```js
// parseSse: 记录是否见过 finish_reason；EOF 时区分两种结局
if (sawFinish && finish?.kind === 'stop' && !hasPendingToolCalls) {
  onComment?.('eof-after-finish');      // 交上层决定是否宽容
  return;                                // 或抛 COMPLETION_UNSENTINELED（可配置）
}
throw new LlmError('SSE stream ended without [DONE]', 'STREAM_CLOSED');
```

默认仍严格，新增配置 `tolerateMissingDone: false`；对已流出文本的失败，上层按 turnId 去重后重试。

**P2 工具参数校验**（修 C6）：`closeBlock` 前 `JSON.parse(arguments)`，失败则产出 `tool-call` 但标记 `invalid: true`，由执行器拒执并回喂错误，避免把非法 JSON 当合法调用。

**P3 声明推理能力**（修 B2）：在 `modelInfo` 中按模型映射 `reasoning: { efforts: [...] }`，对支持的模型翻译成 `enable_thinking`/`thinking_budget`；对不支持者显式声明 `efforts: []`，让核心给出「该模型不支持档位」而不是笼统拒绝。

**P4 逐模型窗口**：优先用 listing 的 `context_length`；缺失时不再静默套用全局值，而是在模型元数据上标 `contextWindowSource: 'default'`，压缩阈值按保守值（如 32k）计算，并在 UI 提示「窗口未核实」。

**P5 看门狗自救**：`next()` 改为 `Promise.race([iterator.next(), abortRejection(signal)])`，使超时不依赖传输层配合。

兼容性：rc.3 已带双 era 垫片（`dsh-era.js`），上述改动不触及 peer 接口，可在 `0.2.0-rc.4` 发布；回归用本报告 20 个夹具 + 长跑夹具；回滚为降级到 rc.3（配置不变）。

## 10. AC-09 边界与状态比对

- 未安装包、未创建/编辑 profile、未读取或输出任何凭据值、未向付费通道发请求。
- 生产状态（证据 E5，mtime 均早于本任务开始 05:02）：

```
AGENTS.md          16971 B  2542122AD8DBA7D2F2D132BCA1970E4A1E9D0398EADDAAE1DFC7817CD78A42FF
package.json        2150 B  80EEEBA2AA98D6B07C51F41697930C4EF612D4E77FB5D5B17723C4CD9498101B
cordis.patch.yml    5103 B  969C4C8E4E208B09858E0EE4B2AE453DFB19275974165E337A2EED4733E665DB
skills: user 14 / platform 35
main: 0c803610e3194ab359fa7877750206950064fba0（未动）
```

## 11. 未完成与待上游决策

1. AC-04 需 owner 批准预算计划并给出可用的隔离 profile 或授权的新凭据引用方式。
2. AC-03 的线上字段集需一次带认证的 `/v1/models` 只读抓取（≤1 次请求）来关闭「窗口统一回退」的推断。
3. `tolerateMissingDone` 是否默认开启，以及失败重试的去重键（turnId vs content hash），需上游拍板。

## 12. 改动清单

| 路径 | 动作 | 说明 |
|---|---|---|
| `.ai/reports/AH-DSH-SF-02.md` | create | 本报告 |
| `.ai/evidence/ah-dsh-sf-02-validation.log` | create | E1–E6 原始输出 |
| `.ai/tasks/AH-DSH-SF-02/RECEIPT.md` | create | 回执 |
| `.ai/tasks/AH-DSH-SF-02/TASK.md` | update | 状态机（claim/start/submit） |
| `.ai/tasks/index.json` | update | 索引同步 |
