import argparse
import os
import signal
import threading

import psutil
import uvicorn
from audio_processor import AudioProcessor
from model_manager import ModelManager
from server_fastapi import create_app
from system_monitor import SystemMonitor


def parse_arguments() -> argparse.Namespace:
    """Parse command-line arguments.

    Returns:
        argparse.Namespace: Parsed arguments from CLI.
    """
    parser = argparse.ArgumentParser(
        description="Multi-Model Wakeword Detection System"
    )
    parser.add_argument(
        "--chunk_size",
        help="How much audio (in number of samples) to predict on at once",
        type=int,
        default=1280,
        required=False,
    )
    parser.add_argument(
        "--model_names",
        help="The names of models to load (comma-separated)",
        type=str,
        default="",
        required=False,
    )
    parser.add_argument(
        "--threshold",
        help="Detection threshold for all models",
        type=float,
        default=0.5,
        required=False,
    )
    parser.add_argument(
        "--max_cores",
        help="Max number of CPU cores to use (default all available)",
        type=int,
        default=0,  # 0 means no limit
        required=False,
    )
    parser.add_argument(
        "--httpserver",
        help="Run in web server mode instead of console mode",
        action="store_true",
        dest="httpserver",
        default=False,
    )
    parser.add_argument(
        "--host",
        help="Host address for web server mode",
        type=str,
        default="0.0.0.0",
        required=False,
    )
    parser.add_argument(
        "--port",
        help="Port for web server mode",
        type=int,
        default=8000,
        required=False,
    )
    parser.add_argument(
        "--device-id",
        help="Input device ID. Use --list-devices to see available options.",
        type=int,
        default=None,
        required=False,
    )
    return parser.parse_args()


def setup_cpu_affinity(process: psutil.Process, max_cores: int):
    """Set process CPU affinity based on max_cores limit.

    Args:
        process (psutil.Process): Current process.
        max_cores (int): Maximum number of cores to use.
    """
    if max_cores > 0:
        all_cores = process.cpu_affinity()
        max_cores = min(max_cores, len(all_cores))
        allowed_cores = all_cores[:max_cores]
        process.cpu_affinity(allowed_cores)
        print(f"⚙️  Setting max cores to {max_cores}: {allowed_cores}")
    else:
        allowed_cores = process.cpu_affinity()
        print(f"⚙️  Using all available cores: {allowed_cores}")


def run_console_mode(audio_processor: AudioProcessor):
    """Run the application in console mode with direct audio processing."""
    try:
        audio_processor.processing_enabled = True
        audio_processor.run_processing_loop()
    except KeyboardInterrupt:
        print("\nStopping console mode...")
        audio_processor.stop()
    except Exception as e:
        print(f"Error in console mode: {e}")
        audio_processor.stop()


def shutdown_on_error(error_event: threading.Event):
    """Wait for a critical error event and gracefully shut down the server.

    Args:
        error_event (threading.Event): Event triggered by critical error.
    """
    error_event.wait()
    print("🚨 Critical error detected in background thread. Shutting down server...")
    os.kill(os.getpid(), signal.SIGINT)


def run_server_mode(
    audio_processor: AudioProcessor, host: str = "0.0.0.0", port: int = 8000
):
    """Run the application in web server mode with FastAPI."""
    critical_error_event = threading.Event()
    audio_processor.critical_error_event = critical_error_event
    monitor = threading.Thread(
        target=shutdown_on_error, args=(critical_error_event,), daemon=True
    )
    monitor.start()

    audio_thread = threading.Thread(
        target=audio_processor.run_processing_loop, daemon=True
    )
    audio_thread.start()

    app = create_app(audio_processor)

    print(f"🌐 Starting web server mode on http://{host}:{port}")
    print("📱 Open your browser to view the web interface")

    try:
        uvicorn.run(app, host=host, port=port, log_level="info")
    except KeyboardInterrupt:
        print("\nShutting down server...")
    finally:
        audio_processor.stop()
        audio_thread.join()
        print("Server shut down successfully.")


def main():
    """Entry point for the wakeword detection application."""
    args = parse_arguments()

    # Setup system monitoring and CPU affinity
    process = psutil.Process(os.getpid())
    setup_cpu_affinity(process, args.max_cores)

    # Initialize components
    model_manager = ModelManager()
    system_monitor = SystemMonitor(process)

    # Load models
    models = model_manager.validate_and_load_models(args.model_names)
    print(f"🎯 Detection threshold set to: {args.threshold}")

    # Initialize audio processor
    audio_processor = AudioProcessor(
        models=models,
        chunk_size=args.chunk_size,
        threshold=args.threshold,
        system_monitor=system_monitor,
        is_server_mode=args.httpserver,
        device_id=args.device_id,
    )

    # Determine mode based on arguments
    if hasattr(args, "httpserver") and args.httpserver:
        run_server_mode(
            audio_processor,
            host=getattr(args, "host", "0.0.0.0"),
            port=getattr(args, "port", 8000),
        )
    else:
        print("🎤 Running in console mode (use --httpserver for web interface)")
        run_console_mode(audio_processor)


if __name__ == "__main__":
    main()
