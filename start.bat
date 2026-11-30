@echo off
REM =========================================================================
REM  DineFlow & Hotel Automation Suite — Unified Master Launcher
REM  Starts n8n Engine, Reception Dashboards, Digital Menu, and WhatsApp AI
REM =========================================================================

title DineFlow Restaurant & Hotel AI Suite — Master Launcher
setlocal enabledelayedexpansion
cd /d "%~dp0"

cls
echo =========================================================================
echo   🍽️  DINEFLOW RESTAURANT & HOTEL MANAGEMENT AI SUITE
echo =========================================================================
echo.

REM ── Step 1: Check and Start n8n Backend Container ────────────────────────
echo [1/3] Checking n8n Automation Engine (Port 5678)...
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
  echo [OK] n8n Engine active: http://localhost:5678
) else (
  echo [INFO] Docker not detected. Assuming n8n running locally on http://localhost:5678
)

REM ── Step 2: Start Web Server on Port 8000 ────────────────────────────────
echo.
echo [2/3] Starting Local Web Applications Server (Port 8000)...
start "DineFlow Web Server (Port 8000)" /min cmd /c "python -m http.server 8000 2>nul || py -m http.server 8000 2>nul || npx --yes http-server -p 8000 -c-1 2>nul"

REM Open Main Platforms in Default Browser
timeout /t 2 /nobreak >nul
start "" "http://localhost:8000/restaurant_dashboard.html"
start "" "http://localhost:8000/restaurant_menu.html"
start "" "http://localhost:8080"

REM ── Step 3: Start WhatsApp Baileys Gateway on Port 8080 ──────────────────
echo.
echo [3/3] Initializing WhatsApp AI Gateway (Port 8080)...
cd /d "%~dp0\wp_automation\baileys-gateway"

if not exist "node_modules" (
  echo [INFO] Installing WhatsApp gateway dependencies...
  call npm install --silent
)

echo.
echo =========================================================================
echo   🚀 ALL PLATFORMS ACTIVE & READY! ACCESS LINKS:
echo =========================================================================
echo.
echo   [1] 🖥️  RESTAURANT RECEPTION DASHBOARD:
echo       --> http://localhost:8000/restaurant_dashboard.html
echo       (Live table grid, queue cards, billing & checkout, shift logs)
echo.
echo   [2] 📱  CUSTOMER DIGITAL MENU & ORDERING WEBAPP:
echo       --> http://localhost:8000/restaurant_menu.html
echo       (HD Food photography, spice/addon customizer, cart checkout)
echo.
echo   [3] 💬  WHATSAPP QR PAIRING & STATUS PORTAL:
echo       --> http://localhost:8080
echo       (Scan QR code or enter phone number for instant 8-digit code)
echo.
echo   [4] ⚡  N8N WORKFLOW AUTOMATION ENGINE:
echo       --> http://localhost:5678
echo       (Groq AI, Supabase 2-way sync, webhook pipeline management)
echo.
echo   [5] 🏨  HOTEL PMS & FRONT-DESK CRM (OPTIONAL):
echo       --> http://localhost:8000/azure_stay_crm.html
echo       (Room calendar, guest check-in/out, folio invoices)
echo.
echo   [6] 🐘  SUPABASE CLOUD DATABASE:
echo       --> https://supabase.com/dashboard
echo.
echo =========================================================================
echo   [WHATSAPP BOT LIVE STREAM] Listening for incoming messages below...
echo   (Bot triggers on /botstart | Press Ctrl+C to stop)
echo =========================================================================
echo.

npm run dev
