#requires -Version 5.1
<#
.SYNOPSIS
  Read-only pre-commit gate — ADAPTER FORK of DSH github-checkpoint-sync/scripts/precheck.ps1
.DESCRIPTION
  Fork 说明（与上游原文的差异只有一处，且不放宽任何拦截）：
    上游 scope 只支持“目录前缀”，本 fork 额外支持“精确文件条目”
    （条目不以 / 结尾、且最后一段带扩展名时，按精确路径匹配）。
    原因：协作仓库根目录需要提交 README.md / HANDOFF.md / .gitignore，
    而前缀匹配对根文件永远不成立（'README.md' 会被规范成 'README.md/'）。
  其余检查（敏感文件名、疑似凭据、二进制/压缩包、体积、gitlink、fail-closed 语义）
  与上游逐字一致，退出码语义完全沿用：0 PASS / 2 ERROR / 3 BLOCKED。
.PARAMETER Repo
  Path inside the target git repository.
.PARAMETER AllowPath
  Allowed entries: 'dir/' 目录前缀；'path/to/file.ext' 精确文件。空表示只报告不强制范围。
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File precheck.ps1 -Repo . -AllowPath '.ai/','docs/','README.md'
.NOTES
  Upstream: F:\DSH\home\skills\github-checkpoint-sync\scripts\precheck.ps1 (SHA256 in adapters\doubao\PROVENANCE.md)
  This gate is a limited auxiliary check. It does not guarantee detection of
  every sensitive value and it is not a permission sandbox.
#>
param(
  [string]$Repo = '.',
  [string[]]$AllowPath = @()
)

$ErrorActionPreference = 'Stop'
$script:repoRoot = $null
$issues = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()

function Write-Fail {
  param([string]$Message)
  Write-Output ("ERROR: " + $Message)
  Write-Output 'RESULT: ERROR'
  exit 2
}

function Invoke-Git {
  param([string[]]$GitArgs, [string]$Cwd)
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $target = if ($Cwd) { $Cwd } elseif ($script:repoRoot) { $script:repoRoot } else { $Repo }
  try {
    $out = & git -C $target @GitArgs 2>&1
    $code = $LASTEXITCODE
  } catch {
    $out = @($_.Exception.Message)
    $code = -1
  } finally {
    $ErrorActionPreference = $prev
  }
  return [pscustomobject]@{ Code = $code; Out = @($out | ForEach-Object { $_.ToString() }) }
}

function Test-AnyPattern {
  param([string]$Text, [string[]]$Patterns)
  foreach ($p in $Patterns) {
    if ($Text -match $p) { return $p }
  }
  return $null
}

try {
  # ---------- 0. locate repository ----------
  $probe = Invoke-Git -GitArgs @('rev-parse', '--show-toplevel') -Cwd $Repo
  if ($probe.Code -ne 0 -or @($probe.Out | Where-Object { $_ }).Count -eq 0) {
    Write-Fail ("not a git repository -> {0}" -f $Repo)
  }
  $script:repoRoot = (@($probe.Out | Where-Object { $_ })[0]).Trim()

  $branchRaw = Invoke-Git @('rev-parse', '--abbrev-ref', 'HEAD')
  $branch = if ($branchRaw.Code -eq 0) { ($branchRaw.Out -join '').Trim() } else { '(unknown)' }
  $headRaw = Invoke-Git @('rev-parse', 'HEAD')
  $head = if ($headRaw.Code -eq 0) { ($headRaw.Out -join '').Trim() } else { '(no commit yet)' }
  $remotes = Invoke-Git @('remote', '-v')
  if ($remotes.Code -ne 0) { Write-Fail 'git remote -v failed' }

  Write-Output ("repo:    {0}" -f $script:repoRoot)
  Write-Output ("branch:  {0}" -f $branch)
  Write-Output ("head:    {0}" -f $head)
  Write-Output ("remotes: {0}" -f ((@($remotes.Out) | Where-Object { $_ -match '\S' }) -join ' | '))

  # ---------- 1. staged files ----------
  $stagedRaw = Invoke-Git @('diff', '--cached', '--name-only', '-z', '--diff-filter=ACMR')
  if ($stagedRaw.Code -ne 0) { Write-Fail 'git diff --cached --name-only failed (index unreadable)' }
  $stagedText = ($stagedRaw.Out -join '')
  $staged = @($stagedText -split [char]0 | Where-Object { $_ -and $_.Trim() })

  Write-Output ("staged:  {0}" -f $staged.Count)
  if ($staged.Count -eq 0) {
    Write-Output 'RESULT: PASS (nothing staged)'
    exit 0
  }

  # index modes (detect gitlinks/submodules)
  $lsRaw = Invoke-Git @('ls-files', '-s', '-z')
  if ($lsRaw.Code -ne 0) { Write-Fail 'git ls-files -s failed (index unreadable)' }
  $modeMap = @{}
  foreach ($rec in (($lsRaw.Out -join '') -split [char]0)) {
    if (-not $rec) { continue }
    $tab = $rec.IndexOf("`t")
    if ($tab -lt 0) { continue }
    $meta = $rec.Substring(0, $tab)
    $p = $rec.Substring($tab + 1)
    if ($meta.Length -ge 6) { $modeMap[$p] = $meta.Substring(0, 6) }
  }

  # ---------- 2. checks ----------
  $namePatterns = @(
    '(^|/)\.env(\.|$)',
    '(^|/)id_(rsa|ed25519|ecdsa|dsa)(\.|$)',
    '\.(pem|key|p12|pfx|jks|keystore)$',
    '(^|/)(credentials?|cookies?|secrets?)(\.|/|$)',
    '\.(sqlite3?|db|mdb)$',
    '(^|/)(saves?|savegames?)/',
    '(^|/)node_modules/',
    '(^|/)\.git/'
  )
  $binaryLikePatterns = @(
    '\.(zip|7z|rar|tar|gz|xz|bz2|iso)$',
    '\.(mp4|mkv|avi|mov|exe|dll|so|bin|onnx|pt|pth|safetensors|pdf|docx|xlsx|pptx|png|jpe?g|gif|webp|woff2?|ttf|otf)$'
  )
  $secretPatterns = @(
    'AKIA[0-9A-Z]{16}',
    'ASIA[0-9A-Z]{16}',
    'gh[pousr]_[A-Za-z0-9]{20,}',
    'github_pat_[A-Za-z0-9_]{20,}',
    'sk-[A-Za-z0-9]{20,}',
    'xox[abprs]-[A-Za-z0-9-]{10,}',
    '-----BEGIN [A-Z ]*PRIVATE KEY-----',
    'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}',
    '\b(api[_-]?key|access[_-]?token|secret|password|passwd)\b\s*[:=]\s*["'']?[A-Za-z0-9_\-\.]{12,}',
    # 说明：'Cookie' 与 ':' 分开拼接，避免脚本自身被该规则自反命中（见 README「自反命中」）
    ('Cookie' + ':\s*\S{10,}')
  )
  $maxFileMb = 5
  $warnFileMb = 1

  # ---- ADAPTER DELTA: 目录前缀 + 精确文件两种条目 ----
  # 语义：每条都当作目录前缀（与上游一致）；不带结尾 / 的条目同时按精确文件匹配。
  # 这样 '.ai/'（目录）、'.ai'（上游写法）、'README.md'（根文件）、'.gitignore'（点开头文件）都能正确命中，
  # 不做“有点就是文件”的猜测——点开头的目录（.ai/.github）会被误判。
  $scopeDir = @()
  $scopeFile = @()
  foreach ($entry in @($AllowPath)) {
    if (-not $entry) { continue }
    $v = ([string]($entry -replace '\\', '/')).Trim()
    if ($v -eq '') { continue }
    $scopeDir = $scopeDir + @($v.TrimEnd('/') + '/')
    if (-not $v.EndsWith('/')) { $scopeFile = $scopeFile + @($v.TrimEnd('/')) }
  }

  foreach ($file in $staged) {
    $norm = ($file -replace '\\', '/')
    $tag = '[ok]'

    # 2.1 scope
    if (($scopeDir.Count + $scopeFile.Count) -gt 0) {
      $inScope = $false
      foreach ($s in $scopeDir) {
        if ($norm.StartsWith($s, [System.StringComparison]::OrdinalIgnoreCase)) { $inScope = $true; break }
      }
      if (-not $inScope) {
        foreach ($f in $scopeFile) {
          if ([string]::Equals($norm, $f, [System.StringComparison]::OrdinalIgnoreCase)) { $inScope = $true; break }
        }
      }
      if (-not $inScope) {
        $all = @($scopeDir) + @($scopeFile)
        $issues.Add("$norm -> outside allowed scope ($($all -join ', '))")
        $tag = '[BLOCK]'
      }
    }

    # 2.2 sensitive filenames
    $hit = Test-AnyPattern -Text $norm -Patterns $namePatterns
    if ($hit) {
      $issues.Add("$norm -> sensitive filename pattern '$hit'")
      $tag = '[BLOCK]'
    }

    # 2.3 index entry sanity (gitlink / unreadable index object)
    $mode = $modeMap[$norm]
    if (-not $mode) { Write-Fail ("index entry mode not found for {0}" -f $norm) }
    if ($mode -eq '160000') {
      $issues.Add("$norm -> gitlink/submodule is not allowed in checkpoint scope")
      $tag = '[BLOCK]'
    }

    # 2.4 staged blob size (index object, not working tree)
    $sizeRaw = Invoke-Git @('cat-file', '-s', ":$norm")
    if ($sizeRaw.Code -ne 0) { Write-Fail ("cannot read staged blob size for {0}" -f $norm) }
    $sizeBytes = 0
    if (-not [int64]::TryParse((($sizeRaw.Out -join '').Trim()), [ref]$sizeBytes)) {
      Write-Fail ("cannot parse staged blob size for {0}" -f $norm)
    }
    $sizeMb = [math]::Round($sizeBytes / 1MB, 2)
    if ($sizeMb -ge $maxFileMb) {
      $issues.Add(("{0} -> {1} MB exceeds {2} MB limit" -f $norm, $sizeMb, $maxFileMb))
      $tag = '[BLOCK]'
    } elseif ($sizeMb -ge $warnFileMb) {
      $warnings.Add(("{0} -> {1} MB (large, review)" -f $norm, $sizeMb))
      if ($tag -eq '[ok]') { $tag = '[WARN]' }
    }

    # 2.5 binary detection from staged content (git numstat flags NUL-byte blobs)
    $nsRaw = Invoke-Git @('diff', '--cached', '--numstat', '-z', '--', $norm)
    if ($nsRaw.Code -ne 0) { Write-Fail ("git diff --numstat failed for {0}" -f $norm) }
    $nsText = ($nsRaw.Out -join '')
    $nsRec = @($nsText -split [char]0 | Where-Object { $_ } | Select-Object -First 1)
    if ($nsRec.Count -lt 1) { Write-Fail ("cannot read staged diff for {0}" -f $norm) }
    $nsParts = $nsRec[0] -split "`t", 3
    if ($nsParts.Count -lt 3) { Write-Fail ("cannot parse numstat for {0}" -f $norm) }
    $isBinary = ($nsParts[0].Trim() -eq '-' -and $nsParts[1].Trim() -eq '-')
    if ($isBinary) {
      $issues.Add("$norm -> binary content (blocked by policy)")
      $tag = '[BLOCK]'
    }

    # 2.6 archive/media extensions are blocked as well (defence in depth)
    $binHit = Test-AnyPattern -Text $norm -Patterns $binaryLikePatterns
    if ($binHit) {
      $issues.Add("$norm -> archive/media pattern '$binHit' (blocked by policy)")
      $tag = '[BLOCK]'
    }

    # 2.7 secret-looking added lines (text blobs only)
    if (-not $isBinary) {
      $diff = Invoke-Git @('diff', '--cached', '-U0', '--no-color', '--', $norm)
      if ($diff.Code -ne 0) { Write-Fail ("git diff -U0 failed for {0}" -f $norm) }
      foreach ($line in $diff.Out) {
        $lineText = $line.ToString()
        if (-not $lineText.StartsWith('+') -or $lineText.StartsWith('+++')) { continue }
        $secretHit = Test-AnyPattern -Text $lineText -Patterns $secretPatterns
        if ($secretHit) {
          $issues.Add("$norm -> secret-like content (pattern: $secretHit)")
          $tag = '[BLOCK]'
          break
        }
      }
    }

    Write-Output ("  {0} {1} ({2} MB)" -f $tag, $norm, $sizeMb)
  }

  # ---------- 3. verdict ----------
  foreach ($w in $warnings) { Write-Output ("WARN:  {0}" -f $w) }
  foreach ($i in $issues) { Write-Output ("BLOCK: {0}" -f $i) }

  if ($issues.Count -gt 0) {
    Write-Output 'RESULT: BLOCKED'
    exit 3
  }
  Write-Output 'RESULT: PASS'
  exit 0
} catch {
  Write-Output ("at: " + $_.InvocationInfo.PositionMessage)
  Write-Output ("stack: " + $_.ScriptStackTrace)
  Write-Fail ("unhandled exception: " + $_.Exception.Message)
}
