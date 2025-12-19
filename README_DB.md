Supabase / PostgreSQL - Members table setup

Run this SQL in your Supabase SQL editor (or any Postgres) to create the `members` table expected by the app:

```sql
CREATE TABLE IF NOT EXISTS members (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nationalid text,
  fullname text,
  gender text,
  birthyear integer,
  membertype text,
  currentpackageid integer,
  packagestartdate timestamptz,
  packageenddate timestamptz,
  remainingdays integer,
  membershipstatus text,
  created_at timestamptz DEFAULT now()
);

-- Optional: allow anon role to read (configure your Row Level Security policies appropriately)
```

How to use
- Put your Supabase URL and ANON KEY into `lib/main.dart` placeholders.
- Run `flutter pub get` then `flutter run -d macos` (or target iOS/android).
