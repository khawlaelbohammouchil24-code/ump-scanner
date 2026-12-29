# Only handle a residual Java emulator started by this checkout during this run.

$ErrorActionPreference = 'Stop'
$listener = Get-NetTCPConnection -LocalAddress 127.0.0.1 -State Listen -LocalPort 8080 -ErrorAction SilentlyContinue
if (!$listener) { exit 0 }
$ProcessId = $listener.OwningProcess
$initial = Get-CimInstance Win32_Process -Filter "ProcessId=$ProcessId"
if (!$initial -or $initial.CreationDate -gt (Get-Item '.firebase/ump-stop').LastWriteTime) { exit 0 }
$Started = $initial.CreationDate.Ticks
Start-Sleep -Seconds 12
$process = Get-CimInstance Win32_Process -Filter "ProcessId=$ProcessId"
if (!$process -or $process.CreationDate.Ticks -ne $Started) { exit 0 }
$rules = Join-Path (Get-Location) 'firestore.rules'
if ($process.Name -eq 'java.exe' -and $process.CommandLine.Contains($rules) -and
    $process.CommandLine -match 'cloud-firestore-emulator.*--port 8080 .*--project_id demo-ump ') {
    Stop-Process -Id $ProcessId
}
