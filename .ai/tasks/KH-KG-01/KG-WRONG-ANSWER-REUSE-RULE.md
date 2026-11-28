# 错题来源复用为考试与复习卡片的最小规则（候选，未生效）

- 任务 `KH-KG-01` · 执行端 `doubao` · 依据 `KH-LIVE-01` / `KH-READY-01` 已批准边界
- 性质：**规则候选**，不是已生效配置；不改变 `KH_NOTE_ADD_ONLY` 自动模式，不授权任何 KG 原生写入

## 1. 结论摘要

1. 现有 Knowledge Garden **只有 UI 内入口**，没有 CLI、没有导入 API、没有批处理写入契约；原生条目与插件缓存（`.state`）必须成对一致。
2. 因此"错题来源复用"当前只能落成**两层**：普通 Markdown（可自动化、已授权）+ 用户在 KG UI 内自行生成考试/保存卡片（人工、产生真实作答与复习历史）。
3. 手写 KG 原生文件（`Knowledge Garden/Exams`、`Review Cards`）**不可作为自动路径**：会造成缓存不一致、并把 AI 候选伪装成真实作答，违背"只有实际作答才形成成绩"。
4. 合成隔离验证**未执行**：KG 插件绑定单一 Vault，考试/卡片条目与 `.state` 缓存耦合，本机没有可安全试写的隔离 KG 环境；按任务要求不新造导入器、不试写真实库。

## 2. 实测环境（只读）

| 项 | 实测 |
|---|---|
| 插件 | `knowledge-garden` `1.0.2`（`minAppVersion 1.4.0`，`isDesktopOnly: true`） |
| 组成 | `main.js`、`manifest.json`、`data.json`、`styles.css`、说明文档；无 `.exe/.cmd/.ps1`、无 CLI 入口 |
| 目录约定 | `Exams`（29 条）、`Review Cards`（311 条）、`Reviews/Daily`（28 条）、`Inbox` / `Processing` / `Knowledge` / `Archive` |
| 状态 | `.state` 下缓存 `exams/cards/index/review-queue/activity/...`；`.state-recovery` 为历史快照 |
| 配置 | `data.json` 含 `exam`（生成/批改配置档、默认题量难度、`autoGrade`、`cardMode`）、`spacedReview`（FSRS 参数、每日上限）、`reviewCenter`、`capture`（收件/处理/归档目录） |

以上仅读取，未写入、未触发插件动作、未改任何配置。

## 3. 原生入口核验结论

- **没有**可被脚本调用的"新增考试/新增卡片/导入题目"接口；`data.json` 也无导入相关配置项。
- 原生条目是"Markdown 正本 + 缓存索引"双写：条目被外部改动后，缓存需要插件重新扫描才一致；直接批量投放会造成题目列表、复习队列与实际文件错位。
- 卡片不是独立对象：它由某场考试的某道题派生（`examId` + `examQuestionId`）。脱离考试手写卡片，无法被复习队列正确编排。
- 结论：**原生写入路径 = 用户在 KG UI 内操作**；脚本侧只能生产"可被人工导入的候选材料"。

## 4. 字段语义（实测条目）

### 4.1 考试条目 `type: knowledge-exam`

| 字段 | 语义 |
|---|---|
| `examId` | 考试唯一 ID（插件生成） |
| `sourcePath` / `sourceVersion` | 源笔记相对路径 + 内容哈希；源笔记变动后该考试视为过期 |
| `mode` / `topic` / `questionCount` / `difficulty` / `answerMode` / `examVersion` | 生成参数与版本 |
| `coverageTopics` | 覆盖主题列表 |
| `questions[]` | 逐题：`id`、`type`（`multiple_choice` / `true_false` / `explanation` 等）、`question`、`options`、`correctAnswer`、`referenceAnswer`、`explanation`、`sourceEvidence[]`、`concept`、`difficulty` |

### 4.2 卡片条目 `type: review-card`

| 字段 | 语义 |
|---|---|
| `cardId` | 卡片唯一 ID（插件生成） |
| `sourcePath` / `sourceVersion` | 同上，指向来源笔记与其版本哈希 |
| `examId` / `examQuestionId` | **必填**：卡片派生自哪场考试的哪道题 |
| `questionType` / `options` / `correctAnswer` / `concept` | 题面与答案元数据 |
| `createdAt` | 毫秒时间戳 |

### 4.3 复习记录

`Reviews/Daily/*.md` 为日复盘记录；真实作答与成绩由考试作答流程写入，不由笔记正文推断。`.state` 中 `review-queue`、`cards` 等为调度与队列状态，**任何外部写入都会破坏调度**。

## 5. 最小复用规则

### 规则 1 · 原题与作答保持来源

每次知识沉淀保留：原题、实际选择、作答过程（如有）、信心/用时（如有）、实际错误与**待验证**错因、正确解析、关联知识点、后续复测证据。不得把猜测写成实际错因；正确但低信心或低效的题另标，不冒充错题。

### 规则 2 · 稳定来源标识，不新增 schema

- 笔记层：源错题用固定 `question_id`（如 `KC-WR-001`），写在普通 Markdown 的 frontmatter 与正文小标题。
- KG 层：以 `sourcePath` + `sourceVersion` + 题面共同承担来源绑定，复用现有字段，不新增自定义字段。
- 由此实现"原题 → 变式 → 卡片"共享同一来源：变式与卡片只在解析处引用来源 ID，不复制整篇笔记。

### 规则 3 · 三层复用与去重

| 层 | 内容 | 去重口径 |
|---|---|---|
| 原题 | 保留原始错误与真实作答 | 同 `question_id` 已存在则跳过，不覆盖 |
| 变式 | 陌生情境、同知识点 | 同源同变式已存在则关联，不重复新增 |
| 卡片 | 最小必要知识 / 边界 | 同源同概念已存在则关联 |

同源、同类型、同变式的重复交付一律"跳过或关联"，不覆盖历史、不删除既有条目。

### 规则 4 · 严格区分四种角色

| 角色 | 是否形成成绩 | 是否进复习队列 |
|---|---|---|
| 用户真实作答 | 是 | 是（按 KG 正常流程） |
| 上游生成题目 | 否 | 否 |
| 参考答案 / AI 解析 | 否 | 否 |
| 复习候选（普通 Markdown） | 否 | 否 |

AI 正解、候选或笔记入库**不得**自动计为掌握或"完成复习"；源错题保留，后续正确作答追加证据而不是替换。

### 规则 5 · 分工边界

- 可自动：普通 Markdown 笔记与候选的新增、去重、双链、读回（沿用 `KH_NOTE_ADD_ONLY`，仅笔记层）。
- 需人工：在 KG UI 内"基于源笔记生成考试 → 实际作答 → 保存卡片"。
- 需单独授权：任何脚本化写入 `Knowledge Garden/Exams`、`Review Cards`、`.state`、成绩或调度。

## 6. 回读方式

1. 笔记层：读回新增文件，校验 frontmatter 严格 YAML、`question_id` 唯一、双链可解析。
2. KG 层（人工操作后）：读条目 frontmatter 校验 `type`、`examId`/`cardId`、`sourcePath`、`sourceVersion` 与源笔记当前哈希是否一致；以插件 UI 的考试列表与卡片列表为准，不手工比对 `.state`。
3. 计数校验：新增前后 `Exams` / `Review Cards` 条目数差值与预期一致；不一致即停下排查，不自动修补。

## 7. 未验证边界与所需后续授权

| 未验证项 | 原因 | 需要的后续动作 |
|---|---|---|
| 原生条目的脚本化新增 | 无公开接口，且与 `.state` 缓存强耦合 | 单独任务：确认数据契约 + 隔离 Vault 实验 + 明确写入授权 |
| 合成隔离验证 | 本机无隔离 KG 环境，插件只作用于当前 Vault | 若要做，先获批"复制 Vault + 断网 + 隔离 `.state`"的实验方案 |
| `sourceVersion` 失效后的处置 | 未观察插件对过期考试的实际行为 | 人工在 UI 内确认，不脚本推断 |
| 复习调度参数影响 | `spacedReview` 为现有配置，未做任何修改 | 保持只读；如需调整由用户自行在 UI 内决定 |

## 8. 与其它任务的关系

- 不改变 `KH-NOTE-02` 已完成的普通笔记交付，也不扩大其自动模式。
- 不触碰 `KH-AUTO-01` 的每日导出与小时领取授权范围。
- 本文件为公开脱敏规则文本：不含真实笔记标题、正文、路径、内容哈希、成绩或个人数据。
