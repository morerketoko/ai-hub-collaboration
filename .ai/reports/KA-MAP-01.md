# KA-MAP-01 执行报告 · 知识库维护视图与插件资产盘点（候选）

- 任务：`KA-MAP-01`（issuer: chatgpt / executor: doubao）
- 结果：**PARTIAL** —— 只读盘点、最小候选、合成验证、私有分支推送均完成；真实元数据按任务书要求留在本机，未上收私有仓，接入每日导出待专项评审。
- 基线：私有 Knowledge Atlas `b005f0fd3b3ea6deebb3db0ee0e94ad0647b6121`（KH-AUTO-01 快照，未改动 `main` 与快照）
- 公开仓只含：代码说明、脱敏工程结论、合成样例与验证日志；不含私人索引、真实插件清单、真实计数、本机路径。

## 1. 交付物

| 交付物 | 落点 | 状态 |
|---|---|---|
| 只读维护视图候选（代码 + schema + 合成样例 + 验证脚本 + 范围说明） | 私有 `knowledge-atlas` 分支 `task/KA-MAP-01` | 已推送并回读 |
| 真实盘点结果（vault-overview / knowledge-links / obsidian-environment） | 本机 local-only 目录 | 已生成、已验收，未入库 |
| 执行回执 | `.ai/tasks/KA-MAP-01/RECEIPT.md` | 本提交 |
| 本报告 | `.ai/reports/KA-MAP-01.md` | 本提交 |
| 验证日志（脱敏） | `.ai/evidence/ka-map-01-validation.log` | 本提交 |

私有分支文件清单（全部为工程资产，无真实数据）：

```
scripts/atlas_map.py                 # 三个派生索引的生成器（复用 atlas_sync 的清单/解析/ID 规则）
scripts/verify_map.py                # 派生索引独立验收（fail-closed）
schemas/vault-overview.schema.json
schemas/knowledge-links.schema.json
schemas/obsidian-environment.schema.json
docs/KA-MAP-01-candidate-scope.md    # 范围、字段白名单、接入步骤、回滚
tests/test_atlas_map.py              # 合成环境端到端验证（47 项）
tests/fixtures/mini-vault/           # 虚构库（含伪造 data.json 验证不外泄）
```

## 2. 复用了什么（不重复建设）

| 既有能力 | 复用方式 |
|---|---|
| `scripts/atlas_sync.py` | 直接 import：`GROUPS` / `CANDIDATE_GROUPS` 白名单、`FORBIDDEN_DIR_HINTS`、`SECRET_PATTERNS`、frontmatter 解析、稳定 ID、原子写 |
| `manifests/export-manifest.json` | 导出计数与逐文件 `source_sha256` 的唯一来源 |
| `garden/jsonl/*.jsonl`、`notes/videos.jsonl`、`notes/permanent.jsonl` | 关联索引的全部对象来源，不重新解析整库正文 |
| `indexes/index.json` | 入口与计数基线，用于一致性比对 |
| `scripts/verify_export.py` | 保持原语义不变，与本任务新增校验串联而非替代 |
| Skills | `obsidian-markdown`（frontmatter/wikilink/embed 语义确认）、`github-checkpoint-sync`（执行留证与检查点口径）、`obsidian-bases` 未使用（本任务不产出 `.base`） |

未新增第二套导出系统、未新增定时器、未改写既有导出逻辑。

## 3. 三个索引（字段口径）

### `indexes/vault-overview.json`
- 全库：Markdown 总数、图片/视频/音频/文档/其它计数、体积档位、顶层条目数、根目录散装文件计数。
- 类别：`approved-tree`（与既有白名单对应的两个父目录）+ `aggregate-only`（`diary` / `book-library` / `media-attachments` / `web-clips` / `plugin-project` / `system-meta` / `trash` / `other-unclassified`）。
- 聚合类别**只有计数与日期**：不输出目录名、文件名、标题、标签、链接；`last_modified_date` 只到日。
- `index_coverage`：每组源端 Markdown（按其真实 `*.md` 非递归 glob 口径）、实际导出数、`coverage_ratio`、`known_gaps`。
- 结论（脱敏）：全库 Markdown 与附件规模均在同一量级内，最大的聚合类别为书库与网络剪辑/附件类；导出覆盖集中在视频笔记与 Knowledge Garden 的 7 个既有子范围，父目录内其余 Markdown 未进入任何白名单。

### `indexes/knowledge-links.json`
- 仅覆盖已批准导出对象；字段白名单：`id` / `kind` / `title` / `export_path`（正斜杠相对路径）/ `tags` / `date` / `outbound{resolved[], unresolved_count, external_count, embed_count}` / `inbound_count` / `orphan` / `provenance`。
- 解析只在已批准对象之间进行（标题、导出路径、文件名三类键）；未解析/未授权目标**只计数**；`![[..]]` 嵌入单列 `embed_count`，不重复算 wiki 链接。
- `orphan` 仅作维护参考；`provenance` 无证据一律 `unknown`（当前仅带 `generatedBy` 的复盘标 `ai-derived`，其余未猜）。
- 结论（脱敏）：对象数与既有导出计数一致；未解析链接占比约四分之一，主要指向未批准对象；孤立对象占比不高，不构成错误。

### `indexes/obsidian-environment.json`
- `host`：应用版本（取自可执行文件版本信息）、`runtime_family`、Electron / Chromium / Node（从可执行文件内的真实版本串提取，取不到即 `null`）、OS/架构、社区插件启用模式。
- `community_plugins`：`id` / `name` / `version` / `minAppVersion` / `author` / `isDesktopOnly` / `enabled` / `status` / `has_repo_field` / 截断 `purpose`。
- `status` 明确区分 `installed_enabled` / `installed_disabled` / `enabled_missing_dir` / `manifest_missing` / `*_version_unknown`。
- `core_plugins` 启用/禁用清单；`themes` 名称+版本+当前主题；`css_snippets` 仅计数。
- 明确排除：`data.json` 与任何插件设置、插件代码、workspace/cache/索引状态、API key/Cookie/会话/账号、个人绝对路径、vault 注册表路径、插件仓库 URL 与查询参数。
- 结论（脱敏）：宿主版本与 Electron/Chromium 均实读成功（数值不写入公开回执）；已安装插件清单与启用清单一致，无缺 manifest、无启用但缺目录、无版本未知；无异常项需修复建议。

## 4. 隐私与安全

1. 生成器写出前 fail-closed 自检：敏感键名、绝对路径样式、vault 路径字面量、凭据正则、未授权目录名，命中即拒绝写并退出 3。
2. 独立校验器二次复核：`content_hash` 可复算（防手改）、结构版本、无绝对路径/敏感键/凭据样式/未授权目录名、关联对象必须属于已批准集合且导出副本真实存在、未解析链接不得带目标名、总览计数与 `index.json`/清单一致、插件状态与计数自洽。
3. 真实盘点结果写到本机 local-only 目录，仓库内只有代码、schema、合成样例与脱敏结论。
4. 未触碰：`E:\ob` 任何文件、插件配置、Knowledge Garden 调度、`main`、快照分支、仓库可见性、定时任务。

## 5. 验证

- 合成环境：`tests/test_atlas_map.py` 47/47 通过，覆盖默认范围不变、四种插件状态、`data.json` 不外泄、未授权目录/链接名不外泄、无变化不重写、插件版本变化触发更新、候选默认关闭、独立验收 PASS。
- 真实环境：生成器 exit 0；`verify_map` PASS（failures/warnings 均空）；`verify_export` PASS（failures/warnings 均空）；单次生成约 2s。
- 未验证（标 UNKNOWN）：非快进推送、precheck 命中真实凭据、history-scan 拦截等失败分支，本轮未构造样例。

## 6. 已知缺口（未擅自扩大范围）

1. `01 盒子` 下除 `视频笔记` 外的 Markdown 不在任何白名单内；既有候选组 `01 盒子` + `*.md` 是**非递归** glob，位于子目录的带 `permanent-note` 标签笔记不会被选中。视图如实反映该缺口，未修改候选口径。
2. `Knowledge Garden` 内有少量 Markdown 不属于 7 个导出子目录（模板/配置类），未导出。
3. `videos` 组源端比导出多 1 项，为既有明确排除的配置桩（`gemini-scribe/project`），属预期。

## 7. 评审通过后的接入（不新建第二套系统，不新增定时器）

在既有每日导出脚本中按顺序追加两步，沿用同一调度：

```
python scripts/atlas_sync.py     # 既有
python scripts/atlas_map.py      # 新增：派生索引（内容不变自动跳过写盘）
python scripts/verify_export.py  # 既有（必须 PASS）
python scripts/verify_map.py     # 新增（非 0 即中止提交）
```

- 只在两个校验都 PASS 时提交，提交信息 `atlas(<task-id>): <一句话>`。
- 真实元数据上收私有仓前需专项评审确认字段与类别范围；`aggregate-only` 永久保持抽象标签。
- 首次接入须在 KH-AUTO-01 最终验收之后，以届时实际批准的快照为基线。

## 8. 回滚

删除三个派生索引文件并去掉流程中的一行 `atlas_map.py` 调用即可；无数据面改动、无快照改动、无调度改动。

## 9. 待上游决策

1. 是否批准把 `vault-overview` / `knowledge-links` 的真实版本（含类别计数）上收私有仓，以及上收的字段粒度（是否保留 `title`/`tags`）。
2. 是否修订 `permanent` 候选口径为递归 glob（属扩大范围，本轮未做）。
3. 是否把 `orphan` / 未解析链接计数纳入日常巡检阈值（本轮只提供指标，不设告警）。

## 10. R1 接入（专项批准执行，2026-11-29）

### 10.1 私有候选分支发布真实维护视图

- 从既有候选分支并入当前批准运行快照（无冲突；不合并 main，不改快照语义），生成三项真实索引 `indexes/vault-overview.json`、`indexes/knowledge-links.json`、`indexes/obsidian-environment.json`，并在全局入口 `indexes/index.json` 登记三项入口。
- 固定提交：候选分支 `0f57d1f596dedd2f07357f26e959823b06c93f07`（4 提交，含合并提交与夹具修正）；索引生成时间 2026-11-29T03:17+08:00。
- 验收：`verify_map` PASS（failures=[]、warnings=[]）、`verify_export` PASS；`precheck` PASS、`history-scan` PASS（4 提交）、push 后 `ls-remote` 回读一致；仓 private=true，fetch 与 push 各恰好 1 条 URL 且等于批准地址。
- 索引规模（数量口径，明细只在 private）：库结构 4667 Markdown / 2577 图片 / 121 文档 / 17 音频 / 2 视频，体积档 under-10GB，顶层条目 55；关联索引 460 对象（视频 89、考试 29、卡 311、复盘 28、永久 3），wiki 链接 631（已解析 457、未解析 174，比例 0.2758），孤立 74；环境清单 51 个社区插件（启用 51、缺 manifest 0、启用缺目录 0）、32 个核心插件、5 个主题、异常 0，宿主与 Electron/Chromium 实读成功（具体数值只入 private 索引）。

### 10.2 接入运行快照分支

- 在 `task/KH-AUTO-01` 快照分支应用最小代码：`scripts/atlas_map.py`、`scripts/verify_map.py`、`scripts/atlas_sync.py`（入口登记）与三个 schema；不动 `notes/`/`manifests/` 数据面，不改 main。
- 固定提交 `323858f3d12e36921c3b3a341cc35c4f6eb1bf06`；生成同一批真实索引；`verify_export` PASS、`verify_map` PASS、`precheck` PASS、`history-scan` PASS（1 提交）、回读一致。

### 10.3 必需修复（每日流程）

1. 正文无变化不再提前退出：先 dry-run/密钥扫描，正文确有变化才 `atlas_sync`；**无论正文是否变化都执行 `atlas_map`**，因此仅插件/环境变化也能被识别并提交。
2. 显式校验三份索引存在、`indexes/index.json` 已登记 `vault_overview`/`knowledge_links`/`obsidian_environment` 三项入口，并核对全局计数与 `vault-overview.source_baseline.index_counts` 一致、`knowledge-links.count` 与全局计数之和一致。
3. `verify_map` 的基线 `indexes/index.json` 固定从 `root/indexes/` 读取：`--indexes` 指向其它输出目录时不再静默跳过一致性检查，缺基线直接 FAIL。
4. 提交前置 `verify_export` 与 `verify_map` 同时 PASS；`precheck`（暂存）→ commit → `history-scan`（待推提交）→ push → 回读；失败保留现场，不做 reset/checkout/clean；全部无变化不提交。

### 10.4 调度与部署

- 先暂停每日任务推送窗口，接入完成后恢复：状态 Enabled/Ready，LastTaskResult=0，下次触发次日 00:00；未新增定时器、未新建第二套系统。
- 包装脚本工程副本在本任务 `tools/`；部署副本位于本机私有配置目录（不入库），两处 SHA256 完全一致，部署副本实跑一次 exit 0。
- 每小时内置领取任务未受影响。

### 10.5 验证

- 无变化路径实跑：dry-run added=0/updated=0/skipped=460、secret_hits=0 → 跳过 sync → `verify_export` PASS → 三索引 unchanged(kept) → 入口与计数校验通过 → `verify_map` PASS → nothing staged → exit 0。
- 合成插件变动（fixture，不动真实插件）：仅 `obsidian-environment.json` 重写且 content_hash 变化，`vault-overview` 未重写，`verify_map` PASS。
- 合成测试 47/47 通过（附件夹具由二进制改为文本，仍只用于隐私负例，语义不变）。

### 10.6 局限

1. `permanent` 候选组源端计数与导出数差异较大（非递归 glob 口径），视图只如实记为缺口，未扩大范围。
2. 真实插件版本变动未在真实库上端到端制造（不改真实插件），以合成 fixture 覆盖。
3. 未构造多 push URL、history-scan 拦截等失败分支（代码级 fail-closed，未做样例）。
4. 上游连接器未执行本机门禁，不冒充通过。
