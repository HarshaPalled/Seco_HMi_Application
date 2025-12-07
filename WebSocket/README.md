cd ~/path/simulator

## Requirements

- Python 3.8+ (if running locally)
- Docker (for containerized deployment)

## When to Use

- Use **Local Development** (`uvicorn app:app --reload`) when:
  - You are writing or changing the FastAPI server code
  - You want fast reloading during development
  - You want easier debugging and file change tracking

- Use **Docker Deployment** (`docker run ...`) when:
  - You want to test how the app behaves in a production-like environment
  - You are preparing the app for deployment to another machine/server
  - You want to avoid installing dependencies on your local system

**Run only one of them at a time** to avoid port conflicts (both use port 8000).

| What you're changing           | Do you need to run `uvicorn app:app --reload`? | Why?                           |
| ------------------------------ | ---------------------------------------------- | ------------------------------ |
| Server (API) code              | Yes                                            | To see your changes live       |
| Client (frontend or test app)  | Yes                                            | So the client can call the API |
| Only running in production     | No (use Docker or deployment)                  | Use `docker run` or hosted API |

## Local Development

Install dependencies:

bash:
    python3 -m venv venv
    source venv/bin/activate
    pip install --upgrade pip
    pip install 'uvicorn[standard]'
    pip install annotated-types==0.7.0 anyio==4.9.0 click==8.2.1 exceptiongroup==1.3.0 fastapi==0.116.0 h11==0.16.0 httptools==0.6.4 idna==3.10 pydantic==2.11.7 pydantic_core==2.33.2 python-dotenv==1.1.1 PyYAML==6.0.2 sniffio==1.3.1 starlette==0.46.2 typing-inspection==0.4.1 typing_extensions==4.14.1 uvicorn==0.35.0 uvloop==0.21.0 watchfiles==1.1.0 websockets==15.0.1
    pip install fastapi uvicorn

To run the server locally:
bash:
    uvicorn app:app --reload

The service will be available at http://localhost:8000.

---

## Docker Deployment

Install Docker:
bash:
    sudo apt update
    sudo apt install docker.io -y
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
    sudo snap install docker

After that:
bash:
    newgrp docker

To build and run the container:
bash:
    docker build -t fastapi-ml-app .
    docker run -p 8000:8000 fastapi-ml-app

---

## Docker Build Error Troubleshooting

If you get:

    permission denied while trying to connect to the Docker daemon

Fix:
bash:
    sudo usermod -aG docker $USER
    newgrp docker
    docker build -t fastapi-ml-app .

---

## How to Stop the Server

### If running with `uvicorn app:app --reload`:

- Press `Ctrl + C` in the terminal 
  OR 
- If running in background:

      ps aux | grep uvicorn
      kill <PID>

Replace `<PID>` with the process ID shown in the list.

---

### If running with Docker:

Check running containers:

    docker ps

Stop the container:

    docker stop <container_id>

(Optional) Remove the container:

    docker rm <container_id>

(Optional) Remove the image:

    docker rmi fastapi-ml-app

---

# First, start the FaceRecognition server:
**cd ~/path/FaceRecognition/simulator**
bash
uvicorn app:app --reload

# For the AudioService simulator (app.py), change the port number to 8001.
#In app.py, change the time intervals (e.g., 5, 10, 15 seconds) as needed.

**Then, start the AudioService on a different port 8001 For the AudioService simulator (app.py), change the port number to 8001.**
**In app.py, change the DETECTED_WORD to RequestedReport or Temperature.**

**cd ~/path/AudioService/simulator**
bash
uvicorn app:app --reload --port 8001




