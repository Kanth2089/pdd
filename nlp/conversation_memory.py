class ConversationMemory:
    """
    In-memory storage for active sessions to prevent unnecessary DB queries.
    In a production system, this could be backed by Redis or directly rely on the DB.
    """
    def __init__(self):
        self.sessions = {}
        
    def get_context(self, session_id):
        if session_id not in self.sessions:
            self.sessions[session_id] = {
                "exam": None,
                "subject": None,
                "difficulty": None,
                "quantity": None,
                "last_intent": None,
                "generated_count": 0,
                "history": []
            }
        return self.sessions[session_id]
        
    def update_context(self, session_id, updates):
        context = self.get_context(session_id)
        for key, value in updates.items():
            if value is not None:
                context[key] = value
        
    def add_message(self, session_id, role, content, intent=None):
        context = self.get_context(session_id)
        context["history"].append({
            "role": role,
            "content": content,
            "intent": intent
        })
        if len(context["history"]) > 10:
            context["history"] = context["history"][-10:] # keep last 10 messages

memory = ConversationMemory()
