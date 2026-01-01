from pydantic import BaseModel, EmailStr
from typing import Optional
from datetime import datetime

class UserBase(BaseModel):
    email: EmailStr
    name: Optional[str] = None
    phone_number: Optional[str] = None
    role: str = "buyer"  # buyer or seller

class UserProfile(UserBase):
    uid: str
    photo_url: Optional[str] = None
    is_verified: bool = False
    is_active: bool = True
    created_at: datetime = datetime.now()
    updated_at: datetime = datetime.now()

class UserCreate(UserBase):
    password: str

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class UserUpdate(BaseModel):
    name: Optional[str] = None
    phone_number: Optional[str] = None
    photo_url: Optional[str] = None
    role: Optional[str] = None

class TokenData(BaseModel):
    token: str
    token_type: str = "bearer"