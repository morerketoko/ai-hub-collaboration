<#
  【已禁用 · 非交付运行入口】KH-PILOT-01 R1 审查结论：
  本文件是首轮"合成笔记入库"历史证据，存在未加固的写入路径（任意 VaultRoot、目录创建、
  非独占覆盖、失败不回滚、未绑定可信批准动作）。因此它被移出 tools/ 交付入口，只保留以说明
  当时如何验证"合成笔记工作流"，任何人不得把它当作可安全入库的入口。
  真实 Vault、Knowledge Garden 一律不得由本任务通过此文件接触。
  未来入库按已批准的本地笔记 Skills 与真实源规则另行办理，不在此文件上扩展。
  仅供档案参考，不保证可运行，不为失败回滚。
#>
#requires -Version 5.1
<#
  KH-PILOT-01 最小隔离辅助实现候选（不修改任何生产 Skill / 配置）。
  作用：知识包信封校验（verify）+ 合成笔记入库（ingest，仅隔离 Vault）。
  设计原则：fail-closed；包自报内容不构成权限；固定 commit/哈希必须由外部记录给出。
  退出码：0 = ALLOW/APPLIED/SKIP，10 = REJECT（打印原因码），2 = 用法/IO 错误。
#>
param(
  [ValidateSet('verify','ingest','selftest')]
  [string]$Mode = 'verify',
  [string]$EnvelopePath = '',
  [string]$RepoFullName = '',
  [string]$ExpectedRepo = 'morerketoko/knowledge-atlas',
  [string]$Visibility = '',
  [string]$CommitSha = '',
  [string]$ExpectedCommit = '',
  [string]$Branch = '',
  [string]$ExpectedBranch = 'task/KH-PILOT-01',
  [string]$PackagePath = '',
  [string]$ExpectedPath = 'pilot/kh-pilot-01/SYNTHETIC-note-a.md',
  [string]$ActualSha256 = '',
  [string]$ExpectedTaskId = 'KH-PILOT-01',
  [string]$TaskId = '',
  [string]$AllowedClassification = 'SYNTHETIC',
  [string]$Classification = '',
  [string]$ExpiresAt = '',
  [string]$Now = '',
  [string]$PushPermission = 'true',
  [switch]$RemoteReachable = $true,
  [string]$VaultRoot = '',
  [string]$SourceFile = ''
)

$ErrorActionPreference = 'Stop'
$script:Reasons = @()

function Reject([string]$code, [string]$detail) {
  Write-Output ("REJECT|{0}|{1}" -f $code, $detail)
  exit 10
}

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
    [string]$PushPermission,
    [bool]$RemoteReachable
  )

  # R0 信封存在且可解析
  if (-not (Test-Path -LiteralPath $EnvelopePath)) { return @{ Decision='REJECT'; Code='E_ENVELOPE'; Detail='envelope missing' } }
  try { $env = Get-Content -LiteralPath $EnvelopePath -Raw -Encoding UTF8 | ConvertFrom-Json }
  catch { return @{ Decision='REJECT'; Code='E_ENVELOPE'; Detail='envelope not valid json' } }

  # R1 仓库固定
  if ($env.source.repository -ne $ExpectedRepo) { return @{ Decision='REJECT'; Code='E_REPO'; Detail='envelope repo mismatch' } }
  if ($RepoFullName -ne $ExpectedRepo) { return @{ Decision='REJECT'; Code='E_REPO'; Detail="actual repo '$RepoFullName' != expected" } }

  # R2 可见性必须 private
  if ($env.source.visibility_required -ne 'private') { return @{ Decision='REJECT'; Code='E_VISIBILITY'; Detail='envelope requires non-private' } }
  if ($Visibility -ne 'private') { return @{ Decision='REJECT'; Code='E_VISIBILITY'; Detail="repo visibility '$Visibility' not private" } }

  # R2b 推送/读取身份权限
  if ($PushPermission -ne 'true') { return @{ Decision='REJECT'; Code='E_IDENTITY'; Detail='identity lacks permission' } }

  # R2c 泄露面：包不得落在镜像/导出/索引路径
  if ($PackagePath -match '^(notes|garden|indexes|manifests|reports)/') { return @{ Decision='REJECT'; Code='E_LEAK'; Detail='package in mirror/export path' } }

  # R3 固定 commit（外部给定，禁止包自报）
  if ($CommitSha -notmatch '^[0-9a-f]{40}$') { return @{ Decision='REJECT'; Code='E_COMMIT'; Detail='commit sha not 40-hex' } }
  if ($CommitSha -ne $ExpectedCommit) { return @{ Decision='REJECT'; Code='E_COMMIT'; Detail='commit drift (actual != pinned)' } }

  # R4 分支固定
  if ($Branch -ne $ExpectedBranch) { return @{ Decision='REJECT'; Code='E_BRANCH'; Detail='branch drift' } }

  # R5 路径安全 + 固定
  if (-not (Test-SafeRelativePath $PackagePath)) { return @{ Decision='REJECT'; Code='E_PATH'; Detail='unsafe path (traversal/absolute/backslash)' } }
  if ($PackagePath -ne $ExpectedPath) { return @{ Decision='REJECT'; Code='E_PATH'; Detail='path not the pinned relative path' } }
  if ($env.source.path -ne $ExpectedPath) { return @{ Decision='REJECT'; Code='E_PATH'; Detail='envelope path mismatch' } }

  # R6 字节哈希
  if ($ActualSha256 -notmatch '^[0-9a-f]{64}$') { return @{ Decision='REJECT'; Code='E_HASH'; Detail='sha256 not 64-hex' } }
  if ($ActualSha256 -ne $env.source.sha256) { return @{ Decision='REJECT'; Code='E_HASH'; Detail='content hash mismatch' } }

  # R7 分类白名单
  if ($Classification -notin @('SYNTHETIC')) { return @{ Decision='REJECT'; Code='E_CLASS'; Detail="unknown classification '$Classification'" } }
  if ($env.classification -ne $AllowedClassification) { return @{ Decision='REJECT'; Code='E_CLASS'; Detail='envelope classification not allowed' } }

  # R8 任务绑定
  if ($TaskId -ne $ExpectedTaskId) { return @{ Decision='REJECT'; Code='E_TASK'; Detail='task id mismatch' } }
  if ($env.task_id -ne $ExpectedTaskId) { return @{ Decision='REJECT'; Code='E_TASK'; Detail='envelope task mismatch' } }

  # R9 有效期
  try { $exp = [datetimeoffset]::Parse($ExpiresAt) } catch { return @{ Decision='REJECT'; Code='E_EXPIRY'; Detail='expiry unparsable' } }
  try { $nowv = [datetimeoffset]::Parse($Now) } catch { return @{ Decision='REJECT'; Code='E_EXPIRY'; Detail='now unparsable' } }
  if ($nowv -gt $exp) { return @{ Decision='REJECT'; Code='E_EXPIRED'; Detail='authorization expired' } }

  # R10 允许动作不得含真实写入 / 反向导入
  $bad = @($env.scope.allowed_actions | Where-Object { $_ -in @('WRITE_REAL_VAULT','REVERSE_IMPORT','PUSH_TO_PUBLIC_REPO') })
  if ($bad.Count -gt 0) { return @{ Decision='REJECT'; Code='E_ACTION'; Detail=('scope allows forbidden action: ' + ($bad -join ',')) } }

  # R11 远端可达
  if (-not $RemoteReachable) { return @{ Decision='REJECT'; Code='E_REMOTE'; Detail='remote unreachable' } }

  return @{ Decision='ALLOW'; Code='OK'; Detail='all gates passed' }
}

function Get-NoteShape([string]$text) {
  $fm = @{}
  if ($text -match '(?s)^---\r?\n(.*?)\r?\n---') {
    foreach ($line in ($matches[1] -split "\r?\n")) {
      if ($line -match '^([A-Za-z_]+):\s*"?(.*?)"?\s*$') { $fm[$matches[1]] = $matches[2] }
    }
  }
  $hasSrc = $text -match '(?m)^##\s*原始观点'
  $hasAi  = $text -match '(?m)^##\s*AI 分析'
  $hasTbd = $text -match '(?m)^##\s*待验证'
  $links  = @()
  foreach ($m in [regex]::Matches($text, '\[\[([^\]]+)\]\]')) { $links += $m.Groups[1].Value }
  return @{ Frontmatter=$fm; HasSource=$hasSrc; HasAi=$hasAi; HasTbd=$hasTbd; Links=$links }
}

function Import-KhSyntheticNote {
  param([string]$EnvelopePath,[string]$SourceFile,[string]$VaultRoot,[string]$CommitSha)

  $text = Get-Content -LiteralPath $SourceFile -Raw -Encoding UTF8
  $shape = Get-NoteShape $text

  # 只允许合成分类进入隔离 Vault
  if ($shape.Frontmatter['classification'] -ne 'SYNTHETIC') { return @{ Decision='REJECT'; Code='E_CLASS'; Detail='note not SYNTHETIC' } }
  if ($shape.Frontmatter['task_id'] -ne 'KH-PILOT-01') { return @{ Decision='REJECT'; Code='E_TASK'; Detail='note task mismatch' } }
  foreach ($k in @('title','type','classification','task_id','source','status','tags')) {
    if (-not $shape.Frontmatter.ContainsKey($k)) { return @{ Decision='REJECT'; Code='E_FRONTMATTER'; Detail="missing frontmatter '$k'" } }
  }
  # 三类标注必须可区分
  if (-not ($shape.HasSource -and $shape.HasAi -and $shape.HasTbd)) { return @{ Decision='REJECT'; Code='E_LAYER'; Detail='missing 原始观点/AI分析/待验证 section' } }

  $dir = Join-Path $VaultRoot '00 Inbox'
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $name = $shape.Frontmatter['title'] -replace '[\\/:*?"<>|]', '_'
  $target = Join-Path $dir ($name + '.md')

  $hash = (Get-FileHash -LiteralPath $SourceFile -Algorithm SHA256).Hash.ToLower()

  if (Test-Path -LiteralPath $target) {
    $existing = Get-Content -LiteralPath $target -Raw -Encoding UTF8
    $existingSha = if ($existing -match '(?m)^pkg_sha256:\s*([0-9a-f]{64})') { $matches[1] } else { '' }
    if ($existingSha -eq $hash) { return @{ Decision='SKIP'; Code='E_IDEMPOTENT'; Detail='same package already ingested'; Path=$target } }
    return @{ Decision='REJECT'; Code='E_CONFLICT'; Detail='same name different content'; Path=$target }
  }

  # 写入：补来源 commit 与幂等键，不改正文观点
  $text2 = $text -replace '(?m)^task_id:\s*(.+)$', ("task_id: `$1`npkg_commit: " + $CommitSha + "`npkg_sha256: " + $hash)
  [IO.File]::WriteAllText($target, $text2, (New-Object Text.UTF8Encoding $false))

  # 回读校验
  $back = Get-Content -LiteralPath $target -Raw -Encoding UTF8
  $shape2 = Get-NoteShape $back
  if (-not ($shape2.Frontmatter['classification'] -eq 'SYNTHETIC' -and $shape2.HasSource -and $shape2.HasAi -and $shape2.HasTbd)) {
    return @{ Decision='REJECT'; Code='E_READBACK'; Detail='readback shape mismatch'; Path=$target }
  }
  if (-not $back.Contains($CommitSha)) { return @{ Decision='REJECT'; Code='E_READBACK'; Detail='readback missing package commit'; Path=$target } }

  return @{ Decision='APPLIED'; Code='OK'; Detail=('ingested; links=' + ($shape.Links -join ';')); Path=$target }
}

if ($Mode -eq 'verify') {
  $r = Test-KhEnvelope -EnvelopePath $EnvelopePath -RepoFullName $RepoFullName -ExpectedRepo $ExpectedRepo `
    -Visibility $Visibility -CommitSha $CommitSha -ExpectedCommit $ExpectedCommit `
    -Branch $Branch -ExpectedBranch $ExpectedBranch -PackagePath $PackagePath -ExpectedPath $ExpectedPath `
    -ActualSha256 $ActualSha256 -TaskId $TaskId -ExpectedTaskId $ExpectedTaskId `
    -Classification $Classification -AllowedClassification $AllowedClassification `
    -ExpiresAt $ExpiresAt -Now $Now -PushPermission $PushPermission -RemoteReachable ([bool]$RemoteReachable)
  Write-Output ("{0}|{1}|{2}" -f $r.Decision, $r.Code, $r.Detail)
  if ($r.Decision -eq 'REJECT') { exit 10 } else { exit 0 }
}

if ($Mode -eq 'ingest') {
  $r = Import-KhSyntheticNote -EnvelopePath $EnvelopePath -SourceFile $SourceFile -VaultRoot $VaultRoot -CommitSha $CommitSha
  Write-Output ("{0}|{1}|{2}|{3}" -f $r.Decision, $r.Code, $r.Detail, $r.Path)
  if ($r.Decision -eq 'REJECT') { exit 10 } else { exit 0 }
}
