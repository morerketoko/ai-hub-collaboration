param(
    [Parameter(Mandatory = $true)][string]$MissingReceiptSha,
    [string]$FixedSha
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$taskId = Split-Path -Leaf $PSScriptRoot
$verifier = Join-Path $PSScriptRoot 'relay-verify.ps1'

function Test-Verification([string]$Name, [string]$Sha, [string]$ExpectedError) {
    $output = & $verifier -TaskId $taskId -FixedSha $Sha
    $exitCode = $LASTEXITCODE
    $actual = $output | ConvertFrom-Json
    if ($ExpectedError) {
        if ($exitCode -ne 1 -or $actual.ok -ne $false -or $actual.error -cne $ExpectedError) {
            throw "$Name failed (exit=$exitCode): $output"
        }
    } elseif ($exitCode -ne 0 -or $actual.ok -ne $true -or $actual.fixed_sha -ne $Sha) {
        throw "$Name failed (exit=$exitCode): $output"
    }
    Write-Host "$Name PASS (verifier exit=$exitCode) $output"
    $output
}

$null = Test-Verification 'wrong SHA' ('0' * 40) 'E_FIXED_SHA'
$null = Test-Verification 'missing receipt' $MissingReceiptSha 'E_RECEIPT_MISSING'
if ($FixedSha) {
    $first = Test-Verification 'valid submission' $FixedSha
    $again = Test-Verification 'repeat read' $FixedSha
    if ($first -cne $again) { throw 'repeat read changed the fixed verification output' }
}
