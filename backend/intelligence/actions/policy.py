from __future__ import annotations

from enum import Enum
from pydantic import BaseModel


class PolicyDecision(str, Enum):
    ALLOWED = "allowed"
    REQUIRES_CONFIRMATION = "requires_confirmation"
    BLOCKED = "blocked"


class PolicyCheckResult(BaseModel):
    decision: PolicyDecision
    reason: str


RESTRICTED_ACTION_KEYWORDS = (
    "power_shutdown",
    "shutdown main",
    "bypass loto",
    "bypass safety",
    "certify safe",
    "delete audit",
)


def evaluate_action_policy(action_type: str, role: str, summary_text: str = "") -> PolicyCheckResult:
    """Deterministic safety & RBAC policy validation before any DB write."""
    lowered = f"{action_type} {summary_text}".lower()
    if any(term in lowered for term in RESTRICTED_ACTION_KEYWORDS):
        return PolicyCheckResult(
            decision=PolicyDecision.BLOCKED,
            reason="Action violates safety/LOTO authority boundary and cannot be executed by AI.",
        )
    if action_type in {"create_incident_and_work_order", "escalate_incident"}:
        return PolicyCheckResult(
            decision=PolicyDecision.REQUIRES_CONFIRMATION,
            reason="State-changing work order creation requires explicit worker confirmation.",
        )
    if action_type == "approve_work_order" and role not in {"supervisor", "admin"}:
        return PolicyCheckResult(
            decision=PolicyDecision.BLOCKED,
            reason="Only supervisors or admins can approve work orders.",
        )
    return PolicyCheckResult(decision=PolicyDecision.ALLOWED, reason="Permitted read/guidance action.")
