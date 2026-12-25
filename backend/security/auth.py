from __future__ import annotations

from dataclasses import dataclass
from typing import Any
import httpx
import jwt
from jwt import PyJWKClient
from fastapi import Depends, HTTPException, Request, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from backend.config import Settings, get_settings
from backend.database.client import KuralRepository, SupabaseRestRepository


bearer_scheme = HTTPBearer(auto_error=False)


@dataclass(frozen=True)
class AuthenticatedUser:
    user_id: str
    auth_user_id: str
    organization_id: str
    organization_name: str
    department_id: str | None
    email: str
    full_name: str
    role: str
    permissions: list[str]
    preferred_language: str
    access_token: str


_jwks_clients: dict[str, PyJWKClient] = {}


def _get_jwks_client(supabase_url: str) -> PyJWKClient:
    base = supabase_url.rstrip("/")
    if base not in _jwks_clients:
        _jwks_clients[base] = PyJWKClient(f"{base}/auth/v1/.well-known/jwks.json")
    return _jwks_clients[base]


async def verify_supabase_token(token: str, settings: Settings) -> dict[str, Any]:
    """Verify Supabase JWT via JWKS; falls back to Supabase Auth /user check if needed."""
    if not settings.supabase_url:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Supabase authentication is not configured",
        )

    try:
        jwks_client = _get_jwks_client(settings.supabase_url)
        signing_key = jwks_client.get_signing_key_from_jwt(token)
        claims = jwt.decode(
            token,
            signing_key.key,
            algorithms=["ES256", "RS256"],
            audience=settings.supabase_jwt_audience,
        )
        return claims
    except jwt.PyJWTError:
        # Fallback for HS256/session-revocation verification via Supabase Auth endpoint
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.get(
                f"{settings.supabase_url.rstrip('/')}/auth/v1/user",
                headers={
                    "apikey": settings.supabase_publishable_key,
                    "Authorization": f"Bearer {token}",
                },
            )
        if resp.status_code != 200:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid or expired authentication token",
            )
        user_data = resp.json()
        return {"sub": user_data["id"], "email": user_data.get("email")}


def get_repository(
    request: Request,
    settings: Settings = Depends(get_settings),
) -> KuralRepository:
    override = getattr(request.app.state, "repository_override", None)
    if override is not None:
        return override
    if not settings.supabase_url or not settings.supabase_publishable_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Database repository is not configured",
        )
    return SupabaseRestRepository(settings)


async def get_current_user(
    request: Request,
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    settings: Settings = Depends(get_settings),
    repo: KuralRepository = Depends(get_repository),
) -> AuthenticatedUser:
    if credentials is None or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing bearer token",
        )

    token = credentials.credentials
    verifier_override = getattr(request.app.state, "token_verifier_override", None)
    if verifier_override is not None:
        claims = await verifier_override(token)
    else:
        claims = await verify_supabase_token(token, settings)

    auth_user_id = claims.get("sub")
    if not auth_user_id:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Token missing subject")

    user_row = await repo.get_user_by_auth_id(
        auth_user_id=auth_user_id,
        email=claims.get("email"),
        access_token=token,
    )
    if not user_row or not user_row.get("is_active", False):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="User is not provisioned or inactive in any organization",
        )

    role_obj = user_row.get("roles") or {}
    org_obj = user_row.get("organizations") or {}
    return AuthenticatedUser(
        user_id=user_row["id"],
        auth_user_id=auth_user_id,
        organization_id=user_row["organization_id"],
        organization_name=org_obj.get("name", "Organization"),
        department_id=user_row.get("department_id"),
        email=user_row["email"],
        full_name=user_row["full_name"],
        role=role_obj.get("name", "worker"),
        permissions=list(role_obj.get("permissions_json") or []),
        preferred_language=user_row.get("preferred_language", "ta-en"),
        access_token=token,
    )


def require_roles(*allowed_roles: str):
    """Server-side RBAC guard; never relies on client claims or user_metadata."""

    async def _dependency(user: AuthenticatedUser = Depends(get_current_user)) -> AuthenticatedUser:
        if user.role not in allowed_roles and user.role != "admin":
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Role '{user.role}' is not authorized for this operation",
            )
        return user

    return _dependency
