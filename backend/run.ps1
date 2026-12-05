# run.ps1 - shows the IP for the app, then starts the server
$py = "d:\envs\ann\python.exe"          # your ann environment, no need to activate it
if (-not (Test-Path $py)) { $py = "python" }

# The real network is the adapter that has a default gateway
$ip = (Get-NetIPConfiguration |
       Where-Object { $_.IPv4DefaultGateway -ne $null -and $_.NetAdapter.Status -eq 'Up' } |
       Select-Object -First 1).IPv4Address.IPAddress

Write-Host ""
if ($ip) {
    Write-Host "Type this in the app (About > Server address):" -ForegroundColor Cyan
    Write-Host "    http://${ip}:8000" -ForegroundColor Green
} else {
    Write-Host "No Wi-Fi network found. Use the USB cable and the address 127.0.0.1" -ForegroundColor Yellow
}

# If a phone is plugged in by USB, make 127.0.0.1 work too
if (Get-Command adb -ErrorAction SilentlyContinue) {
    $out = adb reverse tcp:8000 tcp:8000 2>&1
    if ($LASTEXITCODE -eq 0) { Write-Host "USB ready: 127.0.0.1 also works" -ForegroundColor Green }
}
Write-Host ""

& $py manage.py runserver 0.0.0.0:8000