import { useState, useEffect } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { useAuth } from '../contexts/AuthContext'
import api from '../services/api'
import { formatPrice } from '../utils/format'
import { 
  ArrowLeft, 
  ShoppingCart, 
  Check, 
  Star, 
  Calendar, 
  Tag, 
  User,
  Gamepad2,
  AlertCircle,
  Loader2,
  MessageSquare,
  Send,
  Trash2,
  Edit3
} from 'lucide-react'
import toast from 'react-hot-toast'

function GameDetails() {
  const { id } = useParams()
  const navigate = useNavigate()
  const { user, isAuthenticated } = useAuth()
  
  const [game, setGame] = useState(null)
  const [reviews, setReviews] = useState([])
  const [loading, setLoading] = useState(true)
  const [purchasing, setPurchasing] = useState(false)
  const [owned, setOwned] = useState(false)
  const [userReview, setUserReview] = useState(null)
  
  // Review form
  const [showReviewForm, setShowReviewForm] = useState(false)
  const [reviewData, setReviewData] = useState({ rating: 5, content: '' })
  const [submittingReview, setSubmittingReview] = useState(false)

  useEffect(() => {
    fetchGame()
    fetchReviews()
    if (isAuthenticated) {
      checkOwnership()
    }
  }, [id, isAuthenticated])

  const fetchGame = async () => {
    try {
      const { data } = await api.get(`/games/${id}`)
      setGame(data)
    } catch (error) {
      toast.error('Jogo não encontrado')
      navigate('/')
    } finally {
      setLoading(false)
    }
  }

  const fetchReviews = async () => {
    try {
      const { data } = await api.get(`/games/${id}/reviews`)
      // API returns array of reviews
      const reviewsArray = Array.isArray(data) ? data : (data.reviews || [])
      setReviews(reviewsArray)
      if (user) {
        const existing = reviewsArray.find(r => r.user_id === user.id)
        if (existing) setUserReview(existing)
      }
    } catch (error) {
      console.error('Error fetching reviews:', error)
      setReviews([])
    }
  }

  const checkOwnership = async () => {
    try {
      const { data } = await api.get('/library_entries')
      const entries = Array.isArray(data) ? data : (data.library_entries || [])
      const ownsGame = entries.some(entry => entry.game_id === parseInt(id))
      setOwned(ownsGame)
    } catch (error) {
      console.error('Error checking ownership:', error)
    }
  }

  const handlePurchase = async () => {
    if (!isAuthenticated) {
      toast.error('Faça login para comprar')
      navigate('/login', { state: { from: { pathname: `/games/${id}` } } })
      return
    }

    setPurchasing(true)
    try {
      await api.post('/library_entries', { library_entry: { game_id: parseInt(id) } })
      setOwned(true)
      toast.success('🎮 Jogo adquirido com sucesso!')
    } catch (error) {
      if (error.response?.status === 409) {
        // User already owns this game
        setOwned(true)
        toast('Você já possui este jogo!', { icon: '🎮' })
      } else {
        const message = error.response?.data?.message || 'Erro ao comprar jogo'
        toast.error(message)
      }
    } finally {
      setPurchasing(false)
    }
  }

  const handleReviewSubmit = async (e) => {
    e.preventDefault()
    setSubmittingReview(true)
    
    try {
      if (userReview) {
        // Update existing review
        const { data } = await api.put(`/reviews/${userReview.id}`, { review: reviewData })
        setReviews(reviews.map(r => r.id === userReview.id ? data : r))
        setUserReview(data)
        toast.success('Review atualizada!')
      } else {
        // Create new review
        const { data } = await api.post(`/games/${id}/reviews`, { review: reviewData })
        setReviews([data, ...reviews])
        setUserReview(data)
        toast.success('Review enviada!')
      }
      setShowReviewForm(false)
      fetchGame() // Refresh to get updated rating
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao enviar review')
    } finally {
      setSubmittingReview(false)
    }
  }

  const handleDeleteReview = async () => {
    if (!confirm('Tem certeza que deseja excluir sua review?')) return
    
    try {
      await api.delete(`/reviews/${userReview.id}`)
      setReviews(reviews.filter(r => r.id !== userReview.id))
      setUserReview(null)
      toast.success('Review excluída')
      fetchGame()
    } catch (error) {
      toast.error('Erro ao excluir review')
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[60vh]">
        <Loader2 className="h-12 w-12 text-primary-500 animate-spin" />
      </div>
    )
  }

  if (!game) return null

  const averageRating = reviews.length > 0 
    ? (reviews.reduce((acc, r) => acc + r.rating, 0) / reviews.length).toFixed(1)
    : null

  return (
    <div className="max-w-6xl mx-auto">
      {/* Back Button */}
      <button 
        onClick={() => navigate(-1)}
        className="flex items-center text-dark-400 hover:text-white mb-6 transition-colors"
      >
        <ArrowLeft className="h-5 w-5 mr-2" />
        Voltar
      </button>

      {/* Game Header */}
      <div className="card overflow-hidden">
        <div className="h-64 bg-gradient-to-br from-primary-600/30 to-accent-600/30 relative">
          <div className="absolute inset-0 flex items-center justify-center">
            <Gamepad2 className="h-32 w-32 text-white/20" />
          </div>
          {/* Genre Badge */}
          {game.genre && (
            <div className="absolute top-4 left-4">
              <span className="px-3 py-1 bg-dark-900/80 rounded-full text-sm text-primary-400">
                {game.genre.name}
              </span>
            </div>
          )}
          {/* Rating */}
          {averageRating && (
            <div className="absolute top-4 right-4 flex items-center gap-1 px-3 py-1 bg-dark-900/80 rounded-full">
              <Star className="h-4 w-4 text-yellow-400 fill-current" />
              <span className="text-white font-medium">{averageRating}</span>
            </div>
          )}
        </div>

        <div className="p-6 md:p-8">
          <div className="flex flex-col md:flex-row md:items-start md:justify-between gap-6">
            <div className="flex-1">
              <h1 className="text-3xl md:text-4xl font-display font-bold text-white mb-4">
                {game.title}
              </h1>
              
              <p className="text-dark-300 text-lg mb-6 leading-relaxed">
                {game.description}
              </p>

              <div className="flex flex-wrap gap-4 text-sm text-dark-400">
                {game.developer && (
                  <div className="flex items-center gap-2">
                    <User className="h-4 w-4" />
                    <span>Por <span className="text-white">{game.developer.name}</span></span>
                  </div>
                )}
                <div className="flex items-center gap-2">
                  <Calendar className="h-4 w-4" />
                  <span>{game.created_at ? new Date(game.created_at).toLocaleDateString('pt-BR') : '-'}</span>
                </div>
                <div className="flex items-center gap-2">
                  <MessageSquare className="h-4 w-4" />
                  <span>{reviews.length} reviews</span>
                </div>
              </div>
            </div>

            {/* Purchase Card */}
            <div className="md:w-72 flex-shrink-0">
              <div className="bg-dark-700/50 rounded-xl p-6 border border-dark-600">
                <div className="text-3xl font-bold text-white mb-4">
                  {formatPrice(game.price)}
                </div>

                {owned ? (
                  <div className="flex items-center gap-2 text-green-400 bg-green-400/10 px-4 py-3 rounded-lg">
                    <Check className="h-5 w-5" />
                    <span className="font-medium">Na sua biblioteca</span>
                  </div>
                ) : (
                  <button
                    onClick={handlePurchase}
                    disabled={purchasing}
                    className="btn-primary w-full py-3 flex items-center justify-center"
                  >
                    {purchasing ? (
                      <Loader2 className="h-5 w-5 animate-spin" />
                    ) : (
                      <>
                        <ShoppingCart className="h-5 w-5 mr-2" />
                        Comprar Agora
                      </>
                    )}
                  </button>
                )}
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Reviews Section */}
      <div className="mt-8">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-display font-bold text-white flex items-center gap-2">
            <MessageSquare className="h-6 w-6 text-primary-400" />
            Reviews
          </h2>
          
          {owned && !showReviewForm && (
            <button
              onClick={() => {
                if (userReview) {
                  setReviewData({ rating: userReview.rating, content: userReview.content })
                }
                setShowReviewForm(true)
              }}
              className="btn-secondary"
            >
              {userReview ? (
                <>
                  <Edit3 className="h-4 w-4 mr-2" />
                  Editar Review
                </>
              ) : (
                <>
                  <MessageSquare className="h-4 w-4 mr-2" />
                  Escrever Review
                </>
              )}
            </button>
          )}
        </div>

        {/* Review Form */}
        {showReviewForm && (
          <div className="card p-6 mb-6">
            <form onSubmit={handleReviewSubmit}>
              <div className="mb-4">
                <label className="label">Nota</label>
                <div className="flex gap-2">
                  {[1, 2, 3, 4, 5].map((star) => (
                    <button
                      key={star}
                      type="button"
                      onClick={() => setReviewData({ ...reviewData, rating: star })}
                      className="p-2 transition-transform hover:scale-110"
                    >
                      <Star 
                        className={`h-8 w-8 ${
                          star <= reviewData.rating 
                            ? 'text-yellow-400 fill-current' 
                            : 'text-dark-500'
                        }`} 
                      />
                    </button>
                  ))}
                </div>
              </div>

              <div className="mb-4">
                <label htmlFor="content" className="label">Sua opinião</label>
                <textarea
                  id="content"
                  value={reviewData.content}
                  onChange={(e) => setReviewData({ ...reviewData, content: e.target.value })}
                  placeholder="O que você achou do jogo?"
                  className="input min-h-[120px] resize-none"
                  required
                />
              </div>

              <div className="flex gap-3">
                <button
                  type="submit"
                  disabled={submittingReview}
                  className="btn-primary"
                >
                  {submittingReview ? (
                    <Loader2 className="h-5 w-5 animate-spin" />
                  ) : (
                    <>
                      <Send className="h-4 w-4 mr-2" />
                      {userReview ? 'Atualizar' : 'Enviar'}
                    </>
                  )}
                </button>
                <button
                  type="button"
                  onClick={() => setShowReviewForm(false)}
                  className="btn-secondary"
                >
                  Cancelar
                </button>
                {userReview && (
                  <button
                    type="button"
                    onClick={handleDeleteReview}
                    className="btn-secondary text-red-400 hover:text-red-300 ml-auto"
                  >
                    <Trash2 className="h-4 w-4 mr-2" />
                    Excluir
                  </button>
                )}
              </div>
            </form>
          </div>
        )}

        {/* Reviews List */}
        {reviews.length === 0 ? (
          <div className="card p-8 text-center">
            <MessageSquare className="h-12 w-12 text-dark-500 mx-auto mb-4" />
            <p className="text-dark-400">Nenhuma review ainda. Seja o primeiro!</p>
          </div>
        ) : (
          <div className="space-y-4">
            {reviews.map((review) => (
              <div key={review.id} className="card p-6">
                <div className="flex items-start justify-between mb-3">
                  <div className="flex items-center gap-3">
                    <div className="w-10 h-10 rounded-full bg-gradient-to-br from-primary-500 to-accent-500 flex items-center justify-center">
                      <span className="text-white font-medium">
                        {review.user?.name?.charAt(0).toUpperCase() || 'U'}
                      </span>
                    </div>
                    <div>
                      <p className="text-white font-medium">{review.user?.name || 'Usuário'}</p>
                      <p className="text-dark-500 text-sm">
                        {new Date(review.created_at).toLocaleDateString('pt-BR')}
                      </p>
                    </div>
                  </div>
                  <div className="flex items-center gap-1">
                    {[1, 2, 3, 4, 5].map((star) => (
                      <Star 
                        key={star}
                        className={`h-4 w-4 ${
                          star <= review.rating 
                            ? 'text-yellow-400 fill-current' 
                            : 'text-dark-600'
                        }`} 
                      />
                    ))}
                  </div>
                </div>
                <p className="text-dark-300">{review.content}</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

export default GameDetails
