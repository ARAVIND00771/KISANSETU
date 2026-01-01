from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import firebase_admin
from firebase_admin import auth, credentials, initialize_app
from typing import Optional
from ..core.config import get_settings
from pydantic import BaseModel

router = APIRouter()
settings = get_settings()
security = HTTPBearer()

# Initialize Firebase Admin SDK
try:
    # get_app() will raise ValueError if no app is initialized
    firebase_admin.get_app()
except ValueError:
    try:
        if settings.FIREBASE_CREDENTIALS_FILE:
            cred = credentials.Certificate(settings.FIREBASE_CREDENTIALS_FILE)
            initialize_app(cred)
    except Exception as e:
        print(f"Firebase initialization error: {e}")

class UserData(BaseModel):
    email: Optional[str] = None
    password: Optional[str] = None
    display_name: Optional[str] = None
    phone_number: Optional[str] = None
    role: str = "buyer"

@router.post("/register")
async def register(user_data: UserData):
    try:
        user = auth.create_user(
            email=user_data.email,
            password=user_data.password,
            display_name=user_data.display_name,
            phone_number=user_data.phone_number
        )
        
        # Set custom claims for user role
        auth.set_custom_user_claims(user.uid, {"role": user_data.role})
        
        return {
            "message": "Registration successful",
            "user": {
                "uid": user.uid,
                "email": user.email,
                "display_name": user.display_name,
                "role": user_data.role
            }
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )

@router.get("/verify")
async def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        decoded_token = auth.verify_id_token(credentials.credentials)
        return {
            "uid": decoded_token["uid"],
            "email": decoded_token.get("email"),
            "role": decoded_token.get("role", "buyer"),
            "is_verified": True
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Invalid token: {str(e)}"
        )

@router.get("/me")
async def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        decoded_token = auth.verify_id_token(credentials.credentials)
        user = auth.get_user(decoded_token["uid"])
        
        return {
            "uid": user.uid,
            "email": user.email,
            "display_name": user.display_name,
            "phone_number": user.phone_number,
            "role": decoded_token.get("role", "buyer"),
            "is_anonymous": decoded_token.get("provider_id") == "anonymous"
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(e)
        )

@router.put("/update-profile")
async def update_profile(
    user_data: UserData,
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        decoded_token = auth.verify_id_token(credentials.credentials)
        user = auth.update_user(
            decoded_token["uid"],
            email=user_data.email,
            display_name=user_data.display_name,
            phone_number=user_data.phone_number
        )
        
        # Update role if provided
        if user_data.role:
            auth.set_custom_user_claims(user.uid, {"role": user_data.role})
        
        return {
            "message": "Profile updated successfully",
            "user": {
                "uid": user.uid,
                "email": user.email,
                "display_name": user.display_name,
                "phone_number": user.phone_number,
                "role": user_data.role
            }
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )
