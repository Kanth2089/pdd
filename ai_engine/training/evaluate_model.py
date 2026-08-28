"""
StudyTime AI — Model Evaluator
Loads the trained model and runs full evaluation on the test set.
Saves eval_report.json with all metrics.
"""

import os
import json
import pickle
import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score,
    f1_score, classification_report, confusion_matrix
)
from datetime import datetime
import warnings
warnings.filterwarnings('ignore')

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATASET_PATH = os.path.join(BASE_DIR, "dataset", "intents.json")
MODEL_DIR = os.path.join(BASE_DIR, "models")

MODEL_PATH   = os.path.join(MODEL_DIR, "intent_classifier.pkl")
VEC_PATH     = os.path.join(MODEL_DIR, "tfidf_vectorizer.pkl")
ENCODER_PATH = os.path.join(MODEL_DIR, "label_encoder.pkl")
REPORT_PATH  = os.path.join(MODEL_DIR, "eval_report.json")

def evaluate():
    print("=" * 65)
    print("  StudyTime AI — Model Evaluation")
    print(f"  {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 65)

    # ── 1. Load Artifacts ────────────────────────────────────────
    print("\n[1] Loading model artifacts...")
    try:
        with open(MODEL_PATH, 'rb') as f:
            model = pickle.load(f)
        with open(VEC_PATH, 'rb') as f:
            vectorizer = pickle.load(f)
        with open(ENCODER_PATH, 'rb') as f:
            label_encoder = pickle.load(f)
        print("    OK — model, vectorizer, label_encoder loaded")
    except Exception as e:
        print(f"    ERROR loading artifacts: {e}")
        return

    # ── 2. Load Dataset ──────────────────────────────────────────
    if not os.path.exists(DATASET_PATH):
        print(f"ERROR: Dataset not found at {DATASET_PATH}")
        return

    with open(DATASET_PATH, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    records = []
    for intent_obj in data.get("intents", []):
        intent = intent_obj["intent"]
        for pattern in intent_obj["patterns"]:
            records.append({"text": pattern, "intent": intent})
            
    df = pd.DataFrame(records)
    df = df.dropna(subset=['text', 'intent'])

    print(f"\n[2] Loading dataset...")
    print(f"    {len(df):,} examples, {df['intent'].nunique()} intents")

    # Encode true labels
    # Note: we need to handle intents in test set that were NOT in train set
    known_classes = set(label_encoder.classes_)
    df = df[df['intent'].isin(known_classes)]
    
    y_encoded = label_encoder.transform(df['intent'])
    X = df['text'].values

    # Use same split as training
    _, X_test, _, y_test = train_test_split(
        X, y_encoded, test_size=0.15, random_state=42, stratify=y_encoded
    )

    print(f"    Test set: {len(X_test):,} examples")

    # Vectorize and predict
    print("\n[3] Running predictions...")
    X_test_vec = vectorizer.transform(X_test)
    y_pred = model.predict(X_test_vec)

    intent_names = label_encoder.classes_

    # Core metrics
    acc  = accuracy_score(y_test, y_pred)
    prec = precision_score(y_test, y_pred, average='weighted', zero_division=0)
    rec  = recall_score(y_test, y_pred, average='weighted', zero_division=0)
    f1   = f1_score(y_test, y_pred, average='weighted', zero_division=0)

    print("\n[4] Evaluation Results:")
    print(f"    Accuracy:  {acc:.4f}  ({acc*100:.1f}%)")
    print(f"    Precision: {prec:.4f}")
    print(f"    Recall:    {rec:.4f}")
    print(f"    F1-Score:  {f1:.4f}")

    # Per-intent metrics
    print("\n[5] Per-intent breakdown:")
    report_dict = classification_report(
        y_test, y_pred, target_names=intent_names,
        output_dict=True, zero_division=0
    )
    print(classification_report(
        y_test, y_pred, target_names=intent_names, zero_division=0
    ))

    # Confidence distribution (for calibrated models)
    conf_distribution = {}
    try:
        y_proba = model.predict_proba(X_test_vec)
        max_confs = np.max(y_proba, axis=1)
        conf_distribution = {
            "mean_confidence": round(float(np.mean(max_confs)), 4),
            "min_confidence":  round(float(np.min(max_confs)), 4),
            "max_confidence":  round(float(np.max(max_confs)), 4),
            "pct_above_0.7":   round(float(np.mean(max_confs > 0.7)) * 100, 1),
            "pct_below_0.45":  round(float(np.mean(max_confs < 0.45)) * 100, 1),
        }
        print("\n[6] Confidence Distribution:")
        for k, v in conf_distribution.items():
            print(f"    {k}: {v}")
    except Exception:
        pass  # Non-calibrated models may not support predict_proba

    # Confusion matrix (top misclassified pairs)
    cm = confusion_matrix(y_test, y_pred)
    misclassified = []
    for i in range(len(intent_names)):
        for j in range(len(intent_names)):
            if i != j and cm[i][j] > 0:
                misclassified.append({
                    "true": intent_names[i],
                    "pred": intent_names[j],
                    "count": int(cm[i][j])
                })
    misclassified.sort(key=lambda x: x['count'], reverse=True)
    top_misclassified = misclassified[:15]

    if top_misclassified:
        print("\n[7] Top misclassified pairs:")
        for pair in top_misclassified[:10]:
            print(f"    TRUE: {pair['true']:<30} PRED: {pair['pred']:<30} COUNT: {pair['count']}")

    # Save report
    eval_report = {
        "evaluated_at": datetime.now().isoformat(),
        "test_set_size": len(X_test),
        "num_intents": len(intent_names),
        "metrics": {
            "accuracy":  round(float(acc), 4),
            "precision": round(float(prec), 4),
            "recall":    round(float(rec), 4),
            "f1_score":  round(float(f1), 4),
        },
        "per_intent_report": {
            k: v for k, v in report_dict.items()
            if isinstance(v, dict)
        },
        "confidence_distribution": conf_distribution,
        "top_misclassified_pairs": top_misclassified,
    }

    report_path = os.path.join(MODEL_DIR, "eval_report.json")
    with open(report_path, 'w') as f:
        json.dump(eval_report, f, indent=4)

    print(f"\n[8] Evaluation report saved: {report_path}")
    print("=" * 65)
    return eval_report


if __name__ == "__main__":
    evaluate()
