#requires -Version 5.1
<#
  kh-handoff.ps1 —— 门禁逻辑回归夹具（**不是**交付运行入口）。

  R1 审查要求"把 ingress/ingest 排除出交付入口、不重造导入器"。因此：
    - 交付入口只有一个：tools/kh-read.ps1（只读领取，按外部记录核对真实远端字节）。
    - 本文件只保留"参数级门禁判定"函数，供 tools/run-kh-tests.ps1 回归原因码与退出码，
      用来证明拒绝逻辑没有退化；它不做任何远端访问、不写任何文件。
  除了跑回归，不要用本文件判断"这个包能不能信"——那必须由 kh-read.ps1 用真实远端数据判定。

  退出码：0 = ALLOW，10 = REJECT（打印原因码），2 = 用法错误。
#>
param(
  [ValidateSet('verify','selftest')]
  [string]$Mode = 'verify',
  [string]$EnvelopePath = '',
  [string]$RepoFullName = '',
  [string]$ExpectedRepo = '',
  [string]$Visibility = '',
  [string]$CommitSha = '',
  [string]$ExpectedCommit = '',
  [string]$Branch = '',
  [string]$ExpectedBranch = '',
  [string]$PackagePath = '',
  [string]$ExpectedPath = '',
  [string]$ActualSha256 = '',
  [string]$ExpectedTaskId = '',
  [string]$TaskId = '',
  [string]$AllowedClassification = 'SYNTHETIC',
  [string]$Classification = '',
  [string]$ExpiresAt = '',
  [string]$Now = '',
  [string]$ReadPermission = 'true',
  [switch]$RemoteReachable = $true
)

$ErrorActionPreference = 'Stop'

function Test-SafeRelativePath([string]$p) {
  if ([string]::IsNullOrWhiteSpace($p)) { return $false }
  if ($p -match '^[\\/]' -or $p -match '^[A-Za-z]:') { return $false }
  if ($p -match '\\') { return $false }
  if ($p -match '(^|/)\.\.(/|$)') { return $false }
  if ($p -match '(^|/)\.(/|$)') { return $false }
  if ($p -match '[\x00-\x1f]') { return $false }
  return $true
}

function Test-KhEnvelope {
  param(
    [string]$EnvelopePath,
    [string]$RepoFullName, [string]$ExpectedRepo,
    [string]$Visibility,
    [string]$CommitSha, [string]$ExpectedCommit,
    [string]$Branch, [string]$ExpectedBranch,
    [string]$PackagePath, [string]$ExpectedPath,
    [string]$ActualSha256, [string]$TaskId, [string]$ExpectedTaskId,
    [string]$Classification, [string]$AllowedClassification,
    [string]$ExpiresAt, [string]$Now,
    [string]$ReadPermission,
    [bool]$RemoteReachable
  )

  if (-not (Test-Path -LiteralPath $EnvelopePath)) { return @{ Decision='REJECT'; Code='E_ENVELOPE'; Detail='envelope missing' } }
  try { $env = Get-Content -LiteralPath $EnvelopePath -Raw -Encoding UTF8 | ConvertFrom-Json }
  catch { return @{ Decision='REJECT'; Code='E_ENVELOPE'; Detail='envelope not valid json' } }

  if ($env.source.repository -ne $ExpectedRepo) { return @{ Decision='REJECT'; Code='E_REPO'; Detail='envelope repo mismatch' } }
  if ($RepoFullName -ne $ExpectedRepo) { return @{ Decision='REJECT'; Code='E_REPO'; Detail="actual repo '$RepoFullName' != expected" } }

  if ($env.source.visibility_required -ne 'private') { return @{ Decision='REJECT'; Code='E_VISIBILITY'; Detail='envelope requires non-private' } }
  if ($Visibility -ne 'private') { return @{ Decision='REJECT'; Code='E_VISIBILITY'; Detail="repo visibility '$Visibility' not private" } }

  # 只读领取只要求实际读权限，不要求 push
  if ($ReadPermission -ne 'true') { return @{ Decision='REJECT'; Code='E_IDENTITY'; Detail='identity lacks read permission' } }

  if ($PackagePath -match '^(notes|garden|indexes|manifests|reports)/') { return @{ Decision='REJECT'; Code='E_LEAK'; Detail='package in mirror/export path' } }

  if ($CommitSha -notmatch '^[0-9a-f]{40}$') { return @{ Decision='REJECT'; Code='E_COMMIT'; Detail='commit sha not 40-hex' } }
  if ($CommitSha -ne $ExpectedCommit) { return @{ Decision='REJECT'; Code='E_COMMIT'; Detail='commit drift (actual != pinned)' } }

  if ($Branch -ne $ExpectedBranch) { return @{ Decision='REJECT'; Code='E_BRANCH'; Detail='branch drift' } }

  if (-not (Test-SafeRelativePath $PackagePath)) { return @{ Decision='REJECT'; Code='E_PATH'; Detail='unsafe path (traversal/absolute/backslash)' } }
  if ($PackagePath -ne $ExpectedPath) { return @{ Decision='REJECT'; Code='E_PATH'; Detail='path not the pinned relative path' } }
  if ($env.source.path -ne $ExpectedPath) { return @{ Decision='REJECT'; Code='E_PATH'; Detail='envelope path mismatch' } }

  if ($ActualSha256 -notmatch '^[0-9a-f]{64}$') { return @{ Decision='REJECT'; Code='E_HASH'; Detail='sha256 not 64-hex' } }
  if ($ActualSha256 -ne $env.source.sha256) { return @{ Decision='REJECT'; Code='E_HASH'; Detail='content hash mismatch' } }

  if ($Classification -notin @('SYNTHETIC')) { return @{ Decision='REJECT'; Code='E_CLASS'; Detail="unknown classification '$Classification'" } }
  if ($env.classification -ne $AllowedClassification) { return @{ Decision='REJECT'; Code='E_CLASS'; Detail='envelope classification not allowed' } }

  if ($TaskId -ne $ExpectedTaskId) { return @{ Decision='REJECT'; Code='E_TASK'; Detail='task id mismatch' } }
  if ($env.task_id -ne $ExpectedTaskId) { return @{ Decision='REJECT'; Code='E_TASK'; Detail='envelope task mismatch' } }

  try { $exp = [datetimeoffset]::Parse($ExpiresAt) } catch { return @{ Decision='REJECT'; Code='E_EXPIRY'; Detail='expiry unparsable' } }
  try { $nowv = [datetimeoffset]::Parse($Now) } catch { return @{ Decision='REJECT'; Code='E_EXPIRY'; Detail='now unparsable' } }
  if ($nowv -gt $exp) { return @{ Decision='REJECT'; Code='E_EXPIRED'; Detail='authorization expired' } }

  $bad = @($env.scope.allowed_actions | Where-Object { $_ -in @('WRITE_REAL_VAULT','REVERSE_IMPORT','PUSH_TO_PUBLIC_REPO') })
  if ($bad.Count -gt 0) { return @{ Decision='REJECT'; Code='E_ACTION'; Detail=('scope allows forbidden action: ' + ($bad -join ',')) } }

  if (-not $RemoteReachable) { return @{ Decision='REJECT'; Code='E_REMOTE'; Detail='remote unreachable' } }

  return @{ Decision='ALLOW'; Code='OK'; Detail='all gates passed' }
}

$r = Test-KhEnvelope -EnvelopePath $EnvelopePath -RepoFullName $RepoFullName -ExpectedRepo $ExpectedRepo `
  -Visibility $Visibility -CommitSha $CommitSha -ExpectedCommit $ExpectedCommit `
  -Branch $Branch -ExpectedBranch $ExpectedBranch -PackagePath $PackagePath -ExpectedPath $ExpectedPath `
  -ActualSha256 $ActualSha256 -TaskId $TaskId -ExpectedTaskId $ExpectedTaskId `
  -Classification $Classification -AllowedClassification $AllowedClassification `
  -ExpiresAt $ExpiresAt -Now $Now -ReadPermission $ReadPermission -RemoteReachable ([bool]$RemoteReachable)
Write-Output ("{0}|{1}|{2}" -f $r.Decision, $r.Code, $r.Detail)
if ($r.Decision -eq 'REJECT') { exit 10 } else { exit 0 }
