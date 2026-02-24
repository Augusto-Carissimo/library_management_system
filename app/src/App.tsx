import { useState } from 'react'
import { AuthProvider, useAuth } from './contexts/AuthContext'
import { LoginForm } from './components/LoginForm'
import { RegisterForm } from './components/RegisterForm'
import './App.css'

function AuthScreen() {
  const [showRegister, setShowRegister] = useState(false)
  const { user, loading, logout } = useAuth()

  if (loading) {
    return <p className="auth-loading">Loading…</p>
  }

  if (user) {
    return (
      <div className="auth-logged-in">
        <h2>Welcome</h2>
        <p>Logged in as <strong>{user.email}</strong></p>
        <button type="button" onClick={logout}>Sign out</button>
      </div>
    )
  }

  return showRegister ? (
    <RegisterForm onSwitchToLogin={() => setShowRegister(false)} />
  ) : (
    <LoginForm onSwitchToRegister={() => setShowRegister(true)} />
  )
}

function App() {
  return (
    <AuthProvider>
      <div className="app">
        <h1>Library Management System</h1>
        <AuthScreen />
      </div>
    </AuthProvider>
  )
}

export default App
