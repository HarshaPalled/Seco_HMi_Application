import io
import os
import random
from pathlib import Path
from typing import Literal

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles
from PIL import Image
from pydantic import BaseModel

# Configuration constants
IMAGE_FOLDER = Path(__file__).parent / "images"

# Ensure image storage directory exists
if not os.path.exists(IMAGE_FOLDER):
    os.makedirs(IMAGE_FOLDER)

app = FastAPI(title="Board Inspection Service", version="1.0.0")

# Add CORS middleware to allow cross-origin requests
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Mount static files for serving captured/processed images
app.mount("/images", StaticFiles(directory=IMAGE_FOLDER), name="images")


class ProcessResponse(BaseModel):
    """Response model for the image processing result.

    This model defines the structure of responses returned by the PCB inspection
    system. The success field indicates whether the AI analysis completed successfully,
    while the message field provides specific details about what was found.

    Attributes:
        success: Whether the AI analysis was completed successfully. True means the
                analysis ran and identified what was in the image, even if defects
                were found. False indicates the analysis itself failed.
        message: Specific result of the inspection analysis with detailed status.
    """

    success: bool
    message: Literal[
        "board_not_found", "error_in_analysis", "flipped", "missing_usb3", "ok"
    ]


def random_response() -> ProcessResponse:
    """Generate a random inspection response for simulation purposes.

    This function simulates the behavior of a real AI-powered PCB inspection system
    by randomly selecting from possible inspection outcomes. In a production system,
    this would be replaced with actual computer vision and machine learning models.

    The success status is determined based on whether the analysis could identify
    what was in the image:
    - "ok", "flipped", "missing_usb3": Analysis successful (success=True)
    - "board_not_found", "error_in_analysis": Analysis failed (success=False)

    Returns:
        ProcessResponse: Randomly generated inspection result with appropriate
                        success status based on the message type.
    """
    message = random.choice(
        ["board_not_found", "error_in_analysis", "flipped", "missing_usb3", "ok"]
    )
    # Analysis is successful if it can identify the board state, even if defective
    success = message in {"flipped", "missing_usb3", "ok"}
    return ProcessResponse(success=success, message=message)


@app.get(
    "/health",
    responses={
        200: {
            "description": "Service health status confirmation.",
            "content": {
                "application/json": {"example": {"status": "healthy"}}
            },
        }
    },
)
async def health_check():
    """Health check endpoint for service monitoring.

    This endpoint provides a simple health check for the PCB inspection service,
    allowing monitoring systems and load balancers to verify that the service
    is running and responsive.

    Returns:
        dict: Status confirmation indicating the service is healthy and operational.
    """
    return {"status": "healthy"}


@app.post(
    "/inspect",
    responses={
        200: {
            "description": "Image inspection completed successfully.",
            "content": {
                "application/json": {
                    "examples": {
                        "Board OK": {
                            "value": {
                                "inspection_result": {"success": True, "message": "ok"}
                            }
                        },
                        "Board Flipped": {
                            "value": {
                                "inspection_result": {"success": True, "message": "flipped"}
                            }
                        },
                        "Analysis Failed": {
                            "value": {
                                "inspection_result": {"success": False, "message": "board_not_found"}
                            }
                        },
                    }
                }
            },
        },
        400: {
            "description": "Invalid file type - must be an image.",
        },
        500: {
            "description": "Internal server error during image processing.",
        },
    },
)
async def inspect_image(file: UploadFile = File(...)):
    """Analyze uploaded PCB image for quality inspection.

    This endpoint accepts an image file containing a PCB (Printed Circuit Board)
    and performs automated quality inspection using simulated AI analysis. The
    system checks for common manufacturing defects and assembly issues.

    The inspection process:
    1. Validates the uploaded file is an image
    2. Converts the image to RGB format for consistent processing
    3. Runs AI analysis to detect board presence and identify defects
    4. Returns detailed results about the inspection outcome

    Args:
        file: Uploaded image file containing the PCB to be inspected.
              Supports common image formats (JPEG, PNG, etc.).

    Returns:
        JSONResponse: Inspection results containing:
            - success: Whether analysis completed successfully
            - message: Specific findings (ok, flipped, missing_usb3, etc.)

    Raises:
        HTTPException: 400 if file is not an image, 500 for processing errors.
    """
    if not file.content_type.startswith("image/"):
        raise HTTPException(status_code=400, detail="File must be an image.")

    try:
        # Read and process the uploaded image
        contents = await file.read()
        pil_image = Image.open(io.BytesIO(contents))

        # Ensure consistent RGB format for analysis
        if pil_image.mode != "RGB":
            pil_image = pil_image.convert("RGB")

        # Perform simulated AI inspection analysis
        inspection_result = random_response()

        return JSONResponse(
            content={"inspection_result": inspection_result.model_dump()}
        )

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error processing image: {str(e)}")


@app.post(
    "/capture",
    responses={
        200: {
            "description": "Image captured successfully from camera.",
            "content": {
                "application/json": {
                    "example": {"image_name": "PCB.jpg"}
                }
            },
        },
        500: {
            "description": "Error during image capture process.",
        },
    },
)
async def capture_image():
    """Simulate capturing an image from a connected camera system.

    This endpoint simulates the functionality of capturing a PCB image from a
    production line camera or inspection station. In a real implementation, this
    would interface with camera hardware to take a new photograph of the PCB
    currently positioned for inspection.

    The simulated capture process returns a predefined image path that would
    typically point to the newly captured image file stored in the system.

    Returns:
        JSONResponse: Contains the file name where the captured image is stored.
    """
    return JSONResponse(content={"image_name": "PCB.jpg"})


@app.post(
    "/capture_inspect",
    responses={
        200: {
            "description": "Image captured and inspection completed successfully.",
            "content": {
                "application/json": {
                    "examples": {
                        "Successful Analysis": {
                            "value": {
                                "image_name": "PCB.jpg",
                                "inspection_result": {"success": True, "message": "ok"}
                            }
                        },
                        "Defect Detected": {
                            "value": {
                                "image_name": "PCB.jpg",
                                "inspection_result": {"success": True, "message": "missing_usb3"}
                            }
                        },
                    }
                }
            },
        },
        500: {
            "description": "Error during capture or inspection process.",
        },
    },
)
async def capture_and_inspect_image():
    """Capture PCB image and perform immediate quality inspection.

    This endpoint combines the camera capture and AI inspection operations into a
    single workflow step, which is commonly used in automated production line
    scenarios. It simulates taking a photograph of the current PCB and immediately
    running quality control analysis on the captured image.

    The combined workflow:
    1. Triggers camera capture to photograph the PCB
    2. Immediately processes the captured image through AI inspection
    3. Returns both the image location and detailed inspection results

    This is particularly useful for production line integration where you want
    to minimize the number of API calls and get immediate feedback about whether
    a PCB passes quality control.

    Returns:
        JSONResponse: Contains both the captured image path and complete
                     inspection results including success status and specific
                     findings about the PCB quality.

    Raises:
        HTTPException: 500 if there are errors in the capture or inspection process.
    """
    try:
        # Simulate the combined capture and inspection workflow
        image_name = "PCB.jpg"
        inspection_result = random_response()

        return JSONResponse(
            content={
                "image_name": image_name,
                "inspection_result": inspection_result.model_dump(),
            }
        )

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error in capture and inspection: {str(e)}"
        )


# Entry point for running the application directly
if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="0.0.0.0", port=8002)
