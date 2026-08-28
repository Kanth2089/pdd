import json
import pandas as pd
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.svm import SVC
from sklearn.pipeline import Pipeline
import joblib
import os

def train():
    print("Loading dataset...")
    try:
        with open('dataset/intents.json', 'r', encoding='utf-8') as f:
            data = json.load(f)
    except Exception as e:
        print(f"Error loading intents.json: {e}")
        return False

    texts = []
    labels = []

    for intent in data['intents']:
        for pattern in intent['patterns']:
            texts.append(pattern)
            labels.append(intent['tag'])

    if not texts:
        print("No training data found.")
        return False

    print(f"Training on {len(texts)} samples across {len(set(labels))} intents...")

    # Create a pipeline with TF-IDF and Linear SVM
    pipeline = Pipeline([
        ('tfidf', TfidfVectorizer(lowercase=True, stop_words='english', ngram_range=(1, 2))),
        ('clf', SVC(kernel='linear', probability=True, random_state=42))
    ])

    # Train the model
    pipeline.fit(texts, labels)

    # Save the model
    os.makedirs('models', exist_ok=True)
    joblib.dump(pipeline, 'models/intent_classifier.pkl')
    
    # Calculate simple accuracy on training set
    accuracy = pipeline.score(texts, labels)
    print(f"Training completed successfully! Accuracy: {accuracy*100:.2f}%")
    
    return True

if __name__ == '__main__':
    train()
