import { useState } from 'react';
import type { Book } from '../api/client';
import { createBorrowing } from '../api/client';
import { BookInfoModal } from './BookInfoModal';

interface BookCardMemberProps {
  book: Book;
  isBorrowed: boolean;
  onBorrowed: () => void;
}

export function BookCardMember({ book, isBorrowed, onBorrowed }: BookCardMemberProps) {
  const [showInfoModal, setShowInfoModal] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  async function handleBorrow() {
    if (isBorrowed) return;
    setError('');
    setLoading(true);
    try {
      await createBorrowing(book.id);
      onBorrowed();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Borrow failed');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="book-card-wrapper">
      <div className="book-card book-card-clickable" onClick={() => setShowInfoModal(true)} role="button" tabIndex={0} onKeyDown={(e) => e.key === 'Enter' && setShowInfoModal(true)}>
        <h3>{book.title}</h3>
        <p className="book-author">{book.author}</p>
        {book.genre != null && book.genre !== '' && <p className="book-genre">{book.genre}</p>}
      </div>
      {showInfoModal && <BookInfoModal book={book} onClose={() => setShowInfoModal(false)} />}
      {error && <p className="auth-error" style={{ margin: '0.5rem 0 0' }}>{error}</p>}
      <div className="book-card-actions">
        {isBorrowed ? (
          <button type="button" className="btn btn-ghost" disabled>
            Borrowing
          </button>
        ) : (
          <button
            type="button"
            className="btn btn-primary"
            onClick={handleBorrow}
            disabled={loading}
          >
            {loading ? 'Borrowing…' : 'Borrow'}
          </button>
        )}
      </div>
    </div>
  );
}
