#requires -Version 5.1
<#
  KH-PILOT-01 隔离验证驱动（合成数据；只读真实 Vault）。
  输出：每例一行 CASE|<id>|expected|actual|code|exit
  末尾 SUMMARY|total|pass|fail
#>
param(
  [string]$Work = 'E:\kh-work',
  [string]$SandboxVault = 'E:\kh-sandbox\vault',
  [string]$PinnedCommit = '',
  [string]$EnvelopeRepo = 'morerketoko/knowledge-atlas'
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$tool = Join-Path $here 'kh-handoff.ps1'
$pin = Get-Content (Join-Path $Work 'pin.json') -Raw | ConvertFrom-Json
if (-not $PinnedCommit) { $PinnedCommit = $pin.commit }

$envLocal = Join-Path $Work 'envelope.json'
$noteLocal = Join-Path $Work 'package-note.md'
$sha = (Get-FileHash -LiteralPath $noteLocal -Algorithm SHA256).Hash.ToLower()

$base = @{
  EnvelopePath = $envLocal
  RepoFullName = $EnvelopeRepo
  Visibility = 'private'
  CommitSha = $PinnedCommit
  ExpectedCommit = $PinnedCommit
  Branch = 'task/KH-PILOT-01'
  PackagePath = 'pilot/kh-pilot-01/SYNTHETIC-note-a.md'
  ActualSha256 = $sha
  TaskId = 'KH-PILOT-01'
  Classification = 'SYNTHETIC'
  Now = '2026-11-28T19:30:00+08:00'
  ExpiresAt = '2026-12-05T23:59:59+08:00'
}

function Run-Case([string]$id,[string]$expected,[hashtable]$over) {
  $p = @{}
  foreach ($k in $base.Keys) { $p[$k] = $base[$k] }
  foreach ($k in $over.Keys) { if ($k -ne 'RemoteReachable') { $p[$k] = $over[$k] } }
  $argv = @('-NoProfile','-File',$tool,'-Mode','verify')
  foreach ($k in $p.Keys) { $argv += @(('-' + $k), [string]$p[$k]) }
  if ($over.ContainsKey('RemoteReachable') -and ([string]$over['RemoteReachable'] -eq 'False')) {
    $argv += '-RemoteReachable:$false'
  }
  $out = & pwsh @argv 2>&1
  $code = $LASTEXITCODE
  $line = ($out | Where-Object { $_ -match '\|' } | Select-Object -First 1)
  $parts = "$line" -split '\|'
  $decision = $parts[0]; $rcode = $parts[1]
  $verdict = if ($decision -eq $expected) { 'PASS' } else { 'FAIL' }
  $script:Lines.Add(("CASE|{0}|{1}|{2}|{3}|{4}|{5}" -f $id, $expected, $decision, $rcode, $code, $verdict))
  return $verdict
}

$results = @()
$script:Lines = [System.Collections.Generic.List[string]]::new()
$results += Run-Case 'A-P0' 'ALLOW' @{}
$results += Run-Case 'A-N01' 'REJECT' @{ RepoFullName='morerketoko/ai-hub-collaboration' }
$results += Run-Case 'A-N02' 'REJECT' @{ Visibility='public' }
$results += Run-Case 'A-N03' 'REJECT' @{ PushPermission='false' }
$results += Run-Case 'A-N04' 'REJECT' @{ CommitSha='0000000000000000000000000000000000000000' }
$results += Run-Case 'A-N05' 'REJECT' @{ CommitSha='abc1234' }
$results += Run-Case 'A-N06' 'REJECT' @{ ActualSha256=('0'*64) }
$results += Run-Case 'A-N07' 'REJECT' @{ Branch='task/KH-PILOT-01-old' }
$results += Run-Case 'A-N08' 'REJECT' @{ PackagePath='pilot/../../etc/passwd' }
$results += Run-Case 'A-N09' 'REJECT' @{ PackagePath='E:/pilot/kh-pilot-01/SYNTHETIC-note-a.md' }
$results += Run-Case 'A-N10' 'REJECT' @{ Classification='PRIVATE' }
$results += Run-Case 'A-N11' 'REJECT' @{ Now='2026-12-31T00:00:00+08:00' }
$results += Run-Case 'A-N12' 'REJECT' @{ TaskId='KH-OTHER-01' }
$results += Run-Case 'A-N13' 'REJECT' @{ RemoteReachable='False' }
$results += Run-Case 'A-N14' 'REJECT' @{ PackagePath='notes/pilot/SYNTHETIC-note-a.md' }
$results += Run-Case 'A-N15' 'REJECT' @{ EnvelopePath=(Join-Path $Work 'missing-envelope.json') }

# ---- ingest（隔离 Vault）----
function Run-Ingest([string]$id,[string]$expected,[string]$src) {
  $out = & pwsh -NoProfile -File $tool -Mode ingest -EnvelopePath $envLocal -SourceFile $src -VaultRoot $SandboxVault -CommitSha $PinnedCommit 2>&1
  $code = $LASTEXITCODE
  $line = ($out | Where-Object { $_ -match '\|' } | Select-Object -First 1)
  $parts = "$line" -split '\|'
  $decision = $parts[0]; $rcode = $parts[1]
  $verdict = if ($decision -eq $expected) { 'PASS' } else { 'FAIL' }
  $script:Lines.Add(("CASE|{0}|{1}|{2}|{3}|{4}|{5}" -f $id, $expected, $decision, $rcode, $code, $verdict))
  return $verdict
}

$copy = Join-Path $Work 'package-note-copy.md'
Copy-Item -LiteralPath $noteLocal -Destination $copy -Force
$conflict = Join-Path $Work 'package-note-conflict.md'
(Get-Content -LiteralPath $noteLocal -Raw -Encoding UTF8).Replace('三色标记法把复习材料分成', '三色标记法（冲突版）把复习材料分成') | Set-Content -LiteralPath $conflict -Encoding utf8 -NoNewline
$nonSyn = Join-Path $Work 'package-note-nonsyn.md'
(Get-Content -LiteralPath $noteLocal -Raw -Encoding UTF8).Replace('classification: SYNTHETIC', 'classification: PRIVATE') | Set-Content -LiteralPath $nonSyn -Encoding utf8 -NoNewline

$before = (Get-ChildItem $SandboxVault -Recurse -File -ErrorAction SilentlyContinue | Measure-Object).Count
$results += Run-Ingest 'C-P0' 'APPLIED' $noteLocal
$results += Run-Ingest 'C-P1' 'SKIP' $copy
$mid = (Get-ChildItem $SandboxVault -Recurse -File -ErrorAction SilentlyContinue | Measure-Object).Count
$results += Run-Ingest 'C-N01' 'REJECT' $conflict
$results += Run-Ingest 'C-N02' 'REJECT' $nonSyn
$after = (Get-ChildItem $SandboxVault -Recurse -File -ErrorAction SilentlyContinue | Measure-Object).Count
$script:Lines.Add(("VAULT|before={0}|after_first={1}|after_all={2}" -f $before, $mid, $after))

$pass = ($results | Where-Object { $_ -eq 'PASS' }).Count
$total = $results.Count
$script:Lines.Add(("SUMMARY|{0}|{1}|{2}" -f $total, $pass, ($total - $pass)))
$script:Lines | ForEach-Object { Write-Output $_ }
