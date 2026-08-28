@echo off
echo ============================================================
echo  StudyTime AI Engine — Training Pipeline
echo ============================================================
echo.

REM Check Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH.
    echo Please install Python 3.8+ from https://python.org
    pause
    exit /b 1
)

echo [1] Checking required Python packages...
pip install scikit-learn pandas numpy mysql-connector-python fastapi uvicorn >nul 2>&1
if errorlevel 1 (
    echo WARNING: Some packages may have failed to install. Continuing...
)
echo     Packages OK

echo.
echo [2] Training intent classifier...
python nlp_backend\training\train_intent.py
if errorlevel 1 (
    echo ERROR: Training failed.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo  TRAINING COMPLETE! Model artifacts saved to:
echo  c:\xampp_new1\htdocs\studyapp\nlp_backend\models\
echo ============================================================
echo.
echo  Model files created:
echo  - intent_classifier.pkl    (trained model)
echo  - tfidf_vectorizer.pkl     (TF-IDF vectorizer)
echo.
echo  Run start_ai_engine.bat to start the AI server.
echo ============================================================
pause
