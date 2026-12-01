#requires -Version 5.1
<#
.SYNOPSIS
  agy-diagnostics 的静态/模拟测试（不安装依赖，不触碰真实安装）。

.DESCRIPTION
  覆盖：配置模板校验、禁止字段拦截、脚本静态禁用命令扫描、模拟 CLI 存在/缺失、
  脱敏有效性、网络检查关闭路径。所有临时文件建在 %TEMP% 下并在结束时清理。

.EXITCODE
  0 全部通过；1 有失败项
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$testRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$toolRoot = Split-Path -Parent $testRoot
$scriptPath = Join-Path $toolRoot 'agy-diagnostics.ps1'
$exampleConfig = Join-Path $toolRoot 'diagnostics.config.example.json'
$fixtureDir = Join-Path $testRoot 'fixtures'

$hostExe = (Get-Process -Id $PID).Path
$workRoot = Join-Path $env:TEMP ('agy-diag-tests-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $workRoot -Force | Out-Null

$script:Failures = 0
$script:Passes = 0

function Write-Case {
  param([string]$Name, [bool]$Ok, [string]$Detail = '')
  $suffix = ''
  if ($Detail) { $suffix = '  (' + $Detail + ')' }
  if ($Ok) {
    $script:Passes++
    Write-Output ('PASS  ' + $Name + $suffix)
  } else {
    $script:Failures++
    Write-Output ('FAIL  ' + $Name + '  ' + $Detail)
  }
}

function Invoke-Tool {
  param([string[]]$Arguments)
  $output = & $hostExe -NoProfile -File $scriptPath @Arguments 2>&1
  $code = $LASTEXITCODE
  return [pscustomobject]@{ Output = (@($output) -join "`n"); ExitCode = $code }
}

function New-TestConfig {
  param(
    [string]$Path,
    [string]$CliPath,
    [bool]$NetworkEnabled = $false,
    [string]$OutDir = ''
  )
  $config = [ordered]@{
    schema_version  = '1.0'
    cli_path        = $CliPath
    timeout_seconds = 5
    checks          = [ordered]@{
      host           = $true
      cli            = $true
      file_integrity = $true
      proxy_env      = $true
      network        = [ordered]@{ enabled = $NetworkEnabled; endpoints = @('https://antigravity.google') }
    }
    output          = [ordered]@{ directory = $OutDir; format = @('json', 'markdown') }
    privacy         = [ordered]@{ redact = $true }
  }
  $json = $config | ConvertTo-Json -Depth 6
  [IO.File]::WriteAllText($Path, $json, (New-Object Text.UTF8Encoding($false)))
}

try {
  # T1 模板配置校验
  $result = Invoke-Tool -Arguments @('-ValidateOnly', '-ConfigPath', $exampleConfig)
  Write-Case -Name 'T1 模板配置通过校验' -Ok ($result.ExitCode -eq 0 -and $result.Output -match 'RESULT: CONFIG_OK') -Detail ('exit=' + $result.ExitCode)

  # T2 禁止字段拦截
  $forbidden = Join-Path $fixtureDir 'config-forbidden-field.json'
  $result = Invoke-Tool -Arguments @('-ValidateOnly', '-ConfigPath', $forbidden)
  Write-Case -Name 'T2 禁止字段被拒绝' -Ok ($result.ExitCode -eq 2 -and $result.Output -match '禁止字段') -Detail ('exit=' + $result.ExitCode)

  # T3 静态扫描禁用命令
  $source = [IO.File]::ReadAllText($scriptPath)
  $banned = @(
    'Set-ItemProperty', 'New-ItemProperty', 'Remove-ItemProperty', 'Set-ExecutionPolicy',
    'Start-Process', 'Invoke-Expression', 'Invoke-RestMethod', 'schtasks', 'netsh',
    'reg.exe', 'icacls', 'takeown', 'bcdedit', 'Copy-Item', 'Move-Item', 'Remove-Item',
    'Set-Item', '-Method Post', 'Cookies', 'Login Data', 'id_rsa', '.ssh', 'credential'
  )
  $hits = @($banned | Where-Object { $source.IndexOf($_, [StringComparison]::OrdinalIgnoreCase) -ge 0 })
  Write-Case -Name 'T3 脚本不含禁用命令/敏感读取' -Ok ($hits.Count -eq 0) -Detail ('hits=' + ($hits -join ','))

  # T4 模拟 CLI 存在
  $fakeCli = Join-Path $workRoot 'agy.exe'
  $bytes = New-Object byte[] 256
  $bytes[0] = 0x4D; $bytes[1] = 0x5A
  [IO.File]::WriteAllBytes($fakeCli, $bytes)
  $expectedHash = (Get-FileHash -LiteralPath $fakeCli -Algorithm SHA256).Hash
  $outDir4 = Join-Path $workRoot 'out-t4'
  $config4 = Join-Path $workRoot 'config-t4.json'
  New-TestConfig -Path $config4 -CliPath $fakeCli -OutDir $outDir4
  $result = Invoke-Tool -Arguments @('-ConfigPath', $config4, '-NoNetwork')
  $jsonPath = $null
  if (Test-Path $outDir4) {
    $jsonPath = (Get-ChildItem -Path $outDir4 -Recurse -Filter 'agy-diagnostics.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1).FullName
  }
  $report4 = $null
  $raw4 = ''
  if ($jsonPath) {
    $raw4 = [IO.File]::ReadAllText($jsonPath)
    $report4 = $raw4 | ConvertFrom-Json
  }
  $ok4 = $false
  if ($result.ExitCode -eq 0 -and $report4) {
    $ok4 = ($report4.checks.cli.found -eq $true) -and ($report4.checks.file_integrity.sha256 -eq $expectedHash)
  }
  Write-Case -Name 'T4 模拟 CLI 存在时识别并计算哈希' -Ok $ok4 -Detail ('exit=' + $result.ExitCode + ' sha_match=' + [bool]($report4 -and $report4.checks.file_integrity.sha256 -eq $expectedHash))

  # T5 脱敏：报告不得出现原始用户目录
  $leak5 = $false
  if ($raw4 -and $env:USERPROFILE) {
    $leak5 = $raw4.IndexOf($env:USERPROFILE, [StringComparison]::OrdinalIgnoreCase) -ge 0
  }
  Write-Case -Name 'T5 报告已脱敏用户目录' -Ok ((-not $leak5) -and [bool]$report4) -Detail ('leak=' + $leak5)

  # T6 模拟 CLI 缺失
  $missing = Join-Path $workRoot 'not-installed\agy.exe'
  $config6 = Join-Path $workRoot 'config-t6.json'
  New-TestConfig -Path $config6 -CliPath $missing -OutDir (Join-Path $workRoot 'out-t6')
  $result = Invoke-Tool -Arguments @('-ConfigPath', $config6, '-NoNetwork')
  $json6 = (Get-ChildItem -Path (Join-Path $workRoot 'out-t6') -Recurse -Filter 'agy-diagnostics.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1)
  $report6 = $null
  if ($json6) { $report6 = [IO.File]::ReadAllText($json6.FullName) | ConvertFrom-Json }
  $ok6 = ($result.ExitCode -eq 0) -and [bool]$report6 -and ($report6.checks.cli.found -eq $false) -and ($report6.checks.cli.status -eq 'UNKNOWN')
  Write-Case -Name 'T6 模拟 CLI 缺失时标 UNKNOWN' -Ok $ok6 -Detail ('exit=' + $result.ExitCode)

  # T7 代理变量只记存在性且值不外泄
  $previousProxy = $env:HTTPS_PROXY
  $env:HTTPS_PROXY = 'http://alice:secret@10.11.12.13:8080'
  try {
    $outDir7 = Join-Path $workRoot 'out-t7'
    $config7 = Join-Path $workRoot 'config-t7.json'
    New-TestConfig -Path $config7 -CliPath $missing -OutDir $outDir7
    $result = Invoke-Tool -Arguments @('-ConfigPath', $config7, '-NoNetwork')
    $json7item = (Get-ChildItem -Path $outDir7 -Recurse -Filter 'agy-diagnostics.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1)
    $raw7 = ''
    $report7 = $null
    if ($json7item) {
      $raw7 = [IO.File]::ReadAllText($json7item.FullName)
      $report7 = $raw7 | ConvertFrom-Json
    }
    $leak7 = ($raw7 -match 'alice:secret') -or ($raw7 -match '10\.11\.12\.13')
    $ok7 = [bool]$report7 -and ($report7.checks.proxy_env.variables.https_proxy_set -eq $true) -and (-not $leak7)
    Write-Case -Name 'T7 代理变量存在性记录且值不外泄' -Ok $ok7 -Detail ('leak=' + $leak7)
  } finally {
    $env:HTTPS_PROXY = $previousProxy
  }

  # T8 网络检查默认关闭
  $config8 = Join-Path $workRoot 'config-t8.json'
  New-TestConfig -Path $config8 -CliPath $missing -OutDir (Join-Path $workRoot 'out-t8')
  $result = Invoke-Tool -Arguments @('-ConfigPath', $config8)
  $json8item = (Get-ChildItem -Path (Join-Path $workRoot 'out-t8') -Recurse -Filter 'agy-diagnostics.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1)
  $report8 = $null
  if ($json8item) { $report8 = [IO.File]::ReadAllText($json8item.FullName) | ConvertFrom-Json }
  $ok8 = [bool]$report8 -and ($report8.checks.network.status -eq 'SKIP')
  Write-Case -Name 'T8 网络检查默认关闭' -Ok $ok8 -Detail ('exit=' + $result.ExitCode)

  # T9 端点凭据夹带必须被拒绝且不外泄（虚构凭据，不联网）
  $secretUrls = @(
    'https://fixtureuser:fixturesecret@antigravity.google/',
    'https://antigravity.google/?token=fixturesecret',
    'https://antigravity.google/#fixturesecret',
    'https://antigravity.google:8443/',
    'https://antigravity.google/docs'
  )
  $config9 = Join-Path $workRoot 'config-t9.json'
  $outDir9 = Join-Path $workRoot 'out-t9'
  $cfg9 = [ordered]@{
    schema_version  = '1.0'
    cli_path        = $missing
    timeout_seconds = 5
    checks          = [ordered]@{
      host           = $true
      cli            = $true
      file_integrity = $true
      proxy_env      = $true
      network        = [ordered]@{ enabled = $true; endpoints = $secretUrls }
    }
    output          = [ordered]@{ directory = $outDir9; format = @('json', 'markdown') }
    privacy         = [ordered]@{ redact = $true }
  }
  [IO.File]::WriteAllText($config9, ($cfg9 | ConvertTo-Json -Depth 6), (New-Object Text.UTF8Encoding($false)))
  $result9 = Invoke-Tool -Arguments @('-ConfigPath', $config9, '-DryRun')
  $json9item = (Get-ChildItem -Path $outDir9 -Recurse -Filter 'agy-diagnostics.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1)
  $raw9 = ''
  $report9 = $null
  if ($json9item) {
    $raw9 = [IO.File]::ReadAllText($json9item.FullName)
    $report9 = $raw9 | ConvertFrom-Json
  }
  $md9 = ''
  if ($json9item) {
    $md9item = Join-Path $json9item.DirectoryName 'agy-diagnostics.md'
    if (Test-Path $md9item) { $md9 = [IO.File]::ReadAllText($md9item) }
  }
  $expectedErrors = @('userinfo_not_allowed', 'query_not_allowed', 'fragment_not_allowed', 'port_not_443', 'path_not_root')
  $observedErrors = @()
  $requested = $false
  if ($report9) {
    foreach ($entry in @($report9.checks.network.results)) {
      $observedErrors += [string]$entry.error_type
      if ($null -ne $entry.elapsed_ms) { $requested = $true }
    }
  }
  $allRejected = $false
  if ($report9) {
    $allRejected = (@($report9.checks.network.results).Count -eq 5) -and
      (@($report9.checks.network.results | Where-Object { $_.status -ne 'SKIP' }).Count -eq 0)
  }
  $errorsMatch = (@(Compare-Object -ReferenceObject ($expectedErrors | Sort-Object) -DifferenceObject ($observedErrors | Sort-Object)).Count -eq 0)
  $leak9 = $false
  foreach ($blob in @($raw9, $md9, $result9.Output)) {
    if ($blob -and (($blob -match 'fixturesecret') -or ($blob -match 'fixtureuser'))) { $leak9 = $true }
  }
  $ok9 = $allRejected -and $errorsMatch -and (-not $requested) -and (-not $leak9)
  Write-Case -Name 'T9 端点夹带凭据/参数被拒绝且不外泄' -Ok $ok9 -Detail ('rejected=' + $allRejected + ' errors=' + ($observedErrors -join ',') + ' requested=' + $requested + ' leak=' + $leak9)

  # T10 -DryRun：合法根端点只校验，不发请求
  $config10 = Join-Path $workRoot 'config-t10.json'
  $outDir10 = Join-Path $workRoot 'out-t10'
  New-TestConfig -Path $config10 -CliPath $missing -NetworkEnabled $true -OutDir $outDir10
  $result10 = Invoke-Tool -Arguments @('-ConfigPath', $config10, '-DryRun')
  $json10item = (Get-ChildItem -Path $outDir10 -Recurse -Filter 'agy-diagnostics.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1)
  $report10 = $null
  if ($json10item) { $report10 = [IO.File]::ReadAllText($json10item.FullName) | ConvertFrom-Json }
  $ok10 = $false
  if ($report10) {
    $entry10 = @($report10.checks.network.results)[0]
    $ok10 = ($entry10.status -eq 'SKIP') -and ($entry10.error_type -eq 'dry_run') -and ($entry10.target -eq 'antigravity.google:443/') -and ($null -eq $entry10.elapsed_ms)
  }
  Write-Case -Name 'T10 DryRun 只校验端点不发请求' -Ok $ok10 -Detail ('exit=' + $result10.ExitCode)

  # T11 同秒连续两次运行：目录唯一，旧报告不被覆盖
  $outDir11 = Join-Path $workRoot 'out-t11'
  $config11 = Join-Path $workRoot 'config-t11.json'
  New-TestConfig -Path $config11 -CliPath $missing -NetworkEnabled $false -OutDir $outDir11
  $r11a = Invoke-Tool -Arguments @('-ConfigPath', $config11)
  $dirsAfterFirst = @(Get-ChildItem -Path $outDir11 -Directory -ErrorAction SilentlyContinue)
  $firstFile = $null
  if ($dirsAfterFirst.Count -ge 1) {
    $firstFile = Join-Path $dirsAfterFirst[0].FullName 'agy-diagnostics.json'
  }
  $hashBefore = $null
  if ($firstFile -and (Test-Path $firstFile)) { $hashBefore = (Get-FileHash -LiteralPath $firstFile -Algorithm SHA256).Hash }
  $r11b = Invoke-Tool -Arguments @('-ConfigPath', $config11)
  $dirsAfterSecond = @(Get-ChildItem -Path $outDir11 -Directory -ErrorAction SilentlyContinue)
  $hashAfter = $null
  if ($firstFile -and (Test-Path $firstFile)) { $hashAfter = (Get-FileHash -LiteralPath $firstFile -Algorithm SHA256).Hash }
  $ok11 = ($dirsAfterSecond.Count -eq 2) -and ($hashBefore -eq $hashAfter) -and ($r11a.ExitCode -eq 0) -and ($r11b.ExitCode -eq 0)
  Write-Case -Name 'T11 连续两次运行不覆盖既有报告' -Ok $ok11 -Detail ('dirs=' + $dirsAfterSecond.Count + ' unchanged=' + ($hashBefore -eq $hashAfter))
} finally {
  if (Test-Path -LiteralPath $workRoot) {
    Remove-Item -LiteralPath $workRoot -Recurse -Force -ErrorAction SilentlyContinue
  }
}

Write-Output ''
Write-Output ('SUMMARY: pass=' + $script:Passes + ' fail=' + $script:Failures)
if ($script:Failures -gt 0) { exit 1 }
exit 0
