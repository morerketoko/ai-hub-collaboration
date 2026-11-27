#requires -Version 5.1
<#
  共享敏感模式常量（AI-Hub 适配层）
  用途：history-scan.ps1 扫描"已提交但未推送"的历史时复用同一套规则，
        避免历史侧与暂存区侧出现两套不同标准。
  纪律：本文件的数组必须与 precheck.ps1 内的同名数组逐项一致，
        由 tests\regression-p12.ps1 的 T1 用例做 AST 比对断言。
  注意：'Cookie' 与 ':\s*\S{10,}' 分两段拼接，避免规则源码被自身命中。
#>

$NAME_PATTERNS = @(
  '(^|/)\.env(\.|$)',
  '(^|/)id_(rsa|ed25519|ecdsa|dsa)(\.|$)',
  '\.(pem|key|p12|pfx|jks|keystore)$',
  '(^|/)(credentials?|cookies?|secrets?)(\.|/|$)',
  '\.(sqlite3?|db|mdb)$',
  '(^|/)(saves?|savegames?)/',
  '(^|/)node_modules/',
  '(^|/)\.git/'
)

$BINARY_PATTERNS = @(
  '\.(zip|7z|rar|tar|gz|xz|bz2|iso)$',
  '\.(mp4|mkv|avi|mov|exe|dll|so|bin|onnx|pt|pth|safetensors|pdf|docx|xlsx|pptx|png|jpe?g|gif|webp|woff2?|ttf|otf)$'
)

$SECRET_PATTERNS = @(
  'AKIA[0-9A-Z]{16}',
  'ASIA[0-9A-Z]{16}',
  'gh[pousr]_[A-Za-z0-9]{20,}',
  'github_pat_[A-Za-z0-9_]{20,}',
  'sk-[A-Za-z0-9]{20,}',
  'xox[abprs]-[A-Za-z0-9-]{10,}',
  '-----BEGIN [A-Z ]*PRIVATE KEY-----',
  'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}',
  '\b(api[_-]?key|access[_-]?token|secret|password|passwd)\b\s*[:=]\s*["'']?[A-Za-z0-9_\-\.]{12,}',
  ('Cookie' + ':\s*\S{10,}')
)

$MAX_FILE_MB = 5
$WARN_FILE_MB = 1
