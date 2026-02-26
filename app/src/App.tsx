import { Routes, Route, Navigate, useLocation, Link, useMatch, Outlet } from 'react-router-dom';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import { ThemeProvider, useTheme } from './contexts/ThemeContext';
import { LoginForm } from './components/LoginForm';
import { RegisterForm } from './components/RegisterForm';
import { BooksPage } from './pages/BooksPage';
import { DashboardPage } from './pages/DashboardPage';
import './App.css';

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();
  const location = useLocation();

  if (loading) {
    return <p className="auth-loading" style={{ padding: '2rem', textAlign: 'center' }}>Loading…</p>;
  }
  if (!user) {
    return <Navigate to="/login" state={{ from: location }} replace />;
  }
  return <>{children}</>;
}

function AuthRedirect({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();

  if (loading) {
    return <p className="auth-loading" style={{ padding: '2rem', textAlign: 'center' }}>Loading…</p>;
  }
  if (user) {
    return <Navigate to="/books" replace />;
  }
  return <>{children}</>;
}

function NavLink({ to, children }: { to: string; children: React.ReactNode }) {
  const match = useMatch({ path: to, end: true });
  return (
    <Link to={to} className={match ? 'active' : ''}>
      {children}
    </Link>
  );
}

function AppShell() {
  const { user, logout } = useAuth();
  const { theme, toggleTheme } = useTheme();

  return (
    <div className="app">
      <header className="app-header">
        <h1>Library</h1>
        <div className="app-header-actions">
          <nav className="app-nav-inline">
            <NavLink to="/books">Books</NavLink>
            <NavLink to="/dashboard">Dashboard</NavLink>
          </nav>
          <button
            type="button"
            className="theme-toggle"
            onClick={toggleTheme}
            aria-label="Toggle theme"
            title={`Switch to ${theme === 'light' ? 'dark' : 'light'} mode`}
          >
            {theme === 'light' ? '🌙' : '☀️'}
          </button>
          <span className="user-email">{user?.email}</span>
          <button type="button" className="btn btn-ghost" onClick={logout}>
            Sign out
          </button>
        </div>
      </header>
      <main className="app-main">
        <Outlet />
      </main>
    </div>
  );
}

function App() {
  return (
    <ThemeProvider>
      <AuthProvider>
        <Routes>
          <Route path="/login" element={<AuthRedirect><LoginForm /></AuthRedirect>} />
          <Route path="/register" element={<AuthRedirect><RegisterForm /></AuthRedirect>} />
          <Route path="/" element={<ProtectedRoute><AppShell /></ProtectedRoute>}>
            <Route index element={<Navigate to="/books" replace />} />
            <Route path="books" element={<BooksPage />} />
            <Route path="dashboard" element={<DashboardPage />} />
          </Route>
          <Route path="*" element={<Navigate to="/books" replace />} />
        </Routes>
      </AuthProvider>
    </ThemeProvider>
  );
}

export default App;
