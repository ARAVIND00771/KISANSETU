from pydantic import BaseModel
from typing import Optional

class TokenData(BaseModel):
    token: str

class UserProfile(BaseModel):
    uid: str
    email: Optional[str] = None
    name: Optional[str] = None
    phone: Optional[str] = None
    role: str = "buyer"  # Default role is buyer
    is_verified: bool = False

class UserRegistration(BaseModel):
    email: str
    password: str
    name: Optional[str] = None
    phone: Optional[str] = None
    role: str = "buyer"

class UserLogin(BaseModel):
    email: str
    password: str