@echo off
setlocal enabledelayedexpansion
title NovaCoin Platform - Stop / Free Ports
color 0C
echo.
echo ============================================================
echo  NOVACOIN - Stopping servers and freeing ports
echo ============================================================
echo.

:: Ports used by current and legacy configurations.
set "PORTS_TO_CLEAR=3000 3005 4000 4005"

for %%p in (%PORTS_TO_CLEAR%) do (
    echo  Freeing port %%p ...
    call :KILLPORT %%p
)

echo.
echo  Done. All NovaCoin ports are now free.
echo.
pause >nul
endlocal
goto :eof

:: KILLPORT <port> - kill whatever process is LISTENING on <port>.
:: Tries modern PowerShell first, then falls back to netstat for
:: older Windows builds that lack Get-NetTCPConnection.
:KILLPORT
powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort %1 -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue }" >nul 2>&1
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr ":%1 " ^| findstr LISTENING') do taskkill /F /PID %%a >nul 2>&1
goto :eof
