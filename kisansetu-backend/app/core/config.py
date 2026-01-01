from functools import lru_cache
from pydantic_settings import BaseSettings
from typing import Optional

class Settings(BaseSettings):
    FIREBASE_CREDENTIALS_FILE: Optional[str] = "service-account.json"
    DEBUG: bool = False
    API_V1_PREFIX: str = "/api/v1"
    PROJECT_NAME: str = "Kisan Setu API"
    VERSION: str = "1.0.0"
    
    # Database settings can be added here
    
    class Config:
        env_file = ".env"

@lru_cache()
def get_settings():
    return Settings()