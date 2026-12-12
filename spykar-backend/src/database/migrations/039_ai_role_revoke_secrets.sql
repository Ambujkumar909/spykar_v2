-- ─── Migration 039: keep session + licence tables away from AI SQL ───────────
-- Migration 025 gave spykar_ai SELECT on every table the app creates later
-- (ALTER DEFAULT PRIVILEGES). That silently included tables that are not
-- business data:
--   auth_sessions  every user's IP, browser and sign-in times (029)
--   license_keys   applied licence keys (038)
--   license_clock  licence anti-rollback clock (038)
-- so any signed-in user could ask the chatbot to list them. Take them back.
-- A NEW table holding secrets or personal data must get the same REVOKE (and a
-- name in FORBIDDEN_OBJECTS in ai.controller.js).
--
-- Runs as the app user, which owns these tables and made the grants, so no
-- superuser is needed. Does nothing when spykar_ai was never created.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'spykar_ai') THEN
    REVOKE ALL ON auth_sessions, license_keys, license_clock FROM spykar_ai;
    RAISE NOTICE 'spykar_ai: access to auth_sessions, license_keys, license_clock revoked';
  END IF;
EXCEPTION WHEN insufficient_privilege THEN
  RAISE NOTICE 'spykar_ai grants NOT changed (not the table owner). Run this file as postgres.';
END $$;
