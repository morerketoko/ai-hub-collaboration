---
task_id: AGY-RUNTIME-20261201-01
issuer: chatgpt
executor: codex
objective: "在用户实际发生 Antigravity Eligibility check failed 的 Windows 主机上，使用已验收的只读 agy-diagnostics 工具做真实环境诊断；不修改地区/账号资格、不运行二进制补丁。"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
depends_on:
  - AGY-DIAG-20261201-01 (ACCEPTED / PARTIAL; tool artifact 27e966f7d3c540bfe0c579ebee79a59447a43817)
source_artifact:
  repository: morerketoko/ai-hub-collaboration
  branch: task/AGY-DIAG-20261201-01
  commit: 27e966f7d3c540bfe0c579ebee79a59447a43817
  script: tools/agy-diagnostics/agy-diagnostics.ps1
  config: tools/agy-diagnostics/diagnostics.config.example.json
execution_mode: READ_ONLY
sync_mode: NONE
status: PENDING
allowed_scope:
  - "Codex 当前 Windows 主机上的只读环境检查"
  - "在 %TEMP% 下建立独立临时工作目录并下载固定版本的诊断脚本/配置"
  - "在 %TEMP% 下生成本机诊断 JSON/Markdown 报告"
  - "向 ChatGPT 返回经过人工检查的脱敏摘要、命令、退出码和证据"
forbidden_scope:
  - "不修改、安装、卸载、替换或重签 agy.exe；不运行第三方 patch_agy.py 或一键安装器"
  - "不伪造、绕过或修改地区、账号、Eligibility、AuthStatus 或服务端授权验证"
  - "不修改账号国家/地区、系统地区、时区、设备定位、VPN、代理出口、DNS、证书、防火墙或网络配置"
  - "不修改 PATH、注册表、PowerShell Profile、官方 CLI 配置或现有用户配置"
  - "不读取/输出/上传 OAuth token、Cookie、API Key、密码、认证缓存、浏览器登录资料、完整环境变量或私人日志"
  - "不发起模型请求、不自动登录、不购买服务、不安装依赖、不使用管理员权限"
  - "不扫描整个磁盘；不对 IP 做地理定位；不测试资格接口"
  - "Codex 不得向任何 GitHub 分支提交本机报告、原始日志、用户环境信息或个人网络信息"
steps:
  - "确认当前 Codex 所在机器是用户实际遇到 Eligibility check failed 的 Windows 主机；若不是，停止并报告，不拿其他机器结果代替。"
  - "先阅读固定 commit 的 README 与脚本，确认脚本未变化；不要从 main 或浮动分支取文件。"
  - "在 %TEMP% 建立唯一目录；只下载固定 commit 中的 agy-diagnostics.ps1、diagnostics.config.example.json 和 README.md，不克隆或改动用户项目仓库。"
  - "检查脚本 SHA256，运行 -ValidateOnly 校验模板；记录 PowerShell 版本与退出码。"
  - "先运行默认诊断（网络检查关闭），将输出目录指定到独立 %TEMP% 目录。"
  - "再将示例 JSON 复制为临时配置副本，只把 checks.network.enabled 设为 true，端点保持官方根站点 https://antigravity.google；执行一次 HEAD 连通性检查。不得增加其他 URL，不得跟随重定向到其他主机。"
  - "若发现 agy.exe，只读取文件路径、大小、时间、FileVersion、SHA256、Authenticode 状态/签名者；不执行该二进制。若未发现，记录有限搜索范围和 UNKNOWN。"
  - "检查报告只包含代理变量存在性布尔值；确认 JSON/Markdown 不含代理 URL、IP、用户目录、用户名、主机名、凭据或原始 URL。"
  - "向 ChatGPT 返回脱敏结果；原始报告只保留在本机临时目录。"
acceptance:
  - "AC-1 目标主机确认：明确当前 Codex Windows 主机是否就是实际故障机；不是则 BLOCKED。"
  - "AC-2 固定版本：只使用 source_artifact 指定的 commit；记录下载脚本 SHA256 与配置校验结果。"
  - "AC-3 本机 CLI 发现：记录 Get-Command agy -All、PATH 解析、有限默认位置检查；agy.exe 缺失时版本/签名/哈希必须 UNKNOWN，不猜测。"
  - "AC-4 文件完整性：如 agy.exe 存在，实际读取 SHA256、Authenticode 状态、签名者与 FileVersion；不执行、不修改。"
  - "AC-5 环境网络：只记录 HTTP_PROXY/HTTPS_PROXY/ALL_PROXY/NO_PROXY 是否存在；官方根端点 HEAD 结果记录状态码/耗时，不打印代理值/IP/请求凭据。"
  - "AC-6 隐私：本机原始 JSON/Markdown 经过检查；回传内容无秘密、用户路径、IP、代理 URL、账号标识；不得上传 GitHub。"
  - "AC-7 证据：提供实际命令、退出码、PowerShell/Windows 版本、脱敏结果摘录、报告本机路径（以占位符表示）和报告 SHA256。"
  - "AC-8 结论：区分已验证的本机事实、候选原因和未知；不得把 antigravity.google HEAD 200 等同于服务端资格通过。"
stop_conditions:
  - "当前 Codex 主机不是实际故障机。"
  - "脚本哈希与固定版本不符，或脚本行为与已验收版本不一致。"
  - "需要管理员权限、读取凭据、修改系统/账号/网络配置、运行 agy.exe 或执行补丁才能继续。"
  - "任何报告包含未脱敏秘密或个人网络信息；停止回传并在本机修正。"
deliverables:
  - "本机 %TEMP%\agy-runtime-diagnostics-* 下的原始 JSON/Markdown 报告（只保留本机，不上传）"
  - "Codex 回复中的脱敏 Execution Report：任务 ID、目标主机确认、环境、命令/退出码、CLI 发现、签名/哈希、网络结果、UNKNOWN、证据边界与结论"
---

# AGY-RUNTIME-20261201-01 — Codex 本机真实环境诊断

## 背景与上游判断

前置任务 `AGY-DIAG-20261201-01` 已验收工具交付（ACCEPTED / PARTIAL）。已交付脚本通过两轮源码审查；豆包报告 Windows PowerShell 5.1 与 PowerShell 7 各 11/11 模拟测试通过。上游未在 Windows 上亲自复跑，测试证据来源为豆包日志。

前置任务之所以为 PARTIAL，是因为豆包执行环境没有发现 `agy.exe`，无法确认用户真实故障机上的 CLI 版本、签名、哈希或复现 Eligibility 错误。

本轮目标只是在用户实际故障机上运行已验收的只读工具，补齐真实环境证据。**本轮不修复资格验证、不修改客户端、不执行第三方补丁。**

## 固定源文件

- [已验收工具目录](https://github.com/morerketoko/ai-hub-collaboration/tree/task/AGY-DIAG-20261201-01/tools/agy-diagnostics)
- [固定脚本版本](https://github.com/morerketoko/ai-hub-collaboration/blob/27e966f7d3c540bfe0c579ebee79a59447a43817/tools/agy-diagnostics/agy-diagnostics.ps1)
- [固定配置模板](https://github.com/morerketoko/ai-hub-collaboration/blob/27e966f7d3c540bfe0c579ebee79a59447a43817/tools/agy-diagnostics/diagnostics.config.example.json)
- [README](https://github.com/morerketoko/ai-hub-collaboration/blob/27e966f7d3c540bfe0c579ebee79a59447a43817/tools/agy-diagnostics/README.md)

## 执行细则

### A. 取得脚本

优先使用固定 commit 的 raw 文件 URL 下载到临时目录；不得使用 `main`、任务分支 HEAD 或第三方 fork 的浮动版本。不要把脚本复制到用户项目目录或覆盖任何已有文件。

下载后记录：
- 脚本 SHA256
- 配置 SHA256
- README SHA256
- PowerShell 版本

先运行配置验证，再运行诊断。若固定文件无法取得，停止并回报，不自行重写或替换脚本。

### B. 本机诊断

运行已验收脚本，默认网络关闭；然后仅在临时配置副本里打开官方根端点 HEAD 检查。保留默认超时，不允许自定义其他主机、路径、query 或 fragment。

本机 CLI 搜索范围以工具 PATH/默认位置和少量常见安装位置为限；不全盘递归搜索，不读 `.gemini`、认证目录、浏览器资料或历史日志。

### C. 结果解释

- CLI 不存在：标 UNKNOWN，说明检查范围，不安装 CLI。
- CLI 存在但 FileVersion 为空：版本标 UNKNOWN，不执行 `agy --version`。
- Authenticode 为 NotSigned/HashMismatch：只记录实测状态，不尝试重签、恢复或替换。
- 官方根站点 HEAD 成功：只能说明该站点在当前网络路径下可达，不能说明账号资格或服务端 API 可用。
- 代理变量只报告 set/unset；不展示值，不推断出口国家或地区。

### D. 隐私与交付

原始 JSON/Markdown 只留本机临时目录。回传前人工检查：
- 无用户真实路径、用户名、主机名、IP、代理 URL、token、Cookie、账号 ID；
- 报告的完整 URL 已按工具规则脱敏；
- 不上传 GitHub，不写入公开协作仓库。

## 回报格式

请在 Codex 回复中按以下结构交付：

1. 任务 ID 与执行时间（时区）。
2. 当前 Windows 主机是否为实际故障机。
3. Windows/PowerShell 版本、运行权限。
4. 固定脚本版本与 SHA256、配置校验结果。
5. `agy.exe` 是否发现、发现位置（脱敏）、FileVersion、SHA256、签名状态/签名者。
6. 代理变量存在性（四个布尔值）。
7. 官方端点 HEAD 状态码/耗时。
8. 诊断报告本机路径（占位符）与 SHA256。
9. 验收矩阵 AC-1…AC-8；未执行项 UNKNOWN。
10. 候选原因、已排除项、仍未知事项。明确不能从站点 HEAD 推断 Eligibility 通过。
