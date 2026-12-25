from __future__ import annotations

from typing import Any
from uuid import uuid4

from backend.database.client import KuralRepository


async def record_audit_event(
    repo: KuralRepository,
    *,
    organization_id: str,
    actor_id: str | None,
    actor_type: str,
    event_type: str,
    entity_type: str,
    entity_id: str,
    before_json: dict[str, Any] | None = None,
    after_json: dict[str, Any] | None = None,
    correlation_id: str | None = None,
    access_token: str | None = None,
) -> dict[str, Any]:
    """Append an immutable audit log record scoped to the caller's organization."""
    entry = {
        "organization_id": organization_id,
        "actor_id": actor_id,
        "actor_type": actor_type,
        "event_type": event_type,
        "entity_type": entity_type,
        "entity_id": entity_id,
        "before_json": before_json,
        "after_json": after_json,
        "correlation_id": correlation_id or str(uuid4()),
    }
    return await repo.append_audit_log(entry, access_token=access_token)
