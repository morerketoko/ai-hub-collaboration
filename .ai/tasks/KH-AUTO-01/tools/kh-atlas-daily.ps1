#requires -Version 5.1
<#
.SYNOPSIS
  Knowledge Atlas 每日 00:00 增量快照（KH-AUTO-01）。
.DESCRIPTION
  在固定的 Atlas 导出工作副本内运行 atlas_sync.py（先 --dry-run）+ verify_export.py，
  仅在源端确有增量时提交并推送到 task/KH-AUTO-01 分支，推送后 ls-remote 回读。
  无变化时不写提交（避免 generated_at 造成无意义提交）。
  只读源库 E:\ob；不改 main；不强推；失败即停并写日志。
.PARAMETER ExportRoot
  Atlas 导出工作副本（必须是 morerketoko/knowledge-atlas 的克隆，默认 E:\knowledge-atlas-kh）。
.PARAMETER LogDir
  本地日志目录（默认 E:\kh-work\auto\logs，不在任何仓库内）。
.OUTPUTS
  exit 0 = 成功或有变化为空；2 = 错误；3 = 阻塞（门禁/非快进/校验失败）
#>
param(
  [string]$ExportRoot = 'E:\knowledge-atlas-kh',
  [string]$Branch = 'task/KH-AUTO-01',
  [string]$Python = 'C:\Users\DIY\AppData\Local\Programs\Python\Python312\python.exe',
  [string]$LogDir = 'E:\kh-work\auto\logs'
)

# 5.1：原生 git 的 stderr 会变成 ErrorRecord，EAP 用 Continue，一律看 $LASTEXITCODE。
$ErrorActionPreference = 'Continue'
$stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$log = Join-Path $LogDir ('atlas-daily-{0}.log' -f (Get-Date -Format 'yyyyMMdd'))
function Write-Log([string]$m) {
  $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
  Add-Content -LiteralPath $log -Value $line -Encoding UTF8
  Write-Output $line
}

if (-not (Test-Path (Join-Path $ExportRoot '.git'))) { Write-Log "ERROR: not a git work copy: $ExportRoot"; exit 2 }
if (-not (Test-Path $Python)) { Write-Log "ERROR: python not found: $Python"; exit 2 }

try {
  Push-Location $ExportRoot

  # 1) 分支与远端一致性（远端领先则仅允许快进）
  $cur = (git rev-parse --abbrev-ref HEAD).Trim()
  if ($cur -ne $Branch) { Write-Log "ERROR: on branch '$cur', expected '$Branch'"; exit 3 }
  git fetch --quiet origin $Branch 2>&1 | Out-Null
  $local = (git rev-parse HEAD).Trim()
  $remote = (git rev-parse "origin/$Branch").Trim()
  if ($local -ne $remote) {
    $ff = git merge-base --is-ancestor $local $remote 2>&1
    if ($LASTEXITCODE -ne 0) { Write-Log "BLOCK: non-fast-forward (local $local, remote $remote)"; exit 3 }
    git merge --ff-only --quiet "origin/$Branch" 2>&1 | Out-Null
    Write-Log "ff-forwarded to $((git rev-parse HEAD).Trim())"
  }

  # 2) 工作区必须干净（不覆盖本机未提交成果）
  $dirty = @(git status --porcelain=v1)
  if ($dirty.Count -gt 0) { Write-Log "BLOCK: dirty work copy, $($dirty.Count) path(s) pending"; exit 3 }

  # 3) dry-run 判定增量
  $dry = & $Python (Join-Path $ExportRoot 'scripts\atlas_sync.py') --dry-run --root $ExportRoot 2>&1
  $dryExit = $LASTEXITCODE
  $changesLine = ($dry | Where-Object { $_ -match '^changes' } | Select-Object -First 1)
  Write-Log "dry-run exit=$dryExit :: $changesLine"
  if ($dryExit -ne 0) { Write-Log 'ERROR: dry-run failed'; exit 3 }

  $counts = @{}
  if ($changesLine -match 'added=(\d+) updated=(\d+) skipped=(\d+) removed=(\d+) renamed=(\d+) failed=(\d+)') {
    $counts = @{ added = [int]$Matches[1]; updated = [int]$Matches[2]; skipped = [int]$Matches[3]
                 removed = [int]$Matches[4]; renamed = [int]$Matches[5]; failed = [int]$Matches[6] }
  } else { Write-Log 'ERROR: cannot parse dry-run counts'; exit 3 }

  $effective = $counts.added + $counts.updated + $counts.removed + $counts.renamed
  if ($counts.failed -gt 0) { Write-Log "ERROR: $($counts.failed) file(s) failed in dry-run"; exit 3 }
  if ($effective -eq 0) { Write-Log 'no-change: 0 added/updated/removed/renamed -> no commit'; exit 0 }

  # 4) 真实增量 + 校验
  $sync = & $Python (Join-Path $ExportRoot 'scripts\atlas_sync.py') --root $ExportRoot 2>&1
  Write-Log "sync exit=$LASTEXITCODE :: " + (($sync | Where-Object { $_ -match '^changes' }) -join ' ')
  if ($LASTEXITCODE -ne 0) { Write-Log 'ERROR: sync failed'; exit 3 }

  $verify = & $Python (Join-Path $ExportRoot 'scripts\verify_export.py') --root $ExportRoot 2>&1
  $vExit = $LASTEXITCODE
  $vResult = ($verify | Where-Object { $_ -match '"result"' } | Select-Object -First 1)
  Write-Log "verify exit=$vExit :: $vResult"
  if ($vExit -ne 0) { Write-Log 'BLOCK: verify_export not PASS, refuse to commit'; exit 3 }

  # 5) 精确暂存 + 提交 + 推送 + 回读
  git add -- notes indexes manifests analytics 2>&1 | Out-Null
  $staged = @(git diff --cached --name-only)
  if ($staged.Count -eq 0) { Write-Log 'no-change after sync -> no commit'; exit 0 }
  Write-Log "staged=$($staged.Count) files"

  $msg = 'atlas(KH-AUTO-01): daily snapshot ' + (Get-Date -Format 'yyyy-MM-dd')
  git commit -m $msg 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Write-Log 'ERROR: commit failed'; exit 3 }
  $head = (git rev-parse HEAD).Trim()
  Write-Log "committed $head"

  git push --quiet origin ("HEAD:" + $Branch) 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Write-Log 'ERROR: push failed (no force)'; exit 3 }

  $ls = (git ls-remote --heads origin $Branch)
  $remoteHead = ($ls -split "`t")[0]
  if ($remoteHead -ne $head) { Write-Log "BLOCK: readback mismatch local=$head remote=$remoteHead"; exit 3 }
  Write-Log "pushed+verified head=$head branch=$Branch"

  $idx = Get-Content (Join-Path $ExportRoot 'indexes\index.json') -Raw -Encoding UTF8 | ConvertFrom-Json
  Write-Log ("index generated_at={0} counts={1}" -f $idx.generated_at, (($idx.counts.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ','))
  exit 0
}
catch {
  Write-Log ("ERROR: " + $_.Exception.Message)
  exit 2
}
finally { Pop-Location }
