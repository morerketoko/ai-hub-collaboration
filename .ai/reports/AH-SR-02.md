# AH-SR-02 · 豆包实际生效 Skills 盘点与统一注册表汇总

- task_id: AH-SR-02
- executor: doubao（Windows 桌面运行时）
- base_commit: `e63ff185dcf3d8022c97e4a370170a233431ac31`
- branch: `task/AH-SR-02`
- 性质: 只读盘点 + 只读远程投影（不新增 Skill，不安装/修改/分发，不启用定时任务，`main` 未动）
- 交付物: 本报告、`skills-inventory.json`、`.ai/evidence/AH-SR-02-validation.log`、`RECEIPT.md`

## 1. 结论摘要

1. 本端实际可见 **118** 个 Skill，全部含 `SKILL.md`：平台内置 99、用户级 13、插件 6。
2. 其中 **69** 个在本会话技能目录中明确披露（catalog-listed），**49** 个为「已安装但本会话未披露」（installed-not-listed）——说明「已安装」不等于「本会话可见可路由」。
3. 既有主副本 `ai-hub:skills/_registry.json` 共 **23** 条，仅 **10** 条与本端同名可见；13 条属于其他执行端（dsh/codex 等）未在本端安装。本清单是它的**只读投影**，不是第二真源。
4. 同名比对：9 条本端用户级 Skill 与 hub 主副本哈希完全一致（`same-content-as-hub`），未发现同名不同内容的冲突副本。
5. `AH-SR-01` 在公开 index 中不存在，统一汇总阶段标记为 **pending-dependency**，未采用任何未审核数据。
6. 本轮仅完成 L0（声明级：读过 SKILL.md）验证，未执行任何 Skill，因此能力可用性不宣称「已验证可运行」。

## 2. 加载机制与来源（AC-1）

| 层级 | 入口 | 本端实测 | 说明 |
|---|---|---|---|
| 平台内置 | `<doubao>/.skills`（builtin 根） | 99 | 目录内每个子目录一份 `SKILL.md`，即声明源；不读取平台私有路由表 |
| 用户级 | `<doubao>/.user_skills` | 13 | 用户自行安装；同样以 `SKILL.md` 为准 |
| 插件 | `<doubao>/.skills` 中带 plugin 清单的 6 项 | 6 | github-remote、openapi-tools、jianying-create、qcc-legal、doubao-map-moa、tencent-meeting-cli |
| 会话披露 | 系统注入的技能目录（部分披露） | 69 listed / 49 not listed | 目录声明「可部分披露」，未披露项仍在磁盘上 |

由此得到四态区分（AC-1 要求）：

- **已安装**：目录存在且 `SKILL.md` 可读 → 118 项全部满足。
- **实际可见（本会话）**：进入披露目录 → 69 项；其余 49 项仅安装未披露，路由是否命中未知。
- **已验证可运行**：需要实际调用并观察产物 → 本轮 **0 项**（任务书禁止为验证而调用有副作用技能）。
- **缺依赖**：仅当 `SKILL.md` 明示依赖且本端缺失才判定；本轮未做依赖探测，统一记 `UNKNOWN`，不臆断。

绝对路径一律不外发：报告中用 `<doubao>/.skills`、`ai-hub:skills/...` 形式，JSON 中由正则把真实路径替换为 `<private-path>`。

## 3. 复用既有主副本，不建第二真源（AC-2）

- 主副本：`ai-hub:skills/_registry.json`（schemaVersion 1.0，23 条，字段 `name/hub/src/cat/harness/purpose/deps/doubaoCovered/note`）。
- 同步脚本：`ai-hub:scripts/Sync-Skills.ps1` —— **本轮未执行**（只读盘点，避免写盘与覆盖）。
- 历史材料：`docs/phase1/SKILLS_COMPATIBILITY.md`、`docs/collab/CAPABILITY_MATRIX.md` 作为口径参考；其中的历史数量不作为实时事实（实测已变化）。

字段映射（投影 → 主副本，缺则 `UNKNOWN`）：

| 清单字段 | 来源 | 缺失处理 |
|---|---|---|
| `id` | `doubao.{origin}.{name}`，主副本有 `hub` 时改用 hub 稳定名 | 无 hub 时用本端稳定 ID |
| `name` / `description` / `trigger` | `SKILL.md` frontmatter + 首段 | `UNKNOWN` |
| `category` | 主副本 `cat` | `unmapped`（108 项，主副本未覆盖） |
| `canonical_source_ref` | 主副本 `hub` 相对引用 | 未命中 → `doubao:{origin}`；有 hub 但无授权 → `private:pending-authorization`（1 项） |
| `overlap` | 与主副本 `src` 的哈希比对 | 空数组 |
| `version` / `inputs` / `outputs` / `dependencies` | frontmatter 有则取 | `UNKNOWN` |

差异方案（**未执行，仅提案**）：主副本若要覆盖本端全量，建议只**追加**可选字段 `executor= doubao`、`lastSeenHash`、`lastSeenAt`，不改现有 `name/hub/src`；在获得另行批准前不写主副本。

## 4. 清单统计与结构（AC-3）

```json
{
  "total": 118,
  "by_origin": {"builtin": 99, "user": 13, "plugin": 6},
  "catalog_listed": 69,
  "installed_not_listed": 49,
  "with_skill_md": 118,
  "unmapped_in_registry": 108
}
```

每条记录包含：`id`、`name`、`description`、`executor`、`origin`、`category`、`trigger`、`inputs`、`outputs`、`version`、`hash_sha256`（`SKILL.md` 字节级 sha256）、`dependencies`、`availability`、`validation_level`、`validation_time`、`evidence_ref`、`canonical_source_ref`、`overlap`、`visibility`、`file_count`、`has_skill_md`。

- `validation_level` 统一为 `L0-declared (SKILL.md read; not executed in this task)`，`validation_time` 为盘点时刻，`evidence_ref` 指向日志锚点 `#<id>`。
- 除 `description`（截断至 220 字符）与 `trigger`（160 字符）外均为原值；`trigger` 取 `SKILL.md` 描述中「当…时使用 / Use when…」句，未命中记 `UNKNOWN`。

## 5. 复用 / 冲突矩阵（AC-4）

同名、共享来源与重复能力显式标注，**不自动覆盖、不自动分发**：

| 关系 | 对象 | 处理 |
|---|---|---|
| 同内容（9 项） | find-skills、frontend-design、github-checkpoint-sync、humanizer-zh、jiaozimianshi-jiaoan、json-canvas、obsidian-bases、obsidian-markdown、video-note-exporter | 与 hub 主副本 sha256 一致，标 `same-content-as-hub`，不复制正文 |
| 同名不同内容 | 未发现 | — |
| 共享来源但本端未安装（13 项） | cut-draft、defuddle、dify-workflow-builder、feishu-cli、knap、knowledge-radar、mc-blueprint-dump、memory-cleanup、obsidian-cli、obsidian-excalidraw-cli、obsidian-headless、openai-codex-loop、zgks-data-refresh | 记为 registry-only，不推断本端可用 |
| 待授权（1 项） | podcast-ielts-critique | hub 标记存在但内容未授权读取，`canonical_source_ref=private:pending-authorization` |
| 重复能力 | pdf-processing ↔ pdf | `duplicate-capability`，保留两个入口，不合并 |
| 互补 | video-note-exporter ↔ video-to-srt | 前者结构化入 Obsidian，后者只出 SRT |
| 相关 | jiaozimianshi-jiaoan ↔ doubao-lesson-plan；computer-use-automation ↔ browser-use-automation；github-checkpoint-sync ↔ github-remote | 执行面/职责不同，标 `related` |

矩阵全文见 `skills-inventory.json` 的 `overlap_map` 与逐条 `overlap` 字段。

## 6. 脱敏与边界（AC-5）

- 公开内容仅含：技能名、简述、能力类别、哈希、状态、证据锚点、相对引用。
- 已剔除：真实绝对路径（正则替换为 `<private-path>`，含默认书库路径等）、注册表 `src` 字段、凭据、会话与知识资产、私有 Skill 正文。
- 校验方式：对 JSON 与日志做盘符路径、用户目录前缀与私有根目录三类模式扫描，命中 0；日志仅保留 `id + hash16 + 状态 + 相对引用`。
- 若某技能连名称也不宜公开，本轮未遇到必须匿名的条目；后续如需，可按 `anonymous:<capability-class>` 形式登记。

## 7. 按需查阅入口与增量 drift（AC-6）

只设计，不建定时任务：

1. 一次性盘点（可重复）：`python .ai/tasks/AH-SR-02/build_inventory.py`，输出覆盖 `skills-inventory.json`，纯只读。
2. 检索示例（本地，无网络）：
   - 按执行端：`jq '.skills[] | select(.executor=="doubao" and .origin=="user")' skills-inventory.json`
   - 按状态：`jq '[.skills[] | select(.availability=="installed_not_listed")] | length'`
   - 按能力关键词：`jq -r '.skills[] | select(.description|test("Obsidian")) | .id'`
3. 增量 drift：以 `hash_sha256` 为锚，重跑脚本后比对新旧 JSON：
   - 新增 → `id` 不在旧集合；删除 → 旧 `id` 不在新集合；变更 → 同 `id` 哈希不同。
   - 建议触发点：批次开始前手动执行一次，或由用户在需要时点名执行；**不注册 cron、不接生产同步**。
4. 上游依赖：`AH-SR-01` 未在公开 index 中，统一汇总待其批准后合并；届时只需把本清单按 `id` 关联，不改本文件。

## 8. 未覆盖与未知（诚实边界）

| 项 | 状态 | 原因 |
|---|---|---|
| 技能可否实际运行 | `UNKNOWN` | 未调用即验证会违反「不调用有副作用技能」约束 |
| 依赖是否齐备 | `UNKNOWN` | 未做依赖解析/安装探测 |
| 平台私有路由匹配规则 | `UNKNOWN` | 平台未披露，未反推 |
| 49 项未披露技能的可路由性 | `UNKNOWN` | 仅证明磁盘存在 |
| `_registry.json` 未覆盖的 108 项 | `unmapped` | 主副本只收共享技能 |
| `AH-SR-01` 统一汇总 | `pending-dependency` | 任务未创建/未批准 |

## 9. 可重复盘点方法

1. 枚举 `<doubao>/.skills` 与 `<doubao>/.user_skills` 下一级目录，要求存在 `SKILL.md`。
2. 解析 frontmatter（`name/description/version/dependencies`），计算 `SKILL.md` 字节 sha256。
3. 读 `ai-hub:skills/_registry.json`，按 `name` 关联 `hub/src/cat`；`src` 的哈希用于判定同内容。
4. 路径正则脱敏，输出 JSON；同步写日志（`id<TAB>hash16<TAB>availability<TAB>canonical_ref`）。
5. 统计口径：`catalog_listed` 取自本会话披露集合白名单，其余计 `installed_not_listed`。

脚本即 `build_inventory.py`（本任务路径内，未安装到任何系统位置）。

## 10. 验收对照

| AC | 满足情况 | 证据 |
|---|---|---|
| AC-1 | 已区分四态；可运行/缺依赖记 `UNKNOWN` 而非猜测 | §2、§8、`availability` 字段 |
| AC-2 | 复用 `_registry.json` 与历史文档；`Sync-Skills.ps1` 未执行；只读投影 | §3、JSON `source_of_truth` |
| AC-3 | 14+ 字段按稳定 ID 输出，缺失写 `UNKNOWN` | `skills-inventory.json`、日志 118 行 |
| AC-4 | 同名/共享/重复/互补矩阵，不自动覆盖分发 | §5、`overlap_map` |
| AC-5 | 脱敏扫描 0 命中；无正文、无凭据、无真实路径 | §6、日志 |
| AC-6 | 提供可重复入口、检索示例、drift 方法；无定时任务 | §7 |
| AC-7 | 独立分支、固定 SHA、无新增/安装 Skill、`main` 不变 | 回执 §固定 SHA |

## 11. 结果判定

建议结果 **PARTIAL**：盘点与投影交付完整（AC-1～AC-7 均按「只读 + 未执行」口径满足），但「已验证可运行」「依赖齐备」两类事实未取得，且统一汇总依赖未创建的 `AH-SR-01`。不宣称 PASS。
