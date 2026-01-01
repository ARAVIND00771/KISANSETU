import os
from functools import lru_cache
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    FIREBASE_CREDENTIALS_FILE: str = os.environ.get('FIREBASE_CREDENTIALS_FILE', './service-account.json')

    class Config:
        env_file = '.env'


@lru_cache()
def get_settings():
    return Settings()
