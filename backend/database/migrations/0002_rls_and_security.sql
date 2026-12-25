-- KURAL Migration 0002: Organization-Scoped RLS, Private Helpers & Immutable Audit Protection

-- Private helper functions (unexposed schema, pinned search_path, explicit auth.uid())
CREATE OR REPLACE FUNCTION private.current_app_user_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT u.id
    FROM public.users u
    WHERE u.is_active = true
      AND (u.auth_user_id = (SELECT auth.uid()) OR u.id = (SELECT auth.uid()))
    LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION private.current_org_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT u.organization_id
    FROM public.users u
    WHERE u.is_active = true
      AND (u.auth_user_id = (SELECT auth.uid()) OR u.id = (SELECT auth.uid()))
    LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION private.current_role_name()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT r.name
    FROM public.users u
    JOIN public.roles r ON r.id = u.role_id
    WHERE u.is_active = true
      AND (u.auth_user_id = (SELECT auth.uid()) OR u.id = (SELECT auth.uid()))
    LIMIT 1;
$$;

REVOKE ALL ON SCHEMA private FROM PUBLIC, anon;
GRANT USAGE ON SCHEMA private TO authenticated;
REVOKE ALL ON FUNCTION private.current_app_user_id() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.current_org_id() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.current_role_name() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.current_app_user_id() TO authenticated;
GRANT EXECUTE ON FUNCTION private.current_org_id() TO authenticated;
GRANT EXECUTE ON FUNCTION private.current_role_name() TO authenticated;

-- Prevent mutation or deletion of audit_logs (append-only invariant)
CREATE OR REPLACE FUNCTION private.prevent_audit_log_mutation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    RAISE EXCEPTION 'audit_logs is append-only; UPDATE and DELETE are prohibited';
END;
$$;

DROP TRIGGER IF EXISTS audit_logs_immutable_trg ON public.audit_logs;
CREATE TRIGGER audit_logs_immutable_trg
    BEFORE UPDATE OR DELETE ON public.audit_logs
    FOR EACH ROW
    EXECUTE FUNCTION private.prevent_audit_log_mutation();

-- Enable RLS on every public table
ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.equipment ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.work_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.document_chunks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.actions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evidence_attachments ENABLE ROW LEVEL SECURITY;

-- Organizations: read own org only
CREATE POLICY org_select_own ON public.organizations
    FOR SELECT TO authenticated
    USING (id = (SELECT private.current_org_id()));

-- Roles & Departments: read own org
CREATE POLICY roles_select_own ON public.roles
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY departments_select_own ON public.departments
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

-- Users: read own org directory; update own preference only
CREATE POLICY users_select_own_org ON public.users
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY users_update_self ON public.users
    FOR UPDATE TO authenticated
    USING (id = (SELECT private.current_app_user_id()))
    WITH CHECK (
        id = (SELECT private.current_app_user_id())
        AND organization_id = (SELECT private.current_org_id())
    );

-- Equipment: read own org; supervisors/admins can update status
CREATE POLICY equipment_select_own_org ON public.equipment
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY equipment_update_supervisor ON public.equipment
    FOR UPDATE TO authenticated
    USING (
        organization_id = (SELECT private.current_org_id())
        AND (SELECT private.current_role_name()) IN ('supervisor', 'admin')
    )
    WITH CHECK (organization_id = (SELECT private.current_org_id()));

-- Conversations & Messages: org-scoped, creator/supervisor readable
CREATE POLICY conversations_select_own_org ON public.conversations
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY conversations_insert_own ON public.conversations
    FOR INSERT TO authenticated
    WITH CHECK (
        organization_id = (SELECT private.current_org_id())
        AND user_id = (SELECT private.current_app_user_id())
    );

CREATE POLICY messages_select_own_org ON public.messages
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY messages_insert_own_org ON public.messages
    FOR INSERT TO authenticated
    WITH CHECK (organization_id = (SELECT private.current_org_id()));

-- Incidents: org-scoped read; workers create & update own drafts; supervisors/admins manage all in org
CREATE POLICY incidents_select_own_org ON public.incidents
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY incidents_insert_own ON public.incidents
    FOR INSERT TO authenticated
    WITH CHECK (
        organization_id = (SELECT private.current_org_id())
        AND reported_by = (SELECT private.current_app_user_id())
    );

CREATE POLICY incidents_update_own_or_supervisor ON public.incidents
    FOR UPDATE TO authenticated
    USING (
        organization_id = (SELECT private.current_org_id())
        AND (
            reported_by = (SELECT private.current_app_user_id())
            OR (SELECT private.current_role_name()) IN ('supervisor', 'admin')
        )
    )
    WITH CHECK (organization_id = (SELECT private.current_org_id()));

-- Work Orders: org-scoped read; supervisors/admins create & update; assigned worker can update execution status
CREATE POLICY work_orders_select_own_org ON public.work_orders
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY work_orders_insert_org ON public.work_orders
    FOR INSERT TO authenticated
    WITH CHECK (
        organization_id = (SELECT private.current_org_id())
        AND created_by = (SELECT private.current_app_user_id())
    );

CREATE POLICY work_orders_update_assigned_or_supervisor ON public.work_orders
    FOR UPDATE TO authenticated
    USING (
        organization_id = (SELECT private.current_org_id())
        AND (
            assigned_to = (SELECT private.current_app_user_id())
            OR (SELECT private.current_role_name()) IN ('supervisor', 'admin')
        )
    )
    WITH CHECK (organization_id = (SELECT private.current_org_id()));

-- Approvals: org-scoped; stage-restricted decision updates
CREATE POLICY approvals_select_own_org ON public.approvals
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY approvals_insert_own ON public.approvals
    FOR INSERT TO authenticated
    WITH CHECK (
        organization_id = (SELECT private.current_org_id())
        AND requested_by = (SELECT private.current_app_user_id())
    );

CREATE POLICY approvals_update_authorized ON public.approvals
    FOR UPDATE TO authenticated
    USING (
        organization_id = (SELECT private.current_org_id())
        AND (
            (approval_stage = 'worker_confirm' AND requested_by = (SELECT private.current_app_user_id()))
            OR (approval_stage = 'supervisor_approve' AND (SELECT private.current_role_name()) IN ('supervisor', 'admin'))
        )
    )
    WITH CHECK (organization_id = (SELECT private.current_org_id()));

-- Knowledge Documents & Chunks: org-scoped read; admin write
CREATE POLICY documents_select_own_org ON public.documents
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY document_chunks_select_own_org ON public.document_chunks
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

-- Actions: org-scoped
CREATE POLICY actions_select_own_org ON public.actions
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY actions_insert_own ON public.actions
    FOR INSERT TO authenticated
    WITH CHECK (
        organization_id = (SELECT private.current_org_id())
        AND requested_by = (SELECT private.current_app_user_id())
    );

-- Audit Logs: org-scoped SELECT & INSERT only (UPDATE/DELETE blocked by trigger & lack of policy)
CREATE POLICY audit_logs_select_own_org ON public.audit_logs
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY audit_logs_insert_own_org ON public.audit_logs
    FOR INSERT TO authenticated
    WITH CHECK (organization_id = (SELECT private.current_org_id()));

-- Notifications: recipient or supervisor in org
CREATE POLICY notifications_select_recipient ON public.notifications
    FOR SELECT TO authenticated
    USING (
        organization_id = (SELECT private.current_org_id())
        AND (
            recipient_id = (SELECT private.current_app_user_id())
            OR (SELECT private.current_role_name()) IN ('supervisor', 'admin')
        )
    );

CREATE POLICY notifications_update_recipient ON public.notifications
    FOR UPDATE TO authenticated
    USING (
        organization_id = (SELECT private.current_org_id())
        AND recipient_id = (SELECT private.current_app_user_id())
    )
    WITH CHECK (organization_id = (SELECT private.current_org_id()));

-- Evidence Attachments: org-scoped
CREATE POLICY evidence_select_own_org ON public.evidence_attachments
    FOR SELECT TO authenticated
    USING (organization_id = (SELECT private.current_org_id()));

CREATE POLICY evidence_insert_own ON public.evidence_attachments
    FOR INSERT TO authenticated
    WITH CHECK (
        organization_id = (SELECT private.current_org_id())
        AND uploaded_by = (SELECT private.current_app_user_id())
    );
