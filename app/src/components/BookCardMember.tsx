import { useState } from 'react';
import type { Book } from '../api/client';
import { createBorrowing } from '../api/client';
import { BookInfoModal } from './BookInfoModal';

export type BookBorrowStatus = 'borrow' | 'borrowing' | 'overdue';

function formatDueDate(value: string): string {
  const d = new Date(value);
  return Number.isNaN(d.getTime()) ? value : d.toLocaleDateString(undefined, { dateStyle: 'medium' });
}

interface BookCardMemberProps {
  book: Book;
  status: BookBorrowStatus;
  dueAt?: string;
  onBorrowed: () => void;
}

export function BookCardMember({ book, status, dueAt, onBorrowed }: BookCardMemberProps) {
  const [showInfoModal, setShowInfoModal] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  async function handleBorrow() {
    if (status !== 'borrow') return;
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

  const buttonLabel =
    status === 'borrow'
      ? loading
        ? 'Borrowing…'
        : 'Borrow'
      : status === 'overdue'
        ? 'Overdue'
        : 'Borrowing';

  return (
    <div className="book-card-wrapper">
      <div className="book-card book-card-clickable" onClick={() => setShowInfoModal(true)} role="button" tabIndex={0} onKeyDown={(e) => e.key === 'Enter' && setShowInfoModal(true)}>
        <div className="book-card-content">
          <h3>{book.title}</h3>
          <p className="book-author">{book.author}</p>
          {book.genre != null && book.genre !== '' && <p className="book-genre">{book.genre}</p>}
        </div>
      </div>
      {showInfoModal && <BookInfoModal book={book} onClose={() => setShowInfoModal(false)} />}
      <div className="book-card-actions">
        {status === 'borrow' ? (
          error ? (
            <span className="book-card-actions-message auth-error">{error}</span>
          ) : (
            <button
              type="button"
              className="btn btn-primary"
              onClick={handleBorrow}
              disabled={loading}
            >
              {buttonLabel}
            </button>
          )
        ) : (
          <button
            type="button"
            className={`btn btn-ghost${status === 'overdue' ? ' book-card-btn-overdue' : ''}`}
            disabled
            title={dueAt ? `Due ${formatDueDate(dueAt)}` : undefined}
          >
            {buttonLabel}
          </button>
        )}
      </div>
    </div>
  );
}
