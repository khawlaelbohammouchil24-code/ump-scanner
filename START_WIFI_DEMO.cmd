@echo off
setlocal
cd /d "%~dp0"
set "PATH=%ProgramFiles%\nodejs;%PATH%"
where java >nul 2>&1 || set "PATH=%ProgramFiles%\Android\Android Studio\jbr\bin;%PATH%"
powershell.exe -NoProfile -Command "& { $ErrorActionPreference='Stop'; foreach($tool in 'node','npm.cmd','npx.cmd','java','flutter'){Get-Command $tool | Out-Null}; $ips=@(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.AddressState -eq 'Preferred' -and $_.IPAddress -match '^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)'}); if(!$ips.Count){throw 'Connect to a trusted private Wi-Fi or hotspot.'}; $ips | Format-Table InterfaceAlias,IPAddress | Out-Host; $addr=Read-Host 'Type laptop IPv4 from above'; $nic=$ips | Where-Object IPAddress -eq $addr; if(!$nic){throw 'Invalid address'}; if((Get-NetConnectionProfile -InterfaceIndex $nic.InterfaceIndex).NetworkCategory -ne 'Private'){throw 'Use a trusted network with a Private Windows profile. See WIFI_DEMO.md'}; if(!(Get-NetFirewallProfile -Name Private).Enabled){throw 'Enable the Private firewall first'}; $env:UMP_EMULATOR_HOST=$addr; & .\demo\services.cmd; exit $LASTEXITCODE }"
if errorlevel 1 (
 echo Check Node 22, Java 21+, Flutter, private network and free ports. See WIFI_DEMO.md
 pause
 exit /b 1
)
