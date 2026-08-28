@echo off
title StudyApp AI Servers — Master Launcher
echo ============================================================
echo   StudyApp AI System — Starting All Python Servers
echo ============================================================
echo.
echo This will start:
echo   [1] Flask NLP Intent Classifier  → http://127.0.0.1:8000
echo   [2] FastAPI Question Generator   → http://127.0.0.1:5000
echo.
echo Make sure XAMPP (Apache + MySQL) is already running!
echo.
pause

REM Start Flask NLP server in a new window
echo Starting Flask NLP server (port 8000)...
start "Flask NLP Server" cmd /k "cd /d "%~dp0nlp" && python server.py"

REM Wait a moment before starting FastAPI
timeout /t 2 /nobreak >nul

REM Start FastAPI Question Generator in a new window
echo Starting FastAPI Question Generator (port 5000)...
start "FastAPI Question Gen" cmd /k "cd /d "%~dp0ai_model" && python -m uvicorn generate_questions:app --host 127.0.0.1 --port 5000 --reload"

echo.
echo ============================================================
echo  Both servers are starting in separate windows.
echo.
echo  Flask NLP:   http://127.0.0.1:8000/health
echo  FastAPI Gen: http://127.0.0.1:5000/health
echo.
echo  You can now use the StudyApp AI features!
echo ============================================================
echo.
pause
