import { useState, useEffect } from 'react'
import { useAuth } from '../../contexts/AuthContext'
import api from '../../services/api'
import { 
  Users, 
  Search, 
  Trash2, 
  Shield,
  AlertCircle,
  Loader2,
  ChevronDown,
  UserX,
  Filter
} from 'lucide-react'
import toast from 'react-hot-toast'

function AdminUsers() {
  const { user: currentUser } = useAuth()
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [roleFilter, setRoleFilter] = useState('')
  const [deleteId, setDeleteId] = useState(null)
  const [updatingId, setUpdatingId] = useState(null)

  useEffect(() => {
    fetchUsers()
  }, [])

  const fetchUsers = async () => {
    try {
      setLoading(true)
      const response = await api.get('/users')
      setUsers(response.data)
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao carregar usuários')
    } finally {
      setLoading(false)
    }
  }

  const handleRoleChange = async (userId, newRole) => {
    try {
      setUpdatingId(userId)
      await api.patch(`/users/${userId}`, { user: { role: newRole } })
      setUsers(users.map(u => u.id === userId ? { ...u, role: newRole } : u))
      toast.success('Papel atualizado com sucesso!')
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao alterar papel')
    } finally {
      setUpdatingId(null)
    }
  }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/users/${id}`)
      setUsers(users.filter(u => u.id !== id))
      toast.success('Usuário excluído!')
      setDeleteId(null)
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao excluir usuário')
    }
  }

  const getRoleBadge = (role) => {
    const badges = {
      admin: { color: 'bg-red-500/20 text-red-400 border-red-500/30', label: 'Admin' },
      developer: { color: 'bg-accent-500/20 text-accent-400 border-accent-500/30', label: 'Developer' },
      gamer: { color: 'bg-green-500/20 text-green-400 border-green-500/30', label: 'Gamer' }
    }
    return badges[role] || badges.gamer
  }

  const filteredUsers = users.filter(user => {
    const userName = user.name || ''
    const userEmail = user.email || ''
    const matchesSearch = userName.toLowerCase().includes(search.toLowerCase()) ||
                         userEmail.toLowerCase().includes(search.toLowerCase())
    const matchesRole = !roleFilter || user.role === roleFilter
    return matchesSearch && matchesRole
  })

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
          <Users className="h-8 w-8 text-primary-400" />
          Gerenciar Usuários
        </h1>
        <p className="text-dark-400 mt-1">
          {users.length} usuários cadastrados
        </p>
      </div>

      {/* Filters */}
      <div className="flex flex-col md:flex-row gap-4 mb-6">
        <div className="relative flex-1 max-w-md">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-dark-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Buscar por nome ou email..."
            className="input pl-10 w-full"
          />
        </div>
        
        <div className="relative">
          <Filter className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-dark-400" />
          <select
            value={roleFilter}
            onChange={(e) => setRoleFilter(e.target.value)}
            className="input pl-10 pr-10 appearance-none cursor-pointer"
          >
            <option value="">Todos os papéis</option>
            <option value="admin">Administradores</option>
            <option value="developer">Desenvolvedores</option>
            <option value="gamer">Gamers</option>
          </select>
          <ChevronDown className="absolute right-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-dark-400 pointer-events-none" />
        </div>
      </div>

      {/* Users Table */}
      {filteredUsers.length === 0 ? (
        <div className="card p-12 text-center">
          <UserX className="h-16 w-16 text-dark-500 mx-auto mb-4" />
          <p className="text-dark-400">
            {search || roleFilter ? 'Nenhum usuário encontrado com esses filtros' : 'Nenhum usuário cadastrado'}
          </p>
        </div>
      ) : (
        <div className="card overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead>
                <tr className="text-left text-dark-400 text-sm border-b border-dark-700 bg-dark-800/50">
                  <th className="p-4 font-medium">Usuário</th>
                  <th className="p-4 font-medium">Email</th>
                  <th className="p-4 font-medium">Papel</th>
                  <th className="p-4 font-medium">Cadastro</th>
                  <th className="p-4 font-medium text-right">Ações</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-dark-700">
                {filteredUsers.map((user) => (
                  <tr key={user.id} className="hover:bg-dark-700/30">
                    <td className="p-4">
                      <div className="flex items-center gap-3">
                        <div className="w-10 h-10 rounded-full bg-gradient-to-br from-primary-500 to-accent-500 flex items-center justify-center flex-shrink-0">
                          <span className="text-white font-medium">
                            {user.name?.charAt(0).toUpperCase()}
                          </span>
                        </div>
                        <div>
                          <p className="text-white font-medium">{user.name}</p>
                          {user.id === currentUser?.id && (
                            <span className="text-xs text-primary-400">(você)</span>
                          )}
                        </div>
                      </div>
                    </td>
                    <td className="p-4 text-dark-300">{user.email}</td>
                    <td className="p-4">
                      {user.id === currentUser?.id ? (
                        <span className={`px-2 py-1 rounded text-xs capitalize border ${getRoleBadge(user.role).color}`}>
                          {getRoleBadge(user.role).label}
                        </span>
                      ) : (
                        <div className="relative inline-block">
                          <select
                            value={user.role || 'gamer'}
                            onChange={(e) => handleRoleChange(user.id, e.target.value)}
                            disabled={updatingId === user.id}
                            className={`px-2 py-1 rounded text-xs capitalize border appearance-none cursor-pointer pr-6 ${getRoleBadge(user.role).color}`}
                          >
                            <option value="gamer">Gamer</option>
                            <option value="developer">Developer</option>
                            <option value="admin">Admin</option>
                          </select>
                          <ChevronDown className="absolute right-1 top-1/2 transform -translate-y-1/2 h-3 w-3 pointer-events-none" />
                        </div>
                      )}
                    </td>
                    <td className="p-4 text-dark-400 text-sm">
                      {new Date(user.created_at).toLocaleDateString('pt-BR')}
                    </td>
                    <td className="p-4 text-right">
                      {user.id !== currentUser?.id && (
                        <button
                          onClick={() => setDeleteId(user.id)}
                          className="p-2 text-dark-400 hover:text-red-400 hover:bg-red-500/10 rounded-lg transition-colors"
                          title="Excluir usuário"
                        >
                          <Trash2 className="h-5 w-5" />
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Delete Confirmation Modal */}
          {deleteId && (
            <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
              <div className="absolute inset-0 bg-dark-900/80 backdrop-blur-sm" onClick={() => setDeleteId(null)}></div>
              <div className="relative bg-dark-800 rounded-xl border border-red-500/30 w-full max-w-md p-6 shadow-xl">
                <div className="flex items-start gap-4">
                  <div className="p-3 bg-red-500/20 rounded-full">
                    <AlertCircle className="h-6 w-6 text-red-400" />
                  </div>
                  <div className="flex-1">
                    <h3 className="text-lg font-semibold text-white mb-2">Excluir usuário?</h3>
                    <p className="text-dark-400 text-sm mb-4">
                      Essa ação é permanente. O usuário "{users.find(u => u.id === deleteId)?.name}" será excluído.
                    </p>
                    <div className="flex gap-3">
                      <button
                        onClick={() => handleDelete(deleteId)}
                        className="bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-lg flex items-center"
                      >
                        <Trash2 className="h-4 w-4 mr-2" />
                        Excluir
                      </button>
                      <button
                        onClick={() => setDeleteId(null)}
                        className="btn-secondary"
                      >
                        Cancelar
                      </button>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Stats */}
      <div className="mt-6 grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="card p-4 text-center">
          <div className="text-2xl font-bold text-red-400">
            {users.filter(u => u.role === 'admin').length}
          </div>
          <div className="text-dark-400 text-sm">Administradores</div>
        </div>
        <div className="card p-4 text-center">
          <div className="text-2xl font-bold text-accent-400">
            {users.filter(u => u.role === 'developer').length}
          </div>
          <div className="text-dark-400 text-sm">Desenvolvedores</div>
        </div>
        <div className="card p-4 text-center">
          <div className="text-2xl font-bold text-green-400">
            {users.filter(u => u.role === 'gamer').length}
          </div>
          <div className="text-dark-400 text-sm">Gamers</div>
        </div>
      </div>
    </div>
  )
}

export default AdminUsers
