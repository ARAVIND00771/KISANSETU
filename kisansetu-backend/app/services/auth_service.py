from firebase_admin import auth
from fastapi import HTTPException, status

class AuthService:
    @staticmethod
    async def verify_token(token: str) -> dict:
        try:
            # Verify the Firebase ID token
            decoded_token = auth.verify_id_token(token)
            return {
                "uid": decoded_token["uid"],
                "email": decoded_token.get("email"),
                "is_anonymous": decoded_token.get("provider_id") == "anonymous"
            }
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail=f"Invalid authentication credentials: {str(e)}"
            )
    
    @staticmethod
    async def get_user_by_uid(uid: str) -> dict:
        try:
            user = auth.get_user(uid)
            return {
                "uid": user.uid,
                "email": user.email,
                "display_name": user.display_name,
                "photo_url": user.photo_url,
                "provider_id": user.provider_id,
                "is_anonymous": user.provider_id == "anonymous"
            }
        except auth.UserNotFoundError:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"User not found: {uid}"
            )
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=str(e)
            )