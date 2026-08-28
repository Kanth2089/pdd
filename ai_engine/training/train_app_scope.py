import os
import json
import pickle
import pandas as pd
from datetime import datetime
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import LabelEncoder
from sklearn.metrics import accuracy_score, classification_report
import warnings
warnings.filterwarnings('ignore')

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATASET_PATH = os.path.join(BASE_DIR, "dataset", "app_scope.json")
MODEL_DIR = os.path.join(BASE_DIR, "models")

def train_app_scope_classifier():
    print("=" * 65)
    print("  StudyTime AI — App-Scope Classifier Training")
    print(f"  Started: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 65)

    if not os.path.exists(DATASET_PATH):
        print(f"ERROR: Dataset not found at {DATASET_PATH}")
        return False

    with open(DATASET_PATH, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    df = pd.DataFrame(data.get("examples", []))
    df = df.dropna(subset=['text', 'label'])

    print(f"\n[1] Dataset loaded: {len(df):,} examples")

    label_encoder = LabelEncoder()
    y_encoded = label_encoder.fit_transform(df['label'])
    X = df['text'].values

    X_train, X_test, y_train, y_test = train_test_split(
        X, y_encoded, test_size=0.15, random_state=42, stratify=y_encoded
    )

    vectorizer = TfidfVectorizer(
        ngram_range=(1, 3),
        max_features=5000,
        lowercase=True,
        sublinear_tf=True,
        min_df=1
    )
    
    X_train_vec = vectorizer.fit_transform(X_train)
    X_test_vec = vectorizer.transform(X_test)

    model = LogisticRegression(max_iter=2000, C=10.0, solver='lbfgs')
    model.fit(X_train_vec, y_train)

    y_pred = model.predict(X_test_vec)
    acc = accuracy_score(y_test, y_pred)

    print(f"\n[2] Model trained. Test Accuracy: {acc:.4f}")
    
    class_names = label_encoder.classes_
    print("\n[3] Classification Report:")
    print(classification_report(y_test, y_pred, target_names=class_names, zero_division=0))

    os.makedirs(MODEL_DIR, exist_ok=True)
    with open(os.path.join(MODEL_DIR, "app_scope_classifier.pkl"), 'wb') as f:
        pickle.dump(model, f)
    with open(os.path.join(MODEL_DIR, "app_scope_vectorizer.pkl"), 'wb') as f:
        pickle.dump(vectorizer, f)
    with open(os.path.join(MODEL_DIR, "app_scope_encoder.pkl"), 'wb') as f:
        pickle.dump(label_encoder, f)

    print(f"\n[4] Artifacts saved to: {MODEL_DIR}")
    return True

if __name__ == "__main__":
    train_app_scope_classifier()
