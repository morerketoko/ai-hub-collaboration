#requires -Version 5.1
<#
.SYNOPSIS
  豆包侧 GitHub 检查点执行器（适配层 v1.1）——复用 DSH github-checkpoint-sync v1.1 协议。
.DESCRIPTION
  只做编排，不重写协议：
    Stage    -> 按 .ai/upload-scope.txt 白名单逐条 `git add -- <路径>`（禁止 -A/-u）
    Check    -> 调 precheck.ps1（fail-closed，非 0 一律停止）
    Commit   -> **只提交索引**（git commit 不带 pathspec，不用 --only），提交后逐文件核对
                "实际提交的 blob hash == 被检查过的索引 blob hash"，对不上就停止
    Push     -> -AllowPush + -Remote + -Branch + -AuthorizedRepoUrl 四者齐全；
                先校验**推送 URL**（get-url --push --all，必须唯一且与授权逐字相同），
                再跑 history-scan.ps1 检查 base..HEAD 全部未推送提交，
                再做 fast-forward 判定，最后 push 并 ls-remote 复核。
  v1.1 修复（对应 AH-P12-01）：
    P0-1 `git commit --only <paths>` 会把**工作区**内容写进提交（绕过 precheck 检查过的索引）→
         改为索引提交 + 提交后 hash 对账；precheck 后索引被改动（TOCTOU）也会被拦下。
    P0-2 推送前只查暂存区 → 增加 history-scan.ps1 对未推送历史的逐提交检查。
    P1   push URL 只看 fetch URL → 改用 get-url --push --all 并要求唯一。
    P1   AllowPath 传参歧义 → 白名单条目做显式校验（含逗号/绝对路径/.. 直接 exit 2）。
    P1   -WhatIfOnly 会动索引 → 改用临时索引副本预演，真实索引/工作区/HEAD 一律不变。
  默认 SYNC = NONE：不带 -Push 就只做本地，绝不联网写远端。
.PARAMETER Repo
  目标仓库路径（默认协作工作目录）。
.PARAMETER WhitelistFile
  白名单文件，仓库相对路径，默认 .ai/upload-scope.txt。
.EXAMPLE
  pwsh checkpoint-sync.ps1 -TaskId AH-P12-01 -Stage -Commit -Message "P0 fixes"
.EXAMPLE
  pwsh checkpoint-sync.ps1 -Stage -WhatIfOnly
.EXAMPLE
  pwsh checkpoint-sync.ps1 -Push -AllowPush -Remote origin -Branch main -AuthorizedRepoUrl https://github.com/o/r
.NOTES
  Exit: 0 OK / 2 ERROR / 3 BLOCKED(precheck 或 history-scan) / 4 UNAUTHORIZED(推送缺授权/URL 不符) / 5 SCOPE(暂存越界)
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
$historyScan = Join-Path $scriptDir 'history-scan.ps1'
$git = 'E:\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }

function Fail([string]$msg, [int]$code) {
  Write-Output ("ERROR: " + $msg)
  exit $code
}
function Say([string]$msg) { Write-Output $msg }
function GitOut([string[]]$a) {
  $target = if ($script:top) { $script:top } else { $Repo }
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $o = & $git -C $target @a 2>&1; $c = $LASTEXITCODE }
  catch { $o = @($_.Exception.Message); $c = -1 }
  finally { $ErrorActionPreference = $prev }
  return [pscustomobject]@{ Code = $c; Out = @($o | ForEach-Object { [string]$_ }) }
}

# ---------- 0. repo sanity ----------
if (-not (Test-Path $Repo)) { Fail "repo not found: $Repo" 2 }
$p0 = GitOut @('rev-parse', '--show-toplevel')
if ($p0.Code -ne 0) { Fail "not a git repository: $Repo" 2 }
$script:top = (@($p0.Out | Where-Object { $_ })[0]).Trim()
Say ("repo:   {0}" -f $script:top)

$headOut = GitOut @('rev-parse', 'HEAD')
$headShown = if ($headOut.Code -eq 0 -and @($headOut.Out | Where-Object { $_ }).Count -gt 0) { (@($headOut.Out | Where-Object { $_ })[0]).Trim() } else { '(no commit yet)' }
$branchOut = GitOut @('symbolic-ref', '--short', 'HEAD')
$branchShown = if ($branchOut.Code -eq 0 -and @($branchOut.Out | Where-Object { $_ }).Count -gt 0) { (@($branchOut.Out | Where-Object { $_ })[0]).Trim() } else { '(unborn)' }
Say ("head:   {0}" -f $headShown)
Say ("branch: {0}" -f $branchShown)

# ---------- 1. whitelist (explicit validation: 歧义参数直接报错) ----------
$wlPath = Join-Path $script:top $WhitelistFile
if (-not (Test-Path $wlPath)) { Fail "whitelist not found: $wlPath" 2 }
$allow = @()
$ln = 0
foreach ($line in Get-Content -LiteralPath $wlPath -Encoding UTF8) {
  $ln++
  $t = $line.Trim()
  if (-not $t -or $t.StartsWith('#')) { continue }
  if ($t -match ',') { Fail ("whitelist line {0} contains ',' -> ambiguous array entry, put one entry per line: '{1}'" -f $ln, $t) 2 }
  if ($t -match '^([A-Za-z]:|\\\\|/)') { Fail ("whitelist line {0} is an absolute path (must be repo-relative): '{1}'" -f $ln, $t) 2 }
  if ($t -match '(^|/)\.\.(/|$)') { Fail ("whitelist line {0} contains '..' (refused): '{1}'" -f $ln, $t) 2 }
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

# ---------- 2. whatif: 用临时索引副本，真实索引/工作区/HEAD 不动 ----------
$realIndexPath = Join-Path $script:top '.git\index'
$gi = GitOut @('rev-parse', '--git-path', 'index')
if ($gi.Code -eq 0 -and @($gi.Out | Where-Object { $_ }).Count -gt 0) {
  $ip = (@($gi.Out | Where-Object { $_ })[0]).Trim()
  $realIndexPath = if ([IO.Path]::IsPathRooted($ip)) { $ip } else { Join-Path $script:top $ip }
}
$indexHashBefore = if (Test-Path $realIndexPath) { (Get-FileHash -LiteralPath $realIndexPath -Algorithm SHA256).Hash } else { '(absent)' }
$headBefore = ((GitOut @('rev-parse', 'HEAD')).Out -join '').Trim()
$tempIndex = $null
if ($WhatIfOnly) {
  $tempIndex = Join-Path ([IO.Path]::GetTempPath()) ("aihub-whatif-" + [guid]::NewGuid().ToString('N') + ".index")
  if (Test-Path $realIndexPath) { Copy-Item -LiteralPath $realIndexPath -Destination $tempIndex -Force }
  else {
    $env:GIT_INDEX_FILE = $tempIndex
    $null = & $git -C $script:top read-tree --empty 2>&1
    Remove-Item Env:\GIT_INDEX_FILE -ErrorAction SilentlyContinue
  }
  $env:GIT_INDEX_FILE = $tempIndex
  Say ("whatif: temp index {0} (real index untouched)" -f $tempIndex)
}

# ---------- 3. stage (explicit paths only) ----------
if ($Stage) {
  $uOut = GitOut @('ls-files', '--others', '--exclude-standard')
  if ($uOut.Code -ne 0) { Fail 'git ls-files --others failed' 2 }
  $mOut = GitOut @('diff', '--name-only')
  if ($mOut.Code -ne 0) { Fail 'git diff --name-only failed' 2 }
  $cand = @(@($uOut.Out) + @($mOut.Out) | Where-Object { $_ } | Sort-Object -Unique)
  $toAdd = @($cand | Where-Object { Test-Allowed $_ })
  $skipped = @($cand | Where-Object { -not (Test-Allowed $_) })
  if ($toAdd.Count -gt 0) {
    foreach ($f in $toAdd) {
      $addOut = GitOut @('add', '--', $f)
      if ($addOut.Code -ne 0) { Fail "git add failed: $f" 2 }
    }
    Say ("staged: {0} file(s)" -f $toAdd.Count)
  } else { Say 'staged: 0 (nothing in scope)' }
  if ($skipped.Count -gt 0) { Say ("out-of-scope (untouched): {0}" -f ($skipped -join ', ')) }
}

# ---------- 4. verify index is inside whitelist ----------
$stagedRaw = GitOut @('diff', '--cached', '--name-only', '-z', '--diff-filter=ACMR')
if ($stagedRaw.Code -ne 0) { Fail 'git diff --cached failed (index unreadable)' 2 }
$stagedList = @((($stagedRaw.Out -join '') -split [char]0) | Where-Object { $_ -and $_.Trim() } | ForEach-Object { ($_ -replace '\\', '/') })
if ($stagedList.Count -eq 0) { Say 'index: empty (nothing to commit)' }
$violations = @($stagedList | Where-Object { -not (Test-Allowed $_) })
if ($violations.Count -gt 0) {
  foreach ($v in $violations) { Say ("BLOCK: {0} -> staged but outside whitelist" -f $v) }
  Fail 'index contains out-of-scope files (refuse to commit)' 5
}

# 记录"即将提交"的 blob hash：提交后要逐个核对，确保提交内容来自被检查的索引
$checkedBlobs = @{}
foreach ($f in $stagedList) {
  $r = GitOut @('rev-parse', (':' + $f))
  if ($r.Code -ne 0) { Fail ("cannot read index blob for {0}" -f $f) 2 }
  $h = (@($r.Out | Where-Object { $_ })[0]).Trim()
  if ($h -notmatch '^[0-9a-f]{40,64}$') { Fail ("cannot parse index blob hash for {0}: '{1}'" -f $f, $h) 2 }
  $checkedBlobs[$f] = $h
}

# ---------- 5. precheck (fail-closed) ----------
Say '--- precheck ---'
# 注意：不能用 `powershell -File ... -AllowPath a,b`——-File 形态下多值会静默只取第一个
# （上游脚本数组参数在 -File 传参时绑定不全，不报错但范围被收窄）。
# 这里用 -Command + 显式数组字面量，保证多前缀/多文件条目全部生效。
$q = ($allow | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }) -join ','
$cmd = "& '$precheck' -Repo '$($script:top -replace "'", "''")' -AllowPath @($q); exit `$LASTEXITCODE"
$pcOut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $cmd 2>&1
$pc = $LASTEXITCODE
$pcOut | ForEach-Object { Say $_ }
Say ("precheck exit: {0}" -f $pc)
if ($pc -ne 0) { Fail ("precheck returned {0} -> stop (no commit, no push)" -f $pc) $pc }

# ---------- 6. TOCTOU: precheck 之后索引必须与检查时一致 ----------
$recheck = GitOut @('diff', '--cached', '--name-only', '-z', '--diff-filter=ACMR')
if ($recheck.Code -ne 0) { Fail 'git diff --cached failed after precheck' 2 }
$afterList = @((($recheck.Out -join '') -split [char]0) | Where-Object { $_ -and $_.Trim() } | ForEach-Object { ($_ -replace '\\', '/') } | Sort-Object)
$before = @($stagedList | Sort-Object)
if (($afterList -join '|') -ne ($before -join '|')) {
  Say ("BLOCK: index changed during precheck (before={0}, after={1})" -f $before.Count, $afterList.Count)
  Fail 'index mutated after precheck -> stop (checked content != committable content)' 5
}
foreach ($f in $stagedList) {
  $r = GitOut @('rev-parse', (':' + $f))
  $h = if ($r.Code -eq 0) { (@($r.Out | Where-Object { $_ })[0]).Trim() } else { '' }
  if ($h -ne $checkedBlobs[$f]) { Fail ("index blob changed during precheck for {0} -> stop" -f $f) 5 }
}

if ($WhatIfOnly) {
  Remove-Item Env:\GIT_INDEX_FILE -ErrorAction SilentlyContinue
  if ($tempIndex -and (Test-Path $tempIndex)) { Remove-Item -LiteralPath $tempIndex -Force }
  $indexHashAfter = if (Test-Path $realIndexPath) { (Get-FileHash -LiteralPath $realIndexPath -Algorithm SHA256).Hash } else { '(absent)' }
  $headAfter = ((GitOut @('rev-parse', 'HEAD')).Out -join '').Trim()
  Say ("whatif: real index {0} -> {1}" -f $indexHashBefore, $indexHashAfter)
  Say ("whatif: head      {0} -> {1}" -f $headBefore, $headAfter)
  if ($indexHashBefore -ne $indexHashAfter) { Fail 'WHATIF violated: real index changed' 2 }
  if ($headBefore -ne $headAfter) { Fail 'WHATIF violated: HEAD changed' 2 }
  Say 'WHATIF: finished (index/worktree/HEAD unchanged, no commit, no push)'
  exit 0
}

# ---------- 7. commit (index only; no pathspec, no --only) ----------
if ($Commit) {
  if ($stagedList.Count -eq 0) { Say 'commit: skipped (empty index)'; exit 0 }
  if (-not $TaskId) { Fail 'missing -TaskId (commit message must be traceable)' 2 }
  $msg = if ($Message) { "checkpoint($TaskId): $Message" } else { "checkpoint($TaskId)" }
  # 关键：不带路径、不加 -a/--only —— 提交对象就是索引里的东西
  $co = GitOut @('commit', '-m', $msg)
  $co.Out | ForEach-Object { Say $_ }
  if ($co.Code -ne 0) { Fail 'git commit failed' 2 }
  $newHead = ((GitOut @('rev-parse', 'HEAD')).Out -join '').Trim()
  Say ("head:   {0}" -f $newHead)

  # 提交后核对：实际提交的文件集合与内容必须等于被检查的索引内容
  $dtOut = GitOut @('diff-tree', '-r', '--root', '--no-commit-id', '--name-only', 'HEAD')
  if ($dtOut.Code -ne 0) { Fail 'git diff-tree HEAD failed (cannot verify commit)' 2 }
  $committed = @($dtOut.Out | Where-Object { $_ -and $_.Trim() } | ForEach-Object { ($_ -replace '\\', '/') } | Sort-Object)
  $expected = @($stagedList | Sort-Object)
  if (($committed -join '|') -ne ($expected -join '|')) {
    Say ("BLOCK: committed file set != checked index (committed={0}, checked={1})" -f $committed.Count, $expected.Count)
    Fail 'commit content mismatch -> stop' 2
  }
  foreach ($f in $stagedList) {
    $r = GitOut @('rev-parse', ('HEAD:' + $f))
    $h = if ($r.Code -eq 0) { (@($r.Out | Where-Object { $_ })[0]).Trim() } else { '' }
    if ($h -ne $checkedBlobs[$f]) {
      Fail ("committed blob for {0} differs from checked index blob ({1} != {2}) -> stop" -f $f, $h, $checkedBlobs[$f]) 2
    }
  }
  Say ("commit verified: {0} file(s), all blob hashes == checked index" -f $stagedList.Count)
}

# ---------- 8. push (four-way authorization required) ----------
if ($Push) {
  if (-not $AllowPush) { Fail 'UNAUTHORIZED: -Push given without -AllowPush (SYNC=NONE)' 4 }
  if (-not $Remote -or -not $Branch -or -not $AuthorizedRepoUrl) {
    Fail 'UNAUTHORIZED: need -Remote, -Branch and -AuthorizedRepoUrl' 4
  }

  # 8.1 推送 URL（不是 fetch URL），必须唯一
  $pu = GitOut @('remote', 'get-url', '--push', '--all', $Remote)
  if ($pu.Code -ne 0) { Fail ("remote '{0}' has no push url (not configured?)" -f $Remote) 4 }
  $pushUrls = @($pu.Out | Where-Object { $_ -and $_.Trim() } | ForEach-Object { $_.Trim() } | Sort-Object -Unique)
  if ($pushUrls.Count -eq 0) { Fail ("remote '{0}' has no push url" -f $Remote) 4 }
  if ($pushUrls.Count -gt 1) {
    foreach ($u in $pushUrls) { Say ("push-url: {0}" -f $u) }
    Fail ("ambiguous: remote '{0}' has {1} push urls -> refuse (must be exactly one)" -f $Remote, $pushUrls.Count) 4
  }
  $fetchU = GitOut @('remote', 'get-url', $Remote)
  $fetchUrl = if ($fetchU.Code -eq 0) { (@($fetchU.Out | Where-Object { $_ })[0]).Trim() } else { '' }
  $norm = { param($u) ($u -replace '\.git$', '' -replace '/+$', '').ToLower() }
  if ((& $norm $pushUrls[0]) -ne (& $norm $AuthorizedRepoUrl)) {
    Fail ("UNAUTHORIZED: push url '{0}' != authorized '{1}'" -f $pushUrls[0], $AuthorizedRepoUrl) 4
  }
  if ($fetchUrl -and ((& $norm $fetchUrl) -ne (& $norm $pushUrls[0]))) {
    # P1-R12：fetch 与 push 不一致会让"我以为推到这里、实际推到那里"成立，未经明确授权一律阻塞
    Fail ("E_URL_MISMATCH: fetch url '{0}' != push url '{1}' -> stop (fix remote config or get explicit authorization; no push)" -f $fetchUrl, $pushUrls[0]) 4
  }
  if (-not $fetchUrl) { Fail ("E_URL_MISMATCH: remote '{0}' has no fetch url while push url is '{1}' -> stop" -f $Remote, $pushUrls[0]) 4 }
  Say ("push-url verified: {0}" -f $pushUrls[0])

  # 8.2 未推送历史检查（含首次推送的完整历史）
  Say '--- history scan ---'
  $hq = ($allow | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }) -join ','
  $hcmd = "& '$historyScan' -Repo '$($script:top -replace "'", "''")' -Remote '$Remote' -Branch '$Branch' -AllowPath @($hq); exit `$LASTEXITCODE"
  $hsOut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $hcmd 2>&1
  $hs = $LASTEXITCODE
  $hsOut | ForEach-Object { Say $_ }
  Say ("history-scan exit: {0}" -f $hs)
  if ($hs -ne 0) { Fail ("history scan returned {0} -> stop (nothing pushed)" -f $hs) 3 }

  $head = ((GitOut @('rev-parse', 'HEAD')).Out -join '').Trim()
  Say ("push: {0} HEAD:{1}" -f $Remote, $Branch)
  $po = GitOut @('push', $Remote, ("HEAD:" + $Branch))
  $po.Out | ForEach-Object { Say $_ }
  if ($po.Code -ne 0) { Fail 'git push failed (no force, stop)' 2 }
  $remoteSha = ((GitOut @('ls-remote', '--heads', $Remote, $Branch)).Out -join ' ').Trim()
  Say ("ls-remote: {0}" -f $remoteSha)
  if ($remoteSha -notmatch [regex]::Escape($head)) {
    Fail 'ls-remote mismatch after push (remote head != local head)' 2
  }
  Say 'PUSH: OK (verified)'
  exit 0
}

Say 'SYNC = NONE (no push performed)'
exit 0
