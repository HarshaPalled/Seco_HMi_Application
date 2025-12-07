import threading
import time
from typing import Dict, Optional

import numpy as np
import pyaudio
from model_manager import ModelManager
from system_monitor import SystemMonitor


class AudioProcessor:
    """Handles audio input and processing for wakeword detection.

    This class is designed to be thread-safe, with the audio stream's
    entire lifecycle managed within the run_processing_loop method.
    """

    def __init__(
        self,
        models: Dict,
        chunk_size: int,
        threshold: float,
        system_monitor: SystemMonitor,
        is_server_mode: bool = False,
        device_id: Optional[int] = None,
    ):
        """Initialize an AudioProcessor instance.

        Note: PyAudio is not initialized here. All audio stream setup
        happens inside `run_processing_loop()` to ensure thread safety.

        Args:
            models (Dict): Dictionary of loaded model instances.
            chunk_size (int): Number of audio samples per processing chunk.
            threshold (float): Detection threshold for wakeword inference.
            system_monitor (SystemMonitor): Monitors system resource usage.
            is_server_mode (bool, optional): Flag to indicate server mode.
                Defaults to False.
            device_id (Optional[int], optional): Input device ID for PyAudio.
                If None, uses the default input device.
        """
        self.models = models
        self.chunk_size = chunk_size
        self.threshold = threshold
        self.system_monitor = system_monitor
        self.model_manager = ModelManager()
        self.is_server_mode = is_server_mode
        self.device_id = device_id

        # --- Control Flags ---
        # Flag to control the main while loop of the processing thread.
        # Set to False to stop the thread completely.
        self._is_running = True

        # Flag to enable/disable audio processing (controlled by UI Start/Stop).
        # This allows the thread to keep running but pause processing.
        self.processing_enabled = False

        # This will be set by main.py in server mode
        self.critical_error_event: Optional[threading.Event] = None

        # --- Audio Configuration ---
        self.FORMAT = pyaudio.paInt16
        self.CHANNELS = 1
        self.RATE = 16000

    def stop(self):
        """Signals the audio processing thread to stop its loop and clean up."""
        print("AudioProcessor received stop signal.")
        self._is_running = False

    def run_processing_loop(self):
        """Run the main audio capture and inference loop.

        Handles:
        - PyAudio initialization and cleanup entirely within this thread.
        - Reading audio chunks from the microphone.
        - Running inference for all loaded models.
        - Displaying results if in console mode.
        - Graceful shutdown and resource cleanup.

        Raises:
            Exception: Any unhandled critical error will set
                `critical_error_event` if defined, triggering shutdown
                in server mode.
        """
        audio_interface = None
        mic_stream = None

        try:
            # 1. Initialize PyAudio *inside* this thread
            audio_interface = pyaudio.PyAudio()

            if self.device_id is None:
                print("🎤 No device ID specified, using default input device.")
            else:
                info = audio_interface.get_device_info_by_index(self.device_id)
                print(
                    f"🎤 Attempting to use specified audio device ID {self.device_id}: {info['name']}"
                )

            mic_stream = audio_interface.open(
                format=self.FORMAT,
                channels=self.CHANNELS,
                rate=self.RATE,
                input=True,
                frames_per_buffer=self.chunk_size,
                input_device_index=self.device_id,
            )
            print("🎤 Audio stream opened successfully.")

            # 2. Main processing loop
            while self._is_running:
                if self.processing_enabled:
                    try:
                        audio_data_bytes = mic_stream.read(
                            self.chunk_size, exception_on_overflow=False
                        )
                        audio_data_np = np.frombuffer(audio_data_bytes, dtype=np.int16)

                        # Run inference on the audio data
                        self.model_manager.run_inference_on_all_models(
                            self.models, audio_data_np, self.threshold
                        )

                        if not self.is_server_mode:
                            self.system_monitor.display_results(
                                self.model_manager, self.threshold
                            )

                    except IOError as e:
                        print(f"Audio read error: {e}")
                        time.sleep(0.1)
                else:
                    # If processing is paused via the web UI, sleep briefly
                    time.sleep(0.1)

        except Exception as e:
            print(f"A critical error occurred in the audio processing loop: {e}")
            if self.critical_error_event:
                self.critical_error_event.set()

        finally:
            # 3. Cleanup PyAudio resources *inside* this thread
            print("\nCleaning up audio resources...")
            if mic_stream:
                mic_stream.stop_stream()
                mic_stream.close()
            if audio_interface:
                audio_interface.terminate()

            if not self.is_server_mode:
                # Print final stats, useful for both console mode and server shutdown
                self.system_monitor.print_final_statistics(self.model_manager)
                print("Audio resources cleaned up successfully.")
