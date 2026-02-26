import { useState } from 'react';
import type { Book } from '../api/client';
import { updateBook, deleteBook } from '../api/client';
import { BookInfoModal } from './BookInfoModal';

interface BookCardLibrarianProps {
  book: Book;
  onUpdated: (book: Book) => void;
  onDeleted: (id: number) => void;
}

export function BookCardLibrarian({ book, onUpdated, onDeleted }: BookCardLibrarianProps) {
  const [showInfoModal, setShowInfoModal] = useState(false);
  const [editing, setEditing] = useState(false);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [form, setForm] = useState({
    title: book.title,
    author: book.author,
    genre: book.genre ?? '',
    description: book.description ?? '',
    published_at: book.published_at ?? '',
    total_copies: book.total_copies ?? 0,
  });

  function openEditModal() {
    setForm({
      title: book.title,
      author: book.author,
      genre: book.genre ?? '',
      description: book.description ?? '',
      published_at: book.published_at ?? '',
      total_copies: book.total_copies ?? 0,
    });
    setError('');
    setEditing(true);
  }

  async function handleSave() {
    setError('');
    setLoading(true);
    try {
      const { data } = await updateBook(book.id, {
        title: form.title,
        author: form.author,
        genre: form.genre || undefined,
        description: form.description || undefined,
        published_at: form.published_at || undefined,
        total_copies: form.total_copies,
      });
      onUpdated(data);
      setEditing(false);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Update failed');
    } finally {
      setLoading(false);
    }
  }

  async function handleConfirmDelete() {
    setError('');
    setLoading(true);
    try {
      await deleteBook(book.id);
      onDeleted(book.id);
      setShowDeleteModal(false);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Delete failed');
    } finally {
      setLoading(false);
    }
  }

  return (
    <>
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
          <button type="button" className="btn btn-primary" onClick={openEditModal}>
            Edit
          </button>
          <button type="button" className="btn btn-danger" onClick={() => setShowDeleteModal(true)}>
            Delete
          </button>
        </div>
      </div>

      {editing && (
        <div className="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="edit-book-title">
          <div className="modal modal-form">
            <h3 id="edit-book-title">Edit book</h3>
            <div className="book-card-form">
              <label>
                Title
                <input
                  value={form.title}
                  onChange={(e) => setForm((f) => ({ ...f, title: e.target.value }))}
                  placeholder="Title"
                />
              </label>
              <label>
                Author
                <input
                  value={form.author}
                  onChange={(e) => setForm((f) => ({ ...f, author: e.target.value }))}
                  placeholder="Author"
                />
              </label>
              <label>
                Genre
                <input
                  value={form.genre}
                  onChange={(e) => setForm((f) => ({ ...f, genre: e.target.value }))}
                  placeholder="Genre"
                />
              </label>
              <label>
                Description
                <textarea
                  value={form.description}
                  onChange={(e) => setForm((f) => ({ ...f, description: e.target.value }))}
                  placeholder="Description"
                />
              </label>
              <label>
                Total copies
                <input
                  type="number"
                  min={0}
                  value={form.total_copies}
                  onChange={(e) => setForm((f) => ({ ...f, total_copies: parseInt(e.target.value, 10) || 0 }))}
                />
              </label>
              {error && <p className="auth-error" style={{ margin: 0 }}>{error}</p>}
              <div className="modal-actions">
                <button type="button" className="btn btn-ghost" onClick={() => setEditing(false)} disabled={loading}>
                  Cancel
                </button>
                <button type="button" className="btn btn-primary" onClick={handleSave} disabled={loading}>
                  {loading ? 'Saving…' : 'Save'}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {showDeleteModal && (
        <div className="modal-overlay" role="dialog" aria-modal="true">
          <div className="modal">
            <h3>Delete book?</h3>
            <p>"{book.title}" by {book.author} will be removed. This cannot be undone.</p>
            {error && <p className="auth-error" style={{ margin: '0 0 0.75rem' }}>{error}</p>}
            <div className="modal-actions">
              <button type="button" className="btn btn-ghost" onClick={() => setShowDeleteModal(false)} disabled={loading}>
                Cancel
              </button>
              <button type="button" className="btn btn-danger" onClick={handleConfirmDelete} disabled={loading}>
                {loading ? 'Deleting…' : 'Delete'}
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  );
}
