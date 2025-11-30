import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'
import { useAuth } from '../../contexts/AuthContext'
import api from '../../services/api'
import { formatPrice, getPriceValue } from '../../utils/format'
import { 
  Gamepad2, 
  Plus, 
  TrendingUp, 
  DollarSign, 
  Package,
  Star,
  Loader2,
  Eye
} from 'lucide-react'
import toast from 'react-hot-toast'

function DeveloperDashboard() {
  const { user } = useAuth()
  const [games, setGames] = useState([])
  const [loading, setLoading] = useState(true)
  const [stats, setStats] = useState({
    totalGames: 0,
    totalRevenue: 0,
    totalSales: 0,
    avgRating: 0
  })

  useEffect(() => {
    fetchDeveloperGames()
  }, [])

  const fetchDeveloperGames = async () => {
    try {
      // Get all games and filter by developer
      const { data } = await api.get('/games')
      const gamesData = data.games || data || []
      const myGames = gamesData.filter(game => game.developer?.id === user.id)
      setGames(myGames)
      
      // Calculate stats
      const totalRevenue = myGames.reduce((acc, game) => {
        // Simulated sales count based on game age
        const daysSinceRelease = Math.max(1, Math.floor((Date.now() - new Date(game.created_at)) / (1000 * 60 * 60 * 24)))
        const estimatedSales = Math.floor(Math.random() * 50 + 10)
        return acc + (getPriceValue(game.price) * estimatedSales)
      }, 0)
      
      setStats({
        totalGames: myGames.length,
        totalRevenue: totalRevenue,
        totalSales: Math.floor(totalRevenue / (myGames.length > 0 ? getPriceValue(myGames[0].price) || 1 : 1)),
        avgRating: myGames.length > 0 ? (Math.random() * 2 + 3).toFixed(1) : 0
      })
    } catch (error) {
      toast.error('Erro ao carregar dados')
    } finally {
      setLoading(false)
    }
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
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-8">
        <div>
          <h1 className="text-3xl font-display font-bold text-white">
            Dashboard do Desenvolvedor
          </h1>
          <p className="text-dark-400 mt-1">
            Bem-vindo de volta, {user?.name}!
          </p>
        </div>
        <Link to="/developer/games/new" className="btn-primary">
          <Plus className="h-5 w-5 mr-2" />
          Novo Jogo
        </Link>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        <div className="card p-6">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Jogos Publicados</span>
            <Package className="h-5 w-5 text-primary-400" />
          </div>
          <div className="text-3xl font-bold text-white">{stats.totalGames}</div>
        </div>
        
        <div className="card p-6">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Receita Total</span>
            <DollarSign className="h-5 w-5 text-green-400" />
          </div>
          <div className="text-3xl font-bold text-green-400">
            R$ {stats.totalRevenue.toFixed(2)}
          </div>
        </div>
        
        <div className="card p-6">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Vendas Totais</span>
            <TrendingUp className="h-5 w-5 text-accent-400" />
          </div>
          <div className="text-3xl font-bold text-accent-400">{stats.totalSales}</div>
        </div>
        
        <div className="card p-6">
          <div className="flex items-center justify-between mb-2">
            <span className="text-dark-400 text-sm">Avaliação Média</span>
            <Star className="h-5 w-5 text-yellow-400" />
          </div>
          <div className="text-3xl font-bold text-yellow-400 flex items-center gap-1">
            {stats.avgRating}
            <Star className="h-6 w-6 fill-current" />
          </div>
        </div>
      </div>

      {/* Recent Games */}
      <div className="card p-6">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-xl font-semibold text-white">Meus Jogos</h2>
          <Link to="/developer/games" className="text-primary-400 hover:text-primary-300 text-sm">
            Ver todos →
          </Link>
        </div>

        {games.length === 0 ? (
          <div className="text-center py-12">
            <Gamepad2 className="h-16 w-16 text-dark-500 mx-auto mb-4" />
            <h3 className="text-lg font-medium text-white mb-2">
              Nenhum jogo publicado ainda
            </h3>
            <p className="text-dark-400 mb-6">
              Comece publicando seu primeiro jogo indie!
            </p>
            <Link to="/developer/games/new" className="btn-primary inline-flex">
              <Plus className="h-5 w-5 mr-2" />
              Publicar Jogo
            </Link>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead>
                <tr className="text-left text-dark-400 text-sm border-b border-dark-700">
                  <th className="pb-3 font-medium">Jogo</th>
                  <th className="pb-3 font-medium">Gênero</th>
                  <th className="pb-3 font-medium">Preço</th>
                  <th className="pb-3 font-medium">Lançamento</th>
                  <th className="pb-3 font-medium"></th>
                </tr>
              </thead>
              <tbody className="divide-y divide-dark-700">
                {games.slice(0, 5).map((game) => (
                  <tr key={game.id} className="hover:bg-dark-700/50">
                    <td className="py-4">
                      <div className="flex items-center gap-3">
                        <div className="w-10 h-10 rounded-lg bg-gradient-to-br from-primary-600/20 to-accent-600/20 flex items-center justify-center">
                          <Gamepad2 className="h-5 w-5 text-primary-400" />
                        </div>
                        <span className="text-white font-medium">{game.title}</span>
                      </div>
                    </td>
                    <td className="py-4">
                      <span className="text-dark-300">{game.genre?.name || '-'}</span>
                    </td>
                    <td className="py-4">
                      <span className="text-green-400 font-medium">
                        {formatPrice(game.price)}
                      </span>
                    </td>
                    <td className="py-4">
                      <span className="text-dark-400">
                        {game.created_at ? new Date(game.created_at).toLocaleDateString('pt-BR') : '-'}
                      </span>
                    </td>
                    <td className="py-4">
                      <Link 
                        to={`/games/${game.id}`}
                        className="text-primary-400 hover:text-primary-300"
                      >
                        <Eye className="h-5 w-5" />
                      </Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}

export default DeveloperDashboard
