Connecting the Flutter frontend to this backend
=============================================

The Flutter app currently uses in-memory sample data. Below are minimal, focused suggestions and example request/response shapes so the app can be connected to this backend with small edits.

Base URLs
---------
- On Android emulator: http://10.0.2.2:8000
- On iOS simulator / desktop: http://127.0.0.1:8000

Suggested endpoints to use
--------------------------
- GET  /api/v1/listings/  -> {"listings": [ ... ]}
- POST /api/v1/orders/    -> create an order (Bearer <firebase_id_token>)

Example listing item (shape returned by GET /api/v1/listings/):

{
  "listings": [
    {
      "id": "abc123",
      "title": "Wheat Residue",
      "description": "High-quality wheat residue...",
      "price": 500.0,
      "quantity": 12.0,
      "image_url": "assets/images/wheat.png",
      "owner_uid": "firebase-uid-...",
      "created_at": "2025-11-05T..."
    }
  ]
}

Example create-order (POST /api/v1/orders/) request body:

{
  "listing_id": "abc123",
  "quantity": 2.0,
  "total_price": 1000.0,
  "buyer_name": "Ravi",
  "contact": "+91XXXXXXXXXX"
}

Response on success:

{
  "id": "order-uuid-..."
}

Minimal Flutter edits (high-level)
---------------------------------
1. Add an HTTP client dependency (if not present). The simplest is the built-in `http` package:

   In `pubspec.yaml` add:

     http: ^0.13.6

2. Create a small API client file, e.g. `lib/services/api.dart`:

   - Provide a baseUrl that switches by platform (10.0.2.2 for Android emulator)
   - Add `Future<List<Map<String,dynamic>>> fetchListings()` that GETs `/api/v1/listings/`.
   - Add `Future<String> createOrder(Map payload, String idToken)` that POSTs `/api/v1/orders/` with Authorization header.

3. Replace the hard-coded listing data source in `lib/screens/buyer/browse_categories.dart` to call `fetchListings()` during `initState()` and build UI from the fetched list. Keep UI and widget tree unchanged; only replace the source of `crops` data.

Notes and tips
--------------
- Authentication: The backend expects Firebase ID tokens for protected endpoints (Authorization: Bearer <token>). If you don't want to integrate Firebase auth immediately, you can temporarily use unprotected endpoints or mock tokens in development.
- CORS: Already enabled (allow all) so web or emulator requests are allowed.
- If you want, I can make these frontend edits for you (I will keep UI/UX unchanged and only replace where data is loaded).
