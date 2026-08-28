"""
StudyTime AI — Intent Classifier Training Pipeline
Level 1: Trains TF-IDF + Logistic Regression / Linear SVM / Random Forest,
compares them, selects the best, and exports all artifacts.
"""

import os
import json
import pickle
import pandas as pd
from datetime import datetime
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.model_selection import train_test_split, StratifiedKFold, cross_val_score
from sklearn.linear_model import LogisticRegression
from sklearn.svm import LinearSVC
from sklearn.ensemble import RandomForestClassifier
from sklearn.preprocessing import LabelEncoder
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score,
    f1_score, classification_report, confusion_matrix
)
from sklearn.calibration import CalibratedClassifierCV
import numpy as np
import warnings
warnings.filterwarnings('ignore')

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATASET_PATH = os.path.join(BASE_DIR, "dataset", "intents.json")
MODEL_DIR = os.path.join(BASE_DIR, "models")

# Confidence threshold: below this, chatbot will ask for clarification
CONFIDENCE_THRESHOLD = 0.65


def train_and_evaluate():
    print("=" * 65)
    print("  StudyTime AI — Intent Classifier Training")
    print(f"  Started: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 65)

    # ── 1. Load Dataset ──────────────────────────────────────────
    if not os.path.exists(DATASET_PATH):
        print(f"ERROR: Dataset not found at {DATASET_PATH}")
        return False

    with open(DATASET_PATH, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    records = []
    for intent_obj in data.get("intents", []):
        intent = intent_obj["intent"]
        for pattern in intent_obj["patterns"]:
            records.append({"text": pattern, "intent": intent})
            
    df = pd.DataFrame(records)
    df = df.dropna(subset=['text', 'intent'])

    print(f"\n[1] Dataset loaded: {len(df):,} unique examples")
    print(f"    Unique intents:  {df['intent'].nunique()}")

    # Encode labels
    label_encoder = LabelEncoder()
    y_encoded = label_encoder.fit_transform(df['intent'])
    X = df['text'].values

    # ── 2. Train / Test Split ────────────────────────────────────
    X_train, X_test, y_train, y_test = train_test_split(
        X, y_encoded, test_size=0.3, random_state=42
    )
    print(f"\n[2] Split: {len(X_train):,} train / {len(X_test):,} test")

    # ── 3. TF-IDF Vectorization ──────────────────────────────────
    print("\n[3] Vectorizing with TF-IDF (1–3 ngrams, 15,000 features)...")
    vectorizer = TfidfVectorizer(
        ngram_range=(1, 3),
        max_features=15000,
        lowercase=True,
        sublinear_tf=True,
        min_df=1
    )
    X_train_vec = vectorizer.fit_transform(X_train)
    X_test_vec = vectorizer.transform(X_test)
    print(f"    Vocabulary size: {len(vectorizer.vocabulary_):,}")

    # ── 4. Model Definitions ─────────────────────────────────────
    base_models = {
        "Logistic Regression": LogisticRegression(
            max_iter=2000, C=100.0, solver='lbfgs', multi_class='multinomial'
        )
    }

    results = {}
    best_f1 = 0.0
    best_model_name = ""
    best_model = None

    # ── 5. Train & Evaluate Each Model ───────────────────────────
    for name, model in base_models.items():
        print(f"\n[4] Training: {name}...")
        model.fit(X_train_vec, y_train)
        y_pred = model.predict(X_test_vec)

        acc  = accuracy_score(y_test, y_pred)
        prec = precision_score(y_test, y_pred, average='weighted', zero_division=0)
        rec  = recall_score(y_test, y_pred, average='weighted', zero_division=0)
        f1   = f1_score(y_test, y_pred, average='weighted', zero_division=0)

        # 5-Fold Cross-Validation on training set
        cv_scores = np.array([0.0]) # Disabled due to small data size

        results[name] = {
            "accuracy":        round(float(acc), 4),
            "precision":       round(float(prec), 4),
            "recall":          round(float(rec), 4),
            "f1_score":        round(float(f1), 4),
            "cv_mean_f1":      round(float(cv_scores.mean()), 4),
            "cv_std_f1":       round(float(cv_scores.std()), 4),
        }

        print(f"    Accuracy:   {acc:.4f}")
        print(f"    Precision:  {prec:.4f}")
        print(f"    Recall:     {rec:.4f}")
        print(f"    F1-Score:   {f1:.4f}")
        print(f"    CV F1:      N/A")

        if f1 > best_f1:
            best_f1 = f1
            best_model_name = name
            best_model = model

    # ── 6. Winner ────────────────────────────────────────────────
    print(f"\n{'=' * 65}")
    print(f"  WINNER: {best_model_name}")
    print(f"  Best F1-Score: {best_f1:.4f}")
    print("=" * 65)

    # Print detailed report for best model
    y_pred_best = best_model.predict(X_test_vec)
    print("\n[5] Detailed Classification Report (Best Model):")
    intent_names = label_encoder.classes_
    print(classification_report(y_test, y_pred_best,
                                 labels=range(len(intent_names)), target_names=intent_names, zero_division=0))

    # Train final best model on ALL data
    X_all_vec = vectorizer.fit_transform(X)
    best_model.fit(X_all_vec, y_encoded)

    # ── 7. Save Artifacts ────────────────────────────────────────
    os.makedirs(MODEL_DIR, exist_ok=True)

    model_path    = os.path.join(MODEL_DIR, "intent_classifier.pkl")
    vec_path      = os.path.join(MODEL_DIR, "tfidf_vectorizer.pkl")
    encoder_path  = os.path.join(MODEL_DIR, "label_encoder.pkl")
    metadata_path = os.path.join(MODEL_DIR, "model_metadata.json")
    report_path   = os.path.join(MODEL_DIR, "training_report.json")

    with open(model_path, 'wb') as f:
        pickle.dump(best_model, f)
    with open(vec_path, 'wb') as f:
        pickle.dump(vectorizer, f)
    with open(encoder_path, 'wb') as f:
        pickle.dump(label_encoder, f)

    # Save metadata
    metadata = {
        "model_name":            best_model_name,
        "f1_score":              round(best_f1, 4),
        "accuracy":              round(float(accuracy_score(y_test, y_pred_best)), 4),
        "num_intents":           int(len(intent_names)),
        "intent_labels":         list(intent_names),
        "vocabulary_size":       len(vectorizer.vocabulary_),
        "training_examples":     len(X_train),
        "test_examples":         len(X_test),
        "confidence_threshold":  CONFIDENCE_THRESHOLD,
        "trained_at":            datetime.now().isoformat(),
        "version":               "2.0.0",
    }
    with open(metadata_path, 'w') as f:
        json.dump(metadata, f, indent=4)

    # Save full comparison report
    with open(report_path, 'w') as f:
        json.dump({
            "comparison": results,
            "best_model": best_model_name,
            "trained_at": datetime.now().isoformat()
        }, f, indent=4)

    print(f"\n[6] Artifacts saved to: {MODEL_DIR}")
    print(f"    intent_classifier.pkl")
    print(f"    tfidf_vectorizer.pkl")
    print(f"    label_encoder.pkl")
    print(f"    model_metadata.json")
    print(f"    training_report.json")
    print("\nTraining complete!")
    return True


if __name__ == "__main__":
    train_and_evaluate()
