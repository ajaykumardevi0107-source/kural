-- KURAL Migration 0003: Synthetic Industrial Seed Data (Idempotent)

INSERT INTO public.organizations (id, name, slug, settings_json)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    'Sri Murugan Precision Works',
    'sri-murugan-works',
    '{"plant_location":"Chennai Industrial Estate","default_language":"ta-en"}'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- Roles
INSERT INTO public.roles (id, organization_id, name, permissions_json) VALUES
    ('22222222-2222-2222-2222-222222222201', '11111111-1111-1111-1111-111111111111', 'worker', '["voice:report","sop:read","incident:create","approval:worker_confirm","work_order:update_assigned"]'::jsonb),
    ('22222222-2222-2222-2222-222222222202', '11111111-1111-1111-1111-111111111111', 'supervisor', '["voice:report","sop:read","incident:manage","work_order:manage","approval:supervisor_approve","audit:read","control:view"]'::jsonb),
    ('22222222-2222-2222-2222-222222222203', '11111111-1111-1111-1111-111111111111', 'admin', '["*"]'::jsonb)
ON CONFLICT (organization_id, name) DO NOTHING;

-- Departments
INSERT INTO public.departments (id, organization_id, name, code) VALUES
    ('33333333-3333-3333-3333-333333333301', '11111111-1111-1111-1111-111111111111', 'Maintenance', 'MAINT'),
    ('33333333-3333-3333-3333-333333333302', '11111111-1111-1111-1111-111111111111', 'Assembly', 'ASSY'),
    ('33333333-3333-3333-3333-333333333303', '11111111-1111-1111-1111-111111111111', 'Quality Control', 'QC')
ON CONFLICT (organization_id, code) DO NOTHING;

-- Synthetic Demo Users (auth_user_id gets linked on Supabase Auth signup/login or dev seed)
INSERT INTO public.users (id, organization_id, role_id, department_id, email, full_name, preferred_language) VALUES
    ('44444444-4444-4444-4444-444444444401', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222201', '33333333-3333-3333-3333-333333333301', 'karthik.worker@srimurugan.demo', 'Karthik Rajan', 'ta-en'),
    ('44444444-4444-4444-4444-444444444402', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222202', '33333333-3333-3333-3333-333333333301', 'meenakshi.sup@srimurugan.demo', 'Meenakshi Sundaram', 'ta-en'),
    ('44444444-4444-4444-4444-444444444403', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222203', '33333333-3333-3333-3333-333333333301', 'admin@srimurugan.demo', 'Arjun Natarajan', 'en')
ON CONFLICT (organization_id, email) DO NOTHING;

-- Equipment Registry
INSERT INTO public.equipment (id, organization_id, department_id, code, name, location, status, metadata_json) VALUES
    ('55555555-5555-5555-5555-555555555501', '11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333301', 'MCH-04', 'Machine 04 — Main Induction Drive Motor', 'Bay B · Line 01', 'warning', '{"rated_temp_c":75,"critical_temp_c":90,"manufacturer":"Kirloskar Electric"}'::jsonb),
    ('55555555-5555-5555-5555-555555555502', '11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333302', 'MCH-02', 'Assembly Press 02 — Hydraulic Actuator', 'Assembly · Line 02', 'operational', '{"rated_pressure_bar":180}'::jsonb),
    ('55555555-5555-5555-5555-555555555503', '11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333303', 'QC-01', 'Optical Inspection Rig 01', 'Quality Control · Line 01', 'operational', '{"calibration_cycle_days":30}'::jsonb)
ON CONFLICT (organization_id, code) DO NOTHING;

-- Approved Company SOP Document
INSERT INTO public.documents (id, organization_id, department_id, title, doc_type, version, approved_by, is_active) VALUES
    ('66666666-6666-6666-6666-666666666601', '11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333301', 'SOP-MAINT-04: Induction Motor Overheating & Thermal Inspection', 'sop', '2.1', 'Chief Safety & Maintenance Officer', true),
    ('66666666-6666-6666-6666-666666666602', '11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333301', 'POL-SAFE-01: Lockout-Tagout (LOTO) & Escalation Authority Policy', 'policy', '1.4', 'Plant EHS Head', true)
ON CONFLICT DO NOTHING;

-- Approved SOP Chunks (embeddings populated during Phase 4 ingestion; keyword/text ready now)
INSERT INTO public.document_chunks (id, organization_id, document_id, chunk_index, section_title, page_ref, content, metadata_json) VALUES
    ('77777777-7777-7777-7777-777777777701', '11111111-1111-1111-1111-111111111111', '66666666-6666-6666-6666-666666666601', 1, '1. Initial Thermal Thresholds & Visual Check', 'Page 2, Sec 1.2', 'For Kirloskar Induction Drive Motors (including Machine 04), normal operating casing temperature is up to 75°C. Above 80°C requires immediate maintenance logging; above 90°C requires supervisor escalation. Do NOT open terminal housing while energized. Capture an IR thermometer reading or casing photo before submitting.', '{"equipment_codes":["MCH-04"],"required_fields":["temperature_c","visual_evidence"]}'::jsonb),
    ('77777777-7777-7777-7777-777777777702', '11111111-1111-1111-1111-111111111111', '66666666-6666-6666-6666-666666666601', 2, '2. Cooling Fan & Airflow Inspection Checklist', 'Page 3, Sec 2.1', 'Inspect cooling fan shroud for dust/lint blockage, check bearing vibration noise, and verify ambient ventilation clearance of at least 30 cm. Record abnormal smell or vibration in the incident notes.', '{"equipment_codes":["MCH-04"]}'::jsonb),
    ('77777777-7777-7777-7777-777777777703', '11111111-1111-1111-1111-111111111111', '66666666-6666-6666-6666-666666666602', 1, '3. Authority Boundaries & Mandatory LOTO', 'Page 1, Sec 3.0', 'Frontline operators may inspect externally and raise maintenance requests, but electrical isolation, LOTO locking, and line shutdown authorization must be approved by a certified Maintenance Supervisor.', '{"restricted_actions":["power_shutdown","loto_bypass","safety_signoff"]}'::jsonb)
ON CONFLICT DO NOTHING;

-- Initial Baseline Operational Work Orders (for Eagle Eye baseline)
INSERT INTO public.incidents (id, organization_id, equipment_id, department_id, reported_by, title, description, severity, status, extracted_fields_json, reality_check_json) VALUES
    ('88888888-8888-8888-8888-888888888801', '11111111-1111-1111-1111-111111111111', '55555555-5555-5555-5555-555555555502', '33333333-3333-3333-3333-333333333302', '44444444-4444-4444-4444-444444444401', 'Hydraulic seal weeping on Assembly Press 02', 'Minor oil mist observed near lower piston collar.', 'medium', 'in_progress', '{"equipment":"MCH-02","issue":"Hydraulic seal weeping"}'::jsonb, '{"complete":true,"missing_fields":[]}'::jsonb)
ON CONFLICT DO NOTHING;

INSERT INTO public.work_orders (id, organization_id, incident_id, equipment_id, department_id, created_by, assigned_to, title, description, priority, status) VALUES
    ('99999999-9999-9999-9999-999999999901', '11111111-1111-1111-1111-111111111111', '88888888-8888-8888-8888-888888888801', '55555555-5555-5555-5555-555555555502', '33333333-3333-3333-3333-333333333302', '44444444-4444-4444-4444-444444444401', '44444444-4444-4444-4444-444444444401', 'Inspect & replace Press 02 seal kit', 'Routine hydraulic seal replacement scheduled during shift changeover.', 'medium', 'working')
ON CONFLICT DO NOTHING;
