import os
import subprocess
import shutil
from typing import List, Tuple, Optional
from faster_whisper import WhisperModel
from .config import settings
from .models import WordItem

class STTService:
    def __init__(self):
        self._model: Optional[WhisperModel] = None

    def is_ffmpeg_available(self) -> bool:
        return shutil.which("ffmpeg") is not None

    def is_model_ready(self) -> bool:
        try:
            self._ensure_model()
            return self._model is not None
        except Exception:
            return False

    def _ensure_model(self):
        if self._model is None:
            self._model = WhisperModel(
                model_size_or_path=settings.model_size,
                device=settings.device,
                compute_type=settings.compute_type,
            )

    def validate_audio_file(self, file_path: str) -> Tuple[bool, int]:
        """Validate if the audio file can be decoded by ffmpeg and get its duration in ms."""
        if not self.is_ffmpeg_available():
            raise RuntimeError("FFmpeg is not installed on the system.")

        cmd = [
            "ffprobe",
            "-v", "error",
            "-show_entries", "format=duration",
            "-of", "default=noprint_wrappers=1:nokey=1",
            file_path,
        ]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            return False, 0
        try:
            dur_sec = float(res.stdout.strip())
            return True, int(dur_sec * 1000)
        except Exception:
            return False, 0

    def transcribe_words(self, file_path: str) -> Tuple[str, List[WordItem], int]:
        """Run STT with word_timestamps=True and return full transcript, list of words, durationMs."""
        valid, duration_ms = self.validate_audio_file(file_path)
        if not valid:
            raise ValueError("Invalid or corrupted audio file; FFmpeg cannot decode.")

        self._ensure_model()
        segments, info = self._model.transcribe(
            file_path,
            language="en",
            word_timestamps=True,
            vad_filter=True,
        )

        words_list: List[WordItem] = []
        transcript_parts: List[str] = []
        word_index = 0

        for segment in segments:
            transcript_parts.append(segment.text.strip())
            if segment.words:
                for w in segment.words:
                    clean_text = w.word.strip()
                    if clean_text:
                        start_ms = max(0, int(w.start * 1000))
                        end_ms = max(start_ms, int(w.end * 1000))
                        words_list.append(
                            WordItem(
                                index=word_index,
                                text=clean_text,
                                startMs=start_ms,
                                endMs=end_ms,
                            )
                        )
                        word_index += 1

        full_transcript = " ".join(transcript_parts)
        actual_duration_ms = duration_ms if duration_ms > 0 else int(info.duration * 1000)
        return full_transcript, words_list, actual_duration_ms

stt_service = STTService()
