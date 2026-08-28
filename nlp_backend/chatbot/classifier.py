import os
import pickle

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODELS_DIR = os.path.join(BASE_DIR, 'models')

class IntentClassifier:
    def __init__(self):
        self.vectorizer = None
        self.classifier = None
        self.load_models()

    def load_models(self):
        vec_path = os.path.join(MODELS_DIR, 'tfidf_vectorizer.pkl')
        clf_path = os.path.join(MODELS_DIR, 'intent_classifier.pkl')
        
        if os.path.exists(vec_path) and os.path.exists(clf_path):
            with open(vec_path, 'rb') as f:
                self.vectorizer = pickle.load(f)
            with open(clf_path, 'rb') as f:
                self.classifier = pickle.load(f)
        else:
            print("Warning: Classifier models not found. Please run training.")

    def predict_domain(self, text: str):
        if not self.vectorizer or not self.classifier:
            return "OTHER", 0.0

        X = self.vectorizer.transform([text])
        probabilities = self.classifier.predict_proba(X)[0]
        max_prob_index = probabilities.argmax()
        domain = self.classifier.classes_[max_prob_index]
        confidence = probabilities[max_prob_index]
        
        return domain, confidence
