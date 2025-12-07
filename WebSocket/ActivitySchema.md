# Activity / Sequence Description

## 1. UI → Service (/start)
- **Action:** User initiates the wake word detection process from the UI.
- **Message:** UI sends POST /start to the FastAPI service.

## 2. Service → UI (WebSocket /ws)
- **Action:** UI connects to the WebSocket endpoint for real-time updates.
- **Message:**  UI opens a connection to ws://<server>/ws.

## 3. Service → UI (WebSocket Data Stream)
- At every update service will sends a status message via WebSocket
    - Service is running, no wake word detected:
    ```json
    {"status": "running", "word_detected": false, "wakewords": []}
    ```
    - At least a wake word was recognized:
    ```json
    {"status": "running", "word_detected": true, "wakewords": [{"id": "example_word", "similarity": 0.99}]}
    ```
- The UI should take care of these real time updates until a wake word has been found.

## 4. Wake Word Recognition Succeeds
- **Action**: UI can now respond (e.g., notify the user, show results, etc.).

## 5. UI → Service (/stop)
- **Action:** User can stop/pause the process from the UI.
- **Message:** UI sends POST /stop to stop further processing.
- **Result:** Service WebSocket status changes to:
```json
{"status": "paused", "wakewords": []}
```

## Notes

In the simulator service, by default, the service will detect the wake word "no_thank_you". To use a different wake word, set the `DETECTED_WORD` environment variable as described in the simulator README.
