from __future__ import annotations

from abc import ABC, abstractmethod
from pydantic import BaseModel


class KnowledgeCitation(BaseModel):
    document_id: str
    document_title: str
    section_title: str
    page_ref: str
    excerpt: str
    similarity: float | None = None


class KnowledgeRetriever(ABC):
    """Grounded SOP retrieval contract with mandatory citations."""

    @abstractmethod
    async def search(self, organization_id: str, query: str, equipment_code: str | None = None, limit: int = 3) -> list[KnowledgeCitation]:
        raise NotImplementedError
