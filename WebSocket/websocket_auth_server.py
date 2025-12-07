# websocket_auth_server.py
import asyncio
import websockets
import json

async def handler(websocket):
    async for message in websocket:
        print("Received from client:", message)
        data = json.loads(message)

        if data.get("type") == "login":
            username = data.get("username")
            password = data.get("password")

            if username == "admin" and password == "1234":
                response = {"type": "login_response", "success": True, "message": "Welcome!"}
            else:
                response = {"type": "login_response", "success": False, "message": "Invalid credentials."}

            await websocket.send(json.dumps(response))
            print("Sent response:", response)

async def main():
    print("WebSocket server started at ws://127.0.0.1:12345")
    async with websockets.serve(handler, "127.0.0.1", 12345):
        await asyncio.Future()  # Run forever

if __name__ == "__main__":
    asyncio.run(main())

