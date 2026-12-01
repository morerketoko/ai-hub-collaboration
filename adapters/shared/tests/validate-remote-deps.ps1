#requires -Version 5.1
<#
.SYNOPSIS
  AH-DEP-01 acceptance tests (taskctl remote-first dependency verification).
.DESCRIPTION
  Covers, on isolated throwaway git fixtures only:
    T1  sync_mode NONE keeps original local semantics (start OK on committed local ACCEPTED dep)
    T1b NONE still blocks on non-ACCEPTED local dep (exit 3 E_DEP)
    T2  CHECKPOINT ignores stale/missing local dep copy and verifies remote task/<dep> (exit 0)
    T3  CHECKPOINT fails closed when dep branch missing on remote (exit 3 E_DEP_REMOTE)
    T4  CHECKPOINT fails closed on non-terminal remote status (exit 3 E_DEP_STATE)
    T5  CHECKPOINT fails closed on task_id mismatch in remote package (exit 3 E_DEP_ID)
    T6  CHECKPOINT fails closed when artifact_sha is not an ancestor of dep head (exit 3 E_DEP_ANCESTRY)
    T7  inline YAML array "depends_on: [A, B]" is parsed as two IDs and rewritten as block list
    T8  malformed inline array "depends_on: [A, B" fails closed on read (exit 2 E_FM_BAD_LIST)
    T9  remote -Overview is read-only: JSON summary, legacy flag for tasks without TASK.md,
        index.json bytes untouched
  ASCII-only on purpose (PS5.1 no-BOM safe). taskctl.ps1 is invoked through a UTF-8 BOM
  temp copy (PS5.1 cannot parse no-BOM UTF-8 with non-ASCII comments) via
  powershell.exe -NoProfile -File so that `exit N` maps exactly to process exit code.
  The original p12a regression (validate-p12a.ps1) is NOT run here because it requires
  `pwsh` (PowerShell 7), which is not installed on this host; it is run separately
  with a PATH shim and recorded in the task evidence log.
.PARAMETER Sandbox
  Scratch directory; must contain 'ah-dep-01-sandbox' (guard against wrong-target runs).
.PARAMETER Log
  Optional file to append the run transcript to.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File validate-remote-deps.ps1
.NOTES
  Exit: 0 all PASS / 2 environment error / 4 assertion failure
#>
param(
  [string]$Sandbox = 'F:\AI-Hub\test-workspace\ah-dep-01-sandbox',
  [string]$Log = ''
)

$ErrorActionPreference = 'Stop'

if ($Sandbox -notmatch 'ah-dep-01-sandbox') {
  Write-Output 'ERROR: -Sandbox must contain the guard string ah-dep-01-sandbox'
  exit 2
}

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$taskctlSrc = Join-Path (Split-Path -Parent $here) 'taskctl.ps1'
if (-not (Test-Path -LiteralPath $taskctlSrc)) {
  Write-Output ("ERROR: taskctl.ps1 not found at {0}" -f $taskctlSrc)
  exit 2
}

$gitExe = 'E:\Git\cmd\git.exe'
if (-not (Test-Path -LiteralPath $gitExe)) { $gitExe = 'git' }

# ---------- test harness ----------

$script:lines = New-Object System.Collections.Generic.List[string]
$script:pass = 0
$script:fail = 0

function Out([string]$m) {
  $script:lines.Add($m)
  Write-Output $m
}

function Assert([string]$name, [bool]$ok, [string]$detail) {
  if ($ok) {
    $script:pass++
    Out ("  [ok]   " + $name)
  }
  else {
    $script:fail++
    Out ("  [FAIL] " + $name + " :: " + $detail)
  }
}

function Invoke-Taskctl([string[]]$argv) {
  $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script:bomCopy @argv 2>&1 | ForEach-Object { [string]$_ })
  return [pscustomobject]@{ Out = $o; Exit = $LASTEXITCODE }
}

function Invoke-Git([string]$repoPath, [string[]]$a) {
  # git writes progress/warnings to stderr; under $ErrorActionPreference='Stop' the
  # 2>&1 merge turns those into fatal NativeCommandError records, so relax locally.
  $prevEap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $o = @()
    if ($repoPath) { $o = @(& $gitExe -C $repoPath @a 2>&1 | ForEach-Object { [string]$_ }) }
    else { $o = @(& $gitExe @a 2>&1 | ForEach-Object { [string]$_ }) }
    return [pscustomobject]@{ Out = $o; Exit = $LASTEXITCODE }
  }
  finally { $ErrorActionPreference = $prevEap }
}

function Reset-Dir([string]$p) {
  if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force }
  New-Item -ItemType Directory -Path $p -Force | Out-Null
}

function New-TaskText($fm) {
  $ls = New-Object System.Collections.Generic.List[string]
  $ls.Add('---')
  foreach ($k in $fm.Keys) {
    $v = $fm[$k]
    if ($v -is [array]) {
      $ls.Add(($k + ':'))
      foreach ($e in @($v)) { $ls.Add('  - ' + [string]$e) }
    }
    else { $ls.Add(($k + ': ' + [string]$v)) }
  }
  $ls.Add('---')
  $ls.Add('')
  return ($ls -join "`r`n")
}

function Set-TaskText([string]$repo, [string]$taskId, [string]$text) {
  $dir = Join-Path $repo ('.ai\tasks\' + $taskId)
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  Set-Content -LiteralPath (Join-Path $dir 'TASK.md') -Value $text -Encoding Ascii
}

function Commit-All([string]$repo, [string]$msg) {
  $null = Invoke-Git $repo @('add', '-A')
  $null = Invoke-Git $repo @('commit', '-q', '-m', $msg)
  return (Invoke-Git $repo @('rev-parse', 'HEAD')).Out[0].Trim()
}

# ---------- BOM temp copy of taskctl (PS5.1) + cleanup ----------

$script:bomCopy = Join-Path $env:TEMP ('ah-dep-01-taskctl-bom-' + [Guid]::NewGuid().ToString('N') + '.ps1')
$taskctlText = [IO.File]::ReadAllText($taskctlSrc, [Text.Encoding]::UTF8)

try {
  Out ("== validate-remote-deps ==")
  Out ("sandbox: " + $Sandbox)
  Reset-Dir $Sandbox

  # ---------- shared fixture: bare remote + seed ----------
  $bare = Join-Path $Sandbox 'remote.git'
  $null = Invoke-Git '' @('init', '-q', '--bare', $bare)
  $seed = Join-Path $Sandbox 'seed'
  $null = Invoke-Git '' @('clone', '-q', $bare, $seed)
  $fixtureUrl = (Invoke-Git $seed @('remote','get-url','origin')).Out[0]
  $taskctlText = $taskctlText.Replace("`$approved = 'https://github.com/morerketoko/ai-hub-collaboration.git'", ("`$approved = '" + $fixtureUrl.Replace("'", "''") + "'"))
  [IO.File]::WriteAllText($script:bomCopy, $taskctlText, (New-Object Text.UTF8Encoding($true)))
  $null = Invoke-Git $seed @('config', 'user.email', 'fixture@example.invalid')
  $null = Invoke-Git $seed @('config', 'user.name', 'fixture')
  New-Item -ItemType Directory -Path (Join-Path $seed '.ai\tasks') -Force | Out-Null
  Set-Content -LiteralPath (Join-Path $seed '.ai\tasks\README.md') -Value 'fixture tasks root' -Encoding Ascii
  $null = Invoke-Git $seed @('add', '-A')
  $null = Invoke-Git $seed @('commit', '-q', '-m', 'seed')
  $null = Invoke-Git $seed @('branch', '-M', 'main')
  $null = Invoke-Git $seed @('push', '-q', '-u', 'origin', 'main')
  $seedSha = (Invoke-Git $seed @('rev-parse', 'HEAD')).Out[0].Trim()
  # make future clones default to main (bare HEAD may still point to an unborn branch)
  $null = Invoke-Git '' @('--git-dir', $bare, 'symbolic-ref', 'HEAD', 'refs/heads/main')

  function New-DepBranch {
    param([string]$TaskId, [string]$Status, [string]$ArtSha, [switch]$NoTaskFile, [string]$TaskIdInFile)
    $dir = Join-Path $Sandbox ('w-' + $TaskId)
    $null = Invoke-Git '' @('clone', '-q', $bare, $dir)
    $null = Invoke-Git $dir @('config', 'user.email', 'fixture@example.invalid')
    $null = Invoke-Git $dir @('config', 'user.name', 'fixture')
    $null = Invoke-Git $dir @('checkout', '-b', ('task/' + $TaskId))
    $art = $ArtSha
    if (-not $NoTaskFile) {
      if (-not $art) {
        $artDir = Join-Path $dir ('.ai\tasks\' + $TaskId)
        New-Item -ItemType Directory -Path $artDir -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $artDir 'artifact.txt') -Value ('artifact for ' + $TaskId + ' ' + [Guid]::NewGuid().ToString('N')) -Encoding Ascii
        $null = Invoke-Git $dir @('add', '-A')
        $null = Invoke-Git $dir @('commit', '-q', '-m', ('artifact ' + $TaskId))
        $art = (Invoke-Git $dir @('rev-parse', 'HEAD')).Out[0].Trim()
      }
      $fm = [ordered]@{
        task_id      = $(if ($TaskIdInFile) { $TaskIdInFile } else { $TaskId })
        issuer       = 'chatgpt'
        executor     = 'dsh'
        base_commit  = $seedSha
        branch       = ('task/' + $TaskId)
        sync_mode    = 'NONE'
        status       = $Status
        artifact_sha = $art
        updated_at   = '2026-11-30T23:00:00+08:00'
      }
      Set-TaskText $dir $TaskId (New-TaskText $fm)
      $null = Invoke-Git $dir @('add', '-A')
      $null = Invoke-Git $dir @('commit', '-q', '-m', ('dep task ' + $TaskId))
    }
    else {
      Set-Content -LiteralPath (Join-Path $dir 'placeholder.txt') -Value 'no task package here' -Encoding Ascii
      $null = Invoke-Git $dir @('add', '-A')
      $null = Invoke-Git $dir @('commit', '-q', '-m', 'placeholder')
    }
    $null = Invoke-Git $dir @('push', '-q', 'origin', ('HEAD:refs/heads/task/' + $TaskId))
    return $dir
  }

  function New-MainTask {
    param([string]$TaskId, [string]$SyncMode, [string[]]$DependsOn)
    $dir = Join-Path $Sandbox ('m-' + $TaskId)
    $null = Invoke-Git '' @('clone', '-q', $bare, $dir)
    $null = Invoke-Git $dir @('config', 'user.email', 'fixture@example.invalid')
    $null = Invoke-Git $dir @('config', 'user.name', 'fixture')
    $null = Invoke-Git $dir @('checkout', '-b', ('task/' + $TaskId))
    $fm = [ordered]@{
      task_id     = $TaskId
      issuer      = 'chatgpt'
      executor    = 'dsh'
      base_commit = $seedSha
      branch      = ('task/' + $TaskId)
      sync_mode   = $SyncMode
      status      = 'CLAIMED'
      claimed_by  = 'dsh'
      claimed_at  = '2026-11-30T23:00:00+08:00'
      updated_at  = '2026-11-30T23:00:00+08:00'
    }
    if (@($DependsOn).Count -gt 0) { $fm['depends_on'] = [string[]]$DependsOn }
    Set-TaskText $dir $TaskId (New-TaskText $fm)
    $null = Invoke-Git $dir @('add', '-A')
    $null = Invoke-Git $dir @('commit', '-q', '-m', ('main task ' + $TaskId))
    return $dir
  }

  function Start-Main([string]$repo) {
    return Invoke-Taskctl @('-Action', 'start', '-TaskId', (Split-Path -Leaf (Get-ChildItem -LiteralPath (Join-Path $repo '.ai\tasks') -Directory | Where-Object { $_.Name -like 'AH-DEP-M*' } | Select-Object -First 1).Name), '-Repo', $repo, '-Actor', 'dsh', '-Remote', 'origin')
  }

  # dependency branches on the bare remote
  $null = New-DepBranch -TaskId 'AH-DEP-X' -Status 'ACCEPTED'
  $null = New-DepBranch -TaskId 'AH-DEP-NT' -Status 'SUBMITTED'
  $null = New-DepBranch -TaskId 'AH-DEP-IDM' -Status 'ACCEPTED' -TaskIdInFile 'AH-DEP-OTHER'
  $side = New-DepBranch -TaskId 'AH-DEP-SIDE' -Status 'ACCEPTED'
  $sideSha = (Invoke-Git $side @('rev-parse', 'HEAD')).Out[0].Trim()
  $null = New-DepBranch -TaskId 'AH-DEP-ANC' -Status 'ACCEPTED' -ArtSha $sideSha
  $null = New-DepBranch -TaskId 'AH-DEP-OK1' -Status 'ACCEPTED'
  $null = New-DepBranch -TaskId 'AH-DEP-NOTASK' -Status 'SUBMITTED' -NoTaskFile  # legacy branch without task package

  # ---------- T1 (NONE keeps local semantics) ----------
  Out ("-- T1 NONE local ACCEPTED dep -> start ok")
  $m1 = New-MainTask 'AH-DEP-M1' 'NONE' @('AH-DEP-X')
  Set-TaskText $m1 'AH-DEP-X' (New-TaskText ([ordered]@{ task_id = 'AH-DEP-X'; issuer = 'chatgpt'; executor = 'dsh'; status = 'ACCEPTED'; branch = 'task/AH-DEP-X'; sync_mode = 'NONE'; updated_at = '2026-11-30T23:00:00+08:00' }))
  $null = Commit-All $m1 'local dep snapshot'
  $r = Start-Main $m1
  Assert 'T1 start exit 0' ($r.Exit -eq 0) ("exit=" + $r.Exit + " out=" + ($r.Out -join ' | '))
  $t1txt = [IO.File]::ReadAllText((Join-Path $m1 '.ai\tasks\AH-DEP-M1\TASK.md'))
  Assert 'T1 status rewritten RUNNING' ($t1txt -match 'status: RUNNING') 'status not RUNNING after start'

  Out ("-- T1b NONE local PENDING dep -> blocked")
  $m1b = New-MainTask 'AH-DEP-M1B' 'NONE' @('AH-DEP-X')
  Set-TaskText $m1b 'AH-DEP-X' (New-TaskText ([ordered]@{ task_id = 'AH-DEP-X'; issuer = 'chatgpt'; executor = 'dsh'; status = 'PENDING'; branch = 'task/AH-DEP-X'; sync_mode = 'NONE'; updated_at = '2026-11-30T23:00:00+08:00' }))
  $null = Commit-All $m1b 'stale local dep pending'
  $r = Start-Main $m1b
  Assert 'T1b start exit 3' ($r.Exit -eq 3) ("exit=" + $r.Exit)
  Assert 'T1b error E_DEP' (($r.Out -join "`n") -match 'E_DEP') 'E_DEP missing'

  # ---------- T2 (CHECKPOINT remote-first, stale/missing local copy) ----------
  Out ("-- T2 CHECKPOINT stale local dep -> remote verified, start ok")
  $m2 = New-MainTask 'AH-DEP-M2' 'CHECKPOINT' @('AH-DEP-X')
  Set-TaskText $m2 'AH-DEP-X' (New-TaskText ([ordered]@{ task_id = 'AH-DEP-X'; issuer = 'chatgpt'; executor = 'dsh'; status = 'PENDING'; branch = 'task/AH-DEP-X'; sync_mode = 'NONE'; updated_at = '2026-11-30T23:00:00+08:00' }))
  $null = Commit-All $m2 'stale local dep pending'
  $r = Start-Main $m2
  Assert 'T2 start exit 0 despite stale local' ($r.Exit -eq 0) ("exit=" + $r.Exit + " out=" + ($r.Out -join ' | '))
  Assert 'T2 remote dep ok line' (($r.Out -join "`n") -match 'dep ok: task/AH-DEP-X ACCEPTED') 'no remote dep verification line'

  Out ("-- T2b CHECKPOINT missing local dep -> remote verified, start ok")
  $m2b = New-MainTask 'AH-DEP-M2B' 'CHECKPOINT' @('AH-DEP-X')
  $r = Start-Main $m2b
  Assert 'T2b start exit 0 without local dep' ($r.Exit -eq 0) ("exit=" + $r.Exit + " out=" + ($r.Out -join ' | '))

  function Snapshot([string]$repo, [string]$id) {
    $fetch = Join-Path $repo '.git/FETCH_HEAD'
    @((Invoke-Git $repo @('show-ref')).Out; (Invoke-Git $repo @('count-objects','-v')).Out; if (Test-Path $fetch) { (Get-FileHash $fetch).Hash }; (Get-FileHash (Join-Path $repo ('.ai/tasks/' + $id + '/TASK.md'))).Hash; (Get-FileHash (Join-Path $repo 'dirty.txt')).Hash) -join '|'
  }
  $id = 'AH-DEP-MDRY'
  $probe = New-MainTask $id 'CHECKPOINT' @('AH-DEP-X')
  Set-Content -LiteralPath (Join-Path $probe 'dirty.txt') -Value 'leave untouched'
  $before = Snapshot $probe $id
  $common = @('-Action','start','-Repo',$probe,'-TaskId',$id,'-Actor','dsh')
  $r = Invoke-Taskctl ($common + '-DryRun')
  Assert 'cached dry run allowed and unchanged' ($r.Exit -eq 0 -and (Snapshot $probe $id) -ceq $before) ($r.Out -join '|')
  $r = Invoke-Taskctl ($common + @('-Remote','other'))
  Assert 'wrong remote refused without writes' ($r.Exit -eq 3 -and ($r.Out -join '|') -match 'E_DEP_ORIGIN' -and (Snapshot $probe $id) -ceq $before) ($r.Out -join '|')
  foreach ($key in @('pushurl','url')) {
    $null = Invoke-Git $probe @('config','--add',('remote.origin.' + $key),'unapproved')
    $r = Invoke-Taskctl $common
    Assert ("unapproved $key refused without writes") ($r.Exit -eq 3 -and ($r.Out -join '|') -match 'E_DEP_ORIGIN' -and (Snapshot $probe $id) -ceq $before) ($r.Out -join '|')
    $null = Invoke-Git $probe @('config','--unset-all',('remote.origin.' + $key),'^unapproved$')
  }
  $writer = Join-Path $Sandbox 'w-AH-DEP-X'
  $null = Invoke-Git $writer @('commit','--allow-empty','-qm','advance remote only')
  $null = Invoke-Git $writer @('push','-q','origin','HEAD:refs/heads/task/AH-DEP-X')
  $r = Invoke-Taskctl ($common + '-DryRun')
  Assert 'uncached dry run refused without writes' ($r.Exit -eq 3 -and ($r.Out -join '|') -match 'E_DEP_CACHE' -and (Snapshot $probe $id) -ceq $before) ($r.Out -join '|')
  foreach ($bad in @('HEAD',$seedSha)) {
    $suffix = if ($bad -eq 'HEAD') { 'REF' } else { 'BASE' }
    $badId = 'AH-DEP-' + $suffix
    $null = New-DepBranch -TaskId $badId -Status 'ACCEPTED' -ArtSha $bad
    $invalid = New-MainTask ('AH-DEP-M' + $suffix) 'CHECKPOINT' @($badId)
    $r = Start-Main $invalid
    Assert ("artifact $suffix refused") ($r.Exit -eq 3 -and ($r.Out -join '|') -match 'E_DEP_ARTIFACT') ($r.Out -join '|')
  }

  # ---------- T3 (remote missing) ----------
  Out ("-- T3 CHECKPOINT dep branch missing on remote -> fail closed")
  $m3 = New-MainTask 'AH-DEP-M3' 'CHECKPOINT' @('AH-DEP-ZZZ')
  $r = Start-Main $m3
  Assert 'T3 start exit 3' ($r.Exit -eq 3) ("exit=" + $r.Exit)
  Assert 'T3 error E_DEP_REMOTE' (($r.Out -join "`n") -match 'E_DEP_REMOTE') 'E_DEP_REMOTE missing'

  # ---------- T4 (non-terminal remote status) ----------
  Out ("-- T4 CHECKPOINT remote dep SUBMITTED -> fail closed")
  $m4 = New-MainTask 'AH-DEP-M4' 'CHECKPOINT' @('AH-DEP-NT')
  $r = Start-Main $m4
  Assert 'T4 start exit 3' ($r.Exit -eq 3) ("exit=" + $r.Exit)
  Assert 'T4 error E_DEP_STATE' (($r.Out -join "`n") -match 'E_DEP_STATE') 'E_DEP_STATE missing'

  # ---------- T5 (task_id mismatch) ----------
  Out ("-- T5 CHECKPOINT remote package task_id mismatch -> fail closed")
  $m5 = New-MainTask 'AH-DEP-M5' 'CHECKPOINT' @('AH-DEP-IDM')
  $r = Start-Main $m5
  Assert 'T5 start exit 3' ($r.Exit -eq 3) ("exit=" + $r.Exit)
  Assert 'T5 error E_DEP_ID' (($r.Out -join "`n") -match 'E_DEP_ID') 'E_DEP_ID missing'

  # ---------- T6 (artifact not ancestor of dep head) ----------
  Out ("-- T6 CHECKPOINT artifact not ancestor -> fail closed")
  $m6 = New-MainTask 'AH-DEP-M6' 'CHECKPOINT' @('AH-DEP-ANC')
  $null = Invoke-Git $m6 @('fetch', '-q', 'origin', ('refs/heads/task/AH-DEP-SIDE:refs/heads/task/AH-DEP-SIDE'))
  $r = Start-Main $m6
  Assert 'T6 start exit 3' ($r.Exit -eq 3) ("exit=" + $r.Exit)
  Assert 'T6 error E_DEP_ANCESTRY' (($r.Out -join "`n") -match 'E_DEP_ANCESTRY') 'E_DEP_ANCESTRY missing'

  # ---------- T7 (inline array parse + rewrite) ----------
  Out ("-- T7 inline depends_on array parsed and rewritten as block list")
  $m7 = Join-Path $Sandbox 'm-AH-DEP-IA'
  $null = Invoke-Git '' @('clone', '-q', $bare, $m7)
  $null = Invoke-Git $m7 @('config', 'user.email', 'fixture@example.invalid')
  $null = Invoke-Git $m7 @('config', 'user.name', 'fixture')
  $null = Invoke-Git $m7 @('checkout', '-b', 'task/AH-DEP-IA')
  Set-TaskText $m7 'AH-DEP-X' (New-TaskText ([ordered]@{ task_id = 'AH-DEP-X'; issuer = 'chatgpt'; executor = 'dsh'; status = 'ACCEPTED'; branch = 'task/AH-DEP-X'; sync_mode = 'NONE'; updated_at = '2026-11-30T23:00:00+08:00' }))
  Set-TaskText $m7 'AH-DEP-Y' (New-TaskText ([ordered]@{ task_id = 'AH-DEP-Y'; issuer = 'chatgpt'; executor = 'dsh'; status = 'ACCEPTED'; branch = 'task/AH-DEP-Y'; sync_mode = 'NONE'; updated_at = '2026-11-30T23:00:00+08:00' }))
  $iaText = (New-TaskText ([ordered]@{
    task_id     = 'AH-DEP-IA'
    issuer      = 'chatgpt'
    executor    = 'dsh'
    base_commit = $seedSha
    branch      = 'task/AH-DEP-IA'
    sync_mode   = 'NONE'
    status      = 'CLAIMED'
    claimed_by  = 'dsh'
    updated_at  = '2026-11-30T23:00:00+08:00'
  })) -replace 'task_id: AH-DEP-IA', "task_id: AH-DEP-IA`r`ndepends_on: [AH-DEP-X, AH-DEP-Y]"
  Set-TaskText $m7 'AH-DEP-IA' $iaText
  $null = Commit-All $m7 'inline array fixture'
  $r = Invoke-Taskctl @('-Action', 'start', '-TaskId', 'AH-DEP-IA', '-Repo', $m7, '-Actor', 'dsh', '-Remote', 'origin')
  Assert 'T7 start exit 0' ($r.Exit -eq 0) ("exit=" + $r.Exit + " out=" + ($r.Out -join ' | '))
  $t7txt = [IO.File]::ReadAllText((Join-Path $m7 '.ai\tasks\AH-DEP-IA\TASK.md'))
  Assert 'T7 block item AH-DEP-X' ($t7txt -match '(?m)^\s+- AH-DEP-X\s*$') 'no block item AH-DEP-X'
  Assert 'T7 block item AH-DEP-Y' ($t7txt -match '(?m)^\s+- AH-DEP-Y\s*$') 'no block item AH-DEP-Y'
  Assert 'T7 inline single-string not preserved' ($t7txt -notmatch 'depends_on: \[?AH-DEP-X, AH-DEP-Y') 'inline array survived as single string'

  # ---------- T8 (malformed inline array fails closed) ----------
  Out ("-- T8 malformed inline array -> read fails closed")
  $m8 = New-MainTask 'AH-DEP-BAD' 'NONE' @()
  $badText = (New-TaskText ([ordered]@{ task_id = 'AH-DEP-BAD'; issuer = 'chatgpt'; executor = 'dsh'; status = 'CLAIMED'; branch = 'task/AH-DEP-BAD'; sync_mode = 'NONE'; updated_at = '2026-11-30T23:00:00+08:00' })) -replace 'task_id: AH-DEP-BAD', "task_id: AH-DEP-BAD`r`ndepends_on: [AH-DEP-X, AH-DEP-Y"
  Set-TaskText $m8 'AH-DEP-XX' $badText -ErrorAction SilentlyContinue
  Set-Content -LiteralPath (Join-Path $m8 '.ai\tasks\AH-DEP-BAD\TASK.md') -Value $badText -Encoding Ascii
  $r = Invoke-Taskctl @('-Action', 'show', '-TaskId', 'AH-DEP-BAD', '-Repo', $m8)
  Assert 'T8 show exit 2' ($r.Exit -eq 2) ("exit=" + $r.Exit)
  Assert 'T8 error E_FM_BAD_LIST' (($r.Out -join "`n") -match 'E_FM_BAD_LIST') 'E_FM_BAD_LIST missing'

  # ---------- T9 (overview read-only) ----------
  Out ("-- T9 remote -Overview read-only summary")
  $mo = New-MainTask 'AH-DEP-O' 'NONE' @()
  Set-Content -LiteralPath (Join-Path $mo '.ai\tasks\index.json') -Value 'OVERVIEW-MUST-NOT-TOUCH' -Encoding Ascii
  $null = Commit-All $mo 'index marker'
  $idxBefore = (Get-FileHash -LiteralPath (Join-Path $mo '.ai\tasks\index.json') -Algorithm SHA256).Hash
  $r = Invoke-Taskctl @('-Action', 'remote', '-Repo', $mo, '-Remote', 'origin', '-Overview')
  Assert 'T9 overview exit 0' ($r.Exit -eq 0) ("exit=" + $r.Exit + " out=" + ($r.Out -join ' | '))
  $j = $null
  try { $j = (($r.Out | Where-Object { $_ }) -join "`n") | ConvertFrom-Json } catch { $j = $null }
  Assert 'T9 overview JSON parsed' ($null -ne $j) 'ConvertFrom-Json failed'
  if ($j) {
    $okRow = @($j.tasks | Where-Object { $_.task_id -eq 'AH-DEP-OK1' })
    $ntRow = @($j.tasks | Where-Object { $_.task_id -eq 'AH-DEP-NOTASK' })
    Assert 'T9 OK1 read=OK status=ACCEPTED legacy=False' ($okRow.Count -eq 1 -and $okRow[0].read -eq 'OK' -and $okRow[0].status -eq 'ACCEPTED' -and $okRow[0].legacy -eq $false) 'OK1 row wrong'
    Assert 'T9 NT read=NO_TASK legacy=True' ($ntRow.Count -eq 1 -and $ntRow[0].read -eq 'NO_TASK' -and $ntRow[0].legacy -eq $true) 'NT row wrong'
  }
  $idxAfter = (Get-FileHash -LiteralPath (Join-Path $mo '.ai\tasks\index.json') -Algorithm SHA256).Hash
  Assert 'T9 index.json bytes untouched' ($idxBefore -eq $idxAfter) 'index.json changed'
  $sr = Invoke-Git $mo @('status', '--porcelain')
  Assert 'T9 worktree clean after overview' ($sr.Exit -eq 0 -and @($sr.Out | Where-Object { $_ }).Count -eq 0) 'worktree dirty'

  # ---------- summary ----------
  Out ("")
  Out ("pass=" + $script:pass + " fail=" + $script:fail)
  if ($script:fail -eq 0) { Out ("RESULT: PASS") } else { Out ("RESULT: FAIL") }
}
finally {
  if (Test-Path -LiteralPath $script:bomCopy) { Remove-Item -LiteralPath $script:bomCopy -Force -ErrorAction SilentlyContinue }
}

if ($Log) {
  $stamp = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')
  [IO.File]::AppendAllText($Log, ("== run " + $stamp + " ==" + "`r`n" + (($script:lines) -join "`r`n") + "`r`n`r`n"), (New-Object Text.UTF8Encoding($false)))
}

if ($script:fail -eq 0) { exit 0 } else { exit 4 }
