import pytest
from fastapi.testclient import TestClient
from app.main import app


@pytest.fixture()
def client():
    return TestClient(app)


def test_health(client):
    r = client.get('/health')
    assert r.status_code == 200
    assert r.json().get('status') == 'ok'


def test_get_listings_public(client):
    r = client.get('/api/v1/listings/')
    assert r.status_code in (200, 307, 308)


def test_get_orders_public(client):
    r = client.get('/api/v1/orders/')
    assert r.status_code in (200, 307, 308)


def test_protected_listing_requires_auth(client):
    r = client.post('/api/v1/listings/', json={"title": "x", "price": 1.0})
    # Should be unauthorized (401) or forbidden (403) because no Authorization header provided
    assert r.status_code in (401, 403)


def test_protected_order_requires_auth(client):
    r = client.post('/api/v1/orders/', json={"listing_id": "x", "quantity": 1, "total_price": 10.0})
    assert r.status_code in (401, 403)
