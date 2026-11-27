# DECISIONS

已定事项（有依据、不再重复讨论）与待决事项（须上游或用户拍板）分开记。
每条格式：编号 / 日期 / 决策 / 依据 / 影响面。

## 已定

**D-01｜2026-11-28｜主库为 `E:\ob`**
用户裁定。`E:\ob`（20,643 文件 / 2.67 GB）为唯一主库；`E:\ob仓库` 停止写入，文件未动。
影响：Codex `enquire` 已改指 `E:/ob` + `ob-main.fts5.db`；任何写库操作只走 `E:\ob`。

**D-02｜2026-11-28｜继承 DSH 检查点协议，不另写一套**
`github-checkpoint-sync`（AI Workflow v1.1）为唯一权威：9 条铁律、S0–S6 流程、退出码 0/2/3、STATE/REPORT 模板、短交接格式。
影响：本仓库的 `.ai/` 结构、报告节次、状态词表全部照此执行；新增能力只放在适配层。

**D-03｜2026-11-28｜独立协作目录，不做整库镜像**
`F:\AI-Hub` 不整体 `git init`；另建 `F:\AI-Hub\collab\ai-hub-collaboration`，用白名单挑选文件。
影响：AI-Hub 的 `memory\`、`backups\`、`test-workspace\`、`skills\`（140 文件）永不进入仓库。

**D-04｜2026-11-28｜门禁复用 precheck，仅新增文件级白名单**
上游 precheck 的 scope 只吃目录前缀，根文件（README/HANDOFF/.gitignore）永远判越界。适配 fork 只加"精确文件条目"一种匹配，其余检查逐字保留，退出码语义不变。
影响：上游原文仍作为并行校验（子集场景 exit 0 对拍）；fork 对全量门禁负责。

**D-05｜2026-11-28｜首轮不传 `ASSET_MANIFEST.json`**
该文件 127,608 B，含三端全量文件路径与清单，属于"能不用就不用"的暴露面；上游验收 9 份 md 已足够。
影响：若上游需要可复算清单，另出一份只含计数与 SHA 的摘要。

**D-06｜2026-11-28｜默认 `SYNC = NONE`**
无任务 + 无授权 = 不 commit 到远端、不 push。脚本对 `-Push` 要求 `-AllowPush` + `-Remote` + `-Branch` + `-AuthorizedRepoUrl` 四者齐全且 URL 逐字相同。
影响：任何"顺手同步"都做不到——这是设计意图。

**D-07｜2026-11-28｜上传前必须过脱敏脚本**
`sanitize-for-upload.ps1` 对 9 份材料做绝对路径/邮箱/凭据细节替换，落盘后复核残留，命中即 exit 3。
影响：本轮 14 处替换，残留 0。

**D-08｜2026-11-28（AH-P12-01）｜提交只从索引生成，禁止 `--only` / `-a`**
`git commit --only <paths>` 的语义是"用工作区这些路径的当前内容提交"，会使 precheck 的检查失效（沙箱已复现）。新规则：提交命令不带 pathspec；提交前记录索引 blob hash，提交后逐文件比对；precheck 之后索引若有变动（TOCTOU）一律 exit 5。
影响：提交内容必然等于被检查内容；工作区未暂存的改动不会被顺带提交。

**D-09｜2026-11-28（AH-P12-01）｜推送前必须过未推送历史检查**
`checkpoint-sync.ps1 -Push` 在 push 前强制调用 `history-scan.ps1` 检查 `base..HEAD`（首次推送=全历史），基线由 `ls-remote` 解析；基线不明/解析失败 → exit 2 停止推送。
影响：`git add` 干净但历史里留过敏感文件的情形不再能推出去；退出码语义定为 `2 = 无法判定`、`3 = 有命中`。

**D-10｜2026-11-28（AH-P12-A）｜任务生命周期与验收结果分成两个字段**
`status`（PENDING/CLAIMED/RUNNING/SUBMITTED/REVIEWING/ACCEPTED/CHANGES_REQUESTED/BLOCKED）只表示流程位置；`result`（PASS/PARTIAL/FAIL/BLOCKED）只表示质量结论。二者正交，`ACCEPTED + PARTIAL` 合法。`ACCEPTED` / `CHANGES_REQUESTED` 只能由 issuer 写，执行端不得自判。
影响：任务状态不再被验收结果冒名；历史任务（AH-P11-01、AH-P12-01）按映射表视为 `ACCEPTED`，不回填状态机。

**D-11｜2026-11-28（AH-P12-A）｜任务层用脚本约束，检查点层不改**
新增 `adapters/shared/taskctl.ps1` 承担建单/领取/流转/校验/索引；`github-checkpoint-sync` 的 precheck、history-scan、提交与推送语义一律不动。R2/R3 继续在编排层解决（复用 `history-scan.ps1` 与 push URL 校验），不改 `precheck.ps1` 的通过条件；R5 用“必须 `-Command` + 数组字面量”的调用规范规避，而不是改参数绑定。
影响：两端 Skill 保持同源；任务态迁移不牵动门禁；协议 v1.1 可被 DSH/Codex 直接沿用。

**D-12｜2026-11-28（AH-P12-A-R1）｜三个 SHA 各有职责，回执不得自引用**
`artifact_sha` = 成果提交（交付物所在 commit，必须是交付分支祖先）；`receipt_sha` = 回执所在提交，**只能由外部（`TASK.md`）记录**；`remote_head_sha` = 推送后的观测值，仅留证。`head_sha` 降为 `artifact_sha` 的兼容别名，两者同现必须相等。`submit` 先校验后改状态：伪造、非祖先、回执字段不符、回执 blob 过期（指向旧版回执）一律 exit 4 且保持 RUNNING。
影响：解决"回执里的 SHA 只能指向自己之前的提交、却没人记录回执提交本身"的断链；`artifacts[]` 与审查基线都锚在 `artifact_sha` 上，不再随 HEAD 漂移。

**D-13｜2026-11-28（AH-P12-A-R1）｜fetch 与 push URL 不一致一律阻塞，不留例外开关**
原实现只打印 WARN。R1 改为 `E_URL_MISMATCH` exit 4（fetch URL 缺失同样阻塞），且**不提供** `-AllowFetchPushMismatch` 之类的免责参数。
影响：杜绝"以为推 A、实际推 B"；代价是 fetch/push 分开配置的仓库不能直接推，必须先把 remote 配好。取舍理由：安全约束宁紧不松，例外只在人工审查层面讨论。

**D-14｜2026-11-28（AH-P12-A-R1）｜CHECKPOINT 领取先同步、NONE 只保证本地**
`sync_mode=CHECKPOINT` 的任务，`claim` 必须带 `-SyncVerified` 且 `HEAD == <remote>/task/<id>`；`NONE` 任务不做门禁。不引入锁服务、不加文件锁，并发冲突靠分支、领取人与同步回读发现；推送被拒（non-fast-forward）即停，记录远端 SHA，不 force。
影响：双 clone 并发测试可稳定复现 `E_SYNC_REQUIRED` / `E_SYNC_STALE` / `E_STATE` 三种拒绝；`NONE` 的跨端并发保护缺口被显式写入协议，而不是假装有锁。

**D-15｜2026-11-28（AH-P12-A-R1）｜`history-scan.ps1` 无共享原件，不新建、不覆盖**
裁定 2 允许"版本对比与回归后回流共享原件"。实测 `F:\AI-Hub\skills\shared\github-checkpoint-sync`（含 `scripts/` 与 SKILL.md 引用）与 `F:\DSH\home\skills\github-checkpoint-sync` 均**不存在** `history-scan.ps1`，回流无目标。决定：在共享技能里**不创建**该脚本（避免顺手扩容共享层），保持 `adapters/doubao/history-scan.ps1`（`1EA52BA2…`）为唯一实现，并在 `DSH_ADAPTER_NOTES.md` §5 写明 DSH 直接调用、不复制。
影响：共享层职责不变；若上游要把它升为共享脚本，需要单独任务与注册表变更，不在本轮擅自做。

## 待决

**P-01｜仓库身份**：~~名称/可见性/owner/远端/分支/范围待授权~~ → 已由用户 2026-11-28 授权：`ai-hub-collaboration`、**public**、`origin`、`main` + 任务分支。剩余待决：是否转为 private（改可见性属协议禁区，需用户单独明确）。

**P-02｜`E:\ob仓库` 处置**：已停写，上游裁定"保留原状、不删除、不合并、不移动"。**本轮按裁定：不动**。

**P-03｜是否给 DSH / Codex 分发 AI-Hub `shared` 技能**：上游裁定"暂不批量分发"，维持默认不做。

**P-04｜是否需要 `knap` / `defuddle` / `obsidian-headless`**：上游裁定"暂不安装"，相关能力继续用 `Search-Vault.ps1` / `New-CompassNote.ps1` 覆盖。

**P-05｜二进制/图片类证据如何同步**：上游裁定"暂不增加二进制证据通道"。当前证据只保留文本日志。


## 追加（AH-P12-D，2026-11-28）

**D-16｜常驻规则只走"偏好记忆"通道**：不新建伪 `AGENTS.md`（无证据会被加载）。规则拆 5 条、每条 ≤50 字，只写工程约束，不复制协议全文；写入前备份、写入后可逐条 deactivate。理由：这是唯一经实测确认"每次新会话注入"的可写通道。

**D-17｜领取必须实时核验远端**：`-SyncVerified` 之外，`claim` 内强制 `git ls-remote --heads`，与本地跟踪引用不一致即 `E_SYNC_STALE`，无法核验即 `E_SYNC_UNVERIFIED`。理由：跟踪引用可过时，AC-07 的"同一基线竞争"要求领取前看到真实远端头；不引入锁服务。

**D-18｜共享脚本统一带 UTF-8 BOM**：`adapters/shared/` 下的中文 `.ps1` 一律存 BOM，保证 5.1 解析正确；DSH 已安装副本不动，缺口写进 `DSH_ADAPTER_NOTES.md`。理由：无 BOM 时 5.1 按 ANSI 解码，实测 35/13 个解析错误。