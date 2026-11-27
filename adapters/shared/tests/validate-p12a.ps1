#requires -Version 5.1
<#
.SYNOPSIS
  AH-P12-A 最小验证：任务协作面 11 项能力（EXECUTION_PROTOCOL v1.1 §7 要求）。
.DESCRIPTION
  在隔离沙箱里跑模拟任务（不含个人数据），断言任务查找、状态、依赖、冲突、回执、SHA 关联、
  待修改识别、同步权限不足时保持本地、不改主分支/他端工作区、旧任务与既有 Skill 兼容。
  只写沙箱目录与证据日志，不碰真实任务目录、不联网、不推送。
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

$ErrorActionPreference = 'Stop'
$script:lines = New-Object System.Collections.Generic.List[string]
$script:pass = 0
$script:fail = 0

$here = Split-Path -Parent $PSCommandPath
$repo = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $here))
$taskctl = Join-Path (Split-Path -Parent $here) 'taskctl.ps1'
$checkpoint = Join-Path $repo 'adapters/doubao/checkpoint-sync.ps1'
$git = 'E:\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }
if (-not $Log) { $Log = Join-Path $repo '.ai/evidence/p12a-validation.log' }

function Out([string]$m) { Write-Output $m; $script:lines.Add($m) }
function Assert([string]$name, [bool]$ok, [string]$detail) {
  if ($ok) { $script:pass++; Out ("[{0}] PASS  {1}" -f $name, $detail) }
  else { $script:fail++; Out ("[{0}] FAIL  {1}" -f $name, $detail) }
}
function Invoke-Taskctl([string[]]$argv) {
  # 注意：不能用 -File 传多值参数（PowerShell 5.1 会截断/误绑定，见协议 §13 R5）
  # 参数名必须不带引号，否则会被当成位置参数值（"-Action" 被绑到 $Action 上）。
  # 退出码：脚本内 exit N 经 -Command 会退化成 1，故用 try/catch + __EXIT__ 印记回传真实码。
  $parts = foreach ($a in $argv) {
    $s = [string]$a
    if ($s -match '^-[A-Za-z]') { $s }
    elseif ($s -match '^@\(') { $s }   # 已构造好的数组字面量，原样求值
    else { "'" + ($s -replace "'", "''") + "'" }
  }
  $cmd = "try { & '" + ($taskctl -replace "'", "''") + "' " + ($parts -join ' ') + " } catch { Write-Output ('EXC: ' + `$_.Exception.Message) }; Write-Output ('__EXIT__' + `$global:LASTEXITCODE)"
  $raw = @(& pwsh -NoProfile -Command $cmd 2>&1 | ForEach-Object { [string]$_ })
  $code = -1
  if ($raw.Count -gt 0 -and $raw[$raw.Count - 1] -match '^__EXIT__(-?\d+)$') {
    $code = [int]$matches[1]
    if ($raw.Count -eq 1) { $raw = @() } else { $raw = @($raw[0..($raw.Count - 2)]) }
  }
  return [pscustomobject]@{ Code = $code; Out = ($raw -join "`n") }
}
function Invoke-Git([string]$repoPath, [string[]]$argv) {
  $out = & $git -C $repoPath @argv 2>&1
  return [pscustomobject]@{ Code = $LASTEXITCODE; Out = (@($out | ForEach-Object { [string]$_ }) -join "`n") }
}
function Get-Front([string]$file, [string]$key) {
  if (-not (Test-Path -LiteralPath $file)) { return '' }
  $txt = Get-Content -LiteralPath $file -Encoding UTF8
  foreach ($l in $txt) {
    if ($l -match ('^' + [regex]::Escape($key) + ':\s*(.*)$')) { return $matches[1].Trim().Trim('"') }
  }
  return ''
}

Out ("# AH-P12-A 最小验证  {0}" -f (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
Out ("sandbox: {0}" -f $Sandbox)
Out ("taskctl: {0}" -f $taskctl)
Out ''

# ---------- sandbox ----------
if (-not ($Sandbox -match 'p12a-sandbox')) { Write-Output 'ERROR: refusing to clean unexpected sandbox path'; exit 2 }
if (Test-Path -LiteralPath $Sandbox) { Remove-Item -LiteralPath $Sandbox -Recurse -Force }
New-Item -ItemType Directory -Path $Sandbox -Force | Out-Null
$tasks = Join-Path $Sandbox '.ai/tasks'
New-Item -ItemType Directory -Path $tasks -Force | Out-Null

$BASE = '0c803610e3194ab359fa7877750206950064fba0'

# ---------------- T1 create ----------------
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-001', '-Objective', '模拟任务：验证任务包落盘', '-BaseCommit', $BASE,
  '-Issuer', 'chatgpt', '-Executor', 'doubao', '-AllowedScope', '.ai/', '-ForbiddenScope', 'E:\ob',
  '-Acceptance', "@('AC-1 任务可按 ID 找到','AC-2 回执可关联 SHA')", '-Deliverables', '.ai/reports/MOCK-001.md', '-Root', $tasks)
$p1 = Join-Path $tasks 'MOCK-001/TASK.md'
Assert 'T1' ($r.Code -eq 0 -and (Test-Path $p1) -and ((Get-Front $p1 'status') -eq 'PENDING')) ("create exit={0} status={1}" -f $r.Code, (Get-Front $p1 'status'))

# ---------------- T2 lookup ----------------
$r = Invoke-Taskctl @('-Action', 'show', '-TaskId', 'MOCK-001', '-Root', $tasks)
$j = $null
try { $j = $r.Out | ConvertFrom-Json } catch { }
$okT2 = ($r.Code -eq 0 -and $j -and $j.task_id -eq 'MOCK-001' -and $j.base_commit -and @($j.allowed_scope) -contains '.ai/' -and @($j.acceptance).Count -eq 2)
Assert 'T2' $okT2 ("show exit={0} fields: id/base/scope/acceptance" -f $r.Code)

# ---------------- T3 claim ----------------
$r = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-001', '-Executor', 'doubao', '-Root', $tasks)
$okT3 = ($r.Code -eq 0 -and (Get-Front $p1 'status') -eq 'CLAIMED' -and (Get-Front $p1 'claimed_by') -eq 'doubao')
Assert 'T3' $okT3 ("claim exit={0} status={1} claimed_by={2}" -f $r.Code, (Get-Front $p1 'status'), (Get-Front $p1 'claimed_by'))

# ---------------- T4 conflict ----------------
$before = (Get-FileHash $p1 -Algorithm SHA256).Hash
$r = Invoke-Taskctl @('-Action', 'claim', '-TaskId', 'MOCK-001', '-Executor', 'dsh', '-Root', $tasks)
$after = (Get-FileHash $p1 -Algorithm SHA256).Hash
Assert 'T4' ($r.Code -eq 3 -and $before -eq $after) ("second executor refused exit={0}, file untouched={1}" -f $r.Code, ($before -eq $after))

# ---------------- T5 dependency ----------------
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-002', '-Objective', '模拟任务：依赖 MOCK-001', '-BaseCommit', $BASE,
  '-Executor', 'dsh', '-AllowedScope', '.ai/', '-DependsOn', 'MOCK-001', '-Root', $tasks)
$r2 = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-002', '-Executor', 'dsh', '-Root', $tasks)
$blockedByDep = ($r2.Code -eq 3 -and $r2.Out -match 'BLOCKED-BY-DEP')
Assert 'T5a' ($r.Code -eq 0 -and $blockedByDep) ("start before dep accepted -> exit={0}" -f $r2.Code)

# ---------------- T6 start ----------------
$r = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-001', '-Executor', 'doubao', '-Root', $tasks)
Assert 'T6' ($r.Code -eq 0 -and (Get-Front $p1 'status') -eq 'RUNNING') ("start exit={0} status={1}" -f $r.Code, (Get-Front $p1 'status'))

# ---------------- T7 submit (receipt required) ----------------
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-HeadSha', 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa', '-Root', $tasks)
$noReceipt = ($r.Code -eq 2)
$receipt = Join-Path $tasks 'MOCK-001/RECEIPT.md'
$receiptText = @(
  '---',
  'task_id: MOCK-001',
  'status: SUBMITTED',
  'result: PASS',
  ('base_sha: ' + $BASE),
  'head_sha: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  'branch: task/MOCK-001',
  'executor: doubao',
  ('submitted_at: ' + (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')),
  'sync:',
  '  local_commit: true',
  '  remote_push: false',
  'workspace_state: clean',
  '---',
  '',
  '# MOCK-001 执行回执',
  '',
  '| 路径 | 动作 | 说明 |',
  '|---|---|---|',
  '| .ai/reports/MOCK-001.md | create | 模拟成果 |',
  ''
) -join "`r`n"
[IO.File]::WriteAllText($receipt, $receiptText, (New-Object Text.UTF8Encoding($false)))
$r = Invoke-Taskctl @('-Action', 'submit', '-TaskId', 'MOCK-001', '-Result', 'PASS', '-HeadSha', 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa', '-Root', $tasks)
$okT7 = ($noReceipt -and $r.Code -eq 0 -and (Get-Front $p1 'status') -eq 'SUBMITTED' -and (Get-Front $p1 'result') -eq 'PASS')
Assert 'T7' $okT7 ("receipt-missing exit=2={0}; submit exit={1} status={2} result={3}" -f $noReceipt, $r.Code, (Get-Front $p1 'status'), (Get-Front $p1 'result'))

# ---------------- T8 sha linkage + validate ----------------
$v1 = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks)
$bad = $receiptText -replace 'head_sha: a{40}', 'head_sha: bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'
[IO.File]::WriteAllText($receipt, $bad, (New-Object Text.UTF8Encoding($false)))
$v2 = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks)
[IO.File]::WriteAllText($receipt, $receiptText, (New-Object Text.UTF8Encoding($false)))
$okT8 = ($v1.Code -eq 0 -and $v2.Code -eq 4 -and $v2.Out -match 'head_sha')
Assert 'T8' $okT8 ("validate clean exit={0}; tampered receipt exit={1} (mismatch detected)" -f $v1.Code, $v2.Code)

# ---------------- T9 changes requested -> rework ----------------
$r = Invoke-Taskctl @('-Action', 'review', '-TaskId', 'MOCK-001', '-Verdict', 'CHANGES_REQUESTED', '-Issuer', 'chatgpt', '-Note', '补齐证据', '-Root', $tasks)
$rv = Join-Path $tasks 'MOCK-001/REVIEW.md'
$r2 = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'MOCK-001', '-Executor', 'doubao', '-Root', $tasks)
$okT9 = ($r.Code -eq 0 -and (Test-Path $rv) -and $r2.Code -eq 0 -and (Get-Front $p1 'status') -eq 'RUNNING')
Assert 'T9' $okT9 ("changes exit={0}, review.md={1}, rework exit={2}, status={3}" -f $r.Code, (Test-Path $rv), $r2.Code, (Get-Front $p1 'status'))

# ---------------- T10 sync permission insufficient ----------------
$grepo = Join-Path $Sandbox 'gitrepo'
New-Item -ItemType Directory -Path $grepo -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $grepo '.ai') -Force | Out-Null
Set-Content -LiteralPath (Join-Path $grepo '.ai/upload-scope.txt') -Value ".ai/" -Encoding UTF8
Set-Content -LiteralPath (Join-Path $grepo 'README.md') -Value "# mock" -Encoding UTF8
$null = Invoke-Git $grepo @('init', '-q', '-b', 'main')
$null = Invoke-Git $grepo @('config', 'user.email', 'mock@example.invalid')
$null = Invoke-Git $grepo @('config', 'user.name', 'mock')
$null = Invoke-Git $grepo @('add', '-A')
$null = Invoke-Git $grepo @('commit', '-q', '-m', 'mock baseline')
$pushOut = & pwsh -NoProfile -File $checkpoint -Repo $grepo -WhitelistFile '.ai/upload-scope.txt' -TaskId 'MOCK-001' -Push 2>&1
$pushCode = $LASTEXITCODE
$remotes = Invoke-Git $grepo @('remote')
Assert 'T10' ($pushCode -eq 4 -and -not (@($remotes.Out) -join '').Trim()) ("push without authorization exit={0}; remotes empty" -f $pushCode)

# ---------------- T11 no main/other-workspace mutation ----------------
$head0 = (Invoke-Git $grepo @('rev-parse', 'HEAD')).Out.Trim()
$r = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-003', '-Objective', '模拟任务：不触主分支', '-BaseCommit', $BASE, '-Executor', 'dsh', '-AllowedScope', '.ai/', '-Root', (Join-Path $grepo '.ai/tasks'))
$head1 = (Invoke-Git $grepo @('rev-parse', 'HEAD')).Out.Trim()
$st = Invoke-Git $grepo @('status', '--porcelain')
$onlyUnderTasks = -not (@($st.Out -split "`n" | Where-Object { $_.Trim() -and ($_ -notmatch '\.ai/tasks') }).Count -gt 0)
$otherFile = Join-Path $Sandbox 'other-executor-note.txt'
Set-Content -LiteralPath $otherFile -Value 'keep me' -Encoding UTF8
$h0 = (Get-FileHash $otherFile -Algorithm SHA256).Hash
$null = Invoke-Taskctl @('-Action', 'new', '-TaskId', 'MOCK-004', '-Objective', '模拟任务：他端文件不动', '-BaseCommit', $BASE, '-Executor', 'dsh', '-AllowedScope', '.ai/', '-Root', (Join-Path $grepo '.ai/tasks'))
$h1 = (Get-FileHash $otherFile -Algorithm SHA256).Hash
Assert 'T11' ($head0 -eq $head1 -and $onlyUnderTasks -and $h0 -eq $h1) ("HEAD unchanged={0}; worktree delta only under .ai/tasks={1}; other file untouched={2}" -f ($head0 -eq $head1), $onlyUnderTasks, ($h0 -eq $h1))

# ---------------- T12 legacy task tolerance ----------------
$legacyDir = Join-Path $tasks 'AH-P11-01'
New-Item -ItemType Directory -Path $legacyDir -Force | Out-Null
$legacy = @(
  '---',
  'task_id: AH-P11-01',
  'issuer: chatgpt',
  'executor: doubao',
  'objective: 旧版任务包（v1.0 风格，无 base/branch）',
  'status: ACCEPTED',
  'result: PASS',
  '---',
  '',
  '# AH-P11-01（旧版）',
  ''
) -join "`r`n"
[IO.File]::WriteAllText((Join-Path $legacyDir 'TASK.md'), $legacy, (New-Object Text.UTF8Encoding($false)))
$r = Invoke-Taskctl @('-Action', 'validate', '-Root', $tasks)
Assert 'T12' ($r.Code -eq 0 -and $r.Out -match 'RESULT: VALID') ("v1.0 task read with defaults, validate exit={0}" -f $r.Code)

# ---------------- T13 existing skill still compatible ----------------
$idxPath = Join-Path $grepo '.git/index'
$ih0 = if (Test-Path $idxPath) { (Get-FileHash $idxPath -Algorithm SHA256).Hash } else { 'absent' }
$wOut = & pwsh -NoProfile -File $checkpoint -Repo $grepo -WhitelistFile '.ai/upload-scope.txt' -Stage -WhatIfOnly 2>&1
$wCode = $LASTEXITCODE
$ih1 = if (Test-Path $idxPath) { (Get-FileHash $idxPath -Algorithm SHA256).Hash } else { 'absent' }
$head2 = (Invoke-Git $grepo @('rev-parse', 'HEAD')).Out.Trim()
Assert 'T13' ($wCode -eq 0 -and $ih0 -eq $ih1 -and $head0 -eq $head2) ("checkpoint-sync -WhatIfOnly exit={0}; index/HEAD untouched" -f $wCode)

# ---------------- T14 index generation ----------------
$r = Invoke-Taskctl @('-Action', 'index', '-Root', $tasks)
$idx = Join-Path $tasks 'index.json'
$okT14 = ($r.Code -eq 0 -and (Test-Path $idx))
if ($okT14) {
  $ij = Get-Content $idx -Raw | ConvertFrom-Json
  $okT14 = ($ij.count -ge 3 -and @($ij.tasks | Where-Object { $_.task_id -eq 'MOCK-001' })[0].status -eq 'RUNNING' -and $ij.by_status.PENDING -ge 1 -and $ij.by_status.RUNNING -ge 1)
}
Assert 'T14' $okT14 ("index exit={0}, count/status consistent" -f $r.Code)

# ---------- summary ----------
$total = $script:pass + $script:fail
Out ''
Out ("checked {0} item(s) -> PASS {1} / FAIL {2}" -f $total, $script:pass, $script:fail)
if ($script:fail -eq 0) { Out 'RESULT: PASS' } else { Out 'RESULT: FAIL' }

$head = @('# AH-P12-A 最小验证证据（EXECUTION_PROTOCOL v1.1 §7）', '')
$all = @($head) + $script:lines
$logDir = Split-Path -Parent $Log
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
[IO.File]::WriteAllText($Log, ($all -join "`r`n"), (New-Object Text.UTF8Encoding($false)))
Write-Output ("log: {0}" -f $Log)

if ($script:fail -gt 0) { exit 4 }
exit 0
