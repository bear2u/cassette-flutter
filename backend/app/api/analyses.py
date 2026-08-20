import os
import uuid
import aiofiles
from fastapi import APIRouter, UploadFile, File, HTTPException, status
from ..config import settings
from ..models import CreateAnalysisResponse, WordAnalysisResponse, JobStatus
from ..job_manager import job_manager

router = APIRouter(prefix="/v1", tags=["Word Analyses"])

@router.post(
    "/word-analyses",
    response_model=CreateAnalysisResponse,
    status_code=status.HTTP_202_ACCEPTED,
)
async def create_word_analysis(audio: UploadFile = File(...)):
    # 1. Validate file extension
    filename = audio.filename or "upload.mp3"
    if not filename.lower().endswith(".mp3"):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Only .mp3 files are supported for word analysis.",
        )

    # 2. Save temporary upload file
    temp_filename = f"upload_{uuid.uuid4().hex}_{filename}"
    temp_file_path = os.path.join(settings.upload_temp_dir, temp_filename)

    total_bytes = 0
    try:
        async with aiofiles.open(temp_file_path, "wb") as out_file:
            while chunk := await audio.read(1024 * 1024):  # 1MB chunks
                total_bytes += len(chunk)
                if total_bytes > settings.max_file_size_bytes:
                    raise HTTPException(
                        status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                        detail="File size exceeds maximum limit of 250MB.",
                    )
                await out_file.write(chunk)
    except Exception as e:
        if os.path.exists(temp_file_path):
            os.remove(temp_file_path)
        if isinstance(e, HTTPException):
            raise e
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to save upload file: {str(e)}",
        )

    # 3. Create and enqueue async job
    job_id = job_manager.create_job()
    job_manager.enqueue_analysis(job_id, temp_file_path)

    return CreateAnalysisResponse(
        jobId=job_id,
        status=JobStatus.QUEUED,
    )

@router.get(
    "/word-analyses/{jobId}",
    response_model=WordAnalysisResponse,
)
async def get_word_analysis(jobId: str):
    job = job_manager.get_job(jobId)
    if not job:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Word analysis job with id '{jobId}' not found.",
        )
    return job
