@echo off
title NovaCoin Platform Launcher
color 0A
echo.
echo  ███╗   ██╗ ██████╗ ██╗   ██╗ █████╗  ██████╗ ██████╗ ██╗███╗   ██╗
echo  ████╗  ██║██╔═══██╗██║   ██║██╔══██╗██╔════╝██╔═══██╗██║████╗  ██║
echo  ██╔██╗ ██║██║   ██║██║   ██║███████║██║     ██║   ██║██║██╔██╗ ██║
echo  ██║╚██╗██║██║   ██║╚██╗ ██╔╝██╔══██║██║     ██║   ██║██║██║╚██╗██║
echo  ██║ ╚████║╚██████╔╝ ╚████╔╝ ██║  ██║╚██████╗╚██████╔╝██║██║ ╚████║
echo  ╚═╝  ╚═══╝ ╚═════╝   ╚═══╝  ╚═╝  ╚═╝ ╚═════╝ ╚═════╝ ╚═╝╚═╝  ╚═══╝
echo.
echo ============================================================
echo  PLATFORM LAUNCHER v3.0 - Node Synchronization Protocol
echo ============================================================
echo.

:: ── Step 1: Kill lingering processes ──────────────────────────
echo [1/4] Clearing occupied ports 3000 and 4000...
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr ":3000 "') do taskkill /F /PID %%a 2>nul
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr ":4000 "') do taskkill /F /PID %%a 2>nul
echo    Ports cleared.
echo.

:: ── Step 2: Install backend deps if missing ──────────────────
echo [2/4] Checking backend dependencies...
if not exist "%~dp0backend\node_modules" (
    echo    node_modules not found. Installing...
    cd /d "%~dp0backend"
    call npm install
    echo    Backend dependencies installed.
) else (
    echo    Backend dependencies OK.
)
echo.

:: ── Step 3: Launch backend in its own window ─────────────────
echo [3/4] Starting Backend Engine on port 4000...
start "NovaCoin Backend [PORT 4000]" cmd /k "cd /d %~dp0backend && echo === NOVACOIN BACKEND ENGINE === && echo Starting Node.js server... && node src/index.js"
echo    Backend window launched. Waiting 8 seconds for DB connection...
timeout /t 8 /nobreak >nul
echo    Backend should be live at http://127.0.0.1:4000/api/health
echo.

:: ── Step 4: Install frontend deps if missing, then start ─────
echo [4/4] Starting Frontend on port 3000...
if not exist "%~dp0frontend\node_modules" (
    echo    node_modules not found. Installing...
    cd /d "%~dp0frontend"
    call npm install
)
start "NovaCoin Frontend [PORT 3000]" cmd /k "cd /d %~dp0frontend && echo === NOVACOIN FRONTEND UI === && echo Starting Next.js dev server... && npm run dev"
echo    Frontend window launched.
echo.

:: ── Done ──────────────────────────────────────────────────────
echo ============================================================
echo  LAUNCH COMPLETE - Both servers starting in separate windows
echo ============================================================
echo.
echo  Backend API   ->  http://127.0.0.1:4000/api/health
echo  Frontend UI   ->  http://127.0.0.1:3000
echo  Mining        ->  http://127.0.0.1:3000/mining
echo  Admin Panel   ->  http://127.0.0.1:3000/admin
echo.
echo  Wait ~20 seconds for Next.js to compile, then open the URLs above.
echo.

:: Open browser after short delay
timeout /t 18 /nobreak >nul
start "" "http://127.0.0.1:3000"

pause
