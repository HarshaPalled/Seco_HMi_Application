import os
import pathlib
from collections import deque
from multiprocessing.pool import ThreadPool
from typing import Callable, Deque, List, Union

import numpy as np
from ai_edge_litert.interpreter import Interpreter


# Base class for computing audio features using Google's speech_embedding
# model (https://tfhub.dev/google/speech_embedding/1)
class AudioFeatures:
    """Extracts features from audio using Google's `speech_embedding` model.

    This class wraps around TensorFlow Lite models to compute melspectrograms
    and extract embeddings from audio input. It supports both streaming and
    batch processing of audio data.

    Attributes:
        melspec_model (Interpreter): Interpreter for the melspectrogram model.
        embedding_model (Interpreter): Interpreter for the speech embedding model.
        raw_data_buffer (Deque): Buffer storing recent raw audio samples.
        melspectrogram_buffer (np.ndarray): Buffer storing recent melspectrogram frames.
        feature_buffer (np.ndarray): Buffer storing recent embeddings.
    """

    def __init__(
        self,
        melspec_model_path: str = "",
        embedding_model_path: str = "",
        sr: int = 16000,
        ncpu: int = 1,
    ):
        """Initializes the AudioFeatures object and loads the required models.

        Args:
            melspec_model_path (str): Path to the melspectrogram model file.
            embedding_model_path (str): Path to the speech embedding model file.
            sr (int): Sampling rate of the audio input. Defaults to 16000 Hz.
            ncpu (int): Number of CPU threads for model inference. Defaults to 1.
        """
        # Initialize the models with the appropriate framework
        if melspec_model_path == "":
            melspec_model_path = os.path.join(
                pathlib.Path(__file__).parent.resolve(),
                "resources",
                "models",
                "melspectrogram.tflite",
            )
        if embedding_model_path == "":
            embedding_model_path = os.path.join(
                pathlib.Path(__file__).parent.resolve(),
                "resources",
                "models",
                "embedding_model.tflite",
            )

        # Melspectrogram model
        self.melspec_model = Interpreter(
            model_path=melspec_model_path, num_threads=ncpu
        )
        self.melspec_model.resize_tensor_input(
            0, [1, 1280], strict=True
        )  # initialize with fixed input size
        self.melspec_model.allocate_tensors()

        melspec_input_index = self.melspec_model.get_input_details()[0]["index"]
        melspec_output_index = self.melspec_model.get_output_details()[0]["index"]

        self._tflite_current_melspec_input_size = 1280

        def tflite_melspec_predict(x):
            """Computes the melspectrogram of the given audio input.

            Args:
                x (Union[np.ndarray, List]): Input audio data (int16).
                melspec_transform (Callable): Optional transformation function
                    applied to output.

            Returns:
                np.ndarray: Transformed melspectrogram.
            """
            if x.shape[1] != 1280:
                self.melspec_model.resize_tensor_input(
                    0, [1, x.shape[1]], strict=True
                )  # initialize with fixed input size
                self.melspec_model.allocate_tensors()
                self._tflite_current_melspec_input_size = x.shape[1]
            elif self._tflite_current_melspec_input_size != 1280:
                self.melspec_model.resize_tensor_input(
                    0, [1, 1280], strict=True
                )  # initialize with fixed input size
                self.melspec_model.allocate_tensors()
                self._tflite_current_melspec_input_size = 1280

            self.melspec_model.set_tensor(melspec_input_index, x)
            self.melspec_model.invoke()
            return self.melspec_model.get_tensor(melspec_output_index)

        self.melspec_model_predict = tflite_melspec_predict

        # Audio embedding model
        self.embedding_model = Interpreter(
            model_path=embedding_model_path, num_threads=ncpu
        )
        self.embedding_model.allocate_tensors()

        embedding_input_index = self.embedding_model.get_input_details()[0]["index"]
        embedding_output_index = self.embedding_model.get_output_details()[0]["index"]

        self._tflite_current_embedding_batch_size = 1

        def tflite_embedding_predict(x):
            if x.shape[0] != 1:
                self.embedding_model.resize_tensor_input(
                    0, [x.shape[0], 76, 32, 1], strict=True
                )  # initialize with fixed input size
                self.embedding_model.allocate_tensors()
                self._tflite_current_embedding_batch_size = x.shape[0]
            elif self._tflite_current_embedding_batch_size != 1:
                self.embedding_model.resize_tensor_input(
                    0, [1, 76, 32, 1], strict=True
                )  # initialize with fixed input size
                self.embedding_model.allocate_tensors()
                self._tflite_current_embedding_batch_size = x.shape[0]

            self.embedding_model.set_tensor(embedding_input_index, x)
            self.embedding_model.invoke()
            return self.embedding_model.get_tensor(embedding_output_index).squeeze()

        self.embedding_model_predict = tflite_embedding_predict

        # Create databuffers with empty/random data
        self.raw_data_buffer: Deque = deque(maxlen=sr * 10)
        self.melspectrogram_buffer = np.ones((76, 32))  # n_frames x num_features
        self.melspectrogram_max_len = (
            10 * 97
        )  # 97 is the number of frames in 1 second of 16hz audio
        self.accumulated_samples = 0  # the samples added to the buffer since the audio preprocessor was last called
        self.raw_data_remainder = np.empty(0)
        self.feature_buffer = self._get_embeddings(
            np.random.randint(-1000, 1000, 16000 * 4).astype(np.int16)
        )
        self.feature_buffer_max_len = 120  # ~10 seconds of feature buffer history

    def reset(self):
        """Resets all internal buffers."""
        self.raw_data_buffer.clear()
        self.melspectrogram_buffer = np.ones((76, 32))
        self.accumulated_samples = 0
        self.raw_data_remainder = np.empty(0)
        self.feature_buffer = self._get_embeddings(
            np.random.randint(-1000, 1000, 16000 * 4).astype(np.int16)
        )

    def _get_melspectrogram(
        self,
        x: Union[np.ndarray, List],
        melspec_transform: Callable = lambda x: x / 10 + 2,
    ):
        """Function to compute the mel-spectrogram of the provided audio samples.

        Args:
            x (Union[np.ndarray, List]): The input audio data to compute the
                melspectrogram from
            melspec_transform (Callable): A function to transform the computed
                melspectrogram. Defaults to a transform that makes the ONNX
                melspectrogram model closer to the native Tensorflow implementation
                from Google (https://tfhub.dev/google/speech_embedding/1).

        Return:
            np.ndarray: The computed melspectrogram of the input audio data
        """
        # Get input data and adjust type/shape as needed
        x = np.array(x).astype(np.int16) if isinstance(x, list) else x
        if x.dtype != np.int16:
            raise ValueError(
                "Input data must be 16-bit integers (i.e., 16-bit PCM audio)."
                f"You provided {x.dtype} data."
            )
        x = x[None,] if len(x.shape) < 2 else x
        x = x.astype(np.float32) if x.dtype != np.float32 else x

        # Get melspectrogram
        outputs = self.melspec_model_predict(x)
        spec = np.squeeze(outputs[0])

        # Arbitrary transform of melspectrogram
        spec = melspec_transform(spec)

        return spec

    def _get_embeddings_from_melspec(self, melspec):
        """Computes embeddings from a single melspectrogram.

        Args:
            melspec (np.ndarray): Input melspectrogram.

        Returns:
            np.ndarray: Corresponding audio embedding.
        """
        if melspec.shape[0] != 1:
            melspec = melspec[None,]
        embedding = self.embedding_model_predict(melspec)
        return embedding

    def _get_embeddings(
        self, x: np.ndarray, window_size: int = 76, step_size: int = 8, **kwargs
    ):
        """Generates audio embeddings using sliding windows on the melspectrogram.

        Args:
            x (np.ndarray): Audio samples.
            window_size (int): Size of sliding window (in frames). Default is 76.
            step_size (int): Step size for sliding window. Default is 8.

        Returns:
            np.ndarray: Array of audio embeddings.
        """
        spec = self._get_melspectrogram(x, **kwargs)
        windows = []
        for i in range(0, spec.shape[0], 8):
            window = spec[i : i + window_size]
            if window.shape[0] == window_size:  # truncate short windows
                windows.append(window)

        batch = np.expand_dims(np.array(windows), axis=-1).astype(np.float32)
        embedding = self.embedding_model_predict(batch)
        return embedding

    def get_embedding_shape(self, audio_length: float, sr: int = 16000):
        """Computes the shape of embeddings given a specific audio length.

        Args:
            audio_length (float): Duration of audio in seconds.
            sr (int): Sampling rate in Hz.

        Returns:
            tuple: Shape of the resulting embedding array.
        """
        x = (np.random.uniform(-1, 1, int(audio_length * sr)) * 32767).astype(np.int16)
        return self._get_embeddings(x).shape

    def _get_melspectrogram_batch(self, x, batch_size=128, ncpu=1):
        """Computes melspectrograms for a batch of audio inputs.

        Args:
            x (np.ndarray): Batch of audio clips (N, samples).
            batch_size (int): Batch size for inference.
            ncpu (int): Number of CPU threads to use.

        Returns:
            np.ndarray: Melspectrograms of shape (N, frames, melbins).
        """
        # Prepare ThreadPool object, if needed for multithreading
        pool = None
        if "CPU" in self.onnx_execution_provider:
            pool = ThreadPool(processes=ncpu)

        # Make batches
        n_frames = int(np.ceil(x.shape[1] / 160 - 3))
        mel_bins = 32  # fixed by melspectrogram model
        melspecs = np.empty((x.shape[0], n_frames, mel_bins), dtype=np.float32)
        for i in range(0, max(batch_size, x.shape[0]), batch_size):
            batch = x[i : i + batch_size]

            if "CUDA" in self.onnx_execution_provider:
                result = self._get_melspectrogram(batch)

            elif pool:
                chunksize = batch.shape[0] // ncpu if batch.shape[0] >= ncpu else 1
                result = np.array(
                    pool.map(self._get_melspectrogram, batch, chunksize=chunksize)
                )

            melspecs[i : i + batch_size, :, :] = result.squeeze()

        # Cleanup ThreadPool
        if pool:
            pool.close()

        return melspecs

    def _validate_embeddings_input(self, x):
        """Validates input for embeddings batch processing.

        Args:
            x (np.ndarray): Input melspectrograms.

        Raises:
            ValueError: If input doesn't meet requirements.
        """
        if x.shape[1] < 76:
            raise ValueError(
                "Embedding model requires the input melspectrograms to have at least 76 frames"
            )

    def _setup_embedding_batch_processing(self, x, ncpu):
        """Sets up initial parameters and ThreadPool for batch processing.

        Args:
            x (np.ndarray): Input melspectrograms.
            ncpu (int): Number of CPU threads.

        Returns:
            tuple: (pool, n_frames, embedding_dim, embeddings_array)
        """
        # Prepare ThreadPool object, if needed for multithreading
        pool = None
        if "CPU" in self.onnx_execution_provider:
            pool = ThreadPool(processes=ncpu)

        # Calculate array sizes
        n_frames = (x.shape[1] - 76) // 8 + 1
        embedding_dim = 96  # fixed by embedding model
        embeddings = np.empty((x.shape[0], n_frames, embedding_dim), dtype=np.float32)

        return pool, n_frames, embedding_dim, embeddings

    def _create_windows_from_melspec(self, melspec):
        """Creates sliding windows from a melspectrogram.

        Args:
            melspec (np.ndarray): Input melspectrogram.

        Returns:
            list: List of valid windows.
        """
        windows = []
        window_size = 76

        for i in range(0, melspec.shape[0], 8):
            window = melspec[i : i + window_size]
            if window.shape[0] == window_size:  # ignore windows that are too short
                windows.append(window)

        return windows

    def _process_embedding_batch(self, batch, pool, ncpu):
        """Processes a batch of windows to get embeddings.

        Args:
            batch (list): Batch of melspectrogram windows.
            pool (ThreadPool): Thread pool for parallel processing.
            ncpu (int): Number of CPU threads.

        Returns:
            np.ndarray: Computed embeddings.
        """
        batch_array = np.array(batch).astype(np.float32)

        if "CUDA" in self.onnx_execution_provider:
            return self.embedding_model_predict(batch_array)
        elif pool:
            chunksize = (
                batch_array.shape[0] // ncpu if batch_array.shape[0] >= ncpu else 1
            )
            return np.array(
                pool.map(
                    self._get_embeddings_from_melspec,
                    batch_array,
                    chunksize=chunksize,
                )
            )
        else:
            # Fallback for when no pool is available
            return self.embedding_model_predict(batch_array)

    def _assign_embeddings_to_output(self, embeddings, result, n_frames, indices):
        """Assigns computed embeddings to the output array.

        Args:
            embeddings (np.ndarray): Output embeddings array.
            result (np.ndarray): Computed embeddings for current batch.
            n_frames (int): Number of frames per sample.
            indices (list): List of sample indices.
        """
        for j, ndx in zip(range(0, result.shape[0], n_frames), indices):
            embeddings[ndx, :, :] = result[j : j + n_frames]

    def _get_embeddings_batch(self, x, batch_size=128, ncpu=1):
        """Computes embeddings for a batch of melspectrograms.

        Args:
            x (np.ndarray): Batch of melspectrograms (N, frames, melbins).
            batch_size (int): Batch size for inference.
            ncpu (int): Number of CPU threads to use.

        Returns:
            np.ndarray: Embeddings of shape (N, frames, embedding_dim).
        """
        # Validate input
        self._validate_embeddings_input(x)

        # Setup processing parameters
        pool, n_frames, embedding_dim, embeddings = (
            self._setup_embedding_batch_processing(x, ncpu)
        )

        # Process melspectrograms in batches
        batch = []
        indices = []

        for ndx, melspec in enumerate(x):
            # Create windows from current melspectrogram
            windows = self._create_windows_from_melspec(melspec)
            batch.extend(windows)
            indices.append(ndx)

            # Process batch when it reaches the desired size or at the end
            if len(batch) >= batch_size or ndx + 1 == x.shape[0]:
                result = self._process_embedding_batch(batch, pool, ncpu)
                self._assign_embeddings_to_output(embeddings, result, n_frames, indices)

                # Reset for next batch
                batch = []
                indices = []

        # Cleanup ThreadPool
        if pool:
            pool.close()

        return embeddings

    def embed_clips(self, x, batch_size=128, ncpu=1):
        """Computes embeddings from raw audio clips in batches.

        Args:
            x (np.ndarray): Audio clips (N, samples).
            batch_size (int): Batch size for inference.
            ncpu (int): Number of CPU threads to use.

        Returns:
            np.ndarray: Audio embeddings of shape (N, frames, embedding_dim).
        """
        # Compute melspectrograms
        melspecs = self._get_melspectrogram_batch(x, batch_size=batch_size, ncpu=ncpu)

        # Compute embeddings from melspectrograms
        embeddings = self._get_embeddings_batch(
            melspecs[:, :, :, None], batch_size=batch_size, ncpu=ncpu
        )

        return embeddings

    def _streaming_melspectrogram(self, n_samples):
        """Refreshes the streaming melspectrogram with new audio samples.

        Args:
            n_samples (int): Number of new samples to include.
        """
        if len(self.raw_data_buffer) < 400:
            raise ValueError(
                "The number of input frames must be at least 400 samples @ 16khz (25 ms)!"
            )

        self.melspectrogram_buffer = np.vstack(
            (
                self.melspectrogram_buffer,
                self._get_melspectrogram(
                    list(self.raw_data_buffer)[-n_samples - 160 * 3 :]
                ),
            )
        )

        if self.melspectrogram_buffer.shape[0] > self.melspectrogram_max_len:
            self.melspectrogram_buffer = self.melspectrogram_buffer[
                -self.melspectrogram_max_len :, :
            ]

    def _buffer_raw_data(self, x):
        """Buffers raw audio data for later processing.

        Args:
            x (Union[np.ndarray, List[int]]): Input audio samples.
        """
        self.raw_data_buffer.extend(x.tolist() if isinstance(x, np.ndarray) else x)

    def _streaming_features(self, x):
        """Updates streaming embeddings with new raw audio input.

        Args:
            x (np.ndarray): New raw audio samples.

        Returns:
            int: Number of samples processed.
        """
        processed_samples = 0

        if self.raw_data_remainder.shape[0] != 0:
            x = np.concatenate((self.raw_data_remainder, x))
            self.raw_data_remainder = np.empty(0)

        if self.accumulated_samples + x.shape[0] >= 1280:
            remainder = (self.accumulated_samples + x.shape[0]) % 1280
            if remainder != 0:
                x_even_chunks = x[0:-remainder]
                self._buffer_raw_data(x_even_chunks)
                self.accumulated_samples += len(x_even_chunks)
                self.raw_data_remainder = x[-remainder:]
            elif remainder == 0:
                self._buffer_raw_data(x)
                self.accumulated_samples += x.shape[0]
                self.raw_data_remainder = np.empty(0)
        else:
            self.accumulated_samples += x.shape[0]
            self._buffer_raw_data(x)

        # Only calculate melspectrogram once minimum samples are accumulated
        if self.accumulated_samples >= 1280 and self.accumulated_samples % 1280 == 0:
            self._streaming_melspectrogram(self.accumulated_samples)

            # Calculate new audio embeddings/features based on update melspectrograms
            for i in np.arange(self.accumulated_samples // 1280 - 1, -1, -1):
                ndx = -8 * i
                ndx = ndx if ndx != 0 else len(self.melspectrogram_buffer)
                x = self.melspectrogram_buffer[-76 + ndx : ndx].astype(np.float32)[
                    None, :, :, None
                ]
                if x.shape[1] == 76:
                    self.feature_buffer = np.vstack(
                        (self.feature_buffer, self.embedding_model_predict(x))
                    )

            # Reset raw data buffer counter
            processed_samples = self.accumulated_samples
            self.accumulated_samples = 0

        if self.feature_buffer.shape[0] > self.feature_buffer_max_len:
            self.feature_buffer = self.feature_buffer[-self.feature_buffer_max_len :, :]

        return processed_samples if processed_samples != 0 else self.accumulated_samples

    def get_features(self, n_feature_frames: int = 16, start_ndx: int = -1):
        """Retrieves a segment of computed audio features from the feature buffer.

        Args:
            n_feature_frames (int): Number of frames to retrieve.
            start_ndx (int): Optional starting index in the feature buffer.

        Returns:
            np.ndarray: Feature frames of shape (1, frames, embedding_dim).
        """
        if start_ndx != -1:
            end_ndx = (
                start_ndx + int(n_feature_frames)
                if start_ndx + n_feature_frames != 0
                else len(self.feature_buffer)
            )
            return self.feature_buffer[start_ndx:end_ndx, :][None,].astype(np.float32)
        else:
            return self.feature_buffer[int(-1 * n_feature_frames) :, :][None,].astype(
                np.float32
            )

    def __call__(self, x):
        """Enables the object to be called as a function for streaming inference.

        Args:
            x (np.ndarray): New raw audio samples.

        Returns:
            int: Number of samples processed.
        """
        return self._streaming_features(x)
