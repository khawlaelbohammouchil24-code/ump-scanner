@echo off
setlocal
set "FUNCTIONS_DISCOVERY_TIMEOUT=90"
set "npm_config_prefer_offline=true"
echo Selected %UMP_EMULATOR_HOST% TCP 9099 8080 5001. Allow only trusted phones on Private firewall. No public access.
call npm --prefix functions ci --no-audit --no-fund || exit /b 1
call npx -y -p node@22 -p firebase-tools@14.27.0 firebase emulators:exec --project demo-ump --only auth,firestore,functions "node demo/wifi.js"
exit /b %errorlevel%
