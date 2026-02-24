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
