# Multi-Wakeword Detection System

A high-performance, multi-model wakeword detection system built with Python, TensorFlow Lite, and FastAPI. This system can simultaneously run multiple wakeword detection models and provides both console and web-based interfaces for monitoring detection results.

## Features

- **Multi-Model Support**: Run multiple wakeword detection models simultaneously
- **Dual Interface**: Console mode for terminal-based monitoring or web server mode with real-time dashboard
- **Real-time Processing**: Live audio processing with configurable chunk sizes and thresholds
- **System Monitoring**: CPU usage tracking and performance metrics
- **WebSocket Support**: Real-time updates to web clients
- **Docker Support**: Containerized deployment with audio device access
- **Configurable Performance**: CPU core limiting and processing optimization
- **REST API**: Control processing start/stop and retrieve system status

## Project Structure

```
multiwakeword_detection/
├── assets/
│   └── index.html             # Web interface dashboard
├── models/
│   └── *.tflite               # TensorFlow Lite model files
├── wakeword_detection/
│   ├── assets/
│   │   ├── embedding_model.tflite
│   │   └── melspectrogram.tflite
│   ├── model.py               # Model inference utilities
│   └── utils.py               # Utility functions
├── audio_processor.py         # Audio processing and detection logic
├── main.py                    # Application entry point
├── model_manager.py           # Model loading and result management
├── server_fastapi.py          # FastAPI web server implementation
├── system_monitor.py          # System resource monitoring
├── requirements.txt           # Python dependencies
└── Dockerfile                 # Docker container configuration
```

## Installation

### Prerequisites

- Python 3.10
- Audio input device (microphone)
- Linux (for PulseAudio support in Docker)

### Local Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd multiwakeword_detection
```

2. Install system dependencies (Ubuntu/Debian):
```bash
sudo apt-get update && sudo apt-get install -y \
    build-essential \
    libsndfile1 \
    ffmpeg \
    libasound2-dev \
    portaudio19-dev \
    libportaudio2 \
    libportaudiocpp0 \
    pulseaudio
```

3. Install Python dependencies:
```bash
pip install -r requirements.txt
```

4. Add your TensorFlow Lite model files to the `models/` directory and place `embedding_model.tflite` and `melspectrogram.tflite` inside `wakeword_detection/assets/` directory. 

### Docker Installation

1. Build the Docker image:
```bash
docker build -t wakeword-detector .
```

## Usage

### Console Mode

Run the system in terminal mode with real-time console output:

```bash
python main.py --model_names "alexa_v0.1.tflite,show_me_the_report.tflite,find_the_error.tflite,help.tflite" --threshold 0.1 --max_cores 1
```

The model names are just for example, feel free to add your wakeword detection models. 

### Web Server Mode

Launch the web interface for browser-based monitoring:

```bash
python main.py --model_names "alexa_v0.1.tflite,show_me_the_report.tflite,find_the_error.tflite,help.tflite" --threshold 0.1 --max_cores 1 --httpserver
```

Then open your browser to `http://localhost:8000` to view the dashboard.

### Docker Deployment

Run with Docker for containerized deployment:

```bash
docker run --rm -it \
  --device /dev/snd \
  -v $HOME/.config/pulse:/root/.config/pulse \
  -e PULSE_SERVER=unix:/run/user/1000/pulse/native \
  -v /run/user/1000/pulse/native:/run/user/1000/pulse/native \
  -v $(pwd)/models:/app/models \
  -e MODEL_NAMES="seco.tflite,show_me_the_report.tflite" \
  -e THRESHOLD=0.1 \
  -e MAX_CORES=1 \
  -e HTTP_SERVER=true \
  -e PORT=8000 \
  -p 8000:8000 \
  wakeword-detector:latest
```

## Configuration Options

### Command Line Arguments

| Argument | Type | Default | Description |
|----------|------|---------|-------------|
| `--chunk_size` | int | 1280 | Audio samples to process at once |
| `--model_names` | str | "" | Comma-separated list of model files |
| `--threshold` | float | 0.5 | Detection threshold for all models |
| `--max_cores` | int | 0 | Max CPU cores to use (0 = all available) |
| `--httpserver` | flag | false | Enable web server mode |
| `--host` | str | 0.0.0.0 | Web server host address |
| `--port` | int | 8000 | Web server port |
| `--device-id` | int | None | ID of the audio input device to use |

### Environment Variables (Docker)

| Variable | Default | Description |
|----------|---------|-------------|
| `MODEL_NAMES` | "" | Comma-separated model file names |
| `CHUNK_SIZE` | 1280 | Audio processing chunk size |
| `THRESHOLD` | 0.5 | Detection sensitivity threshold |
| `MAX_CORES` | 0 | CPU core limit |
| `HTTP_SERVER` | false | Enable web interface |
| `HOST` | 0.0.0.0 | Server bind address |
| `PORT` | 8000 | Server port |
| `DEVICE_ID` | "" | ID of the audio input device to use |

## API Endpoints

When running in web server mode, the following REST endpoints are available:

### Control Endpoints

- `POST /start` - Start audio processing
- `POST /stop` - Stop/pause audio processing
- `GET /status` - Get current system status and detection results
- `GET /models` - List loaded models and their information

### WebSocket Endpoint

- `GET /ws` - WebSocket connection for real-time updates

### Example API Usage

```bash
# Start processing
curl -X POST http://localhost:8000/start

# Get current status
curl http://localhost:8000/status

# Stop processing
curl -X POST http://localhost:8000/stop

# List models
curl http://localhost:8000/models
```

## Model Requirements

- Models must be in TensorFlow Lite (`.tflite`) format
- Place model files in the `models/` directory
- Model names should be specified without the full path (just the filename)
- The system supports multiple models running simultaneously

## Performance Tuning

### CPU Usage Optimization

- Use `--max_cores` to limit CPU usage
- Lower `--chunk_size` for reduced latency (higher CPU usage)
- Higher `--chunk_size` for better performance (higher latency)

