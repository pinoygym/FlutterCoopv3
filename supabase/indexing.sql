-- Database Indexing for Performance
-- Foreign Key Indexes
CREATE INDEX IF NOT EXISTS idx_projects_leader_id ON projects(leader_id);
CREATE INDEX IF NOT EXISTS idx_tasks_project_id ON tasks(project_id);
CREATE INDEX IF NOT EXISTS idx_tasks_assignee_id ON tasks(assignee_id);
CREATE INDEX IF NOT EXISTS idx_proposals_project_id ON proposals(project_id);
CREATE INDEX IF NOT EXISTS idx_proposals_author_id ON proposals(author_id);
CREATE INDEX IF NOT EXISTS idx_loans_member_id ON loans(member_id);
CREATE INDEX IF NOT EXISTS idx_loans_product_id ON loans(product_id);
CREATE INDEX IF NOT EXISTS idx_payments_loan_id ON payments(loan_id);

-- Search Indexes
CREATE INDEX IF NOT EXISTS idx_members_name_email ON members USING GIN (to_tsvector('english', name || ' ' || COALESCE(email, '')));
CREATE INDEX IF NOT EXISTS idx_projects_title ON projects USING GIN (to_tsvector('english', title));
