#requires -Version 5.1
<#
.SYNOPSIS
  Knowledge Handoff 每小时低成本检查（KH-AUTO-01）。
.DESCRIPTION
  只用 gh / 本地文本解析检查协作仓任务分支，不调用模型：
  - 发现 issuer=chatgpt、executor=doubao、status=PENDING、依赖 ACCEPTED、
    且任务书显式 auto_ingest: true + automation_mode: KH_NOTE_ADD_ONLY 的知识入库任务；
  - 再核验私有交付仓存在同名分支与本包发布记录；
  - 命中则写入待处理队列（本地 JSON + 通知文件），由已验证的豆包入口/manual 领取；
  - 无命中则正常退出，零模型调用、零知识写入。
  由于本机没有合法可用的非交互豆包 Agent 启动入口，本脚本不自行领取、不写笔记。
.PARAMETER FixtureDir
  仅测试用：从本地合成的任务目录读取 TASK.md，不访问 GitHub；不向真实队列投放任务。
.OUTPUTS
  exit 0 = 正常（有无候选都算正常）；2 = 错误；3 = 阻塞（锁冲突等）
#>
param(
  [string]$RepoSlug = 'morerketoko/ai-hub-collaboration',
  [string]$PrivateRepoSlug = 'morerketoko/knowledge-handoff',
  [string]$QueueDir = 'E:\kh-work\auto\queue',
  [string]$LogDir = 'E:\kh-work\auto\logs',
  [string]$FixtureDir = '',
  [int]$MaxCandidates = 1
)

$ErrorActionPreference = 'Stop'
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
    Write-Log "MODE=fixture dir=$FixtureDir branches=$($branches.Count)"
  } else {
    $branches = @(gh api "repos/$RepoSlug/branches" --paginate --jq '.[].name' 2>$null)
    if ($LASTEXITCODE -ne 0) { Write-Log 'ERROR: cannot list branches'; exit 2 }
    Write-Log "MODE=live scanned_branches=$($branches.Count)"
  }

  $candidates = @()
  $considered = 0
  foreach ($b in $branches) {
    if ($b -notmatch '^task/(.+)$') { continue }
    $taskId = $Matches[1]
    if ($taskId -notmatch '^KH-') { continue }   # 只处理知识沉淀命名空间
    $text = Get-TaskText $taskId $b
    if (-not $text) { Write-Log "skip $taskId : no TASK.md"; continue }
    $fm = Get-FrontMatter $text

    if ($fm['issuer'] -ne 'chatgpt') { continue }
    if ($fm['executor'] -ne 'doubao') { continue }
    if ($fm['status'] -ne 'PENDING') { continue }
    if ($fm['auto_ingest'] -ne 'true') { continue }
    if ($fm['automation_mode'] -ne 'KH_NOTE_ADD_ONLY') { continue }

    # 依赖必须已 ACCEPTED（读已提交版本，不信任正文自述）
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
    $considered++

    if (Test-Path (Join-Path (Join-Path $QueueDir 'done') "$taskId.done")) { Write-Log "skip $taskId : already handled"; continue }
    if (Test-Path (Join-Path (Join-Path $QueueDir 'pending') "$taskId.json")) { Write-Log "skip $taskId : already queued"; continue }

    if (-not $FixtureDir) {
      # 私有交付仓：同名分支 + 本包发布记录必须存在
      $enc = [uri]::EscapeDataString($b)
      gh api "repos/$PrivateRepoSlug/branches/$enc" --jq '.name' 2>$null | Out-Null
      if ($LASTEXITCODE -ne 0) { Write-Log "skip $taskId : no private branch"; continue }
      $pkg = 'packages/' + $taskId.ToLower() + '/PUBLISH-RECORD.json'
      gh api "repos/$PrivateRepoSlug/contents/$pkg?ref=$enc" --jq '.name' 2>$null | Out-Null
      if ($LASTEXITCODE -ne 0) { Write-Log "skip $taskId : no publish record on private branch"; continue }
    }

    $candidates += [pscustomobject]@{
      task_id = $taskId; branch = $b; discovered_at = (Get-Date).ToString('o')
      requires = 'manual pickup (no non-interactive agent entry)'
      private_repo = $PrivateRepoSlug
    }
  }

  if ($candidates.Count -eq 0) { Write-Log 'empty queue: 0 candidate -> exit without model call, no knowledge write'; exit 0 }

  $take = @($candidates | Select-Object -First ([Math]::Max(1, $MaxCandidates)))
  foreach ($c in $take) {
    $p = Join-Path (Join-Path $QueueDir 'pending') ("{0}.json" -f $c.task_id)
    $c | ConvertTo-Json | Set-Content -LiteralPath $p -Encoding UTF8
    Write-Log ("CANDIDATE {0} branch={1} -> queued {2}" -f $c.task_id, $c.branch, $p)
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
