# Architecture Decision Records (ADRs)

## ADR-001: Modular Monolith Backend (FastAPI) over Multi-Agent Microservices
- **Context:** The platform has 10 logical intelligence capabilities (Speech, Language, Context, Intent, Knowledge, Reasoning, Action, Policy, Memory, Evaluation).
- **Decision:** Implement all intelligence capabilities as cleanly separated Python packages inside a single FastAPI modular monolith (`backend/intelligence/`).
- **Consequences:** Zero inter-service network overhead, deterministic transactional consistency with Postgres, simpler testing, and easy deployment within the competition timeline.

## ADR-002: Supabase Managed Postgres 17 + pgvector + Auth (with Docker Compose Parity)
- **Context:** Local development machine does not have Docker Desktop or `psql` installed.
- **Decision:** Provision a dedicated Supabase project (`kural`, `ap-south-1`) for Postgres 17, `pgvector`, Supabase Auth, and evidence Storage, while keeping SQL migrations and `docker-compose.yml` portable for standard Docker/CI environments.
- **Consequences:** Immediate `pgvector` and Auth availability without blocking on local Docker installation; strict RLS tested directly against real Postgres 17.

## ADR-003: Provider-Independent Speech & LLM Interfaces
- **Context:** Tamil + English code-switching ("Tanglish") varies significantly across ASR providers. Official Gemini docs show `gemini-3.5-transcribe` does not list `ta-IN`, while `gemini-3.8-flash-tts` supports Tamil, and Sarvam `saaras:v4` targets Indian code-mixing.
- **Decision:** Define abstract `SpeechToTextProvider`, `TextToSpeechProvider`, and `LLMProvider` interfaces with pluggable adapters (`sarvam`, `gemini`, `whisper`, `bhashini`, `mock`) selected via configuration.
- **Consequences:** Enables Phase 3 empirical benchmarking on real Tanglish clips and zero-key offline deterministic CI tests via `mock` adapters.

## ADR-004: Voice + Vision Evidence-Linked Reality Check (EY Techathon 7.0 Track 2)
- **Context:** Official EY Techathon 7.0 Track 2 guidelines specify a voice-and-vision copilot that attaches supporting evidence to extracted values, flags missing/contradictory inputs, and generates a review-ready dossier.
- **Decision:** Add `evidence_attachments` and `incidents.reality_check_json` to the core schema so worker photos and voice notes link directly to extracted fields and deterministic SOP completeness rules.
- **Consequences:** Satisfies official EY Track 2 criteria without expanding scope beyond the single industrial maintenance vertical.

## ADR-005: Swiss Minimalism × Enterprise Intelligence UI System
- **Decision:** Standardize `apps/worker` and `apps/control` on neutral surfaces (`#FAFAFA` canvas, `#FFFFFF` card, `#E4E4E7` border, `#52525B` text, `#16A34A` success, `#DC2626` alert), `Geist` + `Noto Sans Tamil` typography, and an optional procedural 24×24 monochrome pixel-matrix state indicator.
