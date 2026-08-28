@echo off
title Flask NLP Intent Classifier (Port 8000)
echo ================================================
echo  Starting Flask NLP Intent Classification Server
echo  Flask running on http://127.0.0.1:8000
echo ================================================
echo.

cd /d "%~dp0"

REM Check if Flask is installed
python -c "import flask" 2>nul
if errorlevel 1 (
    echo Installing required packages...
    pip install -r requirements.txt
    echo.
)

REM Train model if not already trained
if not exist "models\intent_classifier.pkl" (
    echo Training NLP intent classifier...
    python train_model.py
    echo.
)

echo Starting Flask NLP server...
echo Endpoints:
echo   POST http://127.0.0.1:8000/predict   - Classify intent from text
echo   POST http://127.0.0.1:8000/generate  - Generate questions (backup)
echo   POST http://127.0.0.1:8000/train     - Retrain model
echo   GET  http://127.0.0.1:8000/health    - Health check
echo.
echo Press Ctrl+C to stop.
echo.

python server.py

pause
