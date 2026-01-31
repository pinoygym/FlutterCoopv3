-- Hardened RLS Policies for FlutterCoopv3
-- This script replaces the permissive "Enable all" policies with restrictive role-based ones.

-- 1. Helper Function to check if user is admin
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM members
    WHERE email = auth.jwt() ->> 'email'
    AND role = 'ADMIN'
    AND status = 'ACTIVE'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Helper Function to get member ID of current user (FIXED)
CREATE OR REPLACE FUNCTION current_member_id()
RETURNS BIGINT AS $$
  SELECT id FROM members WHERE email = auth.jwt() ->> 'email' LIMIT 1;
$$ LANGUAGE sql SECURITY DEFINER;

-- ==========================================
-- MEMBERS TABLE POLICIES
-- ==========================================
DROP POLICY IF EXISTS "Enable all for members" ON members;

CREATE POLICY "Admins have full access to members"
  ON members FOR ALL
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "Members can view their own profile"
  ON members FOR SELECT
  USING (email = auth.jwt() ->> 'email');

CREATE POLICY "Members can update their own profile"
  ON members FOR UPDATE
  USING (email = auth.jwt() ->> 'email')
  WITH CHECK (email = auth.jwt() ->> 'email' AND (NEW.role = OLD.role)); -- Prevent role escalation

-- ==========================================
-- PROJECTS TABLE POLICIES
-- ==========================================
DROP POLICY IF EXISTS "Enable all for projects" ON projects;

CREATE POLICY "Admins have full access to projects"
  ON projects FOR ALL
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "Authenticated users can view projects"
  ON projects FOR SELECT
  USING (auth.role() = 'authenticated');

-- ==========================================
-- TASKS TABLE POLICIES
-- ==========================================
DROP POLICY IF EXISTS "Enable all for tasks" ON tasks;

CREATE POLICY "Admins have full access to tasks"
  ON tasks FOR ALL
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "Authenticated users can view tasks"
  ON tasks FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Assignees can update status"
  ON tasks FOR UPDATE
  USING (assignee_id = current_member_id())
  WITH CHECK (assignee_id = current_member_id());

-- ==========================================
-- PROPOSALS TABLE POLICIES
-- ==========================================
DROP POLICY IF EXISTS "Enable all for proposals" ON proposals;

CREATE POLICY "Admins have full access to proposals"
  ON proposals FOR ALL
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "Authenticated users can view proposals"
  ON proposals FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Authors can manage their own proposals"
  ON proposals FOR ALL
  USING (author_id = current_member_id())
  WITH CHECK (author_id = current_member_id());

-- ==========================================
-- LOAN_PRODUCTS TABLE POLICIES
-- ==========================================
DROP POLICY IF EXISTS "Enable all for loan_products" ON loan_products;

CREATE POLICY "Admins manage products"
  ON loan_products FOR ALL
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "Anyone can view products"
  ON loan_products FOR SELECT
  USING (true);

-- ==========================================
-- LOANS TABLE POLICIES
-- ==========================================
DROP POLICY IF EXISTS "Enable all for loans" ON loans;

CREATE POLICY "Admins have full access to loans"
  ON loans FOR ALL
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "Members can view their own loans"
  ON loans FOR SELECT
  USING (member_id = current_member_id());

-- ==========================================
-- PAYMENTS TABLE POLICIES
-- ==========================================
DROP POLICY IF EXISTS "Enable all for payments" ON payments;

CREATE POLICY "Admins have full access to payments"
  ON payments FOR ALL
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "Members can view their own payments"
  ON payments FOR SELECT
  USING (EXISTS (
    SELECT 1 FROM loans 
    WHERE loans.id = payments.loan_id 
    AND loans.member_id = current_member_id()
  ));
