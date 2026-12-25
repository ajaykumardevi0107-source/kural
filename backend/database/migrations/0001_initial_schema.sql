-- KURAL Migration 0001: Core Multi-Tenant Schema + pgvector + Evidence Attachments
-- Target: PostgreSQL 17+ (Supabase & Docker Parity)

CREATE SCHEMA IF NOT EXISTS extensions;
CREATE SCHEMA IF NOT EXISTS private;

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA extensions;

-- 1. Organizations
CREATE TABLE IF NOT EXISTS public.organizations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL,
    slug text NOT NULL UNIQUE,
    settings_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- 2. Roles (org-scoped RBAC)
CREATE TABLE IF NOT EXISTS public.roles (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    name text NOT NULL CHECK (name IN ('worker', 'supervisor', 'admin')),
    permissions_json jsonb NOT NULL DEFAULT '[]'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, name)
);
CREATE INDEX IF NOT EXISTS roles_organization_id_idx ON public.roles (organization_id);

-- 3. Departments
CREATE TABLE IF NOT EXISTS public.departments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    name text NOT NULL,
    code text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, code)
);
CREATE INDEX IF NOT EXISTS departments_organization_id_idx ON public.departments (organization_id);

-- 4. Users (linked to Supabase auth.users via auth_user_id or matching id)
CREATE TABLE IF NOT EXISTS public.users (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id uuid UNIQUE,
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    role_id uuid NOT NULL REFERENCES public.roles(id) ON DELETE RESTRICT,
    department_id uuid REFERENCES public.departments(id) ON DELETE SET NULL,
    email text NOT NULL,
    full_name text NOT NULL,
    preferred_language text NOT NULL DEFAULT 'ta-en' CHECK (preferred_language IN ('ta-en', 'ta', 'en')),
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, email)
);
CREATE INDEX IF NOT EXISTS users_organization_id_idx ON public.users (organization_id);
CREATE INDEX IF NOT EXISTS users_role_id_idx ON public.users (role_id);
CREATE INDEX IF NOT EXISTS users_department_id_idx ON public.users (department_id);
CREATE INDEX IF NOT EXISTS users_auth_user_id_idx ON public.users (auth_user_id);

-- 5. Equipment
CREATE TABLE IF NOT EXISTS public.equipment (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    department_id uuid NOT NULL REFERENCES public.departments(id) ON DELETE RESTRICT,
    code text NOT NULL,
    name text NOT NULL,
    location text NOT NULL,
    status text NOT NULL DEFAULT 'operational' CHECK (status IN ('operational', 'warning', 'down', 'maintenance')),
    metadata_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, code)
);
CREATE INDEX IF NOT EXISTS equipment_organization_id_idx ON public.equipment (organization_id);
CREATE INDEX IF NOT EXISTS equipment_department_id_idx ON public.equipment (department_id);

-- 6. Conversations
CREATE TABLE IF NOT EXISTS public.conversations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    equipment_id uuid REFERENCES public.equipment(id) ON DELETE SET NULL,
    channel text NOT NULL DEFAULT 'worker_pwa',
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'closed')),
    started_at timestamptz NOT NULL DEFAULT now(),
    ended_at timestamptz
);
CREATE INDEX IF NOT EXISTS conversations_organization_id_idx ON public.conversations (organization_id);
CREATE INDEX IF NOT EXISTS conversations_user_id_idx ON public.conversations (user_id);
CREATE INDEX IF NOT EXISTS conversations_equipment_id_idx ON public.conversations (equipment_id);

-- 7. Messages
CREATE TABLE IF NOT EXISTS public.messages (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
    sender text NOT NULL CHECK (sender IN ('worker', 'assistant', 'system')),
    transcript_raw text NOT NULL,
    transcript_normalized text,
    language_detected text DEFAULT 'ta-en',
    audio_url text,
    metadata_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS messages_organization_id_idx ON public.messages (organization_id);
CREATE INDEX IF NOT EXISTS messages_conversation_id_idx ON public.messages (conversation_id);

-- 8. Incidents
CREATE TABLE IF NOT EXISTS public.incidents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    equipment_id uuid REFERENCES public.equipment(id) ON DELETE SET NULL,
    department_id uuid REFERENCES public.departments(id) ON DELETE SET NULL,
    reported_by uuid NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    conversation_id uuid REFERENCES public.conversations(id) ON DELETE SET NULL,
    title text NOT NULL,
    description text NOT NULL,
    severity text NOT NULL DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    status text NOT NULL DEFAULT 'awaiting_confirmation' CHECK (status IN ('draft', 'awaiting_confirmation', 'open', 'in_progress', 'resolved', 'rejected')),
    extracted_fields_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    reality_check_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS incidents_organization_id_idx ON public.incidents (organization_id);
CREATE INDEX IF NOT EXISTS incidents_equipment_id_idx ON public.incidents (equipment_id);
CREATE INDEX IF NOT EXISTS incidents_department_id_idx ON public.incidents (department_id);
CREATE INDEX IF NOT EXISTS incidents_reported_by_idx ON public.incidents (reported_by);
CREATE INDEX IF NOT EXISTS incidents_conversation_id_idx ON public.incidents (conversation_id);
CREATE INDEX IF NOT EXISTS incidents_org_status_idx ON public.incidents (organization_id, status);

-- 9. Work Orders
CREATE TABLE IF NOT EXISTS public.work_orders (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    incident_id uuid REFERENCES public.incidents(id) ON DELETE SET NULL,
    equipment_id uuid NOT NULL REFERENCES public.equipment(id) ON DELETE RESTRICT,
    department_id uuid NOT NULL REFERENCES public.departments(id) ON DELETE RESTRICT,
    created_by uuid NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    assigned_to uuid REFERENCES public.users(id) ON DELETE SET NULL,
    title text NOT NULL,
    description text NOT NULL,
    priority text NOT NULL DEFAULT 'needs_review' CHECK (priority IN ('low', 'medium', 'high', 'critical', 'needs_review')),
    status text NOT NULL DEFAULT 'waiting' CHECK (status IN ('waiting', 'working', 'stuck', 'done')),
    sop_citations_json jsonb NOT NULL DEFAULT '[]'::jsonb,
    due_at timestamptz,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS work_orders_organization_id_idx ON public.work_orders (organization_id);
CREATE INDEX IF NOT EXISTS work_orders_incident_id_idx ON public.work_orders (incident_id);
CREATE INDEX IF NOT EXISTS work_orders_equipment_id_idx ON public.work_orders (equipment_id);
CREATE INDEX IF NOT EXISTS work_orders_department_id_idx ON public.work_orders (department_id);
CREATE INDEX IF NOT EXISTS work_orders_created_by_idx ON public.work_orders (created_by);
CREATE INDEX IF NOT EXISTS work_orders_assigned_to_idx ON public.work_orders (assigned_to);
CREATE INDEX IF NOT EXISTS work_orders_org_status_idx ON public.work_orders (organization_id, status);

-- 10. Approvals
CREATE TABLE IF NOT EXISTS public.approvals (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    entity_type text NOT NULL CHECK (entity_type IN ('incident', 'work_order', 'action')),
    entity_id uuid NOT NULL,
    requested_by uuid NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    approver_id uuid REFERENCES public.users(id) ON DELETE SET NULL,
    approval_stage text NOT NULL CHECK (approval_stage IN ('worker_confirm', 'supervisor_approve')),
    status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    decision_note text,
    decided_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS approvals_organization_id_idx ON public.approvals (organization_id);
CREATE INDEX IF NOT EXISTS approvals_requested_by_idx ON public.approvals (requested_by);
CREATE INDEX IF NOT EXISTS approvals_approver_id_idx ON public.approvals (approver_id);
CREATE INDEX IF NOT EXISTS approvals_entity_idx ON public.approvals (entity_type, entity_id);
CREATE INDEX IF NOT EXISTS approvals_org_status_idx ON public.approvals (organization_id, status);

-- 11. Documents (Approved Company Knowledge & SOPs)
CREATE TABLE IF NOT EXISTS public.documents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    department_id uuid REFERENCES public.departments(id) ON DELETE SET NULL,
    title text NOT NULL,
    doc_type text NOT NULL CHECK (doc_type IN ('sop', 'manual', 'policy', 'checklist')),
    version text NOT NULL DEFAULT '1.0',
    approved_by text NOT NULL,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS documents_organization_id_idx ON public.documents (organization_id);
CREATE INDEX IF NOT EXISTS documents_department_id_idx ON public.documents (department_id);

-- 12. Document Chunks (pgvector embeddings)
CREATE TABLE IF NOT EXISTS public.document_chunks (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    document_id uuid NOT NULL REFERENCES public.documents(id) ON DELETE CASCADE,
    chunk_index integer NOT NULL,
    section_title text NOT NULL,
    page_ref text NOT NULL,
    content text NOT NULL,
    metadata_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    embedding extensions.vector(768),
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS document_chunks_organization_id_idx ON public.document_chunks (organization_id);
CREATE INDEX IF NOT EXISTS document_chunks_document_id_idx ON public.document_chunks (document_id);
CREATE INDEX IF NOT EXISTS document_chunks_embedding_hnsw_idx
    ON public.document_chunks USING hnsw (embedding extensions.vector_cosine_ops);

-- 13. Actions (AI-requested operations & policy decisions)
CREATE TABLE IF NOT EXISTS public.actions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    conversation_id uuid REFERENCES public.conversations(id) ON DELETE SET NULL,
    requested_by uuid NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    action_type text NOT NULL,
    payload_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    policy_decision text NOT NULL CHECK (policy_decision IN ('allowed', 'requires_confirmation', 'blocked')),
    policy_reason text NOT NULL,
    status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'executed', 'blocked', 'rejected')),
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS actions_organization_id_idx ON public.actions (organization_id);
CREATE INDEX IF NOT EXISTS actions_conversation_id_idx ON public.actions (conversation_id);
CREATE INDEX IF NOT EXISTS actions_requested_by_idx ON public.actions (requested_by);

-- 14. Audit Logs (Append-only execution trace)
CREATE TABLE IF NOT EXISTS public.audit_logs (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    actor_id uuid REFERENCES public.users(id) ON DELETE SET NULL,
    actor_type text NOT NULL CHECK (actor_type IN ('user', 'system', 'ai')),
    event_type text NOT NULL,
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    before_json jsonb,
    after_json jsonb,
    correlation_id uuid NOT NULL DEFAULT gen_random_uuid(),
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS audit_logs_organization_id_idx ON public.audit_logs (organization_id);
CREATE INDEX IF NOT EXISTS audit_logs_actor_id_idx ON public.audit_logs (actor_id);
CREATE INDEX IF NOT EXISTS audit_logs_correlation_id_idx ON public.audit_logs (correlation_id);
CREATE INDEX IF NOT EXISTS audit_logs_org_created_idx ON public.audit_logs (organization_id, created_at DESC);

-- 15. Notifications
CREATE TABLE IF NOT EXISTS public.notifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    recipient_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    incident_id uuid REFERENCES public.incidents(id) ON DELETE SET NULL,
    work_order_id uuid REFERENCES public.work_orders(id) ON DELETE SET NULL,
    channel text NOT NULL DEFAULT 'in_app',
    title text NOT NULL,
    message text NOT NULL,
    read_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS notifications_organization_id_idx ON public.notifications (organization_id);
CREATE INDEX IF NOT EXISTS notifications_recipient_id_idx ON public.notifications (recipient_id);
CREATE INDEX IF NOT EXISTS notifications_incident_id_idx ON public.notifications (incident_id);
CREATE INDEX IF NOT EXISTS notifications_work_order_id_idx ON public.notifications (work_order_id);

-- 16. Evidence Attachments (Field Task Reality Check visual/audio proof)
CREATE TABLE IF NOT EXISTS public.evidence_attachments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    incident_id uuid REFERENCES public.incidents(id) ON DELETE CASCADE,
    conversation_id uuid REFERENCES public.conversations(id) ON DELETE SET NULL,
    uploaded_by uuid NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    media_type text NOT NULL CHECK (media_type IN ('image', 'audio', 'document')),
    storage_path text NOT NULL,
    linked_field text,
    caption text,
    validation_status text NOT NULL DEFAULT 'pending' CHECK (validation_status IN ('pending', 'verified', 'unreadable', 'contradictory')),
    metadata_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS evidence_attachments_organization_id_idx ON public.evidence_attachments (organization_id);
CREATE INDEX IF NOT EXISTS evidence_attachments_incident_id_idx ON public.evidence_attachments (incident_id);
CREATE INDEX IF NOT EXISTS evidence_attachments_conversation_id_idx ON public.evidence_attachments (conversation_id);
CREATE INDEX IF NOT EXISTS evidence_attachments_uploaded_by_idx ON public.evidence_attachments (uploaded_by);
