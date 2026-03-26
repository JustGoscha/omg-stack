-- Deterministic test seed data.
-- Used by CI and local test runs for reproducible test environments.
--
-- Conventions:
--   - Use fixed UUIDs so tests can reference known IDs
--   - Cover all user roles, states, and edge cases
--   - No randomness — identical output on every run
--   - Keep in sync with migrations (update when schema changes)
--
-- Usage:
--   bun run db:seed-test
--   (or in CI: psql "$LOCAL_DB_URL" < supabase/scripts/seed-test.sql)

-- ============================================================
-- Fixed UUIDs for test entities
-- ============================================================
-- Use these constants in your test code for reliable lookups.
--
-- DO NOT use gen_random_uuid() here — determinism is the point.

-- Example UUIDs (uncomment and use as your schema grows):
-- \set user_admin   '00000000-0000-0000-0000-000000000001'
-- \set user_member  '00000000-0000-0000-0000-000000000002'
-- \set user_viewer  '00000000-0000-0000-0000-000000000003'

-- ============================================================
-- Seed data (add sections per table as schema evolves)
-- ============================================================

-- Example:
-- INSERT INTO auth.users (id, email, encrypted_password, email_confirmed_at, role)
-- VALUES
--   (:'user_admin',  'admin@test.local',  '', now(), 'authenticated'),
--   (:'user_member', 'member@test.local', '', now(), 'authenticated'),
--   (:'user_viewer', 'viewer@test.local', '', now(), 'authenticated');

SELECT 'Test seed complete — no tables to seed yet.' AS status;
