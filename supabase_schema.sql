-- Supabase Database Schema Setup
-- Run this SQL in your Supabase SQL Editor

-- Members table
CREATE TABLE IF NOT EXISTS members (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  role TEXT DEFAULT 'MEMBER',
  status TEXT DEFAULT 'PENDING',
  bio TEXT,
  skills TEXT,
  wallet_balance REAL DEFAULT 0,
  share_capital REAL DEFAULT 0,
  savings_balance REAL DEFAULT 0,
  profile_image TEXT,
  address TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Projects table
CREATE TABLE IF NOT EXISTS projects (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  status TEXT DEFAULT 'PLANNED',
  progress REAL DEFAULT 0,
  due_date TEXT,
  leader_id BIGINT REFERENCES members(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tasks table
CREATE TABLE IF NOT EXISTS tasks (
  id BIGSERIAL PRIMARY KEY,
  project_id BIGINT REFERENCES projects(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  assignee_id BIGINT REFERENCES members(id) ON DELETE SET NULL,
  status TEXT DEFAULT 'TODO',
  points INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Proposals table
CREATE TABLE IF NOT EXISTS proposals (
  id BIGSERIAL PRIMARY KEY,
  project_id BIGINT REFERENCES projects(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  author_id BIGINT REFERENCES members(id) ON DELETE CASCADE,
  status TEXT DEFAULT 'OPEN',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Loan Products table
CREATE TABLE IF NOT EXISTS loan_products (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  interest_rate REAL NOT NULL,
  duration_days INTEGER NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Loans table
CREATE TABLE IF NOT EXISTS loans (
  id BIGSERIAL PRIMARY KEY,
  member_id BIGINT REFERENCES members(id) ON DELETE CASCADE,
  product_id BIGINT REFERENCES loan_products(id) ON DELETE RESTRICT,
  amount REAL NOT NULL,
  status TEXT DEFAULT 'PENDING',
  disbursed_date TIMESTAMPTZ,
  due_date TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Payments table
CREATE TABLE IF NOT EXISTS payments (
  id BIGSERIAL PRIMARY KEY,
  loan_id BIGINT REFERENCES loans(id) ON DELETE CASCADE,
  amount REAL NOT NULL,
  date TIMESTAMPTZ DEFAULT NOW(),
  reference TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security (RLS)
ALTER TABLE members ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE proposals ENABLE ROW LEVEL SECURITY;
ALTER TABLE loan_products ENABLE ROW LEVEL SECURITY;
ALTER TABLE loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

-- Create policies (allow all operations for now - adjust based on your security needs)
-- You can make these more restrictive based on user authentication

-- Members policies
DROP POLICY IF EXISTS "Enable all for members" ON members;
CREATE POLICY "Enable all for members" ON members FOR ALL USING (true) WITH CHECK (true);

-- Projects policies
DROP POLICY IF EXISTS "Enable all for projects" ON projects;
CREATE POLICY "Enable all for projects" ON projects FOR ALL USING (true) WITH CHECK (true);

-- Tasks policies
DROP POLICY IF EXISTS "Enable all for tasks" ON tasks;
CREATE POLICY "Enable all for tasks" ON tasks FOR ALL USING (true) WITH CHECK (true);

-- Proposals policies
DROP POLICY IF EXISTS "Enable all for proposals" ON proposals;
CREATE POLICY "Enable all for proposals" ON proposals FOR ALL USING (true) WITH CHECK (true);

-- Loan Products policies
DROP POLICY IF EXISTS "Enable all for loan_products" ON loan_products;
CREATE POLICY "Enable all for loan_products" ON loan_products FOR ALL USING (true) WITH CHECK (true);

-- Loans policies
DROP POLICY IF EXISTS "Enable all for loans" ON loans;
CREATE POLICY "Enable all for loans" ON loans FOR ALL USING (true) WITH CHECK (true);

-- Payments policies
DROP POLICY IF EXISTS "Enable all for payments" ON payments;
CREATE POLICY "Enable all for payments" ON payments FOR ALL USING (true) WITH CHECK (true);

-- Insert some sample data for testing (optional)
INSERT INTO members (name, email, phone, role, status, wallet_balance, share_capital, savings_balance)
VALUES 
  ('John Doe', 'john@example.com', '123-456-7890', 'ADMIN', 'ACTIVE', 1000.0, 5000.0, 2000.0),
  ('Cybergada', 'cybergada@gmail.com', '000-000-0000', 'SUPER_ADMIN', 'ACTIVE', 0.0, 0.0, 0.0),

  ('Jane Smith', 'jane@example.com', '098-765-4321', 'MEMBER', 'ACTIVE', 500.0, 3000.0, 1500.0)
ON CONFLICT DO NOTHING;

INSERT INTO loan_products (name, interest_rate, duration_days)
VALUES 
  ('Personal Loan', 5.5, 365),
  ('Business Loan', 7.0, 730),
  ('Emergency Loan', 3.0, 180)
ON CONFLICT DO NOTHING;
