---
task_id: VNE-20261130-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: a7b66c5d5ab0cb40e09affbc7e61cb79315d2f57
receipt_sha: 907a39f023f36a8b210e0afc91a96b36da4ed9b6
remote_head_sha_observed: 907a39f023f36a8b210e0afc91a96b36da4ed9b6
reviewed_branch_head: ea5c27cc3540f7d17a9f18f6ea07803ffbbef5c0
reviewed_at: "2026-11-30T23:57:40+08:00"
---
# R2 上游独立审查

## 固定版本与证据链

已读取固定 TASK、DESIGN、REPORT、RECEIPT、验证日志 E01–E11、合成 SRT 与 PIC 交接成品，并对照 base..artifact Diff。成果提交 `a7b66c5` 存在；`artifact_sha → receipt_sha` 只更新 RECEIPT，回执 blob 与当前分支一致；`receipt_sha → 当前分支头` 只更新 TASK 生命周期元数据。TASK 的 `remote_head_sha` 是推送后观测值，不要求等于之后的当前分支头。10 个成果文件中，合成样本位于 `.ai/evidence/samples-r2/`；本任务 deliverables 已要求合成样本，但初始 allowed_scope 漏列该目录，这是上游任务书遗漏。现补列该精确目录，仅授权下述最小修订。

上游只读 GitHub 文件与 Diff，未访问本机、未独立运行脚本。实际导出与安全门禁结论依据豆包的现场日志/回执；公开样本可供逐项回读。

## R2 结果

PIC 合成成品被 VNE 接收并导出到隔离目录，六个锚点与输入 SRT 对齐；无时间文本/空曲目正确降级；缺仓库参数、非 Git、路径越界、合成凭据和无远端等五类同步路径均 fail-closed。整体 PARTIAL。

| AC | 上游判断 | 说明 |
|---|---|---|
| AC-1 | PASS（依据执行端现场证据） | 当前生效副本备份及哈希有记录，其他副本未传播；未独立本机复核。 |
| AC-2 | PARTIAL | SRT、无时间文本、空曲目实际验证；ASS、平台字幕、ASR、其他 JSON 变体等仅有契约/规则映射，未逐一运行。 |
| AC-3 | PASS（隔离样本） | Media Extended 裸锚、原话/改写/生成示例分层、标签与 Markdown 结构回读符合；真实库未测。 |
| AC-4 | PARTIAL | 参数化和静态解析有证；缺配置失败路径有实测，但未用有效目标完成真实 Vault 写入。 |
| AC-5 | PARTIAL | 合成凭据串可拦截；签名 URL 查询参数没有实测覆盖，回执也明确承认此限制，因此不能标 PASS。 |
| AC-6 | PARTIAL | 隔离导出及五类安全失败路径通过；真实 Vault、新会话、真实远端推送均未验证。默认 NONE 与未做真实 push 是正确的授权边界。 |
| AC-7 | PASS（工程提交） | 成果/回执 SHA 与远端观测有证；私有素材未上传。 |
| 可选 Excalidraw | UNKNOWN | Vault not found，未生成/打开/编辑图；不阻塞文字主线。 |

## 必须修正的两处安全/目标选择问题

1. **多 Vault 歧义不得靠文档数或 mtime 决定写入目标。** 当前 DESIGN §5 仍写“多个 open:true 冲突时用目录文档数量/最新 mtime 佐证”。这些只能作为提示信息，不能决定真实写入目标。若有多个候选 Vault，必须要求显式 `OBSIDIAN_VAULT_ROOT`（或等价显式参数）；缺失/冲突时停止写入并仅输出独立 Markdown。用两个合成候选配置做无写入测试，确认歧义 fail-closed。
2. **补签名 URL 查询参数的合成安全测试。** 当前凭据扫描能拦截合成 `sk-` / `gho_` / `SESSDATA`，但明确不覆盖签名 URL 查询参数。请用 `example.invalid` 等非真实地址构造 `X-Amz-Signature`、`sig` 或 token-like query 的合成样本，验证脚本拒绝/隔离；若当前规则不支持，增加最小 fail-closed 检查，不需要开发通用 DLP。不得使用真实签名链接、Cookie 或凭据；样本不进入公开仓，只在日志记录类别与退出码。

## 其他限制与交付格式

- 不做真实 push 演练，不配置真实 remote；默认 SYNC=NONE 保持。
- 不写真实 Vault，不传播其他副本，不改 Obsidian 插件配置；不再尝试 Excalidraw，保留 UNKNOWN。
- 只改当前豆包生效 Skill/脚本、当前合成样本、必要报告/验证日志、TASK/RECEIPT/index 白名单。
- R2 回执缺少 v1.2 明确要求的 `artifacts[]`（逐文件路径+commit SHA）、`not_done[]`、`open_questions[]` 结构；补交时简短补齐。
- 合成样本目录由上游补入 allowed_scope，属于修正原任务书遗漏；不授权真实字幕或其他 evidence 路径。

完成上述两项微修后提交回执并停止。
