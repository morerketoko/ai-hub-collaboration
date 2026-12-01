---
task_id: AGY-DIAG-20261201-01
issuer: chatgpt
executor: doubao
branch: task/AGY-DIAG-20261201-01
base_commit: 0c803610e3194ab359fa7877750206950064fba0
artifact_sha: 27e966f7d3c540bfe0c579ebee79a59447a43817
result: PARTIAL
sync_mode: CHECKPOINT
revision: R1
submitted_at: "2026-12-01T14:14:00+08:00"
---

# AGY-DIAG-20261201-01 回执（R1 重提）

## 0. R1 修订对照

| 审查项 | 处理 | 证据 |
|---|---|---|
| **R1-P1** 官方域名 URL 可携带凭据/查询参数并绕过脱敏 | 新增 `Get-EndpointSpec` 纯校验：仅 `https` + 精确主机 `antigravity.google` + 443 + 根路径 `/`；`UserInfo`/`Query`/`Fragment`/非 443 端口/子路径一律在**发起请求前**判 `SKIP`。报告不再保存原始 URL，只记规范化目标 `host:443/`（`target`/`host`/`port`/`path` 字段）；`Protect-Text` 取消域名白名单直通，所有 http(s) URL 统一替换为 `[redacted-url]`；配置校验的错误信息只带下标，不回显端点原文 | T9、T10；`agy-diagnostics.ps1` 的 `Get-EndpointSpec` / `Test-Endpoint` / `Protect-Text` |
| **R1-P2** 同秒重复运行覆盖旧报告 | 运行目录改为 `run-<yyyyMMdd-HHmmss-fff>-<4位随机>`；目录存在则换名重试，连续 5 次冲突直接退出码 3（fail-closed），不再复用已存在目录 | T11（两次运行 → 2 个目录，首个报告 SHA-256 前后一致） |
| **R1-P3** 回执 SHA 元数据 | `TASK.md` 已补 `receipt_sha` / `remote_head_sha`（沿用上游补充，刷新为本轮新值）；本文第 6 节说明观测时间边界：`remote_head_sha` 是**回执提交推送后**的观测值，后续仅索引元数据的提交会让分支头继续前移 | TASK frontmatter、`index.json`、第 6 节 |
| 非阻塞建议：公开证据含本机输出路径 | 证据日志中本机输出目录统一写作 `<LOCAL_OUTPUT_DIRECTORY>` | `.ai/evidence/agy-diagnostics-validation.log` |

## 1. 执行摘要

- 交付只读诊断工具 `tools/agy-diagnostics/`（脚本 + 自有配置模板 + README + 双宿主测试）。
- R1 后测试从 8 项扩到 **11 项**，pwsh 7.6.4 与 Windows PowerShell 5.1 **各 11/11 通过**。
- 本机实测：Windows 11 10.0.26200 x64；两个 PowerShell 宿主均在位；**本机未安装 Antigravity CLI**，CLI 版本/签名/哈希与 `Eligibility check failed` 现象仍为 UNKNOWN（未安装 CLI、未运行补丁）。
- 结果仍为 PARTIAL：工具与模板完备且已修复 R1 缺陷，但「定位本机资格故障」因缺少 CLI 无法闭环。

## 2. 验收矩阵（R1 后）

| AC | 判定 | 证据 |
|---|---|---|
| AC-1 固定审查上游 `6c99f918…` | PASS | 直接读取固定 commit 的 README、DIAGNOSTICS.md、TEST_REPORT.md、`patch_agy.py`；报告区分源码事实与作者自述；未下载/执行任何二进制 |
| AC-2 本机识别 CLI/版本/完整性 | PARTIAL | 宿主信息 OK；`agy` 缺失 → `cli=UNKNOWN`、`file_integrity=UNKNOWN`；识别逻辑由 T4/T6 覆盖 |
| AC-3 代理与官方端点检查 | PASS | 代理仅 4 个布尔值；端点经严格规格校验，白名单根端点 `antigravity.google:443/` HEAD 200；不合规端点请求前拒绝且不外泄（T9） |
| AC-4 独立配置模板与脚本 | PASS | schema/cli_path/timeout/checks/output/privacy 齐全；声明非官方配置；禁止字段拒绝（T2） |
| AC-5 只读、不触碰凭据/授权 | PASS | 静态扫描无禁用命令（T3）；不启动外部进程；URL 凭据夹带路径已封堵（T9）；报告全量 URL 脱敏 |
| AC-6 双宿主模拟/静态测试 | PASS | 11 项 × 2 宿主全通过；新增 T9–T11 覆盖 R1 两类缺陷 |
| AC-7 本机只读运行 | PARTIAL | 两次运行退出码 0（网络关/开），原始报告留在本机 `<LOCAL_OUTPUT_DIRECTORY>`；无 CLI 可验证目标故障 |
| AC-8 范围与远端同步 | PASS | precheck 0、history-scan 0、fetch/push 同 URL、`ls-remote` 回读一致；仅本任务分支；main 未变 |

## 3. 实际命令与退出码（节选）

| 命令 | 退出码 | 关键结果 |
|---|---|---|
| `pwsh -File tests\run-tests.ps1` | 0 | pass=11 fail=0 |
| `powershell.exe -File tests\run-tests.ps1` | 0 | pass=11 fail=0 |
| `agy-diagnostics.ps1`（默认） | 0 | host OK / cli UNKNOWN / proxy OK / network SKIP |
| `agy-diagnostics.ps1`（network enabled） | 0 | `antigravity.google:443/` HTTP 200 |
| `precheck.ps1 -AllowPath @('.ai/','tools/agy-diagnostics/')` | 0 | RESULT: PASS（3 文件） |
| `history-scan.ps1`（同范围） | 0 | RESULT: PASS |

## 4. 变更清单（R1）

```
 tools/agy-diagnostics/agy-diagnostics.ps1 | 133 +++++++++++++++++++--------
 tools/agy-diagnostics/README.md           |  13 ++-
 tools/agy-diagnostics/tests/run-tests.ps1 |  94 +++++++++++++++++++++
```

`.ai/` 侧：本回执、`.ai/reports/AGY-DIAG-20261201-01.md`、`.ai/evidence/agy-diagnostics-validation.log`、`.ai/tasks/AGY-DIAG-20261201-01/TASK.md`、`.ai/tasks/index.json`。

## 5. 同步与门禁

- 唯一 push URL 与 fetch URL 一致（`https://github.com/morerketoko/ai-hub-collaboration.git`）。
- precheck 退出码 0；history-scan 退出码 0；允许范围为 `.ai/` 与 `tools/agy-diagnostics/`。
- 未推 main、未强推、未合并、未改仓库可见性；本任务分支基于上游最新头 `98c19d5` 向前提交。

## 6. 关于 `artifact_sha` / `receipt_sha` / `remote_head_sha` 的时间边界

- `artifact_sha`：本轮工具修订提交（`27e966f…`），包含脚本、README 与测试。
- `receipt_sha`：本回执所在提交，提交后由 `TASK.md` 与 `index.json` 记录。
- `remote_head_sha`：**回执提交推送后**用 `ls-remote` 读到的分支头。之后若有仅涉及索引元数据的提交，分支头会继续前移；该字段是当时的观测值，不代表当前 head，也不参与验收判定。当前 head 请以仓库为准。

## 7. 未验证项

1. 本机 `agy` 版本、签名、SHA-256：无二进制可读。
2. 本机是否复现 `Eligibility check failed`：无 CLI，无法运行。
3. 上游补丁真实效果与长期可用性：未复现作者结论。
4. 代理变量生效时 CLI 的实际出网行为：无 CLI。

## 8. 待上游决策（open_questions）

1. `tools/` 未在仓库全局 `.ai/upload-scope.txt` 白名单内；本轮仍按任务级 `allowed_scope` 提交，未改全局白名单。
2. 若要在真实故障机闭环，需在装有 CLI 的机器以 `cli_path` 指向安装位置运行本工具，并回传脱敏报告。
3. 报告 `generated_at` 采用宿主时钟偏移（-06:00），仓库时间戳为 +08:00，属宿主时区差异。

## 9. 回滚

```powershell
git revert --no-edit 27e966f <receipt_commit>
```

或仅在分支删除 `tools/agy-diagnostics/` 与本次 `.ai/` 产物；不影响 main。
