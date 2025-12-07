import time
from collections import defaultdict, deque
from typing import Dict, List

import numpy as np
from wakeword_detection.model import Model


class ModelManager:
    """Manages loading and inference for multiple wakeword detection models."""

    def __init__(self):
        """Initialize the ModelManager instance.

        Initializes data structures used for tracking model inference times,
        inference history, and inference results.

        Attributes:
            inference_times (dict): Stores the most recent inference time (in ms)
                for each model.
            inference_history (defaultdict): Keeps a rolling history (deque) of
                inference times per model.
            results_dict (dict): Holds the latest inference result for each model,
                including detection score, status, timestamp, and duration.
        """
        self.inference_times = {}
        self.inference_history = defaultdict(lambda: deque(maxlen=100))
        self.results_dict = {}

    def load_models(self, model_paths: List) -> Dict:
        """Load all wakeword detection models from the given paths.

        Args:
            model_paths (list of str): List of file paths to the model files.

        Returns:
            dict: A dictionary where each key is a model ID and the value is a
                dictionary containing the model object, model name, and path.
        """
        models = {}

        for i, model_path in enumerate(model_paths):
            model_id = f"Model_{i+1}"
            try:
                model = Model(wakeword_model_path=model_path)
                models[model_id] = {
                    "model": model,
                    "model_name": model.model_name,
                    "path": model_path,
                }
                print(f"Loaded {model_id}: {model.model_name}")
            except Exception as e:
                print(f"Error loading model {model_path}: {e}")
                continue

        return models

    def run_inference_on_all_models(
        self, models: Dict, audio_data: np.ndarray, threshold: float
    ):
        """Run inference using each model on the provided audio data.

        Args:
            models (dict): Dictionary of loaded models with their metadata.
            audio_data (np.ndarray): The raw audio data to run inference on.
            threshold (float): Detection threshold above which a wakeword is
                considered detected.

        Updates:
            inference_times (dict): Stores the inference time for each model.
            inference_history (defaultdict): Keeps a history of recent inference
                times per model.
            results_dict (dict): Stores the results of inference including score
                and detection status.
        """
        for model_id, model_info in models.items():
            try:
                start_time = time.time()

                prediction = model_info["model"].predict(audio_data, debounce_time=2.0)

                end_time = time.time()
                duration = (end_time - start_time) * 1000

                self.inference_times[model_id] = duration
                self.inference_history[model_id].append(duration)

                self.results_dict[model_id] = {
                    "model_name": model_info["model_name"],
                    "score": prediction[model_info["model_name"]],
                    "detected": prediction[model_info["model_name"]] > threshold,
                    "timestamp": time.time(),
                    "inference_time": duration,
                }

            except Exception as e:
                print(f"Model {model_id} inference error: {e}")
                continue

    def validate_and_load_models(self, model_names_str: str) -> Dict:
        """Validate input model paths and load the models.

        Args:
            model_names_str (str): Comma-separated string of model names.

        Returns:
            dict: Dictionary of loaded models.

        Raises:
            SystemExit: If no valid model names are provided or no models are loaded.
        """
        if not model_names_str:
            print("Error: Please provide model paths using --model_names")
            print("Example: --model_names 'model1.tflite,model2.tflite,model3.tflite'")
            exit(1)

        model_paths = ["models/" + name.strip() for name in model_names_str.split(",")]
        print(f"Loading {len(model_paths)} models...")

        models = self.load_models(model_paths)

        if not models:
            print("Error: No models were loaded successfully!")
            exit(1)

        print(f"✅ Successfully loaded {len(models)} models")
        return models

    def get_final_statistics(self) -> Dict:
        """Get final performance statistics for all models.

        Returns:
            dict: Dictionary containing statistics for each model.
        """
        stats = {}
        for model_id, history in self.inference_history.items():
            if history:
                stats[model_id] = {
                    "avg_time": sum(history) / len(history),
                    "min_time": min(history),
                    "max_time": max(history),
                    "samples": len(history),
                }
        return stats
