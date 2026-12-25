# Phase 0 Research — Feasibility, Competitors & Speech Stack

Date: 2026-12-24  
Status: Completed (Verified vs. Assumed documented explicitly)

## 1. EY Techathon 7.0 Official Verification
- **Theme:** *AI for a Billion Voices*
- **Track 2 (`AI for Every Worker`):** Calls for a **voice-and-vision AI copilot ("Field Task Reality Check")** for one defined physical/field task:
  - Step-by-step checklist guidance in Indian-language or code-mixed speech.
  - Processing spoken notes, photographs, forms, and task-pack documents.
  - Linking every extracted value to supporting visual/auditory evidence.
  - Deterministic validation checks/calculations and explicit flagging of missing, unreadable, or contradictory inputs.
  - Generating a review-ready task dossier while cleanly escalating decisions outside worker authority (never certifying safety/engineering conclusions autonomously).
- **Schedule (Verified from EY / Unstop announcements):**
  - Round 1 Idea Submission Deadline: **January 15, 2027**
  - Round 2 Solution Development: **January 26 – February 28, 2027**
  - Round 3 Grand Finale: **March 15, 2027**
- **Unverified:** Exact Round 1/2 judging rubric weightings and any official Round 2 sample dataset packs.

## 2. Competitor Landscape
| Product | Category | Strengths | Gap Addressed by KURAL |
| :--- | :--- | :--- | :--- |
| **MaintainX** | Mobile-first CMMS | Voice-to-text memos, work orders, SOP checklists | English-centric; lacks Tanglish code-switched dialogue & evidence-linked reality checks |
| **Augmentir** | Connected Worker AI | Skills matrix & adaptive digital instructions | Touchscreen/Western plant focus; not built for Indian regional voice-first execution |
| **KnowHow / Poka / Parsable / Tulip** | Digital SOPs & Work Instructions | Rich visual guides, tribal knowledge capture | Heavy manual navigation; limited conversational vernacular execution + audit |
| **RealWear** | Ruggedized AR Hardware | Hands-free voice OS in high-noise factories | Hardware device layer, not an enterprise vernacular AI intelligence OS |

## 3. Speech Technology Assessment (Tamil + Tanglish)
| Candidate | Verified Capabilities | Constraints & Risks | Role in KURAL |
| :--- | :--- | :--- | :--- |
| **Sarvam AI (`saaras:v4` / `Bulbul V4 Flash`)** | Built specifically for Indian languages & **Tanglish code-mixing**; PAYG ₹0.49/min ASR, ₹2.00/1k chars TTS, ₹100 free signup credits | External API key required; factory-noise WER must be benchmarked | **Primary Tanglish ASR candidate** |
| **Gemini API (`gemini-4-*` Audio / `gemini-3.8-flash-tts`)** | `gemini-3.5-transcribe` does **not** list `ta-IN` in its BCP-47 table; however, Gemini Multimodal Audio Understanding handles audio + structured JSON directly, and `gemini-3.8-flash-tts` explicitly supports **Tamil** | Requires `GEMINI_API_KEY`; mixed-script Tanglish transcription consistency needs evaluation | **Primary TTS + Multimodal Audio fallback + LLM reasoning** |
| **OpenAI Whisper** | Widely available; research shows ~32.4% zero-shot WER (~22.1% CER) on Tamil-English code-switching (~25.9% after LoRA fine-tuning) | Monolingual script bias on spontaneous Tanglish without fine-tuning | **Benchmark baseline** |
| **AI4Bharat (`IndicConformer` / `IndicWhisper`)** | Open-weights models supporting 22 Indian languages incl. Tamil; benchmarked on Vistaar/IndicSUPERB/Lahaja | Requires GPU hosting (T4/A10G) or BHASHINI ULCA gateway | **Open-source / BHASHINI benchmark target** |
| **BHASHINI (ULCA)** | Govt. Digital India platform hosting Tamil ASR models; free PoC tier | Requires org registration + manual approval (`ulcaApiKey` + `userID`) | **Adapter supported once credentials approved** |
| **Browser Web Speech / Mock** | Zero-cost local UI testing & automated deterministic tests | Weak in noisy environments; inconsistent Tanglish | **Dev & CI test fallback** |
