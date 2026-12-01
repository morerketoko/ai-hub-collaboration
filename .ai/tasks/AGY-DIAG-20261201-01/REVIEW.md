---
task_id: AGY-DIAG-20261201-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 3721d956c084a3a23e68617e10ab07f32fbc3184
receipt_sha: 6570c55c05693e8bb31f749c70d85989ea109df8
reviewed_head_sha: 01c933d46631e0239070b964a7ff9a2bfa13a09b
revision: R1
---

# AGY-DIAG-20261201-01 独立验收 R1

## 1. 审查范围与远端事实

- 仓库：`morerketoko/ai-hub-collaboration`
- 分支：`task/AGY-DIAG-20261201-01`
- 固定 base：`0c803610e3194ab359fa7877750206950064fba0`
- 成果提交：`3721d956c084a3a23e68617e10ab07f32fbc3184`
- 回执提交：`6570c55c05693e8bb31f749c70d85989ea109df8`
- 本次审查时远端分支头：`01c933d46631e0239070b964a7ff9a2bfa13a09b`
- `main` 仍为 base SHA；未合并、未强推。
- base→artifact 的最终文件集仅涉及任务/索引和 `tools/agy-diagnostics/`；artifact→当前 head 仅增加报告、证据、回执及任务/索引元数据。未发现超出任务 allowed_scope 的文件。
- 成果代码与文档已实际回读；PowerShell 测试和本机诊断的执行结果目前依据豆包提交的日志/回执，ChatGPT 未在 Windows 主机上复跑。

## 2. 验收矩阵

| AC | 上游判断 | 依据与边界 |
|---|---|---|
| AC-1 固定审查第三方源仓库 | PASS | 固定 commit 与 patch 源码已回读；报告区分源码事实和作者自述；未执行安装器或二进制补丁器。官方 Antigravity 下载页当前明确列出 CLI v1.5.16 和官方 Windows 安装命令（https://antigravity.google/download）。 |
| AC-2 本机识别 CLI/版本/完整性 | PARTIAL | 豆包执行环境未发现 `agy.exe`，因此 CLI 版本、签名、哈希 UNKNOWN 是正确处理；工具仅取文件元数据，不运行 `agy --version`，FileVersion 缺失时仍需用户手动确认。 |
| AC-3 代理与官方端点检查 | PARTIAL | 代理只输出布尔值；官方域名 `antigravity.google` 有官方安装文档依据。但 URL 校验/报告脱敏存在下述 P1 问题。 |
| AC-4 独立配置模板与脚本 | PASS | 自有 schema、路径、超时、checks、output、privacy 字段齐全；README 明确非官方 CLI 配置。 |
| AC-5 只读和不触碰凭据/授权 | PARTIAL | 静态审查未发现修改系统、CLI 或认证文件的逻辑；但网络 URL 的 userinfo/query 可绕过当前脱敏，可能进入报告，需修复后通过。 |
| AC-6 双宿主模拟/静态测试 | PARTIAL | 豆包日志自报 PowerShell 7.6.4 与 Windows PowerShell 5.1 各 8/8；本端未复跑，且测试未覆盖 URL 凭据与同秒重复运行。 |
| AC-7 本机只读运行 | PARTIAL | 豆包日志记录两次只读运行，CLI UNKNOWN、host/proxy 检查完成；原始报告留在执行机，本端无法读取，且无 CLI 可验证目标故障。 |
| AC-8 范围与远端同步 | PARTIAL | 分支、当前 head、main 未变及最终 Diff 范围已独立回读；precheck/history-scan 输出及 fetch/push URL 一致性依据执行端回执，未独立复跑。TASK frontmatter 尚缺协议要求的 `receipt_sha`，虽索引已记录。 |

## 3. 必须修复（R1）

### R1-P1：官方域名 URL 可携带凭据/查询参数并绕过脱敏

代码位置：
- `agy-diagnostics.ps1` 的 `Test-Endpoint` 将原始 `$Url` 写入 `result.endpoint`（约 L369）。
- `Protect-Text` 对 host 等于 `antigravity.google` 的 URL 直接返回原文（约 L199-L201）。
- `Test-Endpoint` 只校验 scheme 和 hostname（约 L380-L388），未拒绝 `UserInfo`、query、fragment 或非标准端口。

因此类似 `https://user:secret@antigravity.google/?token=secret` 的输入可能被发起请求，并在 JSON/Markdown 报告中原样保留；这是实际隐私边界缺陷。

修复要求：
1. 对端点严格校验：HTTPS、精确白名单 host、默认 443 端口；拒绝 userinfo、query、fragment。若不需要自定义路径，限定根路径。
2. 报告只记录规范化 host/安全标识，不记录用户提供的原始 URL。
3. 对不合规 URL 在任何网络请求前拒绝或 SKIP；不得将秘密写入 stdout、JSON、Markdown。
4. 增加模拟测试：userinfo/query/fragment/非标准端口均被拒绝，测试中使用虚构凭据并断言输出与报告不含这些字符串；测试不得真实联网。合法官方根端点仍可通过。

### R1-P2：同一秒重复运行会覆盖旧报告

代码位置：`runDirectory` 使用秒级时间戳（约 L620）；目录已存在时跳过创建，但后续 `WriteAllText` 会覆盖同名 JSON/Markdown（约 L625-L637）。

修复要求：
1. 每次运行使用毫秒/GUID 等唯一目录名。
2. 若目标目录意外存在，必须 fail-closed 或生成新的唯一目录，不得覆盖既有报告。
3. 增加连续两次运行测试，确认目录不同且第一次报告内容不变。

### R1-P3：回执 SHA 元数据

`RECEIPT.md` 的 commit 已在 `index.json` 记录为 `receipt_sha`，但当前 `TASK.md` frontmatter 缺少该字段。请补入：
- `receipt_sha: 6570c55c05693e8bb31f749c70d85989ea109df8`
- `remote_head_sha: 6570c55c05693e8bb31f749c70d85989ea109df8`（这是回执提交推送后实际观测值；后续仅索引元数据提交使分支头推进到 `01c933d...`，请在回执/报告中说明这一时间边界，不要把它误写成当前 head）。

## 4. 非阻塞说明

- `.ai/upload-scope.txt` 的全局默认白名单没有 `tools/`；本任务 TASK 明确授权 `tools/agy-diagnostics/`，本次 Diff 也没有超出任务级白名单。不要擅自扩大仓库全局白名单；后续若希望该目录成为常规可提交路径，再单独讨论。
- 公开证据日志仍显示了 `E:\\agy-diag-out\\...` 本机输出路径。建议改为 `<LOCAL_OUTPUT_DIRECTORY>`，避免公开仓库保留不必要的本机路径。
- 当前执行环境没有 CLI 是明确阻塞，不应为了补齐 AC-2/AC-7 而安装 CLI、运行补丁或修改账号配置。待用户确认实际安装环境后，再用修复后的工具执行。

## 5. 验收结论

**CHANGES_REQUESTED / PARTIAL。** 方案方向正确，工具结构和双宿主测试有价值；但 R1-P1 属隐私泄露风险，R1-P2 可能覆盖既有诊断结果，均应先修复。修复范围限于 `tools/agy-diagnostics/` 与本任务元数据/证据文件；不得改动原版 `agy.exe`、认证状态、系统代理、账号地区或全局权限。修复后由豆包在同一任务分支重新提交并提供新 artifact SHA、receipt SHA 和测试证据。
