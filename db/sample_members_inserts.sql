-- Sample data and supporting tables for IKC FITNESS scenario
-- Run this in Supabase SQL Editor (or any Postgres) while connected to your project.
-- This file creates example rows for packages, equipment, members and entry-exit records.
-- NOTE: If you enabled Row Level Security (RLS) and require an `owner` column, see the commented examples.

-- ========== Packages (if not exists) ==========
CREATE TABLE IF NOT EXISTS packages (
	packageid bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	packagename text NOT NULL,
	duration_months integer NOT NULL,
	price numeric(10,2) NOT NULL,
	orgtype text DEFAULT 'general',
	currency text DEFAULT 'TRY',
	created_at timestamptz DEFAULT now()
);

-- Sample packages
INSERT INTO packages (packagename, duration_months, price, orgtype, currency)
VALUES
('Basic', 1, 150.00, 'External', 'TRY'),
('Student Monthly', 1, 75.00, 'Student', 'TRY'),
('Premium Quarterly', 3, 400.00, 'General', 'TRY')
ON CONFLICT DO NOTHING;

-- ========== Equipment (if not exists) ==========
CREATE TABLE IF NOT EXISTS equipment (
	equipmentid bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	equipmentname text NOT NULL,
	category text NOT NULL,
	status text DEFAULT 'Active',
	imageurl text,
	created_at timestamptz DEFAULT now()
);

INSERT INTO equipment (equipmentname, category, status) VALUES
('Treadmill A', 'Cardio', 'Active'),
('Stationary Bike 1', 'Cardio', 'In Use'),
('Bench Press 1', 'Weight', 'Active'),
('Squat Rack', 'Weight', 'Unavailable')
ON CONFLICT DO NOTHING;

-- ========== Entry/Exit Records (if not exists) ==========
CREATE TABLE IF NOT EXISTS entryexitrecords (
	recordid bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nationalid text NOT NULL,
	entrytimestamp timestamptz NOT NULL,
	exittimestamp timestamptz,
	created_at timestamptz DEFAULT now()
);

-- ========== Members (sample inserts) ==========
-- The `members` table is assumed to exist already (you created it earlier).
-- We include passwordHash placeholders (use real bcrypt hashes in production).

-- Ensure `passwordhash` column exists (some earlier table versions may lack it)
ALTER TABLE members
ADD COLUMN IF NOT EXISTS passwordhash text;

-- Ensure `owner` column exists for linking to Supabase Auth users (uuid)
ALTER TABLE members
ADD COLUMN IF NOT EXISTS owner uuid;

-- Ensure `email` column exists so we can lookup by national ID
ALTER TABLE members
ADD COLUMN IF NOT EXISTS email text;

-- Optional: Enable Row Level Security and add safe policies so users can only access their own row.
-- Run these in your Supabase SQL Editor once (they enable RLS on `members`).
-- If you enable RLS, be sure to set `owner` when inserting from the client (owner = auth.user!.id).
-- NOTE: If you already enabled RLS and have policies, review them before running these.
ALTER TABLE members ENABLE ROW LEVEL SECURITY;

-- Allow select only for owner
CREATE POLICY IF NOT EXISTS "Allow select for owner"
ON members FOR SELECT
USING (owner = auth.uid());

-- Allow insert where owner matches auth.uid()
CREATE POLICY IF NOT EXISTS "Allow insert for owner"
ON members FOR INSERT
WITH CHECK (owner = auth.uid());

-- Allow update/delete only by owner
CREATE POLICY IF NOT EXISTS "Allow update for owner"
ON members FOR UPDATE
USING (owner = auth.uid())
WITH CHECK (owner = auth.uid());

CREATE POLICY IF NOT EXISTS "Allow delete for owner"
ON members FOR DELETE
USING (owner = auth.uid());



INSERT INTO members (nationalid, fullname, gender, birthyear, membertype, passwordhash, currentpackageid, packagestartdate, packageenddate, remainingdays, membershipstatus, created_at)
VALUES
('10000000001', 'Ahsen Keçeci', 'F', 2002, 'Student', '$2b$12$EXAMPLEHASHAhsen', 2, '2025-09-01T00:00:00Z', '2025-12-01T23:59:59Z', 30, 'active', now()),
('10000000002', 'Fatma Yıldız', 'F', 2001, 'Student', '$2b$12$EXAMPLEHASHFatma', 2, '2025-10-01T00:00:00Z', '2025-11-30T23:59:59Z', 0, 'expired', now()),
('10000000003', 'Dilan Elif Başboğa', 'F', 2000, 'Staff', '$2b$12$EXAMPLEHASHDilan', 3, '2025-08-01T00:00:00Z', '2025-11-30T23:59:59Z', 0, 'expired', now()),
('10000000004', 'Mehmet Öğrenci', 'M', 2003, 'Student', '$2b$12$EXAMPLEHASHMehmet', 2, '2025-11-01T00:00:00Z', '2025-12-01T23:59:59Z', 30, 'active', now()),
('10000000005', 'External Üye', 'M', 1995, 'External', '$2b$12$EXAMPLEHASHEXTERN', 1, '2025-11-15T00:00:00Z', '2025-12-14T23:59:59Z', 13, 'active', now()),
('10000000006', 'Pasif Üye', 'F', 1998, 'External', '$2b$12$EXAMPLEHASHPASIF', NULL, NULL, NULL, NULL, 'passive', now())
ON CONFLICT DO NOTHING;

-- If you use RLS with an `owner uuid` column, uncomment and set owner UUIDs appropriately.
-- Example with owner (replace <UUID> with actual auth.uid() values):
-- INSERT INTO members (nationalid, fullname, gender, birthyear, membertype, passwordhash, currentpackageid, packagestartdate, packageenddate, remainingdays, membershipstatus, owner, created_at)
-- VALUES ('10000000007', 'RLS Kullanıcı', 'M', 1994, 'Student', '$2b$12$EXAMPLE', 2, '2025-11-01T00:00:00Z', '2025-12-01T23:59:59Z', 30, 'active', '<UUID>', now());

-- ========== Sample entry/exit records ==========
INSERT INTO entryexitrecords (nationalid, entrytimestamp, exittimestamp)
VALUES
('10000000001', '2025-11-24T08:15:00Z', '2025-11-24T09:20:00Z'),
('10000000004', '2025-11-24T09:00:00Z', NULL), -- currently inside
('10000000005', '2025-11-23T18:30:00Z', '2025-11-23T19:45:00Z')
ON CONFLICT DO NOTHING;

-- Quick verify selects
SELECT id, nationalid, fullname, membertype, membershipstatus, remainingdays, currentpackageid FROM members ORDER BY id;
SELECT * FROM packages ORDER BY packageid;
SELECT * FROM equipment ORDER BY equipmentid;
SELECT * FROM entryexitrecords ORDER BY recordid DESC LIMIT 10;

