import { useEffect, useState } from 'react';
import { useAuth } from '../contexts/AuthContext';
import { getDashboard, type LibrarianDashboard, type MemberDashboard } from '../api/client';
import { DashboardLibrarian } from '../components/DashboardLibrarian';
import { DashboardMember } from '../components/DashboardMember';

export function DashboardPage() {
  const { user } = useAuth();
  const [data, setData] = useState<LibrarianDashboard | MemberDashboard | null>(null);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError('');
    getDashboard()
      .then((res) => {
        if (!cancelled) setData(res.data);
      })
      .catch((e) => {
        if (!cancelled) setError(e instanceof Error ? e.message : 'Failed to load dashboard');
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => { cancelled = true; };
  }, []);

  if (loading) return <div className="books-loading">Loading dashboard…</div>;
  if (error) return <div className="books-error">{error}</div>;
  if (!data) return null;

  const isLibrarian = user?.role === 'librarian';
  return isLibrarian ? (
    <DashboardLibrarian data={data as LibrarianDashboard} />
  ) : (
    <DashboardMember data={data as MemberDashboard} />
  );
}
