# KH-READY-01 · 脱敏验证记录

- 时间 2026-11-28（UTC+8）｜执行端 doubao｜真实 GitHub + 本机 PowerShell 7.6.4 / git 2.47.1.windows.2
- 脱敏：本地路径以 `<local-clone>` 表示；不含账号、凭据、私人知识正文、真实包标识

## 1. 领取

[01] clone --branch task/KH-READY-01 <collab-repo> <local-clone>  → head=50d2483 == origin（一致）
     base_commit 3992c57d 为 HEAD 祖先
[02] claim -SyncVerified → "sync verified: HEAD == refs/remotes/origin/task/KH-READY-01"
     push 50d2483..3042331，ls-remote 回读 3042331 == 本地 HEAD

## 2. 新会话事实（诚实标注）

[03] 本次仍是**同一会话的延续**（上下文包含 KH-PILOT-01 / KH-PILOT-02 / KH-SETUP-01 执行记录），
     不是全新会话 → AC-01 不记完成，不冒充。

## 3. 既有固定合成包只读领取

[10] 继承记录一致性：HEAD 内 `.ai/tasks/KH-PILOT-02/PUBLISH-RECORD.json` blob = 0b3a216f…
     上游发布版本（ef4fd6f7）同文件 blob = 0b3a216f…  → 完全一致                     PASS
[11] 私有分支 task/KH-PILOT-02 头 = 3e1fe0eac9fec28d7d79f60b58939fefc3e54306（== 任务书固定值）  PASS
[12] pwsh .ai/tasks/KH-PILOT-01/tools/kh-read.ps1 -TaskId KH-PILOT-02 \
        -Record .ai/tasks/KH-PILOT-02/PUBLISH-RECORD.json                          exit=0
     payload|packages/kh-pilot-02/SYNTHETIC-ch-02.md|bytes=1183|sha256=2b539242…071211
     envelope|SYN-CH-02|class=SYNTHETIC|expires=2026/12/5 23:59:59
     ALLOW|OK|read-only fetch verified                                              PASS
[13] 真 Vault: 零写入（.md 计数 4723 未变）；KG 与反向导入零接触                     PASS

## 4. 私有仓规则修订候选

[20] 基线：knowledge-handoff main = 25f0139526b94e0bd9b4fc548ddde6d2a8f8f327（未改动）
[21] 分支：task/KH-READY-01，从基线派生（非 orphan；不继承其他任务包）              PASS
[22] 变更：仅 README.md + AGENTS.md，2 files changed, 46 insertions(+), 25 deletions(-)
[23] precheck -AllowPath @('README.md','AGENTS.md') → RESULT: PASS                     exit=0
[24] history-scan -Branch task/KH-READY-01 → checked 2 commit(s) -> clean               exit=0
[25] push → ls-remote task/KH-READY-01 = b4d36301e512caa0cc415bbd776f6219e501eaca（== 本地 HEAD）
[26] 推送后 main 仍 25f0139；未改可见性、未加协作者、未上传任何包                       PASS
[27] 候选 commit：b4d36301e512caa0cc415bbd776f6219e501eaca（待上游验收，尚非正式规则）

口径改动（仅两处文件）：
  a. 允许经任务授权的上游整理/创作私有包；禁止镜像、原始日记、凭据、个人路径；真实正文/文件名/哈希/信封留私有侧
  b. 允许从经批准规则基线派生 task/<id>（取消"强制 orphan"），仅写 packages/<id>/
  c. 领取只读；独立获准的本地笔记 Skill 可新增（不覆盖/删除、不触 KG 历史与调度）
  d. 保留内容检查、固定 commit、字节与哈希、回读；原生门禁须实际运行，不得代跑自报

## 5. 本地笔记入口（只读核实，未试写）

[30] 技能：`obsidian-markdown`（用户级 Skill）——创建/编辑 Obsidian 风格 Markdown
     （frontmatter 属性、wikilink、embed、callout、block id）；另有 `obsidian-bases`、`ebook-to-obsidian`
[31] 本地库：`<real-vault>` 有 `03 模板/`（双面笔记、日记模板、错题模板等，Templater 语法 `<% %>`、
     tags 属性）、`Knowledge Garden/`（含 state/queue 等，禁止触碰调度）
[32] 实际规则文件：库根无 AGENTS.md / CLAUDE.md；仅 README.md（Gitee 默认模板，无实质规范）→ 规范以模板与用户偏好为准
[33] 结论：可在授权目标内独立新增笔记（不经 Atlas），支持 frontmatter/标签/双链/关联检索；回读=读回文件比对
[34] 阻塞：本任务只授权"只读核实"，未授权对真实库试写；真实入库需单包目标授权（目录、命名、是否允许覆盖）

## 6. 未完成

[40] 真实全新会话（需用户新开会话）
[41] 规则候选的正式生效（待上游验收）
[42] 真实知识包首次交付（待规则基线批准）
