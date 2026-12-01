# agy-diagnostics（Antigravity CLI 只读诊断工具）

面向 Windows 的 Antigravity CLI（`agy`）环境诊断工具：把「`Eligibility check failed` 先查本地环境」这件事拆成可复跑、可审计、只读的检查项。

它**不是** Antigravity 官方工具，也**不是**地区配置器或资格绕过工具。仓库里的 `diagnostics.config.example.json` 是本工具自有配置，不会被 `agy` 读取。

## 1. 它做什么

| 检查项 | 内容 | 只读方式 |
|---|---|---|
| `host` | Windows 版本/构建号/架构、PowerShell 版本与版本类型、是否 64 位进程、是否管理员进程 | CIM 查询 + 身份对象，不写系统 |
| `cli` | `agy` 命令能否在 PATH 解析、官方默认安装路径是否存在、文件大小/时间/FileVersion | `Get-Command` + 文件元数据 |
| `file_integrity` | `agy.exe` 的 SHA-256、Authenticode 签名状态与签名者主体 | `Get-FileHash` + `Get-AuthenticodeSignature` |
| `proxy_env` | `HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY` / `NO_PROXY` **是否存在** | 只取布尔值，绝不读取或输出变量值 |
| `network`（默认关闭） | 对**有官方公开文档依据**的端点做 HEAD 连通性检查；端点须通过严格规格校验（https、精确白名单主机、443、根路径，拒绝 userinfo/query/fragment） | `Invoke-WebRequest -Method Head`，有超时；不合规端点在任何请求前拒绝 |

## 2. 它明确不做

- 不修改、覆盖、替换、签名绕过或删除 `agy.exe`；不执行、重新打包或分发任何第三方补丁脚本。
- 不修改 PATH、注册表、PowerShell Profile、系统代理、DNS、证书、防火墙、用户级环境变量或官方 CLI 配置。
- 不读取、打印或上传 token、Cookie、API Key、密码、账号数据库、认证缓存、完整环境变量。
- 不发起真实模型请求、不自动登录、不购买服务、不安装依赖、不要求管理员权限。
- 不探测、伪造或规避地区/账号/资格；不做 IP 地理定位，不查询账号国家或设备定位。
- 不执行 `agy` 进程本身（包括 `agy --version`）。版本由文件元数据读取；读不到就标 UNKNOWN，交由用户手动确认。

## 3. 运行要求与方法

- Windows 10/11，PowerShell 5.1 或 PowerShell 7 均可（双宿主已验证）。
- 无需管理员权限，无第三方模块依赖。
- 默认输出到 `%TEMP%\agy-diagnostics\run-<时间戳>\`，原始结果只留本机。

```powershell
# 只用内置默认值（网络检查关闭）
powershell.exe -NoProfile -File .\agy-diagnostics.ps1

# 用模板配置
pwsh -NoProfile -File .\agy-diagnostics.ps1 -ConfigPath .\diagnostics.config.example.json

# 只校验配置，不跑检查
pwsh -NoProfile -File .\agy-diagnostics.ps1 -ValidateOnly -ConfigPath .\diagnostics.config.example.json

# 指定输出目录 / 强制关闭网络检查
pwsh -NoProfile -File .\agy-diagnostics.ps1 -ConfigPath .\diagnostics.config.example.json -OutputDirectory D:\agy-diag -NoNetwork

# 预演：本地检查照跑，网络端点只校验规格、不发请求
pwsh -NoProfile -File .\agy-diagnostics.ps1 -ConfigPath .\diagnostics.config.example.json -DryRun
```

每次运行都会新建唯一目录 `run-<yyyyMMdd-HHmmss-fff>-<4位随机>`；同名目录已存在时自动换名，**不会覆盖**既有报告。

## 4. 配置字段

| 字段 | 类型 | 说明 |
|---|---|---|
| `schema_version` | string | 固定 `"1.0"`，不匹配直接拒绝运行 |
| `cli_path` | string | `auto`：先查 PATH，再查官方默认路径 `%LOCALAPPDATA%\agy\bin\agy.exe`；也可填 `agy.exe` 绝对路径 |
| `timeout_seconds` | int 1–60 | 单项网络检查超时 |
| `checks.host` / `checks.cli` / `checks.file_integrity` / `checks.proxy_env` | bool | 各项开关 |
| `checks.network.enabled` | bool | 默认 `false` |
| `checks.network.endpoints` | string[] | 只允许 `https`、精确白名单主机、443 端口、根路径 `/`；含 userinfo、query、fragment、非 443 端口或子路径者一律 `SKIP`，**不会发起请求**，也不会在报告中保留原文 |
| `output.directory` | string | 输出根目录，空字符串表示 `%TEMP%\agy-diagnostics` |
| `output.format` | string[] | `json` / `markdown`，可只选其一 |
| `privacy.redact` | bool | 默认 `true`：写入前把用户目录、用户名、主机名、IP、非常规 URL 替换为占位符 |

**禁止字段**：`region`、`country`、`fake_location`、`eligibility_override`、`exit_region`、`geo_override`。配置里出现任一字段，工具退出码 2，不做任何检查。

## 5. 输出与判定

- `agy-diagnostics.json`：结构化结果，含每项 `status`、证据字段与 `unknowns` 列表。
- `agy-diagnostics.md`：给人看的摘要，便于贴进问题单（默认已脱敏）。

状态语义：

| 状态 | 含义 |
|---|---|
| `OK` | 检查实际执行且取得结果 |
| `SKIP` | 该检查被配置关闭、缺前提或端点不在白名单 |
| `FAIL` | 检查执行了但目标不可达/读取失败 |
| `UNKNOWN` | 无法判定（例如本机根本没有 `agy.exe`），**不是**失败，也不做猜测 |

退出码：`0` 完成（允许存在 UNKNOWN）；`2` 配置/参数错误；`3` 报告写入失败。

## 6. 为什么网络检查默认关闭

公开可查的官方资料只确认了 Antigravity 官方站点与安装脚本域名（`antigravity.google`），没有给出可用于「服务端资格/授权状态」探测的公开端点。因此：

- 工具默认不发任何网络请求；
- 启用后也只允许白名单主机，仅做 DNS/TLS/HTTP 可达性检查；
- 端点必须通过严格规格校验：`https` + 精确主机 `antigravity.google` + 端口 443 + 路径 `/`。`https://user:secret@antigravity.google/`、`https://antigravity.google/?token=…`、`https://antigravity.google/#x`、`https://antigravity.google:8443/`、`https://antigravity.google/docs` 全部在请求前被拒绝（`SKIP`），报告只记类别与规范化目标，不保留原文；
- 报告内所有完整 URL 一律替换为 `[redacted-url]`，端点只以 `host:443/` 形式出现；
- 任何「账号是否有资格」的结论都不在工具能力范围内，一律 UNKNOWN。

## 7. 上游背景与证据边界（固定版本）

本工具是独立实现，不复用也不执行上游项目的任何代码。写作时审查的上游为 `lingye121/antigravity-cli-diagnostics`，固定提交 `6c99f91844e0cb5505e217d6402994c2af6f0a81`。基于该版本源码可确认的事实：

1. 该项目不是地区配置器。它针对 Windows x64 的 Antigravity CLI 1.5.16，交付的是一个二进制补丁流程。
2. `patch_agy.py` 先校验原文件 SHA-256 等于 `eaec8e3f…bff8`，再检查偏移 `0x02BEAA32` 处的机器码 `48 85 C0`（`TEST RAX,RAX`），替换为 `31 C0 90`（`XOR EAX,EAX; NOP`），写入新文件并校验其余字节未变；README 将其描述为让 `AuthStatus.EligibilityError` 恒返回 nil，从而绕过客户端资格拦截。
3. 仓库同时提供 `一键安装.bat`，会直接就地修改用户目录下的 `agy.exe` 并留 `.bak` 备份。
4. 作者自述的测试报告记录：原版签名 `Valid (Google LLC)`、修改版签名 `HashMismatch`、原版模型请求报 `Eligibility check failed`、修改版请求返回 `OK`。

证据边界（必须区分）：

- 以上 1–3 是**固定版本源码事实**；4 是**作者自述**，上游未独立复现。
- 本任务**没有**执行安装器或补丁器，**没有**验证上述二进制哈希，**没有**发起任何模型请求。
- 修改后签名变为 `HashMismatch` 意味着二进制完整性已被破坏；单次请求成功不构成官方使用资格或长期可用性的证明。
- 本机是否安装了 CLI、版本是否与 1.5.16 一致，由本工具实测；实测不到即 UNKNOWN，不做推断。

## 8. 测试

```powershell
# 双宿主跑同一套静态/模拟测试
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\run-tests.ps1
pwsh -NoProfile -File .\tests\run-tests.ps1
```

测试覆盖：配置模板校验、禁止字段拦截、脚本静态禁用命令扫描、模拟 CLI 存在/缺失两条路径、脱敏有效性、网络检查关闭路径、端点凭据夹带拒绝（userinfo/query/fragment/非标准端口/子路径）、`-DryRun` 不发请求、同秒连续两次运行目录不冲突且不覆盖旧报告。测试只在 `%TEMP%` 下建临时文件，跑完清理，不触碰真实安装，也不进行任何真实联网。

## 9. 已知限制

- 工具只回答「本机环境是什么样」，不回答「为什么账号被判无资格」；后者属服务端，超出只读诊断范围。
- Go 构建的二进制常常没有 Windows 版本资源与 Authenticode 签名，此时 `file_version` 为空、`signature_status` 多为 `NotSigned`，属正常现象。
- 不解析 CLI 配置文件内容，也不读取认证缓存，因此无法判断当前登录账号状态。
