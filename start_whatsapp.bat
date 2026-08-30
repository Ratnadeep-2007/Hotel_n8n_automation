@echo off
REM Azure Stay Hotel PMS - WhatsApp Baileys Gateway Launcher
REM Starts the WhatsApp bot on http://localhost:8080

setlocal
cd /d "%~dp0\wp_automation\baileys-gateway"

echo ============================================================
echo   Azure Stay Hotel — WhatsApp AI Gateway (Baileys)
echo ============================================================
echo.
echo [1/2] Checking dependencies...
if not exist "node_modules" (
  echo [INFO] Installing dependencies, please wait...
  call npm install
)

echo.
echo [2/2] Starting WhatsApp Gateway...
echo.
echo * Open http://localhost:8080 in your browser to scan the QR code!
echo * Or scan the terminal QR code below.
echo.
echo Press Ctrl+C to stop the bot.
echo ============================================================
echo.

start "" "http://localhost:8080"
npm run dev
