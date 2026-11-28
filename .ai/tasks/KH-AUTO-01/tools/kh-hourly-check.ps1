#requires -Version 5.1
<#
.SYNOPSIS
  Knowledge Handoff 低成本检查（KH-AUTO-01，R1 修订版）。
.DESCRIPTION
  只用 gh + 本地文本解析筛选任务分支，不写笔记：
  issuer=chatgpt、executor=doubao、status=PENDING、依赖全部 ACCEPTED、
  auto_ingest: true、automation_mode: KH_NOTE_ADD_ONLY，且私有交付仓存在同名分支与本包发布记录。
  命中后只写本地待处理队列（供定时会话或手动领取），队列文件不构成授权。
  路径来自本机私有配置，脚本本身不含真实路径。
.PARAMETER FixtureDir
  仅测试用：从本地合成任务目录读取 TASK.md，不访问 GitHub、不投放真实队列。
.OUTPUTS
  exit 0 正常（有无候选均正常）；2 错误
#>
param(
  [string]$ConfigPath = (Join-Path $env:LOCALAPPDATA 'KH-AUTO\config.json'),
  [string]$FixtureDir = '',
  [int]$MaxCandidates = 1
)

$ErrorActionPreference = 'Continue'
if (-not (Test-Path -LiteralPath $ConfigPath)) { Write-Output "ERROR: missing local config: $ConfigPath"; exit 2 }
$cfg = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

$RepoSlug = $cfg.repoSlug
$PrivateRepoSlug = $cfg.privateRepoSlug
$QueueDir = $cfg.queueDir
$LogDir = $cfg.logDir

New-Item -ItemType Directory -Force -Path $LogDir, $QueueDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $QueueDir 'pending'), (Join-Path $QueueDir 'done') | Out-Null
$log = Join-Path $LogDir 'hourly-check.log'
function Write-Log([string]$m) {
  $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
  Add-Content -LiteralPath $log -Value $line -Encoding UTF8
  Write-Output $line
}

# 单实例锁（>2 小时视为陈旧锁）
$lock = Join-Path $QueueDir 'hourly.lock'
if (Test-Path $lock) {
  $age = (Get-Date) - (Get-Item $lock).LastWriteTime
  if ($age.TotalHours -lt 2) { Write-Log 'skip: another instance holds the lock'; exit 0 }
  Remove-Item $lock -Force -ErrorAction SilentlyContinue
}
try { New-Item -ItemType File -Path $lock -ErrorAction Stop | Out-Null }
catch { Write-Log 'skip: cannot acquire lock'; exit 0 }

function Get-FrontMatter([string]$text) {
  $fm = @{}
  if (-not $text.StartsWith('---')) { return $fm }
  $lines = $text -split "`r?`n"
  $lastKey = ''
  for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i].Trim() -eq '---') { break }
    if ($lines[$i] -match '^\s*-\s+(.+)$') {
      if ($lastKey) {
        $item = $Matches[1].Trim().Trim('"').Trim("'")
        if ($fm[$lastKey]) { $fm[$lastKey] = $fm[$lastKey] + ',' + $item } else { $fm[$lastKey] = $item }
      }
      continue
    }
    if ($lines[$i] -match '^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$') {
      $lastKey = $Matches[1]
      $v = $Matches[2].Trim().Trim('"').Trim("'")
      if ($v) { $fm[$lastKey] = $v }
    }
  }
  return $fm
}

function Get-TaskText([string]$taskId, [string]$branch) {
  if ($FixtureDir) {
    $p = Join-Path (Join-Path $FixtureDir $taskId) 'TASK.md'
    if (Test-Path $p) { return (Get-Content $p -Raw -Encoding UTF8) }
    return $null
  }
  $api = "repos/$RepoSlug/contents/.ai/tasks/$taskId/TASK.md?ref=$([uri]::EscapeDataString($branch))"
  $out = gh api $api -H 'Accept: application/vnd.github.raw' 2>$null
  if ($LASTEXITCODE -ne 0) { return $null }
  return ($out -join "`n")
}

try {
  $branches = @()
  if ($FixtureDir) {
    $branches = Get-ChildItem $FixtureDir -Directory | ForEach-Object { 'task/' + $_.Name }
    Write-Log "MODE=fixture branches=$($branches.Count)"
  } else {
    $branches = @(gh api "repos/$RepoSlug/branches" --paginate --jq '.[].name' 2>$null)
    if ($LASTEXITCODE -ne 0) { Write-Log 'ERROR: cannot list branches'; exit 2 }
    Write-Log "MODE=live scanned_branches=$($branches.Count)"
  }

  $candidates = @()
  foreach ($b in $branches) {
    if ($b -notmatch '^task/(.+)$') { continue }
    $taskId = $Matches[1]
    if ($taskId -notmatch '^KH-') { continue }
    $text = Get-TaskText $taskId $b
    if (-not $text) { Write-Log "skip $taskId : no TASK.md"; continue }
    $fm = Get-FrontMatter $text

    if ($fm['issuer'] -ne 'chatgpt') { continue }
    if ($fm['executor'] -ne 'doubao') { continue }
    if ($fm['status'] -ne 'PENDING') { continue }
    if ($fm['auto_ingest'] -ne 'true') { continue }
    if ($fm['automation_mode'] -ne 'KH_NOTE_ADD_ONLY') { continue }

    $ok = $true
    if ($fm['depends_on']) {
      $deps = ($fm['depends_on'] -replace '[\[\]]', '') -split ',' | ForEach-Object { $_.Trim().Trim('"').Trim("'") } | Where-Object { $_ }
      foreach ($d in $deps) {
        $dt = Get-TaskText $d ('task/' + $d)
        $dfm = if ($dt) { Get-FrontMatter $dt } else { @{} }
        if ($dfm['status'] -ne 'ACCEPTED') { Write-Log "skip $taskId : dep $d status=$($dfm['status'])"; $ok = $false; break }
      }
    }
    if (-not $ok) { continue }

    if (Test-Path (Join-Path (Join-Path $QueueDir 'done') "$taskId.done")) { Write-Log "skip $taskId : already handled"; continue }
    if (Test-Path (Join-Path (Join-Path $QueueDir 'pending') "$taskId.json")) { Write-Log "skip $taskId : already queued"; continue }

    if (-not $FixtureDir) {
      $enc = [uri]::EscapeDataString($b)
      gh api "repos/$PrivateRepoSlug/branches/$enc" --jq '.name' 2>$null | Out-Null
      if ($LASTEXITCODE -ne 0) { Write-Log "skip $taskId : no private branch"; continue }
      $pkg = 'packages/' + $taskId.ToLower() + '/PUBLISH-RECORD.json'
      gh api "repos/$PrivateRepoSlug/contents/$pkg?ref=$enc" --jq '.name' 2>$null | Out-Null
      if ($LASTEXITCODE -ne 0) { Write-Log "skip $taskId : no publish record on private branch"; continue }
    }

    $candidates += [pscustomobject]@{
      task_id = $taskId; branch = $b; discovered_at = (Get-Date).ToString('o')
      private_repo = $PrivateRepoSlug
    }
  }

  if ($candidates.Count -eq 0) { Write-Log 'empty queue: 0 candidate -> exit without model work, no knowledge write'; exit 0 }

  $take = @($candidates | Select-Object -First ([Math]::Max(1, $MaxCandidates)))
  foreach ($c in $take) {
    $p = Join-Path (Join-Path $QueueDir 'pending') ("{0}.json" -f $c.task_id)
    $c | ConvertTo-Json | Set-Content -LiteralPath $p -Encoding UTF8
    Write-Log ("CANDIDATE {0} branch={1}" -f $c.task_id, $c.branch)
  }
  $notify = Join-Path $QueueDir 'pending-notify.txt'
  ($take | ForEach-Object { "领取并执行 $($_.task_id)" }) | Set-Content -LiteralPath $notify -Encoding UTF8
  Write-Log ("queued={0} remaining={1} model_calls=0 note_writes=0" -f $take.Count, ($candidates.Count - $take.Count))
  exit 0
}
catch {
  Write-Log ("ERROR: " + $_.Exception.Message)
  exit 2
}
finally {
  Remove-Item $lock -Force -ErrorAction SilentlyContinue
}
