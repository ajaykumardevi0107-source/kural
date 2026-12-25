from __future__ import annotations

from abc import ABC, abstractmethod
from pydantic import BaseModel


class TranscriptionResult(BaseModel):
    transcript: str
    language_detected: str
    confidence: float | None = None
    provider: str


class SpeechSynthesisResult(BaseModel):
    audio_bytes: bytes
    mime_type: str
    provider: str


class SpeechToTextProvider(ABC):
    """Provider-independent ASR contract (Sarvam, Gemini, Whisper, BHASHINI, Mock)."""

    @abstractmethod
    async def transcribe(self, audio_bytes: bytes, mime_type: str, language_hint: str = "ta-en") -> TranscriptionResult:
        raise NotImplementedError


class TextToSpeechProvider(ABC):
    """Provider-independent TTS contract (Gemini 3.8 TTS, Sarvam Bulbul, Mock)."""

    @abstractmethod
    async def synthesize(self, text: str, language: str = "ta-en") -> SpeechSynthesisResult:
        raise NotImplementedError
