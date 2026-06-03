-- Ensure `public.app_role` enum contains all required role labels
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'app_role' AND e.enumlabel = 'employee'
  ) THEN
    EXECUTE 'ALTER TYPE public.app_role ADD VALUE ''employee''';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'app_role' AND e.enumlabel = 'manager'
  ) THEN
    EXECUTE 'ALTER TYPE public.app_role ADD VALUE ''manager''';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'app_role' AND e.enumlabel = 'accountant'
  ) THEN
    EXECUTE 'ALTER TYPE public.app_role ADD VALUE ''accountant''';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'app_role' AND e.enumlabel = 'ceo'
  ) THEN
    EXECUTE 'ALTER TYPE public.app_role ADD VALUE ''ceo''';
  END IF;

  -- Ensure 'admin' and 'user' are present as well (safe no-op if already exist)
  IF NOT EXISTS (
    SELECT 1 FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'app_role' AND e.enumlabel = 'admin'
  ) THEN
    EXECUTE 'ALTER TYPE public.app_role ADD VALUE ''admin''';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'app_role' AND e.enumlabel = 'user'
  ) THEN
    EXECUTE 'ALTER TYPE public.app_role ADD VALUE ''user''';
  END IF;
END$$;

-- End migration
