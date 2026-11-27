# 技能兼容性报告（SKILLS_COMPATIBILITY）

生成时间：2026-11-28
扫描范围：豆包 `.skills` / `.user_skills`、DSH `F:\DSH\home\skills`、Codex `%USERPROFILE%\.codex\skills`

## 1. 总量与结论

| 来源 | 技能数 | 有效增量 | 说明 |
|---|---|---|---|
| 豆包内置 | 105 | — | 飞书全家桶、Office、PDF、图像/视频、教案、地图、剪映、法律等，覆盖最广 |
| 豆包用户技能 | 4 | — | ebook-to-obsidian、podcast-ielts-critique、textbook-annotation、video-to-srt |
| DSH | 14 | 9 | Obsidian 家族 + knowledge-radar + cut-draft + github-checkpoint-sync + jiaozimianshi-jiaoan |
| Codex | 9 | 7 | video-note-exporter、humanizer-zh、frontend-design、find-skills、dify/zgks/memory-cleanup |
| **AI-Hub 共享主副本** | **21** | — | shared 9 + adapted 11 + platform 1 |

核心判断：豆包不是"能力洼地"，唯一系统性缺口是 **Obsidian 本地库操作**（读写、检索、画布、Excalidraw、Bases）。其余增量属零散专精技能。

## 2. 五个分类

### A 类：豆包已覆盖（不迁移）

| 能力 | 豆包既有 | 对应他端技能 |
|---|---|---|
| 飞书文档/表格/日历/审批/邮件/任务 | `lark-*` 全 25 项 | Codex `feishu-cli`（27 子技能，同源更旧） |
| 视频字幕转写 | `video-to-srt` | — |
| 视频内容获取 | `extract_video`、`video_search` | DSH 的 B 站 API 手工流程（已写入 AGENTS.md） |
| 剪映剪辑 | `jianying-create`（官方插件） | DSH `cut-draft`（cutcli，本地草稿） |
| 网页取正文 | `web_fetch`、`general_search` | DSH `defuddle`（CLI 未装） |
| 教案/命题/讲义 | `doubao-lesson-plan`、`k12-question-generation`、`doubao-teaching-materials` | DSH `jiaozimianshi-jiaoan`（题型结构不同，作补充保留） |
| PDF/Word/Excel/PPT | `pdf`、`word`、`sheet`、`ppt` | Codex 平台插件 documents/spreadsheets/presentations |

### B 类：可直接复用（已入 `skills\shared\`，无外部依赖）

`obsidian-markdown`、`obsidian-bases`、`json-canvas`、`github-checkpoint-sync`、`jiaozimianshi-jiaoan`、`humanizer-zh`、`frontend-design`、`find-skills`、`video-note-exporter`

这 9 个只依赖读写文件与自身规范，任何 Harness 都能直接执行。

### C 类：需轻量适配（已入 `skills\adapted\`）

| 技能 | 依赖 | 适配策略 |
|---|---|---|
| `obsidian-cli` | Obsidian 客户端运行 + `Obsidian.com` CLI | 适配层固定 PATH 与 vault 名，见 `adapters/doubao/obsidian-env.md` |
| `obsidian-excalidraw-cli` | 同上 + Excalidraw 插件 + node | 同上，先跑 `doctor.mjs --vault ob` 再动图 |
| `obsidian-headless` | `ob` CLI | **未安装 → 标记 BLOCKED-DEP**，不装 |
| `knap` | `knap` CLI | 未安装；模板渲染需求先用脚本替代 |
| `defuddle` | `defuddle` CLI | 未安装；豆包用 `web_fetch` 兜底 |
| `knowledge-radar` | yt-dlp ✓ / node ✓ / python ✓ | 可用；日报输出改为 `AI-Hub\projects\` 或 OB |
| `cut-draft` | `F:\cutcli\cutcli.exe` ✓ | 可用；与 `jianying-create` 分工：官方插件做成品，cutcli 改本地草稿 |
| `mc-blueprint-dump` | `F:\Minecraft` 存档 | 可用，路径参数化 |
| `dify-workflow-builder` | `F:\dify` 本地实例 | 可用，需实例在线 |
| `zgks-data-refresh` | `D:\报考文件\招考日历` | 可用，路径参数化 |
| `memory-cleanup` | Codex `memories_1.sqlite` | 仅借鉴规则，不跨端执行 |

### D 类：平台专有（不迁移逻辑）

- `openai-codex-loop`：绑定 Codex 自循环运行时，已收进 `skills\platform\` 仅作存档，任何端都不应加载。
- 豆包自身 105 个内置技能同理：由平台托管，不进 AI-Hub，避免版本漂移。

### E 类：重复/过时（不复制）

- `podcast-ielts-critique`：DSH、Codex、豆包三处 `SKILL.md` 的 SHA256 完全一致（`AE8793…74C2`），属于已同步状态，重复搬入只会制造第二份真源。
- `feishu-cli`：被豆包 `lark-*` 覆盖，且子技能更旧（缺 `lark-slides`、`lark-vc-agent` 等新版）。

## 3. 冲突与风险

1. **同名不同版**：本轮 21 个技能均为首次入 Hub，`_registry.json` 记录来源 SHA，后续若源端更新，`Sync-Skills.ps1 -Check` 会报 drift，不自动覆盖。
2. **技能名撞车**：豆包 `.user_skills` 已有 `podcast-ielts-critique`，若把 Hub 全量同步进豆包会产生同名双份 → 同步脚本内置排除表。
3. **平台专有加载**：`platform\` 目录必须在同步时硬排除，否则会把 Codex 循环逻辑注入豆包。
4. **依赖缺失**：`knap`、`defuddle`、`obsidian-headless` 三个 CLI 未安装，技能可读不可跑，已在表中标 BLOCKED-DEP，不擅自安装。
5. **YAML 分隔符缺失（已修）**：`video-note-exporter` 原 `SKILL.md` 首行直接是 `name:`，缺起始 `---`。Codex 容忍，豆包不加载，表现为"装 9 个只显示 8 个"。已在主副本补齐并重装；`Sync-Skills.ps1` 增加守卫，分发前会告警。

## 4. 分发机制

不做双向合并，只做**单向同步**：

```
F:\AI-Hub\skills\  (master，唯一真源)
        │  Sync-Skills.ps1 -Target doubao|dsh|codex -Apply
        ▼
各 Harness 原生 skills 目录（只增不改，重名跳过）
```

- 默认 `dry-run`，只打印计划不动文件。
- `-Apply` 前自动写 `manifests\sync-backup-<时间>.json` 记录将新增/跳过的每一项。
- 排除：`platform\*`、`_registry` 中 `cat=E` 的项、目标端已存在的同名技能。
- 回滚：按备份 JSON 逐项删除新增目录（`ROLLBACK.md` 第 3 节）。

本轮**未执行 `-Apply`**：技能写入客户端目录会改变下个会话可见技能集，属需用户确认的变更。验收测试改为"直接从 Hub 路径调用并真实跑通"，证明可迁移性。
