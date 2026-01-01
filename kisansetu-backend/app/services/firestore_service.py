from firebase_admin import firestore, credentials, initialize_app, get_app
from datetime import datetime
from typing import Optional, Dict, Any, List
import os
from ..core.config import get_settings


class FirestoreService:
    def __init__(self, cred_path: Optional[str] = None):
        # Initialize firebase_admin if not already initialized. If a cred_path
        # is provided and no app exists, try to initialize with it. Otherwise
        # assume the environment or another module initialized firebase_admin.
        try:
            get_app()
        except Exception:
            try:
                # prefer explicit path, then settings, then env var
                settings = get_settings()
                path = cred_path or settings.FIREBASE_CREDENTIALS_FILE or os.environ.get('FIREBASE_CREDENTIALS_FILE')
                if path and os.path.exists(path):
                    cred = credentials.Certificate(path)
                    initialize_app(cred)
                else:
                    # leave uninitialized; Firestore client will fail when used
                    print(f"FirestoreService: no valid credential at {path}")
            except Exception as e:
                print(f"Error initializing firebase admin in FirestoreService: {e}")

        try:
            self.db = firestore.client()
        except Exception as e:
            print(f"Error creating firestore client: {e}")
            self.db = None

    def get_user_profile(self, uid: str) -> Optional[Dict[str, Any]]:
        """Get a user profile from Firestore."""
        if not self.db:
            return None
        try:
            doc_ref = self.db.collection('users').document(uid)
            doc = doc_ref.get()
            if doc.exists:
                return doc.to_dict()
            return None
        except Exception as e:
            print(f"Error getting user profile: {e}")
            return None

    def create_user_profile(self, uid: str, profile_data: Dict[str, Any]) -> bool:
        """Create a new user profile in Firestore."""
        if not self.db:
            return False
        try:
            profile_data['created_at'] = datetime.now()
            profile_data['updated_at'] = datetime.now()
            doc_ref = self.db.collection('users').document(uid)
            doc_ref.set(profile_data)
            return True
        except Exception as e:
            print(f"Error creating user profile: {e}")
            return False

    def update_user_profile(self, uid: str, profile_data: Dict[str, Any]) -> bool:
        """Update an existing user profile in Firestore."""
        if not self.db:
            return False
        try:
            profile_data['updated_at'] = datetime.now()
            doc_ref = self.db.collection('users').document(uid)
            doc_ref.update(profile_data)
            return True
        except Exception as e:
            print(f"Error updating user profile: {e}")
            return False

    def delete_user_profile(self, uid: str) -> bool:
        """Delete a user profile from Firestore."""
        if not self.db:
            return False
        try:
            doc_ref = self.db.collection('users').document(uid)
            doc_ref.delete()
            return True
        except Exception as e:
            print(f"Error deleting user profile: {e}")
            return False

    def list_listings(self) -> List[Dict[str, Any]]:
        """Get all waste listings from Firestore."""
        if not self.db:
            return []
        try:
            docs = self.db.collection('listings').stream()
            return [d.to_dict() for d in docs]
        except Exception as e:
            print(f"Error getting listings: {e}")
            return []

    def list_orders(self) -> List[Dict[str, Any]]:
        """Get all orders from Firestore."""
        if not self.db:
            return []
        try:
            docs = self.db.collection('orders').stream()
            return [d.to_dict() for d in docs]
        except Exception as e:
            print(f"Error getting orders: {e}")
            return []

    def create_listing(self, data: Dict[str, Any]) -> Optional[str]:
        if not self.db:
            return None
        try:
            doc_ref = self.db.collection('listings').document()
            data['created_at'] = datetime.now()
            data['updated_at'] = datetime.now()
            data['id'] = doc_ref.id
            doc_ref.set(data)
            return doc_ref.id
        except Exception as e:
            print(f"Error creating listing: {e}")
            return None

    def update_listing(self, listing_id: str, data: Dict[str, Any]) -> bool:
        if not self.db:
            return False
        try:
            data['updated_at'] = datetime.now()
            doc_ref = self.db.collection('listings').document(listing_id)
            doc_ref.update(data)
            return True
        except Exception as e:
            print(f"Error updating listing: {e}")
            return False

    def delete_listing(self, listing_id: str) -> bool:
        if not self.db:
            return False
        try:
            doc_ref = self.db.collection('listings').document(listing_id)
            doc_ref.delete()
            return True
        except Exception as e:
            print(f"Error deleting listing: {e}")
            return False

    def create_order(self, data: Dict[str, Any]) -> Optional[str]:
        if not self.db:
            return None
        try:
            doc_ref = self.db.collection('orders').document()
            data['created_at'] = datetime.now()
            data['updated_at'] = datetime.now()
            data['id'] = doc_ref.id
            doc_ref.set(data)
            return doc_ref.id
        except Exception as e:
            print(f"Error creating order: {e}")
            return None

    def update_order(self, order_id: str, data: Dict[str, Any]) -> bool:
        if not self.db:
            return False
        try:
            data['updated_at'] = datetime.now()
            doc_ref = self.db.collection('orders').document(order_id)
            doc_ref.update(data)
            return True
        except Exception as e:
            print(f"Error updating order: {e}")
            return False

    def delete_order(self, order_id: str) -> bool:
        if not self.db:
            return False
        try:
            doc_ref = self.db.collection('orders').document(order_id)
            doc_ref.delete()
            return True
        except Exception as e:
            print(f"Error deleting order: {e}")
            return False
