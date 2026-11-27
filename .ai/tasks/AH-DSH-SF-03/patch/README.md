# SF-03 补丁包：SiliconFlow 适配器有界读取 / 工具参数校验 / EOF 兼容

目标包：`@siliconflow-official/dsh-llm-siliconflow@0.2.0-rc.3`（MIT）

## 内容

- `01-siliconflow-sse-bounds.patch`：对 `lib/types-IqSaZRz4.js` 的 9 个 hunk 补丁（LF 换行）。
- 本文件：应用、校验、回滚说明。

## 基线校验

应用前先确认目标是原版文件：

```
sha256 71C5380EB3DD9F1580986440DAD0AB222E8A5F20C80997F0DAFB7E8C19E056A7  lib/types-IqSaZRz4.js
```

`lib/index.js`（`DEAD4AE0…`）、`package.json`（`A3DF04A4…`）、`LICENSE`（`03AD8D0C…`）本补丁不改。

## 应用

在适配器包根目录（含 `lib/`）执行：

```
git apply --check 01-siliconflow-sse-bounds.patch
git apply         01-siliconflow-sse-bounds.patch
```

应用后 `lib/types-IqSaZRz4.js` 的 SHA256 应为
`BE2BB27416D1D9E5611D543F246DBB8EF0D3969DE1D5652029871CC7BCA98777`（53 277 B），与构建产物一致。

## 行为变化

1. 迭代器 `next()` / `return()` 有界：传输挂起或消费端中断都能在时限内退出，不再永久挂起。
2. 工具参数在 `block-end` 前校验为 JSON 对象，失败抛 `INVALID_TOOL_ARGUMENTS` 且不发 `block-end`。
3. 默认仍严格要求 `[DONE]`；配置 `tolerateMissingDone: true` 后允许 EOF 收尾，但仅限 `finish_reason=stop`，`length`/`error`/未完成工具调用仍判 `STREAM_CLOSED`。
4. `fetch` 首字节受 `streamIdleTimeoutMs + 1000` 约束。

配置示例（写入适配器配置，不要改默认值）：

```yaml
llm-siliconflow:
  tolerateMissingDone: true
```

## 回滚

```
copy /Y <baseline>\lib\types-IqSaZRz4.js <adapter>\lib\types-IqSaZRz4.js
```

校验 SHA256 回到 `71C5380E…` 后重启宿主。删除本目录亦可（补丁不落任何外部状态）。

## 验证

配套断言 `tests/sse.mjs`（14 条）与实网对照 `tests/real-api.mjs` 的完整输出见
`.ai/evidence/ah-dsh-sf-03-validation.log`。
