from __future__ import annotations

from abc import ABC, abstractmethod
from pydantic import BaseModel, Field


class ExtractedIncidentDraft(BaseModel):
    intent: str
    equipment_code: str | None = None
    equipment_name: str | None = None
    issue_summary: str
    department: str = "Maintenance"
    priority: str = "needs_review"
    temperature_c: float | None = None
    needs_confirmation: bool = True
    missing_fields: list[str] = Field(default_factory=list)


class LLMProvider(ABC):
    """Provider-independent structured reasoning contract."""

    @abstractmethod
    async def extract_incident(self, normalized_text: str, context: dict) -> ExtractedIncidentDraft:
        raise NotImplementedError
