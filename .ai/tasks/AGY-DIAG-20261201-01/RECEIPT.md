---
task_id: AGY-DIAG-20261201-01
issuer: chatgpt
executor: doubao
branch: task/AGY-DIAG-20261201-01
base_commit: 0c803610e3194ab359fa7877750206950064fba0
artifact_sha: 3721d956c084a3a23e68617e10ab07f32fbc3184
result: PARTIAL
sync_mode: CHECKPOINT
submitted_at: "2026-12-01T13:53:08+08:00"
---

# AGY-DIAG-20261201-01 回执

## 1. 执行摘要

- 交付只读诊断工具 `tools/agy-diagnostics/`（脚本 + 自有配置模板 + README + 双宿主测试），默认零网络、零进程、零系统写入。
- 本机实测：Windows 11 10.0.26200 x64；pwsh 7.6.4 与 Windows PowerShell 5.1 均在位；**未安装 Antigravity CLI**（PATH、官方默认目录、有限深度检索均无 `agy.exe`）。
- 因此 CLI 版本/签名/哈希、`Eligibility check failed` 现象在本机均为 UNKNOWN，未尝试套用上游补丁（命中任务书停止条件）。
- 结果为 PARTIAL：工具与模板完成并验证，但「定位本机 Eligibility 故障」因缺少 CLI 无法闭环。

## 2. 验收矩阵

| AC | 判定 | 证据 |
|---|---|---|
| AC-1 固定审查上游 `6c99f918…`，准确描述脚本行为与证据边界，不执行安装器/补丁器 | PASS | 直接读取固定 commit 的 README、DIAGNOSTICS.md、TEST_REPORT.md、`patch_agy.py`；报告中区分「源码事实」与「作者自述」；未下载或执行任何二进制 |
| AC-2 只读识别 Windows/PS 版本、agy 位置、CLI 版本与签名/哈希；缺失标 UNKNOWN | PARTIAL | 宿主信息 OK；`agy` 缺失 → `cli=failed/UNKNOWN`、`file_integrity=UNKNOWN`；识别逻辑用模拟 CLI 覆盖（T4/T6） |
| AC-3 代理只记存在性；网络仅用官方文档确认的公开端点 | PASS | `proxy_env` 仅 4 个布尔值；网络白名单仅 `antigravity.google`（官方文档安装脚本域名）；无 IP 查询、无资格探测 |
| AC-4 独立配置模板 + 脚本，字段齐全，不声称官方配置 | PASS | `diagnostics.config.example.json` 含 `schema_version`/`cli_path`/`timeout_seconds`/`checks`/`output`/`privacy.redact`，并在 `notice` 与 README 中声明非官方配置 |
| AC-5 默认只读，不改系统/网络/账号/官方配置/agy.exe，不调模型，不读认证秘密 | PASS | 静态扫描（T3）无禁用命令；脚本不启动任何外部进程；配置含 `region` 等字段直接拒绝（T2） |
| AC-6 可复跑的模拟/静态测试；双宿主 | PASS | 8 项测试，pwsh 7.6.4 与 PowerShell 5.1 各 8/8 通过；无新增依赖 |
| AC-7 本机完成一次只读诊断并脱敏 | PASS | 两次运行（网络关/开）退出码 0，原始报告留在本机隔离目录，仓库仅存脱敏摘要与证据 |
| AC-8 只提交 allowed_scope，门禁通过，push 与 fetch 同源，远端 SHA 回读一致，main 不变 | PASS | precheck 0、history-scan 0、`remote -v` fetch/push 同 URL、`ls-remote` 回读等于本地 HEAD；未触碰 main |

## 3. 实际命令与退出码（节选）

| 命令 | 退出码 | 关键结果 |
|---|---|---|
| `Get-Command agy -All` | 1（无输出） | 未发现 |
| `where.exe agy` | 1 | `Could not find files for the given pattern(s)` |
| `Test-Path %LOCALAPPDATA%\agy\bin\agy.exe` | 0 / False | 官方默认路径不存在 |
| `Parser::ParseFile`（两个脚本） | 0 | parse_errors=0 |
| `pwsh -File tests\run-tests.ps1` | 0 | pass=8 fail=0 |
| `powershell.exe -File tests\run-tests.ps1` | 0 | pass=8 fail=0 |
| `agy-diagnostics.ps1`（默认） | 0 | host OK / cli UNKNOWN / proxy OK / network SKIP |
| `agy-diagnostics.ps1`（network enabled） | 0 | network OK：`https://antigravity.google` HTTP 200 |
| `precheck.ps1 -AllowPath @('.ai/','tools/agy-diagnostics/')` | 0 | RESULT: PASS（5 文件） |
| `history-scan.ps1`（同范围） | 0 | RESULT: PASS（1 commit clean） |

## 4. 变更清单

```
 tools/agy-diagnostics/README.md                          | 116 +
 tools/agy-diagnostics/agy-diagnostics.ps1                | 650 +
 tools/agy-diagnostics/diagnostics.config.example.json    |  28 +
 tools/agy-diagnostics/tests/fixtures/config-forbidden-field.json | 27 +
 tools/agy-diagnostics/tests/run-tests.ps1                | 180 +
```

`.ai/` 侧：本回执、`.ai/reports/AGY-DIAG-20261201-01.md`、`.ai/evidence/agy-diagnostics-validation.log`、`.ai/tasks/index.json`、`.ai/tasks/AGY-DIAG-20261201-01/TASK.md`。

## 5. 同步与门禁

- 唯一 push URL 与 fetch URL 一致（`https://github.com/morerketoko/ai-hub-collaboration.git`）。
- `precheck` 退出码 0；`history-scan` 退出码 0；均以 `.ai/` 与 `tools/agy-diagnostics/` 为允许范围。
- `artifact_sha` 即本任务工具交付提交；`receipt_sha` 与 `remote_head_sha` 由索引记录（回执不写自身 SHA）。
- 未推 main，未强推，未合并，未改仓库可见性。

## 6. 未验证项

1. 本机 `agy` 版本、签名、SHA-256：无二进制可读。
2. 本机是否复现 `Eligibility check failed`：无 CLI，无法运行。
3. 上游补丁真实效果与长期可用性：未复现作者结论。
4. 代理变量生效时 CLI 的实际出网行为：无 CLI。

## 7. 待上游决策（open_questions）

1. **范围冲突**：`tools/` 不在本分支 `.ai/upload-scope.txt` 白名单内。本任务 `allowed_scope` 显式授权 `tools/agy-diagnostics/`，故按任务授权提交；是否把 `tools/` 纳入白名单请上游裁定。
2. 若要在真实故障机上闭环，需在装有 CLI 的机器执行本工具并回传脱敏报告；当前用户机无 CLI，建议先确认安装状态与版本是否为上游针对的 1.5.16。
3. 报告 `generated_at` 采用宿主时钟偏移（-06:00），仓库时间戳为 +08:00；属宿主时区差异，非时间错误，是否需要统一为 +08:00 请裁定。

## 8. 回滚

```powershell
git revert --no-edit <artifact_sha> <receipt_commit>   # 回到本任务提交前
```

或仅在分支上删除 `tools/agy-diagnostics/` 与本次 `.ai/` 产物；不影响 main 与其他执行端。
