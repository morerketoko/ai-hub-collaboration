#requires -Version 5.1
<#
.SYNOPSIS
  AH-P12-A / AH-P12-A-R1 回归：正向 14 项 + 负面（角色/领取人/状态）+ 三 SHA + 并发 + 远端发现。
.DESCRIPTION
  在隔离沙箱（不含个人数据，MOCK-* / mock@example.invalid）里跑模拟任务，覆盖 REVIEW.md 的
  R12-01（角色与 dry-run）、R12-02（artifact/receipt/remote_head 三 SHA）、R12-03（CHECKPOINT 领取
  与双克隆并发、非快进拒推）、R12-04（远端分支发现、依赖批准版本）。
  只写沙箱目录与证据日志，不碰真实任务目录、不推送真实远端。
.PARAMETER Sandbox
  沙箱根目录，默认 F:\AI-Hub\test-workspace\p12a-sandbox。
.PARAMETER Log
  证据日志路径，默认 <repo>/.ai/evidence/p12a-validation.log。
.EXAMPLE
  pwsh validate-p12a.ps1
.NOTES
  Exit: 0 全 PASS / 2 环境错误 / 4 有失败
#>
param(
  [string]$Sandbox = 'F:\AI-Hub\test-workspace\p12a-sandbox',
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
if (-not $Log) { $Log = Join-Path $repoRoot '.ai/evidence/p12a-validation.log' }

function Out([string]$m) { Write-Output $m; $script:lines.Add($m) }
function Assert([string]$name, [bool]$ok, [string]$detail) {
  if ($ok) { $script:pass++; Out ("[{0}] PASS  {1}" -f $name, $detail) }
  else { $script:fail++; Out ("[{0}] FAIL  {1}" -f $name, $detail) }
}
function Invoke-Taskctl([string[]]$argv) {
  # 注意：不能用 -File 传多值参数（PowerShell 5.1 会截断/误绑定，见协议 §13 R5）
  # 参数名必须不带引号，否则会被当成位置参数值。
  # 退出码：脚本内 exit N 经 -Command 会退化成 1，故用 try/catch + __EXIT__ 印记回传真实码。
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
  $shown = ($argv | Where-Object { $_ -notmatch '^-' }) -join ' '
  Out ("  cmd: taskctl {0} -> exit={1}" -f (($argv -join ' ') -replace "'", ''), $code)
  return [pscustomobject]@{ Code = $code; Out = ($raw -join "`n") }
}
function Invoke-Git([string]$p, [string[]]$a) {
  # Windows PowerShell 5.1 会把原生命令写到 stderr 的正常输出（git push/clone 进度）当作
  # NativeCommandError，在 EAP=Stop 下直接终止脚本；这里局部降级，只按退出码判断。
  $eap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $o = & $git -C $p @a 2>&1; $c = $LASTEXITCODE }
  finally { $ErrorActionPreference = $eap }
  return [pscustomobject]@{ Code = $c; Out = (@($o | ForEach-Object { [string]$_ }) -join "`n") }
}
function Invoke-GitRaw([string[]]$a) {
  $eap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $o = & $git @a 2>&1; $c = $LASTEXITCODE }
  finally { $ErrorActionPreference = $eap }
  return [pscustomobject]@{ Code = $c; Out = (@($o | ForEach-Object { [string]$_ }) -join "`n") }
}
function Get-Front([string]$file, [string]$key) {
  if (-not (Test-Path -LiteralPath $file)) { return '' }
  $txt = Get-Content -LiteralPath $file -Encoding UTF8
  foreach ($l in $txt) {
    if ($l -match ('^' + [regex]::Escape($key) + ':\s*(.*)$')) { return $matches[1].Trim().Trim('"') }
  }
  return ''
}
function Get-TreeHash([string]$root) {
  if (-not (Test-Path -LiteralPath $root)) { return 'absent' }
  $parts = @()
  foreach ($f in Get-ChildItem -LiteralPath $root -Recurse -File -Force | Sort-Object FullName) {
    $rel = $f.FullName.Substring($root.Length)
    $parts += ($rel + '|' + $f.Length + '|' + (Get-FileHash $f.FullName -Algorithm SHA256).Hash)
  }
  return ($parts -join ';')
}
function Commit-All([string]$p, [string]$msg) {
  $null = Invoke-Git $p @('add', '-A')
  $c = Invoke-Git $p @('commit', '-q', '-m', $msg)
  if ($c.Code -ne 0) { Out ("  commit failed: {0}" -f $c.Out) }
  return (Invoke-Git $p @('rev-parse', 'HEAD')).Out.Trim()
}
function New-Receipt([string]$path, [string]$id, [string]$artifactSha, [string]$result = 'PASS', [switch]$SelfRef) {
  $lines = @(
    '---',
    ('task_id: ' + $id),
    'status: SUBMITTED',
    ('result: ' + $result),
    'executor: doubao',
    ('artifact_sha: ' + $artifactSha),
    ('branch: task/' + $id),
    'sync:',
    '  local_commit: true',
    '  remote_push: false',
    'workspace_state: clean',
    ('submitted_at: ' + (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
  )
  if ($SelfRef) { $lines += ('receipt_sha: ' + $artifactSha) }
  $lines += @('---', '', ('# {0} 执行回执' -f $id), '', '| 路径 | 动作 | 说明 |', '|---|---|---|', '| .ai/reports/' + $id + '.md | create | 模拟成果 |', '')
  [IO.File]::WriteAllText($path, ($lines -join "`r`n"), (New-Object Text.UTF8Encoding($false)))
}

Out ("# AH-P12-A-R1 回归  {0}" -f (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
Out ("sandbox: {0}" -f $Sandbox)
Out ("taskctl: {0}" -f $taskctl)
Out ''

# ---------- sandbox ----------
if (-not ($Sandbox -match 'p12a-sandbox')) { Write-Output 'ERROR: refusing to clean unexpected sandbox path'; exit 2 }
if (Test-Path -LiteralPath $Sandbox) { Remove-Item -LiteralPath $Sandbox -Recurse -Force }
New-Item -ItemType Directory -Path $Sandbox -Force | Out-Null

$repo = Join-Path $Sandbox 'repo'
New-Item -ItemType Directory -Path $repo -Force | Out-Null
$tasks = Join-Path $repo '.ai/tasks'
New-Item -ItemType Directory -Path $tasks -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $repo 'reports') -Force | Out-Null
Set-Content -LiteralPath (Join-Path $repo '.ai/upload-scope.txt') -Value ".ai/`ndocs/`nreports/" -Encoding UTF8
Set-Content -LiteralPath (Join-Path $repo 'README.md') -Value "# mock repo" -Encoding UTF8
$null = Invoke-Git $repo @('init', '-q', '-b', 'main')
$null = Invoke-Git $repo @('config', 'user.email', 'mock@example.invalid')
$null = Invoke-Git $repo @('config', 'user.name', 'mock')
$BASE = Commit-All $repo 'mock baseline'
Out ("baseline: {0}" -f $BASE)

# ---------------- T1 create ----------------
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-001', '-Objective', '模拟任务：验证任务包落盘', '-BaseCommit', $BASE,
  '-Issuer', 'chatgpt', '-Executor', 'doubao', '-AllowedScope', '.ai/', '-ForbiddenScope', 'E:\ob',
  '-Acceptance', "@('AC-1 任务可按 ID 找到','AC-2 回执可关联 SHA')", '-Deliverables', '.ai/reports/MOCK-001.md', '-Root', $tasks, '-Repo', $repo)
$p1 = Join-Path $tasks 'MOCK-001/TASK.md'
Assert 'T1-create' ($r.Code -eq 0 -and (Test-Path $p1) -and ((Get-Front $p1 'status') -eq 'PENDING')) ("exit={0} status={1}" -f $r.Code, (Get-Front $p1 'status'))

# ---------------- T2 lookup ----------------
$r = Invoke-Taskctl @('-Action', 'show', '-TaskId', 'MOCK-001', '-Root', $tasks, '-Repo', $repo)
$j = $null; try { $j = $r.Out | ConvertFrom-Json } catch { }
Assert 'T2-lookup' ($r.Code -eq 0 -and $j -and $j.task_id -eq 'MOCK-001' -and $j.base_commit -and @($j.allowed_scope) -contains '.ai/' -and @($j.acceptance).Count -eq 2) ("show exit={0}" -f $r.Code)

# ---------------- T3 claim ----------------
$r = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-001', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
Assert 'T3-claim' ($r.Code -eq 0 -and (Get-Front $p1 'status') -eq 'CLAIMED' -and (Get-Front $p1 'claimed_by') -eq 'doubao') ("exit={0} status={1} claimed_by={2}" -f $r.Code, (Get-Front $p1 'status'), (Get-Front $p1 'claimed_by'))

# ---------------- T4 double claim ----------------
$before = (Get-FileHash $p1 -Algorithm SHA256).Hash
$r = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-001', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
$after = (Get-FileHash $p1 -Algorithm SHA256).Hash
Assert 'T4-double-claim' ($r.Code -eq 3 -and $before -eq $after) ("second executor exit={0}, file untouched={1}" -f $r.Code, ($before -eq $after))

# ---------------- T5 dependency not accepted ----------------
$null = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-002', '-Objective', '模拟任务：依赖 MOCK-001', '-BaseCommit', $BASE,
  '-Executor', 'dsh', '-AllowedScope', '.ai/', '-DependsOn', 'MOCK-001', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-002', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
$r2 = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-002', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
Assert 'T5-dep-not-accepted' ($r2.Code -eq 3 -and $r2.Out -match 'BLOCKED-BY-DEP') ("start before dep accepted exit={0}" -f $r2.Code)

# ---------------- T6 start ----------------
$r = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-001', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
Assert 'T6-start' ($r.Code -eq 0 -and (Get-Front $p1 'status') -eq 'RUNNING') ("exit={0} status={1}" -f $r.Code, (Get-Front $p1 'status'))

# ---------------- T7 submit without receipt ----------------
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-ArtifactSha', 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa', '-Root', $tasks, '-Repo', $repo)
Assert 'T7-receipt-required' ($r.Code -eq 2 -and (Get-Front $p1 'status') -eq 'RUNNING') ("submit w/o RECEIPT exit={0}, status still {1}" -f $r.Code, (Get-Front $p1 'status'))

# ---------------- T8 forged artifact sha ----------------
Set-Content -LiteralPath (Join-Path $repo 'reports/MOCK-001.md') -Value '# mock deliverable' -Encoding UTF8
$ART = Commit-All $repo 'mock deliverable for MOCK-001'
New-Receipt (Join-Path $tasks 'MOCK-001/RECEIPT.md') 'MOCK-001' $ART
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-ArtifactSha', 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb', '-Root', $tasks, '-Repo', $repo)
Assert 'T8-forged-sha' ($r.Code -eq 4 -and $r.Out -match 'E_SHA_MISSING' -and (Get-Front $p1 'status') -eq 'RUNNING') ("forged sha exit={0}, status={1}" -f $r.Code, (Get-Front $p1 'status'))

# ---------------- T9 non-ancestor artifact ----------------
$sideTree = (Invoke-Git $repo @('rev-parse', ($BASE + '^{tree}'))).Out.Trim()
$sideRaw = & $git -C $repo commit-tree $sideTree -p $BASE -m 'side commit (not ancestor of main)' 2>&1
$SIDE = (@($sideRaw | ForEach-Object { [string]$_ })[0]).Trim()
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-ArtifactSha', $SIDE, '-Root', $tasks, '-Repo', $repo)
Assert 'T9-non-ancestor' ($r.Code -eq 4 -and $r.Out -match 'E_NOT_ANCESTOR' -and (Get-Front $p1 'status') -eq 'RUNNING') ("non-ancestor exit={0}" -f $r.Code)

# ---------------- T10 receipt field mismatch ----------------
New-Receipt (Join-Path $tasks 'MOCK-001/RECEIPT.md') 'MOCK-001' $SIDE
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-ArtifactSha', $ART, '-Root', $tasks, '-Repo', $repo)
Assert 'T10-receipt-field' ($r.Code -eq 4 -and $r.Out -match 'E_RECEIPT_FIELD') ("receipt artifact mismatch exit={0}" -f $r.Code)

# ---------------- T11 receipt self reference ----------------
New-Receipt (Join-Path $tasks 'MOCK-001/RECEIPT.md') 'MOCK-001' $ART -SelfRef
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-ArtifactSha', $ART, '-Root', $tasks, '-Repo', $repo)
Assert 'T11-self-ref' ($r.Code -eq 4 -and $r.Out -match 'E_SELF_REF') ("receipt_sha inside RECEIPT.md exit={0}" -f $r.Code)

# ---------------- T12 submit with three SHAs ----------------
New-Receipt (Join-Path $tasks 'MOCK-001/RECEIPT.md') 'MOCK-001' $ART
$RC1 = Commit-All $repo 'mock receipt commit 1'
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-ArtifactSha', $ART, '-ReceiptSha', $RC1, '-RemoteHeadSha', $RC1, '-Root', $tasks, '-Repo', $repo)
$okT12 = ($r.Code -eq 0 -and (Get-Front $p1 'status') -eq 'SUBMITTED' -and (Get-Front $p1 'artifact_sha') -eq $ART -and (Get-Front $p1 'receipt_sha') -eq $RC1 -and (Get-Front $p1 'head_sha') -eq $ART)
Assert 'T12-submit-3sha' $okT12 ("exit={0} status={1} artifact={2} receipt={3} head_sha-alias={4}" -f $r.Code, (Get-Front $p1 'status'), (Get-Front $p1 'artifact_sha').Substring(0, 8), (Get-Front $p1 'receipt_sha').Substring(0, 8), (Get-Front $p1 'head_sha').Substring(0, 8))

# ---------------- T13 validate clean ----------------
$r = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks, '-Repo', $repo)
Assert 'T13-validate-clean' ($r.Code -eq 0 -and $r.Out -match 'RESULT: VALID') ("validate exit={0}" -f $r.Code)

# ---------------- T14 tampered artifact in TASK ----------------
$txt = Get-Content -LiteralPath $p1 -Raw
$null = Invoke-Git $repo @('add', '-A'); $null = Invoke-Git $repo @('commit', '-q', '-m', 'mock task SUBMITTED')
[IO.File]::WriteAllText($p1, ($txt -replace ('artifact_sha: ' + $ART), ('artifact_sha: ' + ('c' * 40))), (New-Object Text.UTF8Encoding($false)))
$r = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks, '-Repo', $repo)
[IO.File]::WriteAllText($p1, $txt, (New-Object Text.UTF8Encoding($false)))
Assert 'T14-tampered-task-sha' ($r.Code -eq 4 -and $r.Out -match 'not present in repo') ("tampered artifact_sha exit={0}" -f $r.Code)

# ---------------- T15 multiple receipt commits (receipt_sha not tip) ----------------
Add-Content -LiteralPath (Join-Path $tasks 'MOCK-001/RECEIPT.md') -Value '' -Encoding UTF8
$RC2 = Commit-All $repo 'mock receipt commit 2 (tip)'
$r = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks, '-Repo', $repo)
$staleNotTip = ($r.Code -eq 4 -and $r.Out -match 'stale RECEIPT.md blob')
$txt = Get-Content -LiteralPath $p1 -Raw
[IO.File]::WriteAllText($p1, ($txt -replace ('receipt_sha: ' + $RC1), ('receipt_sha: ' + $RC2)), (New-Object Text.UTF8Encoding($false)))
$r2 = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks, '-Repo', $repo)
[IO.File]::WriteAllText($p1, $txt, (New-Object Text.UTF8Encoding($false)))
Assert 'T15-receipt-tip' ($staleNotTip -and $r2.Code -eq 0) ("stale receipt_sha exit={0}; tip receipt_sha exit={1}" -f $r.Code, $r2.Code)

# ---------------- T16 review by wrong issuer ----------------
$rpath = Join-Path $tasks 'MOCK-001/REVIEW.md'
$r = Invoke-Taskctl @('-Action', 'review', '-TaskId', 'MOCK-001', '-Verdict', 'CHANGES_REQUESTED', '-Issuer', 'dsh', '-Note', '越权审查', '-Root', $tasks, '-Repo', $repo)
Assert 'T16-role-issuer' ($r.Code -eq 3 -and $r.Out -match 'E_ROLE' -and -not (Test-Path $rpath)) ("wrong issuer exit={0}, REVIEW.md absent={1}" -f $r.Code, (-not (Test-Path $rpath)))

# ---------------- T17 changes request (correct issuer) ----------------
$r = Invoke-Taskctl @('-Action', 'changes', '-TaskId', 'MOCK-001', '-Issuer', 'chatgpt', '-Note', '补齐并发证据', '-Root', $tasks, '-Repo', $repo)
Assert 'T17-changes' ($r.Code -eq 0 -and (Test-Path $rpath) -and (Get-Front $p1 'status') -eq 'CHANGES_REQUESTED') ("exit={0} status={1}" -f $r.Code, (Get-Front $p1 'status'))

# ---------------- T18 start by wrong claimer ----------------
$r = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-001', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
Assert 'T18-role-claimer' ($r.Code -eq 3 -and $r.Out -match 'E_ROLE') ("non-assigned executor start exit={0}" -f $r.Code)

# ---------------- T19 rework -> resubmit -> accept ----------------
$null = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-001', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-001', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-ArtifactSha', $ART, '-ReceiptSha', $RC2, '-Root', $tasks, '-Repo', $repo)
$r2 = Invoke-Taskctl @('-Action', 'accept', '-TaskId', 'MOCK-001', '-Issuer', 'chatgpt', '-Note', '通过', '-Root', $tasks, '-Repo', $repo)
$r3 = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks, '-Repo', $repo)
$null = Commit-All $repo 'mock task ACCEPTED (committed baseline for dep checks)'
Assert 'T19-rework-accept' ($r.Code -eq 0 -and $r2.Code -eq 0 -and (Get-Front $p1 'status') -eq 'ACCEPTED' -and $r3.Code -eq 0) ("resubmit={0} accept={1} status={2} validate={3}" -f $r.Code, $r2.Code, (Get-Front $p1 'status'), $r3.Code)

# ---------------- T20 accept by executor role ----------------
$p2 = Join-Path $tasks 'MOCK-002/TASK.md'
$r = Invoke-Taskctl @('-Action', 'accept', '-TaskId', 'MOCK-002', '-Issuer', 'dsh', '-Note', '执行端自批', '-Root', $tasks, '-Repo', $repo)
Assert 'T20-accept-role' ($r.Code -eq 3 -and $r.Out -match 'E_ROLE') ("executor trying accept exit={0}" -f $r.Code)

# ---------------- T21 illegal state (accept while RUNNING) ----------------
$r = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-002', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
$r2 = Invoke-Taskctl @('-Action', 'accept', '-TaskId', 'MOCK-002', '-Issuer', 'chatgpt', '-Note', '状态不对', '-Root', $tasks, '-Repo', $repo)
Assert 'T21-illegal-state' ($r.Code -eq 0 -and $r2.Code -eq 3 -and $r2.Out -match 'E_STATE') ("start={0} accept-on-RUNNING exit={1}" -f $r.Code, $r2.Code)

# ---------------- T22 dependency dirty (approved version only) ----------------
$null = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-006', '-Objective', '模拟任务：依赖批准版本', '-BaseCommit', $BASE,
  '-Executor', 'dsh', '-AllowedScope', '.ai/', '-DependsOn', 'MOCK-001', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-006', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
Add-Content -LiteralPath $p1 -Value '' -Encoding UTF8
$r = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-006', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Git $repo @('checkout', '--', '.ai/tasks/MOCK-001/TASK.md')
$r2 = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-006', '-Executor', 'dsh', '-Root', $tasks, '-Repo', $repo)
Assert 'T22-dep-dirty' ($r.Code -eq 3 -and $r.Out -match 'E_DEP_DIRTY' -and $r2.Code -eq 0) ("dirty dep exit={0} (E_DEP_DIRTY); clean dep start exit={1}" -f $r.Code, $r2.Code)

# ---------------- T23 dry-run: no write at all ----------------
$null = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-004', '-Objective', '模拟任务：dry-run 与审查', '-BaseCommit', $BASE, '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-004', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-004', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
New-Receipt (Join-Path $tasks 'MOCK-004/RECEIPT.md') 'MOCK-004' $ART
$null = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-004', '-Result', 'PASS', '-ArtifactSha', $ART, '-Root', $tasks, '-Repo', $repo)
New-Receipt (Join-Path $tasks 'MOCK-006/RECEIPT.md') 'MOCK-006' $ART
$null = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-007', '-Objective', '模拟任务：dry-run 提交', '-BaseCommit', $BASE, '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-007', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-007', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
New-Receipt (Join-Path $tasks 'MOCK-007/RECEIPT.md') 'MOCK-007' $ART
$null = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-005', '-Objective', '模拟任务：dry-run 领取', '-BaseCommit', $BASE, '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$null = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-005', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo)
$hBefore = Get-TreeHash $tasks
$hHeadBefore = (Invoke-Git $repo @('rev-parse', 'HEAD')).Out.Trim()
$dry = @(
  @('-Action', 'new', '-TaskId', 'MOCK-DRY', '-Objective', 'dry', '-BaseCommit', $BASE, '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'claim', '-TaskId', 'MOCK-005', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'start', '-TaskId', 'MOCK-005', '-Executor', 'doubao', '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'submit', '-TaskId', 'MOCK-007', '-Result', 'PASS', '-ArtifactSha', $ART, '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'review', '-TaskId', 'MOCK-004', '-Verdict', 'ACCEPTED', '-Issuer', 'chatgpt', '-Note', 'dry', '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'accept', '-TaskId', 'MOCK-004', '-Issuer', 'chatgpt', '-Note', 'dry', '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'changes', '-TaskId', 'MOCK-004', '-Issuer', 'chatgpt', '-Note', 'dry', '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'block', '-TaskId', 'MOCK-005', '-Executor', 'doubao', '-Note', 'dry', '-Root', $tasks, '-Repo', $repo, '-DryRun'),
  @('-Action', 'index', '-Root', $tasks, '-Repo', $repo, '-DryRun')
)
$dryCodes = @()
foreach ($d in $dry) { $dryCodes += (Invoke-Taskctl $d).Code }
$hAfter = Get-TreeHash $tasks
$hHeadAfter = (Invoke-Git $repo @('rev-parse', 'HEAD')).Out.Trim()
$okT23 = (-not (@($dryCodes | Where-Object { $_ -ne 0 }).Count -gt 0)) -and ($hBefore -eq $hAfter) -and ($hHeadBefore -eq $hHeadAfter) -and -not (Test-Path (Join-Path $tasks 'MOCK-DRY'))
Assert 'T23-dry-run' $okT23 ("codes=[{0}] all-zero={1}; tree unchanged={2}; HEAD unchanged={3}" -f ($dryCodes -join ','), (-not (@($dryCodes | Where-Object { $_ -ne 0 }).Count -gt 0)), ($hBefore -eq $hAfter), ($hHeadBefore -eq $hHeadAfter))

# ---------------- T24 CHECKPOINT claim needs sync ----------------
$conc = Join-Path $Sandbox 'conc'
New-Item -ItemType Directory -Path $conc -Force | Out-Null
$seed = Join-Path $conc 'seed'
$bare = Join-Path $conc 'remote.git'
New-Item -ItemType Directory -Path (Join-Path $seed '.ai/tasks') -Force | Out-Null
Set-Content -LiteralPath (Join-Path $seed '.ai/upload-scope.txt') -Value ".ai/" -Encoding UTF8
Set-Content -LiteralPath (Join-Path $seed 'README.md') -Value '# conc seed' -Encoding UTF8
$null = Invoke-Git $seed @('init', '-q', '-b', 'main')
$null = Invoke-Git $seed @('config', 'user.email', 'mock@example.invalid')
$null = Invoke-Git $seed @('config', 'user.name', 'mock')
$null = Commit-All $seed 'seed baseline'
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
}
$tasksA = Join-Path $cloneA '.ai/tasks'
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-C1', '-Objective', '模拟并发任务', '-BaseCommit', $BASE, '-Issuer', 'chatgpt', '-Executor', 'any', '-SyncMode', 'CHECKPOINT', '-Root', $tasksA, '-Repo', $cloneA)
$cA = Commit-All $cloneA 'task MOCK-C1 (checkpoint)'
$null = Invoke-Git $cloneA @('push', '-q', '-u', 'origin', 'HEAD:refs/heads/task/MOCK-C1')
$r2 = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-C1', '-Executor', 'doubao', '-Root', $tasksA, '-Repo', $cloneA)
$r3 = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-C1', '-Executor', 'doubao', '-SyncVerified', '-Root', $tasksA, '-Repo', $cloneA)
$cA2 = Commit-All $cloneA 'claim MOCK-C1'
$null = Invoke-Git $cloneA @('push', '-q', 'origin', 'HEAD:refs/heads/task/MOCK-C1')
Assert 'T24-checkpoint-claim' ($r.Code -eq 0 -and $r2.Code -eq 3 -and $r2.Out -match 'E_SYNC_REQUIRED' -and $r3.Code -eq 0 -and (Get-Front (Join-Path $tasksA 'MOCK-C1/TASK.md') 'claimed_by') -eq 'doubao') ("new={0} claim-no-sync={1} claim-synced={2}" -f $r.Code, $r2.Code, $r3.Code)

# ---------------- T25 two clones: stale claim refused ----------------
$tasksB = Join-Path $cloneB '.ai/tasks'
$null = Invoke-Git $cloneB @('fetch', '-q', 'origin')
$null = Invoke-Git $cloneB @('checkout', '-q', '-B', 'task/MOCK-C1', $cA)
$rStale = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-C1', '-Executor', 'dsh', '-SyncVerified', '-Root', $tasksB, '-Repo', $cloneB)
$rNoFlag = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-C1', '-Executor', 'dsh', '-Root', $tasksB, '-Repo', $cloneB)
$null = Invoke-Git $cloneB @('reset', '-q', '--hard', 'origin/task/MOCK-C1')
$rSynced = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-C1', '-Executor', 'dsh', '-SyncVerified', '-Root', $tasksB, '-Repo', $cloneB)
Assert 'T25-concurrent-claim' ($rStale.Code -eq 3 -and $rStale.Out -match 'E_SYNC_STALE' -and $rNoFlag.Code -eq 3 -and $rSynced.Code -eq 3 -and $rSynced.Out -match 'E_STATE') ("stale-HEAD claim={0} (E_SYNC_STALE); no-flag claim={1} (E_SYNC_REQUIRED); synced claim={2} (already claimed)" -f $rStale.Code, $rNoFlag.Code, $rSynced.Code)

# ---------------- T26 non-fast-forward push refused ----------------
Set-Content -LiteralPath (Join-Path $cloneB '.ai/notes-b.md') -Value '# B work' -Encoding UTF8
$null = Commit-All $cloneB 'B local commit'
Set-Content -LiteralPath (Join-Path $cloneA '.ai/notes-a.md') -Value '# A work' -Encoding UTF8
$null = Commit-All $cloneA 'A local commit'
$null = Invoke-Git $cloneA @('push', '-q', 'origin', 'HEAD:refs/heads/task/MOCK-C1')
$remoteShaBefore = (& $git -C $bare rev-parse 'refs/heads/task/MOCK-C1' 2>&1 | ForEach-Object { [string]$_ }).Trim()
$pushOut = & pwsh -NoProfile -File $checkpoint -Repo $cloneB -WhitelistFile '.ai/upload-scope.txt' -TaskId 'MOCK-C1' -Branch 'task/MOCK-C1' -Push -AllowPush -Remote origin -AuthorizedRepoUrl $bare 2>&1
$pushCode = $LASTEXITCODE
$remoteShaAfter = (& $git -C $bare rev-parse 'refs/heads/task/MOCK-C1' 2>&1 | ForEach-Object { [string]$_ }).Trim()
Out ("  cmd: checkpoint-sync -Push (cloneB, non-ff) -> exit={0}" -f $pushCode)
Assert 'T26-non-ff' ($pushCode -ne 0 -and $remoteShaBefore -eq $remoteShaAfter) ("push exit={0}; remote head unchanged={1} (no force)" -f $pushCode, ($remoteShaBefore -eq $remoteShaAfter))

# ---------------- T27 remote task discovery ----------------
$r = Invoke-Taskctl @('-Action', 'remote', '-Remote', 'origin', '-Repo', $cloneB)
$json = $null; try { $json = $r.Out | ConvertFrom-Json } catch { }
$found = $json -and (@($json.tasks | Where-Object { $_.task_id -eq 'MOCK-C1' }).Count -eq 1)
$r2 = Invoke-Taskctl @('-Action', 'remote', '-Remote', 'origin', '-TaskId', 'MOCK-C1', '-Repo', $cloneB)
$r3 = Invoke-Taskctl @('-Action', 'remote', '-Remote', 'origin', '-TaskId', 'MOCK-ZZZ', '-Repo', $cloneB)
Assert 'T27-remote-discover' ($r.Code -eq 0 -and $found -and $r2.Code -eq 0 -and $r3.Code -eq 2) ("list exit={0} found={1}; by-id FOUND exit={2}; unknown exit={3}" -f $r.Code, $found, $r2.Code, $r3.Code)

# ---------------- T28 index: no absolute paths, status consistent ----------------
$r = Invoke-Taskctl @('-Action', 'index', '-Root', $tasks, '-Repo', $repo)
$idxPath = Join-Path $tasks 'index.json'
$ij = Get-Content $idxPath -Raw | ConvertFrom-Json
$noAbs = ($ij.root -notmatch '^[A-Za-z]:') -and ($ij.root -notmatch '\\')
$consistent = $true
foreach ($it in @($ij.tasks)) {
  $tp = Join-Path (Join-Path $tasks $it.task_id) 'TASK.md'
  if ((Get-Front $tp 'status') -ne $it.status) { $consistent = $false }
}
$sumOk = ($ij.count -eq @($ij.tasks).Count)
Assert 'T28-index' ($r.Code -eq 0 -and $noAbs -and $consistent -and $sumOk) ("index exit={0} root='{1}' no-abs={2} status-consistent={3}" -f $r.Code, $ij.root, $noAbs, $consistent)

# ---------------- T29 legacy v1.0 task tolerated ----------------
$legacyDir = Join-Path $tasks 'AH-P11-01'
New-Item -ItemType Directory -Path $legacyDir -Force | Out-Null
$legacy = @('---', 'task_id: AH-P11-01', 'issuer: chatgpt', 'executor: doubao', 'objective: 旧版任务包（v1.0 风格）', 'status: ACCEPTED', 'result: PASS', '---', '', '# AH-P11-01（旧版）', '') -join "`r`n"
[IO.File]::WriteAllText((Join-Path $legacyDir 'TASK.md'), $legacy, (New-Object Text.UTF8Encoding($false)))
$r = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks, '-Repo', $repo)
Assert 'T29-legacy' ($r.Code -eq 0 -and $r.Out -match 'WARN' -and $r.Out -match 'RESULT: VALID') ("v1.0 task validate exit={0}" -f $r.Code)

# ---------------- T30 checkpoint-sync whatif untouched ----------------
$idxFile = Join-Path $repo '.git/index'
$ih0 = if (Test-Path $idxFile) { (Get-FileHash $idxFile -Algorithm SHA256).Hash } else { 'absent' }
$head0 = (Invoke-Git $repo @('rev-parse', 'HEAD')).Out.Trim()
$wOut = & pwsh -NoProfile -File $checkpoint -Repo $repo -WhitelistFile '.ai/upload-scope.txt' -Stage -WhatIfOnly 2>&1
$wCode = $LASTEXITCODE
$ih1 = if (Test-Path $idxFile) { (Get-FileHash $idxFile -Algorithm SHA256).Hash } else { 'absent' }
$head1 = (Invoke-Git $repo @('rev-parse', 'HEAD')).Out.Trim()
Out ("  cmd: checkpoint-sync -Stage -WhatIfOnly -> exit={0}" -f $wCode)
Assert 'T30-whatif' ($wCode -eq 0 -and $ih0 -eq $ih1 -and $head0 -eq $head1) ("exit={0}; index untouched={1}; HEAD untouched={2}" -f $wCode, ($ih0 -eq $ih1), ($head0 -eq $head1))

# ---------------- T31 main branch / other files untouched ----------------
$headNow = (Invoke-Git $repo @('rev-parse', 'HEAD')).Out.Trim()
$st = Invoke-Git $repo @('status', '--porcelain')
$onlyTasks = -not (@($st.Out -split "`n" | Where-Object { $_.Trim() -and ($_ -notmatch '\.ai/tasks') }).Count -gt 0)
Assert 'T31-no-main-touch' ($headNow -eq $head1 -and $onlyTasks) ("HEAD unchanged={0}; worktree delta only under .ai/tasks={1}" -f ($headNow -eq $head1), $onlyTasks)

# ---------- summary ----------
$total = $script:pass + $script:fail
Out ''
Out ("checked {0} item(s) -> PASS {1} / FAIL {2}" -f $total, $script:pass, $script:fail)
if ($script:fail -eq 0) { Out 'RESULT: PASS' } else { Out 'RESULT: FAIL' }

$head = @('# AH-P12-A / R1 回归证据（EXECUTION_PROTOCOL v1.2 §7、REVIEW.md R12-01..R12-04）', '')
$all = @($head) + $script:lines
$logDir = Split-Path -Parent $Log
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
[IO.File]::WriteAllText($Log, ($all -join "`r`n"), (New-Object Text.UTF8Encoding($false)))
Write-Output ("log: {0}" -f $Log)

if ($script:fail -gt 0) { exit 4 }
exit 0
