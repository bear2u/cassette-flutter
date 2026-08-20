import os
from pydantic import BaseModel

class Settings(BaseModel):
    app_name: str = "English Cassette STT Word Analysis Backend"
    version: str = "1.0.0"
    model_size: str = os.getenv("WHISPER_MODEL_SIZE", "small.en")
    device: str = os.getenv("WHISPER_DEVICE", "cpu")
    compute_type: str = os.getenv("WHISPER_COMPUTE_TYPE", "int8")
    max_file_size_bytes: int = 250 * 1024 * 1024  # 250 MB
    upload_temp_dir: str = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "temp_uploads")

settings = Settings()
os.makedirs(settings.upload_temp_dir, exist_ok=True)
