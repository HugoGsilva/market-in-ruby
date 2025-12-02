import { useState, useEffect } from 'react'
import { gamesAPI, genresAPI } from '../services/api'
import GameCard from '../components/GameCard'
import { Search, Filter, Gamepad2, ChevronLeft, ChevronRight } from 'lucide-react'
import toast from 'react-hot-toast'

function Home() {
  const [games, setGames] = useState([])
  const [genres, setGenres] = useState([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState('')
  const [selectedGenre, setSelectedGenre] = useState('')
  const [pagination, setPagination] = useState({
    currentPage: 1,
    totalPages: 1,
    totalCount: 0,
    perPage: 12
  })

  useEffect(() => {
    loadGenres()
  }, [])

  useEffect(() => {
    loadGames()
  }, [selectedGenre])

  const loadGenres = async () => {
    try {
      const response = await genresAPI.getAll()
      setGenres(response.data)
    } catch (error) {
      console.error('Error loading genres:', error)
    }
  }

  const loadGames = async () => {
    try {
      setLoading(true)
      const params = {}
      if (selectedGenre) {
        params.genre_id = selectedGenre
      }

      const response = await gamesAPI.getAll(params)
      // API returns { games: [...] }
      const gamesData = response.data.games || response.data
      setGames(Array.isArray(gamesData) ? gamesData : [])
    } catch (error) {
      toast.error('Erro ao carregar jogos')
      console.error('Error loading games:', error)
      setGames([])
    } finally {
      setLoading(false)
    }
  }

  const filteredGames = games.filter(game =>
    game.title?.toLowerCase().includes(searchTerm.toLowerCase())
  )

  const handlePageChange = (newPage) => {
    if (newPage >= 1 && newPage <= pagination.totalPages) {
      setPagination(prev => ({ ...prev, currentPage: newPage }))
      window.scrollTo({ top: 0, behavior: 'smooth' })
    }
  }

  return (
    <div className="min-h-screen">
      {/* Hero Section */}
      {/* Hero Section */}
      <div className="relative py-20 lg:py-32 overflow-hidden">
        {/* Background Image & Overlay */}
        <div className="absolute inset-0 z-0">
          <img
            src="/hero-bg.jpg"
            alt="Hero Background"
            className="w-full h-full object-cover"
          />
          <div className="absolute inset-0 bg-primary-900/85 mix-blend-multiply"></div>
          <div className="absolute inset-0 bg-gradient-to-t from-dark-950/50 via-transparent to-transparent"></div>
        </div>

        <div className="container-custom relative z-10">
          <div className="text-center max-w-3xl mx-auto">
            <div className="flex justify-center mb-6">
              <Gamepad2 className="h-16 w-16 text-primary-200 drop-shadow-lg" />
            </div>
            <h1 className="text-4xl md:text-5xl font-display font-bold text-white mb-4 drop-shadow-md">
              Descubra Jogos <span className="text-primary-300">Incríveis</span>
            </h1>
            <p className="text-primary-100 text-lg mb-8 drop-shadow-sm">
              Explore nossa coleção de jogos independentes feitos com paixão por desenvolvedores talentosos
            </p>

            {/* Search Bar */}
            <div className="relative max-w-xl mx-auto">
              <Search className="absolute left-4 top-1/2 transform -translate-y-1/2 h-5 w-5 text-dark-500" />
              <input
                type="text"
                placeholder="Buscar jogos..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="input pl-12 py-3 text-lg bg-white/95 border-none shadow-xl focus:ring-primary-400 text-dark-900 placeholder:text-dark-500"
              />
            </div>
          </div>
        </div>
      </div>

      {/* Filters & Games */}
      <div className="container-custom py-8">
        {/* Filters */}
        <div className="flex flex-wrap items-center gap-4 mb-8">
          <div className="flex items-center text-dark-400">
            <Filter className="h-5 w-5 mr-2" />
            <span>Filtrar por:</span>
          </div>

          <select
            value={selectedGenre}
            onChange={(e) => {
              setSelectedGenre(e.target.value)
              setPagination(prev => ({ ...prev, currentPage: 1 }))
            }}
            className="input w-auto"
          >
            <option value="">Todos os Gêneros</option>
            {genres.map(genre => (
              <option key={genre.id} value={genre.id}>
                {genre.name}
              </option>
            ))}
          </select>

          <span className="text-dark-500 ml-auto">
            {pagination.totalCount} jogo(s) encontrado(s)
          </span>
        </div>

        {/* Games Grid */}
        {loading ? (
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
            {[...Array(8)].map((_, i) => (
              <div key={i} className="card animate-pulse">
                <div className="aspect-video bg-dark-700"></div>
                <div className="p-4 space-y-3">
                  <div className="h-5 bg-dark-700 rounded w-3/4"></div>
                  <div className="h-4 bg-dark-700 rounded w-1/2"></div>
                  <div className="h-6 bg-dark-700 rounded w-1/4"></div>
                </div>
              </div>
            ))}
          </div>
        ) : filteredGames.length > 0 ? (
          <>
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
              {filteredGames.map(game => (
                <GameCard key={game.id} game={game} />
              ))}
            </div>

            {/* Pagination */}
            {pagination.totalPages > 1 && (
              <div className="flex items-center justify-center gap-2 mt-8">
                <button
                  onClick={() => handlePageChange(pagination.currentPage - 1)}
                  disabled={pagination.currentPage === 1}
                  className="btn-secondary p-2"
                >
                  <ChevronLeft className="h-5 w-5" />
                </button>

                <div className="flex items-center gap-1">
                  {[...Array(pagination.totalPages)].map((_, i) => (
                    <button
                      key={i + 1}
                      onClick={() => handlePageChange(i + 1)}
                      className={`px-4 py-2 rounded-lg font-medium transition-colors ${pagination.currentPage === i + 1
                        ? 'bg-primary-600 text-white'
                        : 'bg-dark-700 text-dark-300 hover:bg-dark-600'
                        }`}
                    >
                      {i + 1}
                    </button>
                  ))}
                </div>

                <button
                  onClick={() => handlePageChange(pagination.currentPage + 1)}
                  disabled={pagination.currentPage === pagination.totalPages}
                  className="btn-secondary p-2"
                >
                  <ChevronRight className="h-5 w-5" />
                </button>
              </div>
            )}
          </>
        ) : (
          <div className="text-center py-16">
            <Gamepad2 className="h-16 w-16 text-dark-600 mx-auto mb-4" />
            <h3 className="text-xl font-semibold text-dark-400 mb-2">
              Nenhum jogo encontrado
            </h3>
            <p className="text-dark-500">
              Tente ajustar seus filtros ou termos de busca
            </p>
          </div>
        )}
      </div>
    </div>
  )
}

export default Home
