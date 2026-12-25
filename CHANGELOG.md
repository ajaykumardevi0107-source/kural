# Changelog

All notable changes to Project KURAL are documented in this file.

## [0.2.0] - 2026-12-24 (Phase 2 — Foundation)
### Added
- Initialized `kural` monorepo (`apps/worker`, `apps/control`, `backend`, `packages/ui`, `packages/types`, `packages/config`, `datasets`, `infrastructure`, `docs`).
- Authored Phase 0 & Phase 1 documentation (`AGENTS.md`, `PRODUCT.md`, `ARCHITECTURE.md`, `SECURITY.md`, `DECISIONS.md`, `ROADMAP.md`, `TASKS.md`, `EVALUATION.md`, `PHASE0_RESEARCH.md`).
- Provisioned Supabase PostgreSQL 17 + `pgvector` schema with 15 core org-scoped tables + `evidence_attachments`, RLS policies, and synthetic industrial seed data.
- Implemented FastAPI modular monolith foundation (`backend/api`, `backend/security`, `backend/database`) with Supabase JWT verification, `/api/v1/me`, `/health`, and Pytest security/schema tests.
- Scaffolded Next.js 15 + TypeScript + Tailwind CSS (`Geist` + `Noto Sans Tamil`) apps for `apps/worker` and `apps/control` with Supabase Auth SSR/browser helpers and shared Swiss Minimalist tokens.

## [0.1.0] - 2026-12-24 (Phase 0 & Phase 1)
### Added
- Completed environment inspection, competitor analysis, Tamil/Tanglish ASR/TTS feasibility check, EY Techathon 7.0 Track 2 alignment check, and architectural decision approval.
