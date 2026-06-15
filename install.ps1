# install.ps1 -- register the watcher as a hidden logon scheduled task and start it now.
# Run in PowerShell:  powershell -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = 'Stop'

$script  = Join-Path $PSScriptRoot 'voicemeeter-rx-autoreconnect.ps1'
if (-not (Test-Path $script)) { throw "watcher script not found: $script" }

$action  = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
$trigger = New-ScheduledTaskTrigger -AtLogOn

Register-ScheduledTask -TaskName 'VoiceMeeter-RX-AutoReconnect' `
    -Action $action -Trigger $trigger -RunLevel Highest -Force | Out-Null
Start-ScheduledTask -TaskName 'VoiceMeeter-RX-AutoReconnect'

Write-Host 'Installed and started: VoiceMeeter-RX-AutoReconnect'
Write-Host 'It now runs hidden at every logon. Log: rx-autoreconnect.log next to the script.'
