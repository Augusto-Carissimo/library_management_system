import { useState } from 'react';
import type { Book } from '../api/client';
import { createBook, updateBook, deleteBook } from '../api/client';
import { BookInfoModal } from './BookInfoModal';

const emptyForm = {
  title: '',
  author: '',
  genre: '',
  description: '',
  published_at: '',
  total_copies: 0,
};

interface BookCardLibrarianProps {
  book?: Book | null;
  onUpdated?: (book: Book) => void;
  onDeleted?: (id: number) => void;
  onCreated?: (book: Book) => void;
}

export function BookCardLibrarian({ book = null, onUpdated, onDeleted, onCreated }: BookCardLibrarianProps) {
  const isCreate = book == null;
  const [showInfoModal, setShowInfoModal] = useState(false);
  const [editing, setEditing] = useState(false);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [form, setForm] = useState(() =>
    book
      ? {
          title: book.title,
          author: book.author,
          genre: book.genre ?? '',
          description: book.description ?? '',
          published_at: book.published_at ?? '',
          total_copies: book.total_copies ?? 0,
        }
      : emptyForm
  );

  function openEditModal() {
    setForm(
      book
        ? {
            title: book.title,
            author: book.author,
            genre: book.genre ?? '',
            description: book.description ?? '',
            published_at: book.published_at ?? '',
            total_copies: book.total_copies ?? 0,
          }
        : emptyForm
    );
    setError('');
    setEditing(true);
  }

  async function handleSave() {
    setError('');
    setLoading(true);
    try {
      if (isCreate) {
        const { data } = await createBook({
          title: form.title,
          author: form.author,
          genre: form.genre || undefined,
          description: form.description || undefined,
          published_at: form.published_at || undefined,
          total_copies: form.total_copies,
        });
        onCreated?.(data);
        setEditing(false);
      } else {
        const { data } = await updateBook(book!.id, {
          title: form.title,
          author: form.author,
          genre: form.genre || undefined,
          description: form.description || undefined,
          published_at: form.published_at || undefined,
          total_copies: form.total_copies,
        });
        onUpdated?.(data);
        setEditing(false);
      }
    } catch (e) {
      setError(e instanceof Error ? e.message : isCreate ? 'Create failed' : 'Update failed');
    } finally {
      setLoading(false);
    }
  }

  async function handleConfirmDelete() {
    if (!book) return;
    setError('');
    setLoading(true);
    try {
      await deleteBook(book.id);
      onDeleted?.(book.id);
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
        {isCreate ? (
          <div
            className="book-card book-card-clickable book-card-add"
            onClick={openEditModal}
            role="button"
            tabIndex={0}
            onKeyDown={(e) => e.key === 'Enter' && openEditModal()}
          >
            <div className="book-card-content">
              <h3>+ Add book</h3>
              <p className="book-author">Create a new book in the catalog</p>
            </div>
          </div>
        ) : (
          <>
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
                Remove
              </button>
            </div>
          </>
        )}
      </div>

      {editing && (
        <div className="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="edit-book-title">
          <div className="modal modal-form">
            <h3 id="edit-book-title">{isCreate ? 'Create book' : 'Edit book'}</h3>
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

      {showDeleteModal && book && (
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
