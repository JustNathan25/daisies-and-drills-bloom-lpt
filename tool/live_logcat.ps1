<#
.SYNOPSIS
  Live color-coded Android Logcat tracker for Daisies&Drills: Bloom LPT.
  Streams Flutter errors, warnings, performance tier logs, widget logs, and native crashes.

.EXAMPLE
  .\tool\live_logcat.ps1
#>

$adb = Get-Command adb -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $adb) {
    $fallback = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"
    if (Test-Path $fallback) {
        $adb = $fallback
    } else {
        Write-Host "ERROR: adb.exe not found. Make sure Android SDK platform-tools is installed." -ForegroundColor Red
        exit 1
    }
}

Write-Host "==========================================================" -ForegroundColor Yellow
Write-Host " Daisies&Drills: Bloom LPT - Live Error & Warning Logcat  " -ForegroundColor Yellow
Write-Host " Press Ctrl+C to stop                                     " -ForegroundColor DarkYellow
Write-Host "==========================================================" -ForegroundColor Yellow

$devices = & $adb devices | Select-String -Pattern "\tdevice$"
if (-not $devices) {
    Write-Host "No Android device or emulator detected. Connect a phone (USB Debugging ON) or start an emulator." -ForegroundColor Red
    exit 1
}

& $adb logcat -c
& $adb logcat -v time flutter:V AndroidRuntime:E System.err:W ActivityManager:W BloomReminderReceiver:V BloomDailyQuizWidget:V BloomMotivationWidget:V *:S | ForEach-Object {
    $line = $_
    if ($line -match "BLOOM_ERROR|FATAL EXCEPTION|AndroidRuntime|Exception|Error|overflowed") {
        Write-Host $line -ForegroundColor Red
    } elseif ($line -match "BLOOM_WARN| W/|Warning") {
        Write-Host $line -ForegroundColor Yellow
    } elseif ($line -match "BLOOM_PERF") {
        Write-Host $line -ForegroundColor Green
    } else {
        Write-Host $line -ForegroundColor Cyan
    }
}
