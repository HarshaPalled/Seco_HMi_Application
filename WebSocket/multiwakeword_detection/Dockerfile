FROM python:3.10-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

ENV MODEL_NAMES="" \
    CHUNK_SIZE=1280 \
    THRESHOLD=0.5 \
    MAX_CORES=0 \
    HTTP_SERVER=false \
    HOST=0.0.0.0 \
    PORT=8000 \
    DEVICE_ID=""

RUN apt-get update && apt-get install -y \
    build-essential \
    libsndfile1 \
    ffmpeg \
    libasound2-dev \
    portaudio19-dev \
    libportaudio2 \
    libportaudiocpp0 \
    pulseaudio \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY . .

RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

EXPOSE ${PORT}

CMD python3 main.py \
    --chunk_size "${CHUNK_SIZE}" \
    --model_names "${MODEL_NAMES}" \
    --threshold "${THRESHOLD}" \
    --max_cores "${MAX_CORES}" \
    $( [ "$HTTP_SERVER" = "true" ] && echo "--httpserver --host ${HOST} --port ${PORT}" ) \
    $( [ -n "$DEVICE_ID" ] && echo "--device-id ${DEVICE_ID}" )
