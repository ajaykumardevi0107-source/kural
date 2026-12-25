# KURAL — Voice-First AI Operating System for Frontline Workers

**KURAL (குரல்)** (*"Voice"* in Tamil) converts natural Tamil, English, and mixed-language (Tanglish) frontline speech plus optional field photo evidence into structured, policy-validated, human-confirmed, and fully auditable enterprise operations.

Built for **EY Techathon 7.0** (*AI for a Billion Voices — Track 2: AI for Every Worker*).

## Product Ecosystem (Modules in One Unified Platform)
- **KURAL Worker (`apps/worker`)**: Mobile-first PWA voice + vision reality-check workspace for technicians.
- **KURAL Control (`apps/control`)**: Supervisor "Eagle Eye" operations dashboard, approvals queue, and audit inspector.
- **KURAL Intelligence & Connect (`backend/`)**: FastAPI modular monolith orchestrating Speech, Language, Context, Structured Reasoning, `pgvector` SOP Knowledge Retrieval, Policy Engine, and Auditable Workflows.

## Repository Structure
```text
kural/
├── apps/
│   ├── worker/          # Next.js PWA (Frontline Worker voice & evidence app)
│   └── control/         # Next.js App (Supervisor Eagle Eye dashboard)
├── backend/             # Python 3.13 + FastAPI modular monolith
│   ├── api/             # REST & WebSocket routers
│   ├── intelligence/    # speech, language, context, reasoning, knowledge, actions
│   ├── workflows/       # Deterministic state machine & approval execution
│   ├── security/        # Supabase JWT verification, RBAC, org-scoping, audit logger
│   ├── database/        # Postgres/Supabase client, SQL migrations, seed scripts
│   └── tests/           # Pytest unit, security & integration tests
├── packages/
│   ├── ui/              # Shared Swiss Minimalism UI primitives & 24x24 pixel matrix
│   ├── types/           # Shared TypeScript contracts & Zod schemas
│   └── config/          # Design tokens & shared Tailwind/TS configs
├── datasets/
│   ├── synthetic/       # Representative industrial SOPs, equipment & synthetic logs
│   └── evaluation/      # Tamil/Tanglish ASR & intent benchmark fixtures
├── infrastructure/      # Dockerfiles & deployment configs
└── docs/                # PRD, Architecture, Security, ADRs, Roadmap, Evaluation
```

## Documentation Index
- [AGENTS.md](./AGENTS.md) — Engineering principles & safety guardrails
- [docs/research/PHASE0_RESEARCH.md](./docs/research/PHASE0_RESEARCH.md) — Competitor & speech tech verification
- [docs/product/PRODUCT.md](./docs/product/PRODUCT.md) — Product requirements & vertical slice
- [docs/architecture/ARCHITECTURE.md](./docs/architecture/ARCHITECTURE.md) — System architecture, DB schema & API contracts
- [docs/architecture/SECURITY.md](./docs/architecture/SECURITY.md) — Threat model, RLS & authorization rules
- [docs/decisions/DECISIONS.md](./docs/decisions/DECISIONS.md) — Architecture Decision Records (ADRs)
- [docs/product/ROADMAP.md](./docs/product/ROADMAP.md) & [docs/product/TASKS.md](./docs/product/TASKS.md) — Execution plan
- [docs/competition/EVALUATION.md](./docs/competition/EVALUATION.md) — Speech & workflow evaluation protocol
- [CHANGELOG.md](./CHANGELOG.md) — Implementation progress log

## Quick Start (Phase 2 Foundation)
See `.env.example` for required environment variables.
- **Backend:** `cd backend && python -m venv .venv && .\.venv\Scripts\python.exe -m pip install -r requirements.txt && .\.venv\Scripts\python.exe -m uvicorn backend.api.main:app --reload`
- **Frontend:** `npm.cmd install` at repo root, then run `worker` (port 3000) and `control` (port 3001).
