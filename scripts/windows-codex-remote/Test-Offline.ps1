#requires -Version 7.4
# Offline regression. No desktop, shell commands, network adapter, or controller required.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'Test-CodexDesktop.ps1')
$script:checks=0
function Assert-Case($Name,$Pass) {
    if (!$Pass) { throw "FAILED $Name" }
    $script:checks++
}
function New-Sample {
    [ordered]@{
        Desktop='Running';Server='Running';DesktopPID=11;ServerPID=22;VergeCore=33
        Control='SupportedCore';Tun='Off';AdapterUp=$false;TunRoute=$false
        RemoteTools=@{};Durable='connecting';DurableUtc=[datetimeoffset]::UtcNow.AddMinutes(-1).ToString('o')
        CloudTcp='SynSent';Route='Physical';RecentSocketErrors=2;Evidence='CachedDnsMatch';ProxyListening=$true
    }
}
# All live operations are replaced before running the orchestration function.
function Get-DesktopProbe {
    if (!$script:Samples.Count) {throw 'Unexpected probe'}
    $script:Samples.Dequeue()
}
function Get-VergeRuntime([int]$CoreId,[switch]$Enable) {
    $script:Calls++
    if (!$Enable -or $CoreId -ne 33) {throw 'unexpected write'}
    if ($script:Reject) {throw 'simulated unsupported operation'}
}
function Start-Sleep([int]$Seconds) { }
function Test-Scenario($Title,$Frames,$Code,$Writes,[bool]$RepairMode=$true,[bool]$RejectWrite=$false) {
    $script:Samples=[Collections.Queue]::new()
    foreach ($sample in $Frames) { $script:Samples.Enqueue($sample) }
    $script:Calls=0; $script:Reject=$RejectWrite
    $result=Invoke-DeliveryCheck -AllowRepair:$RepairMode
    Assert-Case $Title ($result.ExitCode -eq $Code -and $script:Calls -eq $Writes -and $script:Samples.Count -eq 0)
}
Test-Scenario 'read only by default' (New-Sample) 30 0 $false
foreach ($case in @(
    @('Desktop','NotDetected',10), @('Server','Ambiguous',10),
    @('RecentSocketErrors',1,40), @('Evidence','DesktopSocketOnly',40), @('CloudTcp','Unconfirmed',40),
    @('ProxyListening',$false,40), @('Route','Other',40), @('Tun','On',32),
    @('AdapterUp',$true,32), @('Control','Unavailable',31), @('Tun','Unknown',31)
)) {
    $x=New-Sample; $x[$case[0]]=$case[1]
    Test-Scenario $case[0] $x $case[2] 0
}
$x=New-Sample; $x.VergeCore=34
Test-Scenario 'changed process' @((New-Sample),$x) 30 0
$x=New-Sample; $x.Tun='On'; $x.AdapterUp=$true; $x.TunRoute=$true
$x.Durable='connected'; $x.CloudTcp='Established'; $x.Route='Tun'
Test-Scenario 'enable once then verify' @((New-Sample),(New-Sample),$x) 0 1
Test-Scenario 'no-op while active' $x 0 0
Test-Scenario 'rejected controller, no retry' @((New-Sample),(New-Sample),(New-Sample)) 31 1 $true $true
Test-Scenario 'accepted but ineffective' @((New-Sample),(New-Sample),(New-Sample)) 31 1
$now=[datetimeoffset]::UtcNow
$stamp=$now.UtcDateTime.ToString('o')
$rows=@(
    "$stamp info [example] app_server_connection.websocket_error connectionId=4 hostKind=durable message=timeout"
    "$stamp info [example] app_server_connection.websocket_error connectionId=4 hostKind=durable message=timeout"
    "$stamp info [example] Sending server response callId=example isRemoteHost=true success=false tool=read_thread"
    "$stamp info [example] Sending server response callId=example2 isRemoteHost=false success=true tool=read_thread"
)
$events=Read-DesktopEvents $rows $now.AddMinutes(-1)
Assert-Case 'duplicate connection id' ($events.Failures -eq 1)
Assert-Case 'local success cannot mask remote failure' ($events.Tools.read_thread.Result -eq 'Failed')
$x.RemoteTools=$events.Tools
Test-Scenario 'readback failure does not change network' $x 20 0
$rows+="$stamp info [example] remote_connections.connection_state_changed error=null hostId=durable progress=null state=connected"
$events=Read-DesktopEvents $rows $now.AddMinutes(-1)
Assert-Case 'reconnect clears prior transport errors' ($events.Failures -eq 0 -and $events.State -eq 'connected')
$events=Read-DesktopEvents $rows $now.AddSeconds(1)
Assert-Case 'old instance ignored' ($events.State -eq 'Unknown' -and $events.Tools.Count -eq 0)
"PASS $script:checks offline cases"
