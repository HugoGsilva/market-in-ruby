import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'
import api from '../services/api'
import { formatPrice, getPriceValue } from '../utils/format'
import { 
  Library as LibraryIcon, 
  Gamepad2, 
  Star, 
  Calendar, 
  Search,
  Grid,
  List,
  Loader2,
  ExternalLink
} from 'lucide-react'
import toast from 'react-hot-toast'

function Library() {
  const [entries, setEntries] = useState([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [viewMode, setViewMode] = useState('grid')

  useEffect(() => {
    fetchLibrary()
  }, [])

  const fetchLibrary = async () => {
    try {
      const { data } = await api.get('/library_entries')
      setEntries(data)
    } catch (error) {
      toast.error('Erro ao carregar biblioteca')
    } finally {
      setLoading(false)
    }
  }

  const filteredEntries = entries.filter(entry =>
    entry.game?.title?.toLowerCase().includes(search.toLowerCase())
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
            <LibraryIcon className="h-8 w-8 text-primary-400" />
            Minha Biblioteca
          </h1>
          <p className="text-dark-400 mt-1">
            {entries.length} {entries.length === 1 ? 'jogo' : 'jogos'} na sua coleção
          </p>
        </div>

        <div className="flex items-center gap-4">
          {/* Search */}
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-dark-400" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Buscar na biblioteca..."
              className="input pl-10 w-64"
            />
          </div>

          {/* View Mode Toggle */}
          <div className="flex bg-dark-700 rounded-lg p-1">
            <button
              onClick={() => setViewMode('grid')}
              className={`p-2 rounded-md transition-colors ${
                viewMode === 'grid' 
                  ? 'bg-primary-600 text-white' 
                  : 'text-dark-400 hover:text-white'
              }`}
            >
              <Grid className="h-5 w-5" />
            </button>
            <button
              onClick={() => setViewMode('list')}
              className={`p-2 rounded-md transition-colors ${
                viewMode === 'list' 
                  ? 'bg-primary-600 text-white' 
                  : 'text-dark-400 hover:text-white'
              }`}
            >
              <List className="h-5 w-5" />
            </button>
          </div>
        </div>
      </div>

      {/* Empty State */}
      {entries.length === 0 ? (
        <div className="card p-12 text-center">
          <LibraryIcon className="h-16 w-16 text-dark-500 mx-auto mb-4" />
          <h2 className="text-xl font-semibold text-white mb-2">
            Sua biblioteca está vazia
          </h2>
          <p className="text-dark-400 mb-6">
            Explore nossa loja e encontre jogos incríveis!
          </p>
          <Link to="/" className="btn-primary inline-flex">
            <Gamepad2 className="h-5 w-5 mr-2" />
            Explorar Jogos
          </Link>
        </div>
      ) : filteredEntries.length === 0 ? (
        <div className="card p-12 text-center">
          <Search className="h-12 w-12 text-dark-500 mx-auto mb-4" />
          <p className="text-dark-400">Nenhum jogo encontrado para "{search}"</p>
        </div>
      ) : viewMode === 'grid' ? (
        /* Grid View */
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
          {filteredEntries.map((entry) => (
            <Link
              key={entry.id}
              to={`/games/${entry.game_id}`}
              className="card group overflow-hidden hover:ring-2 hover:ring-primary-500/50 transition-all"
            >
              <div className="h-40 bg-gradient-to-br from-primary-600/20 to-accent-600/20 relative">
                <Gamepad2 className="absolute inset-0 m-auto h-16 w-16 text-white/20 group-hover:scale-110 transition-transform" />
                {entry.game?.genre && (
                  <div className="absolute top-3 left-3">
                    <span className="px-2 py-1 bg-dark-900/80 rounded text-xs text-primary-400">
                      {entry.game.genre.name}
                    </span>
                  </div>
                )}
              </div>
              <div className="p-4">
                <h3 className="font-semibold text-white group-hover:text-primary-400 transition-colors truncate">
                  {entry.game?.title}
                </h3>
                <div className="flex items-center gap-2 mt-2 text-sm text-dark-400">
                  <Calendar className="h-4 w-4" />
                  <span>Adquirido em {new Date(entry.purchased_at).toLocaleDateString('pt-BR')}</span>
                </div>
              </div>
            </Link>
          ))}
        </div>
      ) : (
        /* List View */
        <div className="card divide-y divide-dark-700">
          {filteredEntries.map((entry) => (
            <Link
              key={entry.id}
              to={`/games/${entry.game_id}`}
              className="flex items-center gap-4 p-4 hover:bg-dark-700/50 transition-colors group"
            >
              <div className="w-16 h-16 rounded-lg bg-gradient-to-br from-primary-600/20 to-accent-600/20 flex items-center justify-center flex-shrink-0">
                <Gamepad2 className="h-8 w-8 text-white/30" />
              </div>
              <div className="flex-1 min-w-0">
                <h3 className="font-semibold text-white group-hover:text-primary-400 transition-colors truncate">
                  {entry.game?.title}
                </h3>
                <div className="flex items-center gap-4 mt-1 text-sm text-dark-400">
                  {entry.game?.genre && (
                    <span className="text-primary-400">{entry.game.genre.name}</span>
                  )}
                  <span>Adquirido em {new Date(entry.purchased_at).toLocaleDateString('pt-BR')}</span>
                </div>
              </div>
              <ExternalLink className="h-5 w-5 text-dark-500 group-hover:text-primary-400 transition-colors" />
            </Link>
          ))}
        </div>
      )}

      {/* Stats */}
      {entries.length > 0 && (
        <div className="mt-8 grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="card p-4 text-center">
            <div className="text-3xl font-bold text-primary-400">{entries.length}</div>
            <div className="text-dark-400 text-sm">Jogos na biblioteca</div>
          </div>
          <div className="card p-4 text-center">
            <div className="text-3xl font-bold text-accent-400">
              R$ {entries.reduce((acc, e) => acc + getPriceValue(e.game?.price), 0).toFixed(2)}
            </div>
            <div className="text-dark-400 text-sm">Valor total investido</div>
          </div>
          <div className="card p-4 text-center">
            <div className="text-3xl font-bold text-green-400">
              {new Set(entries.map(e => e.game?.genre?.name).filter(Boolean)).size}
            </div>
            <div className="text-dark-400 text-sm">Gêneros diferentes</div>
          </div>
        </div>
      )}
    </div>
  )
}

export default Library
