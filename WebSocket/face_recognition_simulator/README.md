# FastAPI ML Processing Service

This repository provides an asynchronous API using FastAPI for managing a stateful machine learning processing loop, including real-time status updates via WebSocket. The system allows clients to start, pause, and monitor an ML frame processing workflow, and receive simulated detection/embedding updates.

## Features

- Start and pause ML processing with HTTP endpoints
- Query the current processing state
- Receive real-time status, detection, and embedding updates over WebSocket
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

Connect via a WebSocket to receive continuous JSON updates (every 0.1s) describing the current state, simulated face detection progress, and generated embeddings.

Sample Message Structures:

```json
// When processing is paused
{
  "status": "paused",
  "embeddings": []
}

// When running, when a face is not detected
{
  "status": "running",
  "face_detected": false,
  "embeddings": []
}

// When running, when face is detected
{
  "status": "running",
  "face_detected": true,
  "embeddings": []
}

// When running, when embedding is available
{
  "status": "running",
  "face_detected": true,
  "embeddings": [{"id": "1", "similarity": 0.88}]
}
```

## Notes

- No actual ML computation occurs—output is simulated for demonstration.
- In this simulator, after starting processing via /start, the WebSocket at /ws will emit message status updates according to the elapsed time since processing started: 

| Elapsed Time (seconds)           | Status    | face_detected | embeddings                                 |
|----------------------------------|-----------|---------------|--------------------------------------------|
| Before /start or when stopped    | paused    | n/a           | []                                         |
| 0 ≤ t < 5                        | running   | false         | []                                         |
| 5 ≤ t < 10                       | running   | true          | []                                         |
| t ≥ 10                           | running   | true          | [{"id": "1", "similarity": 0.88}]          |

