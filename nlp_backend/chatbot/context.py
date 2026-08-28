from collections import defaultdict
from typing import List, Dict
import time

class ContextManager:
    def __init__(self, max_history: int = 5, ttl_seconds: int = 1800):
        # sessionId -> list of message dicts
        self.sessions = defaultdict(list)
        self.max_history = max_history
        self.ttl_seconds = ttl_seconds
        # sessionId -> last access time
        self.last_access = {}

    def add_message(self, session_id: str, role: str, content: str):
        self._cleanup()
        
        if session_id not in self.sessions:
            self.sessions[session_id] = []
            
        self.sessions[session_id].append({"role": role, "content": content})
        self.last_access[session_id] = time.time()
        
        # Keep only the last N messages
        if len(self.sessions[session_id]) > self.max_history:
            self.sessions[session_id] = self.sessions[session_id][-self.max_history:]

    def get_context(self, session_id: str) -> List[Dict[str, str]]:
        self.last_access[session_id] = time.time()
        return self.sessions.get(session_id, [])

    def build_context_string(self, session_id: str) -> str:
        """Returns the last user message to help contextualize the current one."""
        history = self.get_context(session_id)
        context_str = ""
        for msg in history:
            if msg['role'] == 'user':
                context_str += msg['content'] + " "
        return context_str.strip()

    def clear_session(self, session_id: str):
        if session_id in self.sessions:
            del self.sessions[session_id]
        if session_id in self.last_access:
            del self.last_access[session_id]

    def _cleanup(self):
        current_time = time.time()
        to_delete = []
        for session_id, last_time in self.last_access.items():
            if current_time - last_time > self.ttl_seconds:
                to_delete.append(session_id)
                
        for session_id in to_delete:
            self.clear_session(session_id)
