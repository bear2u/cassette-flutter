import io
import pytest
from fastapi.testclient import TestClient
from backend.app.main import app
from backend.app.models import JobStatus, WordItem
from backend.app.job_manager import job_manager

client = TestClient(app)

def test_health_endpoint():
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] in ["ok", "degraded"]
    assert "ffmpeg" in data
    assert "sttModel" in data

def test_upload_invalid_extension():
    # Only .mp3 is allowed
    fake_file = io.BytesIO(b"fake text content")
    response = client.post(
        "/v1/word-analyses",
        files={"audio": ("sample.wav", fake_file, "audio/wav")},
    )
    assert response.status_code == 400
    assert "Only .mp3 files are supported" in response.json()["detail"]

def test_get_nonexistent_job():
    response = client.get("/v1/word-analyses/non-existent-job-id")
    assert response.status_code == 404

def test_job_flow_with_mock():
    job_id = job_manager.create_job()
    job = job_manager.get_job(job_id)
    assert job is not None
    assert job.status == JobStatus.QUEUED

    # Update job to completed
    job.status = JobStatus.COMPLETED
    job.transcript = "I would like to order a coffee."
    job.durationMs = 3000
    job.words = [
        WordItem(index=0, text="I", startMs=200, endMs=400),
        WordItem(index=1, text="would", startMs=450, endMs=700),
        WordItem(index=2, text="like", startMs=750, endMs=1000),
    ]
    job_manager.update_job(job)

    response = client.get(f"/v1/word-analyses/{job_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "completed"
    assert len(data["words"]) == 3
    assert data["words"][0]["text"] == "I"
    assert data["words"][0]["startMs"] == 200
