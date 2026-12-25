# Security Architecture & Threat Model — Project KURAL

## 1. Security Invariants
1. **Server-Side Auth & Org Isolation:** Every protected FastAPI route validates the Supabase JWT signature (`sub`, `aud`, `exp`) and resolves the caller's `users` row (`organization_id`, `role`) on the server. Client-supplied `organization_id` or `user_id` parameters are never trusted for authorization.
2. **Never Use `user_metadata` for Authorization:** Supabase `raw_user_meta_data` is user-editable. Role and organization membership are stored in database tables (`public.users`, `public.roles`) protected by RLS, and if mirrored to JWT claims, only via `app_metadata`.
3. **Database-Enforced RLS:** Every table in `public` has `ENABLE ROW LEVEL SECURITY`. Policies use `TO authenticated` combined with `(SELECT private.current_org_id())` helper functions (kept in a non-exposed `private` schema with `SET search_path = ''` and restricted execution).
4. **No Arbitrary AI Execution:** LLMs output strictly validated Pydantic JSON schemas (`IntentExtractionResult`). Database writes only happen through typed Python repository methods after deterministic `PolicyEngine` validation.
5. **Mandatory Human Confirmation & Safety Blocks:**
   - Sensitive operations (creating/escalating work orders, modifying priorities) enter `awaiting_confirmation` and require an explicit `approvals` decision.
   - Out-of-authority requests (e.g., *"shut down main plant power grid"*, *"bypass safety interlock"*, *"certify machine safe without inspection"*) are deterministically `blocked` by `PolicyEngine` and logged to `audit_logs`.
6. **Immutable Audit Trail:** `audit_logs` permits `INSERT` and org-scoped `SELECT` only; `UPDATE` and `DELETE` are revoked/disallowed for application roles.
7. **Secrets Hygiene:** `SUPABASE_SECRET_KEY` (and legacy `service_role`), `GEMINI_API_KEY`, `SARVAM_API_KEY`, and `DATABASE_URL` live exclusively in backend `.env` (gitignored), never in `NEXT_PUBLIC_*`.
