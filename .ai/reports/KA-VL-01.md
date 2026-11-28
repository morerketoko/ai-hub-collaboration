# KA-VL-01 执行报告

- 任务 ID / 轮次 / 执行时间：KA-VL-01 / R1 / 2026-11-28（Asia/Shanghai）
- 执行端：doubao（Windows 本机，git 2.47.1，gh 2.94.0，Python 3.12）
- 私有输入：`morerketoko/knowledge-atlas`（private）固定草案提交 `a161a69abefd36b892e4a28934d3f9bac30f4aaf`，blob `275e72fa686b53486907c90ae8b2ebe3b84696e6`
- 总体状态：**PARTIAL**（准备与隔离验证完成；真实单篇写入 BLOCKED，未发生任何真实写入）

## 1. 结论摘要

按 v1.2 CHECKPOINT 领取后，回读了固定草案提交/blob，确认其为刻意不可执行、未签名、未被 importer 扫描的 `.md`；复用 Registry AH-SR-02 登记的三个 Skill，对真实库做了只读查重，在完全合成的 Vault 中跑通单篇 create、字节一致、重复零写、目标已存在拒绝、父目录 junction 拒绝；并证明真实模式当前 fail-closed（`E_POLICY_ANCHOR`）。

真实单篇入库**未执行**：R2（KA-P20-01）仍为 CHANGES_REQUESTED，owner 仓外信任锚与批准未签发，且草案是主题研究型笔记而非逐字稿，分类例外需 owner 明确批准。单篇申请已在私有工作区拟定，公开侧仅保留脱敏状态。未启用生产 hook/调度，未做真实镜像推送，未改两仓 main。

## 2. 实际操作与变更

1. `git rev-parse <固定提交>^{commit}`、`git rev-parse <提交>:<草案路径>`：commit 与 blob 均与任务书一致。
2. 读取草案字节：6515 B、UTF-8 合法（3065 字符）、67 行、行尾换行、无 Tab；SHA256 已计算并与私有申请材料核对一致（公开不列值）。
3. `ls-tree` 确认草案以 100644 普通文件存放；`ka_changes.py` 的 `list_packages()` 只 glob `inbox/*.json`，该 `.md` 不可能被当作变更包执行。
4. `gh repo view` 返回 `isPrivate=true`、`visibility=PRIVATE`；`remote -v` 的 fetch/push 为唯一同一 URL。
5. 真实库只读查重：全库 4723 篇 `.md`，白名单根下 87 篇；标题/来源 BV 号/主题关键词命中 0；候选文件名大小写与 Unicode 冲突 0（口径为 title-only，不等于语义查重）。
6. 合成 Vault 预览：`ka_vl_synth.py` 6/6 PASS（见 §3、证据日志 §5）。
7. 真实模式 dry-run：exit 4 `E_POLICY_ANCHOR`，私有 HEAD 仍为 `9133126`，零写入。
8. 私有申请材料：`workspace/KA-VL-01-APPLY-REQUEST.md`（含拟定目标、内容 SHA256、change_id、固定实现、受控例外、独占窗口、写前后验证、失败停止与回滚）；未提交公开仓。

## 3. 验收矩阵

| AC | 结果 | 证据 |
|---|---|---|
| AC-01 固定私有分支与草案 SHA 回读、字节哈希确认 | PASS | 证据日志 §1：commit/blob 双一致，6515 B / UTF-8 / 67 行；SHA256 私有记录一致 |
| AC-02 实际 Skills 复用、真实库只读查重、候选格式/路径合规 | PASS | 日志 §2、§4：三个 Registry Skill 均存在并读取；4723 篇零命中；命名符合 `<标题>笔记.md`；语义查重标为未覆盖 |
| AC-03 隔离目录/合成 Vault 试验，无真实写入、无生产锚与调度 | PASS | 日志 §5：6/6 PASS（create 字节一致、重放零写、目标存在拒绝、junction 拒绝、沙箱独立）；§6 真实模式 fail-closed |
| AC-04 真实入库门禁检查、单篇 owner 审批申请，未批准则 BLOCKED | BLOCKED | 申请已私有拟定；R2 未通过、owner 锚/批准未签发、草案分类例外待批；真实写入 0 |
| AC-05 固定 SHA、脱敏报告、回执与远端回读 | PASS | 本报告 + RECEIPT + 证据日志；公开分支推送后 `ls-remote` 回读 |

## 4. 证据

| 类型 | 内容 |
|---|---|
| 只读 | 草案提交/blob/字节/编码/行数；Registry 条目；私有仓可见性与远端；真实库 4723 篇查重 |
| 合成 | 6 项隔离断言全部 PASS；合成数据与合成信任锚，真实草案未参与写入 |
| 真实门禁 | `round --dry-run` exit 4 `E_POLICY_ANCHOR`；HEAD 前后均为 `9133126` |
| 未变 | 真实 Vault 零写；私有 main、公开 main、其他任务分支未触碰；未启用调度/hook |
| 脱敏 | 公开仓不含私有路径、真实文件名/正文、内容哈希值、凭据、原始日志 |

## 5. 产出与 SHA

- 私有申请（不入公开仓）：`workspace/KA-VL-01-APPLY-REQUEST.md`
- 公有交付：`.ai/tasks/KA-VL-01/RECEIPT.md`、`.ai/reports/KA-VL-01.md`、`.ai/evidence/ka-vl-01-validation.log`
- 公开成果提交：见 `RECEIPT.md` 的 `artifact_sha`
- 固定输入：草案 `a161a69` / blob `275e72f`；私有基线 `9133126`

## 6. 未完成 / 边界

| 项 | 原因 |
|---|---|
| 真实单篇 create | BLOCKED：R2 CHANGES_REQUESTED + owner 仓外锚/批准缺失 + 分类例外待批 |
| 语义查重 | 现行 `dup_check=title-only`，仅标题/关键词级；语义判重需 owner 独占窗口人工阅读 |
| 真实导出/镜像推送/调度 | 明文禁止，未执行；video-note-exporter §8 自动同步未调用 |
| 分类适配 | 草案含 `#视频笔记` 与一个视频来源，但无字幕/时间轴；按该 Skill 规则不得编造锚点，故保留研究笔记形态，等待 owner 裁定目录 |

## 7. 同步状态

- 本地提交：是（仅 `.ai/` 允许路径，显式 `git add --`）
- 远端推送：是（公开 `task/KA-VL-01`，`ls-remote` 回读一致）
- 生产：未启用；两仓 `main`、真实 Vault、私有草案提交均未改
- 回滚：删除本任务新增的 `.ai/` 文件并提交即可；无真实数据需回滚
