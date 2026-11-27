#requires -Version 5.1
<#
.SYNOPSIS
  豆包侧 GitHub 检查点执行器（适配层）——复用 DSH github-checkpoint-sync v1.1 协议。
.DESCRIPTION
  只做编排，不重写协议：
    Stage  -> 按 .ai/upload-scope.txt 白名单逐条 git add -- <路径>（禁止 -A/-u）
    Check  -> 调 precheck.ps1（fail-closed，非 0 一律停止）
    Commit -> git commit -m "checkpoint(<task-id>): <msg>"
    Push   -> 需 -AllowPush + -Remote + -Branch + -AuthorizedRepoUrl 四者齐全，
              且远端 URL 必须与授权 URL 逐字相同，推送后 ls-remote 复核 SHA。
  默认 SYNC = NONE：不带 -Push 就只做本地，绝不联网写远端。
.PARAMETER Repo
  目标仓库路径（默认协作工作目录）。
.PARAMETER WhitelistFile
  白名单文件，仓库相对路径，默认 .ai/upload-scope.txt。
.EXAMPLE
  pwsh checkpoint-sync.ps1 -TaskId AH-P11 -Stage -Commit -Message "phase1 acceptance"
.EXAMPLE
  pwsh checkpoint-sync.ps1 -Push -AllowPush -Remote origin -Branch main -AuthorizedRepoUrl https://github.com/o/r
.NOTES
  Exit: 0 OK / 2 ERROR / 3 BLOCKED(precheck) / 4 UNAUTHORIZED(推送缺授权) / 5 SCOPE(暂存越界)
#>
param(
  [string]$Repo = 'F:\AI-Hub\collab\ai-hub-collaboration',
  [string]$WhitelistFile = '.ai/upload-scope.txt',
  [string]$TaskId = '',
  [string]$Message = '',
  [string]$Remote = '',
  [string]$Branch = '',
  [string]$AuthorizedRepoUrl = '',
  [switch]$Stage,
  [switch]$Commit,
  [switch]$Push,
  [switch]$AllowPush,
  [switch]$WhatIfOnly
)

$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$precheck = Join-Path $scriptDir 'precheck.ps1'
$git = 'E:\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }

function Fail([string]$msg, [int]$code) {
  Write-Output ("ERROR: " + $msg)
  exit $code
}
function Say([string]$msg) { Write-Output $msg }

# ---------- 0. repo sanity ----------
if (-not (Test-Path $Repo)) { Fail "repo not found: $Repo" 2 }
$top = & $git -C $Repo rev-parse --show-toplevel 2>&1
if ($LASTEXITCODE -ne 0) { Fail "not a git repository: $Repo" 2 }
$top = ($top -join '').Trim()
Say ("repo:   {0}" -f $top)
$headOut = & $git -C $top rev-parse HEAD 2>$null
$headShown = if ($LASTEXITCODE -eq 0) { (@($headOut) -join '').Trim() } else { '(no commit yet)' }
$branchOut = & $git -C $top symbolic-ref --short HEAD 2>$null
$branchShown = if ($LASTEXITCODE -eq 0) { (@($branchOut) -join '').Trim() } else { '(unborn)' }
Say ("head:   {0}" -f $headShown)
Say ("branch: {0}" -f $branchShown)

# ---------- 1. whitelist ----------
$wlPath = Join-Path $top $WhitelistFile
if (-not (Test-Path $wlPath)) { Fail "whitelist not found: $wlPath" 2 }
$allow = @()
foreach ($line in Get-Content -LiteralPath $wlPath -Encoding UTF8) {
  $t = $line.Trim()
  if (-not $t -or $t.StartsWith('#')) { continue }
  $allow += ($t -replace '\\', '/')
}
if ($allow.Count -eq 0) { Fail 'whitelist is empty (refuse to run without scope)' 2 }
Say ("allow:  {0}" -f ($allow -join ', '))

function Test-Allowed([string]$rel) {
  $n = ($rel -replace '\\', '/')
  foreach ($a in $allow) {
    $base = $a.TrimEnd('/')
    if ([string]::Equals($n, $base, [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
    if ($n.StartsWith($base + '/', [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
  }
  return $false
}

# ---------- 2. stage (explicit paths only) ----------
if ($Stage) {
  $untracked = & $git -C $top ls-files --others --exclude-standard
  $modified = & $git -C $top diff --name-only
  $cand = @(@($untracked) + @($modified) | Where-Object { $_ } | Sort-Object -Unique)
  $toAdd = @($cand | Where-Object { Test-Allowed $_ })
  $skipped = @($cand | Where-Object { -not (Test-Allowed $_) })
  if ($toAdd.Count -gt 0) {
    foreach ($f in $toAdd) {
      & $git -C $top add -- $f
      if ($LASTEXITCODE -ne 0) { Fail "git add failed: $f" 2 }
    }
    Say ("staged: {0} file(s)" -f $toAdd.Count)
  } else { Say 'staged: 0 (nothing in scope)' }
  if ($skipped.Count -gt 0) {
    Say ("out-of-scope (untouched): {0}" -f ($skipped -join ', '))
  }
}

# ---------- 3. verify index is inside whitelist ----------
$stagedList = @((& $git -C $top diff --cached --name-only) | Where-Object { $_ })
if ($stagedList.Count -eq 0) { Say 'index: empty (nothing to commit)' }
$violations = @($stagedList | Where-Object { -not (Test-Allowed $_) })
if ($violations.Count -gt 0) {
  foreach ($v in $violations) { Say ("BLOCK: {0} -> staged but outside whitelist" -f $v) }
  Fail 'index contains out-of-scope files (refuse to commit)' 5
}

# ---------- 4. precheck (fail-closed) ----------
Say '--- precheck ---'
# 注意：不能用 `powershell -File ... -AllowPath a,b`——-File 形态下多值会静默只取第一个
# （上游脚本数组参数在 -File 传参时绑定不全，不报错但范围被收窄）。
# 这里用 -Command + 显式数组字面量，保证多前缀/多文件条目全部生效。
$q = ($allow | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }) -join ','
$cmd = "& '$precheck' -Repo '$top' -AllowPath @($q); exit `$LASTEXITCODE"
$pcOut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $cmd 2>&1
$pc = $LASTEXITCODE
$pcOut | ForEach-Object { Say $_ }
Say ("precheck exit: {0}" -f $pc)
if ($pc -ne 0) {
  Fail ("precheck returned {0} -> stop (no commit, no push)" -f $pc) $pc
}
if ($WhatIfOnly) { Say 'WHATIF: stop after precheck'; exit 0 }

# ---------- 5. commit ----------
if ($Commit) {
  if ($stagedList.Count -eq 0) { Say 'commit: skipped (empty index)'; exit 0 }
  if (-not $TaskId) { Fail 'missing -TaskId (commit message must be traceable)' 2 }
  $msg = if ($Message) { "checkpoint($TaskId): $Message" } else { "checkpoint($TaskId)" }
  & $git -C $top commit -m $msg --only @($stagedList) | ForEach-Object { Say $_ }
  if ($LASTEXITCODE -ne 0) { Fail 'git commit failed' 2 }
  Say ("head:   {0}" -f ((& $git -C $top rev-parse HEAD) -join '').Trim())
}

# ---------- 6. push (four-way authorization required) ----------
if ($Push) {
  if (-not $AllowPush) { Fail 'UNAUTHORIZED: -Push given without -AllowPush (SYNC=NONE)' 4 }
  if (-not $Remote -or -not $Branch -or -not $AuthorizedRepoUrl) {
    Fail 'UNAUTHORIZED: need -Remote, -Branch and -AuthorizedRepoUrl' 4
  }
  $urlRaw = & $git -C $top remote get-url $Remote 2>&1
  if ($LASTEXITCODE -ne 0) { Fail "remote '$Remote' not configured" 4 }
  $url = ($urlRaw -join '').Trim()
  $norm = { param($u) ($u -replace '\.git$', '' -replace '/$', '').ToLower() }
  if ((& $norm $url) -ne (& $norm $AuthorizedRepoUrl)) {
    Fail ("UNAUTHORIZED: remote url '{0}' != authorized '{1}'" -f $url, $AuthorizedRepoUrl) 4
  }
  $head = ((& $git -C $top rev-parse HEAD) -join '').Trim()
  Say ("push: {0} HEAD:{1}" -f $Remote, $Branch)
  & $git -C $top push $Remote ("HEAD:" + $Branch) 2>&1 | ForEach-Object { Say $_ }
  if ($LASTEXITCODE -ne 0) { Fail 'git push failed (no force, stop)' 2 }
  $remoteSha = ((& $git -C $top ls-remote --heads $Remote $Branch 2>&1) -join ' ').Trim()
  Say ("ls-remote: {0}" -f $remoteSha)
  if ($remoteSha -notmatch [regex]::Escape($head)) {
    Fail 'ls-remote mismatch after push (remote head != local head)' 2
  }
  Say 'PUSH: OK (verified)'
  exit 0
}

Say 'SYNC = NONE (no push performed)'
exit 0
