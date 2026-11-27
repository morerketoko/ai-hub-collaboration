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

## 待决

**P-01｜仓库身份**：名称（候选 `ai-hub-collaboration`）、可见性（建议 private）、owner、远端名（建议 `origin`）、默认分支（建议 `main`）、上传数据范围——须用户明确授权后才能创建/推送。

**P-02｜`E:\ob仓库` 处置**：已停写。归档到备份盘、保留只读、或删除，三选一未定。

**P-03｜是否给 DSH / Codex 分发 AI-Hub `shared` 技能**：当前默认不做（避免污染原生目录）。若做，需先有回滚清单。

**P-04｜是否需要 `knap` / `defuddle` / `obsidian-headless`**：三项 CLI 未安装，相关技能标 BLOCKED-DEP；是否补装未定。

**P-05｜二进制/图片类证据如何同步**：上游 precheck 默认拦截二进制且无豁免机制。若后续需要提交截图类证据，需上游另设授权路径，本端不自作主张。
