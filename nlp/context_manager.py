from entity_extractor import EntityExtractor
from conversation_memory import memory

class ContextManager:
    def __init__(self):
        self.extractor = EntityExtractor()
        
    def process_message(self, session_id, user_text, intent):
        # 1. Extract entities from current message
        current_entities = self.extractor.extract_entities(user_text)
        
        # 2. Update memory context
        memory.update_context(session_id, current_entities)
        memory.update_context(session_id, {"last_intent": intent})
        
        # 3. Retrieve merged context
        merged_context = memory.get_context(session_id)
        
        # 4. Save to history
        memory.add_message(session_id, "user", user_text, intent)
        
        return merged_context
