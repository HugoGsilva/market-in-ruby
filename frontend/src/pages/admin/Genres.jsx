import { useState, useEffect } from 'react'
import api from '../../services/api'
import { 
  Tag, 
  Plus, 
  Edit3, 
  Trash2, 
  X,
  Save,
  Loader2,
  AlertCircle,
  Search
} from 'lucide-react'
import toast from 'react-hot-toast'

function AdminGenres() {
  const [genres, setGenres] = useState([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  
  // Modal state
  const [showModal, setShowModal] = useState(false)
  const [editingGenre, setEditingGenre] = useState(null)
  const [formData, setFormData] = useState({ name: '', description: '' })
  const [saving, setSaving] = useState(false)
  
  // Delete confirmation
  const [deleteId, setDeleteId] = useState(null)

  useEffect(() => {
    fetchGenres()
  }, [])

  const fetchGenres = async () => {
    try {
      const { data } = await api.get('/genres')
      setGenres(data)
    } catch (error) {
      toast.error('Erro ao carregar gêneros')
    } finally {
      setLoading(false)
    }
  }

  const openModal = (genre = null) => {
    if (genre) {
      setEditingGenre(genre)
      setFormData({ name: genre.name, description: genre.description || '' })
    } else {
      setEditingGenre(null)
      setFormData({ name: '', description: '' })
    }
    setShowModal(true)
  }

  const closeModal = () => {
    setShowModal(false)
    setEditingGenre(null)
    setFormData({ name: '', description: '' })
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    setSaving(true)

    try {
      if (editingGenre) {
        const { data } = await api.patch(`/genres/${editingGenre.id}`, { genre: formData })
        setGenres(genres.map(g => g.id === editingGenre.id ? data : g))
        toast.success('Gênero atualizado!')
      } else {
        const { data } = await api.post('/genres', { genre: formData })
        setGenres([...genres, data])
        toast.success('Gênero criado!')
      }
      closeModal()
    } catch (error) {
      const message = error.response?.data?.message || 
                     error.response?.data?.errors?.join(', ') ||
                     'Erro ao salvar gênero'
      toast.error(message)
    } finally {
      setSaving(false)
    }
  }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/genres/${id}`)
      setGenres(genres.filter(g => g.id !== id))
      toast.success('Gênero excluído!')
      setDeleteId(null)
    } catch (error) {
      const details = error.response?.data?.details || []
      if (details.some(d => d.includes('restrict_with_error') || d.includes('Cannot delete'))) {
        toast.error('Não é possível excluir este gênero pois existem jogos associados')
      } else {
        toast.error(error.response?.data?.message || 'Erro ao excluir gênero')
      }
      setDeleteId(null)
    }
  }

  const filteredGenres = genres.filter(genre =>
    genre.name.toLowerCase().includes(search.toLowerCase())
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
            <Tag className="h-8 w-8 text-yellow-400" />
            Gerenciar Gêneros
          </h1>
          <p className="text-dark-400 mt-1">
            {genres.length} gêneros cadastrados
          </p>
        </div>
        <button onClick={() => openModal()} className="btn-primary">
          <Plus className="h-5 w-5 mr-2" />
          Novo Gênero
        </button>
      </div>

      {/* Search */}
      <div className="mb-6">
        <div className="relative max-w-md">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-dark-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Buscar gêneros..."
            className="input pl-10 w-full"
          />
        </div>
      </div>

      {/* Genres Grid */}
      {filteredGenres.length === 0 ? (
        <div className="card p-12 text-center">
          <Tag className="h-16 w-16 text-dark-500 mx-auto mb-4" />
          <p className="text-dark-400">
            {search ? `Nenhum gênero encontrado para "${search}"` : 'Nenhum gênero cadastrado'}
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {filteredGenres.map((genre) => (
            <div key={genre.id} className="card p-4">
              <div className="flex items-start justify-between mb-2">
                <div className="flex items-center gap-2">
                  <Tag className="h-5 w-5 text-yellow-400" />
                  <h3 className="font-semibold text-white">{genre.name}</h3>
                </div>
                <div className="flex items-center gap-1">
                  <button
                    onClick={() => openModal(genre)}
                    className="p-1.5 text-dark-400 hover:text-accent-400 hover:bg-dark-700 rounded transition-colors"
                    title="Editar"
                  >
                    <Edit3 className="h-4 w-4" />
                  </button>
                  <button
                    onClick={() => setDeleteId(genre.id)}
                    className="p-1.5 text-dark-400 hover:text-red-400 hover:bg-dark-700 rounded transition-colors"
                    title="Excluir"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>
              </div>
              <p className="text-dark-400 text-sm line-clamp-2">
                {genre.description || 'Sem descrição'}
              </p>

              {/* Delete Confirmation */}
              {deleteId === genre.id && (
                <div className="mt-3 p-3 bg-red-500/10 border border-red-500/30 rounded-lg">
                  <p className="text-red-300 text-sm mb-2">
                    Excluir "{genre.name}"?
                  </p>
                  <div className="flex gap-2">
                    <button
                      onClick={() => handleDelete(genre.id)}
                      className="bg-red-600 hover:bg-red-700 text-white text-xs px-2 py-1 rounded"
                    >
                      Confirmar
                    </button>
                    <button
                      onClick={() => setDeleteId(null)}
                      className="btn-secondary text-xs px-2 py-1"
                    >
                      Cancelar
                    </button>
                  </div>
                </div>
              )}
            </div>
          ))}
        </div>
      )}

      {/* Modal */}
      {showModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          <div className="absolute inset-0 bg-dark-900/80 backdrop-blur-sm" onClick={closeModal}></div>
          <div className="relative bg-dark-800 rounded-xl border border-dark-700 w-full max-w-md p-6 shadow-xl">
            <button
              onClick={closeModal}
              className="absolute top-4 right-4 text-dark-400 hover:text-white"
            >
              <X className="h-5 w-5" />
            </button>

            <h2 className="text-xl font-semibold text-white mb-6">
              {editingGenre ? 'Editar Gênero' : 'Novo Gênero'}
            </h2>

            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="label">Nome</label>
                <input
                  type="text"
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                  placeholder="Ex: RPG, Ação, Puzzle..."
                  className="input"
                  required
                />
              </div>

              <div>
                <label className="label">Descrição</label>
                <textarea
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                  placeholder="Descrição do gênero (opcional)"
                  className="input min-h-[80px] resize-none"
                />
              </div>

              <div className="flex gap-3 pt-2">
                <button
                  type="submit"
                  disabled={saving}
                  className="btn-primary flex-1"
                >
                  {saving ? (
                    <Loader2 className="h-5 w-5 animate-spin mx-auto" />
                  ) : (
                    <>
                      <Save className="h-4 w-4 mr-2" />
                      {editingGenre ? 'Salvar' : 'Criar'}
                    </>
                  )}
                </button>
                <button
                  type="button"
                  onClick={closeModal}
                  className="btn-secondary"
                >
                  Cancelar
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}

export default AdminGenres
