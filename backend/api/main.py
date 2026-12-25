from __future__ import annotations

from fastapi import Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

from backend.config import Settings, get_settings
from backend.database.client import KuralRepository
from backend.security.auth import AuthenticatedUser, get_current_user, get_repository, require_roles


class MeResponse(BaseModel):
    user_id: str
    organization_id: str
    organization_name: str
    department_id: str | None
    email: str
    full_name: str
    role: str
    permissions: list[str]
    preferred_language: str


class ControlOverviewResponse(BaseModel):
    counts: dict[str, int]
    department_completion: list[dict[str, object]]
    pending_approvals: list[dict[str, object]]
    recent_incidents: list[dict[str, object]]


def create_app(settings: Settings | None = None) -> FastAPI:
    cfg = settings or get_settings()
    app = FastAPI(title=cfg.app_name, version="0.2.0")

    app.add_middleware(
        CORSMiddleware,
        allow_origins=cfg.cors_origin_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.get("/health")
    async def health() -> dict[str, str]:
        return {"status": "ok", "service": "kural-backend", "version": "0.2.0"}

    @app.get("/api/v1/me", response_model=MeResponse)
    async def get_me(user: AuthenticatedUser = Depends(get_current_user)) -> MeResponse:
        return MeResponse(
            user_id=user.user_id,
            organization_id=user.organization_id,
            organization_name=user.organization_name,
            department_id=user.department_id,
            email=user.email,
            full_name=user.full_name,
            role=user.role,
            permissions=user.permissions,
            preferred_language=user.preferred_language,
        )

    @app.get("/api/v1/equipment")
    async def list_equipment(
        user: AuthenticatedUser = Depends(get_current_user),
        repo: KuralRepository = Depends(get_repository),
    ) -> dict[str, object]:
        items = await repo.list_equipment(user.organization_id, access_token=user.access_token)
        return {"items": items}

    @app.get("/api/v1/incidents")
    async def list_incidents(
        user: AuthenticatedUser = Depends(get_current_user),
        repo: KuralRepository = Depends(get_repository),
    ) -> dict[str, object]:
        items = await repo.list_incidents(user.organization_id, access_token=user.access_token)
        return {"items": items}

    @app.get("/api/v1/work-orders")
    async def list_work_orders(
        user: AuthenticatedUser = Depends(get_current_user),
        repo: KuralRepository = Depends(get_repository),
    ) -> dict[str, object]:
        items = await repo.list_work_orders(user.organization_id, access_token=user.access_token)
        return {"items": items}

    @app.get("/api/v1/audit-logs")
    async def list_audit_logs(
        limit: int = 50,
        user: AuthenticatedUser = Depends(require_roles("supervisor", "admin")),
        repo: KuralRepository = Depends(get_repository),
    ) -> dict[str, object]:
        bounded_limit = max(1, min(limit, 200))
        items = await repo.list_audit_logs(
            user.organization_id,
            limit=bounded_limit,
            access_token=user.access_token,
        )
        return {"items": items}

    @app.get("/api/v1/control/overview", response_model=ControlOverviewResponse)
    async def control_overview(
        user: AuthenticatedUser = Depends(require_roles("supervisor", "admin")),
        repo: KuralRepository = Depends(get_repository),
    ) -> ControlOverviewResponse:
        work_orders = await repo.list_work_orders(user.organization_id, access_token=user.access_token)
        departments = await repo.list_departments(user.organization_id, access_token=user.access_token)
        approvals = await repo.list_approvals(
            user.organization_id,
            status="pending",
            access_token=user.access_token,
        )
        incidents = await repo.list_incidents(user.organization_id, access_token=user.access_token)

        counts = {"waiting": 0, "working": 0, "stuck": 0, "done": 0}
        for wo in work_orders:
            st = wo.get("status", "waiting")
            if st in counts:
                counts[st] += 1

        dept_stats: list[dict[str, object]] = []
        for dept in departments:
            dept_orders = [wo for wo in work_orders if wo.get("department_id") == dept["id"]]
            total = len(dept_orders)
            done = sum(1 for wo in dept_orders if wo.get("status") == "done")
            pct = int(round((done / total) * 100)) if total else 100
            dept_stats.append({"id": dept["id"], "name": dept["name"], "total": total, "done": done, "completion_pct": pct})

        return ControlOverviewResponse(
            counts=counts,
            department_completion=dept_stats,
            pending_approvals=approvals[:10],
            recent_incidents=incidents[:10],
        )

    return app


app = create_app()
