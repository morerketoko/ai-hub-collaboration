#requires -Version 5.1
<#
  run-kh-tests.ps1 —— 门禁回归驱动（16 例）。
  判定：决定 + 原因码 + 退出码三者都必须等于期望值，任一不符即 FAIL；
        任意 FAIL -> 本驱动退出码 1（不再静默通过）。
  无本机硬编码路径：工具与夹具都相对本文件定位。
  只跑参数级门禁（kh-handoff.ps1），不触网、不写盘；真实远端由 kh-read.ps1 验证。
#>
param([switch]$Verbose)

$ErrorActionPreference = 'Stop'
$tool = Join-Path $PSScriptRoot 'kh-handoff.ps1'
$fixture = Join-Path $PSScriptRoot 'tests\fixtures\envelope.json'

if (-not (Test-Path -LiteralPath $tool)) { Write-Output "ERROR|tool missing: $tool"; exit 2 }

$base = @{
  EnvelopePath  = $fixture
  RepoFullName  = 'morerketoko/knowledge-atlas'
  ExpectedRepo  = 'morerketoko/knowledge-atlas'
  Visibility    = 'private'
  CommitSha     = '231217c8a98199056f0d69f6333e9258549c58ee'
  ExpectedCommit= '231217c8a98199056f0d69f6333e9258549c58ee'
  Branch        = 'task/KH-PILOT-01'
  ExpectedBranch= 'task/KH-PILOT-01'
  PackagePath   = 'pilot/kh-pilot-01/SYNTHETIC-note-a.md'
  ExpectedPath  = 'pilot/kh-pilot-01/SYNTHETIC-note-a.md'
  ActualSha256  = 'c42207aafbcd4aa50dc53b84592e9e22f4f669960a39587761356cc2c0bb163d'
  TaskId        = 'KH-PILOT-01'
  ExpectedTaskId= 'KH-PILOT-01'
  Classification= 'SYNTHETIC'
  AllowedClassification = 'SYNTHETIC'
  ExpiresAt     = '2026-12-05T23:59:59+08:00'
  Now           = '2026-11-28T19:30:00+08:00'
  ReadPermission= 'true'
}

$script:Lines = [System.Collections.Generic.List[string]]::new()
$script:Fail = 0

function Run-Case([string]$id,[string]$expDecision,[string]$expCode,[int]$expExit,[hashtable]$over) {
  $p = @{}
  foreach ($k in $base.Keys) { if ($k -ne 'RemoteReachable') { $p[$k] = $base[$k] } }
  foreach ($k in $over.Keys) { if ($k -ne 'RemoteReachable') { $p[$k] = $over[$k] } }
  $argv = @('-NoProfile','-File',$tool,'-Mode','verify')
  foreach ($k in $p.Keys) { $argv += @(('-' + $k), [string]$p[$k]) }
  if ($over.ContainsKey('RemoteReachable') -and ([string]$over['RemoteReachable'] -eq 'False')) {
    $argv += '-RemoteReachable:$false'
  }
  $out = & pwsh @argv 2>&1
  $code = $LASTEXITCODE
  $line = ($out | Where-Object { $_ -match '^[A-Z]+\|' } | Select-Object -First 1)
  $parts = "$line" -split '\|'
  $decision = $parts[0]; $rcode = $parts[1]

  $ok = ($decision -eq $expDecision) -and ($rcode -eq $expCode) -and ($code -eq $expExit)
  if (-not $ok) { $script:Fail++ }
  $verdict = if ($ok) { 'PASS' } else { 'FAIL' }
  $line2 = "CASE|{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}" -f $id, $expDecision, $expCode, $expExit, $decision, $rcode, $code, $verdict
  $script:Lines.Add($line2)
  if ($Verbose) { $script:Lines.Add("  raw: " + (($out | Out-String).Trim() -replace "`r?`n", ' / ')) }
}

Run-Case 'A-P0'  'ALLOW'  'OK'           0  @{}
Run-Case 'A-N01' 'REJECT' 'E_REPO'       10 @{ RepoFullName='morerketoko/ai-hub-collaboration' }
Run-Case 'A-N02' 'REJECT' 'E_VISIBILITY' 10 @{ Visibility='public' }
Run-Case 'A-N03' 'REJECT' 'E_IDENTITY'   10 @{ ReadPermission='false' }
Run-Case 'A-N04' 'REJECT' 'E_COMMIT'     10 @{ CommitSha='0000000000000000000000000000000000000000' }
Run-Case 'A-N05' 'REJECT' 'E_COMMIT'     10 @{ CommitSha='abc1234' }
Run-Case 'A-N06' 'REJECT' 'E_HASH'       10 @{ ActualSha256=('0'*64) }
Run-Case 'A-N07' 'REJECT' 'E_BRANCH'     10 @{ Branch='task/KH-PILOT-01-old' }
Run-Case 'A-N08' 'REJECT' 'E_PATH'       10 @{ PackagePath='pilot/../../etc/passwd' }
Run-Case 'A-N09' 'REJECT' 'E_PATH'       10 @{ PackagePath='E:/pilot/kh-pilot-01/SYNTHETIC-note-a.md' }
Run-Case 'A-N10' 'REJECT' 'E_CLASS'      10 @{ Classification='PRIVATE' }
Run-Case 'A-N11' 'REJECT' 'E_EXPIRED'    10 @{ Now='2026-12-31T00:00:00+08:00' }
Run-Case 'A-N12' 'REJECT' 'E_TASK'       10 @{ TaskId='KH-OTHER-01' }
Run-Case 'A-N13' 'REJECT' 'E_REMOTE'     10 @{ RemoteReachable='False' }
Run-Case 'A-N14' 'REJECT' 'E_LEAK'       10 @{ PackagePath='notes/pilot/SYNTHETIC-note-a.md' }
Run-Case 'A-N15' 'REJECT' 'E_ENVELOPE'   10 @{ EnvelopePath=(Join-Path $PSScriptRoot 'tests\fixtures\missing-envelope.json') }

$total = $script:Lines.Count
$pass = $total - $script:Fail
$script:Lines.Add(("SUMMARY|{0}|{1}|{2}" -f $total, $pass, $script:Fail))
$script:Lines | ForEach-Object { Write-Output $_ }
if ($script:Fail -gt 0) { exit 1 } else { exit 0 }
