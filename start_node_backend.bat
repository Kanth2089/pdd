@echo off
echo ============================================================
echo  StudyTime AI — Node.js Backend Server
echo ============================================================
echo.

cd /d c:\xampp_new1\htdocs\studyapp\backend\node_server

REM Check Node.js
node --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Node.js is not installed.
    echo Download from: https://nodejs.org
    pause
    exit /b 1
)

REM Install packages if node_modules missing
if not exist "node_modules" (
    echo [1] Installing Node.js packages...
    call npm install
    echo     Packages installed.
) else (
    echo [1] Node.js packages OK
)

echo.
echo [2] Starting Node.js API Server on http://127.0.0.1:3000
echo.
echo ============================================================
echo  ENDPOINTS:
echo  POST http://127.0.0.1:3000/api/chat
echo  GET  http://127.0.0.1:3000/api/progress/:userId
echo  POST http://127.0.0.1:3000/api/timetable/generate
echo  GET  http://127.0.0.1:3000/api/exams
echo  GET  http://127.0.0.1:3000/api/health
echo ============================================================
echo.
echo  Press Ctrl+C to stop.
echo.

node server.js
