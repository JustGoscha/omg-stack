-- Scrub sensitive data after importing a staging dump.
-- This runs automatically as part of pull-staging.sh.
--
-- Add scrubbing statements here as your schema evolves.
-- The goal: local dev data should never contain real user PII.

-- Example (uncomment and adapt when you have user tables):
--
-- UPDATE auth.users SET
--   email = 'user-' || id || '@local.test',
--   encrypted_password = '',
--   phone = NULL,
--   raw_user_meta_data = '{}'::jsonb;
--
-- UPDATE public.profiles SET
--   full_name = 'Test User ' || id,
--   avatar_url = NULL;

-- Revoke any API keys or tokens stored in the database:
-- DELETE FROM public.api_keys;
-- TRUNCATE public.sessions;

SELECT 'Scrubbing complete — no tables to scrub yet.' AS status;
