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
    fs = FirestoreService()
except Exception:
    fs = None

@router.get('/')
def list_orders():
    # If Firestore is configured, return real orders, else example response
    if fs:
        try:
            return {"orders": fs.list_orders()}
        except Exception:
            return {"orders": []}
    return {"orders": []}


class OrderIn(BaseModel):
    listing_id: str
    quantity: float
    total_price: float
    buyer_name: Optional[str] = None
    contact: Optional[str] = None


security = HTTPBearer()


@router.post('/')
async def create_order(
    payload: OrderIn,
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        decoded = AuthService.verify_token(credentials.credentials)
        data = payload.model_dump()
        data['buyer_uid'] = (await decoded).get('uid') if hasattr(decoded, '__await__') else decoded.get('uid')
        if not fs:
            raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail='Firestore not configured')

        order_id = fs.create_order(data)
        if not order_id:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail='Failed to create order')
        return {"id": order_id}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=str(e))


@router.put('/{order_id}')
async def update_order(
    order_id: str,
    payload: OrderIn,
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        decoded = AuthService.verify_token(credentials.credentials)
        if not fs:
            raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail='Firestore not configured')

        success = fs.update_order(order_id, payload.model_dump())
        if not success:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail='Failed to update order')
        return {"id": order_id}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=str(e))


@router.delete('/{order_id}')
async def delete_order(order_id: str, credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        decoded = AuthService.verify_token(credentials.credentials)
        if not fs:
            raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail='Firestore not configured')

        success = fs.delete_order(order_id)
        if not success:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail='Failed to delete order')
        return {"deleted": True}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=str(e))
