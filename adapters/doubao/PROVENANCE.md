# PROVENANCE — 适配层出处与哈希

采集时间：2026-11-28 01:15（UTC+8）

## 上游原件（只读，未修改）

| 文件 | SHA256 |
|---|---|
| `F:\DSH\home\skills\github-checkpoint-sync\SKILL.md` | `9592CF683EBEC24E0C33FCA39A5ECFA361D97A1814FBD5C9AA7EA645C68F7EFF` |
| `...\references\report-template.md` | `59A88813C5B74BB9…`（16 位前缀） |
| `...\references\state-template.md` | `04C16693E1040621…` |
| `...\scripts\precheck.ps1` | `A91B9FAC1255B610E6E8E4AED18CF3EC1E7DBEB8E7C881D04B5FEC279FAF10D7` |

上游 `precheck.ps1` 与本目录 fork 的行数：**242 → 262**。

## AI-Hub 主副本（与上游逐字节一致）

`F:\AI-Hub\skills\shared\github-checkpoint-sync\`
- `SKILL.md` = `9592CF68…7EFF`（同上游）
- `scripts\precheck.ps1` = `A91B9FAC…10D7`（同上游，**不是** fork）

## 适配层文件（本轮新增）

| 文件 | SHA256 | 行数 |
|---|---|---|
| `adapters\doubao\precheck.ps1` | `1E11E0280BB8D8E2DAFD3E4341DF4F9F638AB6D9CC4AE6FBA115B56990F5CDE1` | 263 |
| `adapters\doubao\checkpoint-sync.ps1` | `08960CD43E7C7C452EC5807DA1EE31DBD6265661630EAA44816446EA045405EB` | 167 |
| `adapters\doubao\sanitize-for-upload.ps1` | `31569BA347997C8FA09E541ADEE81547B440CCA73EB1BC6F8A9B8ABDD59499EC` | 93 |

## fork 差异（`git diff --no-index` 实测）

`36 insertions(+), 16 deletions(-)`，hunk 全部落在：
- 第 1–20 行：文件头 / SYNOPSIS / 参数说明（加 fork 说明与出处）
- 第 76 行附近：删一个空行（编码规范化副产物）
- 第 141–160 行：`-AllowPath` 解析块（双重语义）
- 第 259 行：`catch` 增加 `PositionMessage` / `ScriptStackTrace`

**未改动**：`$namePatterns`、`$binaryLikePatterns`、`$secretPatterns`、`$maxFileMb / $warnFileMb`、mode/gitlink 检测、blob 体积、numstat 二进制判定、verdict 与退出码。

## 自反命中修复（2026-11-28 01:35）

把适配脚本本身纳入仓库时，`precheck` 拦下了自己的两个文件：规则源码里的 Cookie 头正则作为"新增行"被同一条规则命中（自反命中）。

处理：把该字面量拆成两段字符串拼接——**检测能力不变**（运行时拼出的正则与原来逐字相同），只是源码里不再出现可被自匹配的连续串。修后重跑：仓库内 3 个脚本自反命中 = 0，`PSParser` 均 `PARSE-OK`，全文门禁 `RESULT: PASS`。

这是门禁**按设计工作**的证据（fail-closed，宁可拦错也不放过），不是缺陷；但它意味着"把检测规则源码本身提交进受检仓库"会稳定撞墙，需在上游规范里写清楚。

## 复算方法

```powershell
Get-FileHash <file> -Algorithm SHA256
git diff --no-index -U0 <upstream precheck.ps1> <fork precheck.ps1>
```
