# AH-P13-C · 隐私脱敏修订（R1）

- task_id: `AH-P13-C`（issuer `chatgpt` / executor `dsh`）
- revision: R1，回应 `REVIEW.md`（`verdict: CHANGES_REQUESTED`）的安全优先项
- 范围: 本任务分支 `task/AH-P13-C`，公开可见；不涉及 `main`
- 结论: 本任务**新增**的三个文件已完成脱敏重写；**既有历史提交**中的本机路径未改写，需 owner 决策。凭据类内容 0 命中，也未读取任何凭据。

## 1. 泄露范围

按对象分两类，处置不同：

| 类别 | 文件 | 路径命中 | 处置 |
|---|---|---|---|
| 本任务新增（R0 提交带入） | `.ai/reports/AH-P13-C.md` | 8 行 | R1 已重写为占位符 |
| 本任务新增（R0 提交带入） | `.ai/evidence/AH-P13-C-validation.log` | 10 行 | R1 已重写为占位符 |
| 本任务新增（R0 提交带入） | `.ai/tasks/AH-P13-C/incremental-proposal.md` | 2 行 | R1 已重写为占位符 |
| 本任务新增 | `.ai/tasks/AH-P13-C/RECEIPT.md` | 0 | 无需处置 |
| 既有（早于本任务，继承自 base 分支） | `.ai/DECISIONS.md`、`.ai/PROJECT.md`、`.ai/REPORT.md`、`.ai/STATE.md` | 6 / 7 / 11 / 3 行 | 未处置，属历史公开内容 |
| 既有 | `.ai/evidence/p12a-validation.log`、`p12-regression.log`、`p12-compass-roundtrip.log`、`precheck-*.log` | 64 / 11 / 7 / 各 1 行 | 未处置 |
| 既有 | `.ai/reports/AH-P11-01.md`、`AH-P12-01.md`、`AH-P12-A.md`、`AH-P12-A-R1.md` | 11 / 11 / 12 / 4 行 | 未处置 |
| 既有 | `.ai/tasks/AH-P12-A/TASK.md`、`.ai/tasks/AH-P12-A/RECEIPT.md` | 2 / 1 行 | 未处置 |

"路径命中"指出现本机绝对目录（Windows 盘符路径或用户目录）的行；具体原值不在本文件回显，也不在公开报告中回显。

## 2. 涉及提交与 blob

扫描范围 `34108191bbec9b8d1032c60365d117ded6c57360..f71627f9450b29aea337ee688ed707a4c9a1ea88`，共 6 个提交：

| 提交 | 说明 | 是否含本任务新增的路径命中 |
|---|---|---|
| `85aae67` | claim | 否（仅继承文件） |
| `dab98ff` | start | 否（仅继承文件） |
| `de68aed` | R0 成果（报告/提案/证据） | **是**（三文件） |
| `2d2cd2b` | R0 回执 | 否 |
| `a28c39d` | 回填 remote head | 否 |
| `f71627f` | 上游审查提交 | 否 |

HEAD 处相关 blob（脱敏前）：

- `.ai/reports/AH-P13-C.md` → `e300a5c0`
- `.ai/evidence/AH-P13-C-validation.log` → `61ed293b`
- `.ai/tasks/AH-P13-C/incremental-proposal.md` → `196aae49`
- `.ai/tasks/AH-P13-C/RECEIPT.md` → `b0090da5`
- `.ai/tasks/AH-P13-C/TASK.md` → `27348835`
- `.ai/tasks/AH-P13-C/REVIEW.md` → `a29ce8a0`

## 3. 凭据与敏感内容检查

- 扫描模式：`sk-`、`Bearer`、`Cookie`、`Set-Cookie`、私钥头、常见 token 前缀。全范围命中 **0**。
- 未读取任何凭据文件、浏览器 Cookie/登录态、会话库正文；`credentials_read=0`、`private_chat_text=0`。
- 未包含第三方扩展源码或二进制。

## 4. 已做处置

1. 三个新增文件改为占位符写法：`<WORKSPACE>`、`<DSH_HOME>`、`<CODEX_HOME>`、`<AI_HUB>`、`<VAULT>`、`<DATA_ROOT>`；占位符到本机实际值的映射只存本机，不入库。
2. 原始证据（含本机绝对路径）保存在仓库外的本机目录，仅作审计留档，不推送；公开库内只保留脱敏版。
3. 报告 §7 与证据日志 E13 记录本次扫描范围、命中数与处置，不宣称"历史泄漏已消除"。
4. 未做：`git push --force`、删除/重建分支、修改仓库可见性、改写任何既有提交、执行 `filter-branch`/`filter-repo` 类历史重写。

## 5. 需 owner 决策的残留

既有历史提交中的本机路径仍可由任何有读权限者取得（包括上述 `.ai/*` 文件与旧任务报告）。可选路径：

- A. 接受现状：在项目文档声明"历史提交含本机路径，新提交不再出现"，不重写历史；
- B. 历史重写：由 owner 授权后 `git filter-repo` 清理并强推（会改变所有下游 clone 的 SHA，本任务不执行）；
- C. 仓库可见性调整：改为私有（同样属 owner 权限，本任务不执行）。

本任务只完成 A 的前提条件（新内容脱敏 + 明确声明），不代替 owner 做 B/C。

## 6. 复核方法（可复现）

```text
git rev-list 3410819..HEAD
git grep -c -I -E '<盘符路径正则>|<用户目录正则>' <commit> -- .ai
git grep -c -I -E 'sk-[A-Za-z0-9]{16,}|Bearer |Set-Cookie:' <commit> -- .ai
```

人工复查：对三个新增文件逐行确认无绝对路径、无凭据、无私人聊天原文；对既有文件按 allowed_scope 只做抽样，未修改。

## 7. 边界声明

- 只写 `allowed_scope` 内文件；未改生产配置、共享技能主副本、`<VAULT>`、`main`。
- 未安装依赖、未启用调度、未产生付费调用。
- 本文件本身不含任何本机绝对路径。
