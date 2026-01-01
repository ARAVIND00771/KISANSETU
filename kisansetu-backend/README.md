KisanSetu Backend

This is a minimal FastAPI backend used by the KisanSetu Flutter frontend. The project exposes a small set of REST endpoints for authentication (Firebase ID tokens), listings and orders. CORS is enabled to allow local frontend development.

Quick local setup

1. Create and use a Python virtual environment (recommended):

    python3 -m venv .venv
    source .venv/bin/activate

2. Install dependencies:

    python -m pip install --upgrade pip
    python -m pip install -r requirements.txt

3. (Optional) Place Firebase service account JSON at `service-account.json` or set the `FIREBASE_CREDENTIALS_FILE` env var. If you don't configure Firebase, the backend will run but Firestore-backed endpoints will return empty lists or 503 for writes.

4. Start the server (development):

    # without auto-reload (recommended for detached runs)
    ./.venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000

    # or with reload during development
    ./.venv/bin/uvicorn app.main:app --reload --host 127.0.0.1 --port 8000

Notes
- CORS is enabled (allow_origins = ["*"]) so the frontend can talk to the backend from web or emulator.
- When running the Android emulator, the Flutter app can reach your machine at `http://10.0.2.2:8000`. For iOS simulator and web use `http://127.0.0.1:8000`.

Available endpoints (summary)

- GET  /               -> {"message":"KisanSetu Backend Running","version":"1.0.0"}
- GET  /health         -> {"status":"ok"}

Auth (prefix: /api/v1/auth)
- POST /register      -> register a user (uses Firebase Admin SDK)
- GET  /verify        -> verify Firebase ID token (requires Authorization: Bearer <token>)
- GET  /me            -> get current user info (requires Authorization)
- PUT  /update-profile-> update user profile (requires Authorization)

Listings (prefix: /api/v1/listings)
- GET  /              -> list listings (returns {"listings": []} when Firestore not configured)
- POST /              -> create listing (requires Authorization)
- PUT  /{listing_id}  -> update listing (requires Authorization)
- DELETE /{listing_id}-> delete listing (requires Authorization)

Orders (prefix: /api/v1/orders)
- GET  /              -> list orders
- POST /              -> create order (requires Authorization)
- PUT  /{order_id}    -> update order (requires Authorization)
- DELETE /{order_id}  -> delete order (requires Authorization)

Quick smoke tests (from your machine)

    # root
    curl -sS http://127.0.0.1:8000/

    # listings
    curl -sS http://127.0.0.1:8000/api/v1/listings/ | jq

    # orders
    curl -sS http://127.0.0.1:8000/api/v1/orders/ | jq

Connecting the Flutter frontend (notes)

The current Flutter app in `lib/` uses hard-coded sample data and does not call any backend endpoints yet. To connect it to this backend you have two options:

1. (Non-breaking) Leave frontend unchanged — the app will continue to use local sample data.
2. (Recommended) Replace the in-app sample data sources with HTTP calls to the endpoints above. This requires small, well-contained edits in the Flutter code (see `CONNECT.md` for exact suggestions and example request/response shapes).

If you want, I can make the minimal frontend edits to switch data-loading to network calls. I did not modify any Flutter files in this step.

If Firestore and Firebase Admin are configured the POST/PUT/DELETE endpoints will persist data; otherwise the endpoints return empty lists and write requests return 503.

