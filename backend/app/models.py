from enum import Enum
from typing import List, Optional
from pydantic import BaseModel, Field

class JobStatus(str, Enum):
    QUEUED = "queued"
    PROCESSING = "processing"
    COMPLETED = "completed"
    FAILED = "failed"

class WordItem(BaseModel):
    index: int
    text: str
    startMs: int
    endMs: int

class WordAnalysisResponse(BaseModel):
    jobId: str
    status: JobStatus
    language: Optional[str] = "en"
    durationMs: Optional[int] = 0
    transcript: Optional[str] = ""
    words: List[WordItem] = Field(default_factory=list)
    error: Optional[str] = None

class CreateAnalysisResponse(BaseModel):
    jobId: str
    status: JobStatus

class HealthResponse(BaseModel):
    status: str
    ffmpeg: bool
    sttModel: bool
