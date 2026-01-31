-- Database-side statistics aggregation for better scalability
CREATE OR REPLACE FUNCTION get_dashboard_stats()
RETURNS JSON AS $$
DECLARE
  result JSON;
BEGIN
  SELECT json_build_object(
    'totalMembers', (SELECT COUNT(*) FROM members),
    'totalLoans', (SELECT COUNT(*) FROM loans),
    'totalProjects', (SELECT COUNT(*) FROM projects),
    'totalDisbursed', (SELECT COALESCE(SUM(amount), 0) FROM loans WHERE status IN ('ACTIVE', 'APPROVED', 'DISBURSED')),
    'totalOutstanding', (SELECT COALESCE(SUM(amount), 0) FROM loans WHERE status = 'ACTIVE')
  ) INTO result;
  
  RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
