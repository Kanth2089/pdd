"""
StudyTime AI — Model Loader (Singleton Cache)
Loads ML model artifacts once and reuses across requests.
Supports model versioning and graceful fallback.
"""

import os
import json
import pickle
import logging
from typing import Optional, Tuple

logger = logging.getLogger(__name__)

BASE_DIR   = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODEL_DIR  = os.path.join(BASE_DIR, "models")

MODEL_PATH    = os.path.join(MODEL_DIR, "intent_classifier.pkl")
VEC_PATH      = os.path.join(MODEL_DIR, "tfidf_vectorizer.pkl")
ENCODER_PATH  = os.path.join(MODEL_DIR, "label_encoder.pkl")
METADATA_PATH = os.path.join(MODEL_DIR, "model_metadata.json")

# App-Scope paths
APP_SCOPE_MODEL_PATH   = os.path.join(MODEL_DIR, "app_scope_classifier.pkl")
APP_SCOPE_VEC_PATH     = os.path.join(MODEL_DIR, "app_scope_vectorizer.pkl")
APP_SCOPE_ENCODER_PATH = os.path.join(MODEL_DIR, "app_scope_encoder.pkl")

class ModelLoader:
    """Singleton that loads and caches all ML artifacts."""

    _instance = None

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
            cls._instance._initialized = False
        return cls._instance

    def __init__(self):
        if self._initialized:
            return
        self._initialized = True

        self.model         = None
        self.vectorizer    = None
        self.label_encoder = None
        self.metadata      = {}
        
        self.app_scope_model = None
        self.app_scope_vectorizer = None
        self.app_scope_encoder = None
        
        self.confidence_threshold = 0.45
        self.is_loaded     = False

        self._load()

    def _load(self):
        """Load all artifacts from disk."""
        try:
            if not os.path.exists(MODEL_PATH):
                logger.warning(f"Model not found at {MODEL_PATH}. Run train_intent_classifier.py first.")
                return

            logger.info("Loading intent classifier model...")
            with open(MODEL_PATH, 'rb') as f:
                self.model = pickle.load(f)

            logger.info("Loading TF-IDF vectorizer...")
            with open(VEC_PATH, 'rb') as f:
                self.vectorizer = pickle.load(f)

            if os.path.exists(ENCODER_PATH):
                logger.info("Loading label encoder...")
                with open(ENCODER_PATH, 'rb') as f:
                    self.label_encoder = pickle.load(f)

            if os.path.exists(METADATA_PATH):
                with open(METADATA_PATH, 'r') as f:
                    self.metadata = json.load(f)
                self.confidence_threshold = self.metadata.get(
                    "confidence_threshold", 0.45
                )

            self.is_loaded = True
            logger.info(
                f"Models loaded. Version: {self.metadata.get('version', 'unknown')} "
                f"| Intents: {self.metadata.get('num_intents', '?')} "
                f"| Trained: {self.metadata.get('trained_at', '?')}"
            )
            
            # Load App-Scope Model
            if os.path.exists(APP_SCOPE_MODEL_PATH):
                logger.info("Loading App-Scope classifier model...")
                with open(APP_SCOPE_MODEL_PATH, 'rb') as f:
                    self.app_scope_model = pickle.load(f)
                with open(APP_SCOPE_VEC_PATH, 'rb') as f:
                    self.app_scope_vectorizer = pickle.load(f)
                with open(APP_SCOPE_ENCODER_PATH, 'rb') as f:
                    self.app_scope_encoder = pickle.load(f)

        except Exception as e:
            logger.error(f"Failed to load models: {e}")
            self.is_loaded = False

    def reload(self):
        """Reload models from disk (for hot-swap after retraining)."""
        logger.info("Reloading models from disk...")
        self._initialized = False
        self._load()
        self._initialized = True

    def predict(self, text: str) -> Tuple[str, float]:
        """
        Predict intent and confidence for the given text.
        Returns (intent_label, confidence_score).
        Falls back to ('unknown', 0.0) if model is not loaded.
        """
        if not self.is_loaded or self.model is None or self.vectorizer is None:
            return "unknown", 0.0

        try:
            vec_input = self.vectorizer.transform([text])

            # Get label (encoded integer)
            pred_encoded = self.model.predict(vec_input)[0]

            # Decode label
            if self.label_encoder is not None:
                intent = self.label_encoder.inverse_transform([pred_encoded])[0]
            else:
                intent = str(pred_encoded)

            # Get confidence via predict_proba
            try:
                proba = self.model.predict_proba(vec_input)[0]
                confidence = float(max(proba))
            except AttributeError:
                # Non-probabilistic model fallback
                try:
                    scores = self.model.decision_function(vec_input)
                    raw = float(max(scores[0]))
                    # Normalize via sigmoid
                    import math
                    confidence = 1.0 / (1.0 + math.exp(-raw))
                except Exception:
                    confidence = 0.9  # High confidence fallback for clear matches

            # Apply confidence threshold
            if confidence < self.confidence_threshold:
                return "unknown", confidence

            return intent, confidence

        except Exception as e:
            logger.error(f"Prediction error: {e}")
            return "unknown", 0.0

    def predict_app_scope(self, text: str) -> Tuple[str, float]:
        """
        Predict whether the text is in app-scope.
        Returns (label, confidence_score).
        """
        if not self.is_loaded or self.app_scope_model is None or self.app_scope_vectorizer is None:
            return "in_scope", 1.0 # fallback if not loaded
            
        try:
            vec_input = self.app_scope_vectorizer.transform([text])
            pred_encoded = self.app_scope_model.predict(vec_input)[0]
            
            label = self.app_scope_encoder.inverse_transform([pred_encoded])[0]
            
            try:
                proba = self.app_scope_model.predict_proba(vec_input)[0]
                confidence = float(max(proba))
            except AttributeError:
                confidence = 0.9
                
            return label, confidence
        except Exception as e:
            logger.error(f"App-Scope Prediction error: {e}")
            return "in_scope", 1.0

    def get_top_intents(self, text: str, top_n: int = 3):
        """Returns top N intent predictions with confidence scores."""
        if not self.is_loaded or self.model is None:
            return []
        try:
            vec_input = self.vectorizer.transform([text])
            proba = self.model.predict_proba(vec_input)[0]
            classes = self.label_encoder.classes_ if self.label_encoder else list(range(len(proba)))
            pairs = sorted(zip(classes, proba), key=lambda x: x[1], reverse=True)
            return [{"intent": cls, "confidence": round(float(conf), 4)} for cls, conf in pairs[:top_n]]
        except Exception:
            return []

    def get_status(self) -> dict:
        return {
            "is_loaded":     self.is_loaded,
            "model_version": self.metadata.get("version", "unknown"),
            "num_intents":   self.metadata.get("num_intents", 0),
            "trained_at":    self.metadata.get("trained_at", ""),
            "conf_threshold": self.confidence_threshold,
        }


# Global singleton accessor
_loader = None

def get_model_loader() -> ModelLoader:
    global _loader
    if _loader is None:
        _loader = ModelLoader()
    return _loader
