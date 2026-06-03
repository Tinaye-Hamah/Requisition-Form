-- Update RLS policies to allow elevated roles (manager, accountant, ceo, admin)
-- 1) Drop existing policies that are too restrictive
DROP POLICY IF EXISTS "Users can view own requisitions" ON public.requisitions;
DROP POLICY IF EXISTS "Admins can update requisitions" ON public.requisitions;

-- 2) Create broader SELECT policy to allow managers/accountants/ceo/admins to view all
CREATE POLICY "Users can view own requisitions" ON public.requisitions
FOR SELECT
USING (
  auth.uid() = user_id
  OR EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = auth.uid()::uuid AND ur.role = 'admin'
  )
  OR EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = auth.uid()::uuid AND ur.role = 'manager'
  )
  OR EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = auth.uid()::uuid AND ur.role = 'accountant'
  )
  OR EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = auth.uid()::uuid AND ur.role = 'ceo'
  )
);

-- 3) Ensure inserts still require the user to be the owner
DROP POLICY IF EXISTS "Users can create requisitions" ON public.requisitions;
CREATE POLICY "Users can create requisitions" ON public.requisitions
FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- 4) Allow elevated roles to perform updates (approve/reject)
CREATE POLICY "Elevated roles can update requisitions" ON public.requisitions
FOR UPDATE
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = auth.uid()::uuid AND ur.role IN ('admin','manager','accountant','ceo')
  )
);

-- End migration
