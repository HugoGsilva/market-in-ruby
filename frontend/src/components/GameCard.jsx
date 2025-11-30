import { Link } from 'react-router-dom'
import { Star, User } from 'lucide-react'
import { formatPrice } from '../utils/format'

function GameCard({ game }) {
  const getAverageRating = () => {
    if (!game.reviews || game.reviews.length === 0) {
      return null
    }
    const sum = game.reviews.reduce((acc, review) => acc + review.rating, 0)
    return (sum / game.reviews.length).toFixed(1)
  }

  const rating = getAverageRating()

  if (!game || !game.id) return null

  return (
    <Link to={`/games/${game.id}`} className="card-hover group">
      {/* Game Image Placeholder */}
      <div className="aspect-video bg-gradient-to-br from-primary-600/30 via-dark-800 to-accent-600/20 relative overflow-hidden">
        <div className="absolute inset-0 flex items-center justify-center">
          <span className="text-5xl font-display font-bold text-primary-500/30 group-hover:text-primary-400/50 transition-all duration-300 group-hover:scale-110">
            {game.title?.charAt(0)}
          </span>
        </div>
        {/* Glow effect on hover */}
        <div className="absolute inset-0 bg-gradient-to-t from-dark-900 via-transparent to-transparent opacity-60" />
        {/* Price Badge */}
        <div className="absolute top-2 right-2">
          <span className={`px-3 py-1 rounded-full text-sm font-semibold backdrop-blur-sm ${formatPrice(game.price) === 'Grátis'
            ? 'bg-primary-500/90 text-white shadow-lg shadow-primary-500/30'
            : 'bg-dark-900/90 text-price border border-dark-700'
            }`}>
            {formatPrice(game.price)}
          </span>
        </div>
      </div>

      {/* Game Info */}
      <div className="p-4">
        <h3 className="font-semibold text-dark-50 group-hover:text-primary-400 transition-colors line-clamp-1">
          {game.title}
        </h3>

        <div className="flex items-center mt-2 text-sm text-dark-400">
          <User className="h-4 w-4 mr-1" />
          <span className="line-clamp-1">{game.developer?.name || 'Desenvolvedor'}</span>
        </div>

        <div className="flex items-center justify-between mt-3">
          <span className="badge-primary">
            {game.genre?.name || 'Sem gênero'}
          </span>

          {rating && (
            <div className="flex items-center text-accent-400">
              <Star className="h-4 w-4 fill-current" />
              <span className="ml-1 text-sm font-medium">{rating}</span>
            </div>
          )}
        </div>
      </div>
    </Link>
  )
}

export default GameCard
