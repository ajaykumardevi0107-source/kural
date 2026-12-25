# Development Roadmap — Project KURAL

Aligned to **EY Techathon 7.0** (Round 1: Jan 15, 2027 | Round 2: Jan 26 – Feb 28, 2027 | Finale: Mar 15, 2027).

| Phase | Focus | Key Exit Criteria | Status |
| :--- | :--- | :--- | :--- |
| **Phase 0** | Research, feasibility, competitor & speech verification | Verified constraints, smallest vertical slice, approved ADRs | **Done** |
| **Phase 1** | PRD, architecture, DB model, API contracts, task plan | Complete specification docs committed | **Done** |
| **Phase 2** | Monorepo, Supabase DB + `pgvector` + RLS, Auth, FastAPI & Next.js skeletons | DB migrations live, RLS verified, `/api/v1/me` & auth tests passing | **In Progress** |
| **Phase 3** | Speech providers (`saaras:v4`, Gemini Audio/TTS, Whisper/BHASHINI stubs) & Tanglish eval | End-to-end audio turn works; WER & latency logged in `EVALUATION.md` | Pending |
| **Phase 4** | Structured LLM extraction, `pgvector` SOP RAG + citations, Reality Check & Policy Engine | Overheating voice turn produces cited draft, blocks unsafe actions, commits on approval | Pending |
| **Phase 5** | KURAL Worker PWA & KURAL Control Eagle Eye Dashboard | Full voice+photo worker -> live supervisor workflow running in browser | Pending |
| **Phase 6** | Security audit, Pytest + Playwright E2E, noisy-audio benchmark | All tests passing; measured metrics verified | Pending |
| **Phase 7** | Docker/CI polish, Grand Finale 4-minute demo & pitch package | Reproducible deploy & competition submission ready | Pending |
