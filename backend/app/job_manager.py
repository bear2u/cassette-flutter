import os
import uuid
import threading
import logging
from concurrent.futures import ThreadPoolExecutor
from typing import Dict, Optional
from .models import JobStatus, WordAnalysisResponse
from .stt_service import stt_service

logger = logging.getLogger(__name__)

class JobManager:
    def __init__(self, max_workers: int = 2):
        self._jobs: Dict[str, WordAnalysisResponse] = {}
        self._lock = threading.Lock()
        self._executor = ThreadPoolExecutor(max_workers=max_workers)

    def create_job(self) -> str:
        job_id = str(uuid.uuid4())
        with self._lock:
            self._jobs[job_id] = WordAnalysisResponse(
                jobId=job_id,
                status=JobStatus.QUEUED,
            )
        return job_id

    def get_job(self, job_id: str) -> Optional[WordAnalysisResponse]:
        with self._lock:
            return self._jobs.get(job_id)

    def update_job(self, job: WordAnalysisResponse):
        with self._lock:
            self._jobs[job.jobId] = job

    def enqueue_analysis(self, job_id: str, temp_file_path: str):
        self._executor.submit(self._process_analysis, job_id, temp_file_path)

    def _process_analysis(self, job_id: str, temp_file_path: str):
        try:
            with self._lock:
                if job_id not in self._jobs:
                    return
                self._jobs[job_id].status = JobStatus.PROCESSING

            logger.info(f"Starting STT analysis for job {job_id} on {temp_file_path}")
            transcript, words, duration_ms = stt_service.transcribe_words(temp_file_path)

            with self._lock:
                self._jobs[job_id] = WordAnalysisResponse(
                    jobId=job_id,
                    status=JobStatus.COMPLETED,
                    language="en",
                    durationMs=duration_ms,
                    transcript=transcript,
                    words=words,
                )
            logger.info(f"Job {job_id} completed successfully with {len(words)} words.")
        except Exception as e:
            logger.exception(f"Job {job_id} failed: {e}")
            with self._lock:
                self._jobs[job_id] = WordAnalysisResponse(
                    jobId=job_id,
                    status=JobStatus.FAILED,
                    error=str(e),
                )
        finally:
            # Policy requirement from backend-plan.mdfh: Clean up temporary uploaded file immediately
            if os.path.exists(temp_file_path):
                try:
                    os.remove(temp_file_path)
                    logger.info(f"Cleaned up temp file: {temp_file_path}")
                except Exception as cleanup_err:
                    logger.warning(f"Failed to cleanup temp file {temp_file_path}: {cleanup_err}")

job_manager = JobManager()
