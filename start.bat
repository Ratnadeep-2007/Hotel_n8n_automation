@echo off
REM =========================================================================
REM  Azure Stay Hotel Management System — Unified All-in-One Launcher
REM  Starts n8n Engine, Hotel CRM Dashboard, and WhatsApp AI Gateway
REM =========================================================================

title Azure Stay Hotel — All-in-One PMS Launcher
setlocal enabledelayedexpansion
cd /d "%~dp0"

echo =========================================================================
echo   🏨  AZURE STAY HOTEL MANAGEMENT SYSTEM — MASTER LAUNCHER
echo =========================================================================
echo.

REM ── Step 1: Check and Start n8n Backend Container ────────────────────────
echo [1/3] Checking n8n Automation Engine...
where docker >nul 2>nul
if %ERRORLEVEL%==0 (
  docker ps -a --format "{{.Names}}" | findstr /I "^n8n$" >nul
  if %ERRORLEVEL%==0 (
    echo [INFO] Starting existing n8n container...
    docker start n8n >nul 2>nul
  ) else (
    echo [INFO] Initializing new n8n container on port 5678...
    docker run -d --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n n8nio/n8n >nul 2>nul
  )
  echo [OK] n8n Engine is active on http://localhost:5678
) else (
  echo [WARN] Docker not detected. Please ensure n8n is running locally on port 5678.
)

REM ── Step 2: Start Hotel CRM Web Server on Port 8000 ──────────────────────
echo.
echo [2/3] Starting Hotel Front-Desk CRM Dashboard...
start "Azure Stay CRM Server (Port 8000)" /min cmd /c "python -m http.server 8000 2>nul || py -m http.server 8000 2>nul || npx --yes http-server -p 8000 -c-1 2>nul"

REM Open CRM Dashboard in Browser
timeout /t 2 /nobreak >nul
start "" "http://localhost:8000/azure_stay_crm.html"
echo [OK] CRM Dashboard launched: http://localhost:8000/azure_stay_crm.html

REM ── Step 3: Start WhatsApp Baileys Gateway on Port 8080 ──────────────────
echo.
echo [3/3] Starting WhatsApp AI Gateway...
cd /d "%~dp0\wp_automation\baileys-gateway"

if not exist "node_modules" (
  echo [INFO] Installing WhatsApp gateway dependencies...
  call npm install --silent
)

REM Open WhatsApp Pairing UI in Browser
timeout /t 2 /nobreak >nul
start "" "http://localhost:8080"

echo.
echo =========================================================================
echo   ✨ ALL SYSTEMS ACTIVE & READY!
echo.
echo   • Hotel CRM Dashboard:   http://localhost:8000/azure_stay_crm.html
echo   • WhatsApp Pairing UI:   http://localhost:8080
echo   • n8n Workflow Engine:   http://localhost:5678
echo.
echo   [WhatsApp Bot Status]: Listening for incoming guest messages below...
echo   (Press Ctrl+C to stop the WhatsApp bot)
echo =========================================================================
echo.

npm run dev
