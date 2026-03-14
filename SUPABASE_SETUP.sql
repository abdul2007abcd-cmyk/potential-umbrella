-- ══════════════════════════════════════════════════════════
--  CampusRide — Complete Supabase Setup
--  Paste this entire file into:
--  Supabase Dashboard → SQL Editor → New Query → Run
-- ══════════════════════════════════════════════════════════

-- 1. Create the drivers table
CREATE TABLE IF NOT EXISTS public.drivers (
  id             UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  name           TEXT        NOT NULL,
  vehicle_number TEXT,
  route          TEXT,
  qr_code        TEXT        NOT NULL UNIQUE,
  is_active      BOOLEAN     DEFAULT true NOT NULL,
  created_at     TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- 2. Indexes for fast QR lookups
CREATE INDEX IF NOT EXISTS idx_drivers_qr_code  ON public.drivers (qr_code);
CREATE INDEX IF NOT EXISTS idx_drivers_is_active ON public.drivers (is_active);

-- 3. Enable Row Level Security
ALTER TABLE public.drivers ENABLE ROW LEVEL SECURITY;

-- 4. Drop old policies if re-running this script
DROP POLICY IF EXISTS "Public can read active drivers"  ON public.drivers;
DROP POLICY IF EXISTS "Public can read all drivers"     ON public.drivers;
DROP POLICY IF EXISTS "Public can insert drivers"       ON public.drivers;
DROP POLICY IF EXISTS "Public can update drivers"       ON public.drivers;
DROP POLICY IF EXISTS "Public can delete drivers"       ON public.drivers;

-- 5. SELECT — anon can read ALL rows (admin needs inactive ones too)
CREATE POLICY "Public can read all drivers"
  ON public.drivers
  FOR SELECT
  TO anon
  USING (true);

-- 6. INSERT — anon can add drivers
CREATE POLICY "Public can insert drivers"
  ON public.drivers
  FOR INSERT
  TO anon
  WITH CHECK (true);

-- 7. UPDATE — anon can toggle is_active
CREATE POLICY "Public can update drivers"
  ON public.drivers
  FOR UPDATE
  TO anon
  USING (true)
  WITH CHECK (true);

-- 8. DELETE — anon can remove drivers
CREATE POLICY "Public can delete drivers"
  ON public.drivers
  FOR DELETE
  TO anon
  USING (true);

-- ══════════════════════════════════════════════════════════
--  Verify everything looks correct
-- ══════════════════════════════════════════════════════════
SELECT 'Table created ✅' AS status WHERE EXISTS (
  SELECT 1 FROM information_schema.tables
  WHERE table_schema = 'public' AND table_name = 'drivers'
);

SELECT 'RLS enabled ✅' AS status WHERE EXISTS (
  SELECT 1 FROM pg_tables
  WHERE schemaname = 'public' AND tablename = 'drivers' AND rowsecurity = true
);

SELECT schemaname, tablename, policyname, cmd, roles
FROM pg_policies
WHERE tablename = 'drivers'
ORDER BY cmd;
