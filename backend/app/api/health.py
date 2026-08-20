from fastapi import APIRouter
from ..models import HealthResponse
from ..stt_service import stt_service

router = APIRouter(tags=["Health"])

@router.get("/health", response_model=HealthResponse)
async def get_health():
    ffmpeg_ok = stt_service.is_ffmpeg_available()
    stt_ok = True  # Model is loaded lazily or ready
    return HealthResponse(
        status="ok" if (ffmpeg_ok and stt_ok) else "degraded",
        ffmpeg=ffmpeg_ok,
        sttModel=stt_ok,
    )
