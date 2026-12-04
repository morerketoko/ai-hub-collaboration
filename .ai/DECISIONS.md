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

## 待决

**P-01｜仓库身份**：~~名称/可见性/owner/远端/分支/范围待授权~~ → 已由用户 2026-11-28 授权：`ai-hub-collaboration`、**public**、`origin`、`main` + 任务分支。剩余待决：是否转为 private（改可见性属协议禁区，需用户单独明确）。

**P-02｜`E:\ob仓库` 处置**：已停写，上游裁定"保留原状、不删除、不合并、不移动"。**本轮按裁定：不动**。

**P-03｜是否给 DSH / Codex 分发 AI-Hub `shared` 技能**：上游裁定"暂不批量分发"，维持默认不做。

**P-04｜是否需要 `knap` / `defuddle` / `obsidian-headless`**：上游裁定"暂不安装"，相关能力继续用 `Search-Vault.ps1` / `New-CompassNote.ps1` 覆盖。

**P-05｜二进制/图片类证据如何同步**：上游裁定"暂不增加二进制证据通道"。当前证据只保留文本日志。


**D-11｜2026-12-04｜ChatGPT 与 Codex 共同规划，Codex 可动态修订任务计划**：用户明确决定 Codex 不再仅作为执行端，而是 AI-Hub 工程共同规划端与主执行端；Codex 可独立研究、拆分任务、在授权范围内调整执行计划、提出方案变更并向 ChatGPT 报告。ChatGPT 保留跨对话研究引导、独立判断与验收职责，双方保持证据驱动的讨论，不要求机械一致。新 Codex 工程任务建议使用 `planner: codex`、`planning_mode: COLLABORATIVE`、`reviewer: chatgpt`。计划调整不得单方面改变目标、授权范围、隐私/数据流向、预算、验收标准或重大风险；此类变化须形成 CHANGE_REQUEST 并由 issuer / user 正式批准。用户保留最终决策权；D-01…D-09 及既有任务授权不被追溯改变。
影响：按 `docs/collab/COLLAB_PROTOCOL_v1.3.md` 执行；协作任务在自己的 task 分支维护 PLAN.md，ChatGPT 可直接审阅并持续讨论；不合并 main、不扩大权限、不改变公开/私有数据边界。
