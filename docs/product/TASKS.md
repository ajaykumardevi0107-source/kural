# Master Task Breakdown — Project KURAL

## Phase 2: Repository, Database & Auth Foundation
- [x] Initialize `kural/` monorepo structure & root documentation
- [x] Apply Supabase Postgres 17 + `pgvector` schema (15 core tables + `evidence_attachments`)
- [x] Apply RLS policies (`private` schema helpers, org isolation, append-only `audit_logs`)
- [x] Seed synthetic industrial dataset (`org`, `roles`, `departments`, `equipment`, demo `users`, `documents`, sample `incidents`/`work_orders`)
- [x] Build FastAPI foundation (`config`, `database`, `security` JWT + RBAC, `/health`, `/api/v1/me`, `/api/v1/equipment`, `/api/v1/control/overview`)
- [x] Scaffold `packages/config`, `packages/types`, `packages/ui`, `apps/worker`, `apps/control`
- [x] Run Supabase security advisors & Pytest Phase 2 suite

## Phase 3: Speech Intelligence & Multilingual Interaction
- [ ] Implement `SpeechToTextProvider` & `TextToSpeechProvider` interfaces + `mock`, `sarvam`, `gemini` adapters
- [ ] Implement Tanglish code-switching text normalizer (`backend/intelligence/language`)
- [ ] Implement `/api/v1/voice/turn` & `/api/v1/voice/stream`
- [ ] Create `datasets/evaluation/tanglish_utterances.json` & benchmark harness

## Phase 4: Knowledge Retrieval & Structured AI Actions
- [ ] Implement `pgvector` SOP chunker, embedder & citation retriever
- [ ] Implement `LLMProvider` with Pydantic schema extraction (`equipment`, `issue`, `severity`, `checklist_readings`)
- [ ] Implement deterministic `RealityCheckEngine` & `PolicyEngine`
- [ ] Implement two-stage `approvals` & `audit_logs` workflow commits

## Phase 5: Worker PWA & Supervisor Eagle Eye UI
- [ ] Build shared 24×24 pixel-matrix voice state component (`packages/ui`)
- [ ] Build `apps/worker` voice recorder, photo evidence uploader, confirmation card & SOP citation drawer
- [ ] Build `apps/control` Eagle Eye 5-second overview, approval queue & audit log inspector

## Phase 6 & 7: Hardening, Evaluation & Competition Polish
- [ ] Cross-tenant RLS & unauthorized action Pytest suite
- [ ] Playwright end-to-end voice-to-supervisor flow tests
- [ ] Update `EVALUATION.md` with real measured metrics (zero fabricated numbers)
- [ ] Finalize `docker-compose.yml`, GitHub Actions CI & 4-min demo runbook
