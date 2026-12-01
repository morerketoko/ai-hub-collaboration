#requires -Version 5.1
<#
.SYNOPSIS
  agy-diagnostics —— Antigravity CLI 只读环境诊断工具。

.DESCRIPTION
  只读采集三类事实：
    1) 宿主环境（Windows 版本、PowerShell 宿主、是否为管理员进程）；
    2) agy 命令位置、文件版本、Authenticode 签名状态、SHA-256；
    3) 代理相关环境变量「是否存在」（只记录布尔值，不读取变量值）。
  可选：对「有官方公开文档依据」的端点做连通性检查（默认关闭）。

  明确不做：
    - 不修改系统、注册表、PATH、代理、DNS、证书、防火墙或用户级环境变量；
    - 不修改、覆盖、替换、签名绕过或删除 agy.exe；
    - 不读取、打印或上传 token、Cookie、API Key、密码、认证缓存、账号数据库；
    - 不发起模型请求、不自动登录、不探测地区资格、不做 IP 地理定位；
    - 不执行任何外部程序（包括 agy 自身），只读取文件元数据。

.PARAMETER ConfigPath
  诊断配置 JSON 路径。缺省使用内置默认值（网络检查关闭，cli_path=auto）。

.PARAMETER OutputDirectory
  输出根目录，优先于配置中的 output.directory。缺省为 %TEMP%\agy-diagnostics。

.PARAMETER ValidateOnly
  只校验配置并输出结论，不执行任何检查。

.PARAMETER NoNetwork
  强制关闭网络检查，即使配置里开启。

.PARAMETER DryRun
  预演：执行本地检查并写入报告，但网络端点只做规格校验（https/白名单主机/443/根路径，
  拒绝 userinfo、query、fragment），不发起任何请求。

.EXAMPLE
  powershell.exe -NoProfile -File .\agy-diagnostics.ps1 -ValidateOnly -ConfigPath .\diagnostics.config.example.json

.EXAMPLE
  pwsh -NoProfile -File .\agy-diagnostics.ps1 -ConfigPath .\diagnostics.config.example.json

.NOTES
  退出码：0 完成（允许存在 UNKNOWN 项）；2 配置/参数错误；3 报告写入失败。
#>
[CmdletBinding()]
param(
  [string]$ConfigPath = '',
  [string]$OutputDirectory = '',
  [switch]$ValidateOnly,
  [switch]$NoNetwork,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$script:ToolName = 'agy-diagnostics'
$script:SupportedSchema = '1.0'
# 只允许经官方公开文档确认的主机名（Antigravity 官方站点与安装脚本域名）。
$script:DocumentedHosts = @('antigravity.google')
$script:ForbiddenKeys = @('region', 'country', 'fake_location', 'eligibility_override', 'exit_region', 'geo_override')
$script:Redact = $true
$script:Log = New-Object System.Collections.Generic.List[string]

function Write-Log {
  param([string]$Message)
  [void]$script:Log.Add($Message)
}

function Get-Prop {
  param($Object, [string]$Name, $Default = $null)
  if ($null -eq $Object) { return $Default }
  $prop = $Object.PSObject.Properties[$Name]
  if ($null -eq $prop) { return $Default }
  return $prop.Value
}

function New-DefaultConfig {
  return [pscustomobject]@{
    schema_version = $script:SupportedSchema
    cli_path       = 'auto'
    timeout_seconds = 5
    checks         = [pscustomobject]@{
      host           = $true
      cli            = $true
      file_integrity = $true
      proxy_env      = $true
      network        = [pscustomobject]@{
        enabled   = $false
        endpoints = @('https://antigravity.google')
      }
    }
    output         = [pscustomobject]@{
      directory = ''
      format    = @('json', 'markdown')
    }
    privacy        = [pscustomobject]@{
      redact = $true
    }
  }
}

function Find-ForbiddenKey {
  param($Node, [string]$Path, [System.Collections.Generic.List[string]]$Hits)
  if ($null -eq $Node) { return }
  if ($Node -is [System.Collections.IEnumerable] -and -not ($Node -is [string])) {
    $i = 0
    foreach ($item in $Node) {
      Find-ForbiddenKey -Node $item -Path ($Path + '[' + $i + ']') -Hits $Hits
      $i++
    }
    return
  }
  if ($Node -is [pscustomobject]) {
    foreach ($prop in $Node.PSObject.Properties) {
      if ($script:ForbiddenKeys -contains $prop.Name.ToLowerInvariant()) {
        [void]$Hits.Add($Path + '.' + $prop.Name)
      }
      Find-ForbiddenKey -Node $prop.Value -Path ($Path + '.' + $prop.Name) -Hits $Hits
    }
  }
}

function Test-Config {
  param($Config)
  $errors = New-Object System.Collections.Generic.List[string]

  $schema = Get-Prop $Config 'schema_version' $null
  if ($schema -ne $script:SupportedSchema) {
    [void]$errors.Add("schema_version 必须为 '$($script:SupportedSchema)'，实际为 '$schema'")
  }

  $cliPath = Get-Prop $Config 'cli_path' $null
  if (-not ($cliPath -is [string]) -or [string]::IsNullOrWhiteSpace($cliPath)) {
    [void]$errors.Add('cli_path 必须是非空字符串（auto 或 agy.exe 的绝对路径）')
  }

  $timeout = Get-Prop $Config 'timeout_seconds' $null
  $timeoutOk = $false
  try {
    $timeoutValue = [int]$timeout
    if ($timeoutValue -ge 1 -and $timeoutValue -le 60) { $timeoutOk = $true }
  } catch { $timeoutOk = $false }
  if (-not $timeoutOk) { [void]$errors.Add('timeout_seconds 必须是 1..60 的整数') }

  $checks = Get-Prop $Config 'checks' $null
  if ($null -eq $checks) {
    [void]$errors.Add('checks 缺失')
  } else {
    foreach ($name in @('host', 'cli', 'file_integrity', 'proxy_env')) {
      $value = Get-Prop $checks $name $null
      if (-not ($value -is [bool])) { [void]$errors.Add("checks.$name 必须是布尔值") }
    }
    $network = Get-Prop $checks 'network' $null
    if ($null -eq $network) {
      [void]$errors.Add('checks.network 缺失')
    } else {
      $enabled = Get-Prop $network 'enabled' $null
      if (-not ($enabled -is [bool])) { [void]$errors.Add('checks.network.enabled 必须是布尔值') }
      $endpoints = @(Get-Prop $network 'endpoints' @())
      for ($i = 0; $i -lt $endpoints.Count; $i++) {
        $uri = $null
        # 错误信息只带下标，不回显端点原文，避免 userinfo/query 中的凭据进入 stdout。
        if (-not [Uri]::TryCreate([string]$endpoints[$i], [UriKind]::Absolute, [ref]$uri)) {
          [void]$errors.Add("checks.network.endpoints[$i] 不是合法绝对 URL（原文不回显）")
          continue
        }
        if ($uri.Scheme -ne 'https') {
          [void]$errors.Add("checks.network.endpoints[$i] 只允许 https（原文不回显）")
        }
      }
    }
  }

  $output = Get-Prop $Config 'output' $null
  if ($null -eq $output) {
    [void]$errors.Add('output 缺失')
  } else {
    $formats = @(Get-Prop $output 'format' @('json', 'markdown'))
    foreach ($format in $formats) {
      if (@('json', 'markdown') -notcontains $format) { [void]$errors.Add("output.format 不支持: $format") }
    }
  }

  $privacy = Get-Prop $Config 'privacy' $null
  if ($null -eq $privacy -or -not ((Get-Prop $privacy 'redact' $null) -is [bool])) {
    [void]$errors.Add('privacy.redact 必须是布尔值')
  }

  $hits = New-Object System.Collections.Generic.List[string]
  Find-ForbiddenKey -Node $Config -Path 'config' -Hits $hits
  foreach ($hit in $hits) {
    [void]$errors.Add("配置含禁止字段（本工具不提供地区/资格相关配置）: $hit")
  }

  return $errors
}

function Protect-Text {
  param([string]$Text)
  if (-not $script:Redact -or [string]::IsNullOrEmpty($Text)) { return $Text }
  $result = $Text
  if ($env:USERPROFILE) { $result = $result.Replace($env:USERPROFILE, '%USERPROFILE%') }
  if ($env:USERNAME) { $result = $result.Replace($env:USERNAME, '%USERNAME%') }
  if ($env:COMPUTERNAME) { $result = $result.Replace($env:COMPUTERNAME, '%COMPUTERNAME%') }
  # 一律脱敏：报告不保留任何完整 URL（含官方域名），端点只以规范化 host:port/path 形式出现。
  $result = [regex]::Replace($result, '(?i)\bhttps?://[^\s"''<>)]+', '[redacted-url]')
  $result = [regex]::Replace($result, '\b\d{1,3}(\.\d{1,3}){3}\b', '[redacted-ip]')
  return $result
}

function Invoke-HostCheck {
  $result = [ordered]@{
    status        = 'UNKNOWN'
    os_caption    = $null
    os_version    = $null
    os_build      = $null
    os_arch       = $null
    ps_version    = $PSVersionTable.PSVersion.ToString()
    ps_edition    = $PSVersionTable.PSEdition
    process_64bit = [Environment]::Is64BitProcess
    elevated      = $null
    notes         = @()
  }
  try {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
    $result.os_caption = $os.Caption
    $result.os_version = $os.Version
    $result.os_build = $os.BuildNumber
    $result.os_arch = $os.OSArchitecture
    $result.status = 'OK'
  } catch {
    $result.notes = @('CIM 查询失败: ' + $_.Exception.GetType().Name)
  }
  try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    $result.elevated = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  } catch {
    $result.elevated = $null
    $result.notes += '管理员状态无法判定: UNKNOWN'
  }
  return $result
}

function Resolve-AgyCandidate {
  param([string]$Preferred)
  $candidates = New-Object System.Collections.Generic.List[object]

  if ($Preferred -and $Preferred -ne 'auto') {
    [void]$candidates.Add([pscustomobject]@{ source = 'explicit'; path = $Preferred })
  } else {
    $commands = @(Get-Command -Name 'agy' -All -ErrorAction SilentlyContinue)
    foreach ($command in $commands) {
      $path = $null
      if ($command.CommandType -eq 'Application') { $path = $command.Source }
      elseif ($command.CommandType -eq 'ExternalScript') { $path = $command.Source }
      if ($path) {
        [void]$candidates.Add([pscustomobject]@{ source = 'path'; path = $path })
      } else {
        [void]$candidates.Add([pscustomobject]@{ source = 'path_unresolved'; path = [string]$command.Name })
      }
    }
    if ($env:LOCALAPPDATA) {
      [void]$candidates.Add([pscustomobject]@{
          source = 'documented_default'
          path   = (Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe')
        })
    }
  }
  return $candidates
}

function Invoke-CliCheck {
  param([string]$Preferred)
  $result = [ordered]@{
    status            = 'UNKNOWN'
    found             = $false
    discovery         = 'none'
    path              = $null
    file_version      = $null
    product_version   = $null
    size_bytes        = $null
    last_write_utc    = $null
    checks            = @()
    notes             = @()
  }
  $candidates = Resolve-AgyCandidate -Preferred $Preferred
  foreach ($candidate in $candidates) {
    $exists = $false
    try { $exists = Test-Path -LiteralPath $candidate.path -PathType Leaf } catch { $exists = $false }
    $result.checks += [pscustomobject]@{
      source = $candidate.source
      exists = [bool]$exists
    }
    if ($exists -and -not $result.found) {
      $file = Get-Item -LiteralPath $candidate.path
      $result.found = $true
      $result.discovery = $candidate.source
      $result.path = $file.FullName
      $result.size_bytes = $file.Length
      $result.last_write_utc = $file.LastWriteTimeUtc.ToString('yyyy-MM-ddTHH:mm:ssZ')
      try {
        $result.file_version = $file.VersionInfo.FileVersion
        $result.product_version = $file.VersionInfo.ProductVersion
      } catch {
        $result.notes += '文件版本信息不可读: UNKNOWN'
      }
    }
  }
  if ($result.found) {
    if ([string]::IsNullOrWhiteSpace([string]$result.file_version)) {
      $result.notes += 'FileVersion 为空（Go 构建常见）。CLI 版本请由用户手动执行 agy --version 确认，本工具不执行该命令。'
    }
    $result.status = 'OK'
  } else {
    $result.notes += '未发现 agy 可执行文件；版本/签名/哈希一律 UNKNOWN。'
  }
  return $result
}

function Invoke-IntegrityCheck {
  param([string]$Path)
  $result = [ordered]@{
    status            = 'UNKNOWN'
    sha256            = $null
    signature_status  = $null
    signature_subject = $null
    notes             = @()
  }
  if ([string]::IsNullOrWhiteSpace($Path)) {
    $result.notes = @('无可用 CLI 路径，跳过')
    return $result
  }
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    $result.notes = @('路径不存在，跳过')
    return $result
  }
  try {
    $result.sha256 = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
  } catch {
    $result.notes += 'SHA-256 计算失败: ' + $_.Exception.GetType().Name
  }
  try {
    $signature = Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop
    $result.signature_status = [string]$signature.Status
    if ($signature.SignerCertificate) {
      $result.signature_subject = $signature.SignerCertificate.Subject
    }
  } catch {
    $result.signature_status = 'UnknownError'
    $result.notes += 'Authenticode 读取失败: ' + $_.Exception.GetType().Name
  }
  if ($result.sha256) { $result.status = 'OK' }
  return $result
}

function Invoke-ProxyCheck {
  $names = @('HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'NO_PROXY')
  $result = [ordered]@{ status = 'OK'; variables = [ordered]@{}; notes = @() }
  foreach ($name in $names) {
    $value = [Environment]::GetEnvironmentVariable($name)
    $result.variables[$name.ToLowerInvariant() + '_set'] = -not [string]::IsNullOrWhiteSpace($value)
  }
  $result.notes = @('仅记录变量是否存在，不读取、不输出变量值。')
  return $result
}

function Get-EndpointSpec {
  param([string]$Url)
  # 纯校验，不发请求、不回显原文。只接受 https + 精确白名单主机 + 443 + 根路径，
  # 且拒绝 userinfo / query / fragment —— 这些位置是凭据与令牌最常见的夹带点。
  $spec = [ordered]@{
    ok     = $false
    target = $null
    host   = $null
    port   = $null
    path   = $null
    error  = 'invalid_url'
  }
  $uri = $null
  if (-not [Uri]::TryCreate($Url, [UriKind]::Absolute, [ref]$uri)) { return $spec }
  if ($uri.Scheme -ne 'https') { $spec.error = 'scheme_not_https'; return $spec }
  $hostName = [string]$uri.Host
  if ([string]::IsNullOrWhiteSpace($hostName) -or $script:DocumentedHosts -notcontains $hostName.ToLowerInvariant()) {
    $spec.error = 'host_not_documented'
    return $spec
  }
  if (-not [string]::IsNullOrEmpty($uri.UserInfo)) { $spec.error = 'userinfo_not_allowed'; return $spec }
  if (-not [string]::IsNullOrEmpty($uri.Query)) { $spec.error = 'query_not_allowed'; return $spec }
  if (-not [string]::IsNullOrEmpty($uri.Fragment)) { $spec.error = 'fragment_not_allowed'; return $spec }
  if ($uri.Port -ne 443) { $spec.error = 'port_not_443'; return $spec }
  if ($uri.AbsolutePath -ne '/') { $spec.error = 'path_not_root'; return $spec }
  $spec.ok = $true
  $spec.host = $hostName.ToLowerInvariant()
  $spec.port = 443
  $spec.path = '/'
  $spec.target = $spec.host + ':443/'
  $spec.error = $null
  return $spec
}

function Test-Endpoint {
  param([string]$Url, [int]$TimeoutSeconds, [bool]$DryRun)
  $result = [ordered]@{
    target      = $null
    host        = $null
    port        = $null
    path        = $null
    status      = 'UNKNOWN'
    http_status = $null
    error_type  = $null
    elapsed_ms  = $null
  }
  $spec = Get-EndpointSpec -Url $Url
  $result.host = $spec.host
  $result.port = $spec.port
  $result.path = $spec.path
  $result.target = $spec.target
  if (-not $spec.ok) {
    # 不合规端点在任何网络请求之前拒绝，错误只报类别，不回显原文。
    $result.status = 'SKIP'
    $result.error_type = $spec.error
    return $result
  }
  if ($DryRun) {
    $result.status = 'SKIP'
    $result.error_type = 'dry_run'
    return $result
  }
  $safeUrl = 'https://' + $spec.host + $spec.path
  $watch = [Diagnostics.Stopwatch]::StartNew()
  try {
    $response = Invoke-WebRequest -Uri $safeUrl -Method Head -UseBasicParsing -TimeoutSec $TimeoutSeconds -MaximumRedirection 0 -ErrorAction Stop
    $result.http_status = [int]$response.StatusCode
    $result.status = 'OK'
  } catch {
    $exception = $_.Exception
    if ($exception.Response) {
      $result.http_status = [int]$exception.Response.StatusCode
      $result.status = 'OK'
      $result.error_type = 'http_status'
    } elseif ($exception -is [System.Net.WebException]) {
      switch ([string]$exception.Status) {
        'NameResolutionFailure' { $result.error_type = 'dns' }
        'TrustFailure' { $result.error_type = 'tls' }
        'Timeout' { $result.error_type = 'timeout' }
        default { $result.error_type = 'network' }
      }
      $result.status = 'FAIL'
    } else {
      $result.error_type = $exception.GetType().Name
      $result.status = 'FAIL'
    }
  } finally {
    $watch.Stop()
    $result.elapsed_ms = [int]$watch.ElapsedMilliseconds
  }
  return $result
}

function Invoke-NetworkCheck {
  param($NetworkConfig, [int]$TimeoutSeconds, [bool]$Disabled, [bool]$DryRun)
  $result = [ordered]@{ status = 'SKIP'; enabled = $false; results = @(); notes = @() }
  $enabled = [bool](Get-Prop $NetworkConfig 'enabled' $false)
  if ($Disabled) {
    $result.notes = @('已由 -NoNetwork 关闭')
    return $result
  }
  if (-not $enabled) {
    $result.notes = @('配置未启用网络检查')
    return $result
  }
  $endpoints = @(Get-Prop $NetworkConfig 'endpoints' @())
  if ($endpoints.Count -eq 0) {
    $result.notes = @('未配置端点，跳过')
    return $result
  }
  $result.enabled = $true
  $items = New-Object System.Collections.Generic.List[object]
  foreach ($endpoint in $endpoints) {
    [void]$items.Add((Test-Endpoint -Url ([string]$endpoint) -TimeoutSeconds $TimeoutSeconds -DryRun $DryRun))
  }
  $result.results = $items.ToArray()
  if ($DryRun) {
    $result.notes = @('DryRun：只校验端点规格，未发起任何请求')
  }
  if (@($items | Where-Object { $_.status -eq 'OK' }).Count -gt 0) {
    $result.status = 'OK'
  } elseif (@($items | Where-Object { $_.status -eq 'FAIL' }).Count -gt 0) {
    $result.status = 'FAIL'
  } else {
    $result.status = 'SKIP'
  }
  return $result
}

function Get-Field {
  param($Object, [string]$Name, $Default = $null)
  if ($null -eq $Object) { return $Default }
  if ($Object -is [System.Collections.IDictionary]) {
    if ($Object.Contains($Name)) { return $Object[$Name] }
    return $Default
  }
  return (Get-Prop -Object $Object -Name $Name -Default $Default)
}

function ConvertTo-Markdown {
  param($Report)
  $lines = New-Object System.Collections.Generic.List[string]
  [void]$lines.Add('# agy-diagnostics 报告（只读）')
  [void]$lines.Add('')
  [void]$lines.Add('- 生成时间：' + $Report.generated_at)
  [void]$lines.Add('- 工具：' + $Report.tool + ' / schema ' + $Report.schema_version)
  [void]$lines.Add('- 模式：' + $Report.mode)
  [void]$lines.Add('')
  [void]$lines.Add('| 检查项 | 状态 | 说明 |')
  [void]$lines.Add('|---|---|---|')
  foreach ($name in $Report.checks.Keys) {
    $check = $Report.checks[$name]
    $note = ''
    $notesValue = Get-Field -Object $check -Name 'notes' -Default @()
    if ($notesValue) { $note = (@($notesValue) -join '；') }
    [void]$lines.Add('| ' + $name + ' | ' + (Get-Field -Object $check -Name 'status' -Default 'UNKNOWN') + ' | ' + $note + ' |')
  }
  [void]$lines.Add('')
  [void]$lines.Add('## 宿主')
  [void]$lines.Add('')
  $hostInfo = $Report.checks['host']
  [void]$lines.Add('- OS：' + [string](Get-Field $hostInfo 'os_caption') + ' ' + [string](Get-Field $hostInfo 'os_version') + ' build ' + [string](Get-Field $hostInfo 'os_build') + ' / ' + [string](Get-Field $hostInfo 'os_arch'))
  [void]$lines.Add('- PowerShell：' + [string](Get-Field $hostInfo 'ps_version') + ' (' + [string](Get-Field $hostInfo 'ps_edition') + ')，64 位进程：' + [string](Get-Field $hostInfo 'process_64bit') + '，管理员：' + [string](Get-Field $hostInfo 'elevated'))
  [void]$lines.Add('')
  [void]$lines.Add('## agy')
  [void]$lines.Add('')
  $cliInfo = $Report.checks['cli']
  [void]$lines.Add('- 是否找到：' + [string](Get-Field $cliInfo 'found') + '（来源：' + [string](Get-Field $cliInfo 'discovery') + '）')
  [void]$lines.Add('- 路径：' + [string](Get-Field $cliInfo 'path'))
  [void]$lines.Add('- FileVersion：' + [string](Get-Field $cliInfo 'file_version'))
  $integrity = $Report.checks['file_integrity']
  [void]$lines.Add('- SHA-256：' + [string](Get-Field $integrity 'sha256'))
  [void]$lines.Add('- 签名状态：' + [string](Get-Field $integrity 'signature_status'))
  [void]$lines.Add('')
  [void]$lines.Add('## 代理变量（仅存在性）')
  [void]$lines.Add('')
  $proxyInfo = $Report.checks['proxy_env']
  foreach ($key in $proxyInfo.variables.Keys) {
    [void]$lines.Add('- ' + $key + '：' + [string]$proxyInfo.variables[$key])
  }
  [void]$lines.Add('')
  [void]$lines.Add('## 网络检查（仅规范化目标，不含原始 URL）')
  [void]$lines.Add('')
  $networkInfo = $Report.checks['network']
  [void]$lines.Add('- 总状态：' + [string](Get-Field $networkInfo 'status'))
  foreach ($item in @(Get-Field $networkInfo 'results' @())) {
    if ($null -eq $item) { continue }
    $targetText = [string](Get-Field $item 'target')
    if ([string]::IsNullOrEmpty($targetText)) { $targetText = '(不合规端点，已拒绝，不记录原文)' }
    [void]$lines.Add('- ' + $targetText + ' → ' + [string](Get-Field $item 'status') + ' / ' + [string](Get-Field $item 'error_type'))
  }
  [void]$lines.Add('')
  [void]$lines.Add('## 未验证项（UNKNOWN）')
  [void]$lines.Add('')
  if (@($Report.unknowns).Count -eq 0) {
    [void]$lines.Add('- 无')
  } else {
    foreach ($unknown in @($Report.unknowns)) { [void]$lines.Add('- ' + [string]$unknown) }
  }
  [void]$lines.Add('')
  [void]$lines.Add('> 本报告由只读诊断工具生成，不含凭据；如启用隐私脱敏，用户目录、主机名、IP 与非常规 URL 已在写入前替换。')
  return ($lines -join "`n")
}

# ---------------- main ----------------

if ($ConfigPath) {
  if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
    Write-Output ('ERROR: 找不到配置文件: ' + $ConfigPath)
    exit 2
  }
  try {
    $config = [IO.File]::ReadAllText($ConfigPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
  } catch {
    Write-Output ('ERROR: 配置不是合法 JSON: ' + $_.Exception.Message)
    exit 2
  }
} else {
  $config = New-DefaultConfig
}

$errors = Test-Config -Config $config
if ($errors.Count -gt 0) {
  Write-Output 'ERROR: 配置校验失败'
  foreach ($item in $errors) { Write-Output ('  - ' + $item) }
  exit 2
}

Write-Log 'config: ok'

if ($ValidateOnly) {
  Write-Output 'RESULT: CONFIG_OK'
  Write-Output ('schema_version=' + (Get-Prop $config 'schema_version' ''))
  Write-Output ('cli_path=' + (Get-Prop $config 'cli_path' ''))
  Write-Output ('network_enabled=' + (Get-Prop (Get-Prop $config 'checks' $null) 'network' $null | ForEach-Object { Get-Prop $_ 'enabled' $false }))
  exit 0
}

$script:Redact = [bool](Get-Prop (Get-Prop $config 'privacy' $null) 'redact' $true)
$startedAt = Get-Date
$runMode = 'read-only'
if ($DryRun) { $runMode = 'read-only (dry-run, no network request)' }
$report = [ordered]@{
  tool         = $script:ToolName
  schema_version = $script:SupportedSchema
  generated_at = $startedAt.ToString('yyyy-MM-ddTHH:mm:sszzz')
  mode         = $runMode
  checks       = [ordered]@{}
  unknowns     = @()
}

$checksConfig = Get-Prop $config 'checks' $null
$timeoutSeconds = [int](Get-Prop $config 'timeout_seconds' 5)

$hostCheck = $null
if ([bool](Get-Prop $checksConfig 'host' $true)) {
  $hostCheck = Invoke-HostCheck
  $report.checks['host'] = $hostCheck
} else {
  $report.checks['host'] = [ordered]@{ status = 'SKIP'; notes = @('配置已关闭') }
  $hostCheck = $report.checks['host']
}

$cliPath = [string](Get-Prop $config 'cli_path' 'auto')
$cliCheck = [ordered]@{ status = 'SKIP'; found = $false; discovery = 'none'; path = $null; notes = @('配置已关闭') }
if ([bool](Get-Prop $checksConfig 'cli' $true)) {
  $cliCheck = Invoke-CliCheck -Preferred $cliPath
  $report.checks['cli'] = $cliCheck
} else {
  $report.checks['cli'] = $cliCheck
}

if ([bool](Get-Prop $checksConfig 'file_integrity' $true)) {
  $targetPath = $null
  if ($cliCheck.found) { $targetPath = [string]$cliCheck.path }
  $report.checks['file_integrity'] = Invoke-IntegrityCheck -Path $targetPath
} else {
  $report.checks['file_integrity'] = [ordered]@{ status = 'SKIP'; notes = @('配置已关闭') }
}

if ([bool](Get-Prop $checksConfig 'proxy_env' $true)) {
  $report.checks['proxy_env'] = Invoke-ProxyCheck
} else {
  $report.checks['proxy_env'] = [ordered]@{ status = 'SKIP'; notes = @('配置已关闭') }
}

$networkConfig = Get-Prop $checksConfig 'network' $null
$report.checks['network'] = Invoke-NetworkCheck -NetworkConfig $networkConfig -TimeoutSeconds $timeoutSeconds -Disabled ([bool]$NoNetwork) -DryRun ([bool]$DryRun)

# 汇总 UNKNOWN
$unknowns = New-Object System.Collections.Generic.List[string]
if (-not $cliCheck.found) {
  [void]$unknowns.Add('CLI 未发现：版本、签名、哈希均为 UNKNOWN')
} elseif ([string]::IsNullOrWhiteSpace([string]$cliCheck.file_version)) {
  [void]$unknowns.Add('CLI FileVersion 为空：实际版本需手动执行 agy --version 确认')
}
if ($report.checks['file_integrity'].signature_status -eq 'UnknownError') {
  [void]$unknowns.Add('Authenticode 签名状态无法读取')
}
if ($report.checks['network'].status -eq 'SKIP') {
  [void]$unknowns.Add('网络连通性未检测（默认关闭或缺少有官方文档依据的端点）')
}
$report.unknowns = $unknowns.ToArray()

# 输出目录：每次运行必须唯一（毫秒 + 随机后缀）；已存在则换名重试，绝不覆盖既有报告。
$configuredOutput = [string](Get-Prop (Get-Prop $config 'output' $null) 'directory' '')
$root = $OutputDirectory
if (-not $root) { $root = $configuredOutput }
if (-not $root) { $root = Join-Path $env:TEMP 'agy-diagnostics' }
$runDirectory = $null
$attempt = 0
while (-not $runDirectory) {
  $attempt++
  $suffix = [Guid]::NewGuid().ToString('N').Substring(0, 4)
  $candidate = Join-Path $root ('run-' + $startedAt.ToString('yyyyMMdd-HHmmss-fff') + '-' + $suffix)
  if (-not (Test-Path -LiteralPath $candidate)) { $runDirectory = $candidate }
  if ($attempt -ge 5 -and -not $runDirectory) {
    Write-Output 'ERROR: 无法分配唯一输出目录（连续 5 次冲突），拒绝覆盖既有报告'
    exit 3
  }
}

$formats = @(Get-Prop (Get-Prop $config 'output' $null) 'format' @('json', 'markdown'))

try {
  if (-not (Test-Path -LiteralPath $runDirectory)) {
    New-Item -ItemType Directory -Path $runDirectory -Force | Out-Null
  }
  $jsonText = $report | ConvertTo-Json -Depth 8
  $jsonText = Protect-Text -Text $jsonText
  $jsonPath = Join-Path $runDirectory 'agy-diagnostics.json'
  [IO.File]::WriteAllText($jsonPath, $jsonText, (New-Object Text.UTF8Encoding($false)))

  if ($formats -contains 'markdown') {
    $markdownText = ConvertTo-Markdown -Report $report
    $markdownText = Protect-Text -Text $markdownText
    $markdownPath = Join-Path $runDirectory 'agy-diagnostics.md'
    [IO.File]::WriteAllText($markdownPath, $markdownText, (New-Object Text.UTF8Encoding($false)))
  }
} catch {
  Write-Output ('ERROR: 报告写入失败: ' + $_.Exception.Message)
  exit 3
}

Write-Output 'RESULT: COMPLETED'
foreach ($name in $report.checks.Keys) {
  Write-Output ('  ' + $name.PadRight(15) + ' ' + $report.checks[$name].status)
}
Write-Output ('  output          ' + $runDirectory)
Write-Output ('  unknown_items   ' + @($report.unknowns).Count)
exit 0
