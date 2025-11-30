import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'
import { useAuth } from '../../contexts/AuthContext'
import api from '../../services/api'
import { formatPrice } from '../../utils/format'
import { 
  Gamepad2, 
  Plus, 
  Edit3, 
  Trash2, 
  Eye,
  Search,
  Loader2,
  AlertCircle
} from 'lucide-react'
import toast from 'react-hot-toast'

function DeveloperGames() {
  const { user } = useAuth()
  const [games, setGames] = useState([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [deleteId, setDeleteId] = useState(null)

  useEffect(() => {
    fetchGames()
  }, [])

  const fetchGames = async () => {
    try {
      const response = await api.get('/games')
      // API returns { games: [...] } - filter by developer
      const allGames = response.data.games || response.data
      const myGames = (Array.isArray(allGames) ? allGames : []).filter(
        game => game.developer?.id === user.id
      )
      setGames(myGames)
    } catch (error) {
      toast.error('Erro ao carregar jogos')
    } finally {
      setLoading(false)
    }
  }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/games/${id}`)
      setGames(games.filter(g => g.id !== id))
      toast.success('Jogo excluído com sucesso')
      setDeleteId(null)
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao excluir jogo')
    }
  }

  const filteredGames = games.filter(game =>
    game.title.toLowerCase().includes(search.toLowerCase())
  )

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
          <h1 className="text-3xl font-display font-bold text-white flex items-center gap-3">
            <Gamepad2 className="h-8 w-8 text-primary-400" />
            Meus Jogos
          </h1>
          <p className="text-dark-400 mt-1">
            Gerencie seus jogos publicados
          </p>
        </div>
        <Link to="/developer/games/new" className="btn-primary">
          <Plus className="h-5 w-5 mr-2" />
          Novo Jogo
        </Link>
      </div>

      {/* Search */}
      <div className="mb-6">
        <div className="relative max-w-md">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-dark-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Buscar jogos..."
            className="input pl-10 w-full"
          />
        </div>
      </div>

      {/* Games List */}
      {games.length === 0 ? (
        <div className="card p-12 text-center">
          <Gamepad2 className="h-16 w-16 text-dark-500 mx-auto mb-4" />
          <h2 className="text-xl font-semibold text-white mb-2">
            Nenhum jogo publicado ainda
          </h2>
          <p className="text-dark-400 mb-6">
            Comece publicando seu primeiro jogo indie!
          </p>
          <Link to="/developer/games/new" className="btn-primary inline-flex">
            <Plus className="h-5 w-5 mr-2" />
            Publicar Primeiro Jogo
          </Link>
        </div>
      ) : filteredGames.length === 0 ? (
        <div className="card p-12 text-center">
          <Search className="h-12 w-12 text-dark-500 mx-auto mb-4" />
          <p className="text-dark-400">Nenhum jogo encontrado para "{search}"</p>
        </div>
      ) : (
        <div className="grid gap-4">
          {filteredGames.map((game) => (
            <div key={game.id} className="card p-4 hover:ring-1 hover:ring-dark-600 transition-all">
              <div className="flex items-center gap-4">
                <div className="w-20 h-20 rounded-lg bg-gradient-to-br from-primary-600/20 to-accent-600/20 flex items-center justify-center flex-shrink-0">
                  <Gamepad2 className="h-10 w-10 text-primary-400" />
                </div>
                
                <div className="flex-1 min-w-0">
                  <h3 className="text-lg font-semibold text-white truncate">{game.title}</h3>
                  <p className="text-dark-400 text-sm line-clamp-1">{game.description}</p>
                  <div className="flex items-center gap-4 mt-2 text-sm">
                    <span className="text-primary-400">{game.genre?.name}</span>
                    <span className="text-green-400 font-medium">
                      {formatPrice(game.price)}
                    </span>
                    <span className="text-dark-500">
                      {game.created_at ? new Date(game.created_at).toLocaleDateString('pt-BR') : '-'}
                    </span>
                  </div>
                </div>
                
                <div className="flex items-center gap-2 flex-shrink-0">
                  <Link 
                    to={`/games/${game.id}`}
                    className="p-2 text-dark-400 hover:text-primary-400 hover:bg-dark-700 rounded-lg transition-colors"
                    title="Ver página"
                  >
                    <Eye className="h-5 w-5" />
                  </Link>
                  <Link 
                    to={`/developer/games/${game.id}/edit`}
                    className="p-2 text-dark-400 hover:text-accent-400 hover:bg-dark-700 rounded-lg transition-colors"
                    title="Editar"
                  >
                    <Edit3 className="h-5 w-5" />
                  </Link>
                  <button
                    onClick={() => setDeleteId(game.id)}
                    className="p-2 text-dark-400 hover:text-red-400 hover:bg-dark-700 rounded-lg transition-colors"
                    title="Excluir"
                  >
                    <Trash2 className="h-5 w-5" />
                  </button>
                </div>
              </div>

              {/* Delete Confirmation */}
              {deleteId === game.id && (
                <div className="mt-4 p-4 bg-red-500/10 border border-red-500/30 rounded-lg">
                  <div className="flex items-start gap-3">
                    <AlertCircle className="h-5 w-5 text-red-400 flex-shrink-0 mt-0.5" />
                    <div className="flex-1">
                      <p className="text-red-300 text-sm mb-3">
                        Tem certeza que deseja excluir "{game.title}"? Esta ação não pode ser desfeita.
                      </p>
                      <div className="flex gap-2">
                        <button
                          onClick={() => handleDelete(game.id)}
                          className="bg-red-600 hover:bg-red-700 text-white text-sm px-3 py-1.5 rounded-lg"
                        >
                          Sim, excluir
                        </button>
                        <button
                          onClick={() => setDeleteId(null)}
                          className="btn-secondary text-sm px-3 py-1.5"
                        >
                          Cancelar
                        </button>
                      </div>
                    </div>
                  </div>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

export default DeveloperGames
