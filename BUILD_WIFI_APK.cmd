@echo off
setlocal
cd /d "%~dp0"
set "UMP_EMULATOR_HOST=%~1"
powershell.exe -NoProfile -Command "if($env:UMP_EMULATOR_HOST -notmatch '^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)' -or !(Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -eq $env:UMP_EMULATOR_HOST)){throw 'Pass the laptop IPv4 printed by START_WIFI_DEMO.cmd'}" || exit /b 1
set "FLUTTER_WINDOWS=false"
call flutter pub get || exit /b 1
call flutter build apk --debug --no-pub --dart-define=UMP_DEMO=true --dart-define=UMP_EMULATOR_HOST=%UMP_EMULATOR_HOST% || exit /b 1
echo Install build\app\outputs\flutter-apk\app-debug.apk on both phones.
