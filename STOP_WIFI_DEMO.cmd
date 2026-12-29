@echo off
setlocal
cd /d "%~dp0"
findstr /b "running" ".firebase\ump-stop" >nul || exit /b 1
echo stop>".firebase\ump-stop"
echo Waiting for the demo launcher to shut down...
powershell.exe -NoProfile -File demo\cleanup.ps1
