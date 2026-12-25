from __future__ import annotations

from typing import Any, Protocol
import httpx

from backend.config import Settings


class KuralRepository(Protocol):
    """Persistence boundary ensuring every query is scoped to an organization."""

    async def get_user_by_auth_id(self, auth_user_id: str, email: str | None = None, access_token: str | None = None) -> dict[str, Any] | None: ...
    async def list_equipment(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]: ...
    async def list_incidents(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]: ...
    async def list_work_orders(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]: ...
    async def list_audit_logs(self, organization_id: str, limit: int = 50, access_token: str | None = None) -> list[dict[str, Any]]: ...
    async def list_departments(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]: ...
    async def list_approvals(self, organization_id: str, status: str | None = None, access_token: str | None = None) -> list[dict[str, Any]]: ...
    async def append_audit_log(self, entry: dict[str, Any], access_token: str | None = None) -> dict[str, Any]: ...


class SupabaseRestRepository:
    """Supabase PostgREST repository forwarding the caller's JWT so RLS applies."""

    def __init__(self, settings: Settings) -> None:
        self._base_url = settings.supabase_url.rstrip("/")
        self._api_key = settings.supabase_publishable_key
        self._secret_key = settings.supabase_secret_key

    def _headers(self, access_token: str | None = None, prefer: str | None = None) -> dict[str, str]:
        bearer = access_token or self._secret_key
        key = self._secret_key if (not access_token and self._secret_key) else self._api_key
        headers = {
            "apikey": key,
            "Authorization": f"Bearer {bearer}",
            "Content-Type": "application/json",
        }
        if prefer:
            headers["Prefer"] = prefer
        return headers

    async def _get(self, path: str, params: dict[str, str], access_token: str | None = None) -> list[dict[str, Any]]:
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.get(
                f"{self._base_url}/rest/v1/{path}",
                params=params,
                headers=self._headers(access_token),
            )
            resp.raise_for_status()
            return resp.json()

    async def get_user_by_auth_id(
        self,
        auth_user_id: str,
        email: str | None = None,
        access_token: str | None = None,
    ) -> dict[str, Any] | None:
        rows = await self._get(
            "users",
            {
                "select": "id,auth_user_id,organization_id,department_id,email,full_name,preferred_language,is_active,roles(name,permissions_json),organizations(id,name,slug)",
                "or": f"(auth_user_id.eq.{auth_user_id},id.eq.{auth_user_id})",
                "limit": "1",
            },
            access_token=access_token,
        )
        if rows:
            return rows[0]
        if email:
            rows = await self._get(
                "users",
                {
                    "select": "id,auth_user_id,organization_id,department_id,email,full_name,preferred_language,is_active,roles(name,permissions_json),organizations(id,name,slug)",
                    "email": f"eq.{email}",
                    "limit": "1",
                },
                access_token=access_token,
            )
            if rows:
                return rows[0]
        return None

    async def list_equipment(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]:
        return await self._get(
            "equipment",
            {
                "select": "id,organization_id,department_id,code,name,location,status,metadata_json,created_at",
                "organization_id": f"eq.{organization_id}",
                "order": "code.asc",
            },
            access_token=access_token,
        )

    async def list_departments(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]:
        return await self._get(
            "departments",
            {
                "select": "id,organization_id,name,code",
                "organization_id": f"eq.{organization_id}",
                "order": "name.asc",
            },
            access_token=access_token,
        )

    async def list_incidents(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]:
        return await self._get(
            "incidents",
            {
                "select": "id,organization_id,equipment_id,department_id,reported_by,title,description,severity,status,extracted_fields_json,reality_check_json,created_at",
                "organization_id": f"eq.{organization_id}",
                "order": "created_at.desc",
            },
            access_token=access_token,
        )

    async def list_work_orders(self, organization_id: str, access_token: str | None = None) -> list[dict[str, Any]]:
        return await self._get(
            "work_orders",
            {
                "select": "id,organization_id,incident_id,equipment_id,department_id,created_by,assigned_to,title,description,priority,status,sop_citations_json,created_at",
                "organization_id": f"eq.{organization_id}",
                "order": "created_at.desc",
            },
            access_token=access_token,
        )

    async def list_approvals(
        self,
        organization_id: str,
        status: str | None = None,
        access_token: str | None = None,
    ) -> list[dict[str, Any]]:
        params = {
            "select": "id,organization_id,entity_type,entity_id,requested_by,approver_id,approval_stage,status,decision_note,decided_at,created_at",
            "organization_id": f"eq.{organization_id}",
            "order": "created_at.desc",
        }
        if status:
            params["status"] = f"eq.{status}"
        return await self._get("approvals", params, access_token=access_token)

    async def list_audit_logs(
        self,
        organization_id: str,
        limit: int = 50,
        access_token: str | None = None,
    ) -> list[dict[str, Any]]:
        return await self._get(
            "audit_logs",
            {
                "select": "id,organization_id,actor_id,actor_type,event_type,entity_type,entity_id,before_json,after_json,correlation_id,created_at",
                "organization_id": f"eq.{organization_id}",
                "order": "created_at.desc",
                "limit": str(limit),
            },
            access_token=access_token,
        )

    async def append_audit_log(self, entry: dict[str, Any], access_token: str | None = None) -> dict[str, Any]:
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.post(
                f"{self._base_url}/rest/v1/audit_logs",
                json=entry,
                headers=self._headers(access_token, prefer="return=representation"),
            )
            resp.raise_for_status()
            data = resp.json()
            return data[0] if isinstance(data, list) and data else data
