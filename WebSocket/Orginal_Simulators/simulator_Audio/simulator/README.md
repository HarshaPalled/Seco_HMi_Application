# FastAPI ML Processing Service

This repository provides an asynchronous API using FastAPI for managing a stateful machine learning processing loop, including real-time status updates via WebSocket. The system allows clients to start, pause, and monitor an ML frame processing workflow, and receive simulated wake words updates.

**Note:** By default, the service will detect the wake word "no_thank_you". To use a different wake word, set the `DETECTED_WORD` environment variable as described in the sections below.

## Features

- Start and pause ML processing with HTTP endpoints
- Query the current processing state
- Receive real-time status, detection, and wake word updates over WebSocket
- Thread-safe state management

---

## Requirements

- Python 3.8+ (if running locally)
- Docker (for containerized deployment)

---

## Local Development

Install dependencies:
```bash
python3 -m venv venv
source venv/bin/activate
pip install fastapi uvicorn
```

To set a custom detected wake word during local development, create a .env file in the project root:
```
DETECTED_WORD=your_keyword
```

Run the server locally:
```bash
uvicorn app:app --reload
```

## Docker Deployment

**Build the Docker image**
```bash
docker build -t fastapi-ml-app .
```

**Run the container**
```bash
docker run -p 8000:8000 fastapi-ml-app
```
The service will be available at http://localhost:8000.
To change the detected wake word from the default:

```bash
docker run -p 8000:8000 -e DETECTED_WORD=your_keyword fastapi-ml-app
```

## API Endpoints
1. Start Processing
**POST** /start

Start the ML model processing loop. This sets the server state to "running" and resets the processing start time.

Response:
```json
{
  "status": "processing_started"
}
```

2. Stop (Pause) Processing
**POST** /stop

Pause the ML model processing loop. The processing can later be resumed without resetting the server.

Response:
```json
{
  "status": "processing_stopped"
}
```

3. Status
**GET** /status

Returns whether the ML model is currently processing.

Response:
```json
{
  "running": true  // or false
}
```

4. Real-time Status (WebSocket)
**WebSocket** /ws

Connect via a WebSocket to receive continuous JSON updates (every 0.1s) describing the current state, simulated wake word detection progress, and generated wakewords.

Sample Message Structures:

```json
// When processing is paused
{
  "status": "paused",
  "wakewords": []
}

// When running, when wake word is not detected
{
  "status": "running",
  "word_detected": false,
  "wakewords": []
}

// When running, when wakewords is available
{
  "status": "running",
  "word_detected": true,
  "wakewords": [{"id": "Example word", "similarity": 0.888}]
}
```

## Notes

- No actual ML computation occurs—output is simulated for demonstration.
- In this simulator, after starting processing via /start, the WebSocket at /ws will emit message status updates according to the elapsed time since processing started: 

| Elapsed Time (seconds)           | Status    | word_detected | wakewords                                 |
|----------------------------------|-----------|---------------|--------------------------------------------|
| Before /start or when stopped    | paused    | n/a           | []                                         |
| 0 ≤ t < 10                        | running   | false         | []                                         |
| t ≥ 10                           | running   | true          | [{"id": "Example word", "similarity": 0.888}]          |

