import os
import tempfile

# Use a throwaway SQLite file and the in-process queue. This has to be set
# before the app is imported.
os.environ["DB_URL"] = f"sqlite:///{tempfile.mkdtemp()}/test.db"
os.environ.pop("REDIS_URL", None)

import pytest
from fastapi.testclient import TestClient

from backend.main import app


@pytest.fixture(scope="module")
def client():
    # The context manager runs the app's startup, which creates the tables
    with TestClient(app) as test_client:
        yield test_client


def test_read_root(client):
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "running"


def test_health_check(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["db"] == "ok"


def test_create_and_list_tasks(client):
    response = client.post("/tasks", json={"payload": "test payload"})
    assert response.status_code == 200
    task_id = response.json()["id"]

    tasks = client.get("/tasks").json()
    assert tasks[0]["id"] == task_id
    assert tasks[0]["payload"] == "test payload"


def test_get_task(client):
    task_id = client.post("/tasks", json={"payload": "test single"}).json()["id"]

    response = client.get(f"/tasks/{task_id}")
    assert response.status_code == 200
    assert response.json()["payload"] == "test single"


def test_missing_task(client):
    assert client.get("/tasks/999999").status_code == 404
