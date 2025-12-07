import asyncio
import json
import os
from contextlib import asynccontextmanager
from typing import Any, AsyncGenerator, Dict, Set

from audio_processor import AudioProcessor
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.responses import FileResponse, HTMLResponse


class ConnectionManager:
    """A class to manage active WebSocket connections."""

    def __init__(self):
        """Initializes the ConnectionManager."""
        self.active_connections: Set[WebSocket] = set()

    async def connect(self, websocket: WebSocket):
        """Accepts and stores a new WebSocket connection."""
        await websocket.accept()
        self.active_connections.add(websocket)

    def disconnect(self, websocket: WebSocket):
        """Removes a WebSocket connection."""
        self.active_connections.remove(websocket)

    async def broadcast_json(self, data: Dict[str, Any]):
        """Sends a JSON message to all active WebSocket connections."""
        if not self.active_connections:
            return

        message = json.dumps(data)
        await asyncio.gather(
            *[connection.send_text(message) for connection in self.active_connections],
            return_exceptions=True,
        )


class ResultsBroadcaster:
    """Handles broadcasting detection results to WebSocket clients."""

    def __init__(self, audio_processor: AudioProcessor, manager: ConnectionManager):
        """Initializes the ResultsBroadcaster."""
        self.audio_processor = audio_processor
        self.manager = manager

    def _prepare_model_results(self, results: Dict, inference_times: Dict) -> tuple:
        """Prepare model results and detected wakewords data."""
        detected_wakewords = []
        model_results = []

        for model_id, result in results.items():
            model_data = {
                "model_id": model_id,
                "model_name": result["model_name"],
                "score": round(float(result["score"]), 6),
                "detected": bool(result["detected"]),
                "inference_time": round(inference_times.get(model_id, 0.0), 2),
            }
            model_results.append(model_data)

            if result["detected"]:
                detected_wakewords.append(result["model_name"])

        return model_results, detected_wakewords

    def _create_payload(
        self,
        model_results: list,
        detected_wakewords: list,
        inference_times: Dict,
        cpu_usage: float,
    ) -> Dict[str, Any]:
        """Create the payload for WebSocket broadcast."""
        if not self.audio_processor.processing_enabled:
            return {
                "status": "paused",
                "word_detected": False,
                "wakewords": []
            }
        wakewords = [
            {
                "id": d["model_name"],
                "similarity": round(d["score"], 5)
            }
            for d in model_results
            if d["detected"]
        ]
        return {
            "status": "running",
            "word_detected": len(wakewords) > 0,
            "wakewords": wakewords,
        }

    async def broadcast_loop(self):
        """Main broadcasting loop for detection results."""
        while True:
            try:
                results = self.audio_processor.model_manager.results_dict.copy()
                inference_times = (
                    self.audio_processor.model_manager.inference_times.copy()
                )
                model_results, detected_wakewords = self._prepare_model_results(
                    results, inference_times
                )
                cpu_usage = self.audio_processor.system_monitor.update_cpu_stats()
                payload = self._create_payload(
                    model_results, detected_wakewords, inference_times, cpu_usage
                )
                await self.manager.broadcast_json(payload)

            except Exception as e:
                print(f"Error in broadcaster background task: {e}")

            await asyncio.sleep(0.1)


class StatusHelper:
    """Helper class for status endpoint operations."""

    def __init__(self, audio_processor: AudioProcessor):
        """Initializes the StatusHelper."""
        self.audio_processor = audio_processor

    def get_model_info_and_detected(self) -> tuple:
        """Get model information and detected wakewords."""
        results = self.audio_processor.model_manager.results_dict.copy()
        inference_times = self.audio_processor.model_manager.inference_times.copy()
        model_info, detected_wakewords = [], []

        for model_id, result in results.items():
            model_info.append(
                {
                    "model_id": model_id,
                    "model_name": result["model_name"],
                    "score": round(float(result["score"]), 6),
                    "detected": result["detected"],
                    "inference_time": round(inference_times.get(model_id, 0.0), 2),
                }
            )
            if result["detected"]:
                detected_wakewords.append(result["model_name"])
        return model_info, detected_wakewords

    def get_system_info(self) -> Dict[str, float]:
        """Get current system information."""
        cpu_usage = self.audio_processor.system_monitor.update_cpu_stats()
        inference_times = self.audio_processor.model_manager.inference_times.copy()
        return {
            "cpu_usage": round(cpu_usage, 1),
            "peak_cpu_usage": round(
                self.audio_processor.system_monitor.peak_cpu_usage, 1
            ),
            "total_inference_time": round(sum(inference_times.values()), 2),
        }


class EndpointHandlers:
    """Handles all endpoint logic for the FastAPI application."""

    def __init__(self, audio_processor: AudioProcessor, status_helper: StatusHelper):
        """Initializes the EndpointHandlers."""
        self.audio_processor = audio_processor
        self.status_helper = status_helper

    def start_processing(self) -> Dict[str, str]:
        """Starts the wakeword detection processing."""
        if not self.audio_processor.processing_enabled:
            self.audio_processor.processing_enabled = True
            return {"status": "processing_started"}
        else:
            return {"status": "already_running"}

    def stop_processing(self) -> Dict[str, str]:
        """Stops (pauses) the wakeword detection processing."""
        if self.audio_processor.processing_enabled:
            self.audio_processor.processing_enabled = False
            return {"status": "processing_stopped"}
        else:
            return {"status": "already_stopped"}

    def get_status(self) -> Dict[str, Any]:
        """Returns the current status of the wakeword detection system."""
        return {
            "running": self.audio_processor.processing_enabled,
        }

    def get_models(self) -> Dict[str, Any]:
        """Returns information about loaded models."""
        model_info = {
            model_id: {
                "model_name": model_data["model_name"],
                "path": model_data["path"],
            }
            for model_id, model_data in self.audio_processor.models.items()
        }
        return {"models": model_info, "total_models": len(model_info)}

    def get_root_page(self):
        """Serves the main HTML client page."""
        html_path = get_html_file_path()
        return (
            FileResponse(html_path)
            if os.path.exists(html_path)
            else HTMLResponse("<h1>index.html not found</h1>", 404)
        )


def create_lifespan_handler(broadcaster: ResultsBroadcaster):
    """Create the lifespan context manager for FastAPI app."""

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncGenerator[None, None]:
        """Handles app startup and shutdown events."""
        print("FastAPI server starting up, launching results broadcaster...")
        task = asyncio.create_task(broadcaster.broadcast_loop())
        yield
        print("FastAPI server shutting down, cleaning up tasks...")
        task.cancel()
        try:
            await task
        except asyncio.CancelledError:
            print("Broadcaster task successfully cancelled.")

    return lifespan


def get_html_file_path() -> str:
    """Get the path to the HTML file."""
    current_dir = os.path.dirname(os.path.realpath(__file__))
    return os.path.join(current_dir, "assets", "index.html")


def setup_websocket_endpoint(app: FastAPI, manager: ConnectionManager) -> None:
    """Set up the WebSocket endpoint for the FastAPI app."""

    @app.websocket("/ws")
    async def websocket_endpoint(websocket: WebSocket) -> None:
        """Handles new client WebSocket connections."""
        await manager.connect(websocket)
        print(
            f"Client connected: {websocket.client}. Total clients: {len(manager.active_connections)}"
        )
        try:
            while True:
                await websocket.receive_text()
        except WebSocketDisconnect:
            manager.disconnect(websocket)
            print(
                f"Client disconnected. Total clients: {len(manager.active_connections)}"
            )


def setup_rest_endpoints(app: FastAPI, handlers: EndpointHandlers) -> None:
    """Set up all REST endpoints for the FastAPI app."""

    @app.get("/", response_class=HTMLResponse)
    async def get_root():
        return handlers.get_root_page()

    @app.post("/start", status_code=200)
    def start_processing_endpoint() -> Dict[str, str]:
        return handlers.start_processing()

    @app.post("/stop", status_code=200)
    def stop_processing_endpoint() -> Dict[str, str]:
        return handlers.stop_processing()

    @app.get("/status")
    def get_status_endpoint() -> Dict[str, Any]:
        return handlers.get_status()

    @app.get("/models")
    def get_models_endpoint() -> Dict[str, Any]:
        return handlers.get_models()


def create_app(audio_processor: AudioProcessor) -> FastAPI:
    """Creates and configures the main FastAPI application."""
    manager = ConnectionManager()
    broadcaster = ResultsBroadcaster(audio_processor, manager)
    status_helper = StatusHelper(audio_processor)
    handlers = EndpointHandlers(audio_processor, status_helper)
    lifespan_handler = create_lifespan_handler(broadcaster)

    app = FastAPI(title="Wakeword Detection Service", lifespan=lifespan_handler)

    setup_websocket_endpoint(app, manager)
    setup_rest_endpoints(app, handlers)

    return app
