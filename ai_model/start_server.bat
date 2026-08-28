@echo off
title FastAPI Question Generation Server (Port 5000)
echo ================================================
echo  Starting AI Question Generation Server
echo  FastAPI running on http://127.0.0.1:5000
echo ================================================
echo.

cd /d "%~dp0"

REM Check if uvicorn is installed
python -c "import uvicorn" 2>nul
if errorlevel 1 (
    echo Installing required packages...
    pip install fastapi uvicorn pandas scikit-learn
    echo.
)

echo Starting FastAPI server...
echo Endpoints:
echo   POST http://127.0.0.1:5000/generate  - Generate questions
echo   GET  http://127.0.0.1:5000/health    - Health check
echo   GET  http://127.0.0.1:5000/reload    - Reload dataset
echo.
echo Press Ctrl+C to stop.
echo.

python -m uvicorn generate_questions:app --host 127.0.0.1 --port 5000 --reload

pause
