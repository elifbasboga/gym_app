-- Create a dedicated login role for your friend with full read/write on the public schema.
-- How to use:
-- 1) Replace the password below with a STRONG password.
-- 2) Run this script in Supabase SQL Editor (recommended) or via psql as a superuser/admin.
-- 3) Share only the new role's credentials (not the 'postgres' superuser!)
-- 4) RLS note: Row Level Security still applies in Postgres. See the optional policy templates below
--    if some tables are protected by RLS and your friend should bypass those policies.

-- CHANGE THIS PASSWORD BEFORE RUNNING
DO $$ BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_roles WHERE rolname = 'friend_rw'
  ) THEN
    RAISE NOTICE 'Role friend_rw already exists. Skipping CREATE ROLE.';
  ELSE
    EXECUTE $cmd$CREATE ROLE friend_rw
      LOGIN
      PASSWORD 'elo_123'
      NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION$cmd$;
  END IF;
END $$;

-- Grant schema and object privileges on public
GRANT USAGE ON SCHEMA public TO friend_rw;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO friend_rw;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO friend_rw;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO friend_rw;

-- Ensure future objects also grant rights to friend_rw by default
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO friend_rw;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO friend_rw;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT EXECUTE ON FUNCTIONS TO friend_rw;

-- OPTIONAL: If you have other schemas (e.g., storage, auth) and want to grant access, duplicate the GRANTs above for those schemas.
-- Example:
-- GRANT USAGE ON SCHEMA storage TO friend_rw;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA storage TO friend_rw;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA storage GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO friend_rw;

-- RLS NOTES ---------------------------------------------------------------
-- Row Level Security (RLS) applies to direct SQL connections as well.
-- If a table has RLS enabled and restrictive policies, friend_rw may still be blocked.
-- You have a few options per table (choose carefully):
-- A) Add a permissive policy for friend_rw on that table (recommended over disabling RLS).
-- B) Temporarily disable RLS for that table (not recommended long-term).

-- A) Example permissive policies (repeat for each table that needs it):
-- Enable RLS if not already enabled
-- ALTER TABLE public.members ENABLE ROW LEVEL SECURITY;
-- Allow friend_rw to do anything on members
-- CREATE POLICY friend_rw_all_members ON public.members
--   FOR ALL TO friend_rw
--   USING (true)
--   WITH CHECK (true);

-- Do the same for other tables as needed, e.g. entryexitrecords:
-- ALTER TABLE public.entryexitrecords ENABLE ROW LEVEL SECURITY;
-- CREATE POLICY friend_rw_all_entryexit ON public.entryexitrecords
--   FOR ALL TO friend_rw
--   USING (true)
--   WITH CHECK (true);

-- B) Example to disable RLS (use sparingly):
-- ALTER TABLE public.members DISABLE ROW LEVEL SECURITY;
