# 上游 Skill 维护建议（面向 `github-checkpoint-sync` 原作者）

对象：`F:\DSH\home\skills\github-checkpoint-sync\`（SKILL.md SHA256 `9592CF68…7EFF`，`scripts\precheck.ps1` SHA256 `A91B9FAC…10D7`）
原则：**只提建议，不改原件**。DSH 目录 14 项、mtime 2026-11-27 均未变动；所有实验在 `F:\AI-Hub\test-workspace` 沙箱完成。
证据：`.ai/evidence/p12-regression.log`（T1、T6–T9 用例）。

## 建议 1（高）｜`-File` 形态下数组参数会被静默截断/合并

**现象**：用 `powershell -File precheck.ps1 -Repo . -AllowPath '.ai/','docs/'` 调用时，`$AllowPath` 实际只拿到第一个前缀。脚本不报错，判定按单前缀进行 —— 范围悄悄变窄，多前缀场景会被误判为"越界"。

**复现**：

```powershell
# 沙箱内，'.ai/' 与 'docs/' 两个目录都有待提交文件
powershell -File precheck.ps1 -Repo <sandbox> -AllowPath '.ai/','docs/'   # 只认 .ai/
powershell -Command "& precheck.ps1 -Repo <sandbox> -AllowPath @('.ai/','docs/')"  # 两个都认
```

同一类问题在 `New-CompassNote.ps1 -Tags 'a','b'` 上表现为**合并**：写成 `tags: ["a','b"]`，两项变一项。两者都属于"Windows 把多值塞进一个参数"，不是脚本逻辑错误，但**没有任何提示**。

**建议（任一即可）**：

1. 文档侧（零风险）：在 SKILL.md / SYNOPSIS 的调用示例里统一改成 `-Command` + 数组字面量，并加一句"多值参数不要用 `-File` 传"。
2. 代码侧（fail-closed）：入口处检测"单参数里含 `,`"并显式报错，例如在本适配层的实现里：

```powershell
foreach ($entry in @($AllowPath)) {
  if ($entry -match ',') { throw "AllowPath entry contains ',' -> ambiguous, pass an array via -Command" }
}
```

本端已按方案 1 + 2 落地（`checkpoint-sync.ps1` 对白名单做显式校验，命中 exit 2）。

## 建议 2（高）｜提交步骤应显式禁止 `--only` / `-a`

**现象**：`git commit --only <paths>` 提交的是**工作区**里这些路径的当前内容，不是索引里被 precheck 检查过的版本。只要编排脚本用了 `--only`（或 `-a`），precheck 对暂存区的检查就形同虚设。

**沙箱实测**：暂存干净版 `ok.md` → 在文件里写入伪造 `API_KEY` → `git commit -m x --only ok.md` → `git show HEAD:ok.md` **含该凭据**（`T2a: 复现=True`）。

**建议**：在 SKILL.md 的提交步骤里加一行硬规则——

> 提交必须从索引生成：`git commit -m <msg>`，不传路径、不加 `-a`/`--only`。提交后核对 `git rev-parse HEAD:<path>` 与检查前记录的 `git rev-parse :<path>` 是否相同。

## 建议 3（中）｜退出码只有 0/2/3，缺"无法判定"与"有命中"的区分

当前 precheck 用 `3 = BLOCKED`、`2 = ERROR`，但编排层（推送路径）还需要表达"基线不明/历史解析失败"。若把这种情况映射成 `0`（当作没事）或 `3`（当作命中），都会误导下游。

**建议**：在 SKILL.md 的退出码表里补一行约定，例如：

| 码 | 含义 | 下游动作 |
|---|---|---|
| 0 | PASS | 继续 |
| 2 | 无法判定（git 失败/基线不明/解析失败） | 停止，报告阻塞 |
| 3 | 有命中（敏感/越界/二进制等） | 停止，等人工处置 |

本适配层按此实现：`history-scan.ps1` 基线不可解析 → exit 2；有命中 → exit 3。

## 建议 4（低）｜`precheck` 只覆盖索引，缺"未推送历史"这一层

SKILL.md 的 S4 只要求"提交前过门禁"，但"提交过、还没推"的历史里可能留着后来被删掉的敏感文件。建议在上游 Skill 里把这件事写进 S5/S6 的检查清单（检查 `base..HEAD` 每个提交的新增内容），或者干脆引用本适配层的 `history-scan.ps1`。

## 附：本端 fork delta 现状

`precheck.ps1` 相对上游：`38 insertions / 17 deletions`，差异仅限
（a）文件头 SYNOPSIS 增加 fork 说明；
（b）`-AllowPath` 增加"精确文件条目"匹配（根文件 `README.md` / `.gitignore` 需要）；
（c）`catch` 里多打印 `PositionMessage` / `ScriptStackTrace`；
（d）本轮**未新增**任何检测规则 —— 新增规则集中在 `patterns.ps1`，由回归用例 T1 断言与 precheck 内联数组逐项一致。
检查项与 0/2/3 退出码语义与上游保持逐字一致。
