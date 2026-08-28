from fastapi import FastAPI
from pydantic import BaseModel
from response_engine import engine

app = FastAPI()

class ChatRequest(BaseModel):
    userId: int
    sessionId: str
    message: str
    profile: dict = None

@app.post("/api/nlp")
def chat(request: ChatRequest):
    return engine.process_message(request.userId, request.sessionId, request.message, request.profile)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="127.0.0.1", port=8002)
