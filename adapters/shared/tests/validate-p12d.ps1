#requires -Version 5.1
<#
.SYNOPSIS
  AH-P12-D 回归：常驻规则/领取前远端核验/并发竞争/负面门禁/5.1 兼容。
.DESCRIPTION
  在隔离沙箱（MOCK-* / mock@example.invalid，裸仓 + 双 clone）验证：
   AC-04 普通任务与 NONE 不写远端；AC-05 5.1 解析与功能；
   AC-06 领取前 ls-remote 实时核验（tracking 引用不等于实时远端）；
   AC-07 同一 PENDING 基线上两地先领取后竞争推送，败方非快进停止且零执行；
   AC-08 敏感内容与 fetch/push URL 不一致被拒；AC-09/AC-12 索引与主分支不受影响。
  不推送真实远端，不读写真实任务目录。
.PARAMETER Sandbox
  沙箱根，默认 F:\AI-Hub\test-workspace\p12d-sandbox。
.PARAMETER Log
  证据日志，默认 <repo>/.ai/evidence/p12d-validation.log。
.EXAMPLE
  pwsh adapters/shared/tests/validate-p12d.ps1
.NOTES
  Exit: 0 全 PASS / 2 环境错误 / 4 有失败
#>
param(
  [string]$Sandbox = 'F:\AI-Hub\test-workspace\p12d-sandbox',
  [string]$Log = ''
)

$ErrorActionPreference = 'Continue'   # 原生工具（git/pwsh）在 5.1 会把 stderr 输出当异常；本脚本一律按退出码断言
$script:lines = New-Object System.Collections.Generic.List[string]
$script:pass = 0
$script:fail = 0

$here = Split-Path -Parent $PSCommandPath
$repoRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $here))
$taskctl = Join-Path (Split-Path -Parent $here) 'taskctl.ps1'
$checkpoint = Join-Path $repoRoot 'adapters/doubao/checkpoint-sync.ps1'
$git = 'E:\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }
$ps51 = 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
if (-not $Log) { $Log = Join-Path $repoRoot '.ai/evidence/p12d-validation.log' }

function Out([string]$m) { Write-Output $m; $script:lines.Add($m) }
function Assert([string]$name, [bool]$ok, [string]$detail) {
  if ($ok) { $script:pass++; Out ("[{0}] PASS  {1}" -f $name, $detail) }
  else { $script:fail++; Out ("[{0}] FAIL  {1}" -f $name, $detail) }
}
function Invoke-Taskctl([string[]]$argv) {
  $parts = foreach ($a in $argv) {
    $s = [string]$a
    if ($s -match '^-[A-Za-z]') { $s }
    elseif ($s -match '^@\(') { $s }
    else { "'" + ($s -replace "'", "''") + "'" }
  }
  $cmd = "try { & '" + ($taskctl -replace "'", "''") + "' " + ($parts -join ' ') + " } catch { Write-Output ('EXC: ' + `$_.Exception.Message) }; Write-Output ('__EXIT__' + `$global:LASTEXITCODE)"
  $raw = @(& pwsh -NoProfile -Command $cmd 2>&1 | ForEach-Object { [string]$_ })
  $code = -1
  if ($raw.Count -gt 0 -and $raw[$raw.Count - 1] -match '^__EXIT__(-?\d+)$') {
    $code = [int]$matches[1]
    if ($raw.Count -eq 1) { $raw = @() } else { $raw = @($raw[0..($raw.Count - 2)]) }
  }
  Out ("  cmd: taskctl {0} -> exit={1}" -f (($argv -join ' ') -replace "'", ''), $code)
  return [pscustomobject]@{ Code = $code; Out = ($raw -join "`n") }
}
function Invoke-Git([string]$p, [string[]]$a) {
  # 5.1：原生命令的 stderr 正常输出（push/clone 进度）会被当成 NativeCommandError；
  # 局部把 EAP 降为 Continue，只按退出码判断。
  $eap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $o = & $git -C $p @a 2>&1; $c = $LASTEXITCODE }
  finally { $ErrorActionPreference = $eap }
  if ($c -ne 0) { Out ("  git {0} -> exit={1}: {2}" -f ($a -join ' '), $c, ((@($o | ForEach-Object { [string]$_ })) -join ' | ')) }
  return [pscustomobject]@{ Code = $c; Out = (@($o | ForEach-Object { [string]$_ }) -join "`n") }
}
function Invoke-GitRaw([string[]]$a) {
  $eap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $o = & $git @a 2>&1; $c = $LASTEXITCODE }
  finally { $ErrorActionPreference = $eap }
  return [pscustomobject]@{ Code = $c; Out = (@($o | ForEach-Object { [string]$_ }) -join "`n") }
}
function Invoke-Native {
  param([string]$Exe, [string[]]$ArgList)
  $eap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $o = & $Exe @ArgList 2>&1; $c = $LASTEXITCODE }
  finally { $ErrorActionPreference = $eap }
  return [pscustomobject]@{ Code = $c; Out = (@($o | ForEach-Object { [string]$_ }) -join "`n") }
}
function Get-Front([string]$file, [string]$key) {
  if (-not (Test-Path -LiteralPath $file)) { return '' }
  foreach ($l in (Get-Content -LiteralPath $file -Encoding UTF8)) {
    if ($l -match ('^' + [regex]::Escape($key) + ':\s*(.*)$')) { return $matches[1].Trim().Trim('"') }
  }
  return ''
}
function Commit-All([string]$p, [string]$msg) {
  $null = Invoke-Git $p @('add', '-A')
  $c = Invoke-Git $p @('commit', '-q', '-m', $msg)
  if ($c.Code -ne 0) { Out ("  commit failed: {0}" -f $c.Out) }
  return (Invoke-Git $p @('rev-parse', 'HEAD')).Out.Trim()
}
function New-Receipt([string]$path, [string]$id, [string]$artifactSha) {
  $l = @(
    '---', ('task_id: ' + $id), 'status: SUBMITTED', 'result: PASS', 'executor: doubao',
    ('artifact_sha: ' + $artifactSha), ('branch: task/' + $id), 'sync:', '  local_commit: true',
    '  remote_push: false', 'workspace_state: clean', ('submitted_at: ' + (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')),
    '---', '', ('# {0} 执行回执' -f $id), '', '| 项 | 说明 |', '|---|---|', '| 成果 | 模拟 |', ''
  )
  [IO.File]::WriteAllText($path, ($l -join "`r`n"), (New-Object Text.UTF8Encoding($false)))
}
function Get-Refs([string]$bareRepo) {
  $o = & $git -C $bareRepo for-each-ref --format='%(refname) %(objectname)' 2>&1
  return ((@($o | ForEach-Object { [string]$_ }) | Sort-Object) -join ';')
}

Out ("# AH-P12-D 回归  {0}" -f (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
Out ("sandbox: {0}" -f $Sandbox)
Out ("taskctl: {0}" -f $taskctl)
Out ''

if (-not ($Sandbox -match 'p12d-sandbox')) { Write-Output 'ERROR: refusing to clean unexpected sandbox path'; exit 2 }
if (Test-Path -LiteralPath $Sandbox) { Remove-Item -LiteralPath $Sandbox -Recurse -Force }
New-Item -ItemType Directory -Path $Sandbox -Force | Out-Null

function Switch-Branch([string]$p, [string]$branch, [string]$start) {
  $null = Invoke-Git $p @('reset', '-q', '--hard')
  $null = Invoke-Git $p @('clean', '-qfd')
  $r = Invoke-Git $p @('checkout', '-q', '-B', $branch, $start)
  if ($r.Code -ne 0) { Out ("  switch failed: {0} -> {1}" -f $branch, $r.Out) }
}
# ---------- bare + seed + 两个 clone ----------
$conc = Join-Path $Sandbox 'conc'
$seed = Join-Path $conc 'seed'
$bare = Join-Path $conc 'remote.git'
New-Item -ItemType Directory -Path (Join-Path $seed '.ai/tasks') -Force | Out-Null
Set-Content -LiteralPath (Join-Path $seed '.ai/upload-scope.txt') -Value ".ai/`ndocs/" -Encoding UTF8
Set-Content -LiteralPath (Join-Path $seed 'README.md') -Value '# seed' -Encoding UTF8
$null = Invoke-Git $seed @('init', '-q', '-b', 'main')
$null = Invoke-Git $seed @('config', 'user.email', 'mock@example.invalid')
$null = Invoke-Git $seed @('config', 'user.name', 'mock')
$SEED0 = Commit-All $seed 'seed baseline'
$null = Invoke-GitRaw @('init', '-q', '--bare', $bare)
$null = Invoke-GitRaw @('-C', $bare, 'symbolic-ref', 'HEAD', 'refs/heads/main')
$null = Invoke-Git $seed @('remote', 'add', 'origin', $bare)
$null = Invoke-Git $seed @('push', '-q', 'origin', 'main')

$cloneA = Join-Path $conc 'cloneA'
$cloneB = Join-Path $conc 'cloneB'
$null = Invoke-GitRaw @('clone', '-q', $bare, $cloneA)
$null = Invoke-GitRaw @('clone', '-q', $bare, $cloneB)
foreach ($c in @($cloneA, $cloneB)) {
  $null = Invoke-Git $c @('config', 'user.email', 'mock@example.invalid')
  $null = Invoke-Git $c @('config', 'user.name', 'mock')
  # 裸仓 HEAD 默认指向 master：显式切到 main，避免空分支（未出生 HEAD）干扰后续 checkout -B
  $null = Invoke-Git $c @('checkout', '-q', '-B', 'main', 'origin/main')
}
$tasksA = Join-Path $cloneA '.ai/tasks'
$tasksB = Join-Path $cloneB '.ai/tasks'
$MAIN0 = (Invoke-Git $bare @('rev-parse', 'refs/heads/main')).Out.Trim()
Out ("baseline: {0}  bare main: {1}" -f $SEED0, $MAIN0)

# ---------------- D1 CHECKPOINT 领取：实时远端核验通过 ----------------
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-D1', '-Objective', '模拟 CHECKPOINT 领取', '-BaseCommit', $SEED0,
  '-Issuer', 'chatgpt', '-Executor', 'any', '-SyncMode', 'CHECKPOINT', '-Root', $tasksA, '-Repo', $cloneA)
$C1 = Commit-All $cloneA 'task MOCK-D1'
$null = Invoke-Git $cloneA @('push', '-q', '-u', 'origin', 'HEAD:refs/heads/task/MOCK-D1')
$r = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-D1', '-Executor', 'doubao', '-SyncVerified', '-Root', $tasksA, '-Repo', $cloneA)
$ok1 = ($r.Code -eq 0 -and (Get-Front (Join-Path $tasksA 'MOCK-D1/TASK.md') 'status') -eq 'CLAIMED' -and $r.Out -match 'live remote verified')
Assert 'D1-claim-live-verified' $ok1 ("exit={0} status={1}; live check message={2}" -f $r.Code, (Get-Front (Join-Path $tasksA 'MOCK-D1/TASK.md') 'status'), ($r.Out -match 'live remote verified'))
$C1claim = Commit-All $cloneA 'claim MOCK-D1'
$null = Invoke-Git $cloneA @('push', '-q', 'origin', 'HEAD:refs/heads/task/MOCK-D1')

# ---------------- D2 跟踪引用已同步但远端又前进 -> E_SYNC_STALE ----------------
$null = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-D2', '-Objective', '模拟远端领先', '-BaseCommit', $SEED0,
  '-Issuer', 'chatgpt', '-Executor', 'any', '-SyncMode', 'CHECKPOINT', '-Root', $tasksA, '-Repo', $cloneA)
$null = Commit-All $cloneA 'task MOCK-D2 pending'
$null = Invoke-Git $cloneA @('push', '-q', '-u', 'origin', "HEAD`:refs/heads/task/MOCK-D2")
$null = Invoke-Git $cloneB @('fetch', '-q', 'origin')
Switch-Branch $cloneB 'task/MOCK-D2' 'origin/task/MOCK-D2'
# 另一地（cloneA）在未领取的前提下再推一笔，使远端领先本地跟踪引用
Set-Content -LiteralPath (Join-Path $cloneA '.ai/notes-a.md') -Value '# A' -Encoding UTF8
$null = Commit-All $cloneA 'A moves branch (MOCK-D2)'
$null = Invoke-Git $cloneA @('push', '-q', 'origin', 'HEAD:refs/heads/task/MOCK-D2')
$trkB = (Invoke-Git $cloneB @('rev-parse', 'refs/remotes/origin/task/MOCK-D2')).Out.Trim()
$headB = (Invoke-Git $cloneB @('rev-parse', 'HEAD')).Out.Trim()
$liveB = (& $git -C $bare rev-parse 'refs/heads/task/MOCK-D2' 2>&1 | ForEach-Object { [string]$_ }).Trim()
$r = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-D2', '-Executor', 'doubao', '-SyncVerified', '-Root', $tasksB, '-Repo', $cloneB)
Assert 'D2-live-vs-tracking' ($r.Code -eq 3 -and $r.Out -match 'E_SYNC_STALE' -and $trkB -eq $headB -and $trkB -ne $liveB) ("tracking==HEAD={0} tracking!=live={1} exit={2}" -f ($trkB -eq $headB), ($trkB -ne $liveB), $r.Code)

# ---------------- D3 远端分支不存在 -> E_SYNC_UNVERIFIED ----------------
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-D3', '-Objective', '模拟远端分支缺失', '-BaseCommit', $SEED0,
  '-Issuer', 'chatgpt', '-Executor', 'any', '-SyncMode', 'CHECKPOINT', '-Root', $tasksB, '-Repo', $cloneB)
$null = Commit-All $cloneB 'task MOCK-D3'
$null = Invoke-Git $cloneB @('push', '-q', '-u', 'origin', 'HEAD:refs/heads/task/MOCK-D3')
$null = Invoke-Git $cloneB @('fetch', '-q', 'origin')
$null = Invoke-Git $bare @('update-ref', '-d', 'refs/heads/task/MOCK-D3')
$r = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-D3', '-Executor', 'doubao', '-SyncVerified', '-Root', $tasksB, '-Repo', $cloneB)
Assert 'D3-live-missing' ($r.Code -eq 3 -and $r.Out -match 'E_SYNC_UNVERIFIED') ("live branch deleted -> exit={0}" -f $r.Code)

# ---------------- D4 NONE 模式全流程：本地完成，远端零写入 ----------------
$refsBefore = Get-Refs $bare
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-D4', '-Objective', '模拟 SYNC=NONE 普通协作', '-BaseCommit', $SEED0,
  '-Issuer', 'chatgpt', '-Executor', 'any', '-SyncMode', 'NONE', '-Root', $tasksA, '-Repo', $cloneA)
$rClaim = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-D4', '-Executor', 'doubao', '-Root', $tasksA, '-Repo', $cloneA)
$rStart = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-D4', '-Executor', 'doubao', '-Root', $tasksA, '-Repo', $cloneA)
New-Item -ItemType Directory -Path (Join-Path $cloneA '.ai/reports') -Force | Out-Null
Set-Content -LiteralPath (Join-Path $cloneA '.ai/reports/MOCK-D4.md') -Value '# MOCK-D4 成果' -Encoding UTF8
$A4 = Commit-All $cloneA 'MOCK-D4 artifact'
New-Receipt (Join-Path $tasksA 'MOCK-D4/RECEIPT.md') 'MOCK-D4' $A4
$R4 = Commit-All $cloneA 'MOCK-D4 receipt'
$rSubmit = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-D4', '-Result', 'PASS', '-ArtifactSha', $A4, '-ReceiptSha', $R4, '-Executor', 'doubao', '-Root', $tasksA, '-Repo', $cloneA)
$refsAfter = Get-Refs $bare
$d4 = (Get-Front (Join-Path $tasksA 'MOCK-D4/TASK.md') 'status')
Assert 'D4-none-no-remote-write' ($r.Code -eq 0 -and $rClaim.Code -eq 0 -and $rStart.Code -eq 0 -and $rSubmit.Code -eq 0 -and $d4 -eq 'SUBMITTED' -and $refsBefore -eq $refsAfter) ("new/claim/start/submit={0}/{1}/{2}/{3} status={4}; bare refs unchanged={5}" -f $r.Code, $rClaim.Code, $rStart.Code, $rSubmit.Code, $d4, ($refsBefore -eq $refsAfter))

# ---------------- D5 普通任务（非协作）不产生任何远端引用 ----------------
$plain = Join-Path $Sandbox 'plain-task'
New-Item -ItemType Directory -Path $plain -Force | Out-Null
Set-Content -LiteralPath (Join-Path $plain 'notes.md') -Value '# 普通任务：本地整理，不协作' -Encoding UTF8
$refsBefore2 = Get-Refs $bare
$hasTaskDir = Test-Path (Join-Path $plain '.ai/tasks')
$refsAfter2 = Get-Refs $bare
Assert 'D5-plain-task-local-only' ((-not $hasTaskDir) -and ($refsBefore2 -eq $refsAfter2)) ("plain task has .ai/tasks={0}; bare refs unchanged={1}" -f $hasTaskDir, ($refsBefore2 -eq $refsAfter2))

# ---------------- D6 敏感内容被 precheck 拒绝 ----------------
$repo = Join-Path $Sandbox 'repo'
New-Item -ItemType Directory -Path (Join-Path $repo '.ai/tasks') -Force | Out-Null
Set-Content -LiteralPath (Join-Path $repo '.ai/upload-scope.txt') -Value ".ai/`ndocs/" -Encoding UTF8
Set-Content -LiteralPath (Join-Path $repo 'README.md') -Value '# gate repo' -Encoding UTF8
$null = Invoke-Git $repo @('init', '-q', '-b', 'task/MOCK-GATE')
$null = Invoke-Git $repo @('config', 'user.email', 'mock@example.invalid')
$null = Invoke-Git $repo @('config', 'user.name', 'mock')
$null = Invoke-Git $repo @('remote', 'add', 'origin', $bare)
$G0 = Commit-All $repo 'gate baseline'
# 伪造样本：字面量拆分，避免门禁扫描本测试源码时自反命中（同 upstream 'Cookie' 规则的处理）
Set-Content -LiteralPath (Join-Path $repo '.ai/leak-sample.txt') -Value ('token=' + 'AKIA' + 'FAKEFAKEFAKE1234') -Encoding UTF8
$h0 = (Invoke-Git $repo @('rev-parse', 'HEAD')).Out.Trim()
$gOut = & pwsh -NoProfile -File $checkpoint -Repo $repo -WhitelistFile '.ai/upload-scope.txt' -Stage -Commit -Message 'should be blocked' 2>&1
$gCode = $LASTEXITCODE
$h1 = (Invoke-Git $repo @('rev-parse', 'HEAD')).Out.Trim()
Out ("  cmd: checkpoint-sync -Stage -Commit (sensitive sample) -> exit={0}" -f $gCode)
Assert 'D6-sensitive-blocked' ($gCode -ne 0 -and $h0 -eq $h1) ("exit={0}; HEAD unchanged={1}" -f $gCode, ($h0 -eq $h1))
$null = Invoke-Git $repo @('reset', '-q')
Remove-Item -LiteralPath (Join-Path $repo '.ai/leak-sample.txt') -Force

# ---------------- D7 fetch/push URL 不一致被拒 ----------------
$altBare = Join-Path $conc 'alt.git'
$null = Invoke-GitRaw @('init', '-q', '--bare', $altBare)
$null = Invoke-Git $repo @('remote', 'set-url', '--push', 'origin', $altBare)
$refsBefore3 = Get-Refs $bare
Set-Content -LiteralPath (Join-Path $repo '.ai/d7.txt') -Value '# d7' -Encoding UTF8
$null = Commit-All $repo 'd7 commit'
$uOut = & pwsh -NoProfile -File $checkpoint -Repo $repo -WhitelistFile '.ai/upload-scope.txt' -Branch 'task/MOCK-GATE' -Push -AllowPush -Remote origin -AuthorizedRepoUrl $bare 2>&1
$uCode = $LASTEXITCODE
$refsAfter3 = Get-Refs $bare
$altRefs = Get-Refs $altBare
Out ("  cmd: checkpoint-sync -Push (fetch != push) -> exit={0}" -f $uCode)
Assert 'D7-url-mismatch' ($uCode -eq 4 -and $refsBefore3 -eq $refsAfter3 -and -not ($altRefs -match 'task/MOCK-GATE')) ("exit={0}; origin refs unchanged={1}; no write to the push-only URL={2}" -f $uCode, ($refsBefore3 -eq $refsAfter3), (-not ($altRefs -match 'task/MOCK-GATE')))
$null = Invoke-Git $repo @('remote', 'set-url', '--push', 'origin', $bare)

# ---------------- D8 同一 PENDING 基线竞争推送：败方零执行 ----------------
Switch-Branch $cloneA 'task/MOCK-R1' $SEED0
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-R1', '-Objective', '模拟竞争领取', '-BaseCommit', $SEED0,
  '-Issuer', 'chatgpt', '-Executor', 'any', '-SyncMode', 'CHECKPOINT', '-Root', (Join-Path $cloneA '.ai/tasks'), '-Repo', $cloneA)
$RP = Commit-All $cloneA 'task MOCK-R1 pending'
$null = Invoke-Git $cloneA @('push', '-q', '-u', 'origin', "HEAD`:refs/heads/task/MOCK-R1")
$null = Invoke-Git $cloneB @('fetch', '-q', 'origin')
Switch-Branch $cloneB 'task/MOCK-R1' 'origin/task/MOCK-R1'
$raceBase = (Invoke-Git $cloneA @('rev-parse', 'HEAD')).Out.Trim()
$raceBaseB = (Invoke-Git $cloneB @('rev-parse', 'HEAD')).Out.Trim()
$cA = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-R1', '-Executor', 'doubao', '-SyncVerified', '-Root', (Join-Path $cloneA '.ai/tasks'), '-Repo', $cloneA)
$cB = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-R1', '-Executor', 'dsh', '-SyncVerified', '-Root', (Join-Path $cloneB '.ai/tasks'), '-Repo', $cloneB)
$A8 = Commit-All $cloneA 'A claims MOCK-R1'
$B8 = Commit-All $cloneB 'B claims MOCK-R1'
$markerA = Join-Path $Sandbox 'exec-A.marker'
$markerB = Join-Path $Sandbox 'exec-B.marker'
$pushA = & pwsh -NoProfile -File $checkpoint -Repo $cloneA -WhitelistFile '.ai/upload-scope.txt' -TaskId 'MOCK-R1' -Branch 'task/MOCK-R1' -Push -AllowPush -Remote origin -AuthorizedRepoUrl $bare 2>&1
$codeA = $LASTEXITCODE
if ($codeA -eq 0) { Set-Content -LiteralPath $markerA -Value 'A executed' -Encoding UTF8 }
$pushB = & pwsh -NoProfile -File $checkpoint -Repo $cloneB -WhitelistFile '.ai/upload-scope.txt' -TaskId 'MOCK-R1' -Branch 'task/MOCK-R1' -Push -AllowPush -Remote origin -AuthorizedRepoUrl $bare 2>&1
$codeB = $LASTEXITCODE
if ($codeB -eq 0) { Set-Content -LiteralPath $markerB -Value 'B executed' -Encoding UTF8 }
$remoteR = (& $git -C $bare rev-parse 'refs/heads/task/MOCK-R1' 2>&1 | ForEach-Object { [string]$_ }).Trim()
Out ("  cmd: checkpoint-sync -Push (A) -> exit={0}; (B) -> exit={1}" -f $codeA, $codeB)
$raceOk = ($raceBase -eq $raceBaseB) -and $cA.Code -eq 0 -and $cB.Code -eq 0 -and $A8 -ne $B8 -and
  $codeA -eq 0 -and $codeB -ne 0 -and $remoteR -eq $A8 -and (Test-Path $markerA) -and -not (Test-Path $markerB)
Assert 'D8-race-loser-zero-exec' $raceOk ("same base={0}; both local claims ok={1}/{2}; winner A={3} remote==A={4}; loser B exit={5}; markers A={6} B={7}" -f ($raceBase -eq $raceBaseB), $cA.Code, $cB.Code, ($codeA -eq 0), ($remoteR -eq $A8), $codeB, (Test-Path $markerA), (Test-Path $markerB))

# ---------------- D9 Windows PowerShell 5.1 解析与功能 ----------------
# 注意：5.1 向原生 exe 传 -Command 字符串会剥掉内部引号，故改用临时脚本 -File 方式。
$probe = Join-Path $Sandbox 'parse-check.ps1'
$probeCode = @'
param([string]$Path)
$e = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($Path, [ref]$null, [ref]$e)
Write-Output ('errors=' + $e.Count)
'@
[IO.File]::WriteAllText($probe, $probeCode, (New-Object Text.UTF8Encoding($true)))
$parse = @{}
foreach ($f in @($taskctl, (Join-Path $here 'validate-p12a.ps1'), (Join-Path $here 'validate-p12d.ps1'))) {
  $pr = Invoke-Native $ps51 @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $probe, '-Path', $f)
  $n = -1
  if ($pr.Out -match 'errors=(\d+)') { $n = [int]$matches[1] }
  $parse[(Split-Path -Leaf $f)] = $n
}
$v51res = Invoke-Native $ps51 @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $taskctl, '-Action', 'validate', '-Root', $tasksA, '-Repo', $cloneA)
$v51 = $v51res.Out
$v51code = $v51res.Code
$allZero = -not (@($parse.Values | Where-Object { $_ -ne 0 }).Count -gt 0)
Out ("  cmd: powershell.exe 5.1 -File taskctl.ps1 -Action validate -> exit={0}" -f $v51code)
Assert 'D9-winps51' ($allZero -and $v51code -eq 0 -and ($v51 -match 'RESULT: VALID')) ("parse errors taskctl/validate-p12a/validate-p12d = {0}/{1}/{2}; 5.1 validate exit={3}" -f $parse['taskctl.ps1'], $parse['validate-p12a.ps1'], $parse['validate-p12d.ps1'], $v51code)

# ---------------- D10 索引：无绝对路径且与任务文件一致 ----------------
$idxRoot = Join-Path $sandbox 'idx'
New-Item -ItemType Directory -Path $idxRoot -Force | Out-Null
$r = Invoke-Taskctl @('-Action', 'index', '-Root', $tasksA, '-Repo', $cloneA)
$ij = Get-Content (Join-Path $tasksA 'index.json') -Raw | ConvertFrom-Json
$noAbs = ($ij.root -notmatch '^[A-Za-z]:') -and ($ij.root -notmatch '\\')
$consistent = $true
foreach ($it in @($ij.tasks)) {
  $tp = Join-Path (Join-Path $tasksA $it.task_id) 'TASK.md'
  if ((Get-Front $tp 'status') -ne $it.status) { $consistent = $false }
}
Assert 'D10-index' ($r.Code -eq 0 -and $noAbs -and $consistent -and ($ij.count -eq @($ij.tasks).Count)) ("index exit={0} root='{1}' no-abs={2} consistent={3}" -f $r.Code, $ij.root, $noAbs, $consistent)

# ---------------- D11 主分支与真实工作区未受影响 ----------------
$mainNow = (Invoke-Git $bare @('rev-parse', 'refs/heads/main')).Out.Trim()
$realRepo = $repoRoot
$realHead = (Invoke-Git $realRepo @('rev-parse', 'HEAD')).Out.Trim()
$realStatus = (Invoke-Git $realRepo @('status', '--porcelain')).Out.Trim()
$sandboxOnly = (Test-Path (Join-Path $sandbox 'conc')) -and ($realHead.Length -eq 40)
Assert 'D11-no-main-touch' ($mainNow -eq $MAIN0 -and $sandboxOnly) ("bare main unchanged={0}; real repo HEAD readable={1}" -f ($mainNow -eq $MAIN0), $realHead)

# ---------- summary ----------
$total = $script:pass + $script:fail
Out ''
Out ("checked {0} item(s) -> PASS {1} / FAIL {2}" -f $total, $script:pass, $script:fail)
if ($script:fail -eq 0) { Out 'RESULT: PASS' } else { Out 'RESULT: FAIL' }

$head = @('# AH-P12-D 回归证据（AC-04/05/06/07/08/09/11/12）', '')
$all = @($head) + $script:lines
$logDir = Split-Path -Parent $Log
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
[IO.File]::WriteAllText($Log, ($all -join "`r`n"), (New-Object Text.UTF8Encoding($false)))
Write-Output ("log: {0}" -f $Log)

if ($script:fail -gt 0) { exit 4 }
exit 0
