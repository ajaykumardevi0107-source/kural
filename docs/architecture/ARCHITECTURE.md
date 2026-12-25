# System Architecture & API Contracts — Project KURAL

## 1. Architectural Style
KURAL is implemented as a **Modular Monolith** (`backend/`) paired with two focused Next.js 15 frontend applications (`apps/worker`, `apps/control`) sharing design tokens and TypeScript contracts (`packages/ui`, `packages/types`, `packages/config`), backed by **Supabase (PostgreSQL 17 + `pgvector` + Supabase Auth + Storage)**.

## 2. Core Intelligence Pipeline
```text
Voice / Text + Optional Photo Evidence
  └─> Speech Engine (ASRProvider: Sarvam | Gemini Audio | Whisper | BHASHINI | Mock)
  └─> Language Engine (Tamil + Tanglish + English normalization)
  └─> Context Engine (Authenticated user, org, dept, equipment, active work orders)
  └─> Intent & Extraction Engine (LLMProvider -> strict Pydantic schema)
  └─> Knowledge Engine (pgvector SOP similarity search + mandatory section/page citations)
  └─> Reality Check & Policy Engine (Deterministic field validation, RBAC, safety blocks)
  └─> Human Confirmation Gate (approvals row: worker_confirm -> supervisor_approve)
  └─> Workflow Action Executor (Typed DB mutations only; zero raw LLM SQL)
  └─> Audit Logger (Append-only correlation-linked audit_logs)
  └─> Voice Response (TTSProvider: Gemini 3.8 Flash TTS | Sarvam Bulbul | Browser | Mock)
```

## 3. Database Architecture (15 Core Tables + Evidence Attachments)
All business tables enforce `organization_id UUID NOT NULL REFERENCES organizations(id)` and PostgreSQL Row-Level Security (RLS).
1. `organizations` — Tenant company metadata & settings.
2. `roles` — Org-scoped RBAC roles (`worker`, `supervisor`, `admin`) & permissions JSONB.
3. `departments` — Plant departments (`Maintenance`, `Assembly`, `Quality Control`).
4. `users` — Maps to `auth.users(id)`, storing `organization_id`, `role_id`, `department_id`, `preferred_language`.
5. `equipment` — Registered assets (`MCH-04`, `Machine 04`, status, metadata).
6. `conversations` — Voice/text session metadata.
7. `messages` — Individual utterances, raw & normalized transcripts, language tags, audio refs.
8. `incidents` — Structured operational reports, extracted fields, `reality_check_json`.
9. `work_orders` — Actionable tasks (`waiting`, `working`, `stuck`, `done`), assigned owner, SOP citations.
10. `approvals` — Two-stage human confirmation records (`worker_confirm`, `supervisor_approve`).
11. `documents` — Approved company SOPs, manuals, and safety policies.
12. `document_chunks` — Chunked text with `section_title`, `page_ref`, and `pgvector` embeddings (`vector(768)`).
13. `actions` — Proposed AI actions, `policy_decision` (`allowed`, `requires_confirmation`, `blocked`), `policy_reason`.
14. `audit_logs` — Append-only trace linking user, AI action, before/after state, and correlation ID.
15. `notifications` — Supervisor/worker alerts linked to incidents/work orders.
16. `evidence_attachments` — Worker photos/audio linked to specific extracted incident fields & storage paths.

## 4. API Contracts (v1)
Base URL: `/api/v1` (Bearer JWT from Supabase Auth required on all endpoints except `/health`).

| Endpoint | Method | Purpose |
| :--- | :--- | :--- |
| `/health` | `GET` | Liveness & DB readiness check |
| `/api/v1/me` | `GET` | Authenticated user profile, org, role, permissions & active tasks |
| `/api/v1/equipment` | `GET` | List org-scoped plant equipment |
| `/api/v1/voice/turn` | `POST` | Process voice/text turn + optional photo evidence → draft + SOP + reality check |
| `/api/v1/voice/stream` | `WS` | Low-latency streaming voice state & transcript events |
| `/api/v1/knowledge/query` | `POST` | Grounded SOP search returning cited chunks or explicit refusal |
| `/api/v1/approvals/{id}/decide` | `POST` | Explicit worker/supervisor confirmation (`approve` / `reject`) |
| `/api/v1/incidents` | `GET` | List org-scoped incidents with evidence & reality-check status |
| `/api/v1/work-orders` | `GET` | List org-scoped work orders |
| `/api/v1/work-orders/{id}/status` | `PATCH` | Update work order state (`waiting`, `working`, `stuck`, `done`) |
| `/api/v1/control/overview` | `GET` | Eagle Eye supervisor KPIs, dept progress, attention queue |
| `/api/v1/audit-logs` | `GET` | Filterable immutable audit trail |
