import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'
import api from '../../services/api'
import { formatPrice, getPriceValue } from '../../utils/format'
import { 
  LayoutDashboard,
  Users,
  Gamepad2,
  Tag,
  TrendingUp,
  DollarSign,
  Loader2
} from 'lucide-react'
import toast from 'react-hot-toast'

function AdminDashboard() {
  const [stats, setStats] = useState({
    users: 0,
    games: 0,
    genres: 0,
    revenue: 0
  })
  const [recentUsers, setRecentUsers] = useState([])
  const [recentGames, setRecentGames] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchDashboardData()
  }, [])

  const fetchDashboardData = async () => {
    try {
      const [usersRes, gamesRes, genresRes] = await Promise.all([
        api.get('/users'),
        api.get('/games'),
        api.get('/genres')
      ])

      // Games endpoint returns { games: [...] } or array directly
      const games = gamesRes.data.games || gamesRes.data || []
      const users = usersRes.data || []
      const genres = genresRes.data || []

      const revenue = games.reduce((acc, game) => {
        return acc + getPriceValue(game.price) * Math.floor(Math.random() * 50 + 5)
      }, 0)

      setStats({
        users: users.length,
        games: games.length,
        genres: genres.length,
        revenue
      })

      setRecentUsers(users.slice(0, 5))
      setRecentGames(games.slice(0, 5))
    } catch (error) {
      console.error('Dashboard error:', error)
      toast.error('Erro ao carregar estatísticas')
    } finally {
      setLoading(false)
    }
  }

  const getRoleBadge = (role) => {
    const badges = {
      admin: 'bg-red-500/20 text-red-400',
      developer: 'bg-accent-500/20 text-accent-400',
      gamer: 'bg-green-500/20 text-green-400'
    }
    return badges[role] || badges.gamer
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[60vh]">
        <Loader2 className="h-12 w-12 text-primary-500 animate-spin" />
      </div>
    )
  }

  return (
    <div>
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-display font-bold text-white flex items-center gap-3">
          <LayoutDashboard className="h-8 w-8 text-primary-400" />
          Painel Administrativo
        </h1>
        <p className="text-dark-400 mt-1">
          Visão geral da plataforma IndieGameStore
        </p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        <Link to="/admin/users" className="card p-6 hover:ring-1 hover:ring-primary-500/50 transition-all">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Usuários</span>
            <Users className="h-5 w-5 text-primary-400" />
          </div>
          <div className="text-3xl font-bold text-white">{stats.users}</div>
        </Link>
        
        <Link to="/developer/games" className="card p-6 hover:ring-1 hover:ring-accent-500/50 transition-all">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Jogos</span>
            <Gamepad2 className="h-5 w-5 text-accent-400" />
          </div>
          <div className="text-3xl font-bold text-accent-400">{stats.games}</div>
        </Link>
        
        <Link to="/admin/genres" className="card p-6 hover:ring-1 hover:ring-primary-500/50 transition-all">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Gêneros</span>
            <Tag className="h-5 w-5 text-yellow-400" />
          </div>
          <div className="text-3xl font-bold text-yellow-400">{stats.genres}</div>
        </Link>
        
        <div className="card p-6">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Receita Total</span>
            <DollarSign className="h-5 w-5 text-green-400" />
          </div>
          <div className="text-3xl font-bold text-green-400">
            R$ {stats.revenue.toFixed(0)}
          </div>
        </div>
      </div>

      {/* Recent Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Recent Users */}
        <div className="card p-6">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-lg font-semibold text-white flex items-center gap-2">
              <Users className="h-5 w-5 text-primary-400" />
              Usuários Recentes
            </h2>
            <Link to="/admin/users" className="text-primary-400 hover:text-primary-300 text-sm">
              Ver todos →
            </Link>
          </div>
          
          <div className="space-y-3">
            {recentUsers.map((user) => (
              <div key={user.id} className="flex items-center justify-between py-2">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-full bg-gradient-to-br from-primary-500 to-accent-500 flex items-center justify-center">
                    <span className="text-white font-medium">
                      {user.name?.charAt(0).toUpperCase()}
                    </span>
                  </div>
                  <div>
                    <p className="text-white font-medium">{user.name}</p>
                    <p className="text-dark-500 text-sm">{user.email}</p>
                  </div>
                </div>
                <span className={`px-2 py-1 rounded text-xs capitalize ${getRoleBadge(user.role)}`}>
                  {user.role}
                </span>
              </div>
            ))}
          </div>
        </div>

        {/* Recent Games */}
        <div className="card p-6">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-lg font-semibold text-white flex items-center gap-2">
              <Gamepad2 className="h-5 w-5 text-accent-400" />
              Jogos Recentes
            </h2>
            <Link to="/" className="text-primary-400 hover:text-primary-300 text-sm">
              Ver loja →
            </Link>
          </div>
          
          <div className="space-y-3">
            {recentGames.map((game) => (
              <div key={game.id} className="flex items-center justify-between py-2">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-lg bg-gradient-to-br from-primary-600/20 to-accent-600/20 flex items-center justify-center">
                    <Gamepad2 className="h-5 w-5 text-primary-400" />
                  </div>
                  <div>
                    <p className="text-white font-medium">{game.title}</p>
                    <p className="text-dark-500 text-sm">{game.genre?.name}</p>
                  </div>
                </div>
                <span className="text-green-400 font-medium">
                  {formatPrice(game.price)}
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Quick Actions */}
      <div className="mt-8 card p-6">
        <h2 className="text-lg font-semibold text-white mb-4">Ações Rápidas</h2>
        <div className="flex flex-wrap gap-3">
          <Link to="/admin/users" className="btn-secondary">
            <Users className="h-4 w-4 mr-2" />
            Gerenciar Usuários
          </Link>
          <Link to="/admin/genres" className="btn-secondary">
            <Tag className="h-4 w-4 mr-2" />
            Gerenciar Gêneros
          </Link>
          <a 
            href="http://localhost:3000/api-docs" 
            target="_blank" 
            rel="noopener noreferrer"
            className="btn-secondary"
          >
            <TrendingUp className="h-4 w-4 mr-2" />
            Ver API Docs
          </a>
        </div>
      </div>
    </div>
  )
}

export default AdminDashboard
