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

## 待决

**P-01｜仓库身份**：~~名称/可见性/owner/远端/分支/范围待授权~~ → 已由用户 2026-11-28 授权：`ai-hub-collaboration`、**public**、`origin`、`main` + 任务分支。剩余待决：是否转为 private（改可见性属协议禁区，需用户单独明确）。

**P-02｜`E:\ob仓库` 处置**：已停写，上游裁定"保留原状、不删除、不合并、不移动"。**本轮按裁定：不动**。

**P-03｜是否给 DSH / Codex 分发 AI-Hub `shared` 技能**：上游裁定"暂不批量分发"，维持默认不做。

**P-04｜是否需要 `knap` / `defuddle` / `obsidian-headless`**：上游裁定"暂不安装"，相关能力继续用 `Search-Vault.ps1` / `New-CompassNote.ps1` 覆盖。

**P-05｜二进制/图片类证据如何同步**：上游裁定"暂不增加二进制证据通道"。当前证据只保留文本日志。

