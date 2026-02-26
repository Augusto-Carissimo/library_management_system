import type { Book } from '../api/client';

export function formatDate(value: string | undefined): string {
  if (!value) return '—';
  try {
    const d = new Date(value);
    return Number.isNaN(d.getTime()) ? value : d.toLocaleDateString();
  } catch {
    return value;
  }
}

interface BookInfoModalProps {
  book: Book;
  onClose: () => void;
}

export function BookInfoModal({ book, onClose }: BookInfoModalProps) {
  return (
    <div className="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="book-info-title" onClick={onClose}>
      <div className="modal" onClick={(e) => e.stopPropagation()}>
        <h3 id="book-info-title">{book.title}</h3>
        <p className="book-info-author">{book.author}</p>
        <dl className="book-info-dl">
          {book.genre != null && book.genre !== '' && (
            <>
              <dt>Genre</dt>
              <dd>{book.genre}</dd>
            </>
          )}
          {book.description != null && book.description !== '' && (
            <>
              <dt>Description</dt>
              <dd>{book.description}</dd>
            </>
          )}
          {(book.published_at != null && book.published_at !== '') && (
            <>
              <dt>Published</dt>
              <dd>{formatDate(book.published_at)}</dd>
            </>
          )}
          {book.total_copies != null && (
            <>
              <dt>Total copies</dt>
              <dd>{book.total_copies}</dd>
            </>
          )}
        </dl>
        <div className="modal-actions">
          <button type="button" className="btn btn-primary" onClick={onClose}>
            Close
          </button>
        </div>
      </div>
    </div>
  );
}
