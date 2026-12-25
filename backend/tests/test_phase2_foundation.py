from __future__ import annotations

from typing import Any
from fastapi.testclient import TestClient

from backend.api.main import create_app
from backend.config import Settings


class FakeRepository:
    def __init__(self) -> None:
        self.audit_entries: list[dict[str, Any]] = []
        self.users = {
            "auth-worker-1": {
                "id": "u-worker-1",
                "auth_user_id": "auth-worker-1",
                "organization_id": "org-1",
                "department_id": "dept-maint",
                "email": "karthik@org1.demo",
                "full_name": "Karthik Rajan",
                "preferred_language": "ta-en",
                "is_active": True,
                "roles": {"name": "worker", "permissions_json": ["voice:report"]},
                "organizations": {"id": "org-1", "name": "Org One"},
            },
            "auth-sup-1": {
                "id": "u-sup-1",
                "auth_user_id": "auth-sup-1",
                "organization_id": "org-1",
                "department_id": "dept-maint",
                "email": "meenakshi@org1.demo",
                "full_name": "Meenakshi Sundaram",
                "preferred_language": "ta-en",
                "is_active": True,
                "roles": {"name": "supervisor", "permissions_json": ["control:view", "audit:read"]},
                "organizations": {"id": "org-1", "name": "Org One"},
            },
        }
        self.equipment = [
            {"id": "eq-1", "organization_id": "org-1", "code": "MCH-04", "name": "Machine 04"},
            {"id": "eq-2", "organization_id": "org-2", "code": "MCH-99", "name": "Other Org Machine"},
        ]
        self.work_orders = [
            {"id": "wo-1", "organization_id": "org-1", "department_id": "dept-maint", "status": "working"},
            {"id": "wo-2", "organization_id": "org-2", "department_id": "dept-other", "status": "stuck"},
        ]
        self.departments = [
            {"id": "dept-maint", "organization_id": "org-1", "name": "Maintenance", "code": "MAINT"},
        ]

    async def get_user_by_auth_id(self, auth_user_id: str, email: str | None = None, access_token: str | None = None):
        return self.users.get(auth_user_id)

    async def list_equipment(self, organization_id: str, access_token: str | None = None):
        return [item for item in self.equipment if item["organization_id"] == organization_id]

    async def list_departments(self, organization_id: str, access_token: str | None = None):
        return [item for item in self.departments if item["organization_id"] == organization_id]

    async def list_incidents(self, organization_id: str, access_token: str | None = None):
        return []

    async def list_work_orders(self, organization_id: str, access_token: str | None = None):
        return [item for item in self.work_orders if item["organization_id"] == organization_id]

    async def list_approvals(self, organization_id: str, status: str | None = None, access_token: str | None = None):
        return []

    async def list_audit_logs(self, organization_id: str, limit: int = 50, access_token: str | None = None):
        return [item for item in self.audit_entries if item["organization_id"] == organization_id][:limit]

    async def append_audit_log(self, entry: dict[str, Any], access_token: str | None = None):
        self.audit_entries.append(entry)
        return entry


def _build_test_client() -> TestClient:
    app = create_app(Settings(app_env="test"))
    app.state.repository_override = FakeRepository()

    async def fake_verifier(token: str) -> dict[str, Any]:
        if token == "worker-token":
            return {"sub": "auth-worker-1"}
        if token == "sup-token":
            return {"sub": "auth-sup-1"}
        return {"sub": "unknown-user"}

    app.state.token_verifier_override = fake_verifier
    return TestClient(app)


def test_health_endpoint() -> None:
    client = _build_test_client()
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"


def test_requires_bearer_token() -> None:
    client = _build_test_client()
    resp = client.get("/api/v1/me")
    assert resp.status_code == 401


def test_rejects_unprovisioned_user() -> None:
    client = _build_test_client()
    resp = client.get("/api/v1/me", headers={"Authorization": "Bearer unknown-token"})
    assert resp.status_code == 403


def test_equipment_is_org_scoped() -> None:
    client = _build_test_client()
    resp = client.get("/api/v1/equipment", headers={"Authorization": "Bearer worker-token"})
    assert resp.status_code == 200
    codes = [item["code"] for item in resp.json()["items"]]
    assert codes == ["MCH-04"]


def test_worker_cannot_access_supervisor_control_or_audit() -> None:
    client = _build_test_client()
    headers = {"Authorization": "Bearer worker-token"}
    assert client.get("/api/v1/control/overview", headers=headers).status_code == 403
    assert client.get("/api/v1/audit-logs", headers=headers).status_code == 403


def test_supervisor_can_access_control_overview() -> None:
    client = _build_test_client()
    headers = {"Authorization": "Bearer sup-token"}
    resp = client.get("/api/v1/control/overview", headers=headers)
    assert resp.status_code == 200
    body = resp.json()
    assert body["counts"]["working"] == 1
    assert body["counts"]["stuck"] == 0
