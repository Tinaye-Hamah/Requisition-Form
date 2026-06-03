-- Assign user role on signup and backfill existing users
-- 1) Create function to insert role from auth.users.raw_user_meta_data
CREATE OR REPLACE FUNCTION public.handle_new_user_add_role()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM 1 FROM public.user_roles WHERE user_id = NEW.id LIMIT 1;
  IF NOT FOUND THEN
    INSERT INTO public.user_roles (user_id, role)
    VALUES (
      NEW.id,
      -- coerce missing/empty values to 'employee'
      COALESCE(NULLIF(NEW.raw_user_meta_data->>'role', ''), 'employee')::public.app_role
    );
  END IF;
  RETURN NEW;
END;
$$;

-- 2) Create trigger to run after auth.users insertion
DROP TRIGGER IF EXISTS on_auth_user_created_add_role ON auth.users;
CREATE TRIGGER on_auth_user_created_add_role
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user_add_role();

-- 3) Backfill existing auth.users where user_roles missing
INSERT INTO public.user_roles (user_id, role)
SELECT u.id, COALESCE(NULLIF(u.raw_user_meta_data->>'role', ''), 'employee')::public.app_role
FROM auth.users u
LEFT JOIN public.user_roles r ON r.user_id = u.id
WHERE r.user_id IS NULL;

-- End migration
