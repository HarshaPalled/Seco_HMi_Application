import asyncio
import time
from threading import Lock
from typing import Literal

from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# State management
state_lock = Lock()
start_time = None
running = False


class ResponseStart(BaseModel):
    status: Literal["processing_started"]


class ResponseStop(BaseModel):
    status: Literal["processing_stopped"]


class ResponseStatus(BaseModel):
    running: bool


@app.post(
    "/start",
    responses={
        200: {
            "description": "Confirmation that processing has started.",
            "content": {
                "application/json": {"example": {"status": "processing_started"}}
            },
        }
    },
    response_model=ResponseStart,
)
async def start():
    """Start the ML model processing loop.

    This endpoint initiates the processing of frames by the machine learning model. It
    marks the system state as 'running' and records the current monotonic time as the
    start time. If already running, subsequent calls will reset the start time.

    Returns:
        JSONResponse: { "status": "processing_started" }
    """
    global start_time, running
    with state_lock:
        start_time = time.monotonic()
        running = True
    return JSONResponse(content={"status": "processing_started"})


@app.post(
    "/stop",
    responses={
        200: {
            "description": "Confirmation that processing has stopped.",
            "content": {
                "application/json": {"example": {"status": "processing_stopped"}}
            },
        }
    },
    response_model=ResponseStop,
)
async def stop():
    """Pause the ML model processing loop.

    This endpoint pauses the processing of frames by the machine learning model, setting
    the state to 'not running'. The model processing can later be resumed via the /start
    endpoint without restarting the server or losing internal state.

    Returns:
        JSONResponse: { "status": "processing_stopped" }
    """
    global running
    with state_lock:
        running = False
    return JSONResponse(content={"status": "processing_stopped"})


@app.get(
    "/status",
    responses={
        200: {
            "description": "The current running status.",
            "content": {
                "application/json": {
                    "examples": {
                        "Running": {"value": {"running": True}},
                        "Paused": {"value": {"running": False}},
                    }
                }
            },
        }
    },
    response_model=ResponseStatus,
)
async def status():
    """Retrieve the current running status of the ML processing loop.

    This endpoint returns the current processing state, i.e., whether the model is
    actively processing frames or paused.

    Returns:
        JSONResponse: { "running": bool }
    """
    global running
    return JSONResponse(content={"running": running})


@app.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket):
    """WebSocket Endpoint for real-time ML processing status updates.

    After accepting the connection, this endpoint streams periodic (every 0.1 seconds)
    status updates to the client. The message contains: - "status": "paused" or
    "running" - "face_detected": Indicates if a face is currently detected (only when
    running) - "embeddings": A list containing embeddings when available

    The progression of messages depends on the running state and elapsed processing
    time.

    Closes connection cleanly on client disconnect.
    """
    await websocket.accept()
    try:
        while True:
            now = time.monotonic()
            with state_lock:
                run = running
                st = start_time
            if not run:
                msg = {"status": "paused", "embeddings": []}
            else:
                if st is not None:
                    elapsed = now - st
                    if elapsed < 5:
                        msg = {
                            "status": "running",
                            "face_detected": False,
                            "embeddings": [],
                        }
                    elif elapsed < 10:
                        msg = {
                            "status": "running",
                            "face_detected": True,
                            "embeddings": [],
                        }
                    else:
                        msg = {
                            "status": "running",
                            "face_detected": True,
                            "embeddings": [{"id": "1", "similarity": 0.88}],
                        }
                else:
                    msg = {"status": "paused", "embeddings": []}
            await websocket.send_json(msg)
            await asyncio.sleep(0.1)
    except WebSocketDisconnect:
        return


# Entry point for running directly
if __name__ == "__main__":
    import uvicorn

    uvicorn.run("app:app", host="0.0.0.0", port=8000, reload=True)
