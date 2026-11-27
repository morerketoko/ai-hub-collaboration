#requires -Version 5.1
<#
.SYNOPSIS
  待推送历史检查（AI-Hub 适配层）——补 precheck.ps1 只查暂存区的盲区（P0-2）。
.DESCRIPTION
  检查 base..HEAD 之间**所有尚未到远端的提交**：
    - 远端基线用 `git ls-remote --heads <Remote> refs/heads/<Branch>` 实际解析；
    - 首次推送（远端无该分支）→ 检查从根开始的完整历史；
    - 每个提交逐个查：路径白名单、敏感文件名、gitlink、体积、二进制、新增行里的凭据特征；
    - 先提交、后删除的敏感内容也会被拦（因为按提交逐个查，不只看最终树）。
  fail-closed：任何 git 调用非 0、SHA/输出解析失败、基线不明确 → exit 2，不当成"空结果 PASS"。
  只读：不改索引、不改工作区、不写远端。
.PARAMETER Repo
  仓库路径。
.PARAMETER Remote
  远端名（默认 origin）。
.PARAMETER Branch
  远端目标分支（默认 main）。
.PARAMETER AllowPath
  允许的条目：目录前缀 'dir/' 或精确文件 'path/to/file.ext'。
.PARAMETER BaseSha
  显式指定基线（跳过 ls-remote，用于离线复验）。
.EXAMPLE
  pwsh history-scan.ps1 -Repo F:\AI-Hub\collab\ai-hub-collaboration -Remote origin -Branch main `
       -AllowPath @('.ai/','docs/','adapters/','README.md','HANDOFF.md','.gitignore')
.NOTES
  Exit: 0 PASS / 2 ERROR / 3 BLOCKED
#>
param(
  [string]$Repo = '.',
  [string]$Remote = 'origin',
  [string]$Branch = 'main',
  [string[]]$AllowPath = @(),
  [string]$BaseSha = ''
)

$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $scriptDir 'patterns.ps1')

$git = 'E:\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }
$script:root = $null
$issues = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()

function Say([string]$m) { Write-Output $m }
function Fail([string]$m, [int]$c) {
  Write-Output ("ERROR: " + $m)
  Write-Output 'RESULT: ERROR'
  exit $c
}
function Git([string[]]$a) {
  $target = if ($script:root) { $script:root } else { $Repo }
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $o = & $git -c core.quotepath=false -C $target @a 2>&1
    $c = $LASTEXITCODE
  } catch {
    $o = @($_.Exception.Message); $c = -1
  } finally { $ErrorActionPreference = $prev }
  return [pscustomobject]@{ Code = $c; Out = @($o | ForEach-Object { [string]$_ }) }
}
function Test-AnyPattern([string]$Text, [string[]]$Patterns) {
  foreach ($p in $Patterns) { if ($Text -match $p) { return $p } }
  return $null
}

# ---------- 0. repo ----------
$probe = Git @('rev-parse', '--show-toplevel')
if ($probe.Code -ne 0 -or @($probe.Out | Where-Object { $_ }).Count -eq 0) { Fail ("not a git repository -> {0}" -f $Repo) 2 }
$script:root = (@($probe.Out | Where-Object { $_ })[0]).Trim()

$headRaw = Git @('rev-parse', 'HEAD')
if ($headRaw.Code -ne 0) { Fail 'git rev-parse HEAD failed (no commits or unreadable repo)' 2 }
$head = (@($headRaw.Out | Where-Object { $_ })[0]).Trim()
Say ("repo:   {0}" -f $script:root)
Say ("head:   {0}" -f $head)
Say ("target: {0}/refs/heads/{1}" -f $Remote, $Branch)

# ---------- 1. scope ----------
$scopeDir = @()
$scopeFile = @()
foreach ($entry in @($AllowPath)) {
  if (-not $entry) { continue }
  $v = ([string]$entry -replace '\\', '/').Trim()
  if ($v -eq '') { continue }
  $scopeDir += ($v.TrimEnd('/') + '/')
  if (-not $v.EndsWith('/')) { $scopeFile += $v.TrimEnd('/') }
}
if (($scopeDir.Count + $scopeFile.Count) -eq 0) { Fail 'AllowPath is empty (refuse to scan history without scope)' 2 }

function Test-Allowed([string]$norm) {
  foreach ($s in $scopeDir) { if ($norm.StartsWith($s, [System.StringComparison]::OrdinalIgnoreCase)) { return $true } }
  foreach ($f in $scopeFile) { if ([string]::Equals($norm, $f, [System.StringComparison]::OrdinalIgnoreCase)) { return $true } }
  return $false
}

# ---------- 2. base ----------
$base = ''
if ($BaseSha) {
  $base = $BaseSha.Trim()
  if ($base -notmatch '^[0-9a-fA-F]{7,64}$') { Fail ("BaseSha looks invalid: '{0}'" -f $BaseSha) 2 }
  $exists = Git @('cat-file', '-e', ($base + '^{commit}'))
  if ($exists.Code -ne 0) { Fail ("BaseSha not present locally: {0}" -f $base) 2 }
  Say ("base:   {0} (explicit)" -f $base)
} else {
  $ls = Git @('ls-remote', '--heads', $Remote, ("refs/heads/" + $Branch))
  if ($ls.Code -ne 0) { Fail ("cannot resolve remote base: git ls-remote failed (exit {0})" -f $ls.Code) 2 }
  $lines = @($ls.Out | Where-Object { $_ -and $_.Trim() })
  if ($lines.Count -eq 0) {
    Say 'base:   (none - remote branch absent -> first push: scan full history)'
  } elseif ($lines.Count -gt 1) {
    Fail ("ambiguous remote base: {0} lines returned for refs/heads/{1}" -f $lines.Count, $Branch) 2
  } else {
    $parts = @($lines[0] -split "`t", 2)
    $sha = ($parts[0]).Trim()
    if ($sha -notmatch '^[0-9a-fA-F]{40,64}$') { Fail ("cannot parse remote head sha from: '{0}'" -f $lines[0]) 2 }
    $base = $sha
    $exists = Git @('cat-file', '-e', ($base + '^{commit}'))
    if ($exists.Code -ne 0) { Fail ("remote base {0} is not present locally; cannot verify history (fetch or sync first)" -f $base) 2 }
    $anc = Git @('merge-base', '--is-ancestor', $base, $head)
    if ($anc.Code -ne 0) { Fail ("non-fast-forward: remote {0} is not an ancestor of local HEAD (would need force -> refused)" -f $base) 2 }
    Say ("base:   {0} (remote)" -f $base)
  }
}

# ---------- 3. commits ----------
$range = if ($base) { $base + '..' + $head } else { $head }
$rv = Git @('rev-list', '--reverse', $range)
if ($rv.Code -ne 0) { Fail ("git rev-list failed for {0} (exit {1})" -f $range, $rv.Code) 2 }
$commits = @($rv.Out | Where-Object { $_ -and $_.Trim() } | ForEach-Object { $_.Trim() })
foreach ($c in $commits) {
  if ($c -notmatch '^[0-9a-fA-F]{40,64}$') { Fail ("cannot parse commit id from rev-list output: '{0}'" -f $c) 2 }
}
Say ("range:  {0} -> {1} commit(s) to push" -f $range, $commits.Count)
if ($commits.Count -eq 0) {
  Say 'RESULT: PASS (no new commits)'
  exit 0
}

# ---------- 4. per-commit scan ----------
foreach ($c in $commits) {
  $dt = Git @('diff-tree', '-r', '--root', '--no-commit-id', '--name-status', '--no-renames', '-m', $c)
  if ($dt.Code -ne 0) { Fail ("git diff-tree failed for {0} (exit {1})" -f $c, $dt.Code) 2 }
  $seen = @{}
  foreach ($line in $dt.Out) {
    if (-not $line -or -not $line.Trim()) { continue }
    $f = $line -split "`t"
    if ($f.Count -lt 2) { Fail ("cannot parse diff-tree record for {0}: '{1}'" -f $c, $line) 2 }
    $status = $f[0].Trim()
    $path = ($f[1] -replace '\\', '/').Trim()
    if (-not $path) { continue }
    $key = $status.Substring(0, 1) + '|' + $path
    if ($seen.ContainsKey($key)) { continue }
    $seen[$key] = $true

    if (-not (Test-Allowed $path)) {
      $issues.Add(("{0}: {1} {2} -> outside allowed scope" -f $c.Substring(0, 7), $status, $path))
      continue
    }
    $nameHit = Test-AnyPattern $path $NAME_PATTERNS
    if ($nameHit) {
      $issues.Add(("{0}: {1} -> sensitive filename pattern '{2}'" -f $c.Substring(0, 7), $path, $nameHit))
      continue
    }
    if ($status.StartsWith('D')) { continue }

    $lt = Git @('ls-tree', $c, '--', $path)
    if ($lt.Code -ne 0) { Fail ("git ls-tree failed for {0}:{1}" -f $c, $path) 2 }
    $ltLine = @($lt.Out | Where-Object { $_ -and $_.Trim() } | Select-Object -First 1)
    if ($ltLine.Count -lt 1) { Fail ("no tree entry for {0}:{1} (status {2})" -f $c, $path, $status) 2 }
    $ltParts = ($ltLine[0] -split "`t", 2)
    $meta = ($ltParts[0] -split '\s+')
    $mode = $meta[0]
    if ($mode -eq '160000') {
      $issues.Add(("{0}: {1} -> gitlink/submodule is not allowed" -f $c.Substring(0, 7), $path))
      continue
    }

    $sz = Git @('cat-file', '-s', ($c + ':' + $path))
    if ($sz.Code -ne 0) { Fail ("git cat-file -s failed for {0}:{1}" -f $c, $path) 2 }
    $sizeBytes = [int64]0
    if (-not [int64]::TryParse(((@($sz.Out) -join '').Trim()), [ref]$sizeBytes)) {
      Fail ("cannot parse blob size for {0}:{1}" -f $c, $path) 2
    }
    $sizeMb = [math]::Round($sizeBytes / 1MB, 2)
    if ($sizeMb -ge $MAX_FILE_MB) {
      $issues.Add(("{0}: {1} -> {2} MB exceeds {3} MB limit" -f $c.Substring(0, 7), $path, $sizeMb, $MAX_FILE_MB))
      continue
    }
    if ($sizeMb -ge $WARN_FILE_MB) { $warnings.Add(("{0}: {1} -> {2} MB (large, review)" -f $c.Substring(0, 7), $path, $sizeMb)) }

    $binHit = Test-AnyPattern $path $BINARY_PATTERNS
    if ($binHit) {
      $issues.Add(("{0}: {1} -> archive/media pattern '{2}' (blocked by policy)" -f $c.Substring(0, 7), $path, $binHit))
      continue
    }

    $blob = Git @('cat-file', '-p', ($c + ':' + $path))
    if ($blob.Code -ne 0) { Fail ("git cat-file -p failed for {0}:{1}" -f $c, $path) 2 }
    $blobText = ($blob.Out -join "`n")
    if ($blobText -match "\x00") {
      $issues.Add(("{0}: {1} -> binary content (blocked by policy)" -f $c.Substring(0, 7), $path))
      continue
    }

    $diff = Git @('diff-tree', '-p', '--root', '--no-commit-id', '-U0', '--no-renames', '-m', $c, '--', $path)
    if ($diff.Code -ne 0) { Fail ("git diff-tree -p failed for {0}:{1}" -f $c, $path) 2 }
    foreach ($dl in $diff.Out) {
      if (-not $dl.StartsWith('+') -or $dl.StartsWith('+++')) { continue }
      $secretHit = Test-AnyPattern $dl $SECRET_PATTERNS
      if ($secretHit) {
        $issues.Add(("{0}: {1} -> secret-like content added in this commit (pattern: {2})" -f $c.Substring(0, 7), $path, $secretHit))
        break
      }
    }
  }
}

# ---------- 5. verdict ----------
foreach ($w in $warnings) { Write-Output ("WARN:  {0}" -f $w) }
foreach ($i in $issues) { Write-Output ("BLOCK: {0}" -f $i) }
if ($issues.Count -gt 0) {
  Write-Output ("checked {0} commit(s) -> {1} issue(s)" -f $commits.Count, $issues.Count)
  Write-Output 'RESULT: BLOCKED'
  exit 3
}
Write-Output ("checked {0} commit(s) -> clean" -f $commits.Count)
Write-Output 'RESULT: PASS'
exit 0
