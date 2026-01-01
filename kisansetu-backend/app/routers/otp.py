from fastapi import APIRouter, HTTPException
from twilio.rest import Client
import random
import os
from typing import Dict

router = APIRouter(prefix="/api/v1/otp", tags=["otp"])

# Twilio config
account_sid = os.getenv("TWILIO_SID")
auth_token = os.getenv("TWILIO_AUTH_TOKEN")
twilio_phone = os.getenv("TWILIO_PHONE_NUMBER")
client = Client(account_sid, auth_token)

otp_storage: Dict[str, str] = {}  # use Redis or Firestore in production

@router.post("/send")
async def send_otp(phone: str):
    # Validate phone number
    if not phone or not phone.strip():
        raise HTTPException(status_code=400, detail="Phone number is required")
    
    # Generate OTP
    otp = str(random.randint(100000, 999999))
    otp_storage[phone] = otp
    
    try:
        message_body = f"Dear farmer, your KisanSetu verification code is {otp}. Do not share it with anyone."
        message = client.messages.create(
            body=message_body,
            from_=twilio_phone,
            to=phone
        )
        return {"message": "OTP sent successfully", "message_sid": message.sid}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/verify")
async def verify_otp(phone: str, otp: str):
    if not phone or not otp:
        raise HTTPException(status_code=400, detail="Phone and OTP are required")
    
    stored_otp = otp_storage.get(phone)
    if not stored_otp:
        raise HTTPException(status_code=400, detail="No OTP found for this phone number")
    
    if stored_otp == otp:
        del otp_storage[phone]
        return {"status": "verified"}
    
    raise HTTPException(status_code=400, detail="Invalid OTP")