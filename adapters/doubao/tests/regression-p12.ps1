#requires -Version 5.1
<#
.SYNOPSIS
  AH-P12-01 回归测试（P0/P1 修复验证）——只在本机沙箱里跑，不碰真实远端、不碰真实 Vault。
.DESCRIPTION
  T1  patterns.ps1 与 precheck.ps1 的规则一致性（AST 比对，防止两套标准漂移）
  T2  P0-1 复现 + 修复：暂存后修改工作区，未检查内容不得进入 Commit
  T3  P0-2 首次推送：完整历史里的"先提交后删除"敏感文件必须拦下
  T4  P0-2 有基线：远端已有提交时只查 base..HEAD，同样拦下
  T5  P0-2 fail-closed：基线不可解析时 exit 2，不得当空结果 PASS
  T6  P1 推送 URL：正确 URL 可推（本地裸仓）、多 push URL exit 4、错 URL exit 4
  T7  P1 WhatIfOnly：预演前后真实索引与 HEAD 不变，且预演仍能拦住敏感文件
  T8  P1 白名单参数歧义：单行含逗号 exit 2
  T9  旧门禁回归：敏感文件 / 越界暂存 / 缺 -AllowPush
  T10 P1 旁证：New-CompassNote.ps1 的 -Tags 在 -File 形态下的行为
.PARAMETER SandboxRoot
  沙箱根目录（会被重建同名子目录）。
.EXAMPLE
  pwsh regression-p12.ps1 -SandboxRoot F:\AI-Hub\test-workspace\p12-sandbox
.NOTES
  Exit: 0 全通过 / N 失败用例数
#>
param(
  [string]$SandboxRoot = 'F:\AI-Hub\test-workspace\p12-sandbox'
)

$ErrorActionPreference = 'Continue'
$env:PATH = "E:\Git\cmd;" + $env:PATH
$git = 'E:\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$adapter = Split-Path -Parent $here
$precheck = Join-Path $adapter 'precheck.ps1'
$ckpt = Join-Path $adapter 'checkpoint-sync.ps1'
$hscan = Join-Path $adapter 'history-scan.ps1'
$patterns = Join-Path $adapter 'patterns.ps1'
$compass = 'F:\AI-Hub\scripts\New-CompassNote.ps1'

$fails = 0
$script:lines = @()
function Log([string]$m) { Write-Output $m }
function Result([string]$id, [bool]$ok, [string]$note) {
  if ($ok) { Log ("{0}: PASS - {1}" -f $id, $note) }
  else { Log ("{0}: FAIL - {1}" -f $id, $note); $script:fails++ }
}
function G([string]$repo, [string[]]$a) {
  $o = & $git -C $repo @a 2>&1
  return [pscustomobject]@{ Code = $LASTEXITCODE; Out = @($o | ForEach-Object { [string]$_ }) }
}
function New-Sandbox([string]$name) {
  $p = Join-Path $SandboxRoot $name
  if (Test-Path $p) { Remove-Item $p -Recurse -Force -ErrorAction SilentlyContinue }
  New-Item -ItemType Directory -Path $p -Force | Out-Null
  $null = & $git -C $p init -q -b main 2>&1
  $null = & $git -C $p config user.email 'tester@example.invalid' 2>&1
  $null = & $git -C $p config user.name 'ai-hub-tester' 2>&1
  $null = & $git -C $p config commit.gpgsign false 2>&1
  $null = & $git -C $p config core.autocrlf false 2>&1
  return $p
}
function Set-Text([string]$path, [string]$text) {
  $dir = Split-Path -Parent $path
  if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  [IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
}
function Write-Whitelist([string]$repo, [string[]]$entries) {
  New-Item -ItemType Directory -Path (Join-Path $repo '.ai') -Force | Out-Null
  Set-Text (Join-Path $repo '.ai\upload-scope.txt') (($entries -join "`n") + "`n")
}
function New-Bare([string]$name) {
  $p = Join-Path $SandboxRoot $name
  if (Test-Path $p) { Remove-Item $p -Recurse -Force -ErrorAction SilentlyContinue }
  New-Item -ItemType Directory -Path $p -Force | Out-Null
  $null = & $git -C $p init -q --bare -b main 2>&1
  return $p
}

if (-not (Test-Path $SandboxRoot)) { New-Item -ItemType Directory -Path $SandboxRoot -Force | Out-Null }
Log ("sandbox: {0}" -f $SandboxRoot)
Log ("adapter: {0}" -f $adapter)
Log ("git:     {0}" -f ((& $git --version) -join ''))

# ---------------- T1 规则一致性 ----------------
try {
  $tok = $null; $perr = $null
  $ast = [System.Management.Automation.Language.Parser]::ParseFile($precheck, [ref]$tok, [ref]$perr)
  if (-not $ast) { throw 'AST is null (parse failed)' }
  $map = @{}
  $assigns = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true)
  foreach ($a in $assigns) {
    $name = $a.Left.Extent.Text.Trim()
    if ($name -notin @('$namePatterns', '$binaryLikePatterns', '$secretPatterns')) { continue }
    $rhs = $a.Right.Extent.Text
    # 直接求值该数组表达式的源码文本（只处理本仓自己的脚本，逐项保留原始字面量，含拼接项）
    $runner = [scriptblock]::Create('$__v = ' + $rhs + '; return $__v')
    $map[$name] = @(& $runner)
  }
  . $patterns
  $pairs = @(
    @('$namePatterns', $NAME_PATTERNS),
    @('$binaryLikePatterns', $BINARY_PATTERNS),
    @('$secretPatterns', $SECRET_PATTERNS)
  )
  $okAll = $true
  $detail = @()
  foreach ($pr in $pairs) {
    $k = $pr[0]; $v = @($pr[1])
    $p = @($map[$k])
    if ($p.Count -ne $v.Count) { $okAll = $false; $detail += ("{0}: count {1} vs {2}" -f $k, $p.Count, $v.Count); continue }
    for ($i = 0; $i -lt $v.Count; $i++) {
      if ([string]$p[$i] -cne [string]$v[$i]) { $okAll = $false; $detail += ("{0}[{1}] differs" -f $k, $i) }
    }
  }
  Result 'T1' $okAll ("patterns.ps1 与 precheck.ps1 规则逐项一致（name={0}/binary={1}/secret={2}）" -f @($map['$namePatterns']).Count, @($map['$binaryLikePatterns']).Count, @($map['$secretPatterns']).Count)
  if (-not $okAll) { $detail | ForEach-Object { Log ("    {0}" -f $_) } }
} catch {
  Result 'T1' $false ("异常: " + $_.Exception.Message)
}

# ---------------- T2 P0-1 ----------------
$sb = New-Sandbox 't2-p01-old'
try {
  Set-Text (Join-Path $sb 'ok.md') "line-1`n"
  $null = G $sb @('add', '--', 'ok.md')
  $null = & $git -C $sb commit -q -m 'base' 2>&1
  Set-Text (Join-Path $sb 'ok.md') "line-2-clean`n"
  $null = G $sb @('add', '--', 'ok.md')
  # 暂存后修改工作区：写入伪造凭据
  Set-Text (Join-Path $sb 'ok.md') ((('API_KEY' + '=' + 'abcdefghijklmnop' + '1234')) + "`n")
  $null = & $git -C $sb commit -q -m 'old-way' --only ok.md 2>&1
  $shown = ((G $sb @('show', 'HEAD:ok.md')).Out -join "`n")
  $leaked = $shown -match 'API_KEY'
  Result 'T2a' $leaked ("旧写法 git commit --only 复现：提交内容来自工作区，未检查的伪造凭据进入 Commit = {0}" -f $leaked)
} catch { Result 'T2a' $false ("异常: " + $_.Exception.Message) }

$sb2 = New-Sandbox 't2-p01-new'
try {
  Write-Whitelist $sb2 @('.ai/', 'ok.md')
  Set-Text (Join-Path $sb2 'ok.md') "line-1`n"
  $null = G $sb2 @('add', '--', 'ok.md')
  $null = & $git -C $sb2 commit -q -m 'base' 2>&1
  Set-Text (Join-Path $sb2 'ok.md') "line-2-clean`n"
  $null = G $sb2 @('add', '--', 'ok.md')
  Set-Text (Join-Path $sb2 'ok.md') ((('API_KEY' + '=' + 'abcdefghijklmnop' + '1234')) + "`n")   # 工作区污染，索引仍是干净版本
  $out = & pwsh -NoProfile -File $ckpt -Repo $sb2 -WhitelistFile '.ai/upload-scope.txt' -TaskId 'T2' -Commit -Message 'index-only' 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  $committed = ((G $sb2 @('show', 'HEAD:ok.md')).Out -join "`n")
  $clean = -not ($committed -match 'API_KEY')
  $noSecretInCommit = $clean -and ($code -eq 0)
  $worktreeKept = ((Get-Content -LiteralPath (Join-Path $sb2 'ok.md') -Raw) -match 'API_KEY')
  Result 'T2b' $noSecretInCommit ("新写法 exit={0}；提交内容含伪造凭据={1}；工作区改动保留={2}" -f $code, (-not $clean), $worktreeKept)
} catch { Result 'T2b' $false ("异常: " + $_.Exception.Message) }

# ---------------- T3 P0-2 首次推送 ----------------
$sb3 = New-Sandbox 't3-first-push'
try {
  $bare = New-Bare 't3-remote.git'
  Write-Whitelist $sb3 @('.ai/', 'docs/')
  Set-Text (Join-Path $sb3 'docs\note.md') "hello`n"
  Set-Text (Join-Path $sb3 'docs\leak.md') ("token: " + 'ghp_' + 'abcdefghijklmnopqrstuvwx' + "`n")
  $null = G $sb3 @('add', '--', '.ai', 'docs')
  $null = & $git -C $sb3 commit -q -m 'c1 adds leak' 2>&1
  $null = G $sb3 @('rm', '-q', '--', 'docs/leak.md')
  $null = & $git -C $sb3 commit -q -m 'c2 removes leak' 2>&1
  $null = G $sb3 @('remote', 'add', 'origin', $bare)
  $out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '$hscan' -Repo '$sb3' -Remote 'origin' -Branch 'main' -AllowPath @('.ai/','docs/'); exit `$LASTEXITCODE" 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  $txt = ($out -join "`n")
  $blocked = ($code -eq 3) -and ($txt -match 'leak\.md') -and ($txt -match 'secret-like')
  Result 'T3' $blocked ("首次推送全历史：exit={0}（期望 3），命中 leak.md={1}，按凭据内容判定={2}" -f $code, ($txt -match 'leak\.md'), ($txt -match 'secret-like'))
} catch { Result 'T3' $false ("异常: " + $_.Exception.Message) }

# ---------------- T4 P0-2 有基线 ----------------
$sb4 = New-Sandbox 't4-with-base'
try {
  $bare4 = New-Bare 't4-remote.git'
  Write-Whitelist $sb4 @('.ai/', 'docs/')
  Set-Text (Join-Path $sb4 'docs\note.md') "hello`n"
  $null = G $sb4 @('add', '--', '.ai', 'docs')
  $null = & $git -C $sb4 commit -q -m 'c0 clean' 2>&1
  $null = G $sb4 @('remote', 'add', 'origin', $bare4)
  $null = & $git -C $sb4 push -q origin 'HEAD:main' 2>&1
  $null = & $git -C $sb4 fetch -q origin 2>&1
  # 远端已有 c0；之后本地再加"提交敏感 + 删除敏感"两个提交
  Set-Text (Join-Path $sb4 'docs\leak.md') ("secret = " + 'sk-' + 'abcdefghijKLMNOPQRST' + "`n")
  $null = G $sb4 @('add', '--', 'docs/leak.md')
  $null = & $git -C $sb4 commit -q -m 'c1 adds leak' 2>&1
  $null = G $sb4 @('rm', '-q', '--', 'docs/leak.md')
  $null = & $git -C $sb4 commit -q -m 'c2 removes leak' 2>&1
  $out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '$hscan' -Repo '$sb4' -Remote 'origin' -Branch 'main' -AllowPath @('.ai/','docs/'); exit `$LASTEXITCODE" 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  $txt4 = ($out -join "`n")
  $blocked = ($code -eq 3) -and ($txt4 -match 'leak\.md') -and ($txt4 -match 'secret-like')
  Result 'T4' $blocked ("有基线 base..HEAD：exit={0}（期望 3），命中 leak.md={1}，按凭据内容判定={2}" -f $code, ($txt4 -match 'leak\.md'), ($txt4 -match 'secret-like'))
} catch { Result 'T4' $false ("异常: " + $_.Exception.Message) }

# ---------------- T5 P0-2 fail-closed ----------------
$sb5 = New-Sandbox 't5-bad-base'
try {
  Write-Whitelist $sb5 @('.ai/', 'docs/')
  Set-Text (Join-Path $sb5 'docs\note.md') "hello`n"
  $null = G $sb5 @('add', '--', '.ai', 'docs')
  $null = & $git -C $sb5 commit -q -m 'c0' 2>&1
  $null = G $sb5 @('remote', 'add', 'origin', (Join-Path $SandboxRoot 'does-not-exist.git'))
  $out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '$hscan' -Repo '$sb5' -Remote 'origin' -Branch 'main' -AllowPath @('.ai/','docs/'); exit `$LASTEXITCODE" 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  Result 'T5' ($code -eq 2) ("基线不可解析：exit={0}（期望 2，不得当作空结果 PASS）" -f $code)
} catch { Result 'T5' $false ("异常: " + $_.Exception.Message) }

# ---------------- T6 推送 URL ----------------
$sb6 = New-Sandbox 't6-push-url'
try {
  $bare6 = New-Bare 't6-remote.git'
  $bare6b = New-Bare 't6-remote-b.git'
  Write-Whitelist $sb6 @('.ai/', 'docs/')
  Set-Text (Join-Path $sb6 'docs\note.md') "hello`n"
  $null = G $sb6 @('add', '--', '.ai', 'docs')
  $null = & $git -C $sb6 commit -q -m 'c0' 2>&1
  $null = G $sb6 @('remote', 'add', 'origin', $bare6)
  $out = & pwsh -NoProfile -File $ckpt -Repo $sb6 -WhitelistFile '.ai/upload-scope.txt' -Push -AllowPush -Remote origin -Branch main -AuthorizedRepoUrl $bare6 2>&1
  $code = $LASTEXITCODE
  $code | Out-Null
  $out | ForEach-Object { Log ("    " + $_) }
  $remoteOk = ((((G $bare6 @('rev-parse', 'refs/heads/main')).Out) -join '') -match '^[0-9a-f]{40}$')
  Result 'T6a' (($code -eq 0) -and $remoteOk) ("唯一且匹配的 push URL：exit={0}（期望 0），裸仓已收到提交={1}" -f $code, $remoteOk)

  $null = G $sb6 @('remote', 'set-url', '--add', '--push', 'origin', $bare6b)
  Set-Text (Join-Path $sb6 'docs\note2.md') "hello2`n"
  $null = G $sb6 @('add', '--', 'docs/note2.md')
  $null = & $git -C $sb6 commit -q -m 'c1' 2>&1
  $out = & pwsh -NoProfile -File $ckpt -Repo $sb6 -WhitelistFile '.ai/upload-scope.txt' -Push -AllowPush -Remote origin -Branch main -AuthorizedRepoUrl $bare6 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  Result 'T6b' ($code -eq 4) ("两个 push URL：exit={0}（期望 4，歧义拒绝）" -f $code)

  $out = & pwsh -NoProfile -File $ckpt -Repo $sb6 -WhitelistFile '.ai/upload-scope.txt' -Push -AllowPush -Remote origin -Branch main -AuthorizedRepoUrl 'https://github.com/someone/else' 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  Result 'T6c' ($code -eq 4) ("授权 URL 不符：exit={0}（期望 4）" -f $code)
} catch { Result 'T6a' $false ("异常: " + $_.Exception.Message) }

# ---------------- T7 WhatIfOnly ----------------
$sb7 = New-Sandbox 't7-whatif'
try {
  Write-Whitelist $sb7 @('.ai/', 'docs/')
  Set-Text (Join-Path $sb7 'docs\note.md') "hello`n"
  $null = G $sb7 @('add', '--', '.ai', 'docs')
  $null = & $git -C $sb7 commit -q -m 'c0' 2>&1
  $idx = Join-Path $sb7 '.git\index'
  $h1 = (Get-FileHash -LiteralPath $idx -Algorithm SHA256).Hash
  $head1 = ((G $sb7 @('rev-parse', 'HEAD')).Out -join '')
  Set-Text (Join-Path $sb7 'docs\new.md') "new content`n"
  $out = & pwsh -NoProfile -File $ckpt -Repo $sb7 -WhitelistFile '.ai/upload-scope.txt' -Stage -WhatIfOnly 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  $h2 = (Get-FileHash -LiteralPath $idx -Algorithm SHA256).Hash
  $head2 = ((G $sb7 @('rev-parse', 'HEAD')).Out -join '')
  $stagedAfter = @((G $sb7 @('diff', '--cached', '--name-only')).Out | Where-Object { $_ })
  Result 'T7a' (($code -eq 0) -and ($h1 -eq $h2) -and ($head1 -eq $head2) -and $stagedAfter.Count -eq 0) ("预演：exit={0}，索引 {1}，HEAD {2}，暂存区 {3} 个文件（期望 0/不变/不变/0）" -f $code, $(if ($h1 -eq $h2) { '不变' } else { '变了' }), $(if ($head1 -eq $head2) { '不变' } else { '变了' }), $stagedAfter.Count)

  Set-Text (Join-Path $sb7 '.env') ("API_KEY=" + 'abcdef1234567890abcdef' + "`n")
  $null = G $sb7 @('add', '--', '.env')
  $h3 = (Get-FileHash -LiteralPath $idx -Algorithm SHA256).Hash
  $out = & pwsh -NoProfile -File $ckpt -Repo $sb7 -WhitelistFile '.ai/upload-scope.txt' -WhatIfOnly 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  $h4 = (Get-FileHash -LiteralPath $idx -Algorithm SHA256).Hash
  Result 'T7b' (($code -eq 5) -and ($h3 -eq $h4)) ("预演时手工暂存的越界 .env：exit={0}（期望 5），索引未变={1}" -f $code, ($h3 -eq $h4))
} catch { Result 'T7a' $false ("异常: " + $_.Exception.Message) }

# ---------------- T8 白名单参数歧义 ----------------
$sb8 = New-Sandbox 't8-allowpath'
try {
  Write-Whitelist $sb8 @('.ai/,docs/')
  Set-Text (Join-Path $sb8 'docs\note.md') "hello`n"
  $out = & pwsh -NoProfile -File $ckpt -Repo $sb8 -WhitelistFile '.ai/upload-scope.txt' -Stage 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  Result 'T8' ($code -eq 2) ("单行含逗号的白名单：exit={0}（期望 2，显式报错）" -f $code)
} catch { Result 'T8' $false ("异常: " + $_.Exception.Message) }

# ---------------- T9 旧门禁回归 ----------------
$sb9 = New-Sandbox 't9-legacy'
try {
  Write-Whitelist $sb9 @('.ai/', 'docs/')
  Set-Text (Join-Path $sb9 'docs\note.md') "hello`n"
  $null = G $sb9 @('add', '--', '.ai', 'docs')
  $null = & $git -C $sb9 commit -q -m 'c0' 2>&1
  Set-Text (Join-Path $sb9 '.env') ("API_KEY=" + 'abcdef1234567890abcdef' + "`n")
  $null = G $sb9 @('add', '--', '.env')
  $out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '$precheck' -Repo '$sb9' -AllowPath @('.ai/','docs/'); exit `$LASTEXITCODE" 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  Result 'T9a' ($code -eq 3) ("precheck 直接拦 .env：exit={0}（期望 3）" -f $code)

  $out = & pwsh -NoProfile -File $ckpt -Repo $sb9 -WhitelistFile '.ai/upload-scope.txt' 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  Result 'T9b' ($code -eq 5) ("编排层拦越界暂存：exit={0}（期望 5）" -f $code)

  $null = G $sb9 @('rm', '-q', '--cached', '.env')
  $out = & pwsh -NoProfile -File $ckpt -Repo $sb9 -WhitelistFile '.ai/upload-scope.txt' -Push -Remote origin 2>&1
  $code = $LASTEXITCODE
  $out | ForEach-Object { Log ("    " + $_) }
  Result 'T9c' ($code -eq 4) ("无 -AllowPush 的推送：exit={0}（期望 4）" -f $code)
} catch { Result 'T9a' $false ("异常: " + $_.Exception.Message) }

# ---------------- T10 New-CompassNote Tags ----------------
try {
  if (Test-Path $compass) {
    $vault = Join-Path $SandboxRoot 't10-vault'
    if (Test-Path $vault) { Remove-Item $vault -Recurse -Force }
    New-Item -ItemType Directory -Path $vault -Force | Out-Null
    $b1 = Join-Path $SandboxRoot 't10-body1.md'
    $b2 = Join-Path $SandboxRoot 't10-body2.md'
    Set-Text $b1 "第一份正文（-File 形态，tags 归一修复后）`n"
    Set-Text $b2 "第二份正文（-Command 形态，数组传参）`n"

    $o1 = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $compass -Vault $vault -Title 'tags-file-form' -BodyFile $b1 -Tags 'alpha','beta' -Source 'https://example.invalid/x' -Type knowledge 2>&1
    $c1 = $LASTEXITCODE
    $t1 = ($o1 -join "`n")
    $note1 = Get-ChildItem $vault -Recurse -Filter *.md -File | Where-Object { $_.Name -like '*tags-file-form*' } | Select-Object -First 1
    $tagCnt1 = 0
    if ($note1) {
      $raw1 = Get-Content -LiteralPath $note1.FullName -Raw
      if ($raw1 -match '(?m)^tags:\s*\[(.*?)\]') { $tagCnt1 = @($matches[1] -split ',' | Where-Object { $_.Trim() }).Count }
    }
    Log ("    -File     exit={0} tags={1} yaml={2} -> {3}" -f $c1, $tagCnt1, ($t1 -match 'YAML_OK'), $(if ($note1) { $note1.Name } else { '(未生成)' }))

    $o2 = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '$compass' -Vault '$vault' -Title 'tags-cmd-form' -BodyFile '$b2' -Tags @('alpha','beta') -Source 'https://example.invalid/y' -Type knowledge; exit `$LASTEXITCODE" 2>&1
    $c2 = $LASTEXITCODE
    $t2 = ($o2 -join "`n")
    $note2 = Get-ChildItem $vault -Recurse -Filter *.md -File | Where-Object { $_.Name -like '*tags-cmd-form*' } | Select-Object -First 1
    $tagCnt2 = 0
    if ($note2) {
      $raw2 = Get-Content -LiteralPath $note2.FullName -Raw
      if ($raw2 -match '(?m)^tags:\s*\[(.*?)\]') { $tagCnt2 = @($matches[1] -split ',' | Where-Object { $_.Trim() }).Count }
    }
    Log ("    -Command  exit={0} tags={1} yaml={2} -> {3}" -f $c2, $tagCnt2, ($t2 -match 'YAML_OK'), $(if ($note2) { $note2.Name } else { '(未生成)' }))

    $okT10 = ($tagCnt1 -eq 2) -and ($tagCnt2 -eq 2) -and ($t1 -match 'YAML_OK') -and ($t2 -match 'YAML_OK')
    Result 'T10' $okT10 ("Tags 归一 + 严格 YAML：-File={0} 项 / -Command={1} 项（期望均为 2，且两侧 YAML_OK）" -f $tagCnt1, $tagCnt2)
  } else {
    Result 'T10' $false 'New-CompassNote.ps1 not found'
  }
} catch { Result 'T10' $false ("异常: " + $_.Exception.Message) }

Log ''
Log ("SUMMARY: {0} case(s) failed" -f $script:fails)
exit $script:fails
