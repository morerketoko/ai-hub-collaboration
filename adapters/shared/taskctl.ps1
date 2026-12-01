#requires -Version 5.1
<#
.SYNOPSIS
  AI-Hub 任务状态机工具（EXECUTION_PROTOCOL v1.2 §9–§12、§14）。
.DESCRIPTION
  管理协作仓库 `.ai/tasks/<task-id>/` 下的 TASK.md / RECEIPT.md / REVIEW.md 与 index.json。
  做五件事：建任务、领取/流转状态、校验任务包完整性、生成索引、发现远端任务分支。
  不联网写、不调 GitHub API；git 只读调用（rev-parse / cat-file / merge-base / log / ls-remote）。
.DESCRIPTION
  状态机：PENDING→CLAIMED→RUNNING→SUBMITTED→{REVIEWING}→ACCEPTED|CHANGES_REQUESTED；任一方可置 BLOCKED。
  status（流程）与 result（验收结果 PASS/PARTIAL/FAIL/BLOCKED）分开存储，互不覆盖。
  v1.2（AH-P12-A-R1）：
    - 角色校验：issuer 动作只认 issuer，executor 动作只认 executor + claimed_by；这是**逻辑角色**校验，
      不是身份认证（真实身份由 GitHub 账号与提交签名体现）。
    - 三 SHA 分离：artifact_sha（成果提交）/ receipt_sha（回执所在提交，由外部记录）/ remote_head_sha（观测值）；
      head_sha 保留为 artifact_sha 的兼容别名；回执内禁止出现 receipt_sha（自引用）。
    - submit 先校验回执字段与 SHA（对象存在、成果为交付分支祖先、回执为最新触碰 RECEIPT.md 的提交），再改状态。
    - CHECKPOINT 任务领取必须带 -SyncVerified 且本地 HEAD == 远端跟踪引用；NONE 只保证本地协作。
    - start 的依赖检查读取已批准（已提交、未脏）版本。
    - 所有写动作支持 -DryRun 且 dry-run 一律不落盘。
.PARAMETER Root
  任务根目录，默认 <repo>/.ai/tasks。
.EXAMPLE
  taskctl.ps1 -Action new -TaskId AH-P00-X -Objective "示例" -BaseCommit 0c80361
.EXAMPLE
  taskctl.ps1 -Action claim -TaskId AH-P00-X -Executor doubao
.EXAMPLE
  taskctl.ps1 -Action submit -TaskId AH-P00-X -Result PASS -ArtifactSha <deliverable> -ReceiptSha <receipt-commit>
.EXAMPLE
  taskctl.ps1 -Action remote -Remote origin
.EXAMPLE
  taskctl.ps1 -Action validate
.NOTES
  Exit: 0 OK / 2 ERROR(用法/文件) / 3 REFUSED(角色、领取、状态转移、依赖、同步门禁) / 4 INVALID(校验或 SHA 不通过)
#>
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('new', 'claim', 'start', 'submit', 'review', 'accept', 'changes', 'block', 'show', 'index', 'validate', 'remote')]
  [string]$Action,

  [string]$TaskId = '',
  [string]$Root = '',
  [string]$Repo = '',
  [string]$Actor = '',
  [string]$Executor = 'doubao',
  [string]$Issuer = 'chatgpt',
  [string]$Objective = '',
  [string]$BaseCommit = '',
  [string]$Branch = '',
  [ValidateSet('', 'NONE', 'CHECKPOINT')]
  [string]$SyncMode = '',
  [string[]]$AllowedScope = @(),
  [string[]]$ForbiddenScope = @(),
  [string[]]$Acceptance = @(),
  [string[]]$DependsOn = @(),
  [string[]]$Deliverables = @(),
  [string]$Result = '',
  [string]$Verdict = '',
  [string]$Note = '',
  [string]$ArtifactSha = '',
  [string]$ReceiptSha = '',
  [string]$RemoteHeadSha = '',
  [string]$HeadSha = '',
  [string]$Remote = 'origin',
  [switch]$SyncVerified,
  [switch]$Overview,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

function Say([string]$m) { Write-Output $m }
function Die([string]$m, [int]$code) { Write-Output ("ERROR: " + $m); exit $code }

# ---------- 0. paths ----------
function Get-RepoRoot {
  if ($Repo) { return (Resolve-Path -LiteralPath $Repo).Path }
  $here = Split-Path -Parent $PSCommandPath
  $root = Split-Path -Parent (Split-Path -Parent $here)
  if (Test-Path (Join-Path $root '.git')) { return $root }
  return (Get-Location).Path
}
$script:Repo = Get-RepoRoot
$script:Remote = if ($Remote) { $Remote } else { 'origin' }
$tasksRoot = if ($Root) { $Root } else { Join-Path $script:Repo '.ai/tasks' }
$script:TasksRoot = $tasksRoot

$script:Git = 'E:\Git\cmd\git.exe'
if (-not (Test-Path $script:Git)) { $script:Git = 'git' }

$ID_RE = '^[A-Z][A-Z0-9]*(-[A-Z0-9]+)+$'
$STATUSES = @('PENDING', 'CLAIMED', 'RUNNING', 'SUBMITTED', 'REVIEWING', 'ACCEPTED', 'CHANGES_REQUESTED', 'BLOCKED')
$RESULTS = @('PASS', 'PARTIAL', 'FAIL', 'BLOCKED')
$TRANSITIONS = @{
  PENDING           = @('CLAIMED', 'BLOCKED')
  CLAIMED           = @('RUNNING', 'PENDING', 'BLOCKED')
  RUNNING           = @('SUBMITTED', 'BLOCKED')
  SUBMITTED         = @('REVIEWING', 'CHANGES_REQUESTED', 'ACCEPTED', 'BLOCKED')
  REVIEWING         = @('ACCEPTED', 'CHANGES_REQUESTED', 'BLOCKED')
  ACCEPTED          = @()
  CHANGES_REQUESTED = @('RUNNING', 'BLOCKED')
  BLOCKED           = @('PENDING', 'CLAIMED', 'RUNNING', 'SUBMITTED', 'REVIEWING', 'CHANGES_REQUESTED')
}
$KEY_ORDER = @('task_id', 'issuer', 'executor', 'objective', 'base_commit', 'context_refs', 'allowed_scope',
  'forbidden_scope', 'depends_on', 'deliverables', 'acceptance', 'sync_mode', 'status', 'result', 'branch',
  'issue', 'supersedes', 'claimed_by', 'claimed_at', 'artifact_sha', 'receipt_sha', 'remote_head_sha',
  'head_sha', 'updated_at')
$LIST_KEYS = @('context_refs', 'allowed_scope', 'forbidden_scope', 'depends_on', 'deliverables', 'acceptance')
# 动作 -> 允许的角色（issuer / executor / any）
$ROLE = @{
  new = 'issuer'; claim = 'executor'; start = 'executor'; submit = 'executor';
  review = 'issuer'; accept = 'issuer'; changes = 'issuer'; block = 'any';
  show = 'any'; index = 'any'; validate = 'any'; remote = 'any'
}

# ---------- 0.1 git helpers (read-only) ----------
function Invoke-GitOut([string[]]$a) {
  if ($DryRun -and $Action -eq 'start') { $a = @('--no-lazy-fetch') + $a }
  if (-not $script:Repo) { return [pscustomobject]@{ Code = -1; Out = @('no repo') } }
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $o = & $script:Git -C $script:Repo @a 2>&1; $c = $LASTEXITCODE }
  catch { $o = @($_.Exception.Message); $c = -1 }
  finally { $ErrorActionPreference = $prev }
  return [pscustomobject]@{ Code = $c; Out = @($o | ForEach-Object { [string]$_ }) }
}
function Test-GitRepo {
  $r = Invoke-GitOut @('rev-parse', '--show-toplevel')
  return ($r.Code -eq 0)
}
function Resolve-Commit([string]$sha) {
  if (-not $sha) { return '' }
  $r = Invoke-GitOut @('rev-parse', '--verify', '--quiet', ($sha + '^{commit}'))
  if ($r.Code -ne 0) { return '' }
  $v = @($r.Out | Where-Object { $_ }) | Select-Object -First 1
  return ([string]$v).Trim()
}
function Test-Ancestor([string]$a, [string]$b) {
  $r = Invoke-GitOut @('merge-base', '--is-ancestor', $a, $b)
  return ($r.Code -eq 0)
}
function Test-CommitHasPath([string]$sha, [string]$relPath) {
  if (-not $relPath) { return $false }
  $r = Invoke-GitOut @('cat-file', '-e', ($sha + ':' + $relPath))
  return ($r.Code -eq 0)
}
function Get-CommitTouchingPath([string]$relPath) {
  $r = Invoke-GitOut @('log', '-1', '--format=%H', '--', $relPath)
  if ($r.Code -ne 0) { return '' }
  $v = @($r.Out | Where-Object { $_ }) | Select-Object -First 1
  return ([string]$v).Trim()
}
function Get-BlobAtCommit([string]$sha, [string]$relPath) {
  if (-not $sha -or -not $relPath) { return '' }
  $r = Invoke-GitOut @('rev-parse', '--verify', '--quiet', ($sha + ':' + $relPath))
  if ($r.Code -ne 0) { return '' }
  $v = @($r.Out | Where-Object { $_ }) | Select-Object -First 1
  return ([string]$v).Trim()
}
function Get-BlobOfFile([string]$absPath) {
  if (-not (Test-Path -LiteralPath $absPath)) { return '' }
  $r = Invoke-GitOut @('hash-object', '--', $absPath)
  if ($r.Code -ne 0) { return '' }
  $v = @($r.Out | Where-Object { $_ }) | Select-Object -First 1
  return ([string]$v).Trim()
}
function Get-RepoRelPath([string]$abs) {
  if (-not (Test-Path -LiteralPath $abs)) { return '' }
  $full = (Resolve-Path -LiteralPath $abs).Path
  $rootFull = (Resolve-Path -LiteralPath $script:Repo).Path.TrimEnd('\', '/')
  if ($full.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
    return (($full.Substring($rootFull.Length).TrimStart('\', '/')) -replace '\\', '/')
  }
  return ''
}

# ---------- 1. task file io ----------
function Get-TaskDir([string]$id) { Join-Path $script:TasksRoot $id }
function Get-TaskPath([string]$id) { Join-Path (Get-TaskDir $id) 'TASK.md' }

# 写入时值可能被加引号（含 ':'、空格等），读回时必须去掉，否则会层层叠加转义
function Unquote([string]$v) {
  if ($v.Length -ge 2 -and $v.StartsWith('"') -and $v.EndsWith('"')) {
    $inner = $v.Substring(1, $v.Length - 2)
    return ($inner -replace '\\"', '"')
  }
  return $v
}

# 核心解析：接受行数组，供文件与 git blob 双入口复用。
# E03 修复（AH-DEP-01）：行内数组 "key: [A, B]" 现拆成独立元素（此前被当作单个字符串）；
# 含逗号的元素请改用块列表（"  - item"），行内数组元素不得包含逗号，解析失败 fail-closed。
function Read-FrontMatterCore([string[]]$lines, [string]$label) {
  if ($lines.Count -lt 3 -or $lines[0].Trim() -ne '---') {
    return [pscustomobject]@{ Ok = $false; Error = ("no frontmatter: {0}" -f $label); Front = $null; Body = @() }
  }
  $fm = [ordered]@{}
  $i = 1
  $lastKey = $null
  while ($i -lt $lines.Count -and $lines[$i].Trim() -ne '---') {
    $l = $lines[$i]
    if ($l -match '^\s+-\s+(.*)$') {
      if ($lastKey) {
        $v = Unquote ($matches[1].Trim())
        $fm[$lastKey] = @($fm[$lastKey]) + $v
      }
    }
    elseif ($l -match '^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$') {
      $k = $matches[1]
      $v = $matches[2].Trim()
      if ($v -eq '' -or $v -eq '[]') { $fm[$k] = @(); $lastKey = $k }
      elseif ($v.StartsWith('[')) {
        if ($v -notmatch '^\[(.*)\]\s*$') {
          return [pscustomobject]@{ Ok = $false; Error = ("E_FM_BAD_LIST: malformed inline array '{0}: {1}' in {2}" -f $k, $v, $label); Front = $null; Body = @() }
        }
        $inner = $matches[1].Trim()
        $vals = @()
        if ($inner -ne '') {
          foreach ($el in ($inner -split ',')) {
            $t = Unquote ($el.Trim())
            if ($t -eq '') {
              return [pscustomobject]@{ Ok = $false; Error = ("E_FM_BAD_LIST: empty element in inline array '{0}: {1}' in {2}" -f $k, $v, $label); Front = $null; Body = @() }
            }
            if ($t -match ',') {
              return [pscustomobject]@{ Ok = $false; Error = ("E_FM_BAD_LIST: comma inside element of inline array '{0}: {1}' in {2} (use block list)" -f $k, $v, $label); Front = $null; Body = @() }
            }
            $vals += $t
          }
        }
        $fm[$k] = $vals
        $lastKey = $null
      }
      else { $fm[$k] = @((Unquote $v)); $lastKey = $null }
    }
    $i++
  }
  if ($i -ge $lines.Count) {
    return [pscustomobject]@{ Ok = $false; Error = ("unterminated frontmatter: {0}" -f $label); Front = $null; Body = @() }
  }
  $body = if ($i + 1 -lt $lines.Count) { $lines[($i + 1)..($lines.Count - 1)] } else { @() }
  return [pscustomobject]@{ Ok = $true; Error = ''; Front = $fm; Body = $body }
}

function Read-FrontMatter([string]$path) {
  if (-not (Test-Path -LiteralPath $path)) { Die ("task file not found: {0}" -f $path) 2 }
  $lines = @(Get-Content -LiteralPath $path -Encoding UTF8)
  $r = Read-FrontMatterCore $lines $path
  if (-not $r.Ok) { Die $r.Error 2 }
  return [pscustomobject]@{ Front = $r.Front; Body = $r.Body; Path = $path }
}

# 从 git blob 文本解析（供远端依赖核验与 overview 使用，不落盘）
function Read-TaskText([string]$text, [string]$label) {
  $lines = @($text -split "`r?`n")
  return (Read-FrontMatterCore $lines $label)
}

function Get-Field($fm, [string]$key) {
  if ($fm.Contains($key)) {
    $v = @($fm[$key])
    if ($v.Count -gt 0) { return [string]$v[0] }
  }
  return ''
}
function Get-List($fm, [string]$key) {
  if ($fm.Contains($key)) { return @($fm[$key]) }
  return @()
}
function Format-Value([string]$v) {
  if ($v -eq '') { return '' }
  if ($v -match '^[A-Za-z0-9_./@-]+$') { return $v }
  return '"' + ($v -replace '"', '\"') + '"'
}

function Save-Task($fm, [string[]]$body) {
  $out = New-Object System.Collections.Generic.List[string]
  $out.Add('---')
  foreach ($k in $KEY_ORDER) {
    if (-not $fm.Contains($k)) { continue }
    if ($LIST_KEYS -contains $k) {
      $vals = @($fm[$k] | Where-Object { $_ -ne '' })
      if ($vals.Count -eq 0) { $out.Add(($k + ': []')) }
      else {
        $out.Add(($k + ':'))
        foreach ($v in $vals) { $out.Add('  - ' + (Format-Value ([string]$v))) }
      }
    }
    else {
      $out.Add(($k + ': ' + (Format-Value ([string](@($fm[$k])[0])))))
    }
  }
  $out.Add('---')
  $out.Add('')
  foreach ($b in $body) { $out.Add($b) }
  return ($out -join "`r`n")
}

function Write-TaskFile([string]$path, [string]$text, [string]$tag) {
  if ($DryRun) { Say ("DRYRUN write {0}" -f $path); return }
  [IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding($false)))
}

function Get-AllTasks {
  if (-not (Test-Path -LiteralPath $script:TasksRoot)) { return @() }
  $res = @()
  foreach ($d in Get-ChildItem -LiteralPath $script:TasksRoot -Directory) {
    $p = Join-Path $d.FullName 'TASK.md'
    if (-not (Test-Path -LiteralPath $p)) { continue }
    $t = Read-FrontMatter $p
    $res += [pscustomobject]@{
      Dir       = $d.FullName
      TaskId    = (Get-Field $t.Front 'task_id')
      Status    = (Get-Field $t.Front 'status')
      Result    = (Get-Field $t.Front 'result')
      Executor  = (Get-Field $t.Front 'executor')
      ClaimedBy = (Get-Field $t.Front 'claimed_by')
      Issuer    = (Get-Field $t.Front 'issuer')
      Branch    = (Get-Field $t.Front 'branch')
      Base      = (Get-Field $t.Front 'base_commit')
      SyncMode  = (Get-Field $t.Front 'sync_mode')
      Artifact  = (Get-Field $t.Front 'artifact_sha')
      Receipt   = (Get-Field $t.Front 'receipt_sha')
      HeadSha   = (Get-Field $t.Front 'head_sha')
      Depends   = (Get-List $t.Front 'depends_on')
      Updated   = (Get-Field $t.Front 'updated_at')
      Front     = $t.Front
      Body      = $t.Body
    }
  }
  return $res
}

function New-TaskRef([string]$id) {
  $t = Read-FrontMatter (Get-TaskPath $id)
  return [pscustomobject]@{ TaskId = $id; Status = (Get-Field $t.Front 'status'); Front = $t.Front; Body = $t.Body; Path = $t.Path }
}

function Assert-Role($fm, [string]$asRole, [string]$actor) {
  if ($asRole -eq 'issuer') {
    $iss = Get-Field $fm 'issuer'
    if (-not $iss) { Die 'E_ROLE: task has no issuer -> refuse' 3 }
    if ($iss -ne $actor) { Die ("E_ROLE: issuer is '{0}', caller '{1}' -> refuse (logical role check, not authentication)" -f $iss, $actor) 3 }
  }
  elseif ($asRole -eq 'executor') {
    $ex = Get-Field $fm 'executor'
    if ($ex -ne 'any' -and $ex -ne $actor) { Die ("E_ROLE: executor is '{0}', caller '{1}' -> refuse (logical role check, not authentication)" -f $ex, $actor) 3 }
  }
}

function Assert-Claimer($fm, [string]$actor) {
  $holder = Get-Field $fm 'claimed_by'
  if (-not $holder) { Die ("E_CLAIMER: task not claimed yet (caller '{0}') -> refuse" -f $actor) 3 }
  if ($holder -ne $actor) { Die ("E_CLAIMER: claimed_by is '{0}', caller '{1}' -> refuse (no takeover)" -f $holder, $actor) 3 }
}

function Set-Status($task, [string]$newStatus, [string]$actor, [string]$note, [switch]$SkipTransitionCheck) {
  $cur = $task.Status
  if ($cur -eq $newStatus -and $SkipTransitionCheck) { Say ("status unchanged: {0}" -f $cur); return $task }
  if ($cur -eq $newStatus) { Say ("status unchanged: {0}" -f $cur); return $task }
  if (-not $SkipTransitionCheck) {
    $allowed = @($TRANSITIONS[$cur])
    if (-not ($allowed -contains $newStatus)) {
      Die ("E_STATE: illegal transition {0} -> {1} (allowed: {2})" -f $cur, $newStatus, ($allowed -join ', ')) 3
    }
  }
  $fm = $task.Front
  $fm['status'] = @($newStatus)
  $fm['updated_at'] = @((Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
  $body = New-Object System.Collections.Generic.List[string]
  foreach ($b in $task.Body) { $body.Add($b) }
  $body.Add(("| {0} | {1} | {2} | {3} |" -f (Get-Date).ToString('yyyy-MM-dd HH:mm'), $newStatus, $actor, ($note -replace '\|', '/')))
  Write-TaskFile (Get-TaskPath $task.TaskId) (Save-Task $fm $body) 'status'
  Say ("status: {0} -> {1} ({2})" -f $cur, $newStatus, $actor)
  return $task
}

function New-TaskBody([string]$title) {
  return @(
    ("# {0}" -f $title),
    '',
    '## 目标',
    '',
    ($Objective),
    '',
    '## 范围',
    '',
    ('- 允许写：' + (($AllowedScope -join '、'))),
    ('- 禁止写：' + (($ForbiddenScope -join '、'))),
    '',
    '## 验收标准',
    '',
    '| 编号 | 条目 | 判定方式 |',
    '|---|---|---|',
    '| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |',
    '',
    '## 交付物',
    '',
    ('- ' + (($Deliverables -join "`r`n- "))),
    '',
    '## 状态记录',
    '',
    '| 时间 | 状态 | 执行端 | 备注 |',
    '|---|---|---|---|'
  )
}

# 提交对象存在性 + 祖先关系（无 git 仓库时 fail-closed：exit 4）
function Resolve-CommitChecked([string]$label, [string]$sha) {
  if (-not (Test-GitRepo)) { Die ("E_NO_GIT: {0} cannot be verified (not a git repository: {1})" -f $label, $script:Repo) 4 }
  $full = Resolve-Commit $sha
  if (-not $full) { Die ("E_SHA_MISSING: {0} '{1}' is not a commit in this repository (forged or unpushed?)" -f $label, $sha) 4 }
  return $full
}

# ---------- 2. actions ----------
# show / remote 输出必须是纯 JSON（供机器读取），不要前置横幅
if ($Action -ne 'show' -and $Action -ne 'remote') { Say ("action: {0}" -f $Action) }

$script:actor = if ($Actor) { $Actor } elseif ($ROLE[$Action] -eq 'issuer') { $Issuer } else { $Executor }

switch ($Action) {

  'new' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if ($TaskId -notmatch $ID_RE) { Die ("invalid task id (want e.g. AH-P12-A): {0}" -f $TaskId) 2 }
    if (-not $Objective) { Die '-Objective required' 2 }
    if (-not $BaseCommit) { Die '-BaseCommit required (protocol §9)' 2 }
    if ($BaseCommit -notmatch '^[0-9a-fA-F]{7,40}$') { Die ("-BaseCommit must be a sha: {0}" -f $BaseCommit) 2 }
    if (-not $Issuer) { Die '-Issuer required (E_ROLE: only issuer creates tasks)' 2 }
    $sm = if ($SyncMode) { $SyncMode } else { 'NONE' }
    $dir = Get-TaskDir $TaskId
    if (Test-Path -LiteralPath $dir) { Die ("task already exists: {0}" -f $TaskId) 2 }
    $fm = [ordered]@{
      task_id         = @($TaskId)
      issuer          = @($Issuer)
      executor        = @($Executor)
      objective       = @($Objective)
      base_commit     = @($BaseCommit)
      context_refs    = @()
      allowed_scope   = @($AllowedScope)
      forbidden_scope = @($ForbiddenScope)
      depends_on      = @($DependsOn)
      deliverables    = @($Deliverables)
      acceptance      = @($Acceptance)
      sync_mode       = @($sm)
      status          = @('PENDING')
      result          = @()
      branch          = @($(if ($Branch) { $Branch } else { 'task/' + $TaskId }))
      issue           = @('none')
      supersedes      = @()
      claimed_by      = @()
      claimed_at      = @()
      artifact_sha    = @()
      receipt_sha     = @()
      remote_head_sha = @()
      head_sha        = @()
      updated_at      = @((Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
    }
    $text = Save-Task $fm (New-TaskBody ("{0} · {1}" -f $TaskId, $Objective))
    if ($DryRun) { Say ("DRYRUN create {0}" -f (Join-Path $dir 'TASK.md')) }
    else {
      New-Item -ItemType Directory -Path $dir -Force | Out-Null
      [IO.File]::WriteAllText((Join-Path $dir 'TASK.md'), $text, (New-Object Text.UTF8Encoding($false)))
    }
    Say ("created: {0}" -f (Join-Path $dir 'TASK.md'))
    exit 0
  }

  'claim' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    $task = New-TaskRef $TaskId
    Assert-Role $task.Front 'executor' $script:actor
    $holder = Get-Field $task.Front 'claimed_by'
    if (@('CLAIMED', 'RUNNING', 'SUBMITTED', 'REVIEWING', 'ACCEPTED') -contains $task.Status) {
      if ($holder -eq $script:actor -and $task.Status -ne 'ACCEPTED') { Say ("already claimed by {0} at {1} (no-op)" -f $holder, $task.Status); exit 0 }
      Die ("E_STATE: status {0} claimed_by '{1}' -> refuse (no takeover without issuer)" -f $task.Status, $holder) 3
    }
    if ($holder -and $holder -ne $script:actor) {
      Die ("E_CLAIMER: already claimed by '{0}' at status {1} -> refuse (no takeover without issuer)" -f $holder, $task.Status) 3
    }
    # CHECKPOINT：领取前必须成功同步并回读（NONE 只保证本地协作）
    $sm = Get-Field $task.Front 'sync_mode'
    if ($sm -eq 'CHECKPOINT') {
      if (-not $SyncVerified) { Die 'E_SYNC_REQUIRED: sync_mode=CHECKPOINT -> claim needs -SyncVerified after a successful fetch/pull readback' 3 }
      $br = Get-Field $task.Front 'branch'
      $refName = 'refs/remotes/' + $script:Remote + '/' + ($br -replace '^refs/heads/', '')
      $refSha = Resolve-Commit $refName
      $headSha = Resolve-Commit 'HEAD'
      if (-not $refSha) { Die ("E_SYNC_STALE: no remote-tracking ref '{0}' -> fetch first, then claim" -f $refName) 3 }
      if ($refSha -ne $headSha) { Die ("E_SYNC_STALE: HEAD {0} != {1} {2} -> pull/readback first" -f $headSha, $refName, $refSha) 3 }
      Say ("sync verified: HEAD == {0}" -f $refName)
    }
    $task.Front['claimed_by'] = @($script:actor)
    $task.Front['claimed_at'] = @((Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
    if ($task.Status -eq 'CHANGES_REQUESTED') {
      Say 'rework after CHANGES_REQUESTED: run -Action start'
      Write-TaskFile $task.Path (Save-Task $task.Front $task.Body) 'claim'
      exit 0
    }
    Set-Status $task 'CLAIMED' $script:actor $Note | Out-Null
    exit 0
  }

  'start' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    $task = New-TaskRef $TaskId
    Assert-Role $task.Front 'executor' $script:actor
    Assert-Claimer $task.Front $script:actor
    if (@('CLAIMED', 'CHANGES_REQUESTED') -notcontains $task.Status) {
      Die ("E_STATE: start requires CLAIMED/CHANGES_REQUESTED (now {0})" -f $task.Status) 3
    }
    $deps = Get-List $task.Front 'depends_on'
    $syncMode = Get-Field $task.Front 'sync_mode'
    if ($syncMode -eq 'CHECKPOINT') {
      # AC-1（AH-DEP-01）：CHECKPOINT 任务的依赖一律以唯一批准远端 task/<dep> 最新固定提交为准。
      # 本地工作树的依赖 TASK.md 只是陈旧快照，缺失/过期不阻塞；远端缺失/未知/非终态/字段不符 fail-closed。
      if (-not (Test-GitRepo)) { Die ("E_NO_GIT: CHECKPOINT dependency check requires a git repository: {0}" -f $script:Repo) 2 }
      $tasksRel = Get-RepoRelPath $script:TasksRoot
      if ($deps) {
        $approved = 'https://github.com/morerketoko/ai-hub-collaboration.git'
        if ($script:Remote -cne 'origin') { Die 'E_DEP_ORIGIN: expected origin' 3 }
        foreach ($argsList in @(@('remote','get-url','--all','origin'), @('remote','get-url','--push','--all','origin'))) {
          $urls = Invoke-GitOut $argsList
          if ($urls.Code -ne 0 -or $urls.Out.Count -ne 1 -or $urls.Out[0] -cne $approved) { Die 'E_DEP_ORIGIN: expected exactly one approved fetch and push URL' 3 }
        }
      }
      foreach ($d in $deps) {
        if ($d -notmatch '\A[A-Za-z0-9][A-Za-z0-9_-]*\z') { Die 'E_DEP_ID: invalid dependency id' 3 }
        $ls = Invoke-GitOut @('ls-remote', '--heads', $script:Remote, ('refs/heads/task/' + $d))
        if ($ls.Code -ne 0) { Die ("E_DEP_REMOTE: ls-remote {0} task/{1} failed" -f $script:Remote, $d) 3 }
        $depHead = $null
        foreach ($line in @($ls.Out)) {
          if (-not $line) { continue }
          $parts = $line -split "`t"
          if ($parts.Count -ge 2 -and $parts[1].Trim() -eq ('refs/heads/task/' + $d)) { $depHead = $parts[0].Trim(); break }
        }
        if (-not $depHead) { Die ("E_DEP_REMOTE: dependency task/{0} not found on remote '{1}' -> BLOCKED-BY-DEP" -f $d, $script:Remote) 3 }
        # 固定读取远端批准版本：拉到任务专用临时 ref（不碰 origin/* 跟踪引用；--force 保证重复执行幂等）
        if ($DryRun) {
          if ((Resolve-Commit $depHead) -cne $depHead) { Die 'E_DEP_CACHE: remote head not cached; dry run cannot verify' 3 }
        } else {
          $ft = Invoke-GitOut @('fetch', '--no-tags', '--refmap=', '--force', $script:Remote, ('refs/heads/task/' + $d + ':refs/taskctl-dep/' + $d))
          if ($ft.Code -ne 0 -or (Resolve-Commit ('refs/taskctl-dep/' + $d)) -cne $depHead) { Die 'E_DEP_REMOTE: fetch failed or remote changed during verification' 3 }
        }
        $rel = if ($tasksRel) { $tasksRel + '/' + $d + '/TASK.md' } else { '.ai/tasks/' + $d + '/TASK.md' }
        $has = Invoke-GitOut @('cat-file', '-e', ($depHead + ':' + $rel))
        if ($has.Code -ne 0) { Die ("E_DEP_TASKFILE: {0} lacks {1} -> BLOCKED-BY-DEP" -f $depHead.Substring(0, 8), $rel) 3 }
        $blob = Invoke-GitOut @('cat-file', 'blob', ($depHead + ':' + $rel))
        if ($blob.Code -ne 0) { Die ("E_DEP_TASKFILE: cannot read {0}:{1}" -f $depHead.Substring(0, 8), $rel) 3 }
        $parsed = Read-TaskText (@($blob.Out) -join "`n") $rel
        if (-not $parsed.Ok) { Die ("E_DEP_PARSE: {0}" -f $parsed.Error) 3 }
        $rid = Get-Field $parsed.Front 'task_id'
        if ($rid -ne $d) { Die ("E_DEP_ID: remote task/{0} package declares task_id '{1}' -> refuse" -f $d, $rid) 3 }
        $rs = Get-Field $parsed.Front 'status'
        if ($rs -ne 'ACCEPTED') { Die ("E_DEP_STATE: remote task/{0} status={1} (need ACCEPTED) -> BLOCKED-BY-DEP" -f $d, $rs) 3 }
        $depArt = Get-Field $parsed.Front 'artifact_sha'
        if (-not $depArt) { Die ("E_DEP_FIELD: remote task/{0} has no artifact_sha -> cannot verify approved artifact" -f $d) 3 }
        $base = Get-Field $parsed.Front 'base_commit'
        if ($depArt -cnotmatch '\A[0-9a-f]{40}\z' -or $base -cnotmatch '\A[0-9a-f]{40}\z' -or $base -eq $depArt) { Die 'E_DEP_ARTIFACT: expected distinct fixed base and artifact commits' 3 }
        $full = Resolve-Commit $depArt
        if ($full -cne $depArt) { Die 'E_DEP_ARTIFACT: fixed artifact commit unavailable' 3 }
        if (-not (Test-Ancestor $full $depHead)) { Die ("E_DEP_ANCESTRY: depends_on '{0}' artifact {1} is not an ancestor of remote head {2}" -f $d, $depArt, $depHead.Substring(0, 8)) 3 }
        Say ("dep ok: task/{0} ACCEPTED at {1} (artifact {2})" -f $d, $depHead.Substring(0, 8), $depArt.Substring(0, 8))
      }
    }
    else {
      # NONE 及历史任务：保持原有本地语义（AC-2 不变）
      foreach ($d in $deps) {
        $dp = Get-TaskPath $d
        if (-not (Test-Path -LiteralPath $dp)) { Die ("E_DEP: depends_on '{0}' not found -> BLOCKED-BY-DEP" -f $d) 3 }
        $df = Read-FrontMatter $dp
        $ds = Get-Field $df.Front 'status'
        if ($ds -ne 'ACCEPTED') { Die ("E_DEP: depends_on '{0}' status={1} (need ACCEPTED) -> BLOCKED-BY-DEP" -f $d, $ds) 3 }
        # 依赖必须读已批准版本：工作区脏文件不算批准版本
        if (Test-GitRepo) {
          $rel = Get-RepoRelPath $dp
          if ($rel) {
            $dirty = Invoke-GitOut @('status', '--porcelain', '--', $rel)
            if ($dirty.Code -eq 0 -and (@($dirty.Out | Where-Object { $_ }).Count -gt 0)) {
              Die ("E_DEP_DIRTY: depends_on '{0}' has uncommitted changes -> read the approved (committed) version first" -f $d) 3
            }
          }
          $depArt = Get-Field $df.Front 'artifact_sha'
          if ($depArt) {
            $full = Resolve-Commit $depArt
            if (-not $full) { Die ("E_DEP_ARTIFACT: depends_on '{0}' approved artifact {1} is not present locally" -f $d, $depArt) 3 }
          }
        }
      }
    }
    Set-Status $task 'RUNNING' $script:actor $Note | Out-Null
    exit 0
  }

  'submit' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if ($RESULTS -notcontains $Result) { Die ("-Result must be one of: {0}" -f ($RESULTS -join ', ')) 2 }
    $artifactIn = if ($ArtifactSha) { $ArtifactSha } elseif ($HeadSha) { $HeadSha } else { '' }
    if (-not $artifactIn) { Die '-ArtifactSha required (legacy -HeadSha is accepted as an alias, protocol §9)' 2 }
    if ($artifactIn -notmatch '^[0-9a-fA-F]{7,64}$') { Die ("-ArtifactSha must be a sha: {0}" -f $artifactIn) 2 }
    if ($ReceiptSha -and $ReceiptSha -notmatch '^[0-9a-fA-F]{7,64}$') { Die ("-ReceiptSha must be a sha: {0}" -f $ReceiptSha) 2 }
    $task = New-TaskRef $TaskId
    Assert-Role $task.Front 'executor' $script:actor
    Assert-Claimer $task.Front $script:actor
    if ($task.Status -ne 'RUNNING') { Die ("E_STATE: submit requires RUNNING (now {0}); start first" -f $task.Status) 3 }

    $receiptPath = Join-Path (Get-TaskDir $TaskId) 'RECEIPT.md'
    if (-not (Test-Path -LiteralPath $receiptPath)) {
      Die ("E_RECEIPT: RECEIPT.md missing: copy protocols/templates/RECEIPT.md to {0} and fill it first" -f $receiptPath) 2
    }

    # ---- 先校验，后改状态 ----
    $artifactFull = Resolve-CommitChecked 'artifact_sha' $artifactIn
    $baseFull = Resolve-Commit (Get-Field $task.Front 'base_commit')
    if ($baseFull -and $artifactFull -eq $baseFull) { Die 'E_SHA_SELF: artifact_sha == base_commit (no deliverables in that commit)' 4 }
    $headFull = Resolve-Commit 'HEAD'
    if ($headFull -and -not (Test-Ancestor $artifactFull $headFull)) {
      Die ("E_NOT_ANCESTOR: artifact {0} is not an ancestor of HEAD {1} (deliverable not on this delivery branch)" -f $artifactFull, $headFull) 4
    }

    $rf = Read-FrontMatter $receiptPath
    $rtid = Get-Field $rf.Front 'task_id'
    if ($rtid -ne $TaskId) { Die ("E_RECEIPT_FIELD: receipt task_id '{0}' != '{1}'" -f $rtid, $TaskId) 4 }
    $rresult = Get-Field $rf.Front 'result'
    if ($rresult -ne $Result) { Die ("E_RECEIPT_FIELD: receipt result '{0}' != -Result '{1}'" -f $rresult, $Result) 4 }
    $rexec = Get-Field $rf.Front 'executor'
    if ($rexec -and $rexec -ne $script:actor) { Die ("E_RECEIPT_FIELD: receipt executor '{0}' != caller '{1}'" -f $rexec, $script:actor) 4 }
    $rbr = Get-Field $rf.Front 'branch'
    $tbr = Get-Field $task.Front 'branch'
    if ($rbr -and $tbr -and $rbr -ne $tbr) { Die ("E_RECEIPT_FIELD: receipt branch '{0}' != task branch '{1}'" -f $rbr, $tbr) 4 }
    if ($rf.Front.Contains('receipt_sha')) { Die 'E_SELF_REF: receipt_sha must not appear inside RECEIPT.md (it cannot contain its own commit; record it in TASK.md)' 4 }
    $rArt = if (Get-Field $rf.Front 'artifact_sha') { Get-Field $rf.Front 'artifact_sha' } else { Get-Field $rf.Front 'head_sha' }
    if (-not $rArt) { Die 'E_RECEIPT_FIELD: receipt needs artifact_sha (or legacy head_sha)' 4 }
    $rArtFull = Resolve-Commit $rArt
    if (-not $rArtFull) { Die ("E_RECEIPT_FIELD: receipt artifact_sha '{0}' is not a commit here" -f $rArt) 4 }
    if ($rArtFull -ne $artifactFull) { Die ("E_RECEIPT_FIELD: receipt artifact_sha {0} != -ArtifactSha {1}" -f $rArtFull, $artifactFull) 4 }

    $receiptFull = ''
    if ($ReceiptSha) {
      $receiptFull = Resolve-CommitChecked 'receipt_sha' $ReceiptSha
      $relReceipt = Get-RepoRelPath $receiptPath
      if (-not $relReceipt) { Die ("E_RECEIPT_PATH: receipt {0} is outside repo {1} -> cannot bind receipt_sha" -f $receiptPath, $script:Repo) 4 }
      if (-not (Test-CommitHasPath $receiptFull $relReceipt)) { Die ("E_RECEIPT_SHA: commit {0} does not contain {1}" -f $receiptFull, $relReceipt) 4 }
      if (-not (Test-Ancestor $artifactFull $receiptFull)) { Die ("E_NOT_ANCESTOR: artifact {0} is not an ancestor of receipt commit {1}" -f $artifactFull, $receiptFull) 4 }
      if ($headFull -and -not (Test-Ancestor $receiptFull $headFull)) { Die ("E_NOT_ANCESTOR: receipt commit {0} is not an ancestor of HEAD {1} (commit the receipt first)" -f $receiptFull, $headFull) 4 }
      $tip = Get-CommitTouchingPath $relReceipt
      $blobAt = Get-BlobAtCommit $receiptFull $relReceipt
      $blobNow = Get-BlobOfFile $receiptPath
      if (-not $blobAt -or -not $blobNow -or $blobAt -ne $blobNow) {
        Die ("E_RECEIPT_STALE: receipt_sha {0} carries a different RECEIPT.md blob than the working copy (tip touching commit={1}); commit the final receipt and record that commit" -f $receiptFull, $tip) 4
      }
    }
    $remoteFull = ''
    if ($RemoteHeadSha) {
      if ($RemoteHeadSha -notmatch '^[0-9a-fA-F]{7,64}$') { Die ("-RemoteHeadSha must be a sha: {0}" -f $RemoteHeadSha) 2 }
      $remoteFull = $RemoteHeadSha.ToLower()
    }

    $task.Front['result'] = @($Result)
    $task.Front['artifact_sha'] = @($artifactFull)
    $task.Front['head_sha'] = @($artifactFull)
    if ($receiptFull) { $task.Front['receipt_sha'] = @($receiptFull) }
    if ($remoteFull) { $task.Front['remote_head_sha'] = @($remoteFull) }
    Set-Status $task 'SUBMITTED' $script:actor $Note | Out-Null
    Say ("artifact_sha: {0}" -f $artifactFull)
    if ($receiptFull) { Say ("receipt_sha:  {0} (recorded in TASK.md, not in RECEIPT.md)" -f $receiptFull) }
    Say ("receipt:      {0}" -f $receiptPath)
    exit 0
  }

  'review' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if (@('ACCEPTED', 'CHANGES_REQUESTED', 'BLOCKED') -notcontains $Verdict) { Die '-Verdict must be ACCEPTED|CHANGES_REQUESTED|BLOCKED' 2 }
    $task = New-TaskRef $TaskId
    Assert-Role $task.Front 'issuer' $script:actor
    if (@('SUBMITTED', 'REVIEWING') -notcontains $task.Status) {
      Die ("E_STATE: review requires SUBMITTED/REVIEWING (now {0})" -f $task.Status) 3
    }
    $artifact = Get-Field $task.Front 'artifact_sha'
    $rpath = Join-Path (Get-TaskDir $TaskId) 'REVIEW.md'
    $rtext = @(
      '---',
      ('task_id: ' + $TaskId),
      ('reviewer: ' + $Issuer),
      ('verdict: ' + $Verdict),
      ('result_confirmed: ' + (Get-Field $task.Front 'result')),
      ('artifact_sha: ' + $artifact),
      ('reviewed_at: ' + (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')),
      '---',
      '',
      ('# {0} 审查' -f $TaskId),
      '',
      '## 结论',
      '',
      ($Verdict + '：' + $Note),
      '',
      '## 修改意见',
      '',
      '- （CHANGES_REQUESTED 时逐条列出）',
      ''
    ) -join "`r`n"
    Write-TaskFile $rpath $rtext 'review'
    Set-Status $task $Verdict $script:actor $Note | Out-Null
    Say ("review: {0}" -f $rpath)
    exit 0
  }

  # accept / changes 走同一实现，并传播 -DryRun（不再二次起进程，避免退出码退化）
  'accept' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    $Verdict = 'ACCEPTED'
    $task = New-TaskRef $TaskId
    Assert-Role $task.Front 'issuer' $script:actor
    if (@('SUBMITTED', 'REVIEWING') -notcontains $task.Status) {
      Die ("E_STATE: accept requires SUBMITTED/REVIEWING (now {0})" -f $task.Status) 3
    }
    $rpath = Join-Path (Get-TaskDir $TaskId) 'REVIEW.md'
    $rtext = @(
      '---', ('task_id: ' + $TaskId), ('reviewer: ' + $Issuer), 'verdict: ACCEPTED',
      ('result_confirmed: ' + (Get-Field $task.Front 'result')),
      ('artifact_sha: ' + (Get-Field $task.Front 'artifact_sha')),
      ('reviewed_at: ' + (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')), '---', '',
      ('# {0} 审查' -f $TaskId), '', '## 结论', '', ('ACCEPTED：' + $Note), ''
    ) -join "`r`n"
    Write-TaskFile $rpath $rtext 'accept'
    Set-Status $task 'ACCEPTED' $script:actor $Note | Out-Null
    Say ("review: {0}" -f $rpath)
    exit 0
  }

  'changes' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    $Verdict = 'CHANGES_REQUESTED'
    $task = New-TaskRef $TaskId
    Assert-Role $task.Front 'issuer' $script:actor
    if (@('SUBMITTED', 'REVIEWING') -notcontains $task.Status) {
      Die ("E_STATE: changes requires SUBMITTED/REVIEWING (now {0})" -f $task.Status) 3
    }
    $rpath = Join-Path (Get-TaskDir $TaskId) 'REVIEW.md'
    $rtext = @(
      '---', ('task_id: ' + $TaskId), ('reviewer: ' + $Issuer), 'verdict: CHANGES_REQUESTED',
      ('result_confirmed: ' + (Get-Field $task.Front 'result')),
      ('artifact_sha: ' + (Get-Field $task.Front 'artifact_sha')),
      ('reviewed_at: ' + (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')), '---', '',
      ('# {0} 审查' -f $TaskId), '', '## 结论', '', ('CHANGES_REQUESTED：' + $Note), '',
      '## 修改意见', '', '- （逐条列出）', ''
    ) -join "`r`n"
    Write-TaskFile $rpath $rtext 'changes'
    Set-Status $task 'CHANGES_REQUESTED' $script:actor $Note | Out-Null
    Say ("review: {0}" -f $rpath)
    exit 0
  }

  'block' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if (-not $Note) { Die '-Note required (state the unblock condition)' 2 }
    $task = New-TaskRef $TaskId
    if ($task.Status -eq 'ACCEPTED') { Die 'E_STATE: ACCEPTED is terminal (no BLOCKED)' 3 }
    Set-Status $task 'BLOCKED' $script:actor $Note | Out-Null
    exit 0
  }

  'show' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    $t = Read-FrontMatter (Get-TaskPath $TaskId)
    $obj = [ordered]@{}
    foreach ($k in $KEY_ORDER) { if ($t.Front.Contains($k)) { $obj[$k] = @($t.Front[$k]) } }
    $obj['body_lines'] = @($t.Body).Count
    $obj | ConvertTo-Json -Depth 4
    exit 0
  }

  'remote' {
    # 按任务 ID 直接定位远端 task/<id>；也可枚举全部远程任务分支发现待办（不局限 main）
    if (-not (Test-GitRepo)) { Die ("E_NO_GIT: not a git repository: {0}" -f $script:Repo) 2 }
    $pattern = if ($TaskId) { 'refs/heads/task/' + $TaskId } else { 'refs/heads/task/*' }
    $r = Invoke-GitOut @('ls-remote', '--heads', $script:Remote, $pattern)
    if ($r.Code -ne 0) { Die ("E_REMOTE: ls-remote {0} {1} failed" -f $script:Remote, $pattern) 2 }
    $items = @()
    foreach ($line in @($r.Out)) {
      if (-not $line) { continue }
      $parts = $line -split "`t"
      if ($parts.Count -lt 2) { continue }
      $sha = $parts[0].Trim()
      $ref = $parts[1].Trim()
      if ($ref -notmatch '^refs/heads/task/(.+)$') { continue }
      $tid = $matches[1]
      $items += [ordered]@{ task_id = $tid; ref = $ref; sha = $sha }
    }
    $obj = [ordered]@{
      remote = $script:Remote
      pattern = $pattern
      count = @($items).Count
      tasks = @($items)
      lookup = $(if ($TaskId) { $(if (@($items).Count -gt 0) { 'FOUND' } else { 'NOT_FOUND' }) } else { 'LIST' })
    }
    if ($Overview) {
      # AC-3（AH-DEP-01）：只读全局任务摘要——逐远端 task/* 读各自 TASK.md 固定头，
      # 历史任务/缺 TASK 显式标记 legacy，绝不以任何单分支 index 当全局；只写 stdout，不写 index.json。
      $of = Invoke-GitOut @('fetch', '--no-tags', '--force', $script:Remote, '+refs/heads/task/*:refs/taskctl-overview/*')
      if ($of.Code -ne 0) { Die ("E_REMOTE: overview fetch from {0} failed" -f $script:Remote) 2 }
      $tasksRel = Get-RepoRelPath $script:TasksRoot
      $detail = @()
      foreach ($it in @($items)) {
        $rel = if ($tasksRel) { $tasksRel + '/' + $it.task_id + '/TASK.md' } else { '.ai/tasks/' + $it.task_id + '/TASK.md' }
        $row = [ordered]@{ task_id = $it.task_id; ref = $it.ref; head = $it.sha }
        $has = Invoke-GitOut @('cat-file', '-e', ($it.sha + ':' + $rel))
        if ($has.Code -ne 0) {
          $row['read'] = 'NO_TASK'; $row['legacy'] = $true
        }
        else {
          $blob = Invoke-GitOut @('cat-file', 'blob', ($it.sha + ':' + $rel))
          $parsed = if ($blob.Code -eq 0) { Read-TaskText (@($blob.Out) -join "`n") $rel } else { [pscustomobject]@{ Ok = $false; Error = 'blob read failed' } }
          if ($parsed.Ok) {
            $row['read'] = 'OK'; $row['legacy'] = $false
            foreach ($k in @('task_id', 'status', 'result', 'executor', 'claimed_by', 'branch', 'base_commit', 'sync_mode', 'artifact_sha', 'head_sha', 'receipt_sha', 'remote_head_sha', 'updated_at')) {
              $v = Get-Field $parsed.Front $k
              if ($v) { $row[$k] = $v }
            }
          }
          else { $row['read'] = 'PARSE_ERROR'; $row['legacy'] = $false; $row['error'] = $parsed.Error }
        }
        $detail += $row
      }
      $out = [ordered]@{
        remote = $script:Remote
        generated_at = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')
        count = @($detail).Count
        tasks = @($detail)
      }
      $out | ConvertTo-Json -Depth 5
      # 清理临时 overview refs（尽力而为，失败不影响输出）
      foreach ($it in @($items)) { $null = Invoke-GitOut @('update-ref', '-d', ('refs/taskctl-overview/' + $it.task_id)) }
      exit 0
    }
    $obj | ConvertTo-Json -Depth 4
    if ($TaskId -and @($items).Count -eq 0) { exit 2 }
    exit 0
  }

  'index' {
    $all = @(Get-AllTasks)
    $items = @()
    foreach ($t in $all) {
      $items += [ordered]@{
        task_id     = $t.TaskId
        status      = $t.Status
        result      = $t.Result
        issuer      = $t.Issuer
        executor    = $t.Executor
        claimed_by  = $t.ClaimedBy
        base        = $t.Base
        branch      = $t.Branch
        artifact_sha = $t.Artifact
        receipt_sha = $t.Receipt
        updated     = $t.Updated
      }
    }
    # 索引里不放本地绝对路径（仓库公开）
    $relRoot = '.'
    if (Test-Path -LiteralPath $script:TasksRoot) {
      $abs = (Resolve-Path -LiteralPath $script:TasksRoot).Path
      $rootFull = (Resolve-Path -LiteralPath $script:Repo).Path.TrimEnd('\', '/')
      if ($abs.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
        $relRoot = (($abs.Substring($rootFull.Length).TrimStart('\', '/')) -replace '\\', '/')
        if (-not $relRoot) { $relRoot = '.' }
      }
      else { $relRoot = Split-Path -Leaf $abs }
    }
    $idx = [ordered]@{
      schema_version = '1.2'
      generated_at   = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')
      root           = $relRoot
      count          = $items.Count
      by_status      = @{}
      tasks          = @($items)
    }
    foreach ($s in $STATUSES) { $idx.by_status[$s] = @($items | Where-Object { $_.status -eq $s }).Count }
    $path = Join-Path $script:TasksRoot 'index.json'
    $json = $idx | ConvertTo-Json -Depth 5
    if ($DryRun) { Say ("DRYRUN write {0}" -f $path) }
    else {
      if (-not (Test-Path -LiteralPath $script:TasksRoot)) { New-Item -ItemType Directory -Path $script:TasksRoot -Force | Out-Null }
      [IO.File]::WriteAllText($path, $json, (New-Object Text.UTF8Encoding($false)))
    }
    Say ("index: {0} task(s) -> {1}" -f $items.Count, $path)
    exit 0
  }

  'validate' {
    $issues = New-Object System.Collections.Generic.List[string]
    $warns = New-Object System.Collections.Generic.List[string]
    $all = @(Get-AllTasks)
    if ($all.Count -eq 0) { Say 'validate: no tasks'; exit 0 }
    $hasGit = Test-GitRepo
    if (-not $hasGit) { $warns.Add('no git repository at -Repo: SHA existence/ancestry checks skipped') }
    $byId = @{}
    foreach ($t in $all) { if ($t.TaskId) { $byId[$t.TaskId] = $t } }
    foreach ($t in $all) {
      $id = $t.TaskId
      if (-not $id) { $issues.Add(('{0}: missing task_id' -f $t.Dir)); continue }
      if ($id -notmatch $ID_RE) { $issues.Add(('{0}: bad task_id format' -f $id)) }
      if (-not $t.Front.Contains('issuer') -or -not $t.Issuer) { $issues.Add(('{0}: missing issuer' -f $id)) }
      if (-not $t.Executor) { $issues.Add(('{0}: missing executor' -f $id)) }
      if (-not $t.Base) {
        if ($t.Status -eq 'ACCEPTED') { $warns.Add(('{0}: legacy task without base_commit (v1.0 default)' -f $id)) }
        else { $issues.Add(('{0}: missing base_commit' -f $id)) }
      }
      if (-not $t.Branch) {
        if ($t.Status -eq 'ACCEPTED') { $warns.Add(('{0}: legacy task without branch (v1.0 default)' -f $id)) }
        else { $issues.Add(('{0}: missing branch' -f $id)) }
      }
      elseif ($t.Branch -notmatch '^task/') { $issues.Add(('{0}: branch must be task/<id>' -f $id)) }
      if ($STATUSES -notcontains $t.Status) { $issues.Add(('{0}: bad status {1}' -f $id, $t.Status)) }
      if ($t.Result -and ($RESULTS -notcontains $t.Result)) { $issues.Add(('{0}: bad result {1}' -f $id, $t.Result)) }
      if ($t.SyncMode -and @('NONE', 'CHECKPOINT') -notcontains $t.SyncMode) { $issues.Add(('{0}: bad sync_mode {1}' -f $id, $t.SyncMode)) }
      foreach ($d in @($t.Depends)) {
        if (-not $byId.ContainsKey($d)) { $issues.Add(('{0}: depends_on {1} missing' -f $id, $d)) }
      }

      # ---- 三 SHA 模型 ----
      if ($t.Artifact -and $t.HeadSha -and $t.Artifact -ne $t.HeadSha) {
        $issues.Add(('{0}: artifact_sha {1} != head_sha alias {2}' -f $id, $t.Artifact, $t.HeadSha))
      }
      foreach ($pair in @(@('artifact_sha', $t.Artifact), @('receipt_sha', $t.Receipt), @('remote_head_sha', $t.Front['remote_head_sha']))) {
        $label = $pair[0]
        $val = [string](@($pair[1])[0])
        if (-not $val) { continue }
        if ($val -notmatch '^[0-9a-fA-F]{7,64}$') { $issues.Add(('{0}: {1} not a sha ("{2}")' -f $id, $label, $val)); continue }
        if ($hasGit) {
          $full = Resolve-Commit $val
          if (-not $full) { $issues.Add(('{0}: {1} {2} not present in repo' -f $id, $label, $val)) }
          elseif ($label -ne 'remote_head_sha') {
            $headFull = Resolve-Commit 'HEAD'
            if ($headFull -and -not (Test-Ancestor $full $headFull)) { $issues.Add(('{0}: {1} {2} is not an ancestor of HEAD' -f $id, $label, $full)) }
          }
        }
      }
      $needReceipt = (@('SUBMITTED', 'REVIEWING') -contains $t.Status)
      if ($t.Status -eq 'ACCEPTED' -and ($t.HeadSha -or $t.Artifact)) { $needReceipt = $true }
      if (@('SUBMITTED', 'REVIEWING', 'ACCEPTED') -contains $t.Status -and -not ($t.Artifact -or $t.HeadSha)) {
        if ($t.Status -eq 'ACCEPTED' -and -not $t.Base) { $warns.Add(('{0}: legacy ACCEPTED without artifact_sha' -f $id)) }
        else { $issues.Add(('{0}: status {1} without artifact_sha/head_sha' -f $id, $t.Status)) }
      }
      if ($needReceipt) {
        $rp = Join-Path $t.Dir 'RECEIPT.md'
        if (-not (Test-Path -LiteralPath $rp)) {
          if ($t.Status -eq 'ACCEPTED' -and -not $t.Base) { $warns.Add(('{0}: legacy ACCEPTED without RECEIPT.md' -f $id)) }
          else { $issues.Add(('{0}: status {1} without RECEIPT.md' -f $id, $t.Status)) }
        }
        else {
          $rf = Read-FrontMatter $rp
          if ($rf.Front.Contains('receipt_sha')) { $issues.Add(('{0}: RECEIPT.md declares receipt_sha (self-reference forbidden; record it in TASK.md)' -f $id)) }
          $rArt = if (Get-Field $rf.Front 'artifact_sha') { Get-Field $rf.Front 'artifact_sha' } else { Get-Field $rf.Front 'head_sha' }
          $tArt = if ($t.Artifact) { $t.Artifact } else { $t.HeadSha }
          if ($rArt -and $tArt) {
            if ($hasGit) {
              $a = Resolve-Commit $rArt; $b = Resolve-Commit $tArt
              if ($a -and $b -and $a -ne $b) { $issues.Add(('{0}: receipt artifact_sha {1} != task artifact_sha {2}' -f $id, $a, $b)) }
            }
            elseif ($rArt -ne $tArt) { $issues.Add(('{0}: receipt artifact_sha {1} != task artifact_sha {2}' -f $id, $rArt, $tArt)) }
          }
          if ($t.Receipt -and $hasGit) {
            $rel = Get-RepoRelPath $rp
            if ($rel) {
              $rfull = Resolve-Commit $t.Receipt
              if ($rfull -and -not (Test-CommitHasPath $rfull $rel)) { $issues.Add(('{0}: receipt_sha {1} does not contain RECEIPT.md' -f $id, $rfull)) }
              $blobAt = Get-BlobAtCommit $rfull $rel
              $blobNow = Get-BlobOfFile $rp
              if ($rfull -and $blobAt -and $blobNow -and $blobAt -ne $blobNow) {
                $tip = Get-CommitTouchingPath $rel
                $issues.Add(('{0}: receipt_sha {1} holds a stale RECEIPT.md blob (tip touching commit={2})' -f $id, $rfull, $tip))
              }
            }
          }
        }
      }
      if ($t.Status -eq 'ACCEPTED' -and @('PASS', 'PARTIAL', 'FAIL') -notcontains $t.Result) {
        $issues.Add(('{0}: ACCEPTED needs result PASS/PARTIAL/FAIL (now "{1}")' -f $id, $t.Result))
      }
    }
    foreach ($w in $warns) { Write-Output ('WARN: ' + $w) }
    foreach ($i in $issues) { Write-Output ('INVALID: ' + $i) }
    Say ("validate: {0} task(s), {1} issue(s)" -f $all.Count, $issues.Count)
    if ($issues.Count -gt 0) { exit 4 }
    Say 'RESULT: VALID'
    exit 0
  }
}

Die ("unknown action: {0}" -f $Action) 2
