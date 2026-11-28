#requires -Version 5.1
<#
.SYNOPSIS
  Knowledge Atlas 每日 00:00 增量快照 + 只读维护视图（KA-MAP-01 R1 接入版）。
.DESCRIPTION
  在 KH-AUTO-01 R2 每日包装基础上接入维护视图（KA-MAP-01 R1 专项批准）：
    - 正文确有变化才执行 atlas_sync；无论正文是否变化都检查维护视图，插件/环境单独变化也能提交；
    - 三个维护索引必须存在、全局入口 indexes/index.json 必须登记三项入口且计数匹配；
    - verify_export 与 verify_map 实际 PASS 后才提交；全部无变化则不提交。
  流程：干净检查 → 分支/仓身份/全部远端 URL → private 与 gh 身份 → 快进 → dry-run 与密钥扫描 →
  （按需）atlas_sync → verify_export → atlas_map → 入口/计数校验 → verify_map → 精确暂存 →
  precheck → 提交 → 待推历史扫描 → 推送 → 回读。
  任一失败即停并保留现场（不做 reset/checkout/clean）；无变化不提交。
.OUTPUTS
  exit 0 成功或无需提交；2 配置/环境错误；3 门禁或状态阻塞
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
$MapIndexRel = @('indexes\vault-overview.json', 'indexes\knowledge-links.json', 'indexes\obsidian-environment.json')

# 批准常量：任务已授权的唯一私有仓、唯一日常分支、唯一远端地址（配置只能一致，不能改指向）
$ApprovedSlug = 'morerketoko/knowledge-atlas'
$ApprovedBranch = 'task/KH-AUTO-01'
$ApprovedUrl = 'https://github.com/morerketoko/knowledge-atlas.git'

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$log = Join-Path $LogDir ('atlas-daily-{0}.log' -f (Get-Date -Format 'yyyyMMdd'))
function Write-Log([string]$m) {
  $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
  Add-Content -LiteralPath $log -Value $line -Encoding UTF8
  Write-Output $line
}
function Fail([string]$m, [int]$code = 3) {
  Write-Log ("BLOCK: " + $m)
  Write-Log 'scene kept: no auto reset/checkout/clean; inspect listed paths and resolve manually'
  exit $code
}
function Assert-NoSecrets([string]$line, [string]$stage) {
  # secret_hits 缺失或不可解析一律拒绝，不把缺失当 0
  if (-not ($line -match 'secret_hits=(\d+)')) { Fail "$stage : privacy line missing/unparseable secret_hits -> refuse" }
  $n = [int]$Matches[1]
  if ($n -gt 0) { Fail "$stage : secret_hits=$n -> do not sync/push" }
  Write-Log "$stage : secret_hits=0"
}
function Read-JsonFile([string]$path) {
  return (Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json)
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

  # 2) 分支与仓身份固定（配置不得漂移，拒绝 main）
  $cur = (git rev-parse --abbrev-ref HEAD | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Fail 'git rev-parse failed' 2 }
  if ($cur -eq 'main') { Fail 'refuse to run on main' }
  if ($cur -ne $ApprovedBranch) { Fail "branch '$cur' != approved '$ApprovedBranch'" }
  if ($Branch -ne $ApprovedBranch) { Fail "config dailyBranch '$Branch' != approved '$ApprovedBranch'" }
  if ($Slug -ne $ApprovedSlug) { Fail "config atlasSlug '$Slug' != approved '$ApprovedSlug'" }
  if ($ExpectUrl -ne $ApprovedUrl) { Fail "config atlasUrl '$ExpectUrl' != approved '$ApprovedUrl'" }

  # 3) 远端唯一：fetch 与 push 的全部 URL 都只能有 1 条且等于批准地址
  $remotes = @(git remote)
  if ($LASTEXITCODE -ne 0) { Fail 'git remote failed' 2 }
  if ($remotes.Count -ne 1 -or $remotes[0] -ne 'origin') { Fail "unexpected remote set: $($remotes -join ',')" }
  $fetchUrls = @(git remote get-url --all origin)
  if ($LASTEXITCODE -ne 0) { Fail 'git remote get-url --all failed' 2 }
  $pushUrls = @(git remote get-url --push --all origin)
  if ($LASTEXITCODE -ne 0) { Fail 'git remote get-url --push --all failed' 2 }
  if ($fetchUrls.Count -ne 1) { Fail "fetch url count=$($fetchUrls.Count) (must be exactly 1)" }
  if ($pushUrls.Count -ne 1) { Fail "push url count=$($pushUrls.Count) (must be exactly 1: no hidden multi-push)" }
  if ($fetchUrls[0] -ne $ApprovedUrl) { Fail 'fetch url != approved url' }
  if ($pushUrls[0] -ne $ApprovedUrl) { Fail 'push url != approved url' }

  # 4) gh 实际身份、仓全名、可见性必须与批准 URL 同仓
  if ($ApprovedUrl -match '^https://github\.com/([^/]+)/([^/]+?)(\.git)?$') { $urlOwner = $Matches[1]; $urlRepo = $Matches[2] }
  else { Fail 'approved url is not a github https url' 2 }
  $login = (gh api user --jq '.login' 2>$null | Out-String).Trim()
  if ($LASTEXITCODE -ne 0 -or -not $login) { Fail 'gh identity check failed' 2 }
  if ($login -ne $urlOwner) { Fail "gh login '$login' != url owner '$urlOwner'" }
  $full = (gh api "repos/$Slug" --jq '.full_name' 2>$null | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Fail 'gh api repo full_name failed' 2 }
  if ($full -ne "$urlOwner/$urlRepo") { Fail "repo full_name '$full' != url repo '$urlOwner/$urlRepo'" }
  $isPrivate = (gh api "repos/$Slug" --jq '.private' 2>$null | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Fail 'gh api repo visibility failed' 2 }
  if ($isPrivate -ne 'true') { Fail 'atlas repo is not private' }
  Write-Log "identity ok: gh=$login repo=$full private=true url=$ApprovedUrl"

  # 5) 快进（仅快进，不做合并）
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

  # 6) dry-run：增量判定 + 隐私扫描（正文变化与否都先做）
  $syncArgs = @((Join-Path $Root 'scripts\atlas_sync.py'), '--root', $Root)
  $candArg = @()
  if ($IncludeCandidate) { $candArg = @('--include-candidate-permanent') }
  $dry = & $Python @($syncArgs + @('--dry-run') + $candArg) 2>&1
  if ($LASTEXITCODE -ne 0) { Fail 'dry-run failed' 2 }
  $changesLine = ($dry | Where-Object { $_ -match '^changes' } | Select-Object -First 1)
  $privacyLine = ($dry | Where-Object { $_ -match '^privacy' } | Select-Object -First 1)
  Write-Log "dry-run :: $changesLine :: $privacyLine"
  Assert-NoSecrets $privacyLine 'dry-run'
  if ($changesLine -notmatch 'added=(\d+) updated=(\d+) skipped=(\d+) removed=(\d+) renamed=(\d+) failed=(\d+)') { Fail 'cannot parse dry-run counts' 2 }
  $added = [int]$Matches[1]; $updated = [int]$Matches[2]; $removed = [int]$Matches[4]; $renamed = [int]$Matches[5]; $failed = [int]$Matches[6]
  if ($failed -gt 0) { Fail "$failed file(s) failed in dry-run" }
  $bodyChanged = (($added + $updated + $removed + $renamed) -gt 0)

  # 7) 正文确有变化才同步；无变化时明确记录后继续维护视图
  if ($bodyChanged) {
    $sync = & $Python @($syncArgs + $candArg) 2>&1
    if ($LASTEXITCODE -ne 0) { Fail 'sync failed' 2 }
    $syncPrivacy = ($sync | Where-Object { $_ -match '^privacy' } | Select-Object -First 1)
    Write-Log ("sync :: " + (($sync | Where-Object { $_ -match '^changes' }) -join ' ') + " :: " + $syncPrivacy)
    Assert-NoSecrets $syncPrivacy 'sync'
  }
  else {
    Write-Log 'body no-change: skip atlas_sync (maintenance views still checked)'
  }

  $verify = & $Python (Join-Path $Root 'scripts\verify_export.py') --root $Root 2>&1
  if ($LASTEXITCODE -ne 0) { Fail 'verify_export not PASS' }
  Write-Log ("verify_export :: " + (($verify | Where-Object { $_ -match '"result"' }) -join ' '))

  # 8) 维护视图：无论正文是否变化都检查（插件/环境变化也能被识别并提交）
  $mapArgs = @((Join-Path $Root 'scripts\atlas_map.py'), '--root', $Root)
  if ($IncludeCandidate) { $mapArgs += '--include-candidate-permanent' }
  $map = & $Python @mapArgs 2>&1
  if ($LASTEXITCODE -ne 0) { Fail 'atlas_map failed (privacy guard or generation error)' }
  $mapLines = @($map | Where-Object { $_ -match '^(index|counts) *:' })
  foreach ($l in $mapLines) { Write-Log ("atlas_map :: " + $l.Trim()) }

  # 9) 三份索引必须存在 + 全局入口登记 + 计数匹配（不静默依赖 atlas_map 的默认值）
  foreach ($rel in $MapIndexRel) {
    if (-not (Test-Path -LiteralPath (Join-Path $Root $rel))) { Fail "maintenance index missing: $rel" }
  }
  $idxPath = Join-Path $Root 'indexes\index.json'
  if (-not (Test-Path -LiteralPath $idxPath)) { Fail 'indexes/index.json missing' }
  $idx = Read-JsonFile $idxPath
  $expectedEps = @{ 'vault_overview' = 'indexes/vault-overview.json'; 'knowledge_links' = 'indexes/knowledge-links.json'; 'obsidian_environment' = 'indexes/obsidian-environment.json' }
  foreach ($k in $expectedEps.Keys) {
    $got = $idx.entrypoints.$k
    if ($got -ne $expectedEps[$k]) { Fail "indexes/index.json entrypoint '$k' missing or != $($expectedEps[$k])" }
  }
  $ov = Read-JsonFile (Join-Path $Root 'indexes\vault-overview.json')
  $idxCounts = @{}
  foreach ($p in $idx.counts.PSObject.Properties) { $idxCounts[$p.Name] = [int]$p.Value }
  $ovCounts = @{}
  foreach ($p in $ov.source_baseline.index_counts.PSObject.Properties) { $ovCounts[$p.Name] = [int]$p.Value }
  foreach ($k in $ovCounts.Keys) {
    if (-not $idxCounts.ContainsKey($k)) { Fail "global index lacks count '$k' present in vault-overview baseline" }
    if ($idxCounts[$k] -ne $ovCounts[$k]) { Fail "count mismatch $k : index.json=$($idxCounts[$k]) vault-overview=$($ovCounts[$k]) (view stale)" }
  }
  $kl = Read-JsonFile (Join-Path $Root 'indexes\knowledge-links.json')
  $countSum = 0; foreach ($v in $idxCounts.Values) { $countSum += [int]$v }
  if ([int]$kl.count -ne $countSum) { Fail "knowledge-links count=$($kl.count) != global index count sum=$countSum" }
  $totalCounts = ($idxCounts.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ','
  Write-Log "entrypoints ok: 3 registered; counts match: $totalCounts; links=$($kl.count)"

  $vm = & $Python (Join-Path $Root 'scripts\verify_map.py') --root $Root 2>&1
  if ($LASTEXITCODE -ne 0) { Fail 'verify_map not PASS' }
  Write-Log ("verify_map :: " + (($vm | Where-Object { $_ -match '"result"' }) -join ' '))

  # 10) 精确暂存派生输出
  git add -- @DerivedPaths 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'git add failed' 2 }
  $staged = @(git diff --cached --name-only)
  if ($staged.Count -eq 0) { Write-Log 'no-change: body and maintenance views unchanged -> nothing staged'; exit 0 }
  $rawStatus = @(git status --porcelain=v1)
  $left = @($rawStatus | Where-Object { $_.Length -ge 2 -and ($_.Substring(0, 1) -eq '?' -or $_.Substring(1, 1) -ne ' ') })
  if ($left.Count -gt 0) { Fail "unstaged/untracked changes remain ($($left.Count)); refuse partial commit" }
  Write-Log "staged=$($staged.Count) files"

  # 11) precheck（暂存内容）
  & $precheck -Repo $Root -AllowPath $AllowScope 2>&1 | Select-Object -Last 1 | ForEach-Object { Write-Log ("precheck: " + $_) }
  if ($LASTEXITCODE -ne 0) { Fail 'precheck not PASS' }

  # 12) 提交
  git commit --quiet -m ('atlas(KA-MAP-01): daily snapshot + maintenance views ' + (Get-Date -Format 'yyyy-MM-dd')) 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'commit failed' }
  $head = (git rev-parse HEAD | Out-String).Trim()
  Write-Log "committed $head"

  # 13) 待推提交历史扫描（提交后、push 前；按实际 base..HEAD 检查）
  & $scan -Repo $Root -Branch $Branch -AllowPath $AllowScope 2>&1 | Select-Object -Last 1 | ForEach-Object { Write-Log ("history-scan: " + $_) }
  if ($LASTEXITCODE -ne 0) { Fail 'history-scan not PASS on commits to push; not pushed, scene kept' }

  # 14) 推送 + 回读
  git push --quiet origin ("HEAD:" + $Branch) 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'push failed (never force)' }

  $ls = (git ls-remote --heads origin $Branch | Out-String)
  $remoteHead = ($ls -split "`t")[0].Trim()
  if ($remoteHead -ne $head) { Fail "readback mismatch local=$head remote=$remoteHead" }
  Write-Log "pushed+verified head=$head branch=$Branch"

  $idx2 = Read-JsonFile $idxPath
  $counts2 = ($idx2.counts.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ','
  Write-Log "index generated_at=$($idx2.generated_at) counts=$counts2"
  exit 0
}
catch {
  Write-Log ("ERROR: " + $_.Exception.Message)
  exit 2
}
finally { Pop-Location }
