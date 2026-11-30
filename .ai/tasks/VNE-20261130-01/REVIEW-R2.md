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


## 用户追加：Obsidian / Excalidraw 实际能力自查（与本轮微修合并）

用户怀疑豆包尚未打通 Obsidian Excalidraw 的 Skill/工具链，明确要求自查。本节仅覆盖此前“不再尝试 Excalidraw”的限制：允许一次有界诊断及条件满足时的一次最小隔离绘图验证；原两项安全修订仍有效。无需新任务，不改 PIC 本体、不扩大正式库写入或同步授权。

已知证据：R2 E10 的 T4 缺环境变量返回 2，T5 CLI 返回 Vault not found，未生成可编辑图；不能据此判定 Excalidraw 插件/Skill 缺失。旧 Skills Registry 固定快照 b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82 中可见 obsidian-markdown、obsidian-bases、json-canvas、video-note-exporter 等，未见独立 Excalidraw Skill；快照不是当前能力证明，json-canvas 也不等于 Excalidraw。现有 VNE 的 scripts/diagram.mjs 已有绘图入口，优先复用。

### 自查顺序（一次有界执行）
1. 在豆包实际生效的 Skill/工具清单及既有 Registry 中定向检查 Obsidian、Excalidraw、diagram、Canvas 能力；记录是否实际加载、版本及可调用入口，区分普通 Markdown、JSON Canvas、Excalidraw 可编辑绘图。不全盘扫描，不上传私有 Skill 源码。
2. 只读检查当前 Obsidian 版本、现有 CLI/桥接程序的实际入口及其支持的命令、现有 Excalidraw 插件 manifest 版本与启用状态（只读必要元数据）；确认是插件未启用、工具不可调用、Skill 未加载、还是隔离 Vault 未注册。不要猜 CLI 命令、不要把安装插件等同于 Agent 已可调用。
3. 阅读当前 diagram.mjs 的输入约定及实际调用方式，确认 OBSIDIAN_CLI、OBSIDIAN_VAULT_ROOT 的配置是否在本进程生效，Vault 名称/ID/路径参数是否符合该 CLI 版本实际接口。通过无写入的查询或帮助检查显式隔离目标是否可识别。不得用正式 Vault 作为写入探针，不按 mtime/文件数量选目标；保留原安全修订要求。
4. 若已有可用的隔离 Vault、已启用的插件及现有绘图入口，则用同一 R2 合成样本建立 3–4 个文本节点与关系箭头，验证实际生成的原生可编辑 Excalidraw 文件、Obsidian 中实际打开及修改一个文本节点后回读。若现有入口支持直接输出原生文件，可复用该方式，仍须区分文件生成与宿主打开编辑。允许在明确隔离目录做本轮可逆测试、修正 VNE 调用参数/环境变量解析等低风险局部问题，先备份；不改真实 Vault、插件配置、系统环境、权限或其他 Skill。若须安装/启用新插件、注册新 Vault 或重新启动用户应用才能继续，仅报告最短必要用户操作；不为测试强制改配置，不开发新工具或安装新依赖，不重复试错。
5. 输出一张四层诊断表：Skill/工具加载、CLI/宿主连通、Vault 目标识别、原生图生成与打开编辑；逐项 PASS/PARTIAL/FAIL/BLOCKED/UNKNOWN、实际命令/退出码/脱敏证据、根因或未证假设。若独立 Excalidraw Skill 确实缺失，先说明现有 diagram.mjs 能否覆盖需求、是否需要额外 Skill；不自行新增第二套绘图系统。原生图不可用时保留 Markdown/Mermaid 回退，不阻塞 PIC/VNE 文字主线验收。

只在 VNE 本任务允许路径的 REPORT/validation log/RECEIPT 增补诊断，必要时在本任务隔离样本中保存虚构图；同步仍 NONE（工程回执 CHECKPOINT）。已有 R2/R3 核心修订优先，不要求重新执行 PIC 或其全部 AC。当前合成样本、真实库未写入、新会话未验证等边界保持如实记录。完成一次诊断和条件式最小验证即停。
