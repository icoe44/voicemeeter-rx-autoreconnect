# uninstall.ps1 -- stop and remove the scheduled task.
# Run in PowerShell:  powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
$ErrorActionPreference = 'SilentlyContinue'

Stop-ScheduledTask       -TaskName 'VoiceMeeter-RX-AutoReconnect'
Unregister-ScheduledTask -TaskName 'VoiceMeeter-RX-AutoReconnect' -Confirm:$false

Write-Host 'Removed scheduled task: VoiceMeeter-RX-AutoReconnect'
Write-Host 'The watcher .ps1 and its log are left in place; delete them manually if you want.'
