import os
import pytest
from backend.app.stt_service import stt_service

def test_real_audio_transcription():
    sample_mp3 = "assets/demo/travel_english.mp3"
    if not os.path.exists(sample_mp3):
        pytest.skip("Sample MP3 not found")

    transcript, words, duration_ms = stt_service.transcribe_words(sample_mp3)
    assert len(transcript) > 0
    assert len(words) > 0
    assert duration_ms > 0
    # Verify word structure
    first_word = words[0]
    assert first_word.index == 0
    assert len(first_word.text) > 0
    assert first_word.startMs >= 0
    assert first_word.endMs >= first_word.startMs
