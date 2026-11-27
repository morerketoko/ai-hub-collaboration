#requires -Version 5.1
<#
.SYNOPSIS
  AI-Hub 任务状态机工具（EXECUTION_PROTOCOL v1.1 §9–§12）。
.DESCRIPTION
  管理协作仓库 `.ai/tasks/<task-id>/` 下的 TASK.md / RECEIPT.md / REVIEW.md 与 index.json。
  只做四件事：建任务、领取/流转状态、校验任务包完整性、生成索引。
  不联网、不调 GitHub API、不碰 git 索引；Issue 是可选镜像（见协议 §11）。
.DESCRIPTION
  状态机：PENDING→CLAIMED→RUNNING→SUBMITTED→{REVIEWING}→ACCEPTED|CHANGES_REQUESTED；任一方可置 BLOCKED。
  status（流程）与 result（验收结果 PASS/PARTIAL/FAIL/BLOCKED）分开存储，互不覆盖。
.PARAMETER Root
  任务根目录，默认 <repo>/.ai/tasks。
.EXAMPLE
  taskctl.ps1 -Action new -TaskId AH-P00-X -Objective "示例" -BaseCommit 0c80361
.EXAMPLE
  taskctl.ps1 -Action claim -TaskId AH-P00-X -Executor doubao
.EXAMPLE
  taskctl.ps1 -Action submit -TaskId AH-P00-X -Result PASS -HeadSha <sha>
.EXAMPLE
  taskctl.ps1 -Action validate
.NOTES
  Exit: 0 OK / 2 ERROR(用法/文件) / 3 REFUSED(状态转移或领取冲突) / 4 INVALID(校验不通过)
#>
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('new', 'claim', 'start', 'submit', 'review', 'accept', 'changes', 'block', 'show', 'index', 'validate')]
  [string]$Action,

  [string]$TaskId = '',
  [string]$Root = '',
  [string]$Repo = '',
  [string]$Executor = 'doubao',
  [string]$Issuer = 'chatgpt',
  [string]$Objective = '',
  [string]$BaseCommit = '',
  [string]$Branch = '',
  [string[]]$AllowedScope = @(),
  [string[]]$ForbiddenScope = @(),
  [string[]]$Acceptance = @(),
  [string[]]$DependsOn = @(),
  [string[]]$Deliverables = @(),
  [string]$Result = '',
  [string]$Verdict = '',
  [string]$Note = '',
  [string]$HeadSha = '',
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
$tasksRoot = if ($Root) { $Root } else { Join-Path $script:Repo '.ai/tasks' }
$script:TasksRoot = $tasksRoot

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
  'issue', 'supersedes', 'claimed_by', 'claimed_at', 'head_sha', 'updated_at')
$LIST_KEYS = @('context_refs', 'allowed_scope', 'forbidden_scope', 'depends_on', 'deliverables', 'acceptance')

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

function Read-FrontMatter([string]$path) {
  if (-not (Test-Path -LiteralPath $path)) { Die ("task file not found: {0}" -f $path) 2 }
  $lines = @(Get-Content -LiteralPath $path -Encoding UTF8)
  if ($lines.Count -lt 3 -or $lines[0].Trim() -ne '---') { Die ("no frontmatter: {0}" -f $path) 2 }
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
      $v = Unquote ($matches[2].Trim())
      if ($v -eq '' -or $v -eq '[]') { $fm[$k] = @(); $lastKey = $k }
      else { $fm[$k] = @($v); $lastKey = $null }
    }
    $i++
  }
  if ($i -ge $lines.Count) { Die ("unterminated frontmatter: {0}" -f $path) 2 }
  $body = if ($i + 1 -lt $lines.Count) { $lines[($i + 1)..($lines.Count - 1)] } else { @() }
  return [pscustomobject]@{ Front = $fm; Body = $body; Path = $path }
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

function Update-Field($fm, $key, $value) {
  if ($value -eq '' -or $null -eq $value) { $fm.Remove($key) } else { $fm[$key] = @($value) }
}

function Get-AllTasks {
  if (-not (Test-Path -LiteralPath $script:TasksRoot)) { return @() }
  $res = @()
  foreach ($d in Get-ChildItem -LiteralPath $script:TasksRoot -Directory) {
    $p = Join-Path $d.FullName 'TASK.md'
    if (-not (Test-Path -LiteralPath $p)) { continue }
    $t = Read-FrontMatter $p
    $res += [pscustomobject]@{
      Dir      = $d.FullName
      TaskId   = (Get-Field $t.Front 'task_id')
      Status   = (Get-Field $t.Front 'status')
      Result   = (Get-Field $t.Front 'result')
      Executor = (Get-Field $t.Front 'executor')
      ClaimedBy = (Get-Field $t.Front 'claimed_by')
      Issuer   = (Get-Field $t.Front 'issuer')
      Branch   = (Get-Field $t.Front 'branch')
      Base     = (Get-Field $t.Front 'base_commit')
      Depends  = (Get-List $t.Front 'depends_on')
      Updated  = (Get-Field $t.Front 'updated_at')
      Front    = $t.Front
      Body     = $t.Body
    }
  }
  return $res
}

function Set-Status($task, [string]$newStatus, [string]$actor, [string]$note) {
  $cur = $task.Status
  if ($cur -eq $newStatus) { Say ("status unchanged: {0}" -f $cur); return $task }
  $allowed = @($TRANSITIONS[$cur])
  if (-not ($allowed -contains $newStatus)) {
    Die ("illegal transition {0} -> {1} (allowed: {2})" -f $cur, $newStatus, ($allowed -join ', ')) 3
  }
  $fm = $task.Front
  $fm['status'] = @($newStatus)
  $fm['updated_at'] = @((Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
  $body = New-Object System.Collections.Generic.List[string]
  foreach ($b in $task.Body) { $body.Add($b) }
  $body.Add(("| {0} | {1} | {2} | {3} |" -f (Get-Date).ToString('yyyy-MM-dd HH:mm'), $newStatus, $actor, ($note -replace '\|', '/')))
  $text = Save-Task $fm $body
  $path = Get-TaskPath $task.TaskId
  if ($DryRun) { Say ("DRYRUN write {0}" -f $path) }
  else { [IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding($false))) }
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

# ---------- 2. actions ----------
# show 输出必须是纯 JSON（供机器读取），不要前置横幅
if ($Action -ne 'show') { Say ("action: {0}" -f $Action) }

switch ($Action) {

  'new' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if ($TaskId -notmatch $ID_RE) { Die ("invalid task id (want e.g. AH-P12-A): {0}" -f $TaskId) 2 }
    if (-not $Objective) { Die '-Objective required' 2 }
    if (-not $BaseCommit) { Die '-BaseCommit required (protocol §9)' 2 }
    if ($BaseCommit -notmatch '^[0-9a-fA-F]{7,40}$') { Die ("-BaseCommit must be a sha: {0}" -f $BaseCommit) 2 }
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
      sync_mode       = @('NONE')
      status          = @('PENDING')
      result          = @()
      branch          = @($(if ($Branch) { $Branch } else { 'task/' + $TaskId }))
      issue           = @('none')
      supersedes      = @()
      claimed_by      = @()
      claimed_at      = @()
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
    $t = Read-FrontMatter (Get-TaskPath $TaskId)
    $task = [pscustomobject]@{ TaskId = $TaskId; Status = (Get-Field $t.Front 'status'); Front = $t.Front; Body = $t.Body }
    $owner = Get-Field $t.Front 'executor'
    $holder = Get-Field $t.Front 'claimed_by'
    if ($owner -ne 'any' -and $owner -ne $Executor) {
      Die ("task is assigned to '{0}', not '{1}' -> refuse" -f $owner, $Executor) 3
    }
    if ($holder -and $holder -ne $Executor -and @('CLAIMED', 'RUNNING', 'SUBMITTED', 'REVIEWING') -contains $task.Status) {
      Die ("already claimed by '{0}' at status {1} -> refuse (no takeover without issuer)" -f $holder, $task.Status) 3
    }
    $task.Front['claimed_by'] = @($Executor)
    $task.Front['claimed_at'] = @((Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))
    if ($task.Status -eq 'CHANGES_REQUESTED') {
      Say 'rework after CHANGES_REQUESTED: run -Action start'
      if (-not $DryRun) { [IO.File]::WriteAllText((Get-TaskPath $TaskId), (Save-Task $task.Front $task.Body), (New-Object Text.UTF8Encoding($false))) }
      exit 0
    }
    Set-Status $task 'CLAIMED' $Executor $Note | Out-Null
    exit 0
  }

  'start' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    $t = Read-FrontMatter (Get-TaskPath $TaskId)
    $task = [pscustomobject]@{ TaskId = $TaskId; Status = (Get-Field $t.Front 'status'); Front = $t.Front; Body = $t.Body }
    $deps = Get-List $t.Front 'depends_on'
    foreach ($d in $deps) {
      $dp = Get-TaskPath $d
      if (-not (Test-Path -LiteralPath $dp)) { Die ("depends_on '{0}' not found -> BLOCKED-BY-DEP" -f $d) 3 }
      $df = Read-FrontMatter $dp
      $ds = Get-Field $df.Front 'status'
      if ($ds -ne 'ACCEPTED') { Die ("depends_on '{0}' status={1} (need ACCEPTED) -> BLOCKED-BY-DEP" -f $d, $ds) 3 }
    }
    Set-Status $task 'RUNNING' $Executor $Note | Out-Null
    exit 0
  }

  'submit' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if ($RESULTS -notcontains $Result) { Die ("-Result must be one of: {0}" -f ($RESULTS -join ', ')) 2 }
    if (-not $HeadSha -or $HeadSha -notmatch '^[0-9a-fA-F]{7,40}$') { Die '-HeadSha required (protocol §12)' 2 }
    $receipt = Join-Path (Get-TaskDir $TaskId) 'RECEIPT.md'
    if (-not (Test-Path -LiteralPath $receipt)) { Die ("RECEIPT.md missing: copy protocols/templates/RECEIPT.md to {0} and fill it first" -f $receipt) 2 }
    $t = Read-FrontMatter (Get-TaskPath $TaskId)
    $task = [pscustomobject]@{ TaskId = $TaskId; Status = (Get-Field $t.Front 'status'); Front = $t.Front; Body = $t.Body }
    $task.Front['result'] = @($Result)
    $task.Front['head_sha'] = @($HeadSha)
    Set-Status $task 'SUBMITTED' $Executor $Note | Out-Null
    Say ("receipt: {0}" -f $receipt)
    exit 0
  }

  'review' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if (@('ACCEPTED', 'CHANGES_REQUESTED', 'BLOCKED') -notcontains $Verdict) { Die '-Verdict must be ACCEPTED|CHANGES_REQUESTED|BLOCKED' 2 }
    $t = Read-FrontMatter (Get-TaskPath $TaskId)
    $task = [pscustomobject]@{ TaskId = $TaskId; Status = (Get-Field $t.Front 'status'); Front = $t.Front; Body = $t.Body }
    if ($task.Status -ne 'SUBMITTED' -and $task.Status -ne 'REVIEWING') { Die ("review requires SUBMITTED/REVIEWING (now {0})" -f $task.Status) 3 }
    $rpath = Join-Path (Get-TaskDir $TaskId) 'REVIEW.md'
    $rtext = @(
      '---',
      ('task_id: ' + $TaskId),
      ('reviewer: ' + $Issuer),
      ('verdict: ' + $Verdict),
      ('result_confirmed: ' + (Get-Field $t.Front 'result')),
      ('reviewed_at: ' + (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')),
      ('head_sha: ' + (Get-Field $t.Front 'head_sha')),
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
    if ($DryRun) { Say ("DRYRUN write {0}" -f $rpath) }
    else { [IO.File]::WriteAllText($rpath, $rtext, (New-Object Text.UTF8Encoding($false))) }
    Set-Status $task $Verdict $Issuer $Note | Out-Null
    Say ("review: {0}" -f $rpath)
    exit 0
  }

  'accept' {
    & $PSCommandPath -Action review -TaskId $TaskId -Verdict ACCEPTED -Issuer $Issuer -Note $Note -Root $script:TasksRoot -Repo $script:Repo | Out-Host
    exit $LASTEXITCODE
  }

  'changes' {
    & $PSCommandPath -Action review -TaskId $TaskId -Verdict CHANGES_REQUESTED -Issuer $Issuer -Note $Note -Root $script:TasksRoot -Repo $script:Repo | Out-Host
    exit $LASTEXITCODE
  }

  'block' {
    if (-not $TaskId) { Die '-TaskId required' 2 }
    if (-not $Note) { Die '-Note required (state the unblock condition)' 2 }
    $t = Read-FrontMatter (Get-TaskPath $TaskId)
    $task = [pscustomobject]@{ TaskId = $TaskId; Status = (Get-Field $t.Front 'status'); Front = $t.Front; Body = $t.Body }
    Set-Status $task 'BLOCKED' $Executor $Note | Out-Null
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

  'index' {
    $all = @(Get-AllTasks)
    $items = @()
    foreach ($t in $all) {
      $items += [ordered]@{
        task_id  = $t.TaskId
        status   = $t.Status
        result   = $t.Result
        issuer   = $t.Issuer
        executor = $t.Executor
        claimed_by = $t.ClaimedBy
        base     = $t.Base
        branch   = $t.Branch
        updated  = $t.Updated
      }
    }
    $idx = [ordered]@{
      schema_version = '1.1'
      generated_at   = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')
      root           = $script:TasksRoot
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
      foreach ($d in @($t.Depends)) {
        if (-not $byId.ContainsKey($d)) { $issues.Add(('{0}: depends_on {1} missing' -f $id, $d)) }
      }
      $needReceipt = (@('SUBMITTED', 'REVIEWING') -contains $t.Status)
      if ($t.Status -eq 'ACCEPTED' -and (Get-Field $t.Front 'head_sha')) { $needReceipt = $true }
      if ($needReceipt) {
        $rp = Join-Path $t.Dir 'RECEIPT.md'
        if (-not (Test-Path -LiteralPath $rp)) {
          if ($t.Status -eq 'ACCEPTED' -and -not $t.Base) { $warns.Add(('{0}: legacy ACCEPTED without RECEIPT.md' -f $id)) }
          else { $issues.Add(('{0}: status {1} without RECEIPT.md' -f $id, $t.Status)) }
        }
        else {
          $rf = Read-FrontMatter $rp
          $rh = Get-Field $rf.Front 'head_sha'
          if ($rh -and $t.Front.Contains('head_sha')) {
            $ch = Get-Field $t.Front 'head_sha'
            if ($ch -and $rh -ne $ch) { $issues.Add(('{0}: receipt head_sha {1} != task head_sha {2}' -f $id, $rh, $ch)) }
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
