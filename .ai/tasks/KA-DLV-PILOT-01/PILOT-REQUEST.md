# KA-DLV-PILOT-01 单篇真实视频笔记试运行申请

状态：**待批准**（本文件只申请第 1 篇，不构成上传，不自动扩大）
提交端：doubao；提交时间：2026-11-28（Asia/Shanghai）

## 1. 申请范围

- 篇数：**仅 1 篇**真实视频笔记；完成并人工验收后才讨论“后续最多 3 篇”（需另行批准）。
- 类型：仅全文 Markdown 视频笔记（`class=fulltext`，命中 `video_note_dirs`）。
- 入口：只走全文入口；**不启用 metadata/结构入口**（附件正文不读、不推）。
- 候选：由用户在本地指定（文件名与正文不出现在公开仓）。本任务未读取、未摘录任何真实笔记内容。

## 2. 目标与固定基线

| 项 | 值 |
|---|---|
| 私有仓 | `morerketoko/knowledge-atlas`（private） |
| 目标分支 | `task/KA-DLV-PILOT-01`（专用试运行分支） |
| 固定基线 | `262e1e1f97aa2a7f2e8c89f18215693c394cdba7`（R2 已验收实现） |
| 验证过的实现 head | `09dc5651cb7673494ee3a32407324fd190360129`（含合成单篇闭环） |
| 禁止分支 | `main`、`delivery/notes-20261128` |
| 策略 | `config/ka-dlv-policy.json`（`ka-dlv-policy-v2`，default deny） |

## 3. 触发与运行方式

- 触发：**手动单次执行**，一条笔记一次调用；不注册 hook、不启用 15 分钟生产调度、不加系统计划任务。
- 会话：在**隔离新会话**（干净上下文、只读加载现有 Skill 副本）中执行；不复制生产 Skill、不改生产配置。
- 并发：同一时刻只允许一个投递进程；`state/ka-dlv.lock` 冲突即退出（`SKIP_LOCKED`）。
- 授权参数：`--allow-repo morerketoko/knowledge-atlas`、`--branch task/KA-DLV-PILOT-01`、
  `--authorize-branch task/KA-DLV-PILOT-01`、`--base 262e1e1…`、`--push`、`--settle 0`。

## 4. 预检（任一不通过即停止）

1. `gh api repos/morerketoko/knowledge-atlas` → `private=true`、`archived=false`、身份为已授权账号。
2. 远端 head 与 `--base` 关系可解析，`AHEAD ≤ 5`（不放宽）。
3. 源文件：存在、≤1 MB、UTF-8、非符号链接、非预留名、路径在 `video_note_dirs` 内。
4. 内容审查：H1×1、≥1 个 H2、锚点格式一致；凭据/隐私/链接/属性扫描零命中。
5. 暂存与索引：只暂存本次路径，逐条核对 staged blob 与工作区字节一致；无他端改动被夹带。
6. 发布前 diff 确认：仅本次镜像 + 必要索引变化，无真实源新增内容、无 `manifests` 夹带。

## 5. 远端回读（交付判定）

- 推送固定 commit（非可变 HEAD），观察 `ls-remote` head 必须等于该 commit。
- `fetch` 后 `rev-parse FETCH_HEAD` 取确切对象；`remote_confirm` 比对同一 commit 内目标正文 SHA256
  与 `indexes/knowledge.json` 记录（`mirror_path`/`sha256`/`state=retained`）。
- 三项全部一致才记 `DELIVERED`；任一漂移/不一致 → 事件保留、不确认、立即停止。

## 6. 异常立即停止条件

`mass_missing`、`exposure`、`needs_manual`、`queue_corrupt` 任一命中即写 `state/halt.json` 并停轮次；
非快进（`E_NON_FAST_FORWARD`）、身份失败（`E_IDENTITY_*`）、URL/分支未授权（`E_PUSH_URL_*`、`E_BRANCH_*`）、
仓库公开或归档（`E_REPO_PUBLIC`、`E_REPO_ARCHIVED`）、远端不可达（`E_REMOTE_UNREACHABLE`）一律零推送停止。
HALT 只能人工清除（`--clear-halt`），不得自动继续。

## 7. 回滚

- 事务失败：`_rollback` 只撤销本次提交、只恢复本次触碰文件，保留他端暂存。
- 推送后发现异常：`git revert <投递提交>` 生成反向提交（不强推、不删历史）；索引条目转 `quarantined`。
- 分支级回退：需上游书面授权后 `reset --hard 262e1e1…` 并同步远端；本申请默认不执行。

## 8. 时窗

- 单篇窗口：批准后 **24 小时内**完成一次手动投递与回读；超时未执行则申请失效，需重新确认。
- 执行后 30 分钟内给出：投递提交 SHA、远端 head SHA、正文 SHA256、索引记录、异常码（如有）。

## 9. 批准项（需用户/上游逐项确认）

- [ ] 批准在 `task/KA-DLV-PILOT-01` 上传**1 篇**真实视频笔记（用户本地指定候选）。
- [ ] 批准使用真实 gh 身份与真实私有远端（不使用测试桩、不用本地裸仓冒充）。
- [ ] 认可“历史扫描只覆盖待推送范围”的发布口径。
- [ ] 明确：不启用生产 Skill、不注册 hook、不启用 15 分钟调度、不改 `main`、不合并、不强推。
- [ ] 明确：试运行期间公开仓只出现脱敏参数与本申请，不出现真实文件名、正文或私人路径。
