import os
import json
import glob
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KB_DIR = os.path.join(BASE_DIR, 'knowledge_base')

class SimilarityEngine:
    def __init__(self):
        self.app_kb = []
        self.comp_kb = []
        
        self.app_vectorizer = TfidfVectorizer(stop_words='english')
        self.comp_vectorizer = TfidfVectorizer(stop_words='english')
        
        self.app_embeddings = None
        self.comp_embeddings = None
        
        self.load_knowledge_base()

    def load_knowledge_base(self):
        print("Loading knowledge base...")
        
        # Load APP KB
        app_files = glob.glob(os.path.join(KB_DIR, 'app', '*.json'))
        for fpath in app_files:
            with open(fpath, 'r') as f:
                data = json.load(f)
                self.app_kb.extend(data)
                
        # Load COMPETITIVE_EXAM KB
        comp_files = glob.glob(os.path.join(KB_DIR, 'competitive_exams', '*.json'))
        for fpath in comp_files:
            with open(fpath, 'r') as f:
                data = json.load(f)
                self.comp_kb.extend(data)

        # Precompute embeddings
        if self.app_kb:
            app_questions = [item['question'] for item in self.app_kb]
            self.app_embeddings = self.app_vectorizer.fit_transform(app_questions)
            
        if self.comp_kb:
            comp_questions = [item['question'] for item in self.comp_kb]
            self.comp_embeddings = self.comp_vectorizer.fit_transform(comp_questions)

    def retrieve_answer(self, query: str, domain: str, threshold: float = 0.2):
        kb = None
        vectorizer = None
        embeddings = None
        
        if domain == "APP" and self.app_kb:
            kb = self.app_kb
            vectorizer = self.app_vectorizer
            embeddings = self.app_embeddings
        elif domain == "COMPETITIVE_EXAM" and self.comp_kb:
            kb = self.comp_kb
            vectorizer = self.comp_vectorizer
            embeddings = self.comp_embeddings

        if not kb or embeddings is None:
            return None, 0.0

        # Compute cosine similarity
        query_vec = vectorizer.transform([query])
        cos_scores = cosine_similarity(query_vec, embeddings)[0]
        
        best_idx = int(np.argmax(cos_scores))
        best_score = float(cos_scores[best_idx])

        if best_score >= threshold:
            answer = kb[best_idx].get('answer', '')
            if 'explanation' in kb[best_idx]:
                answer += f"\n\nExplanation: {kb[best_idx]['explanation']}"
            return answer, best_score
        
        return None, best_score
