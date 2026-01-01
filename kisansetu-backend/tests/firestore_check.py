from app.services.firestore_service import FirestoreService

fs = FirestoreService()
print('db is None? ->', fs.db is None)
try:
    # try listing collections (may fail if not authorized)
    cols = list(fs.db.collections()) if fs.db else []
    print('collections count:', len(cols))
except Exception as e:
    print('error listing collections:', e)
