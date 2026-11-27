#requires -Version 5.1
<#
.SYNOPSIS
  上传前脱敏：把 AI-Hub 里的报告复制成可上传副本，并做残留敏感信息复核（fail-closed）。
.DESCRIPTION
  只读源文件，写目标目录；默认 dry-run（只报告命中数），-Apply 才落盘。
  规则命中即替换；落盘后再扫一遍残留，一旦命中直接 exit 3，不给"看起来还行"的余地。
.EXAMPLE
  pwsh sanitize-for-upload.ps1
  pwsh sanitize-for-upload.ps1 -Apply
.NOTES
  Exit: 0 OK / 2 ERROR / 3 RESIDUAL-RISK
#>
param(
  [string]$SourceRoot = 'F:\AI-Hub',
  [string]$DestRoot = 'F:\AI-Hub\collab\ai-hub-collaboration\docs\phase1',
  [string[]]$Files = @(
    'README.md',
    'reports\UPSTREAM_REPORT.md',
    'reports\ACCEPTANCE_TEST_REPORT.md',
    'protocols\EXECUTION_PROTOCOL.md',
    'reports\SKILLS_COMPATIBILITY.md',
    'reports\MCP_COMPATIBILITY.md',
    'reports\MEMORY_INTEGRATION.md',
    'reports\SHARED_ARCHITECTURE.md',
    'reports\ROLLBACK.md'
  ),
  [switch]$Apply
)

$ErrorActionPreference = 'Stop'

# 顺序敏感：先替换更长/更具体的路径，再替换身份信息
$rules = @(
  @{ P = [regex]'C:\\Users\\DIY\\AppData\\Local\\Doubao\\User Data\\Default'; R = '%DOUBAO_DATA%'; D = '豆包数据目录绝对路径' },
  @{ P = [regex]'C:\\Users\\DIY'; R = '%USERPROFILE%'; D = 'Windows 用户目录绝对路径' },
  @{ P = [regex]'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'; R = '<redacted-email>'; D = '邮箱地址' },
  @{ P = [regex]'(?i)\b(keyring|token scopes?|Token:\s*gho_)\b'; R = '<credential-detail-removed>'; D = '凭据存储细节' },
  @{ P = [regex]'(?i)(?<=\s)(sk-[A-Za-z0-9]{10,})'; R = '<redacted-key>'; D = 'sk- 形态密钥' },
  @{ P = [regex]'(?i)(gh[pousr]_[A-Za-z0-9]{10,})'; R = '<redacted-token>'; D = 'GitHub Token' }
)

$residual = @(
  @{ P = [regex]'gh[pousr]_[A-Za-z0-9]{20,}'; D = 'GitHub Token 明文' },
  @{ P = [regex]'github_pat_[A-Za-z0-9_]{20,}'; D = 'GitHub PAT 明文' },
  @{ P = [regex]'AKIA[0-9A-Z]{16}'; D = 'AWS AK' },
  @{ P = [regex]'sk-[A-Za-z0-9]{20,}'; D = 'sk- 密钥' },
  @{ P = [regex]'-----BEGIN [A-Z ]*PRIVATE KEY-----'; D = '私钥' },
  @{ P = [regex]'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'; D = 'JWT' },
  @{ P = [regex]'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'; D = '邮箱' },
  @{ P = [regex]'C:\\Users\\DIY'; D = '用户目录绝对路径' },
  @{ P = [regex](('(?i)Cookie') + ':\s*\S{10,}'); D = 'Cookie 头' }
)

$results = @()
$total = 0
if (-not (Test-Path $DestRoot)) { New-Item -ItemType Directory -Force -Path $DestRoot | Out-Null }

foreach ($rel in $Files) {
  $src = Join-Path $SourceRoot $rel
  if (-not (Test-Path $src)) { Write-Output ("MISS   {0}" -f $rel); continue }
  $text = Get-Content -LiteralPath $src -Raw -Encoding UTF8
  $count = 0
  $applied = @()
  foreach ($r in $rules) {
    $m = $r.P.Matches($text)
    if ($m.Count -gt 0) { $count += $m.Count; $applied += ("{0}x{1}" -f $r.D, $m.Count) }
    $text = $r.P.Replace($text, $r.R)
  }
  $name = Split-Path $rel -Leaf
  $outPath = Join-Path $DestRoot $name
  $bad = @()
  foreach ($r in $residual) { if ($r.P.IsMatch($text)) { $bad += $r.D } }
  if ($Apply) {
    [System.IO.File]::WriteAllText($outPath, $text, (New-Object System.Text.UTF8Encoding($false)))
  }
  $total += $count
  $results += [pscustomobject]@{
    file = $rel; dest = $name; hits = $count; applied = ($applied -join '; ')
    residual = ($bad -join ','); status = $(if ($bad.Count -gt 0) { 'RESIDUAL' } else { 'CLEAN' })
  }
  Write-Output ("{0,-34} hits={1,-3} residual={2}" -f $name, $count, $(if ($bad) { $bad -join ',' } else { 'none' }))
}

Write-Output '--- summary ---'
Write-Output ("files={0}  total_replacements={1}  mode={2}" -f $results.Count, $total, $(if ($Apply) { 'APPLY' } else { 'DRY-RUN' }))
$resid = @($results | Where-Object { $_.status -eq 'RESIDUAL' })
if ($resid.Count -gt 0) {
  Write-Output ('RESULT: RESIDUAL-RISK -> ' + (($resid | ForEach-Object { $_.dest + ':' + $_.residual }) -join ' | '))
  exit 3
}
Write-Output 'RESULT: CLEAN'
exit 0
