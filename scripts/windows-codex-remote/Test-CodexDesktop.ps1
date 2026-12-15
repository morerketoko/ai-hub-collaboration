#requires -Version 7.4
<#
.SYNOPSIS
Read-only Windows Codex desktop diagnostics. -Repair permits one guarded TUN enable.
No synthetic thread traffic. See USAGE.md for status codes and remote acceptance.
#>
[CmdletBinding()]
param([switch]$Repair, [switch]$Json)
$ErrorActionPreference = 'Stop'

# No writes to disk. The named pipe must belong to the observed Verge child.
function Get-VergeRuntime {
    param([int]$CoreId, [switch]$Enable)
    if (-not ('DesktopVergePipe' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Net.Http;
using System.IO.Pipes;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Win32.SafeHandles;
public static class DesktopVergePipe {
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool GetNamedPipeServerProcessId(SafePipeHandle h, out uint pid);
    static async Task<string> Query(int expected, string path, bool enable) {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(6));
        using var h = new SocketsHttpHandler { UseProxy=false, AllowAutoRedirect=false, UseCookies=false };
        h.ConnectCallback = async (ctx, ct) => {
            var p = new NamedPipeClientStream(".", "verge-mihomo", PipeDirection.InOut,
                PipeOptions.Asynchronous, System.Security.Principal.TokenImpersonationLevel.Identification);
            try {
                await p.ConnectAsync(1200, ct).ConfigureAwait(false);
                if (!GetNamedPipeServerProcessId(p.SafePipeHandle, out var pid) || pid != expected)
                    throw new InvalidOperationException("Unexpected pipe owner");
                return p;
            } catch { p.Dispose(); throw; }
        };
        using var client = new HttpClient(h) { MaxResponseContentBufferSize = 262144 };
        using var req = new HttpRequestMessage(enable ? HttpMethod.Patch : HttpMethod.Get, "http://localhost/"+path);
        if (enable) req.Content = new StringContent("{\"tun\":{\"enable\":true}}", Encoding.UTF8, "application/json");
        using var resp = await client.SendAsync(req, deadline.Token).ConfigureAwait(false);
        resp.EnsureSuccessStatusCode();
        return await resp.Content.ReadAsStringAsync().ConfigureAwait(false);
    }
    public static string ReadVersion(int pid) => Query(pid,"version",false).GetAwaiter().GetResult();
    public static string ReadConfig(int pid) => Query(pid,"configs",false).GetAwaiter().GetResult();
    public static void Enable(int pid) => Query(pid,"configs",true).GetAwaiter().GetResult();
}
'@
    }
    $version = ([DesktopVergePipe]::ReadVersion($CoreId) | ConvertFrom-Json).version
    $tun = ([DesktopVergePipe]::ReadConfig($CoreId) | ConvertFrom-Json -AsHashtable)['tun']
    $supported = $version -eq 'v1.19.15' -and $tun.enable -is [bool] -and $tun.'auto-route' -eq $true
    if ($Enable) {
        if (!$supported -or $tun.enable) { throw 'Verge state changed' }
        [DesktopVergePipe]::Enable($CoreId)
        return
    }
    [pscustomobject]@{Enabled=$tun.enable; Device=$tun.device; Supported=$supported}
}

function Read-DesktopEvents {
    param([string[]]$Lines, [datetimeoffset]$Since)
    $state='Unknown'; $stateAt=$null; $failures=@{}; $tools=@{}; $started=@{}
    foreach ($line in $Lines) {
        if ($line -notmatch '^(\d{4}-\d\d-\d\dT[\d:.]+Z) ' -or
            $line -notmatch 'host(Id|Kind)=durable\b|isRemoteHost=true\b') { continue }
        $when=[datetimeoffset]::MinValue
        if (![datetimeoffset]::TryParse($line.Split(' ')[0],[ref]$when) -or $when -lt $Since) { continue }
        if ($line -match 'remote_connections\.connection_state_changed .*hostId=durable .*?\bstate=(\w+)' -or
            $line -match 'app_server_connection\.state_changed .*hostId=durable .*?\bnext=(\w+)') {
            $state=$Matches[1]; $stateAt=$when
            if ($state -eq 'connected') { $failures.Clear() }
        } elseif ($line -match 'app_server_connection\.websocket_error .*hostKind=durable\b') {
            $state='error'; $stateAt=$when
            if ($line -match 'connectionId=(\d+)' -and $when -ge [datetimeoffset]::UtcNow.AddMinutes(-4)) {
                $failures[$Matches[1]]=$when
            }
        } elseif ($line -match 'isRemoteHost=true\b' -and
                  $line -match '\btool=(list_threads|read_thread|send_message_to_thread|create_thread)\b') {
            $name=$Matches[1]
            if ($line -notmatch '\bcallId=([^\s]+)') { continue }
            $key=$Matches[1]
            if ($line.Contains('dynamic_app_tool_renderer_execution_started')) {
                $started[$key]=$name
                $tools[$name]=@{Result='Pending';Utc=$when.UtcDateTime.ToString('o');Key=$key}
            } elseif ($line.Contains('Sending server response') -and $line -match '\bsuccess=(true|false)\b') {
                if ($tools[$name] -and $tools[$name].Key -ne $key -and $started.ContainsKey($key)) { continue }
                $result=if ($Matches[1] -eq 'true') {'OK'} else {'Failed'}
                $tools[$name]=@{Result=$result;Utc=$when.UtcDateTime.ToString('o');Key=$key}
            }
        }
    }
    foreach ($entry in $tools.Values) { $entry.Remove('Key') }
    [pscustomobject]@{State=$state; StateAt=$stateAt; Failures=$failures.Count; Tools=$tools}
}

function Get-CurrentEvents {
    param($Package,$Root,$Worker)
    $folder=Join-Path $env:LOCALAPPDATA "Packages\$($Package.PackageFamilyName)\LocalCache\Local\Codex\Logs"
    $utc=[datetime]::UtcNow
    $since=[datetimeoffset]$Worker.CreationDate
    $paths=foreach ($day in @($utc.AddDays(-1),$utc)) {
        $d=Join-Path $folder $day.ToString('yyyy/MM/dd',[cultureinfo]::InvariantCulture)
        foreach ($idValue in @($Root.ProcessId,$Worker.ProcessId)) {
            Get-ChildItem -LiteralPath $d -Filter "codex-desktop-*-$idValue-t0-*.log" -File -ErrorAction SilentlyContinue
        }
    }
    $lines=foreach ($f in ($paths | Sort-Object Name -Descending | Select-Object -First 12)) {
        Get-Content -LiteralPath $f.FullName -Tail 4500 -Encoding UTF8 -ErrorAction SilentlyContinue |
            Where-Object { $_ -match 'host(Id|Kind)=durable\b|isRemoteHost=true\b' }
    }
    Read-DesktopEvents -Lines @($lines | Sort-Object) -Since $since
}

function Get-DesktopProbe {
    $s=[ordered]@{
        Machine='LocalExecutionConfirmed'; Package='Unknown'; Desktop='Unknown'; Server='Unknown'
        ServerPID=$null; DesktopPID=$null; Version='Unknown'; Durable='Unknown'; DurableUtc=$null
        RecentSocketErrors=0; RemoteTools=@{}; NativeRoundTrip='RequiresRemoteReadback'
        VergeCore=$null; Control='Unavailable'; Tun='Unknown'; AdapterUp=$false; TunRoute=$false
        CloudTcp='Unconfirmed'; Route='Unconfirmed'; ProxyListening=$false; Evidence='None'
    }
    $package=Get-AppxPackage -Name OpenAI.Codex -ErrorAction SilentlyContinue | Select-Object -First 1
    $procs=@(Get-CimInstance Win32_Process -Filter "Name='ChatGPT.exe' OR Name='codex.exe' OR Name='clash-verge.exe' OR Name='verge-mihomo.exe'")
    $cores=@($procs | Where-Object Name -eq 'verge-mihomo.exe')
    if ($cores.Count -eq 1 -and ($procs | Where-Object {
        $_.Name -eq 'clash-verge.exe' -and $_.ProcessId -eq $cores[0].ParentProcessId -and $_.CreationDate -le $cores[0].CreationDate
    })) {
        $s.VergeCore=$cores[0].ProcessId
        try {
            $runtime=Get-VergeRuntime $s.VergeCore
            $s.Control=if ($runtime.Supported) {'SupportedCore'} else {'ReadOnly'}
            if ($runtime.Enabled -is [bool]) { $s.Tun=if ($runtime.Enabled) {'On'} else {'Off'} }
        } catch { $s.Control='Unavailable' }
    }
    $device=if ($runtime.Device) { $runtime.Device } else { 'Meta' }
    $ad=Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq $device -and $_.Status -eq 'Up' } | Select-Object -First 1
    if ($ad) {
        $s.AdapterUp=$true
        $s.TunRoute=[bool](Get-NetRoute -InterfaceIndex $ad.ifIndex -ErrorAction SilentlyContinue |
            Where-Object DestinationPrefix -in '0.0.0.0/0','0.0.0.0/1','128.0.0.0/1','::/0')
    }
    if (!$package) { $s.Desktop='PackageNotVisible'; return $s }
    $s.Package=$package.Version.ToString()
    $desktop=@($procs | Where-Object { $_.Name -in 'ChatGPT.exe','Codex.exe' -and
        $_.ExecutablePath -and $_.ExecutablePath.StartsWith($package.InstallLocation+'\',[StringComparison]::OrdinalIgnoreCase) -and
        $_.CommandLine -notmatch '\bapp-server\b' })
    if (!$desktop.Count) { $s.Desktop='NotDetected';return $s }
    $s.Desktop='Running'
    $servers=@($procs | Where-Object { $_.Name -eq 'codex.exe' -and $_.CommandLine -match '(?:^|\s)app-server(?:\s|$)' -and $_.ParentProcessId -in $desktop.ProcessId })
    if ($servers.Count -ne 1) { $s.Server=if ($servers.Count) {'Ambiguous'} else {'NotDetected'};return $s }
    $server=$servers[0]
    $worker=$desktop | Where-Object ProcessId -eq $server.ParentProcessId
    $main=$desktop | Where-Object ProcessId -eq $worker.ParentProcessId
    if (!$main) { $main=$worker }
    if ($worker.CreationDate -gt $server.CreationDate) {return $s}
    $s.DesktopPID=$main.ProcessId; $s.ServerPID=$server.ProcessId; $s.Server='Running'
    $binary=Join-Path $package.InstallLocation 'app\resources\codex.exe'
    try {
        if ($server.ExecutablePath -and (Get-FileHash -LiteralPath $binary).Hash -eq (Get-FileHash -LiteralPath $server.ExecutablePath).Hash) {
            $ver=& $binary --version 2>$null
            if ($LASTEXITCODE -eq 0 -and $ver -match '^codex-cli ([\w.+-]+)$') { $s.Version=$Matches[1] }
        }
    } catch { $s.Version='Unknown' }
    $events=Get-CurrentEvents $package $main $worker
    $s.Durable=$events.State; $s.RemoteTools=$events.Tools; $s.RecentSocketErrors=$events.Failures
    if ($events.StateAt) { $s.DurableUtc=$events.StateAt.UtcDateTime.ToString('o') }

    $hostName='codex-cloud-backend.chatgpt.com'
    $ips=@(Get-DnsClientCache -Entry $hostName -ErrorAction SilentlyContinue | ForEach-Object Data)
    $tcp=@(Get-NetTCPConnection -OwningProcess $worker.ProcessId -RemotePort 443 -ErrorAction SilentlyContinue |
        Where-Object State -in 'Established','SynSent')
    $known=@($tcp | Where-Object RemoteAddress -in $ips)
    $socket=if ($known.Count -eq 1) { $known[0] } elseif ($tcp.Count -eq 1) { $tcp[0] }
    if ($socket) {
        $s.Evidence=if ($known.Count -eq 1) {'CachedDnsMatch'} else {'DesktopSocketOnly'}
        $s.CloudTcp=$socket.State.ToString()
        $route=Find-NetRoute -RemoteIPAddress $socket.RemoteAddress -ErrorAction SilentlyContinue | Select-Object -Last 1
        if ($route) {
            if ($ad -and $route.InterfaceIndex -eq $ad.ifIndex) { $s.Route='Tun' }
            elseif ((Get-NetAdapter -InterfaceIndex $route.InterfaceIndex -ErrorAction SilentlyContinue).HardwareInterface) { $s.Route='Physical' }
            else { $s.Route='Other' }
        }
    }
    try {
        $dest=[uri]("https://"+$hostName+'/')
        $proxy=[Net.WebRequest]::GetSystemWebProxy().GetProxy($dest)
        if ($proxy.IsLoopback -and $s.VergeCore) {
            $s.ProxyListening=[bool](Get-NetTCPConnection -State Listen -LocalPort $proxy.Port -OwningProcess $s.VergeCore -ErrorAction SilentlyContinue)
        }
    } catch { $s.ProxyListening=$false }
    return $s
}

function Get-DeliveryDecision {
    param($Snapshot)
    $x=$Snapshot
    if ($x.Desktop -ne 'Running' -or $x.Server -ne 'Running') { return 'DesktopUnavailable' }
    if ($x.Durable -eq 'connected') {
        foreach ($tool in $x.RemoteTools.Values) {
            if ($tool.Result -eq 'Failed' -and [datetimeoffset]$tool.Utc -ge [datetimeoffset]$x.DurableUtc) { return 'RemoteToolFailed' }
        }
        if ($x.Tun -eq 'On' -and (!$x.AdapterUp -or !$x.TunRoute)) { return 'CheckTun' }
        if ($x.CloudTcp -eq 'Established') { return 'ConnectedCheckRemote' }
        return 'CheckTransport'
    }
    if ($x.Tun -eq 'On' -or $x.AdapterUp) { return 'CheckTun' }
    if ($x.Durable -notin 'error','connecting' -or $x.RecentSocketErrors -lt 2 -or
        $x.CloudTcp -ne 'SynSent' -or $x.Evidence -ne 'CachedDnsMatch' -or $x.Route -ne 'Physical') { return 'CheckTransport' }
    if ($x.Control -ne 'SupportedCore' -or $x.Tun -ne 'Off' -or !$x.VergeCore) { return 'ManualTun' }
    if (!$x.ProxyListening) { return 'CheckTransport' }
    return 'Eligible'
}

function Invoke-DeliveryCheck {
    param([switch]$AllowRepair)
    $s=Get-DesktopProbe
    $decision=Get-DeliveryDecision $s
    $action='None'
    if ($decision -eq 'Eligible' -and $AllowRepair) {
        $fresh=Get-DesktopProbe
        if ((Get-DeliveryDecision $fresh) -ne 'Eligible' -or $fresh.VergeCore -ne $s.VergeCore -or
            $fresh.DesktopPID -ne $s.DesktopPID -or $fresh.ServerPID -ne $s.ServerPID) {
            $s=$fresh; $decision=Get-DeliveryDecision $fresh; $action='SkippedChangedEvidence'
        } else {
            $action='AttemptedOnce'
            try { Get-VergeRuntime $fresh.VergeCore -Enable }
            catch { $action='EnableUnconfirmed' }
            Start-Sleep -Seconds 4
            $s=Get-DesktopProbe
            if ($s.VergeCore -eq $fresh.VergeCore -and $s.Tun -eq 'On' -and $s.AdapterUp -and $s.TunRoute) {
                $action='TunActive'; $decision=Get-DeliveryDecision $s
            } else { $decision='ManualTun' }
        }
    }
    $s.Decision=$decision; $s.Action=$action
    $s.ExitCode=switch ($decision) {
        'ConnectedCheckRemote' {0}
        'DesktopUnavailable' {10}
        'RemoteToolFailed' {20}
        'Eligible' {30}
        'ManualTun' {31}
        'CheckTun' {32}
        default {40}
    }
    $s.Next=switch ($decision) {
        'ManualTun' {'在 Clash Verge 设置中手动开启“虚拟网卡模式”，然后只读复查。'}
        'DesktopUnavailable' {'核对本机桌面包、窗口与 app-server 实例。'}
        'RemoteToolFailed' {'核对远端失败工具的参数、调用标识和原始错误，先读回，不重复投递。'}
        'Eligible' {'路由证据匹配，核对网络变更授权后可运行 -Repair。'}
        'CheckTun' {'TUN 或网卡已存在。核对有效路由和桌面重连，勿重复开关。'}
        'ConnectedCheckRemote' {'桌面连接有证据。需从远端对同一测试会话执行去重读回验收。'}
        default {'证据不足。等候下一次桌面重连，再核对实际路由与近期日志。'}
    }
    [pscustomobject]$s
}

if ($MyInvocation.InvocationName -ne '.') {
    try { $report=Invoke-DeliveryCheck -AllowRepair:$Repair }
    catch { $report=[pscustomobject]@{Decision='ProbeError';ExitCode=50;ErrorType=$_.Exception.GetType().Name;Line=$_.InvocationInfo.ScriptLineNumber;Next='只读复查，核对当前权限和组件可用性。'} }
    if ($Json) { $report | ConvertTo-Json -Depth 6 }
    else {
        $report | Format-List * -ExcludeProperty RemoteTools
        if ($report.RemoteTools.Count) { $report.RemoteTools | ConvertTo-Json -Depth 4 }
    }
    exit $report.ExitCode
}
