#requires -Version 5.1
<#
.SYNOPSIS
  注册 KH-AUTO-01 的两个唯一命名计划任务（当前用户、最小权限、不保存明文凭据）。
.DESCRIPTION
  - KnowledgeAtlas-Daily：每天 00:00 运行 kh-atlas-daily.ps1
  - KnowledgeHandoff-Hourly：每 60 分钟运行 kh-hourly-check.ps1（无候选即退出，不调用模型）
  LogonType=Interactive：仅在该用户登录时运行，不存储密码、不提权。
  使用系统 Windows PowerShell 5.1，避免依赖豆包运行时内的 pwsh。
.EXAMPLE
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File register-scheduled-tasks.ps1
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File register-scheduled-tasks.ps1 -Unregister
#>
param(
  [string]$DailyName = 'KnowledgeAtlas-Daily',
  [string]$HourlyName = 'KnowledgeHandoff-Hourly',
  [string]$TaskRoot = 'E:\ai-hub-auto\.ai\tasks\KH-AUTO-01\tools',
  [switch]$Unregister
)

$ErrorActionPreference = 'Stop'
$ps = 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'

if ($Unregister) {
  foreach ($n in @($DailyName, $HourlyName)) {
    if (Get-ScheduledTask -TaskName $n -ErrorAction SilentlyContinue) {
      Unregister-ScheduledTask -TaskName $n -Confirm:$false
      Write-Output "unregistered: $n"
    } else { Write-Output "absent: $n" }
  }
  exit 0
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
  -Principal $principal -Settings $settings -Description 'KH-AUTO-01: Knowledge Atlas daily 00:00 incremental snapshot (task/KH-AUTO-01 branch)' -Force | Out-Null
Register-ScheduledTask -TaskName $HourlyName -Action $hourlyAction -Trigger $hourlyTrigger `
  -Principal $principal -Settings $settings -Description 'KH-AUTO-01: hourly knowledge handoff discovery (no model call when queue empty)' -Force | Out-Null

foreach ($n in @($DailyName, $HourlyName)) {
  $t = Get-ScheduledTask -TaskName $n
  $i = Get-ScheduledTaskInfo -TaskName $n
  Write-Output ("registered: {0} state={1} user={2} next={3}" -f $n, $t.State, $t.Principal.UserId, $i.NextRunTime)
}
