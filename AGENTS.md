# AGENTS.md — Project KURAL

> **KURAL (குரல்)** — Voice-first AI Operating System for Frontline Workers  
> Competition: **EY Techathon 7.0** ("AI for a Billion Voices" — Track 2: *AI for Every Worker*)

## Mission & Core Philosophy
- **Tagline:** *The voice of every worker.* | *Human voice. Digital action.*
- **Loop:** The worker speaks -> The AI understands -> Policy validates & links evidence -> Human confirms -> The system acts & audits.
- **Target Vertical (MVP):** Manufacturing & industrial maintenance (single workflow done deeply well: Motor Overheating / Equipment Maintenance Inspection + SOP Guidance + Evidence-Linked Reality Check + Work Order Escalation).

## Non-Negotiable Engineering & Safety Rules
1. **Modular Monolith First:** Keep `backend/` as a single FastAPI modular monolith (`speech`, `language`, `context`, `reasoning`, `knowledge`, `actions`, `workflows`, `security`, `database`). Do not split into microservices or 10 separate autonomous agents.
2. **Strict Authority Boundaries:**
   - Never allow LLMs to execute arbitrary SQL, shell commands, or direct database mutations.
   - Never invent industrial safety instructions or autonomously certify safety/engineering compliance.
   - Never send actuation signals to real machinery.
   - Every state-changing action requires server-side RBAC + Policy Engine validation + explicit human confirmation (`approvals`) + immutable `audit_logs`.
3. **Organization-Scoped Security:** Every business table must include `organization_id` with Supabase PostgreSQL Row-Level Security (RLS) and server-side RBAC checks. Never trust client-supplied `user_id` or `organization_id` claims. Never use `user_metadata` for authorization.
4. **Provider-Independent AI & Speech:** All ASR, TTS, and LLM integrations must go through abstract interfaces in `backend/intelligence/` with deterministic Pydantic/Zod schema validation.
5. **Swiss Minimalism × Enterprise Intelligence:** Follow `packages/config` design tokens (`#FAFAFA` canvas, `#FFFFFF` surface, `#E4E4E7` border, `#52525B` text, `#16A34A` success, `#DC2626` alert; Geist + Noto Sans Tamil). Avoid gradients, glassmorphism, or decorative clutter.
6. **Honest Metrics & Grounded RAG:** Never fabricate accuracy/latency metrics or citations. SOP answers must cite exact `document_id`, `section_title`, and `page_ref`, or explicitly refuse if no approved SOP supports the answer.
7. **Windows Tooling Note:** On Windows PowerShell where `npm.ps1` may be blocked by execution policy, invoke `npm.cmd` / `npx.cmd`.

## Key Documentation
- Product Requirements: `docs/product/PRODUCT.md`
- Architecture & API Contracts: `docs/architecture/ARCHITECTURE.md`
- Security & Threat Model: `docs/architecture/SECURITY.md`
- Architecture Decision Records: `docs/decisions/DECISIONS.md`
- Roadmap & Tasks: `docs/product/ROADMAP.md`, `docs/product/TASKS.md`
- Benchmarks & Evaluation: `docs/competition/EVALUATION.md`
- Phase 0 Research: `docs/research/PHASE0_RESEARCH.md`
- Changelog: `CHANGELOG.md`
