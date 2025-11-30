import { Link, useNavigate } from 'react-router-dom'
import { useState } from 'react'
import { useAuth } from '../contexts/AuthContext'
import { 
  Gamepad2, 
  User, 
  LogOut, 
  Menu, 
  X, 
  Library, 
  LayoutDashboard,
  Shield,
  ChevronDown
} from 'lucide-react'

function Navbar() {
  const { isAuthenticated, user, logout, isAdmin, isDeveloper } = useAuth()
  const navigate = useNavigate()
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false)
  const [userMenuOpen, setUserMenuOpen] = useState(false)

  const handleLogout = () => {
    logout()
    navigate('/')
    setUserMenuOpen(false)
  }

  const getRoleBadge = () => {
    if (!user) return null
    const badges = {
      admin: 'badge-danger',
      developer: 'badge-accent',
      gamer: 'badge-primary'
    }
    return (
      <span className={`${badges[user.role]} ml-2 capitalize`}>
        {user.role}
      </span>
    )
  }

  return (
    <nav className="glass sticky top-0 z-50 border-b border-primary-500/20">
      <div className="container-custom">
        <div className="flex items-center justify-between h-16">
          {/* Logo */}
          <Link to="/" className="flex items-center space-x-2 group">
            <div className="relative">
              <Gamepad2 className="h-8 w-8 text-primary-400 group-hover:text-primary-300 transition-colors" />
              <div className="absolute inset-0 bg-primary-400/20 blur-xl group-hover:bg-primary-300/30 transition-colors rounded-full" />
            </div>
            <span className="font-display font-bold text-xl bg-gradient-to-r from-primary-400 to-accent-400 bg-clip-text text-transparent">
              IndieGameStore
            </span>
          </Link>

          {/* Desktop Navigation */}
          <div className="hidden md:flex items-center space-x-4">
            <Link to="/" className="text-dark-300 hover:text-white transition-colors px-3 py-2">
              Jogos
            </Link>
            
            {isAuthenticated ? (
              <>
                <Link to="/library" className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center">
                  <Library className="h-4 w-4 mr-1" />
                  Biblioteca
                </Link>
                
                {isDeveloper && (
                  <Link to="/developer" className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center">
                    <LayoutDashboard className="h-4 w-4 mr-1" />
                    Developer
                  </Link>
                )}
                
                {isAdmin && (
                  <Link to="/admin" className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center">
                    <Shield className="h-4 w-4 mr-1" />
                    Admin
                  </Link>
                )}

                {/* User Menu */}
                <div className="relative">
                  <button
                    onClick={() => setUserMenuOpen(!userMenuOpen)}
                    className="flex items-center space-x-2 text-dark-300 hover:text-white transition-colors px-3 py-2 rounded-lg hover:bg-dark-700/50"
                  >
                    <div className="w-8 h-8 rounded-full bg-gradient-to-br from-primary-500 to-accent-500 flex items-center justify-center ring-2 ring-primary-500/30">
                      <span className="text-sm font-medium text-white">
                        {user?.name?.charAt(0).toUpperCase()}
                      </span>
                    </div>
                    <span className="hidden lg:block">{user?.name}</span>
                    {getRoleBadge()}
                    <ChevronDown className="h-4 w-4" />
                  </button>

                  {userMenuOpen && (
                    <div className="absolute right-0 mt-2 w-48 bg-dark-800/95 backdrop-blur-lg rounded-lg shadow-lg border border-primary-500/20 py-1">
                      <Link
                        to="/profile"
                        onClick={() => setUserMenuOpen(false)}
                        className="flex items-center px-4 py-2 text-dark-300 hover:text-white hover:bg-dark-700 transition-colors"
                      >
                        <User className="h-4 w-4 mr-2" />
                        Perfil
                      </Link>
                      <button
                        onClick={handleLogout}
                        className="flex items-center w-full px-4 py-2 text-dark-300 hover:text-white hover:bg-dark-700 transition-colors"
                      >
                        <LogOut className="h-4 w-4 mr-2" />
                        Sair
                      </button>
                    </div>
                  )}
                </div>
              </>
            ) : (
              <div className="flex items-center space-x-2">
                <Link to="/login" className="btn-secondary">
                  Entrar
                </Link>
                <Link to="/register" className="btn-primary">
                  Registrar
                </Link>
              </div>
            )}
          </div>

          {/* Mobile Menu Button */}
          <button
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className="md:hidden p-2 text-dark-300 hover:text-white"
          >
            {mobileMenuOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
          </button>
        </div>

        {/* Mobile Menu */}
        {mobileMenuOpen && (
          <div className="md:hidden py-4 border-t border-dark-700">
            <div className="flex flex-col space-y-2">
              <Link 
                to="/" 
                onClick={() => setMobileMenuOpen(false)}
                className="text-dark-300 hover:text-white transition-colors px-3 py-2"
              >
                Jogos
              </Link>
              
              {isAuthenticated ? (
                <>
                  <Link 
                    to="/library" 
                    onClick={() => setMobileMenuOpen(false)}
                    className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center"
                  >
                    <Library className="h-4 w-4 mr-2" />
                    Biblioteca
                  </Link>
                  
                  {isDeveloper && (
                    <Link 
                      to="/developer" 
                      onClick={() => setMobileMenuOpen(false)}
                      className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center"
                    >
                      <LayoutDashboard className="h-4 w-4 mr-2" />
                      Developer
                    </Link>
                  )}
                  
                  {isAdmin && (
                    <Link 
                      to="/admin" 
                      onClick={() => setMobileMenuOpen(false)}
                      className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center"
                    >
                      <Shield className="h-4 w-4 mr-2" />
                      Admin
                    </Link>
                  )}
                  
                  <Link 
                    to="/profile" 
                    onClick={() => setMobileMenuOpen(false)}
                    className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center"
                  >
                    <User className="h-4 w-4 mr-2" />
                    Perfil
                  </Link>
                  
                  <button
                    onClick={() => {
                      handleLogout()
                      setMobileMenuOpen(false)
                    }}
                    className="text-dark-300 hover:text-white transition-colors px-3 py-2 flex items-center text-left"
                  >
                    <LogOut className="h-4 w-4 mr-2" />
                    Sair
                  </button>
                </>
              ) : (
                <div className="flex flex-col space-y-2 pt-2">
                  <Link 
                    to="/login" 
                    onClick={() => setMobileMenuOpen(false)}
                    className="btn-secondary text-center"
                  >
                    Entrar
                  </Link>
                  <Link 
                    to="/register" 
                    onClick={() => setMobileMenuOpen(false)}
                    className="btn-primary text-center"
                  >
                    Registrar
                  </Link>
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </nav>
  )
}

export default Navbar
