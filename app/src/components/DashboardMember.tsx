import type { MemberBorrowingItem, MemberDashboard } from '../api/client';

function formatDate(value: string): string {
  try {
    const d = new Date(value);
    return Number.isNaN(d.getTime()) ? value : d.toLocaleDateString(undefined, { dateStyle: 'medium' });
  } catch {
    return value;
  }
}

function BorrowingRow({ item }: { item: MemberBorrowingItem }) {
  const isOverdue = item.overdue;
  return (
    <li className={`dashboard-list-item ${isOverdue ? 'dashboard-list-item-overdue' : ''}`}>
      <div className="dashboard-list-item-main">
        <strong>{item.book_title}</strong>
        <span className="dashboard-list-item-meta">{item.author}</span>
      </div>
      <div className="dashboard-list-item-due">
        Due {formatDate(item.due_at)}
        {isOverdue && <span className="dashboard-overdue-days"> · {item.days_overdue} days overdue</span>}
      </div>
    </li>
  );
}

export function DashboardMember({ data }: { data: MemberDashboard }) {
  const borrowed = [
    ...data.overdue_borrowings,
    ...data.active_borrowings.filter((a) => !data.overdue_borrowings.some((o) => o.borrowing_id === a.borrowing_id)),
  ];

  return (
    <div className="dashboard-page">
      <section className="dashboard-section">
        <h3 className="dashboard-section-title">My borrowed books</h3>
        {borrowed.length === 0 ? (
          <p className="dashboard-empty">You have no active borrowings.</p>
        ) : (
          <ul className="dashboard-list">
            {borrowed.map((item) => (
              <BorrowingRow key={item.borrowing_id} item={item} />
            ))}
          </ul>
        )}
      </section>

      {data.returned_borrowings.length > 0 && (
        <section className="dashboard-section">
          <h3 className="dashboard-section-title">Recently returned</h3>
          <ul className="dashboard-list">
            {data.returned_borrowings.slice(0, 10).map((item) => (
              <li key={item.borrowing_id} className="dashboard-list-item">
                <div className="dashboard-list-item-main">
                  <strong>{item.book_title}</strong>
                  <span className="dashboard-list-item-meta">{item.author}</span>
                </div>
                <div className="dashboard-list-item-due">
                  Returned {item.returned_at ? formatDate(item.returned_at) : '—'}
                </div>
              </li>
            ))}
          </ul>
        </section>
      )}
    </div>
  );
}
