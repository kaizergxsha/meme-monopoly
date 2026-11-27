$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot

if (-not (Test-Path (Join-Path $PSScriptRoot 'dist\index.html'))) {
  Write-Host 'Сборка клиента...' -ForegroundColor Cyan
  npm run build
}

$listening = Get-NetTCPConnection -LocalPort 3001 -State Listen -ErrorAction SilentlyContinue
if (-not $listening) {
  Write-Host 'Запуск сервера Мемной Монополии (порт 3001)...' -ForegroundColor Green
  Start-Process powershell -WorkingDirectory $PSScriptRoot -ArgumentList '-NoExit', '-NoProfile', '-Command', 'npm start'
  Start-Sleep -Seconds 2
} else {
  Write-Host 'Сервер на порту 3001 уже запущен.' -ForegroundColor Yellow
}

Write-Host ''
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host '  НЕ ЗАКРЫВАЙТЕ это окно и окно сервера, пока идет игра!' -ForegroundColor Yellow
Write-Host '  Туннель автоматически держит связь и переподключается.' -ForegroundColor Green
Write-Host '  Скопируйте ссылку https://....serveousercontent.com ниже.' -ForegroundColor White
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ''

while ($true) {
  $urlFile = Join-Path $env:TEMP 'meme_monopoly_tunnel_url.txt'
  if (Test-Path $urlFile) { Remove-Item $urlFile -Force -ErrorAction SilentlyContinue }

  $keepAliveJob = Start-Job -ScriptBlock {
    param($path)
    while ($true) {
      Start-Sleep -Seconds 20
      if (Test-Path $path) {
        $u = (Get-Content $path -Raw -ErrorAction SilentlyContinue).Trim()
        if ($u -match '^https://') {
          try {
            Invoke-WebRequest -Uri "$u/api/health" -UseBasicParsing -TimeoutSec 8 | Out-Null
          } catch {
            # ignore transient health ping errors
          }
        }
      }
    }
  } -ArgumentList $urlFile

  try {
    & ssh -T -o StrictHostKeyChecking=no -o ServerAliveInterval=10 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes -o IPQoS=lowdelay -o Compression=yes -R 80:127.0.0.1:3001 serveo.net 2>&1 | ForEach-Object {
      $line = $_.ToString()
      Write-Host $line
      if ($line -match '(https://[a-zA-Z0-9.-]+\.serveousercontent\.com)') {
        Set-Content -Path $urlFile -Value $matches[1] -NoNewline
      }
    }
  } finally {
    Stop-Job $keepAliveJob -ErrorAction SilentlyContinue
    Remove-Job $keepAliveJob -Force -ErrorAction SilentlyContinue
    if (Test-Path $urlFile) { Remove-Item $urlFile -Force -ErrorAction SilentlyContinue }
  }

  Write-Host ''
  Write-Host '[!] Туннель разорвался — переподключаюсь через 2 секунды...' -ForegroundColor Yellow
  Start-Sleep -Seconds 2
}
