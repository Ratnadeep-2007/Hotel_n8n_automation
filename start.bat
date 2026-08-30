@echo off
REM Azure Stay Hotel PMS - Quick Start
REM Serves the CRM on http://localhost:8000

setlocal
cd /d "%~dp0"

if not exist ".env" (
  echo [INFO] No .env found, copying from .env.example...
  copy /Y ".env.example" ".env" >nul
  echo [INFO] Edit .env to add your API keys (Google, Groq, WhatsApp).
  echo.
)

set PORT=8000
echo.
echo ============================================================
echo  Azure Stay Hotel PMS
echo  Serving at: http://localhost:%PORT%/
echo  Press Ctrl+C to stop.
echo ============================================================
echo.

where py >nul 2>nul
if %ERRORLEVEL%==0 (
  start "" "http://localhost:%PORT%/azure_stay_crm.html"
  py -m http.server %PORT%
  goto :eof
)

where python >nul 2>nul
if %ERRORLEVEL%==0 (
  start "" "http://localhost:%PORT%/azure_stay_crm.html"
  python -m http.server %PORT%
  goto :eof
)

where node >nul 2>nul
if %ERRORLEVEL%==0 (
  start "" "http://localhost:%PORT%/azure_stay_crm.html"
  npx --yes http-server -p %PORT% -c-1
  goto :eof
)

echo [ERROR] No HTTP server found. Install Python or Node.js, or run azure_stay_crm.html directly.
pause
