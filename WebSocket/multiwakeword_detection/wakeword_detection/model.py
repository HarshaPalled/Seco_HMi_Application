import os
import time
import wave
from collections import defaultdict, deque
from typing import DefaultDict, Dict, Union

import numpy as np
from ai_edge_litert.interpreter import Interpreter
from wakeword_detection.utils import AudioFeatures


class Model:
    """A wake word detection model for openWakeWord using a TFLite or ONNX backend.

    This class handles model loading, audio preprocessing, inference, and
    post-processing including noise suppression, voice activity detection (VAD), and
    debouncing. Designed for detecting wake words in real-time or batch audio input.
    """

    def __init__(
        self,
        wakeword_model_path: str,
        enable_speex_noise_suppression: bool = False,
        vad_threshold: float = 0,
    ):
        """Initializes the wake word model.

        Args:
            wakeword_model_path (str): Path to the TFLite or ONNX model file.
            enable_speex_noise_suppression (bool): If True, enables SpeexDSP
                noise suppression.
            vad_threshold (float): Threshold to use with the Silero VAD model.
                0 disables VAD.
        """
        # Get model name from file path
        self.model_name = os.path.splitext(os.path.basename(wakeword_model_path))[0]

        # Load the model
        self.model = Interpreter(model_path=wakeword_model_path, num_threads=1)
        self.model.allocate_tensors()

        # Get model details
        self.input_shape = self.model.get_input_details()[0]["shape"][1]
        self.output_shape = self.model.get_output_details()[0]["shape"][1]

        # Setup input and output indices
        self.input_index = self.model.get_input_details()[0]["index"]
        self.output_index = self.model.get_output_details()[0]["index"]

        # Setup class mapping
        self.class_mapping = {str(i): str(i) for i in range(0, self.output_shape)}

        # Create buffer to store frame predictions
        self.prediction_buffer: DefaultDict[str, deque] = defaultdict(
            lambda: deque(maxlen=30)
        )

        # Initialize SpeexDSP noise canceller
        self.speex_ns = None
        if enable_speex_noise_suppression:
            pass

        # Initialize Silero VAD
        self.vad_threshold = vad_threshold

        # Create AudioFeatures object
        self.preprocessor = AudioFeatures(
            melspec_model_path="wakeword_detection/assets/melspectrogram.tflite",
            embedding_model_path="wakeword_detection/assets/embedding_model.tflite",
        )

    def _tflite_predict(self, x):
        """Makes inference using the TFLite model.

        Args:
            x (np.ndarray): Input features to feed into the model.

        Returns:
            np.ndarray: Model output predictions.
        """
        self.model.set_tensor(self.input_index, x)
        self.model.invoke()
        return self.model.get_tensor(self.output_index)[None,]

    def _validate_input(self, x: np.ndarray):
        """Validates input data type.

        Args:
            x (np.ndarray): Input audio data.

        Raises:
            ValueError: If input is not a numpy array.
        """
        if not isinstance(x, np.ndarray):
            raise ValueError(
                f"The input audio data (x) must by a Numpy array, instead received an object of type {type(x)}."
            )

    def _prepare_audio_features(self, x: np.ndarray, timing_dict: Dict = None):
        """Prepares audio features with optional noise suppression.

        Args:
            x (np.ndarray): Input audio data.
            timing_dict (Dict, optional): Timing dictionary to update.

        Returns:
            int: Number of prepared samples.
        """
        if timing_dict is not None:
            feature_start = time.time()

        # Get audio features (optionally with Speex noise suppression)
        if self.speex_ns:
            n_prepared_samples = self.preprocessor(self._suppress_noise_with_speex(x))
        else:
            n_prepared_samples = self.preprocessor(x)

        if timing_dict is not None:
            timing_dict["models"]["preprocessor"] = time.time() - feature_start

        return n_prepared_samples

    def _run_model_inference(self, n_prepared_samples: int, timing_dict: Dict = None):
        """Runs model inference based on number of prepared samples.

        Args:
            n_prepared_samples (int): Number of prepared samples.
            timing_dict (Dict, optional): Timing dictionary to update.

        Returns:
            np.ndarray: Model prediction.
        """
        if timing_dict is not None:
            model_start = time.time()

        # Run model to get predictions
        if n_prepared_samples > 1280:
            prediction = self._handle_large_samples(n_prepared_samples)
        elif n_prepared_samples == 1280:
            prediction = self._tflite_predict(
                self.preprocessor.get_features(self.input_shape)
            )
        else:  # n_prepared_samples < 1280
            prediction = self._handle_small_samples()

        if timing_dict is not None:
            timing_dict["models"][self.model_name] = time.time() - model_start

        return prediction

    def _handle_large_samples(self, n_prepared_samples: int):
        """Handles inference for large number of samples.

        Args:
            n_prepared_samples (int): Number of prepared samples.

        Returns:
            np.ndarray: Model prediction.
        """
        group_predictions = []
        for i in np.arange(n_prepared_samples // 1280 - 1, -1, -1):
            group_predictions.extend(
                self._tflite_predict(
                    self.preprocessor.get_features(
                        self.input_shape, start_ndx=-self.input_shape - i
                    )
                )
            )
        return np.array(group_predictions).max(axis=0)[None,]

    def _handle_small_samples(self):
        """Handles inference for small number of samples.

        Returns:
            np.ndarray: Model prediction (previous or zero).
        """
        if self.output_shape == 1:
            if len(self.prediction_buffer[self.model_name]) > 0:
                prediction = [[[self.prediction_buffer[self.model_name][-1]]]]
            else:
                prediction = [[[0]]]
        else:
            n_classes = max([int(i) for i in self.class_mapping.keys()])
            prediction = [[[0] * (n_classes + 1)]]
        return prediction

    def _extract_predictions_from_output(self, prediction):
        """Extracts predictions dictionary from model output.

        Args:
            prediction (np.ndarray): Raw model output.

        Returns:
            dict: Predictions dictionary.
        """
        predictions = {}

        if self.output_shape == 1:
            predictions[self.model_name] = prediction[0][0][0]
        else:
            for int_label, cls in self.class_mapping.items():
                predictions[cls] = prediction[0][0][int(int_label)]

        # Zero predictions for first 5 frames during model initialization
        for cls in predictions.keys():
            if len(self.prediction_buffer[cls]) < 5:
                predictions[cls] = 0.0

        return predictions

    def _validate_threshold_args(
        self, patience: dict, threshold: dict, debounce_time: float
    ):
        """Validates threshold-related arguments.

        Args:
            patience (dict): Patience settings.
            threshold (dict): Threshold settings.
            debounce_time (float): Debounce time.

        Raises:
            ValueError: If arguments are invalid.
        """
        if patience != {} and threshold == {}:
            raise ValueError(
                "Error! When using the `patience` argument, threshold "
                "values must be provided via the `threshold` argument!"
            )
        if patience != {} and debounce_time > 0:
            raise ValueError(
                "Error! The `patience` and `debounce_time` arguments cannot be used together!"
            )

    def _apply_patience_logic(self, predictions: dict, patience: dict, threshold: dict):
        """Applies patience-based filtering to predictions.

        Args:
            predictions (dict): Current predictions.
            patience (dict): Patience settings.
            threshold (dict): Threshold settings.
        """
        if self.model_name not in patience.keys():
            return

        for cls in predictions.keys():
            if predictions[cls] != 0.0:
                scores = np.array(self.prediction_buffer[cls])[
                    -patience[self.model_name] :
                ]
                if (scores >= threshold[self.model_name]).sum() < patience[
                    self.model_name
                ]:
                    predictions[cls] = 0.0

    def _apply_debounce_logic(
        self,
        predictions: dict,
        threshold: dict,
        debounce_time: float,
        n_prepared_samples: int,
    ):
        """Applies debounce-based filtering to predictions.

        Args:
            predictions (dict): Current predictions.
            threshold (dict): Threshold settings.
            debounce_time (float): Debounce time.
            n_prepared_samples (int): Number of prepared samples.
        """
        if self.model_name not in threshold.keys():
            return

        n_frames = int(np.ceil(debounce_time / (n_prepared_samples / 16000)))

        for cls in predictions.keys():
            if predictions[cls] != 0.0:
                recent_predictions = np.array(self.prediction_buffer[cls])[-n_frames:]
                if (
                    predictions[cls] >= threshold[self.model_name]
                    and (recent_predictions >= threshold[self.model_name]).sum() > 0
                ):
                    predictions[cls] = 0.0

    def _apply_post_processing(
        self,
        predictions: dict,
        patience: dict,
        threshold: dict,
        debounce_time: float,
        n_prepared_samples: int,
    ):
        """Applies post-processing filters to predictions.

        Args:
            predictions (dict): Current predictions.
            patience (dict): Patience settings.
            threshold (dict): Threshold settings.
            debounce_time (float): Debounce time.
            n_prepared_samples (int): Number of prepared samples.
        """
        if patience == {} and debounce_time == 0:
            return

        self._validate_threshold_args(patience, threshold, debounce_time)

        if patience != {}:
            self._apply_patience_logic(predictions, patience, threshold)
        elif debounce_time > 0:
            self._apply_debounce_logic(
                predictions, threshold, debounce_time, n_prepared_samples
            )

    def _apply_vad_filtering(
        self, predictions: dict, x: np.ndarray, timing_dict: Dict = None
    ):
        """Applies voice activity detection filtering.

        Args:
            predictions (dict): Current predictions.
            x (np.ndarray): Input audio data.
            timing_dict (Dict, optional): Timing dictionary to update.
        """
        if self.vad_threshold <= 0:
            return

        if timing_dict is not None:
            vad_start = time.time()

        self.vad(x)

        if timing_dict is not None:
            timing_dict["models"]["vad"] = time.time() - vad_start

        # Get frames from last 0.4 to 0.56 seconds (3 frames) before the current
        # frame and get max VAD score
        vad_frames = list(self.vad.prediction_buffer)[-7:-4]
        vad_max_score = np.max(vad_frames) if len(vad_frames) > 0 else 0

        if vad_max_score < self.vad_threshold:
            for cls in predictions.keys():
                predictions[cls] = 0.0

    def predict(
        self,
        x: np.ndarray,
        patience: dict = {},
        threshold: dict = {},
        debounce_time: float = 0.0,
        timing: bool = False,
    ):
        """Runs inference on a chunk of audio and applies post-processing.

        Args:
            x (np.ndarray): 1D audio array (16-bit PCM, 16kHz).
            patience (dict): Class-wise frame count above threshold required
                to return a detection.
            threshold (dict): Class-wise detection threshold.
            debounce_time (float): Cooldown time (in seconds) between repeated
                detections.
            timing (bool): If True, returns model and processing time info.

        Returns:
            dict or tuple: Prediction dictionary. If `timing` is True, also
            returns timing stats.
        """
        # Validate input
        self._validate_input(x)

        # Setup timing
        timing_dict = None
        if timing:
            timing_dict = {"models": {}}

        # Prepare audio features
        n_prepared_samples = self._prepare_audio_features(x, timing_dict)

        # Run model inference
        prediction = self._run_model_inference(n_prepared_samples, timing_dict)

        # Extract predictions from model output
        predictions = self._extract_predictions_from_output(prediction)

        # Apply post-processing filters
        self._apply_post_processing(
            predictions, patience, threshold, debounce_time, n_prepared_samples
        )

        # Update prediction buffer
        for cls in predictions.keys():
            self.prediction_buffer[cls].append(predictions[cls])

        # Apply VAD filtering
        self._apply_vad_filtering(predictions, x, timing_dict)

        if timing:
            return predictions, timing_dict
        else:
            return predictions

    def predict_clip(
        self, clip: Union[str, np.ndarray], padding: int = 1, chunk_size=1280, **kwargs
    ):
        """Runs streaming prediction simulation over an entire audio clip.

        Args:
            clip (Union[str, np.ndarray]): Path to a 16kHz, 16-bit WAV file
                or an ndarray.
            padding (int): Padding (in seconds) to add to the beginning
                and end of the clip.
            chunk_size (int): Number of samples per chunk (typically 1280 = 80ms).
            **kwargs: Additional keyword arguments passed to `predict`.

        Returns:
            tuple:
                - List of dicts containing per-frame predictions.
                - List of float values representing inference times for each frame.
        """
        if isinstance(clip, str):
            # Load audio clip as 16-bit PCM data
            with wave.open(clip, mode="rb") as f:
                # Load WAV clip frames
                data = np.frombuffer(f.readframes(f.getnframes()), dtype=np.int16)
        elif isinstance(clip, np.ndarray):
            data = clip

        if padding:
            data = np.concatenate(
                (
                    np.zeros(16000 * padding).astype(np.int16),
                    data,
                    np.zeros(16000 * padding).astype(np.int16),
                )
            )

        # Iterate through clip, getting predictions
        predictions = []
        inference_times = []
        step_size = chunk_size
        for i in range(0, data.shape[0] - step_size, step_size):
            result = self.predict(data[i : i + step_size], timing=True, **kwargs)
            predictions.append(result[0])
            inference_times.append(result[1]["models"].get(self.model_name, 0.0))

        return predictions, inference_times

    def _suppress_noise_with_speex(self, x: np.ndarray, frame_size: int = 160):
        """Applies SpeexDSP noise suppression to input audio.

        Args:
            x (np.ndarray): Raw audio input (16-bit PCM, 16kHz).
            frame_size (int): Frame size in samples (default: 160 = 10ms at 16kHz).

        Returns:
            np.ndarray: Denoised audio signal.
        """
        cleaned = []
        for i in range(0, x.shape[0], frame_size):
            chunk = x[i : i + frame_size]
            cleaned.append(self.speex_ns.process(chunk.tobytes()))

        cleaned_bytestring = b"".join(cleaned)
        cleaned_array = np.frombuffer(cleaned_bytestring, np.int16)
        return cleaned_array
