@echo off
setlocal enabledelayedexpansion
title NovaCoin Platform Launcher
color 0A
echo.
echo  NOVACOIN PLATFORM LAUNCHER
echo ============================================================
echo  PLATFORM LAUNCHER v4.0 - Reliable Node Synchronization
echo ============================================================
echo.

:: ── Configuration ─────────────────────────────────────────────
:: Ports the app currently uses. Legacy ports (3005/4005) are also
:: cleared so old zombie processes can never cause EADDRINUSE.
set "BACKEND_PORT=4000"
set "FRONTEND_PORT=3000"
set "PORTS_TO_CLEAR=3000 3005 4000 4005"

:: ── Step 1: Kill lingering processes on all relevant ports ────
echo [1/4] Clearing occupied ports: %PORTS_TO_CLEAR% ...
for %%p in (%PORTS_TO_CLEAR%) do call :KILLPORT %%p
echo    Ports cleared.
echo.

:: ── Step 2: Install backend deps if missing ───────────────────
echo [2/4] Checking backend dependencies...
if not exist "%~dp0backend\node_modules" (
    echo    node_modules not found. Installing...
    pushd "%~dp0backend"
    call npm install
    popd
    echo    Backend dependencies installed.
) else (
    echo    Backend dependencies OK.
)
echo.

:: ── Step 3: Launch backend, then wait until it is truly ready ─
echo [3/4] Starting Backend Engine on port %BACKEND_PORT%...
start "NovaCoin Backend [PORT %BACKEND_PORT%]" cmd /k "cd /d %~dp0backend && echo === NOVACOIN BACKEND ENGINE === && echo Starting Node.js server... && node src/index.js"

echo    Waiting for backend health at http://127.0.0.1:%BACKEND_PORT%/api/health ...
set /a tries=0
:WAIT_BACKEND
set /a tries+=1
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:%BACKEND_PORT%/api/health' -TimeoutSec 2; if ($r.StatusCode -eq 200) { exit 0 } else { exit 1 } } catch { exit 1 }"
if not errorlevel 1 goto BACKEND_READY
if %tries% GEQ 30 goto BACKEND_TIMEOUT
<nul set /p "=."
timeout /t 2 /nobreak >nul
goto WAIT_BACKEND
:BACKEND_TIMEOUT
echo.
echo    WARNING: backend health check timed out (~60s). Launching frontend anyway.
goto AFTER_BACKEND
:BACKEND_READY
echo.
echo    DB READY: Node protocol synchronization successful.
:AFTER_BACKEND
echo.

:: ── Step 4: Install frontend deps if missing, then start ──────
echo [4/4] Starting Frontend on port %FRONTEND_PORT%...
if not exist "%~dp0frontend\node_modules" (
    echo    node_modules not found. Installing...
    pushd "%~dp0frontend"
    call npm install
    popd
)
start "NovaCoin Frontend [PORT %FRONTEND_PORT%]" cmd /k "cd /d %~dp0frontend && echo === NOVACOIN FRONTEND UI === && echo Starting Next.js dev server... && npm run dev"
echo    Frontend window launched.
echo.

:: ── Wait for the frontend dev server to start responding ──────
echo    Waiting for frontend to compile (first run can take a while)...
set /a ftries=0
set "OPEN_URL=http://127.0.0.1:%FRONTEND_PORT%"
:WAIT_FRONT
set /a ftries+=1
call :PORTUP %FRONTEND_PORT% && goto FRONT_READY
call :PORTUP 3005 && set "OPEN_URL=http://127.0.0.1:3005" && goto FRONT_READY
if %ftries% GEQ 60 goto FRONT_TIMEOUT
<nul set /p "=."
timeout /t 2 /nobreak >nul
goto WAIT_FRONT
:FRONT_TIMEOUT
echo.
echo    WARNING: frontend did not respond in time. Opening default URL anyway.
:FRONT_READY
echo.

:: ── Done ──────────────────────────────────────────────────────
echo ============================================================
echo  LAUNCH COMPLETE
echo ============================================================
echo.
echo  Backend API   ^-^>  http://127.0.0.1:%BACKEND_PORT%/api/health
echo  Frontend UI   ^-^>  %OPEN_URL%
echo  Mining        ^-^>  %OPEN_URL%/mining
echo  Admin Panel   ^-^>  %OPEN_URL%/admin
echo.

start "" "%OPEN_URL%"
echo  Press any key to close this launcher window (servers keep running).
pause >nul
endlocal
goto :eof

:: ============================================================
::  Subroutines
:: ============================================================

:: KILLPORT <port> - kill whatever process is LISTENING on <port>.
:: Tries modern PowerShell first, then falls back to netstat for
:: older Windows builds that lack Get-NetTCPConnection.
:KILLPORT
powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort %1 -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue }" >nul 2>&1
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr ":%1 " ^| findstr LISTENING') do taskkill /F /PID %%a >nul 2>&1
goto :eof

:: PORTUP <port> - returns errorlevel 0 if something is accepting
:: TCP connections on 127.0.0.1:<port>, non-zero otherwise.
:PORTUP
powershell -NoProfile -Command "try { (New-Object Net.Sockets.TcpClient).Connect('127.0.0.1', %1); exit 0 } catch { exit 1 }" >nul 2>&1
goto :eof
