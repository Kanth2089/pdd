import os
from evaluate_model import evaluate_models

if __name__ == "__main__":
    base_dir = os.path.dirname(os.path.abspath(__file__))
    dataset_path = os.path.join(base_dir, "dataset", "intents.csv")
    models_dir = os.path.join(base_dir, "models")
    print("Starting Model Training and Evaluation Pipeline...")
    evaluate_models(dataset_path, models_dir)
