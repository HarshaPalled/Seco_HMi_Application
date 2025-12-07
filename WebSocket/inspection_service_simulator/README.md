# Board Inspection Service

A FastAPI-based simulator for an AI-powered PCB (Printed Circuit Board) inspection system. This service provides REST API endpoints to simulate image capture and automated board inspection functionality.

## Installation

### Prerequisites

- Python 3.10
- pip package manager

### Setup

1. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```

2. Run the application:
   ```bash
   python app.py
   ```

The service will start on `http://localhost:8000`

## API Endpoints

### Health Check
```
GET /health
```
Returns the service health status.

**Response:**
```json
{
  "status": "healthy"
}
```

### Image Inspection
```
POST /inspect
```
Upload an image file for PCB inspection analysis.

**Parameters:**
- `file`: Image file (multipart/form-data)

**Response:**
```json
{
  "inspection_result": {
    "success": true,
    "message": "ok"
  }
}
```

### Capture Image
```
POST /capture
```
Simulates capturing an image from a connected camera.

**Response:**
```json
{
  "image_name": "PCB.jpg"
}
```

### Capture and Inspect
```
POST /capture_inspect
```
Combined endpoint that simulates image capture and immediate inspection.

**Response:**
```json
{
  "image_name": "PCB.jpg",
  "inspection_result": {
    "success": false,
    "message": "flipped"
  }
}
```

## Image Storage

All captured and uploaded images are stored in the `./images/` directory relative to where `app.py` is located. The API returns only the image filename, not the full path.

### Docker Volume Mounting

When running the service in Docker, it's recommended to mount the `/app/images` directory to persist images outside the container:

```bash
docker run -v /your/host/path:/app/images -p 8000:8000 your-image-name
```

This allows you to:
- Access captured images from the host system
- Persist images between container restarts
- Share images between multiple service instances

## Inspection Results

The inspection system can return the following status messages:

| Message | Success | Description |
|---------|---------|-------------|
| `ok` | ✅ | Board passed inspection |
| `flipped` | ✅ | Analysis successful - Board is installed upside down |
| `missing_usb3` | ✅ | Analysis successful - USB3 connector is missing |
| `board_not_found` | ❌ | Analysis failed - No PCB detected in image |
| `error_in_analysis` | ❌ | Analysis failed due to technical error |

**Note**: `success: true` indicates the analysis was completed successfully, even if the board failed inspection due to defects.

## Project Structure

```
├── app.py              # Main FastAPI application
├── requirements.txt    # Python dependencies
├── images/            # Directory for captured/uploaded images (auto-created)
└── README.md          # This file
```

## Development

### API Documentation

Once running, visit:
- **Interactive API docs**: http://localhost:8000/docs
- **Alternative docs**: http://localhost:8000/redoc

### Testing with cURL

**Health check:**
```bash
curl http://localhost:8000/health
```

**Upload image for inspection:**
```bash
curl -X POST -F "file=@your_pcb_image.jpg" http://localhost:8000/inspect
```

**Capture and inspect:**
```bash
curl -X POST http://localhost:8000/capture_inspect
```

## Notes

⚠️ **This is a simulator**: The inspection results are randomly generated for testing purposes. In a real implementation, this would integrate with actual computer vision and AI models for PCB analysis.

The service accepts any image format supported by PIL (JPEG, PNG, etc.) and automatically converts to RGB format for processing.
