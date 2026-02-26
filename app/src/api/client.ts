const API_BASE = import.meta.env.VITE_API_URL || 'http://localhost:3000';

export interface User {
  id: number;
  email: string;
  role?: string;
  created_at?: string;
  updated_at?: string;
}

export interface AuthResponse {
  message: string;
  user: User;
}

export interface ErrorResponse {
  message?: string;
  errors?: string[];
  error?: string;
}

function getAuthHeaders(): HeadersInit {
  const token = localStorage.getItem('auth_token');
  const headers: HeadersInit = {
    'Content-Type': 'application/json',
  };
  if (token) {
    (headers as Record<string, string>)['Authorization'] = `Bearer ${token}`;
  }
  return headers;
}

export async function login(email: string, password: string): Promise<{ user: User; token: string }> {
  const res = await fetch(`${API_BASE}/users/sign_in`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ user: { email, password } }),
  });
  const token = res.headers.get('Authorization')?.replace(/^Bearer\s+/i, '') ?? null;
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error((data as ErrorResponse).message ?? (data as ErrorResponse).error ?? 'Login failed');
  }
  if (!token) {
    throw new Error('No token received from server');
  }
  return { user: (data as AuthResponse).user, token };
}

export async function register(
  email: string,
  password: string,
  passwordConfirmation: string
): Promise<{ user: User; token: string }> {
  const res = await fetch(`${API_BASE}/users`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      user: { email, password, password_confirmation: passwordConfirmation },
    }),
  });
  const token = res.headers.get('Authorization')?.replace(/^Bearer\s+/i, '') ?? null;
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = data as ErrorResponse;
    const msg = err.errors?.length ? err.errors.join(', ') : err.message ?? 'Registration failed';
    throw new Error(msg);
  }
  if (!token && (data as AuthResponse).user) {
    const signIn = await login(email, password);
    return signIn;
  }
  if (!token) {
    throw new Error('No token received from server');
  }
  return { user: (data as AuthResponse).user, token };
}

export async function logout(): Promise<void> {
  const res = await fetch(`${API_BASE}/users/sign_out`, {
    method: 'DELETE',
    headers: getAuthHeaders(),
  });
  if (!res.ok) {
    throw new Error('Logout failed');
  }
}

// Books (IndexBooks)
export interface Book {
  id: number;
  title: string;
  author: string;
  genre?: string;
  description?: string;
  published_at?: string;
  total_copies?: number;
}

export interface BooksIndexResponse {
  data: Book[];
  meta: { current_page: number; total_pages: number; total: number };
}

export async function getBooks(params?: {
  q?: string;
  genre?: string;
  page?: number;
  per_page?: number;
}): Promise<BooksIndexResponse> {
  const search = new URLSearchParams();
  if (params?.q) search.set('q', params.q);
  if (params?.genre) search.set('genre', params.genre);
  if (params?.page != null) search.set('page', String(params.page));
  if (params?.per_page != null) search.set('per_page', String(params.per_page));
  const url = `${API_BASE}/api/v1/books${search.toString() ? `?${search}` : ''}`;
  const res = await fetch(url, { headers: getAuthHeaders() });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error((data as ErrorResponse).error ?? (data as ErrorResponse).message ?? 'Failed to load books');
  return data as BooksIndexResponse;
}

export async function createBook(attrs: Pick<Book, 'title' | 'author'> & Partial<Pick<Book, 'genre' | 'description' | 'published_at' | 'total_copies'>>): Promise<{ data: Book }> {
  const res = await fetch(`${API_BASE}/api/v1/books`, {
    method: 'POST',
    headers: getAuthHeaders(),
    body: JSON.stringify({ book: attrs }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = data as ErrorResponse;
    throw new Error(err.errors?.join(', ') ?? err.error ?? err.message ?? 'Create failed');
  }
  return data as { data: Book };
}

export async function updateBook(id: number, attrs: Partial<Pick<Book, 'title' | 'author' | 'genre' | 'description' | 'published_at' | 'total_copies'>>): Promise<{ data: Book }> {
  const res = await fetch(`${API_BASE}/api/v1/books/${id}`, {
    method: 'PATCH',
    headers: getAuthHeaders(),
    body: JSON.stringify({ book: attrs }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = data as ErrorResponse;
    throw new Error(err.errors?.join(', ') ?? err.error ?? err.message ?? 'Update failed');
  }
  return data as { data: Book };
}

export async function deleteBook(id: number): Promise<void> {
  const res = await fetch(`${API_BASE}/api/v1/books/${id}`, {
    method: 'DELETE',
    headers: getAuthHeaders(),
  });
  if (!res.ok) {
    const data = await res.json().catch(() => ({}));
    throw new Error((data as ErrorResponse).error ?? (data as ErrorResponse).message ?? 'Delete failed');
  }
}

// Borrowings (member)
export interface Borrowing {
  id: number;
  book_id: number;
  user_id: number;
  borrowed_at: string;
  due_at: string;
  returned_at: string | null;
}

export async function getBorrowings(params?: { status?: string }): Promise<{ data: Borrowing[] }> {
  const url = params?.status
    ? `${API_BASE}/api/v1/borrowings?status=${encodeURIComponent(params.status)}`
    : `${API_BASE}/api/v1/borrowings`;
  const res = await fetch(url, { headers: getAuthHeaders() });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error((data as ErrorResponse).error ?? (data as ErrorResponse).message ?? 'Failed to load borrowings');
  return data as { data: Borrowing[] };
}

export async function createBorrowing(bookId: number): Promise<{ data: Borrowing }> {
  const res = await fetch(`${API_BASE}/api/v1/borrowings`, {
    method: 'POST',
    headers: getAuthHeaders(),
    body: JSON.stringify({ borrowing: { book_id: bookId } }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = data as ErrorResponse;
    throw new Error(err.errors?.join(', ') ?? err.error ?? err.message ?? 'Borrow failed');
  }
  return data as { data: Borrowing };
}

export async function returnBorrow(borrowingId: number): Promise<{ data: Borrowing }> {
  const res = await fetch(`${API_BASE}/api/v1/borrowings/${borrowingId}/return_book`, {
    method: 'PATCH',
    headers: getAuthHeaders(),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = data as ErrorResponse;
    throw new Error(err.errors?.join(', ') ?? err.error ?? err.message ?? 'Return failed');
  }
  return data as { data: Borrowing };
}

// Dashboard
export interface OverdueMember {
  borrowing_id: number;
  user_id: number;
  name: string | null;
  email: string;
  book_title: string;
  due_at: string;
  days_overdue: number;
}

export interface LibrarianDashboard {
  total_books: number;
  total_borrowed: number;
  due_today: number;
  overdue_members: OverdueMember[];
}

export interface MemberBorrowingItem {
  borrowing_id: number;
  book_title: string;
  author: string;
  borrowed_at: string;
  due_at: string;
  returned_at: string | null;
  overdue: boolean;
  days_overdue: number;
}

export interface MemberDashboard {
  active_borrowings: MemberBorrowingItem[];
  overdue_borrowings: MemberBorrowingItem[];
  returned_borrowings: MemberBorrowingItem[];
}

export async function getDashboard(): Promise<{ data: LibrarianDashboard | MemberDashboard }> {
  const res = await fetch(`${API_BASE}/api/v1/dashboard`, { headers: getAuthHeaders() });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error((data as ErrorResponse).error ?? (data as ErrorResponse).message ?? 'Failed to load dashboard');
  return data as { data: LibrarianDashboard | MemberDashboard };
}
