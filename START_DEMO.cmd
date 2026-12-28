@echo off
setlocal
set "FLUTTER_WINDOWS=false"
set "FUNCTIONS_DISCOVERY_TIMEOUT=90"
set "npm_config_prefer_offline=true"
cd /d "%~dp0"
echo UMP Scanner - temporary local demo. No cloud deployment.
where flutter >nul 2>&1 || goto missing
set "PATH=%ProgramFiles%\nodejs;%PATH%"
where node >nul 2>&1 || goto missing
where java >nul 2>&1 || set "PATH=%ProgramFiles%\Android\Android Studio\jbr\bin;%PATH%"
where java >nul 2>&1 || goto missing
call flutter pub get || goto failed
call npm --prefix functions ci --no-audit --no-fund || goto failed
call npx -y -p node@22 -p firebase-tools@14.27.0 firebase emulators:exec --project demo-ump --only auth,firestore,functions "node demo/start.js"
if errorlevel 1 goto failed
exit /b 0
:missing
echo Install Flutter, Node.js and Java 21. See LOCAL_DEMO.md.
:failed
echo Copy the first error above if you need help.
pause
exit /b 1
