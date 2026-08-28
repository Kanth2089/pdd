import json
from .db_config import get_db_connection

class ConversationMemory:
    def __init__(self, user_id, session_id):
        self.user_id = user_id
        self.session_id = session_id
        
    def save_message(self, role, content, intent=None, entities=None):
        conn = get_db_connection()
        if not conn: return False
        try:
            cursor = conn.cursor()
            context_json = json.dumps(entities) if entities else "{}"
            sql = "INSERT INTO chat_history (user_id, session_id, role, content, intent, context_json) VALUES (%s, %s, %s, %s, %s, %s)"
            cursor.execute(sql, (self.user_id, self.session_id, role, content, intent, context_json))
            conn.commit()
            return True
        except Exception as e:
            print(f"Failed to save message: {e}")
            return False
        finally:
            conn.close()

    def get_recent_context(self, limit=10):
        """ Retrieves the most recent conversational context for the user session """
        conn = get_db_connection()
        if not conn: return []
        try:
            cursor = conn.cursor(dictionary=True)
            sql = "SELECT role, content, intent, context_json FROM chat_history WHERE user_id = %s AND session_id = %s ORDER BY created_at DESC LIMIT %s"
            cursor.execute(sql, (self.user_id, self.session_id, limit))
            results = cursor.fetchall()
            return results[::-1] # return chronological
        except Exception as e:
            print(f"Failed to get recent context: {e}")
            return []
        finally:
            conn.close()
            
    def get_active_subject(self):
        """ Helper to find the last mentioned subject in the conversation memory """
        recent = self.get_recent_context(5)
        for msg in reversed(recent):
            if msg['context_json']:
                ctx = json.loads(msg['context_json'])
                if 'SUBJECT' in ctx:
                    return ctx['SUBJECT']
        return None
