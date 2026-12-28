@echo off
setlocal
set "FLUTTER_WINDOWS=false"
cd /d "%~dp0"
if defined ANDROID_HOME set "PATH=%ANDROID_HOME%\platform-tools;%PATH%"
where adb >nul 2>&1 || goto missing
where flutter >nul 2>&1 || goto missing
if not "%~1"=="" set "ANDROID_SERIAL=%~1"
adb get-state >nul 2>&1 || goto choose
for /f "delims=" %%D in ('adb get-serialno') do set "ANDROID_SERIAL=%%D"
echo Using %ANDROID_SERIAL%. Keep START_DEMO.cmd running on this PC.
for %%P in (9099 8080 5001) do (
  adb reverse --no-rebind tcp:%%P tcp:%%P || (
    adb reverse --list | findstr /C:"tcp:%%P tcp:%%P" >nul || goto conflict
  )
)
call flutter run -d "%ANDROID_SERIAL%" --dart-define=UMP_DEMO=true
if errorlevel 1 goto failed
exit /b 0
:choose
adb devices
echo Connect one authorized device or run ANDROID_DEMO.cmd SERIAL.
goto failed
:missing
echo Open a new terminal with Flutter and Android platform-tools on PATH.
goto failed
:conflict
echo Check adb reverse --list for conflicting ports. Existing mappings were preserved.
:failed
pause
exit /b 1
