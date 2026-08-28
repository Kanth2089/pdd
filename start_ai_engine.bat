@echo off
echo ============================================================
echo  StudyTime AI Engine — Server Launcher
echo ============================================================
echo.

cd /d c:\xampp_new1\htdocs\studyapp

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH.
    pause
    exit /b 1
)

REM Check if model exists — if not, run training first
if not exist "nlp_backend\models\intent_classifier.pkl" (
    echo [!] Model not found. Running training pipeline first...
    echo.
    call run_training.bat
    if errorlevel 1 (
        echo ERROR: Training failed. Cannot start server.
        pause
        exit /b 1
    )
)

REM Install dependencies if needed
echo [1] Checking server dependencies...
pip install fastapi uvicorn scikit-learn numpy sentence-transformers pydantic >nul 2>&1
echo     Dependencies OK

echo.
echo [2] Starting StudyTime AI Engine on http://127.0.0.1:8001
echo.
echo ============================================================
echo  API ENDPOINTS:
echo  GET  http://127.0.0.1:8001/api/health
echo  POST http://127.0.0.1:8001/api/chat
echo  POST http://127.0.0.1:8001/api/session/clear
echo ============================================================
echo.
echo  Press Ctrl+C to stop the server.
echo.

python -m uvicorn nlp_backend.app:app --host 127.0.0.1 --port 8001 --log-level info
