#requires -Version 5.1
<#
.SYNOPSIS
  注册 / 启停 KH-AUTO-01 的两个最近计划任务（当前用户、最小权限、不保存明文凭据）。
.DESCRIPTION
  - KnowledgeAtlas-Daily：每天 00:00 运行 kh-atlas-daily.ps1
  - KnowledgeHandoff-Hourly：每 60 分钟运行 kh-hourly-check.ps1（内置定时器接管后可停用）
  脚本目录默认取 $PSScriptRoot，不写死本机路径；使用系统 Windows PowerShell 5.1。
.EXAMPLE
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File register-scheduled-tasks.ps1 -Action register
  ... -Action disable | enable | unregister | status
#>
param(
  [ValidateSet('register', 'enable', 'disable', 'unregister', 'status')]
  [string]$Action = 'register',
  [string]$DailyName = 'KnowledgeAtlas-Daily',
  [string]$HourlyName = 'KnowledgeHandoff-Hourly',
  [string]$TaskRoot = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$names = @($DailyName, $HourlyName)

switch ($Action) {
  'unregister' {
    foreach ($n in $names) {
      if (Get-ScheduledTask -TaskName $n -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $n -Confirm:$false
        Write-Output "unregistered: $n"
      } else { Write-Output "absent: $n" }
    }
    exit 0
  }
  'disable' { foreach ($n in $names) { Disable-ScheduledTask -TaskName $n | Out-Null; Write-Output "disabled: $n" }; exit 0 }
  'enable' { foreach ($n in $names) { Enable-ScheduledTask -TaskName $n | Out-Null; Write-Output "enabled: $n" }; exit 0 }
  'status' {
    foreach ($n in $names) {
      $t = Get-ScheduledTask -TaskName $n -ErrorAction SilentlyContinue
      if (-not $t) { Write-Output "absent: $n"; continue }
      $i = Get-ScheduledTaskInfo -TaskName $n
      Write-Output ("{0}: state={1} next={2} lastResult={3}" -f $n, $t.State, $i.NextRunTime, $i.LastTaskResult)
    }
    exit 0
  }
}

$user = "$env:USERDOMAIN\$env:USERNAME"
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew `
  -ExecutionTimeLimit (New-TimeSpan -Hours 1) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

$dailyAction = New-ScheduledTaskAction -Execute $ps `
  -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}\kh-atlas-daily.ps1"' -f $TaskRoot) `
  -WorkingDirectory $TaskRoot
$dailyTrigger = New-ScheduledTaskTrigger -Daily -At '00:00'

$hourlyAction = New-ScheduledTaskAction -Execute $ps `
  -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}\kh-hourly-check.ps1"' -f $TaskRoot) `
  -WorkingDirectory $TaskRoot
$hourlyTrigger = New-ScheduledTaskTrigger -Once -At ((Get-Date).AddMinutes(5)) `
  -RepetitionInterval (New-TimeSpan -Minutes 60) -RepetitionDuration (New-TimeSpan -Days 3650)

Register-ScheduledTask -TaskName $DailyName -Action $dailyAction -Trigger $dailyTrigger `
  -Principal $principal -Settings $settings -Description 'KH-AUTO-01: knowledge atlas daily incremental snapshot' -Force | Out-Null
Register-ScheduledTask -TaskName $HourlyName -Action $hourlyAction -Trigger $hourlyTrigger `
  -Principal $principal -Settings $settings -Description 'KH-AUTO-01: hourly handoff discovery (fallback to built-in scheduler)' -Force | Out-Null

foreach ($n in $names) {
  $t = Get-ScheduledTask -TaskName $n
  $i = Get-ScheduledTaskInfo -TaskName $n
  Write-Output ("registered: {0} state={1} next={2}" -f $n, $t.State, $i.NextRunTime)
}
