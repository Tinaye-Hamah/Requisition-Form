-- Create a sequence for requisition numbers and replace trigger to use it
-- 1) Drop existing trigger and function (if present)
DROP TRIGGER IF EXISTS set_req_number ON public.requisitions;
DROP FUNCTION IF EXISTS public.generate_req_number();

-- 2) Create sequence if it doesn't exist
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relkind = 'S' AND relname = 'requisition_number_seq') THEN
    CREATE SEQUENCE public.requisition_number_seq START 1;
  END IF;
END$$;

-- 3) Initialize sequence to the current max number to avoid collisions
DO $$
DECLARE
  max_num INTEGER;
BEGIN
  SELECT COALESCE(MAX(CAST(SUBSTRING(req_number FROM 5) AS INTEGER)), 0) INTO max_num FROM public.requisitions;
  PERFORM setval('public.requisition_number_seq', GREATEST(max_num, 0));
END$$;

-- 4) Create a new generator function that uses the sequence (atomic and safe for concurrency)
CREATE OR REPLACE FUNCTION public.generate_req_number()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
DECLARE
  next_num BIGINT;
BEGIN
  next_num := nextval('public.requisition_number_seq');
  NEW.req_number := 'REQ-' || LPAD(next_num::TEXT, 3, '0');
  RETURN NEW;
END;
$$;

-- 5) Recreate trigger that fires when req_number is NULL or empty
CREATE TRIGGER set_req_number
BEFORE INSERT ON public.requisitions
FOR EACH ROW
WHEN (NEW.req_number IS NULL OR NEW.req_number = '')
EXECUTE FUNCTION public.generate_req_number();

-- End migration
