from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .routers import auth, listings, orders, otp

app = FastAPI(title="KisanSetu Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router, prefix="/api/v1/auth", tags=["auth"])
app.include_router(listings.router, prefix="/api/v1/listings", tags=["listings"])
app.include_router(orders.router, prefix="/api/v1/orders", tags=["orders"])
app.include_router(otp.router)


@app.get("/")
def root():
    return {"message": "KisanSetu Backend Running", "version": "1.0.0"}


@app.get("/health")
def health():
    return {"status": "ok"}
