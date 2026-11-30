# PIC-20261130-01 脱敏工程说明

> 本文件只记录改进后的**规则类别、契约字段与设计决策**，不含私有 Skill 源码全文、真实笔记、字幕原文、私人路径或凭据。源码仅存在于本机生效副本，按 forbidden_scope 不上传公开仓。

## 1 改动范围（本机生效副本，增量增补，未重写原四层框架）

对象：用户级私有 Skill `podcast-ielts-critique`（1 份主规则 + 2 份参考库）。保留原有「双语论点 → 金句 → 四层思辨 → 检索线索」四件套框架与既有产出习惯，做局部增补。

| 文件（脱敏名） | 改动类别 | 说明 |
|---|---|---|
| `SKILL.md` | update | 输入契约与形态路由、立场多标签、金句原话/改写/生成区分、Task2/Part3 分流、局限绑定论断、检索分级、导出边界与自检清单、可选可视化退化 |
| `references/sentence-bank.md` | update | 增补跨学科句型组；标注 Task2 书面 / Part3 口语适用；无匹配时可动态生成并标注 |
| `references/question-bank.md` | update | 增补局限类问题必须锚定片中具体论断；检索关键词区分已查证与待查 |

## 2 素材契约字段（与 VNE 配套对齐，工程记录用，不进公开笔记正文）

| 字段 | 含义 | 取值 |
|---|---|---|
| `source_kind` | 素材形态（输入别名按 R2 映射表归一） | 输入别名：`user_transcript` / `srt` / `ass` / `subtitle_json` / `txt_md` / `summary` / `upstream_material` / `no_source`；归一值见 §8 |
| `source_url` / `video_id` | 公开标识（按授权；不写私人路径与带签名 URL） | 字符串 / `unknown` |
| `language` | 主语言 | `zh` / `en` / `bilingual` / `unknown` |
| `timestamp_available` | 是否带真实时间锚 | `true` / `false` / `partial` |
| `coverage` | 覆盖范围 | `full` / `partial` / `unknown` |
| `provider` | 来源方 | `user` / `platform` / `asr` / `upstream` / `unknown` |
| `evidence_status` | 证据状态 | `verified` / `asr-unverified` / `second-hand` / `unknown` |
| `missing_reason` | 缺源分类 | 见 VNE 配套分类 / `none` |

形态路由：带时间逐字稿、SRT/ASS、字幕 JSON、无时间文本、摘要、缺源分别归一化；无时间素材不造锚点；二手摘要仅就摘要分析并注明未看全片；缺源停止生成，不绕访问限制、不自循环、不自行购买 API。

## 3 内容主干规则（增量要点）

- **立场多标签**：事实主张（fact claim）/ 预测（prediction）/ 观点（opinion）/ 混合（mixed）；事实主张不等于已证实，须标注说话人/来源分层。
- **英中逐项配对**：每条子论点英文与中文一一对应，不增不减；区分作者论点、直接引文、AI 概括/评论、外部材料与用户作答。
- **局限绑定**：每个关键局限/反例问题至少绑定一条片中实际论断，指出证据、假设或适用范围；允许开放结论，不强行反驳。
- **ASR 专名**：人名/篇名/成语按可靠来源校正，无法核实标存疑，不静默改义。

## 4 英语迁移规则

- **Task 2**：claim → reason → example → qualification，正式但自然的搭配，跨话题迁移。
- **Part 3**：口语化解释、理由/例子/让步、自然连接与即兴开放问题。
- 同一论点可给两种表达；清楚区分**原话 / 忠实改写 / 生成示例**；新增表达标为生成示例而非原话；无真实作答不记录分数或熟练度，不保证 IELTS 分数。
- 参考库无匹配时允许从当前主题动态生成并标注，不硬套金句。

## 5 研究拓展与检索口径

- 来源分级：原始论文/官方材料/可靠综述优先，其次可靠二手报道；区分实证联系、理论类比与待验证假设。
- 未实际检索只给关键词与问题，不杜撰文献、不声称已查证；回看补充注明新来源与原视频的区别。

## 6 导出边界与 SYNC

- 本 Skill 专注分析与学习材料；命名、标签、时间戳链接、落盘/同步引用 VNE 权威规范，不另实现第二套推送逻辑。
- SYNC 默认 NONE；CHECKPOINT 回执不等于私人笔记有同步授权；真实入库/私有通道传输须另外符合授权。
- 普通 Markdown 必须可独立阅读；落盘前自检：配对计数、四层覆盖、来源论断绑定、锚点有效性、引文/生成区分、检索真实性、隐私。
- 可选可视化（Excalidraw 论证/概念图）不阻塞核心功能；插件不可用退化为 Markdown/Mermaid。

## 7 副本拓扑（待上游确认）

本机存在多个同名副本；本轮按保守策略只改当前生效副本，其余只读、未跨端传播。权威源归属与是否需要同步其他副本，留待上游裁决（见回执「待上游决策」）。

## 8 R2 增补：跨技能素材枚举兼容映射

R1 审查指出两技能 `source_kind` 枚举存在别名差异（`srt/ass` 与 `user_srt/user_ass`、`summary` 与 `platform_subtitle/upstream_material` 等）。R2 在两份生效规则中补同一张归一化映射表，PIC 输入别名归一到统一集合后再交 VNE 导出；未列入表内形态标 `unknown`，不强行归类。

| 归一化 `source_kind` | 性质 / 证据状态 | PIC 输入别名 | VNE 对应 | 时间锚 |
|---|---|---|---|---|
| `user_srt` | 用户提供 SRT 正文 | `srt` | `user_srt` | 有（句级） |
| `user_ass` | 用户提供 ASS 正文 | `ass` | `user_ass` | 有（句级） |
| `user_transcript` | 带时间逐字稿 | `user_transcript` | `user_transcript` | 有 |
| `subtitle_json` | 字幕 JSON | `subtitle_json` | `subtitle_json` | 有（句级） |
| `txt_md` | 无时间纯文本 / MD 纪要 | `txt_md` | `txt_md` | 无 |
| `summary` | 二手摘要 / 笔记（`second-hand`，非字幕正文） | `summary` | `txt_md` 接收并标 `second-hand`，归一 `summary` | 无 |
| `platform_subtitle` | 平台官方 / 自动字幕（`provider=platform`） | `provider=platform` 归一 | `platform_subtitle` | 有（句级） |
| `asr` | 授权 ASR 转写（`asr-unverified`） | `provider=asr` 归一 | `asr` | 段级/句级 |
| `upstream_material` | 上游分析 / 转述（非视频原话） | `upstream_material` | `upstream_material` | 无 |
| `no_source` | 缺源 | `no_source` | `no_source` | 无 |

规则要点：`summary` / `upstream_material` 不是字幕正文，不据此造时间锚；形态与证据状态冲突时以 `evidence_status` 为准并在说明行标出。

