import mysql.connector
import hashlib

class QuestionGenerator:
    def __init__(self):
        self.db_config = {
            'host': '127.0.0.1',
            'user': 'root',
            'password': '',
            'database': 'pdd'
        }

    def get_db_connection(self):
        try:
            return mysql.connector.connect(**self.db_config)
        except Exception as e:
            print(f"DB Error: {e}")
            return None

    def _get_already_generated_hashes(self, cursor, session_id):
        cursor.execute("SELECT question_hash FROM generated_questions WHERE session_id = %s", (session_id,))
        return {row['question_hash'] for row in cursor.fetchall()}

    def _generate_hash(self, text):
        return hashlib.sha256(text.encode('utf-8')).hexdigest()

    def generate_questions(self, user_id, session_id, context):
        """
        Retrieves requested quantity of questions from the offline JSON dataset.
        Uses batching if requested amount is large.
        """
        conn = None
        try:
            exam = context.get('exam')
            subject = context.get('subject')
            difficulty = context.get('difficulty') or 'Medium'
            lang = context.get('language') or 'English'
            total_requested = context.get('quantity') or 10
            
            # Sanity cap on massive requests
            if total_requested > 1000:
                total_requested = 1000
                
            generated_so_far = context.get('generated_count', 0)
            remaining = total_requested - generated_so_far
            
            if remaining <= 0:
                return {"text": f"Successfully generated all {total_requested} questions requested.", "questions": [], "done": True}
                
            # No batching needed for instantaneous local JSON reads
            batch_size = remaining
            
            # Load from offline JSON dataset
            import json
            import random
            import os
            
            dataset_path = r"c:\xampp_new1\htdocs\studyapp\ai_model\dataset\questions.json"
            candidates = []
            
            if os.path.exists(dataset_path):
                with open(dataset_path, 'r', encoding='utf-8') as f:
                    all_qs = json.load(f)
                    
                for q in all_qs:
                    # Filter logic
                    if exam and exam.lower() not in q.get('category', '').lower():
                        continue
                    if subject and subject.lower() not in q.get('subject', '').lower():
                        continue
                        
                    # Map to expected output format
                    candidates.append({
                        'exam_category': q.get('category', 'General'),
                        'subject': q.get('subject', 'General'),
                        'topic': q.get('topic', 'General'),
                        'difficulty': q.get('difficulty', 'Medium'),
                        'question': q.get('question', ''),
                        'option_a': q.get('option_a', ''),
                        'option_b': q.get('option_b', ''),
                        'option_c': q.get('option_c', ''),
                        'option_d': q.get('option_d', ''),
                        'correct_answer': q.get('correct_answer', ''),
                        'explanation': q.get('explanation', ''),
                        'language': 'English'
                    })
            else:
                print(f"Offline dataset not found at {dataset_path}")
            
            # If no matches found, fallback to random questions
            if not candidates and os.path.exists(dataset_path):
                with open(dataset_path, 'r', encoding='utf-8') as f:
                    all_qs = json.load(f)
                for q in all_qs:
                    candidates.append({
                        'exam_category': q.get('category', 'General'),
                        'subject': q.get('subject', 'General'),
                        'topic': q.get('topic', 'General'),
                        'difficulty': q.get('difficulty', 'Medium'),
                        'question': q.get('question', ''),
                        'option_a': q.get('option_a', ''),
                        'option_b': q.get('option_b', ''),
                        'option_c': q.get('option_c', ''),
                        'option_d': q.get('option_d', ''),
                        'correct_answer': q.get('correct_answer', ''),
                        'explanation': q.get('explanation', ''),
                        'language': 'English'
                    })
            
            random.shuffle(candidates)
            
            # Fetch past hashes to prevent duplicates from DB if available
            used_hashes = set()
            conn = self.get_db_connection()
            if conn:
                try:
                    cursor = conn.cursor(dictionary=True)
                    used_hashes = self._get_already_generated_hashes(cursor, session_id)
                except Exception as e:
                    print(f"Skipping DB hash check due to error: {e}")
            
            selected_questions = []
            for row in candidates:
                q_hash = self._generate_hash(row['question'])
                if q_hash not in used_hashes:
                    selected_questions.append(row)
                    used_hashes.add(q_hash)
                    
                    if conn:
                        try:
                            # Store in generated_questions to save state across batches
                            insert_query = """
                            INSERT INTO generated_questions 
                            (user_id, session_id, exam_category, subject, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_answer, explanation, language, question_hash)
                            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                            """
                            cursor.execute(insert_query, (
                                user_id, session_id, row['exam_category'], row['subject'], row['topic'], row['difficulty'],
                                row['question'], row['option_a'], row['option_b'], row['option_c'], row['option_d'], 
                                row['correct_answer'], row['explanation'], row['language'], q_hash
                            ))
                        except Exception as e:
                            pass # Read-only db / corruption
                    
                    if len(selected_questions) == batch_size:
                        break
                        
            if conn:
                try:
                    conn.commit()
                except Exception:
                    pass
                conn.close()
            
            context['generated_count'] = generated_so_far + len(selected_questions)
            
            response_text = f"Generating questions... {context['generated_count']} / {total_requested}"
            
            is_done = context['generated_count'] >= total_requested
            if is_done:
                response_text = f"Successfully generated {total_requested} {subject or ''} questions for {exam or 'your exam'}."
                
            return {
                "text": response_text,
                "questions": selected_questions,
                "done": is_done,
                "batch_mode": not is_done,
                "total_requested": total_requested,
                "current_generated": context['generated_count'],
                "next_offset": context['generated_count']
            }

        except Exception as e:
            print(f"Error generating questions: {e}")
            return {"text": "An error occurred while generating questions.", "questions": []}
        finally:
            if conn:
                conn.close()
