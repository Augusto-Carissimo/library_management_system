import type { LibrarianDashboard } from '../api/client';

function formatDate(value: string): string {
  try {
    const d = new Date(value);
    return Number.isNaN(d.getTime()) ? value : d.toLocaleDateString(undefined, { dateStyle: 'medium' });
  } catch {
    return value;
  }
}

export function DashboardLibrarian({ data }: { data: LibrarianDashboard }) {
  return (
    <div className="dashboard-page">
      <div className="dashboard-stats">
        <div className="dashboard-stat-card">
          <span className="dashboard-stat-value">{data.total_books}</span>
          <span className="dashboard-stat-label">Total books</span>
        </div>
        <div className="dashboard-stat-card">
          <span className="dashboard-stat-value">{data.total_borrowed}</span>
          <span className="dashboard-stat-label">Borrowed</span>
        </div>
        <div className="dashboard-stat-card">
          <span className="dashboard-stat-value">{data.due_today}</span>
          <span className="dashboard-stat-label">Due today</span>
        </div>
      </div>

      <section className="dashboard-section">
        <h3 className="dashboard-section-title">Overdue — members</h3>
        {data.overdue_members.length === 0 ? (
          <p className="dashboard-empty">No overdue borrowings.</p>
        ) : (
          <ul className="dashboard-list">
            {data.overdue_members.map((row, i) => (
              <li key={`${row.user_id}-${row.book_title}-${i}`} className="dashboard-list-item dashboard-list-item-overdue">
                <div className="dashboard-list-item-main">
                  <strong>{row.book_title}</strong>
                  <span className="dashboard-list-item-meta">
                    {row.email}
                    {row.name ? ` · ${row.name}` : ''}
                  </span>
                </div>
                <div className="dashboard-list-item-due">
                  Due {formatDate(row.due_at)} · <span className="dashboard-overdue-days">{row.days_overdue} days overdue</span>
                </div>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}
