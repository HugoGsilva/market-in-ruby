import axios from 'axios'

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:3000'

const api = axios.create({
  baseURL: `${API_URL}/api/v1`,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Request interceptor to add auth token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token')
    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  (error) => {
    return Promise.reject(error)
  }
)

// Response interceptor to handle errors
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Clear token and redirect to login
      localStorage.removeItem('token')
      localStorage.removeItem('user')
      if (window.location.pathname !== '/login') {
        window.location.href = '/login'
      }
    }
    return Promise.reject(error)
  }
)

// Auth API
export const authAPI = {
  login: (email, password) => 
    api.post('/auth/login', { auth: { email, password } }),
  
  register: (userData) => 
    api.post('/users', { user: userData }),
}

// Users API
export const usersAPI = {
  delete: (id) => 
    api.delete(`/users/${id}`),
  
  getAll: () => 
    api.get('/users'),
}

// Games API
export const gamesAPI = {
  getAll: (params = {}) => 
    api.get('/games', { params }),
  
  getOne: (id) => 
    api.get(`/games/${id}`),
  
  create: (gameData) => 
    api.post('/games', { game: gameData }),
  
  update: (id, gameData) => 
    api.patch(`/games/${id}`, { game: gameData }),
  
  delete: (id) => 
    api.delete(`/games/${id}`),
}

// Genres API
export const genresAPI = {
  getAll: () => 
    api.get('/genres'),
  
  getOne: (id) => 
    api.get(`/genres/${id}`),
  
  create: (genreData) => 
    api.post('/genres', { genre: genreData }),
  
  update: (id, genreData) => 
    api.patch(`/genres/${id}`, { genre: genreData }),
  
  delete: (id) => 
    api.delete(`/genres/${id}`),
}

// Reviews API
export const reviewsAPI = {
  getByGame: (gameId, params = {}) => 
    api.get(`/games/${gameId}/reviews`, { params }),
  
  create: (gameId, reviewData) => 
    api.post(`/games/${gameId}/reviews`, { review: reviewData }),
  
  update: (id, reviewData) => 
    api.patch(`/reviews/${id}`, { review: reviewData }),
  
  delete: (id) => 
    api.delete(`/reviews/${id}`),
}

// Library API
export const libraryAPI = {
  getAll: (params = {}) => 
    api.get('/library_entries', { params }),
  
  purchase: (gameId) => 
    api.post('/library_entries', { library_entry: { game_id: gameId } }),
}

export default api
