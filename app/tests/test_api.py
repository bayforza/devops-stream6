"""Birim testler: veritabanı ve Redis olmadan (bellek deposu ile) çalışır."""
from fastapi.testclient import TestClient

from gorev_api.main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


def test_ready_without_dependencies():
    r = client.get("/ready")
    assert r.status_code == 200
    assert r.json()["status"] == "ready"


def test_create_list_update_delete():
    created = client.post("/todos", json={"title": "Dockerfile yaz"})
    assert created.status_code == 201
    todo_id = created.json()["id"]

    assert any(t["id"] == todo_id for t in client.get("/todos").json())

    done = client.patch(f"/todos/{todo_id}", json={"done": True})
    assert done.json()["done"] is True

    assert client.delete(f"/todos/{todo_id}").status_code == 204
    assert client.get(f"/todos/{todo_id}").status_code == 404


def test_validation_rejects_empty_title():
    assert client.post("/todos", json={"title": ""}).status_code == 422


def test_metrics_exposed():
    client.get("/todos")
    body = client.get("/metrics").text
    assert "http_requests_total" in body
