from fastapi import APIRouter
from ..services.firestore_service import FirestoreService
from ..deps import get_settings
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from ..services.auth_service import AuthService
from pydantic import BaseModel
from typing import Optional

router = APIRouter()

settings = get_settings()

try:
    # Use no-arg constructor; FirestoreService will try to initialize using
    # the environment or provided service-account.json path.
    fs = FirestoreService()
except Exception:
    fs = None

@router.get('/')
def list_listings():
    # If Firestore is configured, return real listings, else example response
    if fs:
        try:
            return {"listings": fs.list_listings()}
        except Exception:
            return {"listings": []}
    return {"listings": []}


class ListingIn(BaseModel):
    title: str
    description: Optional[str] = None
    price: float
    quantity: Optional[float] = None
    image_url: Optional[str] = None


security = HTTPBearer()


@router.post('/')
async def create_listing(
    payload: ListingIn,
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        # verify token
        decoded = AuthService.verify_token(credentials.credentials)
        data = payload.model_dump()
        data['owner_uid'] = (await decoded).get('uid') if hasattr(decoded, '__await__') else decoded.get('uid')
        if not fs:
            raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail='Firestore not configured')

        listing_id = fs.create_listing(data)
        if not listing_id:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail='Failed to create listing')
        return {"id": listing_id}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=str(e))


@router.put('/{listing_id}')
async def update_listing(
    listing_id: str,
    payload: ListingIn,
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        decoded = AuthService.verify_token(credentials.credentials)
        if not fs:
            raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail='Firestore not configured')

        success = fs.update_listing(listing_id, payload.model_dump())
        if not success:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail='Failed to update listing')
        return {"id": listing_id}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=str(e))


@router.delete('/{listing_id}')
async def delete_listing(listing_id: str, credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        decoded = AuthService.verify_token(credentials.credentials)
        if not fs:
            raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail='Firestore not configured')

        success = fs.delete_listing(listing_id)
        if not success:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail='Failed to delete listing')
        return {"deleted": True}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=str(e))
