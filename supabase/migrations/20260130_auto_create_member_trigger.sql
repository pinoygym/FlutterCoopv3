-- Migration: Auto-create member record on user signup
-- Description: Trigger function to automatically populate members table when new user signs up

-- Create function to handle new user creation
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER 
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO public.members (
    user_id,
    email,
    name,
    role,
    status,
    wallet_balance,
    share_capital,
    savings_balance
  )
  VALUES (
    new.id,
    new.email,
    COALESCE(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)), -- Use metadata name or email prefix
    'MEMBER', -- Default role
    'ACTIVE',
    0.0,
    0.0,
    0.0
  );
  RETURN new;
END;
$$;

-- Create trigger to execute function after user insert
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

COMMENT ON FUNCTION public.handle_new_user() IS 'Automatically creates a member record when a new user signs up';
