# HANDOFF — 需要上游审查与决策

- 任务：`AH-P11-01`（AI-Hub Phase 1.1：继承 GitHub 检查点协作机制）
- 执行端：豆包工作（Windows 本机，完全访问模式）
- 更新时间：2026-11-28T01:00+08:00
- 总体状态：**PARTIAL**（`AC-1…AC-13`：PASS 12 / PARTIAL 1 / BLOCKED 0；已按授权推送，`SYNC = CHECKPOINT`）

## 1. 本轮做完了什么（上游可直接读）

1. **继承而非重写**：`github-checkpoint-sync` 原文（9 条铁律 + S0–S6 + 退出码 0/2/3 + STATE/REPORT 模板）逐条照做；`SKILL.md` SHA256 与 DSH 源一致，未改一字。
2. **豆包可调用**：该 Skill 已装入豆包 `.user_skills\github-checkpoint-sync`（字节一致，含 `references\`、`scripts\`），另有适配层 `F:\AI-Hub\adapters\doubao\`。
3. **门禁可跑**：上游 `precheck.ps1` 原文与适配 fork 均在本机实测通过（exit 0）；负向用例（`.env`、越界文件、未授权推送）分别返回 3 / 3 / 4。
4. **材料脱敏**：Phase 1 九份材料生成上传副本，14 处替换（用户目录绝对路径、邮箱、凭据细节），落盘后残留复核 0 命中。
5. **本地检查点已就绪**：白名单 13 个文件，本地 commit 已完成，**未配置远端、未推送**。

## 2. 需要上游处理（按优先级）

1. **确认验收口径**：Phase 1 统计原写"15 项 / PASS 12 / PARTIAL 1 / BLOCKED 1"（合计 14，自相矛盾）。已按真实记录改为 **16 行证据（T1–T16）：PASS 14 / PARTIAL 1 / BLOCKED 1**，另追加复验 T17–T19 全 PASS。请确认此口径，或指定你要求的口径。
2. **Phase 1 九份材料是否够验收**：见 `docs/phase1/`。`ASSET_MANIFEST.json`（127 KB 全量路径清单）按 D-05 **未上传**；如需，改出只含计数与 SHA 的摘要。
3. **阻塞项 BLOCKED 是否接受**：T6「把自定义 MCP 接进豆包」在平台层无注册入口，已用 `Search-Vault.ps1` + `New-CompassNote.ps1` 等价替代并实测通过。是否需要另设方案。
4. **PARTIAL 项**：T13 客户端重启后技能持久化，需重开会话确认；本轮不重启（会中断执行）。

## 3. 授权与推送（已完成）

用户授权项（2026-11-28 01:45 确认）：仓库名 `ai-hub-collaboration`、**可见性 public**、远端 `origin`、分支 `main` + 每任务分支 `task/AH-P11-01`、上传范围 = 9 份材料 + `.ai/` 状态与证据 + 适配层脚本 + 资产清单摘要。

执行结果：`gh repo create --public` exit 0 → `checkpoint-sync.ps1 -Push -AllowPush ...` exit 0（`* [new branch] HEAD -> main`）→ `ls-remote` 复核一致；任务分支 `task/AH-P11-01` 同步推送。全程未用 `git add -A`、未强推、未改可见性。

回填提交：首次推送后把 `REPORT` 的 AC-12/AC-13 更正为 `PASS`、`STATE` 更新为推送后状态、`HANDOFF` 补固定链接，作为 `f94a6b2` 二次推送（`1493dcf..f94a6b2`，precheck PASS，`ls-remote` 复核 `main` 与 `task/AH-P11-01` 同指该提交）。

注意：仓库为 **public**，本端按公开标准做了一遍可见性预检（用户名绝对路径 / 邮箱 / 令牌 / 私钥 / Cookie 头 → 命中 0），含本机用户名路径的 `obsidian-env.md` 未入仓。

## 4. 数据边界（本轮实际执行）

| 项 | 处理 |
|---|---|
| AI-Hub `memory\` | 未纳入白名单，未暂存 |
| 真实 Obsidian 库 `E:\ob` | 只读核对，未写入 |
| 会话数据库 / Cookie / auth.json | 未读取、未复制 |
| 凭据 | 报告中仅"登记存在性"，脚本已替换凭据细节 |
| 二进制 / 图片 / 压缩包 | 门禁默认拦截，本轮无此类文件 |

## 5. 待决问题（不需本轮答复，但需登记）

- `E:\ob仓库`（已停写）归档 / 只读保留 / 删除——未定。
- 是否给 DSH / Codex 分发 AI-Hub `shared` 技能——当前默认不做。
- `knap` / `defuddle` / `obsidian-headless` 是否补装——未定，相关技能标 `BLOCKED-DEP`。
- 二进制类证据（截图）如何同步——上游 precheck 无豁免机制，需上游另设授权路径。

## 6. 固定链接（内容提交，不用会变的分支链接）

仓库：https://github.com/morerketoko/ai-hub-collaboration

```
report    https://github.com/morerketoko/ai-hub-collaboration/blob/f94a6b29f04cd6926ec79fe348edb66c56e5e775/.ai/REPORT.md
state     https://github.com/morerketoko/ai-hub-collaboration/blob/f94a6b29f04cd6926ec79fe348edb66c56e5e775/.ai/STATE.md
decisions https://github.com/morerketoko/ai-hub-collaboration/blob/f94a6b29f04cd6926ec79fe348edb66c56e5e775/.ai/DECISIONS.md
archive   https://github.com/morerketoko/ai-hub-collaboration/blob/f94a6b29f04cd6926ec79fe348edb66c56e5e775/.ai/reports/AH-P11-01.md
phase1    https://github.com/morerketoko/ai-hub-collaboration/tree/f94a6b29f04cd6926ec79fe348edb66c56e5e775/docs/phase1
adapters  https://github.com/morerketoko/ai-hub-collaboration/tree/f94a6b29f04cd6926ec79fe348edb66c56e5e775/adapters/doubao
evidence  https://github.com/morerketoko/ai-hub-collaboration/tree/f94a6b29f04cd6926ec79fe348edb66c56e5e775/.ai/evidence
summary   https://github.com/morerketoko/ai-hub-collaboration/blob/f94a6b29f04cd6926ec79fe348edb66c56e5e775/docs/manifest/ASSET_MANIFEST.summary.json
本文件    https://github.com/morerketoko/ai-hub-collaboration/blob/f94a6b29f04cd6926ec79fe348edb66c56e5e775/HANDOFF.md
```

说明：链接指向 `f94a6b2`（含回填的提交），`REPORT` / `STATE` / 归档副本在该提交里均为更正后的版本。本文件只能指向"上一个提交"的自引用限制不适用于 REPORT/STATE，仅 §6 本行所述链接表随末次提交微调——因此以 `task/AH-P11-01` 分支头为准读取 §6。

本地位置：`F:\AI-Hub\collab\ai-hub-collaboration\`（白名单与门禁脚本 `F:\AI-Hub\adapters\doubao\checkpoint-sync.ps1`）。
