import pickle
import os

def load_models():
    models_dir = os.path.join(os.path.dirname(__file__), 'models')
    
    with open(os.path.join(models_dir, 'intent_classifier.pkl'), 'rb') as f:
        classifier = pickle.load(f)
        
    with open(os.path.join(models_dir, 'tfidf_vectorizer.pkl'), 'rb') as f:
        vectorizer = pickle.load(f)
        
    with open(os.path.join(models_dir, 'label_encoder.pkl'), 'rb') as f:
        label_encoder = pickle.load(f)
        
    return classifier, vectorizer, label_encoder
