-- IMPORTA ANGOLA — read-only readiness audit
-- Run each SELECT separately in the Supabase SQL Editor against project cebzzqdhwhftoremfyys.
-- This file does not create, alter, delete, or modify application data.

-- 1) Required application tables: existence, RLS, policy count and Data API grants.
WITH required(table_name) AS (
  VALUES
    ('profiles'), ('calculation_history'), ('suppliers'), ('supplier_products'),
    ('user_favorites'), ('premium_plans'), ('premium_payment_settings'),
    ('premium_payment_requests'), ('premium_subscriptions'), ('importa_ja_students'),
    ('academy_categories'), ('academy_products'), ('academy_cohorts'),
    ('academy_orders'), ('academy_payment_requests'), ('academy_enrollments'),
    ('academy_course_modules'), ('academy_course_lessons'),
    ('academy_lesson_progress'), ('academy_attendance'), ('academy_certificates'),
    ('ai_daily_usage'), ('ai_quota_reservations'), ('ai_request_rate_limits')
)
SELECT
  r.table_name,
  (c.oid IS NOT NULL) AS exists_in_public,
  COALESCE(c.relrowsecurity, false) AS rls_enabled,
  COALESCE(c.relforcerowsecurity, false) AS rls_forced,
  (SELECT count(*) FROM pg_policies p
   WHERE p.schemaname = 'public' AND p.tablename = r.table_name) AS policy_count,
  CASE WHEN c.oid IS NULL THEN false ELSE has_table_privilege('anon', c.oid, 'SELECT') END AS anon_can_select,
  CASE WHEN c.oid IS NULL THEN false ELSE has_table_privilege('authenticated', c.oid, 'SELECT') END AS authenticated_can_select
FROM required r
LEFT JOIN pg_class c ON c.relname = r.table_name
LEFT JOIN pg_namespace n ON n.oid = c.relnamespace AND n.nspname = 'public'
WHERE c.oid IS NULL OR n.oid IS NOT NULL
ORDER BY r.table_name;

-- 2) Functions called by the app/admin UI and critical authorization helpers.
WITH required(function_name) AS (
  VALUES
    ('admin_access_check'), ('save_my_profile'), ('get_ai_quota_status'),
    ('cancel_my_academy_order'), ('academy_verify_certificate'),
    ('academy_issue_certificate'), ('academy_review_payment'),
    ('review_premium_payment'), ('has_role'), ('is_current_user_admin'),
    ('consume_ai_rate_limit'), ('reserve_ai_quota')
)
SELECT
  r.function_name,
  p.oid::regprocedure::text AS signature,
  p.prosecdef AS security_definer,
  has_function_privilege('anon', p.oid, 'EXECUTE') AS anon_can_execute,
  has_function_privilege('authenticated', p.oid, 'EXECUTE') AS authenticated_can_execute
FROM required r
LEFT JOIN pg_proc p ON p.proname = r.function_name
LEFT JOIN pg_namespace n ON n.oid = p.pronamespace AND n.nspname = 'public'
WHERE p.oid IS NULL OR n.oid IS NOT NULL
ORDER BY r.function_name, signature;

-- 3) Storage buckets required by uploads/downloads.
SELECT id AS bucket_id, name, public, file_size_limit, allowed_mime_types
FROM storage.buckets
WHERE id IN ('academy-private', 'premium-proofs')
ORDER BY id;

-- 4) Exposed public tables with grants but without RLS (potential data exposure).
SELECT
  c.relname AS table_name,
  has_table_privilege('anon', c.oid, 'SELECT') AS anon_can_select,
  has_table_privilege('authenticated', c.oid, 'SELECT') AS authenticated_can_select,
  c.relrowsecurity AS rls_enabled
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relkind IN ('r', 'p')
  AND (has_table_privilege('anon', c.oid, 'SELECT')
       OR has_table_privilege('authenticated', c.oid, 'SELECT'))
  AND NOT c.relrowsecurity
ORDER BY c.relname;
