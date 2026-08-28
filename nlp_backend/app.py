import sys
import os
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional
from nlp_backend.chatbot.classifier import IntentClassifier
from nlp_backend.chatbot.similarity import SimilarityEngine
from nlp_backend.chatbot.context import ContextManager
import uvicorn
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Local NLP Chatbot Engine")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize models
classifier = IntentClassifier()
similarity_engine = SimilarityEngine()
context_mgr = ContextManager()

class ChatRequest(BaseModel):
    userId: int
    sessionId: str
    message: str

@app.post("/api/chat")
def chat_endpoint(req: ChatRequest):
    user_msg = req.message.strip()
    
    if not user_msg:
        return {
            "success": False,
            "domain": "OTHER",
            "answer": "Please enter a valid question.",
            "confidence": 0.0
        }

    # Optional: Retrieve context
    context_str = context_mgr.build_context_string(req.sessionId)
    query_for_domain = user_msg
    # If the message is short, contextualize it
    if len(user_msg.split()) < 4 and context_str:
        query_for_domain = f"{context_str} {user_msg}"

    # 1. Intent Classification
    domain, domain_conf = classifier.predict_domain(query_for_domain)

    # 2. Domain Restriction
    if domain == "OTHER":
        return {
            "success": False,
            "domain": "OTHER",
            "answer": "Sorry, I can answer only questions related to this app and competitive examinations.",
            "confidence": float(domain_conf)
        }

    # 3. Semantic Retrieval
    answer, sim_score = similarity_engine.retrieve_answer(user_msg, domain, threshold=0.4)

    if answer is None:
        # Fallback to rejection if low confidence
        return {
            "success": False,
            "domain": "OTHER",
            "answer": "Sorry, I can answer only questions related to this app and competitive examinations.",
            "confidence": float(sim_score)
        }

    # 4. Save context
    context_mgr.add_message(req.sessionId, "user", user_msg)
    context_mgr.add_message(req.sessionId, "assistant", answer)

    return {
        "success": True,
        "domain": domain,
        "intent": "general",  # We can extend intent classification further if needed
        "answer": answer,
        "confidence": float(sim_score)
    }

@app.post("/api/session/clear")
def clear_session(req: dict):
    session_id = req.get("sessionId")
    if session_id:
        context_mgr.clear_session(session_id)
    return {"success": True}

@app.get("/api/health")
def health():
    return {"status": "ok"}

if __name__ == "__main__":
    uvicorn.run("app:app", host="127.0.0.1", port=8001, reload=False)
