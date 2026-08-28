"""
StudyTime AI — FastAPI NLP Server (Port 8001)
The offline AI engine backend.
Handles all chat, timetable, progress, and health endpoints.
"""

import sys
import os
import logging
import json
from datetime import datetime
from typing import Optional

# Ensure project root is on the path
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
if BASE_DIR not in sys.path:
    sys.path.insert(0, BASE_DIR)

from fastapi import FastAPI, HTTPException, Request, BackgroundTasks
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, validator

from inference.response_engine import ResponseEngine
from inference.db_config import get_db_connection, DB_CONFIG

# ── Logging ──────────────────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s"
)
logger = logging.getLogger("studytime_ai")

# ── App Setup ─────────────────────────────────────────────────────────────────
app = FastAPI(
    title="StudyTime AI — Offline NLP Engine",
    description="100% offline AI Study Coach powered by local ML models",
    version="2.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, restrict to your Flutter app's origin
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
)

# ── Global Engine (Singleton) ─────────────────────────────────────────────────
logger.info("=" * 60)
logger.info("  StudyTime AI Engine — Initializing...")
logger.info("=" * 60)

db_conn = get_db_connection()
if db_conn:
    logger.info(f"DB connected: {DB_CONFIG['host']}:{DB_CONFIG['database']}")
else:
    logger.warning("DB unavailable — running in offline mode")

ai_engine = ResponseEngine(db_conn)
logger.info("ResponseEngine ready. All sub-engines loaded.")
logger.info("=" * 60)

# ── Request Models ────────────────────────────────────────────────────────────
class ChatRequest(BaseModel):
    userId:    int
    sessionId: str
    message:   str

    @validator("message")
    def message_not_empty(cls, v):
        if not v or not v.strip():
            raise ValueError("Message cannot be empty")
        if len(v) > 2000:
            raise ValueError("Message too long (max 2000 chars)")
        return v.strip()

    @validator("sessionId")
    def session_id_not_empty(cls, v):
        if not v or not v.strip():
            raise ValueError("sessionId cannot be empty")
        return v.strip()


class TimetableRequest(BaseModel):
    userId:        int
    subject:       Optional[str] = None
    timeContext:   Optional[str] = None
    dailyHours:    Optional[float] = 4.0
    mode:          Optional[str] = "standard"


class ProgressRequest(BaseModel):
    userId: int


# ── Endpoints ─────────────────────────────────────────────────────────────────

@app.get("/")
def root():
    return {
        "name":    "StudyTime AI — Offline NLP Engine",
        "version": "2.0.0",
        "status":  "online",
        "model_loaded": ai_engine.model_loader.is_loaded,
    }


@app.get("/api/health")
def health():
    """Health check endpoint for Flutter connectivity test."""
    model_status = ai_engine.model_loader.get_status()
    return {
        "status":       "ok",
        "timestamp":    datetime.now().isoformat(),
        "model":        model_status,
        "db_connected": db_conn is not None,
        "sessions":     ai_engine.context_mgr.get_all_sessions_count(),
        "version":      "2.0.0",
    }


def save_chat_to_db(user_id: int, session_id: str, message: str, result: dict):
    """Background task to save chat history to MySQL."""
    try:
        conn = get_db_connection()
        if not conn:
            return
        cursor = conn.cursor()
        
        # Save user message
        cursor.execute(
            "INSERT INTO chat_history (user_id, session_id, role, content) VALUES (%s, %s, %s, %s)",
            (user_id, session_id, 'user', message)
        )
        
        # Save assistant response
        cursor.execute(
            "INSERT INTO chat_history (user_id, session_id, role, content, intent, confidence) VALUES (%s, %s, %s, %s, %s, %s)",
            (user_id, session_id, 'assistant', result.get("response", ""), result.get("intent"), result.get("confidence"))
        )
        
        conn.commit()
        cursor.close()
        conn.close()
    except Exception as e:
        logger.error(f"Failed to save chat history: {e}")

@app.post("/api/chat")
def api_chat(req: ChatRequest, background_tasks: BackgroundTasks):
    """
    Primary chat endpoint.
    Accepts user message, returns AI response + optional action for Flutter.
    """
    logger.info(f"Chat | user={req.userId} | session={req.sessionId[:8]}... | msg='{req.message[:60]}'")
    try:
        result = ai_engine.process_message(
            user_id=req.userId,
            session_id=req.sessionId,
            message=req.message,
        )
        result["success"] = True
        result["timestamp"] = datetime.now().isoformat()
        
        # Dispatch background task to save history
        background_tasks.add_task(save_chat_to_db, req.userId, req.sessionId, req.message, result)
        
        return result
    except Exception as e:
        logger.error(f"Chat error for user {req.userId}: {e}", exc_info=True)
        return JSONResponse(
            status_code=200,  # Return 200 so Flutter doesn't fail silently
            content={
                "success":  False,
                "type":     "text",
                "intent":   "error",
                "response": (
                    "I encountered an issue processing your request.\n\n"
                    "You can still:\n"
                    "• Try rephrasing your question\n"
                    "• Ask about your timetable, progress, or practice questions\n"
                    "• Type 'help' to see what I can do"
                ),
                "timestamp": datetime.now().isoformat(),
            }
        )


@app.post("/api/timetable/generate")
def generate_timetable(req: TimetableRequest):
    """
    Generate a study timetable directly (bypasses chat).
    Used by Flutter timetable screen for AI-powered generation.
    """
    try:
        result = ai_engine.timetable_engine.generate(
            user_id=req.userId,
            subject=req.subject,
            time_context=req.timeContext,
            daily_hours=req.dailyHours or 4.0,
            mode=req.mode or "standard",
        )
        result["success"] = True
        return result
    except Exception as e:
        logger.error(f"Timetable generate error: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/progress")
def get_progress(req: ProgressRequest):
    """
    Get progress analytics for a user.
    """
    try:
        result = ai_engine.progress_engine.get_progress(req.userId)
        result["success"] = True
        return result
    except Exception as e:
        logger.error(f"Progress error: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/retrain")
def retrain():
    """
    Trigger model retraining (admin use only).
    Returns immediately; training runs asynchronously.
    """
    import subprocess, threading

    def run_training():
        training_script = os.path.join(BASE_DIR, "training", "train_intent_classifier.py")
        subprocess.run([sys.executable, training_script], check=False)
        ai_engine.model_loader.reload()
        logger.info("Model retrained and reloaded.")

    t = threading.Thread(target=run_training, daemon=True)
    t.start()

    return {
        "success": True,
        "message": "Retraining started in background. The model will be reloaded automatically when complete."
    }


@app.post("/api/session/clear")
def clear_session(body: dict):
    """Clear conversation context for a session."""
    session_id = body.get("sessionId", "")
    if session_id:
        ai_engine.context_mgr.clear_session(session_id)
    return {"success": True, "message": "Session cleared."}


@app.get("/api/model/status")
def model_status():
    """Return detailed model metadata."""
    return ai_engine.model_loader.get_status()


# ── Exception Handlers ────────────────────────────────────────────────────────
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    logger.error(f"Unhandled exception: {exc}", exc_info=True)
    return JSONResponse(
        status_code=500,
        content={"success": False, "error": "Internal server error", "detail": str(exc)}
    )


# ── Entry Point ───────────────────────────────────────────────────────────────
if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "server:app",
        host="127.0.0.1",
        port=8001,
        reload=False,  # Set to True for development
        log_level="info",
    )
