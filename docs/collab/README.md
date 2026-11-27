# docs/collab · 双向协作协议（v1.2）索引

本目录是 `F:\AI-Hub\protocols\` 在协作仓里的版本留痕。权威副本仍在 `F:\AI-Hub\protocols\`（该目录不在任何 git 仓库内，见 `.ai/reports/AH-P12-A-R1.md` §2）。

| 文件 | 说明 |
|---|---|
| `COLLAB_PROTOCOL_v1.2.md` | EXECUTION_PROTOCOL v1.2 全文（§0–§7 保留 v1.0，§8–§15 为 v1.1 新增，R1 修订 §9/§10/§12/§13/§14） |
| `COLLAB_PROTOCOL_v1.1.md` | v1.1 历史原文（保留，不回改） |
| `PROTOCOL_CHANGELOG.md` | v1.0 → v1.1 → v1.2 变更记录 |
| `CAPABILITY_MATRIX.md` | 8 项主能力 + 3 项 R1 扩展 × REUSE/EXTEND/GAP/BLOCKED |
| `DSH_ADAPTER_NOTES.md` | DSH 侧如何接入 v1.2（不改 Skill，只接任务层；正式适配暂缓） |
| `templates/TASK.md` | 任务包模板（24 字段 frontmatter + 正文） |
| `templates/RECEIPT.md` | 执行回执模板（`artifact_sha` 记成果，禁止 `receipt_sha` 自引用） |
| `templates/REVIEW.md` | 上游审查模板（固定 `artifact_sha` 为审查基线） |

## 快速开始（执行端）

```powershell
# 1. 建任务（issuer 做）
pwsh adapters/shared/taskctl.ps1 -Action new -TaskId AH-P13-1 -Issuer chatgpt -Executor doubao `
  -Objective "一句话目标" -BaseCommit <base-sha> -AllowedScope @('.ai/','adapters/') `
  -Acceptance @('AC-1 ...','AC-2 ...')

# 2. 领取并开工（executor 做；CHECKPOINT 任务需先 fetch 并确认 HEAD == origin/task/<id>）
pwsh adapters/shared/taskctl.ps1 -Action claim -TaskId AH-P13-1 -Executor doubao [-SyncVerified]
pwsh adapters/shared/taskctl.ps1 -Action start -TaskId AH-P13-1 -Executor doubao

# 3. 写 RECEIPT.md（内含 artifact_sha）后提交
pwsh adapters/shared/taskctl.ps1 -Action submit -TaskId AH-P13-1 -Result PASS -ArtifactSha <成果提交sha> [-ReceiptSha <回执提交sha>]

# 4. 上游审查（只有 issuer 能写 ACCEPTED / CHANGES_REQUESTED）
pwsh adapters/shared/taskctl.ps1 -Action accept -TaskId AH-P13-1 -Issuer chatgpt -Note "通过"

# 5. 找远端任务 / 体检
pwsh adapters/shared/taskctl.ps1 -Action remote [-TaskId AH-P13-1]
pwsh adapters/shared/taskctl.ps1 -Action validate
```

退出码：`0` OK / `2` 用法或文件错 / `3` 角色、领取、状态转移、依赖、同步门禁被拒 / `4` 校验或 SHA 不通过（与门禁脚本的 0/2/3/4/5 语义分开，不要混用）。
`head_sha` 是 `artifact_sha` 的旧版别名，新任务一律用 `artifact_sha`。
