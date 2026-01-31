-- Migration: Add user_id foreign key to members table
-- Description: Links members table to auth.users for better data integrity

-- Step 1: Add user_id column (nullable initially for backfill)
ALTER TABLE public.members 
ADD COLUMN IF NOT EXISTS user_id UUID;

-- Step 2: Backfill user_id by matching email addresses
UPDATE public.members m
SET user_id = au.id
FROM auth.users au
WHERE m.email = au.email
AND m.user_id IS NULL;

-- Step 3: Add foreign key constraint with cascade delete
ALTER TABLE public.members
ADD CONSTRAINT fk_members_user_id 
FOREIGN KEY (user_id) 
REFERENCES auth.users(id) 
ON DELETE CASCADE;

-- Step 4: Create index for performance
CREATE INDEX IF NOT EXISTS idx_members_user_id 
ON public.members(user_id);

-- Step 5: Add unique constraint to enforce 1:1 relationship
ALTER TABLE public.members
ADD CONSTRAINT unique_members_user_id 
UNIQUE (user_id);

-- Step 6: Make user_id NOT NULL (after backfill)
-- Note: Only uncomment this after verifying all records are backfilled
-- ALTER TABLE public.members ALTER COLUMN user_id SET NOT NULL;

COMMENT ON COLUMN public.members.user_id IS 'Foreign key to auth.users.id - links member to authentication user';
