-- Migration: Row Level Security policies for members table
-- Description: Implement RLS to control member data access based on user roles

-- Enable RLS on members table
ALTER TABLE public.members ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "Members can view own data" ON public.members;
DROP POLICY IF EXISTS "Members can update own data" ON public.members;
DROP POLICY IF EXISTS "Admins can view all members" ON public.members;
DROP POLICY IF EXISTS "Admins can update all members" ON public.members;
DROP POLICY IF EXISTS "Admins can insert members" ON public.members;
DROP POLICY IF EXISTS "Admins can delete members" ON public.members;

-- Policy: Members can view their own data
CREATE POLICY "Members can view own data"
ON public.members
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

-- Policy: Members can update their own data (limited fields)
CREATE POLICY "Members can update own data"
ON public.members
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (
  auth.uid() = user_id
  -- Prevent members from changing their role or status
  AND role = (SELECT role FROM public.members WHERE user_id = auth.uid())
  AND status = (SELECT status FROM public.members WHERE user_id = auth.uid())
);

-- Policy: Admins can view all members
CREATE POLICY "Admins can view all members"
ON public.members
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE user_id = auth.uid() 
    AND role = 'ADMIN'
  )
);

-- Policy: Admins can update all members
CREATE POLICY "Admins can update all members"
ON public.members
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE user_id = auth.uid() 
    AND role = 'ADMIN'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE user_id = auth.uid() 
    AND role = 'ADMIN'
  )
);

-- Policy: Admins can insert new members
CREATE POLICY "Admins can insert members"
ON public.members
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE user_id = auth.uid() 
    AND role = 'ADMIN'
  )
);

-- Policy: Admins can delete members
CREATE POLICY "Admins can delete members"
ON public.members
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE user_id = auth.uid() 
    AND role = 'ADMIN'
  )
);

COMMENT ON TABLE public.members IS 'Row Level Security enabled - members can only access their own data, admins can access all';
