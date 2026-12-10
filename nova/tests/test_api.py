from fastapi.testclient import TestClient
from app.main import app

c = TestClient(app)
H = {"x-api-key": "change-me", "x-user-id": "t1"}

def test_health():
    assert c.get("/health").json() == {"ok": True}

def test_auth():
    assert c.get("/credits").status_code == 422 or c.get("/credits", headers={"x-api-key": "x"}).status_code == 401

def test_credits():
    assert c.get("/credits", headers=H).json()["balance"] == 50

def test_bad_grade():
    r = c.post("/edu/ask", headers=H, json={"grade": "zzz", "subject": "math", "messages": [{"role": "user", "content": "hi"}]})
    assert r.status_code == 400
