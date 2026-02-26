import { useEffect, useState } from 'react';
import { useAuth } from '../contexts/AuthContext';
import { getBooks, getBorrowings } from '../api/client';
import type { Book } from '../api/client';
import { BookCardMember } from '../components/BookCardMember';
import { BookCardLibrarian } from '../components/BookCardLibrarian';

const PER_PAGE = 12;

export function BooksPage() {
  const { user } = useAuth();
  const [books, setBooks] = useState<Book[]>([]);
  const [meta, setMeta] = useState<{ current_page: number; total_pages: number; total: number } | null>(null);
  const [bookStatusMap, setBookStatusMap] = useState<Map<number, 'borrowing' | 'overdue'>>(new Map());
  const [bookDueAtMap, setBookDueAtMap] = useState<Map<number, string>>(new Map());
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(1);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const isLibrarian = user?.role === 'librarian';

  useEffect(() => {
    setPage(1);
  }, [search]);

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError('');
    const q = search.trim() || undefined;
    Promise.all([
      getBooks({ page, per_page: PER_PAGE, q }).then((r) => ({ data: r.data, meta: r.meta })),
      isLibrarian ? Promise.resolve([]) : getBorrowings({ status: 'active' }).then((r) => r.data),
    ])
      .then(([booksResult, borrowings]) => {
        if (cancelled) return;
        setBooks(booksResult.data);
        setMeta(booksResult.meta);
        if (!isLibrarian) {
          const map = new Map<number, 'borrowing' | 'overdue'>();
          const dueAtMap = new Map<number, string>();
          const now = new Date();
          borrowings.forEach((b) => {
            map.set(b.book_id, new Date(b.due_at) < now ? 'overdue' : 'borrowing');
            dueAtMap.set(b.book_id, b.due_at);
          });
          setBookStatusMap(map);
          setBookDueAtMap(dueAtMap);
        }
      })
      .catch((e) => {
        if (!cancelled) setError(e instanceof Error ? e.message : 'Failed to load');
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => { cancelled = true; };
  }, [isLibrarian, page, search]);

  function handleBorrowed() {
    getBorrowings({ status: 'active' })
      .then((r) => {
        const map = new Map<number, 'borrowing' | 'overdue'>();
        const dueAtMap = new Map<number, string>();
        const now = new Date();
        r.data.forEach((b) => {
          map.set(b.book_id, new Date(b.due_at) < now ? 'overdue' : 'borrowing');
          dueAtMap.set(b.book_id, b.due_at);
        });
        setBookStatusMap(map);
        setBookDueAtMap(dueAtMap);
      })
      .catch(() => {});
  }

  function handleUpdated(updated: Book) {
    setBooks((prev) => prev.map((b) => (b.id === updated.id ? updated : b)));
  }

  function handleDeleted(id: number) {
    setBooks((prev) => prev.filter((b) => b.id !== id));
  }

  function handleCreated(created: Book) {
    setBooks((prev) => [created, ...prev]);
  }

  if (loading) {
    return <div className="books-loading">Loading books…</div>;
  }
  if (error) {
    return <div className="books-error">{error}</div>;
  }

  return (
    <div className="books-page">
      <input
        type="search"
        className="books-search"
        placeholder="Search by title, author, or genre…"
        value={search}
        onChange={(e) => setSearch(e.target.value)}
        aria-label="Search books"
      />
      <div className="books-grid">
        {isLibrarian && (
          <BookCardLibrarian
            key="create-book"
            onCreated={handleCreated}
          />
        )}
        {books.map((book) =>
          isLibrarian ? (
            <BookCardLibrarian
              key={book.id}
              book={book}
              onUpdated={handleUpdated}
              onDeleted={handleDeleted}
            />
          ) : (
            <BookCardMember
              key={book.id}
              book={book}
              status={bookStatusMap.get(book.id) ?? 'borrow'}
              dueAt={bookDueAtMap.get(book.id)}
              onBorrowed={handleBorrowed}
            />
          )
        )}
      </div>
      {books.length === 0 && (
        <p style={{ color: 'var(--text-muted)', marginTop: '1rem' }}>
          {search.trim() ? 'No books match your search.' : 'No books yet.'}
        </p>
      )}
      {meta && meta.total_pages > 1 && (
        <nav className="books-pagination" aria-label="Books pagination">
          <span className="books-pagination-info">
            Page {meta.current_page} of {meta.total_pages}
            {meta.total != null && ` (${meta.total} total)`}
          </span>
          <div className="books-pagination-buttons">
            <button
              type="button"
              className="books-pagination-prev"
              disabled={meta.current_page <= 1}
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              aria-label="Previous page"
            >
              Previous
            </button>
            <button
              type="button"
              className="books-pagination-next"
              disabled={meta.current_page >= meta.total_pages}
              onClick={() => setPage((p) => Math.min(meta.total_pages, p + 1))}
              aria-label="Next page"
            >
              Next
            </button>
          </div>
        </nav>
      )}
    </div>
  );
}
