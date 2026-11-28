# KH-READY-01 执行报告 · 使用准备（一次性收尾）

- 任务 `KH-READY-01`，issuer `chatgpt`，executor `doubao`，分支 `task/KH-READY-01`，base `3992c57d`
- 自报结果：**PARTIAL**（规则候选与笔记入口核实完成；"全新会话"无真实证据）
- 未开发新工具、未写任何 Vault、未上传真实包

## 1. 新会话事实（先说清楚）

**不是全新会话。** 本次仍是同一会话的延续，上下文里保留了 KH-PILOT-01 / KH-SETUP-01 / KH-PILOT-02 的执行记录。所以 AC-01 记 **BLOCKED**，不用同会话自述冒充新会话。

## 2. 既有固定合成包：只读领取成功

先确认继承的记录就是上游发布的那一份（`PUBLISH-RECORD.json` blob `0b3a216f…` 与发布头 `ef4fd6f7` 完全一致），私有分支头 `3e1fe0eac9fec28d7d79f60b58939fefc3e54306` 与任务书固定值一致，然后执行任务指定命令：

```text
pwsh .ai/tasks/KH-PILOT-01/tools/kh-read.ps1 -TaskId KH-PILOT-02 -Record .ai/tasks/KH-PILOT-02/PUBLISH-RECORD.json
→ payload 1183B / 2b539242…071211；envelope 1269B；ALLOW|OK；exit 0
```

真实 Vault 零写入（4723 篇未变），KG 与反向导入零接触。

## 3. 私有仓规则修订候选

- 位置：`morerketoko/knowledge-handoff`
- 分支：`task/KH-READY-01`，从固定基线 `25f0139` 派生（**不改 main**）
- 候选 commit：**`b4d36301e512caa0cc415bbd776f6219e501eaca`**
- 仅两文件：`README.md`、`AGENTS.md`，`46 insertions / 25 deletions`
- 门禁实跑：`precheck` PASS（exit 0）、`history-scan` `checked 2 commit(s) -> clean`（exit 0）、push 后 `ls-remote` 回读一致
- main 仍 `25f0139`；未改可见性、未加协作者、未上传任何包

口径改动只四条：

1. **允许**经任务授权的上游整理/创作私有 Markdown/JSON 知识包；**禁止**镜像、导出副本、原始日记、凭据、个人路径。真实正文/文件名/哈希/信封留私有侧，公开侧只出现任务 ID、包 ID 与合成件哈希。
2. **取消"强制 orphan"**：允许从经批准的规则基线派生 `task/<id>`，只写该任务 `packages/<id>/`，不继承其他任务包。规则基线只有本类专项任务可改这两份说明，且须上游验收后才生效。
3. 领取只读；**独立获准**的普通本地笔记 Skill 可在明确目标下新增笔记，这不等同从 Atlas 镜像回灌；不覆盖/删除既有文件、不碰 KG 历史与调度。
4. 保留内容检查、固定 commit、字节与完整哈希、回读；原生门禁**必须实跑**，跑不了就注明没跑，不得用哈希冒充。

## 4. 本地笔记入口（只读核实，未试写）

| 项 | 实际结论 |
|---|---|
| 技能入口 | `obsidian-markdown`（用户级 Skill）：frontmatter 属性、wikilink、embed、callout、block id 全覆盖 |
| 相关技能 | `obsidian-bases`（.base 视图）、`ebook-to-obsidian`（书→纯文本归档） |
| 本地规范 | 库根**没有** AGENTS.md / CLAUDE.md，只有 Gitee 默认 README；实际约定在 `03 模板/`（双面笔记=permanent-note + 核心观点 + 关联；日记模板；各题型错题模板，均 Templater `<% %>` 语法） |
| 能否独立新增 | 能。可不经 Atlas 在授权目录新建 .md，带 frontmatter/标签/双链，回读即读回比对 |
| 最小用法 | 选目标目录 → 按 `03 模板` 同构写 frontmatter（tags/created）→ 正文用 `## 核心观点` + `## 相关链接` → 用 `[[]]` 连已有笔记 → 读回校验 |
| 阻塞 | 本任务只授权"只读核实"，未授权对真实库试写；真实入库仍需单包目标授权（目录、命名、是否允许同名处理） |

## 5. 验收矩阵

| AC | 结果 | 依据 |
|---|---|---|
| 全新真实会话仅凭任务 ID 取包，exit 0，哈希一致 | **BLOCKED** | 本次为延续会话；链路本身已复现成功 |
| 私有规则候选固定提交，解决"真实产出 vs 干净基线"冲突；只读核对本地笔记新增入口 | PASS | 候选 `b4d3630`（2 文件 diff、main 未动、双门禁 PASS）；笔记入口见 §4 |
| 简短回执记录固定 SHA、实际结果与唯一阻塞，不开发不重跑 | PASS | 本回执 |

## 6. 唯一阻塞

**需要一次真实新会话**（用户新开对话只发 `领取并执行 KH-READY-01` 或 `领取并执行 KH-PILOT-02`）才能把 AC-01 从 BLOCKED 变成有证据；其余均已完成。

## 7. 下一步（上游决定）

验收 `b4d3630` 后，以其为规则基线发布首个真实知识包到 `packages/<task-id>/`，再由本地按 §4 的最小用法在授权目录新增笔记并回读。本次未触真实资产。
