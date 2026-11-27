# docs/collab · 双向协作协议（v1.1）索引

本目录是 `F:\AI-Hub\protocols\` 在协作仓里的版本留痕。权威副本仍在 `F:\AI-Hub\protocols\`（该目录不在任何 git 仓库内，见 `.ai/reports/AH-P12-A.md` §9-1）。

| 文件 | 说明 |
|---|---|
| `COLLAB_PROTOCOL_v1.1.md` | EXECUTION_PROTOCOL v1.1 全文（§0–§7 保留 v1.0，§8–§15 为新增） |
| `PROTOCOL_CHANGELOG.md` | v1.0 → v1.1 变更记录 |
| `CAPABILITY_MATRIX.md` | 8 项能力 × REUSE/EXTEND/GAP/BLOCKED |
| `DSH_ADAPTER_NOTES.md` | DSH 侧如何接入 v1.1（不改 Skill，只接任务层） |
| `templates/TASK.md` | 任务包模板（19 字段 frontmatter + 正文六节） |
| `templates/RECEIPT.md` | 执行回执模板（验收矩阵 + 证据 + SHA） |
| `templates/REVIEW.md` | 上游审查模板（verdict + 逐条核对 + 修改意见） |

## 快速开始（执行端）

```powershell
# 1. 建任务（issuer 做）
pwsh adapters/shared/taskctl.ps1 -Action new -TaskId AH-P13-1 -Issuer chatgpt -Executor doubao `
  -Objective "一句话目标" -BaseCommit <base-sha> -AllowedScope @('.ai/','adapters/') `
  -Acceptance @('AC-1 ...','AC-2 ...')

# 2. 领取并开工（executor 做）
pwsh adapters/shared/taskctl.ps1 -Action claim -TaskId AH-P13-1 -Executor doubao
pwsh adapters/shared/taskctl.ps1 -Action start -TaskId AH-P13-1 -Executor doubao

# 3. 写 RECEIPT.md 后提交
pwsh adapters/shared/taskctl.ps1 -Action submit -TaskId AH-P13-1 -Result PASS -HeadSha <成果提交sha>

# 4. 上游审查
pwsh adapters/shared/taskctl.ps1 -Action review -TaskId AH-P13-1 -Verdict ACCEPTED -Issuer chatgpt -Note "通过"

# 5. 体检
pwsh adapters/shared/taskctl.ps1 -Action validate
```

退出码：`0` OK / `2` 用法或文件错 / `3` 状态转移或领取冲突 / `4` 校验不通过（与门禁脚本的 0/2/3/4/5 语义分开，不要混用）。
