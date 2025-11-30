import { useState, useEffect } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import api from '../../services/api'
import { getPriceValue } from '../../utils/format'
import { 
  ArrowLeft, 
  Save, 
  Gamepad2,
  Loader2,
  Tag,
  DollarSign,
  Calendar,
  FileText
} from 'lucide-react'
import toast from 'react-hot-toast'

function GameForm() {
  const { id } = useParams()
  const navigate = useNavigate()
  const isEditing = Boolean(id)
  
  const [loading, setLoading] = useState(false)
  const [fetchingGame, setFetchingGame] = useState(isEditing)
  const [genres, setGenres] = useState([])
  
  const [formData, setFormData] = useState({
    title: '',
    description: '',
    price: '',
    release_date: new Date().toISOString().split('T')[0],
    genre_id: ''
  })

  useEffect(() => {
    fetchGenres()
    if (isEditing) {
      fetchGame()
    }
  }, [id])

  const fetchGenres = async () => {
    try {
      const { data } = await api.get('/genres')
      setGenres(data)
    } catch (error) {
      toast.error('Erro ao carregar gêneros')
    }
  }

  const fetchGame = async () => {
    try {
      const { data } = await api.get(`/games/${id}`)
      setFormData({
        title: data.title,
        description: data.description,
        price: getPriceValue(data.price),
        release_date: data.release_date?.split('T')[0] || new Date().toISOString().split('T')[0],
        genre_id: data.genre?.id || data.genre_id || ''
      })
    } catch (error) {
      toast.error('Jogo não encontrado')
      navigate('/developer/games')
    } finally {
      setFetchingGame(false)
    }
  }

  const handleChange = (e) => {
    const { name, value } = e.target
    setFormData(prev => ({ ...prev, [name]: value }))
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    setLoading(true)

    try {
      const gameData = {
        title: formData.title,
        description: formData.description,
        price_cents: Math.round(parseFloat(formData.price) * 100), // Convert to cents
        genre_id: parseInt(formData.genre_id),
        published: true
      }

      if (isEditing) {
        await api.patch(`/games/${id}`, { game: gameData })
        toast.success('Jogo atualizado com sucesso!')
      } else {
        await api.post('/games', { game: gameData })
        toast.success('Jogo publicado com sucesso!')
      }
      navigate('/developer/games')
    } catch (error) {
      const message = error.response?.data?.message || 
                     error.response?.data?.errors?.join(', ') ||
                     'Erro ao salvar jogo'
      toast.error(message)
    } finally {
      setLoading(false)
    }
  }

  if (fetchingGame) {
    return (
      <div className="flex items-center justify-center min-h-[60vh]">
        <Loader2 className="h-12 w-12 text-primary-500 animate-spin" />
      </div>
    )
  }

  return (
    <div className="max-w-2xl mx-auto">
      {/* Back Button */}
      <button 
        onClick={() => navigate(-1)}
        className="flex items-center text-dark-400 hover:text-white mb-6 transition-colors"
      >
        <ArrowLeft className="h-5 w-5 mr-2" />
        Voltar
      </button>

      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-display font-bold text-white flex items-center gap-3">
          <Gamepad2 className="h-8 w-8 text-primary-400" />
          {isEditing ? 'Editar Jogo' : 'Publicar Novo Jogo'}
        </h1>
        <p className="text-dark-400 mt-1">
          {isEditing ? 'Atualize as informações do seu jogo' : 'Preencha os dados do seu jogo'}
        </p>
      </div>

      {/* Form */}
      <form onSubmit={handleSubmit} className="card p-6 space-y-6">
        {/* Title */}
        <div>
          <label htmlFor="title" className="label flex items-center gap-2">
            <Gamepad2 className="h-4 w-4 text-primary-400" />
            Título do Jogo
          </label>
          <input
            id="title"
            name="title"
            type="text"
            value={formData.title}
            onChange={handleChange}
            placeholder="Nome do seu jogo"
            className="input"
            required
          />
        </div>

        {/* Description */}
        <div>
          <label htmlFor="description" className="label flex items-center gap-2">
            <FileText className="h-4 w-4 text-primary-400" />
            Descrição
          </label>
          <textarea
            id="description"
            name="description"
            value={formData.description}
            onChange={handleChange}
            placeholder="Descreva seu jogo, suas features e o que o torna especial..."
            className="input min-h-[150px] resize-none"
            required
          />
        </div>

        {/* Genre and Price Row */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {/* Genre */}
          <div>
            <label htmlFor="genre_id" className="label flex items-center gap-2">
              <Tag className="h-4 w-4 text-primary-400" />
              Gênero
            </label>
            <select
              id="genre_id"
              name="genre_id"
              value={formData.genre_id}
              onChange={handleChange}
              className="input"
              required
            >
              <option value="">Selecione um gênero</option>
              {genres.map((genre) => (
                <option key={genre.id} value={genre.id}>
                  {genre.name}
                </option>
              ))}
            </select>
          </div>

          {/* Price */}
          <div>
            <label htmlFor="price" className="label flex items-center gap-2">
              <DollarSign className="h-4 w-4 text-green-400" />
              Preço (R$)
            </label>
            <input
              id="price"
              name="price"
              type="number"
              step="0.01"
              min="0"
              value={formData.price}
              onChange={handleChange}
              placeholder="29.99"
              className="input"
              required
            />
          </div>
        </div>

        {/* Release Date */}
        <div>
          <label htmlFor="release_date" className="label flex items-center gap-2">
            <Calendar className="h-4 w-4 text-primary-400" />
            Data de Lançamento
          </label>
          <input
            id="release_date"
            name="release_date"
            type="date"
            value={formData.release_date}
            onChange={handleChange}
            className="input"
            required
          />
        </div>

        {/* Submit */}
        <div className="flex gap-3 pt-4">
          <button
            type="submit"
            disabled={loading}
            className="btn-primary flex-1"
          >
            {loading ? (
              <Loader2 className="h-5 w-5 animate-spin mx-auto" />
            ) : (
              <>
                <Save className="h-5 w-5 mr-2" />
                {isEditing ? 'Salvar Alterações' : 'Publicar Jogo'}
              </>
            )}
          </button>
          <button
            type="button"
            onClick={() => navigate('/developer/games')}
            className="btn-secondary"
          >
            Cancelar
          </button>
        </div>
      </form>

      {/* Tips */}
      <div className="mt-6 p-4 bg-dark-800/50 rounded-lg border border-dark-700">
        <p className="text-sm text-dark-400 mb-2 font-medium">💡 Dicas:</p>
        <ul className="text-sm text-dark-500 space-y-1">
          <li>• Use uma descrição detalhada para atrair mais jogadores</li>
          <li>• Preços competitivos aumentam as chances de venda</li>
          <li>• Escolha o gênero correto para melhor categorização</li>
        </ul>
      </div>
    </div>
  )
}

export default GameForm
