# VNE-20261130-01 脱敏工程说明

> 本文件只记录改进后的**规则类别、契约字段、参数化方式与设计决策**，不含私有 Skill 源码全文、真实笔记、字幕原文、私人路径、账号或凭据。源码仅存本机生效副本，按 forbidden_scope 不上传公开仓。

## 1 改动范围（本机生效副本，最小增量，保留既有格式与脚本能力）

对象：用户级 Skill `video-note-exporter`（1 份主规则、1 份独立提示词、2 份脚本）。原有 Media Extended 时间戳、Markdown 结构、标签、双语与合并规则保持不变。

| 文件（脱敏名） | 改动类别 | 说明 |
|---|---|---|
| `SKILL.md` | update | 素材契约字段表、六类失败分类与有限尝试/停止条件、缺源口径、路径参数化、SYNC 默认 NONE、独立提示词一致性声明引用；R3 增补多 vault 显式优先级与歧义 fail-closed、签名 URL 查询参数脱敏口径 |
| `standalone-prompt.md` | update | 补一致性声明（真源为 SKILL.md）、失败分类口径、去硬编码 vault/路径/远端、默认不上传 |
| `scripts/diagram.mjs` | update | Obsidian CLI 与 vault 根改由环境变量传入，缺省为空并报错退出；不再内置私人默认路径 |
| `scripts/sync-note.ps1` | update | 仓库根改由 `-Repo` 或 `$env:VN_REPO` 传入，空值报错；凭据扫描与既有安全规则保留；R3 增补签名 URL / 查询参数型秘密的最小 fail-closed 正则 |

## 2 素材契约字段（与 PIC 配套对齐）

| 字段 | 含义 | 取值 |
|---|---|---|
| `source_kind` | 素材形态（归一集合，别名见 §8） | 归一值：`user_srt` / `user_ass` / `user_transcript` / `subtitle_json` / `txt_md` / `summary` / `platform_subtitle` / `asr` / `upstream_material` / `no_source` |
| `source_url` / `video_id` | 公开标识（按隐私授权；不写私人路径与带签名 URL） | 字符串 / `unknown` |
| `language` | 主语言 | `zh` / `en` / `bilingual` / `unknown` |
| `timestamp_available` | 是否带真实时间锚 | `true` / `false` / `partial` |
| `coverage` | 覆盖范围 | `full` / `partial` / `unknown` |
| `provider` | 来源方 | `user` / `platform` / `asr` / `upstream` / `unknown` |
| `evidence_status` | 证据状态 | `verified` / `asr-unverified` / `second-hand` / `unknown` |
| `missing_reason` | 失败分类 | 见下表 / `none` |

## 3 失败分类与有限尝试

| 分类 | 判定 | 处置 |
|---|---|---|
| `BOT_BLOCKED` | 获取工具被平台 bot 验证拦截 | 不换客户端变体/镜像/cookie/PO token 重试；转降级流程 |
| `EMPTY_TRACK` | 曲目/元数据可读，正文响应为空 | 元数据不当字幕；停止生成 |
| `NO_AUDIO` | 无可用音频直链（SABR-only、无 URL） | 不强行下载、不绕限制；停止或要素材 |
| `PROVIDER_ERROR` | 上游转录/工具 4xx/5xx 或空正文 | 记录类别与证据级别；有限换一备用源，仍失败转降级 |
| `PARTIAL_SOURCE` | 仅部分字幕/片段 | 标注 `coverage=partial` 与缺失段，不补造 |
| `NO_SOURCE` | 无字幕、无音频、无正文 | 停止生成，回传公开标识与分类 |

- 每类通道有限尝试，不自循环、不绕访问限制、不自行购买 API 或订阅。
- 失败经验只保留分类、可观察证据级别、适用范围与停止原因；不存原始响应、带签名 URL、cookie、令牌或私人路径。

## 4 既有格式保留（未改动口径）

- Media Extended 三种锚点形态（精确/段级/无源裸锚）、Markdown 模板、行内标签、多视频合并规则、教学类补充结构保持原样。
- 区分原话金句、概括、外部研究与思辨层；缺源不伪造时间戳或引文；时间戳只来自真实源，不按段落比例推断。
- 无时间戳真实文本可输出明确标注「无时间锚点」的笔记；二手公开资料仅做另行标注的主题研究，不冒充视频笔记。

## 5 路径与配置参数化

- **目标 vault 显式优先级（R3 fail-closed）**：① 用户本轮显式指定路径 > ② 环境变量 `OBSIDIAN_VAULT_ROOT` > ③ `obsidian.json` 中**唯一** `open: true` 的 vault。目录内 `.md` 数量、最新 mtime、目录同名只能作为提示信息，**不能**在多个候选之间决定写入目标。
- **歧义 fail-closed**：存在多个 `open: true`；`OBSIDIAN_VAULT_ROOT` 与 `open: true` 指向不一致，或显式根不存在 / 不是合法 vault；候选无法唯一识别（无 `open: true`、多候选且无显式根）——任一命中即停止写入任何 vault，只输出可独立阅读的 Markdown，并提示显式指定根路径。探测不到可用 vault 时同样只输出独立 Markdown，不臆造路径。
- 临时目录取 `$env:VN_TMP`，缺省回退 `$env:TEMP\vn_tmp`；Obsidian CLI 取 `$env:OBSIDIAN_CLI` 或 PATH 探测；vault 根取 `$env:OBSIDIAN_VAULT_ROOT`。
- 脚本路径相对技能目录定位，不写死盘符；仓库根与远端由现场 `git remote -v` 确认，不在规则内硬编码 URL/账号。
- 独立提示词 `standalone-prompt.md` 标注真源为 `SKILL.md`，规则冲突以真源为准；修改任一方须回查另一方。

## 6 SYNC 边界

- 默认 SYNC=NONE：笔记落盘自检通过后只留本地；仅用户本轮显式授权才走 §8 同步脚本。
- 同步硬规则保留：只推本次产出文件、不 `add -A`、不 force、不自动 merge/rebase、凭据先脱敏、积压超阈值只提交不推送。
- 凭据扫描除静态令牌前缀（`sk-` / `gho_` / `SESSDATA` 等）外，R3 增补常见签名 URL 查询参数键值（`X-Amz-Signature` / `X-Amz-Credential` / `sig` / `signature` / `access_token` / `refresh_token` / `id_token` 等）的最小 fail-closed 拦截；正则不是完整隐私保证，脱敏仍是写作者责任。
- 公开仓不含字幕原文、真实笔记、中间产物、私人路径、凭据与带签名 URL。

## 7 副本拓扑（待上游确认）

本机存在三份一致的 VNE 副本；本轮按保守策略只改当前生效副本，其余两份只读、未跨端传播。权威源归属与是否同步其他副本，留待上游裁决（见回执「待上游决策」）。

## 8 R2 增补：与分析类技能的枚举兼容映射

R1 审查指出两技能 `source_kind` 枚举别名需显式映射。R2 在主规则补同一张归一化映射表，接收分析技能交接素材时按表归一；未列入表内形态标 `unknown`，不强行归类。

| 归一化 `source_kind` | 性质 / 证据状态 | 本技能别名 | 分析技能（PIC）别名 | 时间锚 |
|---|---|---|---|---|
| `user_srt` | 用户提供 SRT 正文 | `user_srt` | `srt` | 有（句级） |
| `user_ass` | 用户提供 ASS 正文 | `user_ass` | `ass` | 有（句级） |
| `user_transcript` | 带时间逐字稿 | `user_transcript` | `user_transcript` | 有 |
| `subtitle_json` | 字幕 JSON | `subtitle_json` | `subtitle_json` | 有（句级） |
| `txt_md` | 无时间纯文本 / MD 纪要 | `txt_md` | `txt_md` | 无 |
| `summary` | 二手摘要 / 笔记（`second-hand`，非字幕正文） | `txt_md` 接收并标 `second-hand`，归一 `summary` | `summary` | 无 |
| `platform_subtitle` | 平台官方 / 自动字幕（`provider=platform`） | `platform_subtitle` | `provider=platform` 归一 | 有（句级） |
| `asr` | 授权 ASR 转写（`asr-unverified`） | `asr` | `provider=asr` 归一 | 段级/句级 |
| `upstream_material` | 上游分析 / 转述（非视频原话） | `upstream_material` | `upstream_material` | 无 |
| `no_source` | 缺源 | `no_source` | `no_source` | 无 |

规则要点：`summary` / `upstream_material` 不是字幕正文，导出时不补造时间锚；接收标注 `summary` 的材料即使后缀像字幕，也只按无锚点文本处理；形态与证据状态冲突时以 `evidence_status` 为准并在说明行标出。

