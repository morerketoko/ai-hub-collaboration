#requires -Version 5.1
<#
.SYNOPSIS
  Knowledge Atlas 每日 00:00 增量快照（KH-AUTO-01，R1 修订版）。
.DESCRIPTION
  从本机私有配置（%LOCALAPPDATA%\KH-AUTO\config.json，不入库）读取 Atlas 工作副本、Python、
  日志目录与门禁脚本路径；不接受任意仓库/远端/分支扩展。
  流程：工作区检查 → 分支/远端唯一性 → 私有身份 → 快进 → dry-run 增量与密钥扫描 →
  真实同步 → verify_export → 精确暂存七类派生输出 → precheck → history-scan → 提交 → 推送 → 回读。
  任一失败即停（不提交、不推送）；无变化不提交。
.OUTPUTS
  exit 0 成功或有变化为空；2 配置/环境错误；3 门禁或状态阻塞
#>
param(
  [string]$ConfigPath = (Join-Path $env:LOCALAPPDATA 'KH-AUTO\config.json')
)

# Windows PowerShell 5.1：原生命令 stderr 会成为 ErrorRecord，统一看 $LASTEXITCODE。
$ErrorActionPreference = 'Continue'

if (-not (Test-Path -LiteralPath $ConfigPath)) { Write-Output "ERROR: missing local config: $ConfigPath"; exit 2 }
$cfg = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

$Root = $cfg.atlasRoot
$Branch = $cfg.dailyBranch
$Python = $cfg.python
$LogDir = $cfg.logDir
$Adapters = $cfg.adaptersRoot
$ExpectUrl = $cfg.atlasUrl
$Slug = $cfg.atlasSlug
$IncludeCandidate = [bool]$cfg.enablePermanentNotes
$DerivedPaths = @('notes', 'indexes', 'manifests', 'analytics', 'garden', 'reports')
$AllowScope = @('notes/', 'indexes/', 'manifests/', 'analytics/', 'garden/', 'reports/', 'scripts/', 'schemas/', 'AGENTS.md', 'README.md', '.gitignore')

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$log = Join-Path $LogDir ('atlas-daily-{0}.log' -f (Get-Date -Format 'yyyyMMdd'))
function Write-Log([string]$m) {
  $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
  Add-Content -LiteralPath $log -Value $line -Encoding UTF8
  Write-Output $line
}
function Fail([string]$m, [int]$code = 3) {
  if ($script:canRollback) {
    # 只回滚本次生成的派生输出（导出的副本可重建），回到 HEAD 干净状态，避免下次被 dirty 挡住
    git reset --quiet 2>&1 | Out-Null
    git checkout -- @DerivedPaths 2>&1 | Out-Null
    git clean -qfd -- @DerivedPaths 2>&1 | Out-Null
    Write-Log 'rollback: derived outputs restored to HEAD'
    $script:canRollback = $false
  }
  Write-Log ("BLOCK: " + $m)
  exit $code
}

if (-not (Test-Path (Join-Path $Root '.git'))) { Write-Log "ERROR: atlas work copy not found (see local config)"; exit 2 }
if (-not (Test-Path -LiteralPath $Python)) { Write-Log 'ERROR: python runtime not found (see local config)'; exit 2 }
$precheck = Join-Path $Adapters 'precheck.ps1'
$scan = Join-Path $Adapters 'history-scan.ps1'
if (-not (Test-Path $precheck) -or -not (Test-Path $scan)) { Write-Log 'ERROR: gate scripts not found (see local config)'; exit 2 }

Push-Location $Root
try {
  # 1) 工作区必须干净（在任何快进之前）
  $dirty = @(git status --porcelain=v1)
  if ($LASTEXITCODE -ne 0) { Fail 'git status failed' 2 }
  if ($dirty.Count -gt 0) { Fail "dirty work copy ($($dirty.Count) path(s)); refuse to continue" }

  # 2) 分支固定 + 远端唯一且 fetch/push 一致
  $cur = (git rev-parse --abbrev-ref HEAD | Out-String).Trim()
  if ($cur -ne $Branch) { Fail "branch '$cur' != fixed '$Branch'" }
  $urlF = (git remote get-url origin | Out-String).Trim()
  $urlP = (git remote get-url --push origin | Out-String).Trim()
  if ($urlF -ne $ExpectUrl -or $urlP -ne $ExpectUrl) { Fail 'origin fetch/push url mismatch' }
  $remotes = @(git remote)
  if ($remotes.Count -ne 1 -or $remotes[0] -ne 'origin') { Fail "unexpected remote set: $($remotes -join ',')" }

  # 3) 私有身份确认
  $isPrivate = (gh api "repos/$Slug" --jq '.private' 2>$null | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Fail 'gh api repo check failed' 2 }
  if ($isPrivate -ne 'true') { Fail 'atlas repo is not private' }

  # 4) 快进（仅快进，不做合并）
  git fetch --quiet origin $Branch 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'git fetch failed' 2 }
  $local = (git rev-parse HEAD | Out-String).Trim()
  $remote = (git rev-parse "origin/$Branch" | Out-String).Trim()
  if ($local -ne $remote) {
    git merge-base --is-ancestor $local $remote 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { Fail "non-fast-forward local=$local remote=$remote" }
    git merge --ff-only --quiet "origin/$Branch" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { Fail 'fast-forward failed' }
    Write-Log "fast-forwarded to $((git rev-parse HEAD | Out-String).Trim())"
  }

  # 5) dry-run：增量判定 + 隐私扫描
  $syncArgs = @((Join-Path $Root 'scripts\atlas_sync.py'), '--root', $Root)
  $candArg = @()
  if ($IncludeCandidate) { $candArg = @('--include-candidate-permanent') }
  $dry = & $Python @($syncArgs + @('--dry-run') + $candArg) 2>&1
  if ($LASTEXITCODE -ne 0) { Fail 'dry-run failed' 2 }
  $changesLine = ($dry | Where-Object { $_ -match '^changes' } | Select-Object -First 1)
  $privacyLine = ($dry | Where-Object { $_ -match '^privacy' } | Select-Object -First 1)
  Write-Log "dry-run :: $changesLine :: $privacyLine"
  if ($privacyLine -match 'secret_hits=(\d+)' -and [int]$Matches[1] -gt 0) { Fail "secret_hits=$($Matches[1]) in scanned sources; do not sync/push" }
  if ($changesLine -notmatch 'added=(\d+) updated=(\d+) skipped=(\d+) removed=(\d+) renamed=(\d+) failed=(\d+)') { Fail 'cannot parse dry-run counts' 2 }
  $added = [int]$Matches[1]; $updated = [int]$Matches[2]; $removed = [int]$Matches[4]; $renamed = [int]$Matches[5]; $failed = [int]$Matches[6]
  if ($failed -gt 0) { Fail "$failed file(s) failed in dry-run" }
  if (($added + $updated + $removed + $renamed) -eq 0) { Write-Log 'no-change: nothing to commit'; exit 0 }

  # 6) 真实同步 + 校验
  $sync = & $Python @($syncArgs + $candArg) 2>&1
  if ($LASTEXITCODE -ne 0) { Fail 'sync failed' 2 }
  $syncPrivacy = ($sync | Where-Object { $_ -match '^privacy' } | Select-Object -First 1)
  Write-Log ("sync :: " + (($sync | Where-Object { $_ -match '^changes' }) -join ' ') + " :: " + $syncPrivacy)
  if ($syncPrivacy -match 'secret_hits=(\d+)' -and [int]$Matches[1] -gt 0) { Fail "secret_hits=$($Matches[1]) after sync; refuse to commit" }

  $verify = & $Python (Join-Path $Root 'scripts\verify_export.py') --root $Root 2>&1
  if ($LASTEXITCODE -ne 0) { Fail 'verify_export not PASS' }
  Write-Log ("verify :: " + (($verify | Where-Object { $_ -match '"result"' }) -join ' '))

  # 7) 精确暂存七类派生输出
  git add -- @DerivedPaths 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'git add failed' 2 }
  $script:canRollback = $true
  $staged = @(git diff --cached --name-only)
  if ($staged.Count -eq 0) { Write-Log 'no-change after sync: nothing staged'; $script:canRollback = $false; exit 0 }
  # 只检查“未暂存/未跟踪”，暂存项本身不算残留
  $rawStatus = @(git status --porcelain=v1)
  $left = @($rawStatus | Where-Object { $_.Length -ge 2 -and ($_.Substring(0, 1) -eq '?' -or $_.Substring(1, 1) -ne ' ') })
  if ($left.Count -gt 0) { Fail "unstaged/untracked changes remain ($($left.Count)); refuse partial commit" }
  Write-Log "staged=$($staged.Count) files"

  # 8) 门禁：precheck + 待推历史扫描
  & $precheck -Repo $Root -AllowPath $AllowScope 2>&1 | Select-Object -Last 1 | ForEach-Object { Write-Log ("precheck: " + $_) }
  if ($LASTEXITCODE -ne 0) { Fail 'precheck not PASS' }
  & $scan -Repo $Root -AllowPath $AllowScope 2>&1 | Select-Object -Last 1 | ForEach-Object { Write-Log ("history-scan: " + $_) }
  if ($LASTEXITCODE -ne 0) { Fail 'history-scan not PASS' }

  # 9) 提交 + 推送 + 回读
  git commit --quiet -m ('atlas(KH-AUTO-01): daily snapshot ' + (Get-Date -Format 'yyyy-MM-dd')) 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'commit failed' }
  $head = (git rev-parse HEAD | Out-String).Trim()
  Write-Log "committed $head"

  git push --quiet origin ("HEAD:" + $Branch) 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'push failed (never force)' }

  $ls = (git ls-remote --heads origin $Branch | Out-String)
  $remoteHead = ($ls -split "`t")[0].Trim()
  if ($remoteHead -ne $head) { Fail "readback mismatch local=$head remote=$remoteHead" }
  Write-Log "pushed+verified head=$head branch=$Branch"

  $idx = Get-Content (Join-Path $Root 'indexes\index.json') -Raw -Encoding UTF8 | ConvertFrom-Json
  $counts = ($idx.counts.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ','
  Write-Log "index generated_at=$($idx.generated_at) counts=$counts"
  exit 0
}
catch {
  Write-Log ("ERROR: " + $_.Exception.Message)
  exit 2
}
finally { Pop-Location }
