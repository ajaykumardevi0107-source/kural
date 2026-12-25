# Product Requirements Document (PRD) — Project KURAL

## 1. Product Vision
**KURAL (குரல்)** is a voice-first, evidence-linked AI operating platform that enables frontline industrial workers to report equipment issues, follow approved maintenance SOPs, validate field reality checks, and trigger supervisor-approved work orders using natural Tamil, English, and mixed-language (Tanglish) speech.

## 2. Target Users & Roles
| Role | Primary App | Core Capabilities | Hard Authority Limits |
| :--- | :--- | :--- | :--- |
| **Frontline Worker (`worker`)** | `apps/worker` (PWA) | Report incidents via voice/text, attach photo evidence, query approved SOPs, review & confirm extracted draft reports, check assigned task status | Cannot self-approve critical escalations, delete audit records, or modify SOPs/equipment master data |
| **Supervisor (`supervisor`)** | `apps/control` | Eagle Eye 5-second plant status, review pending approvals & reality-check flags, assign work orders, inspect full AI action audit trail | Scoped strictly to own `organization_id`; cannot fabricate/alter immutable audit logs |
| **Org Admin (`admin`)** | `apps/control` | Manage users/roles, departments, equipment registry, and approved SOP documents | Scoped to own `organization_id` |

## 3. MVP Vertical Slice — Motor Overheating Inspection & Escalation
1. Worker opens KURAL Worker (authenticated via Supabase Auth) and speaks in Tamil/English/Tanglish (e.g., *"Machine 4-la motor romba heat aaguthu. Supervisor-ku inform pannunga"*), optionally capturing a photo of the motor/temperature gauge.
2. KURAL transcribes speech, normalizes mixed-language tokens, resolves worker + equipment context (`Machine 04`, `Maintenance`), extracts structured fields (`equipment`, `issue`, `severity`, `department`), retrieves relevant approved SOP sections with exact citations, and runs deterministic **Reality Check** rules (flagging missing readings or photo evidence if required by SOP).
3. KURAL presents a confirmation card + Tamil/Tanglish TTS response: *"Machine 4 motor overheating report ready. Supervisor-ku anuppalama?"*
4. On explicit worker confirmation, KURAL commits `incidents`, `work_orders`, `approvals`, and immutable `audit_logs` records.
5. Supervisor sees the new item immediately on **KURAL Control (Eagle Eye)** with evidence completeness, SOP citations, and one-click Approve/Assign or Reject.

## 4. Explicit Non-Goals (MVP)
- No real machinery actuation / PLC control.
- No predictive maintenance ML or live IoT sensor ingestion.
- No custom model training or external SAP/ERP connectors.
- No autonomous safety/engineering certification.
