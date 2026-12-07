param(
    [string]$TaskId,
    [string]$FixedSha
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../..'))
$shaPattern = '\A[0-9a-fA-F]{40}\z'

function Read-Git([string[]]$Arguments, [string]$Failure) {
    $output = @(git --no-replace-objects -C $repo @Arguments 2>$null)
    if ($LASTEXITCODE -ne 0) { throw $Failure }
    $output
}

function Read-Commit([string]$Sha, [string]$Failure) {
    if ($Sha -cnotmatch $shaPattern) { throw $Failure }
    $resolved = Read-Git @('rev-parse', '--verify', "$($Sha)^{commit}") $Failure
    if ($resolved -ne $Sha) { throw $Failure }
    $resolved
}

function Assert-Ancestor([string]$Ancestor, [string]$Descendant, [string]$Failure) {
    Read-Git @('merge-base', '--is-ancestor', $Ancestor, $Descendant) $Failure
}

function Read-Fields([string[]]$Lines, [string]$Failure) {
    if ($Lines.Count -lt 2 -or $Lines[0] -cne '---') { throw $Failure }
    $fields = @{}
    foreach ($line in ($Lines | Select-Object -Skip 1)) {
        if ($line -ceq '---') { return $fields }
        if ($line -cmatch '^([a-z_]+):\s*(.*)$') {
            $key = $Matches[1]
            if ($fields.ContainsKey($key)) { throw $Failure }
            $fields[$key] = $Matches[2].Trim().Trim('"', "'")
        }
    }
    throw $Failure
}

function Read-Blob([string]$Ref, [string]$Failure) {
    $object = Read-Git @('rev-parse', '--verify', $Ref) $Failure
    if ((Read-Git @('cat-file', '-t', $object) $Failure) -cne 'blob') { throw $Failure }
    $object
}

try {
    if ($TaskId -cnotmatch '\A[A-Z][A-Z0-9]*(-[A-Z0-9]+)+\z') { throw 'E_TASK_ID' }
    $fixed = Read-Commit $FixedSha 'E_FIXED_SHA'
    $branch = "task/$TaskId"
    $dir = ".ai/tasks/$TaskId"
    $receiptPath = "$dir/RECEIPT.md"

    $origin = @(Read-Git @('remote', 'get-url', '--all', 'origin') 'E_ORIGIN')
    if ($origin.Count -ne 1 -or $origin[0] -notmatch '\Ahttps://github\.com/morerketoko/ai-hub-collaboration(?:\.git)?\z') {
        throw 'E_ORIGIN'
    }

    $taskctl = Join-Path $repo 'adapters/shared/taskctl.ps1'
    $remoteOutput = & $taskctl -Action remote -TaskId $TaskId -Repo $repo -Remote origin 2>$null
    if ($LASTEXITCODE -ne 0) { throw 'E_REMOTE_LOOKUP' }
    $remote = ($remoteOutput -join [Environment]::NewLine) | ConvertFrom-Json
    if ($remote.count -ne 1 -or $remote.tasks[0].task_id -cne $TaskId -or $remote.tasks[0].ref -cne "refs/heads/$branch") {
        throw 'E_REMOTE_LOOKUP'
    }
    $remoteTip = Read-Commit $remote.tasks[0].sha 'E_REMOTE_COMMIT'
    Assert-Ancestor $fixed $remoteTip 'E_FIXED_OUTSIDE_BRANCH'

    $task = Read-Fields (Read-Git @('show', "$($fixed):$dir/TASK.md") 'E_TASK_MISSING') 'E_TASK_FORMAT'
    if ($task.task_id -cne $TaskId -or $task.branch -cne $branch) { throw 'E_TASK_MISMATCH' }

    $receiptRef = "$($fixed):$receiptPath"
    $receiptBlob = Read-Blob $receiptRef 'E_RECEIPT_MISSING'
    $receipt = Read-Fields (Read-Git @('cat-file', 'blob', $receiptBlob) 'E_RECEIPT_MISSING') 'E_RECEIPT_FORMAT'
    if ($task.status -cnotin @('SUBMITTED', 'REVIEWING', 'ACCEPTED')) { throw 'E_TASK_STATUS' }

    $base = Read-Commit $task.base_commit 'E_BASE_SHA'
    $artifact = Read-Commit $task.artifact_sha 'E_ARTIFACT_SHA'
    $receiptCommit = Read-Commit $task.receipt_sha 'E_RECEIPT_SHA'
    if ($base -eq $artifact -or $artifact -eq $receiptCommit -or $receiptCommit -eq $fixed) { throw 'E_SHA_ORDER' }
    Assert-Ancestor $base $artifact 'E_SHA_ORDER'
    Assert-Ancestor $artifact $receiptCommit 'E_SHA_ORDER'
    Assert-Ancestor $receiptCommit $fixed 'E_SHA_ORDER'
    if ($task.head_sha -and $task.head_sha -ne $artifact) { throw 'E_ARTIFACT_MISMATCH' }

    if ((Read-Blob "$($receiptCommit):$receiptPath" 'E_RECEIPT_SHA') -cne $receiptBlob -or
        (Read-Git @('log', '-1', '--format=%H', $fixed, '--', $receiptPath) 'E_RECEIPT_SHA') -cne $receiptCommit) {
        throw 'E_RECEIPT_SHA'
    }
    if ($receipt.ContainsKey('receipt_sha') -or $receipt.task_id -cne $TaskId -or $receipt.branch -cne $branch -or
        $receipt.status -cne 'SUBMITTED' -or $receipt.executor -cne $task.claimed_by -or -not $receipt.executor -or
        ($task.executor -cne 'any' -and $receipt.executor -cne $task.executor) -or
        $receipt.result -cnotin @('PASS', 'PARTIAL', 'FAIL', 'BLOCKED') -or $receipt.result -cne $task.result -or
        $receipt.base_sha -ne $base -or $receipt.artifact_sha -ne $artifact) {
        throw 'E_RECEIPT_MISMATCH'
    }
    $observed = Read-Commit $receipt.remote_head 'E_RECEIPT_REMOTE'
    Assert-Ancestor $artifact $observed 'E_RECEIPT_REMOTE'
    Assert-Ancestor $observed $fixed 'E_RECEIPT_REMOTE'

    $deliverables = @("$dir/relay-verify.ps1", "$dir/README.md")
    foreach ($path in $deliverables) {
        if ((Read-Blob "$($artifact):$path" 'E_DELIVERABLE_MISSING') -cne (Read-Blob "$($fixed):$path" 'E_DELIVERABLE_MISSING')) {
            throw 'E_DELIVERABLE_MISMATCH'
        }
    }
    if (-not (Read-Git (@('diff-tree', '--no-commit-id', '--name-only', '-r', $artifact, '--') + $deliverables) 'E_ARTIFACT_SHA')) {
        throw 'E_ARTIFACT_EMPTY'
    }

    [ordered]@{
        ok = $true
        task_id = $TaskId
        branch = $branch
        fixed_sha = $fixed
        artifact_sha = $artifact
        receipt_sha = $receiptCommit
        status = $task.status
    } | ConvertTo-Json -Compress
    exit 0
} catch {
    $message = $_.Exception.Message
    $code = if ($message -cmatch '\AE_[A-Z_]+\z') { $message } else { 'E_UNEXPECTED' }
    @{ ok = $false; error = $code } | ConvertTo-Json -Compress
    exit 1
}
