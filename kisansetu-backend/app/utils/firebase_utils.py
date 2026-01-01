import os
from .deps import get_settings

def get_service_account_path():
    settings = get_settings()
    path = settings.FIREBASE_CREDENTIALS_FILE
    if not os.path.exists(path):
        return None
    return path
