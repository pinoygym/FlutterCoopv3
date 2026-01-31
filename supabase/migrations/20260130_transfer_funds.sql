-- Migration: Create transfer_funds secure function
-- Description: Handles atomic fund transfers between members

CREATE OR REPLACE FUNCTION public.transfer_funds(
  recipient_id UUID, 
  amount DECIMAL(12,2),
  description TEXT DEFAULT 'Fund Transfer'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  sender_id UUID;
  sender_member_id BIGINT;
  recipient_member_id BIGINT;
  sender_balance DECIMAL(12,2);
  tx_reference TEXT;
BEGIN
  -- 1. Get Sender ID
  sender_id := auth.uid();
  
  -- 2. Validate Sender & Get Member ID
  SELECT id, wallet_balance INTO sender_member_id, sender_balance
  FROM public.members
  WHERE user_id = sender_id;
  
  IF sender_member_id IS NULL THEN
    RAISE EXCEPTION 'Sender member record not found';
  END IF;
  
  -- 3. Validate Balance
  IF sender_balance < amount THEN
    RAISE EXCEPTION 'Insufficient funds';
  END IF;
  
  IF amount <= 0 THEN
    RAISE EXCEPTION 'Invalid transfer amount';
  END IF;

  -- 4. Get Recipient Member ID
  SELECT id INTO recipient_member_id
  FROM public.members
  WHERE user_id = recipient_id;
  
  IF recipient_member_id IS NULL THEN
    RAISE EXCEPTION 'Recipient member record not found';
  END IF;

  IF sender_id = recipient_id THEN
    RAISE EXCEPTION 'Cannot transfer funds to yourself';
  END IF;

  -- 5. Generate Reference
  tx_reference := 'TRX-' || to_char(now(), 'YYYYMMDDHH24MISS') || '-' || substring(sender_id::text, 1, 4);

  -- 6. Perform Transfer (Atomic)
  
  -- Deduct from Sender
  UPDATE public.members
  SET wallet_balance = wallet_balance - amount
  WHERE id = sender_member_id;
  
  -- Add to Recipient
  UPDATE public.members
  SET wallet_balance = wallet_balance + amount
  WHERE id = recipient_member_id;
  
  -- Record Sender Transaction
  INSERT INTO public.member_transactions (
    member_id, user_id, type, amount, status, reference_no, description
  ) VALUES (
    sender_member_id, sender_id, 'CASH_OUT', amount, 'COMPLETED', tx_reference || '-OUT', 'Sent to member'
  );
  
  -- Record Recipient Transaction
  INSERT INTO public.member_transactions (
    member_id, user_id, type, amount, status, reference_no, description
  ) VALUES (
    recipient_member_id, recipient_id, 'CASH_IN', amount, 'COMPLETED', tx_reference || '-IN', 'Received from member'
  );

  RETURN jsonb_build_object(
    'success', true, 
    'message', 'Transfer successful',
    'reference', tx_reference,
    'new_balance', sender_balance - amount
  );

EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object(
    'success', false, 
    'message', SQLERRM
  );
END;
$$;
