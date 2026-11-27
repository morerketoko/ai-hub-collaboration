# AH-SR-01 · DSH 实际生效 Skills 只读盘点

- task_id: AH-SR-01
- executor: dsh
- issuer: chatgpt
- base_commit: e63ff185dcf3d8022c97e4a370170a233431ac31
- branch: task/AH-SR-01
- 盘点范围: 仅 DSH（desktop profile，dsh 0.1.5-rc.1）
- 模式: 只读盘点，无安装、无分发、无 Skill 修改、无调度启用

## 1. 结论

DSH 当前可见 Skills 共 **61 项**，可分四类来源，另有 5 项目录可见但无本地正文：

| 来源 | 数量 | 判定依据 |
|---|---|---|
| 用户级（`<DSH_HOME>/skills`） | 14 | 目录 + SKILL.md |
| 平台捆绑（`<DSH_ROOT>/agents/skills`） | 35 | 目录 + `.skill-lock.json` |
| 核心捆绑（`app.asar` 内 assets） | 6 | asar 目录区 + 按 offset 读出的 SKILL.md |
| 插件提供 | 1 | 插件包内置 skill 目录 |
| 仅会话目录可见 | 5 | 会话可列出，磁盘无正文，来源 UNKNOWN |

可用性分层（不把"文件存在"当作可用）：VERIFIED 2、LOADED 3、DEP-PRESENT 3、BLOCKED-DEP 3、VISIBLE 45、UNKNOWN 5。其中 45 项 VISIBLE 表示"已安装且描述完整、但本轮未运行"；BLOCKED-DEP 为 defuddle / knap / obsidian-headless（缺外部可执行文件）。

## 2. 加载机制（AC-1 核实结论）

DSH 的技能不是单一目录扫描，而是四个来源合并进会话技能目录：

1. **用户级** `<DSH_HOME>/skills/<id>/SKILL.md` —— 可写，安装后无需重启即进入目录（本会话多次验证）。
2. **平台捆绑** `<DSH_ROOT>/agents/skills/<id>/SKILL.md` —— 随应用分发，附 `.skill-lock.json` 记录来源与内容摘要；用户不可随意改写。
3. **核心捆绑** `<DSH_ROOT>/Desktop/resources/app.asar` 内 `node_modules/@deepseek-ai/*` —— asar 是单文件归档，不是目录；`skill` 工具返回的 base dir 仍是 `…/app.asar/…` 虚拟路径，说明运行时直接读归档。
4. **插件提供** —— 插件包自带 skill 目录，随插件启用/停用。

第 5 类是"仅目录可见"：会话目录里有条目，但三处磁盘都找不到正文，来源无法确认，按协议记 UNKNOWN，不当作已安装。

判定"可运行"的必要条件：文件存在 + frontmatter 可解析 + 依赖可执行文件存在 + 该工具链在实际会话中可调用。仅满足前两条的只能记为 VISIBLE。

## 3. 交付物

- 清单：`.ai/tasks/AH-SR-01/skills-inventory.json`（schema `dsh-skills-inventory/1.0`，61 条，字段按 AC-3）
- 证据：`.ai/evidence/AH-SR-01-validation.log`（根部枚举、asar 定位法、依赖探测、真源比对、冲突记录）
- 本报告

清单每条固定字段：`id / name / description / executor / source_type / canonical_source_ref / category / trigger / inputs / outputs / version / sha256 / size_bytes / dependencies[] / availability / validation_level / validated_at / evidence_ref / visibility / overlap_or_alias / notes`。SKILL.md 未声明的字段一律 `UNKNOWN`，不做推测填充。

## 4. 复用现有真源（AC-2）

未新建注册表，也未复制共享技能。三条既有真源均为只读引用：

- `<AI_HUB>/skills/_registry.json`（21 项：shared 9 / adapted 11 / platform 1）：清单里的 `canonical_source_ref` 优先指向它，用于判断某项是"共享主副本的 DSH 侧存在"还是"DSH 独有"。
- `<AI_HUB>/scripts/Sync-Skills.ps1`：实际跑 dry-run 与 `-Check`，用它的结论判断漂移，而不是另写比对逻辑。
- `docs/phase1/SKILLS_COMPATIBILITY.md`：仅取历史口径（豆包内置 105 / 豆包用户 4 / DSH 14 / Codex 9 / hub 21）。该文件里的 "DSH 14" 只统计用户级目录，与本轮 61 项不冲突，但不能当实时总量使用。

## 5. 复用与冲突矩阵（AC-4）

| 类别 | 实例 | 映射结论 | 处理 |
|---|---|---|---|
| 共享主副本 + DSH 侧同名同内容 | github-checkpoint-sync 等 13 项 | hub 为主副本，DSH 侧为分发副本 | 仅记录，不覆盖 |
| 共享主副本 + DSH 侧缺失 | find-skills、frontend-design、humanizer-zh、video-note-exporter、dify-workflow-builder、memory-cleanup、zgks-data-refresh（7 项） | 其中 6 项已由平台捆绑提供，只是不在用户级目录 | 不 -Apply，避免同名双份 |
| 同名不同版 | video-note-exporter（`-Check` DRIFT 1） | 两副本哈希不同，以哪份为准未定 | 只记录，待上游裁定 |
| 平台专有 | lark-* 27 项、smartedu-course-notes、openai-codex-loop 等 | 绑定特定平台与登录态，不应跨端分发 | 标记 `visibility: platform-native` |
| 重复能力 | mineru（插件）vs hub adapted 副本 | 来源不同、实现不同 | 不替换，标 overlap |

关键风险（F1）：`Sync-Skills.ps1 -Target dsh` 的 ADD 判定只看用户级目录，不看平台捆绑目录。当前 dry-run 会 ADD 7 项，其中 6 项已由平台捆绑提供——一旦 `-Apply`，就会在用户级目录生成同名副本，改变加载优先级并造成"同一技能两处维护"。本轮因此只跑 dry-run，未执行 `-Apply`，也未做任何合并。

## 6. 按需查阅与增量更新（AC-6）

- 入口：清单 JSON 是唯一索引；按 `id`、`source_type`、`validation_level`、`category` 过滤即可定位。日常不加载全量清单，只在需要判断"某能力是否已有"时按 id 查一条。
- 增量：以 `base_commit` 为基线，重跑同一脚本重新生成清单，与上一版做 JSON 差异即可；不依赖定时任务，本轮也未启用调度。
- 漂移：直接跑 `Sync-Skills.ps1 -Check`，只读、退出码 0；出现 DRIFT 时人工裁定，不自动覆盖。

## 7. 可重复盘点方法

1. 枚举四个技能根（用户级、平台捆绑、asar 内 assets、插件包），逐项取 `SKILL.md`。
2. 对 asar：读 16 字节头 + JSON 目录区，正则匹配 `skill.md`，按 offset/size 读正文并算 sha256；不解包、不写盘覆盖安装目录。
3. 解析 frontmatter 取 name/description；缺字段保持 UNKNOWN。
4. 依赖探测用 `Get-Command`，只探不装。
5. 复用 `Sync-Skills.ps1` 得到共享侧映射与漂移，不另写比对。
6. 输出前做两道脱敏校验：盘符路径命中数、明文凭据模式命中数，均须为 0。
7. 生成清单后校验：JSON 可解析、`total` 与条目数一致、分组求和一致。

本轮产物哈希：清单 `7AF8CEF99E4547AFA9DC07D5173A2461B797F9BE678AE55637F68098F7B6A20E`（119,183 B），证据日志 `123866EEA076573EDFF224859C3D260FE91804E1A4A0208DDDDDC4F481262A1E`；清单哈希随每次增量更新而变化，比对时以哈希而非时间戳为准。

## 8. 未完成与风险

- 61 项中仅 5 项有运行级证据；其余为"已安装但未运行"，标 VISIBLE，不标 PASS。
- lark-* 27 项依赖 lark-cli 与登录态，为避免副作用未调用，可用性未验证。
- 5 项会话目录独有条目来源未查实。
- F2（video-note-exporter 双版本）、F3（mineru 双来源）待上游裁定。
- 未在 GUI 技能管理页逐项核对，界面侧可能有额外状态。

## 9. 回滚

本任务只新增 `.ai/` 下文件，未修改任何已安装 Skill、未安装依赖、未改共享注册表、未动 main。回滚即删除本任务分支上的提交或不再合并该分支；本地克隆可整目录删除，无残留影响。
