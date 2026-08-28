import json
import os
import pickle
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def train():
    print("Loading training data...")
    with open(os.path.join(BASE_DIR, 'training', 'training_data.json'), 'r') as f:
        data = json.load(f)

    texts = [item['text'] for item in data]
    labels = [item['domain'] for item in data]

    print("Training TF-IDF Vectorizer...")
    vectorizer = TfidfVectorizer(lowercase=True, stop_words='english', ngram_range=(1, 2))
    X = vectorizer.fit_transform(texts)

    print("Training Logistic Regression Classifier...")
    clf = LogisticRegression(C=1.0, class_weight='balanced', max_iter=1000)
    clf.fit(X, labels)

    models_dir = os.path.join(BASE_DIR, 'models')
    os.makedirs(models_dir, exist_ok=True)

    print("Saving models...")
    with open(os.path.join(models_dir, 'tfidf_vectorizer.pkl'), 'wb') as f:
        pickle.dump(vectorizer, f)
    
    with open(os.path.join(models_dir, 'intent_classifier.pkl'), 'wb') as f:
        pickle.dump(clf, f)

    print("Training complete! Models saved in nlp_backend/models/")

if __name__ == "__main__":
    train()
