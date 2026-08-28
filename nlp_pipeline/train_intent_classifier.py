import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.svm import LinearSVC
from sklearn.calibration import CalibratedClassifierCV
from sklearn.preprocessing import LabelEncoder
import pickle
import os
import json
from datetime import datetime

def train_model():
    dataset_path = os.path.join(os.path.dirname(__file__), 'dataset', 'intents.csv')
    models_dir = os.path.join(os.path.dirname(__file__), 'models')
    os.makedirs(models_dir, exist_ok=True)
    
    # Load dataset
    df = pd.read_csv(dataset_path, header=None, names=['text', 'intent'])
    
    # Encode labels
    le = LabelEncoder()
    y = le.fit_transform(df['intent'])
    
    # TF-IDF Vectorization
    vectorizer = TfidfVectorizer(ngram_range=(1, 2), max_features=15000)
    X = vectorizer.fit_transform(df['text'])
    
    # Train Linear SVM with Calibration for probabilities
    base_svm = LinearSVC(C=1.0, max_iter=2000, dual="auto")
    clf = CalibratedClassifierCV(base_svm, cv=5)
    clf.fit(X, y)
    
    # Save models
    with open(os.path.join(models_dir, 'intent_classifier.pkl'), 'wb') as f:
        pickle.dump(clf, f)
    with open(os.path.join(models_dir, 'tfidf_vectorizer.pkl'), 'wb') as f:
        pickle.dump(vectorizer, f)
    with open(os.path.join(models_dir, 'label_encoder.pkl'), 'wb') as f:
        pickle.dump(le, f)
        
    metadata = {
        "version": "1.0",
        "trained_on": datetime.now().isoformat(),
        "num_examples": len(df),
        "num_intents": len(le.classes_),
        "intents": le.classes_.tolist()
    }
    with open(os.path.join(models_dir, 'model_metadata.json'), 'w') as f:
        json.dump(metadata, f, indent=4)
        
    print(f"Model trained successfully on {len(df)} examples and saved to models directory.")

if __name__ == "__main__":
    train_model()
