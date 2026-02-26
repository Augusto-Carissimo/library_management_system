import { useEffect, useState, useMemo } from 'react';
import { useAuth } from '../contexts/AuthContext';
import { getBooks, getBorrowings } from '../api/client';
import type { Book } from '../api/client';
import { BookCardMember } from '../components/BookCardMember';
import { BookCardLibrarian } from '../components/BookCardLibrarian';

export function BooksPage() {
  const { user } = useAuth();
  const [books, setBooks] = useState<Book[]>([]);
  const [activeBookIds, setActiveBookIds] = useState<Set<number>>(new Set());
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const isLibrarian = user?.role === 'librarian';

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError('');
    Promise.all([
      getBooks({ per_page: 100 }).then((r) => r.data),
      isLibrarian ? Promise.resolve([]) : getBorrowings({ status: 'active' }).then((r) => r.data),
    ])
      .then(([bookList, borrowings]) => {
        if (cancelled) return;
        setBooks(bookList);
        if (!isLibrarian) {
          const ids = new Set(borrowings.map((b) => b.book_id));
          setActiveBookIds(ids);
        }
      })
      .catch((e) => {
        if (!cancelled) setError(e instanceof Error ? e.message : 'Failed to load');
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => { cancelled = true; };
  }, [isLibrarian]);

  const filteredBooks = useMemo(() => {
    if (!search.trim()) return books;
    const q = search.trim().toLowerCase();
    return books.filter(
      (b) =>
        b.title.toLowerCase().includes(q) ||
        (b.author && b.author.toLowerCase().includes(q)) ||
        (b.genre && b.genre.toLowerCase().includes(q))
    );
  }, [books, search]);

  function handleBorrowed() {
    getBorrowings({ status: 'active' })
      .then((r) => setActiveBookIds(new Set(r.data.map((b) => b.book_id))))
      .catch(() => {});
  }

  function handleUpdated(updated: Book) {
    setBooks((prev) => prev.map((b) => (b.id === updated.id ? updated : b)));
  }

  function handleDeleted(id: number) {
    setBooks((prev) => prev.filter((b) => b.id !== id));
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
        {filteredBooks.map((book) =>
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
              isBorrowed={activeBookIds.has(book.id)}
              onBorrowed={handleBorrowed}
            />
          )
        )}
      </div>
      {filteredBooks.length === 0 && (
        <p style={{ color: 'var(--text-muted)', marginTop: '1rem' }}>
          {search.trim() ? 'No books match your search.' : 'No books yet.'}
        </p>
      )}
    </div>
  );
}
