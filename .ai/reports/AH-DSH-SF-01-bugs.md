---
task_id: AH-DSH-SF-01-bugs
issuer: chatgpt
executor: dsh
status: SUBMITTED
result: PARTIAL
branch: task/AH-DSH-SF-01
report_date: 2026-11-28
base_task: AH-DSH-SF-01
---

# AH-DSH-SF-01 缺陷附录：SiliconFlow 适配器实测问题

本文件是 `AH-DSH-SF-01` 的缺陷附录，只记录实测现象、根因定位、已做的本地修复与影响面；不修改上游插件代码，补丁以配置层为主。

## 环境

| 项 | 值 |
|---|---|
| DSH | 0.1.5-rc.1 |
| 插件 | `@siliconflow-official/dsh-llm-siliconflow` 0.2.0-rc.3 |
| profile | `desktop`（Electron 独占，CLI 不可写） |
| Node / PS | 24.20.0 / Windows PowerShell 5.1.26100 |
| 凭据 | `SILICONFLOW_API_KEY` 已写入 profile credentials（不回显） |

## B1 上下文窗口默认值过小（已修复）

- 现象：GUI 发起对话报
  `outbound body measures ~38,350 TEXT tokens ... vs the model window 32,768`。
- 根因：适配器对动态发现（`GET /models?sub_type=chat`）返回的模型统一沿用 `defaultContextWindow: 32768`，而真实模型窗口远大于此（如 128K/131K）。
- 修复：`profiles/desktop/cordis.patch.yml` 的 `llm-siliconflow.config` 追加
  `defaultContextWindow: 131072`、`maxTokens: 8192`；备份 `backup/20261128-033527-cordis.patch.yml.bak`。
- 验证：重启后同一会话对话成功（用户侧确认）；静态目录 13 个模型、API 发现 60 个模型。
- 建议上游：把“窗口未知”的默认值提高，或按模型名/`max_tokens` 能力推断，而不是固定 32768。

## B2 不支持 reasoningEffort（未修复，配置规避）

- 现象：对非推理模型显式传入 `reasoningEffort` 时返回 `UNSUPPORTED_REASONING_EFFORT`。
- 根因：适配器未实现 reasoning 参数映射，直接拒绝；DSH 默认模型 `deepseek-official/deepseek-flash` 带 `reasoningEffort: high`，切到 SiliconFlow 后若沿用同名参数会失败。
- 规避：SiliconFlow 侧不要设置 reasoningEffort；会话级模型选择时保持默认。
- 建议上游：忽略未知 reasoning 参数或映射到 `enable_thinking` 一类开关。

## B3 流式响应缺 `[DONE]` 被判异常（未修复）

- 现象：部分模型/网关的 SSE 流结束时不发 `data: [DONE]`，适配器抛 `STREAM_CLOSED` 并中断本轮。
- 影响：响应已产生的文本可能丢失，界面表现为“没有内容”。
- 规避：重试一次；或改用非流式路径观察。
- 建议上游：以 `finish_reason` 或连接正常关闭作为结束条件之一，`[DONE]` 仅作可选信号。

## B4 账户/用量接口不可用（未修复）

- 现象：`GET /v1/user/info` 返回 410，`/v1/user/balance`、`/v1/user/usage` 返回 404。
- 影响：AC-15（账户/用量展示）只能记 PARTIAL；不影响对话主链路。
- 建议上游：按接口实际可用性降级展示，而不是当作错误。

## B5 空内容回复（观察 1 次，未复现）

- 现象：一次正常请求返回空 assistant 内容（界面显示无正文）。
- 可能原因：B3 的流提前关闭；或仅返回 reasoning/tool_calls 而无 text；或网关侧空 delta。
- 处置：记录为待复现；不据此判定插件失败。
- 建议上游：空 text 且有 reasoning/工具调用时明确标注类型，避免界面空白。

## 修复状态汇总

| 编号 | 问题 | 状态 | 处理 |
|---|---|---|---|
| B1 | 默认窗口 32768 过小 | 已修复 | 配置 131072/8192，重启验证通过 |
| B2 | reasoningEffort 不支持 | 未修复 | 规避：不传该参数 |
| B3 | 缺 `[DONE]` 抛 STREAM_CLOSED | 未修复 | 规避：重试；待上游 |
| B4 | 账户/用量接口 410/404 | 未修复 | 记 PARTIAL，不影响主链路 |
| B5 | 空内容回复 | 待复现 | 记录现象 |

## 脱敏与回滚

- 本文件不含密钥、账号、Cookie、私人绝对路径与原始日志。
- 回滚：删除本文件即可；B1 回滚为删除 `cordis.patch.yml` 中 `llm-siliconflow.config` 的两行并重启。
