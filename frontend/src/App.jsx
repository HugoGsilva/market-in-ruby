import { BrowserRouter as Router, Routes, Route } from 'react-router-dom'
import { AuthProvider } from './contexts/AuthContext'
import Layout from './components/Layout'
import ProtectedRoute from './components/ProtectedRoute'

// Pages
import Home from './pages/Home'
import Login from './pages/Login'
import Register from './pages/Register'
import GameDetails from './pages/GameDetails'
import Library from './pages/Library'
import Profile from './pages/Profile'

// Developer Pages
import DeveloperDashboard from './pages/developer/Dashboard'
import DeveloperGames from './pages/developer/Games'
import DeveloperGameForm from './pages/developer/GameForm'

// Admin Pages
import AdminDashboard from './pages/admin/Dashboard'
import AdminGenres from './pages/admin/Genres'
import AdminUsers from './pages/admin/Users'

function App() {
  return (
    <AuthProvider>
      <Router>
        <Routes>
          <Route path="/" element={<Layout />}>
            {/* Public Routes */}
            <Route index element={<Home />} />
            <Route path="login" element={<Login />} />
            <Route path="register" element={<Register />} />
            <Route path="games/:id" element={<GameDetails />} />
            
            {/* Protected Routes - Any authenticated user */}
            <Route path="library" element={
              <ProtectedRoute>
                <Library />
              </ProtectedRoute>
            } />
            <Route path="profile" element={
              <ProtectedRoute>
                <Profile />
              </ProtectedRoute>
            } />
            
            {/* Developer Routes */}
            <Route path="developer" element={
              <ProtectedRoute roles={['developer', 'admin']}>
                <DeveloperDashboard />
              </ProtectedRoute>
            } />
            <Route path="developer/games" element={
              <ProtectedRoute roles={['developer', 'admin']}>
                <DeveloperGames />
              </ProtectedRoute>
            } />
            <Route path="developer/games/new" element={
              <ProtectedRoute roles={['developer', 'admin']}>
                <DeveloperGameForm />
              </ProtectedRoute>
            } />
            <Route path="developer/games/:id/edit" element={
              <ProtectedRoute roles={['developer', 'admin']}>
                <DeveloperGameForm />
              </ProtectedRoute>
            } />
            
            {/* Admin Routes */}
            <Route path="admin" element={
              <ProtectedRoute roles={['admin']}>
                <AdminDashboard />
              </ProtectedRoute>
            } />
            <Route path="admin/genres" element={
              <ProtectedRoute roles={['admin']}>
                <AdminGenres />
              </ProtectedRoute>
            } />
            <Route path="admin/users" element={
              <ProtectedRoute roles={['admin']}>
                <AdminUsers />
              </ProtectedRoute>
            } />
          </Route>
        </Routes>
      </Router>
    </AuthProvider>
  )
}

export default App
