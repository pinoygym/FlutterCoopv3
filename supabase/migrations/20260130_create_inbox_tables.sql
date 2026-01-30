-- Migration: Create inbox tables for messaging and notifications
-- Description: Adds messages and notifications tables with RLS policies

-- ============================================
-- MESSAGES TABLE
-- ============================================

CREATE TABLE IF NOT EXISTS public.messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sender_id BIGINT NOT NULL REFERENCES public.members(id) ON DELETE CASCADE,
  recipient_id BIGINT NOT NULL REFERENCES public.members(id) ON DELETE CASCADE,
  subject TEXT NOT NULL,
  body TEXT NOT NULL,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Add indexes for performance
CREATE INDEX IF NOT EXISTS idx_messages_recipient_id ON public.messages(recipient_id);
CREATE INDEX IF NOT EXISTS idx_messages_sender_id ON public.messages(sender_id);
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON public.messages(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_messages_read_at ON public.messages(read_at) WHERE read_at IS NULL;

-- Add RLS policies for messages
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Users can read messages where they are sender or recipient
CREATE POLICY "Users can read their own messages"
  ON public.messages
  FOR SELECT
  USING (
    sender_id IN (SELECT id FROM public.members WHERE user_id = auth.uid())
    OR recipient_id IN (SELECT id FROM public.members WHERE user_id = auth.uid())
  );

-- Users can send messages (insert)
CREATE POLICY "Users can send messages"
  ON public.messages
  FOR INSERT
  WITH CHECK (
    sender_id IN (SELECT id FROM public.members WHERE user_id = auth.uid())
  );

-- Users can update their own received messages (mark as read)
CREATE POLICY "Users can update received messages"
  ON public.messages
  FOR UPDATE
  USING (
    recipient_id IN (SELECT id FROM public.members WHERE user_id = auth.uid())
  );

-- Users can delete their own sent or received messages
CREATE POLICY "Users can delete their own messages"
  ON public.messages
  FOR DELETE
  USING (
    sender_id IN (SELECT id FROM public.members WHERE user_id = auth.uid())
    OR recipient_id IN (SELECT id FROM public.members WHERE user_id = auth.uid())
  );

-- ============================================
-- NOTIFICATIONS TABLE
-- ============================================

CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('info', 'warning', 'success', 'error', 'announcement')),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  action_url TEXT,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Add indexes for performance
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON public.notifications(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_read_at ON public.notifications(read_at) WHERE read_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_notifications_type ON public.notifications(type);

-- Add RLS policies for notifications
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Users can only read their own notifications
CREATE POLICY "Users can read their own notifications"
  ON public.notifications
  FOR SELECT
  USING (user_id = auth.uid());

-- Only admins can create notifications (for now, we'll handle this via service role)
-- Users can update their own notifications (mark as read)
CREATE POLICY "Users can update their own notifications"
  ON public.notifications
  FOR UPDATE
  USING (user_id = auth.uid());

-- Users can delete their own notifications
CREATE POLICY "Users can delete their own notifications"
  ON public.notifications
  FOR DELETE
  USING (user_id = auth.uid());

-- ============================================
-- TRIGGERS
-- ============================================

-- Update updated_at timestamp on messages
CREATE OR REPLACE FUNCTION update_messages_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER messages_updated_at_trigger
  BEFORE UPDATE ON public.messages
  FOR EACH ROW
  EXECUTE FUNCTION update_messages_updated_at();

-- ============================================
-- COMMENTS
-- ============================================

COMMENT ON TABLE public.messages IS 'Stores messages between members';
COMMENT ON TABLE public.notifications IS 'Stores system notifications for users';
COMMENT ON COLUMN public.messages.sender_id IS 'Member who sent the message';
COMMENT ON COLUMN public.messages.recipient_id IS 'Member who receives the message';
COMMENT ON COLUMN public.messages.read_at IS 'Timestamp when message was read (NULL if unread)';
COMMENT ON COLUMN public.notifications.type IS 'Type of notification: info, warning, success, error, announcement';
COMMENT ON COLUMN public.notifications.action_url IS 'Optional URL to navigate to when notification is tapped';
