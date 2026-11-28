#requires -Version 5.1
<#
  kh-read.ps1 —— KH-PILOT-01 首版唯一交付入口（只读领取）。
  一条指令即可：pwsh kh-read.ps1 -TaskId KH-PILOT-01

  它只做一件事：按"外部固定批准记录"把私有合成包取回本地并逐字节核对，然后停手。
  不写任何 Vault、不调用反向导入、不执行包内代码、不下载任意 URL、不解压附件。

  信任边界（与 R1 审查一致）：
    - 仓库/分支/commit/路径/字节数/SHA256 只来自外部记录（本脚本读的记录文件），
      不采信信封自报、不采信调用方随口传入的参数。
    - 读取只要求实际最小读权限（pull），不要求 push。
    - 分支被删除视为撤回信号 -> 拒绝；分支头前移只报 DRIFT，仍按固定 commit 读取
      （固定 commit 不可变，记录才是权威）。

  退出码：0 = ALLOW（附取回路径）｜10 = REJECT（打印原因码）｜2 = 用法/IO 错误
  原因码：E_RECORD E_REPO E_VISIBILITY E_READ E_BRANCH E_REVOKED E_PATH E_FETCH
          E_BYTES E_HASH E_ENVELOPE E_TASK E_CLASS E_EXPIRED E_ACTION E_IDENTITY
#>
param(
  [string]$TaskId = 'KH-PILOT-01',
  [string]$Record = '',        # 默认取本脚本上一级目录的 PUBLISH-RECORD.json
  [string]$OutDir = '',        # 默认系统临时目录下的新目录
  [string]$Now = '',
  [switch]$KeepQuiet
)

$ErrorActionPreference = 'Stop'

function Out-Line([string]$s) { if (-not $KeepQuiet) { Write-Output $s } }
function Reject([string]$code, [string]$detail) {
  Write-Output ("REJECT|{0}|{1}" -f $code, $detail)
  exit 10
}
function Die([string]$msg) { Write-Output ("ERROR|{0}" -f $msg); exit 2 }

function Invoke-Gh([string[]]$GhArgs) {
  $out = & gh @GhArgs 2>&1
  if ($LASTEXITCODE -ne 0) {
    return @{ Ok = $false; Exit = $LASTEXITCODE; Text = ($out -join "`n") }
  }
  return @{ Ok = $true; Exit = 0; Text = ($out -join "`n") }
}

function Get-RemoteFile([string]$full, [string]$path, [string]$commit, [string]$dest) {
  $u = "repos/$full/contents/$path" + "?ref=$commit"
  $r = Invoke-Gh @('api', $u)
  if (-not $r.Ok) { return @{ Ok = $false; Detail = ('contents api failed: ' + ($r.Text -replace "`n", ' ')) } }
  try { $j = $r.Text | ConvertFrom-Json } catch { return @{ Ok = $false; Detail = 'contents api returned non-json' } }
  if ($j.type -ne 'file' -or -not $j.content) { return @{ Ok = $false; Detail = 'not a file / no content' } }
  $bytes = [Convert]::FromBase64String($j.content)
  [IO.File]::WriteAllBytes($dest, $bytes)
  $sha = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash.ToLower()
  return @{ Ok = $true; Bytes = $bytes.Length; Sha256 = $sha; Path = $dest }
}

# ---------- 1. 外部固定记录 ----------
if ([string]::IsNullOrWhiteSpace($Record)) {
  $Record = Join-Path (Split-Path -Parent $PSScriptRoot) 'PUBLISH-RECORD.json'
}
if (-not (Test-Path -LiteralPath $Record)) { Reject 'E_RECORD' "record not found" }
try { $rec = Get-Content -LiteralPath $Record -Raw -Encoding UTF8 | ConvertFrom-Json }
catch { Reject 'E_RECORD' 'record not valid json' }

if ($rec.record_role -ne 'external-binding') { Reject 'E_RECORD' 'record is not the external binding record' }
if ($rec.task_id -ne $TaskId) { Reject 'E_TASK' "record task '$($rec.task_id)' != requested '$TaskId'" }

$pkg = $rec.package
if (-not $pkg) { Reject 'E_RECORD' 'record has no package block' }
if ($pkg.commit -notmatch '^[0-9a-f]{40}$') { Reject 'E_RECORD' 'record commit not 40-hex' }
if ($pkg.branch -eq 'main' -or $pkg.branch -eq 'master') { Reject 'E_BRANCH' 'record points at a protected branch' }
if ($pkg.branch -notmatch '^[A-Za-z0-9._/-]+$') { Reject 'E_BRANCH' 'record branch name not safe' }
if ($pkg.root_path -match '(^|/)\.\.?($|/)' -or $pkg.root_path -match '^/') { Reject 'E_PATH' 'unsafe root path in record' }

Out-Line ("record|task={0}|pkg={1}|class={2}" -f $rec.task_id, $pkg.package_id, $pkg.classification)

# ---------- 2. 真实身份与实际读权限 ----------
$who = Invoke-Gh @('api', 'user', '--jq', '.login')
if (-not $who.Ok) { Reject 'E_IDENTITY' 'gh not authenticated' }
$login = ($who.Text).Trim()
$full = if ($pkg.repo -match '/') { $pkg.repo } else { "$login/$($pkg.repo)" }

$repo = Invoke-Gh @('api', "repos/$full", '--jq', '[.private,.permissions.pull,.permissions.push,.full_name]|@tsv')
if (-not $repo.Ok) { Reject 'E_REPO' "repo '$full' not readable with current identity" }
$parts = ($repo.Text).Trim() -split "`t"
if ($parts[3] -ne $full) { Reject 'E_REPO' "repo identity mismatch ('$($parts[3])')" }
if ($parts[0] -ne 'true') { Reject 'E_VISIBILITY' 'repo is not private' }
if ($parts[1] -ne 'true') { Reject 'E_READ' 'identity has no read (pull) permission' }
Out-Line ("repo|{0}|private={1}|pull={2}|push={3}" -f $full, $parts[0], $parts[1], $parts[2])

# ---------- 3. 分支状态（撤回信号）----------
$br = Invoke-Gh @('api', "repos/$full/branches/$($pkg.branch)", '--jq', '.commit.sha')
if (-not $br.Ok) { Reject 'E_REVOKED' 'branch missing (treated as withdrawn)' }
$head = ($br.Text).Trim()
if ($head -ne $pkg.commit) {
  Out-Line ("WARN|DRIFT|branch head {0} != pinned {1}; pinned commit still authoritative" -f $head.Substring(0,12), $pkg.commit.Substring(0,12))
}

# ---------- 4. 取包并逐字节核对 ----------
if ([string]::IsNullOrWhiteSpace($OutDir)) {
  $OutDir = Join-Path ([IO.Path]::GetTempPath()) ("kh-read-" + [Guid]::NewGuid().ToString('N').Substring(0,8))
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$payload = @($pkg.files | Where-Object { $_.role -eq 'payload' })
$envFile = @($pkg.files | Where-Object { $_.role -eq 'envelope' })
if ($payload.Count -ne 1) { Reject 'E_RECORD' 'record must declare exactly one payload file' }
if ($envFile.Count -ne 1) { Reject 'E_RECORD' 'record must declare exactly one envelope file' }

$payloadPath = [string]$payload[0].path
if ($payloadPath -match '(^|/)\.\.(/|$)' -or $payloadPath -match '^[/\\]' -or $payloadPath -match '^[A-Za-z]:') {
  Reject 'E_PATH' 'unsafe payload path in record'
}

$destPayload = Join-Path $OutDir ([IO.Path]::GetFileName($payloadPath))
$gotPayload = Get-RemoteFile $full $payloadPath $pkg.commit $destPayload
if (-not $gotPayload.Ok) { Reject 'E_FETCH' ("payload fetch failed: " + $gotPayload.Detail) }
if ($gotPayload.Bytes -ne [int]$payload[0].bytes) { Reject 'E_BYTES' ("payload bytes {0} != recorded {1}" -f $gotPayload.Bytes, $payload[0].bytes) }
if ($gotPayload.Sha256 -ne [string]$payload[0].sha256) { Reject 'E_HASH' 'payload sha256 != recorded' }
Out-Line ("payload|{0}|bytes={1}|sha256={2}" -f $payloadPath, $gotPayload.Bytes, $gotPayload.Sha256)

# ---------- 5. 信封：哈希对记录、字段与批准范围求交 ----------
$destEnv = Join-Path $OutDir ([IO.Path]::GetFileName([string]$envFile[0].path))
$gotEnv = Get-RemoteFile $full ([string]$envFile[0].path) $pkg.commit $destEnv
if (-not $gotEnv.Ok) { Reject 'E_FETCH' ("envelope fetch failed: " + $gotEnv.Detail) }
if ($gotEnv.Bytes -ne [int]$envFile[0].bytes) { Reject 'E_BYTES' ("envelope bytes {0} != recorded {1}" -f $gotEnv.Bytes, $envFile[0].bytes) }
if ($gotEnv.Sha256 -ne [string]$envFile[0].sha256) { Reject 'E_HASH' 'envelope sha256 != recorded' }
try { $env = Get-Content -LiteralPath $destEnv -Raw -Encoding UTF8 | ConvertFrom-Json } catch { Reject 'E_ENVELOPE' 'envelope not valid json' }

if ($env.package_id -ne $pkg.package_id) { Reject 'E_ENVELOPE' 'envelope package_id != record' }
if ($env.task_id -ne $TaskId) { Reject 'E_TASK' 'envelope task_id != requested' }
if ($env.classification -ne $pkg.classification) { Reject 'E_CLASS' 'envelope classification != record' }
if ($env.classification -notin @('SYNTHETIC')) { Reject 'E_CLASS' "first version only accepts SYNTHETIC (got '$($env.classification)')" }

$approved = @($pkg.allowed_actions)
$asked = @($env.scope.allowed_actions)
$extra = @($asked | Where-Object { $_ -notin $approved })
if ($extra.Count -gt 0) { Reject 'E_ACTION' ('envelope asks actions beyond approved: ' + ($extra -join ',')) }
$forbidden = @($env.scope.allowed_actions | Where-Object { $_ -in @('WRITE_REAL_VAULT','REVERSE_IMPORT','PUSH_TO_PUBLIC_REPO','EXECUTE_PACKAGE_CODE','FETCH_EXTERNAL_URL','EXTRACT_ATTACHMENT') })
if ($forbidden.Count -gt 0) { Reject 'E_ACTION' ('envelope allows forbidden action: ' + ($forbidden -join ',')) }

$enabled = @($pkg.enabled_in_this_version)
$idle = @($asked | Where-Object { $_ -notin $enabled })
if ($idle.Count -gt 0) { Out-Line ('NOTE|approved but not enabled in this version: ' + ($idle -join ',')) }

$nowv = if ($Now) { [datetimeoffset]::Parse($Now) } else { [datetimeoffset]::Now }
foreach ($exp in @([string]$pkg.expires_at, [string]$env.validity.expires_at)) {
  if ([string]::IsNullOrWhiteSpace($exp)) { Reject 'E_EXPIRED' 'expiry missing' }
  if ([datetimeoffset]::Parse($exp) -lt $nowv) { Reject 'E_EXPIRED' ("authorization expired at {0}" -f $exp) }
}
Out-Line ("envelope|{0}|class={1}|expires={2}" -f $env.package_id, $env.classification, $env.validity.expires_at)

# ---------- 6. 结果 ----------
Out-Line ("ALLOW|OK|read-only fetch verified|dir={0}" -f $OutDir)
Out-Line 'NOTE|未写入任何 Vault；入库是独立权限，另行按已批准规则办理'
exit 0
