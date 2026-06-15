# voicemeeter-rx-autoreconnect.ps1
# Watches for the DJI "Wireless Mic Rx" USB receiver. When it (re)appears,
# tells VoiceMeeter to Restart Audio Engine so HARDWARE INPUT 1 rebinds by
# name automatically -- clears the red "device offline" state without any
# manual re-selection. Run hidden at logon.

$ErrorActionPreference = 'Stop'

# ---------------- config ----------------
$UsbMatch = 'VID_2CA3&PID_4011'   # DJI Wireless Mic Rx receiver
$PollSec  = 2                     # how often to check device presence
$SettleMs = 2500                  # wait after plug-in so Windows finishes enumerating
$LogDir   = if ($PSScriptRoot) { $PSScriptRoot } else { $env:TEMP }
$LogPath  = Join-Path $LogDir 'rx-autoreconnect.log'

# ---------------- VoiceMeeter Remote API ----------------
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class VMR {
    [DllImport(@"C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll", CharSet=CharSet.Ansi)]
    public static extern int VBVMR_Login();
    [DllImport(@"C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll", CharSet=CharSet.Ansi)]
    public static extern int VBVMR_Logout();
    [DllImport(@"C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll", CharSet=CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string szParamName, float Value);
}
"@

function Write-Log([string]$m) {
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $m" | Add-Content -Path $LogPath -Encoding utf8
}

function Test-RxPresent {
    [bool](Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue |
        Where-Object { $_.InstanceId -like "*$UsbMatch*" -and $_.Status -eq 'OK' })
}

function Invoke-VMRestart {
    # Login: 0 = ok, 1 = ok but app not running, <0 = error
    $rc = [VMR]::VBVMR_Login()
    if ($rc -lt 0) { Write-Log "VBVMR_Login failed (rc=$rc)"; return }
    if ($rc -eq 1) { Write-Log 'VoiceMeeter not running, skip restart'; [void][VMR]::VBVMR_Logout(); return }
    Start-Sleep -Milliseconds 200
    [void][VMR]::VBVMR_SetParameterFloat('Command.Restart', 1)
    Start-Sleep -Milliseconds 200
    [void][VMR]::VBVMR_Logout()
    Write-Log 'Sent Command.Restart -> engine rebinds Wireless Mic Rx'
}

# ---------------- watch loop ----------------
$prev = Test-RxPresent
Write-Log "watcher started; rx present=$prev"
while ($true) {
    Start-Sleep -Seconds $PollSec
    $now = Test-RxPresent
    if ($now -and -not $prev) {
        Write-Log 'Rx re-connected -> settling'
        Start-Sleep -Milliseconds $SettleMs
        Invoke-VMRestart
    }
    $prev = $now
}
