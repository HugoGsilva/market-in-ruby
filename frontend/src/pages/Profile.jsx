import { useState, useEffect } from 'react'
import { useAuth } from '../contexts/AuthContext'
import api from '../services/api'
import { 
  User, 
  Mail, 
  Calendar, 
  Shield, 
  Save, 
  Trash2,
  AlertCircle,
  Loader2,
  Key,
  Edit3
} from 'lucide-react'
import toast from 'react-hot-toast'
import { useNavigate } from 'react-router-dom'

function Profile() {
  const { user, logout, updateUser } = useAuth()
  const navigate = useNavigate()
  
  const [editing, setEditing] = useState(false)
  const [changingPassword, setChangingPassword] = useState(false)
  const [loading, setLoading] = useState(false)
  const [deleteConfirm, setDeleteConfirm] = useState(false)
  
  const [formData, setFormData] = useState({
    name: '',
    email: ''
  })
  
  const [passwordData, setPasswordData] = useState({
    current_password: '',
    password: '',
    password_confirmation: ''
  })

  useEffect(() => {
    if (user) {
      setFormData({
        name: user.name,
        email: user.email
      })
    }
  }, [user])

  const handleUpdateProfile = async (e) => {
    e.preventDefault()
    setLoading(true)
    
    try {
      const response = await api.patch(`/users/${user.id}`, { user: formData })
      updateUser(response.data)
      toast.success('Perfil atualizado com sucesso!')
      setEditing(false)
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao atualizar perfil')
    } finally {
      setLoading(false)
    }
  }

  const handleChangePassword = async (e) => {
    e.preventDefault()
    
    if (passwordData.password !== passwordData.password_confirmation) {
      toast.error('As senhas não coincidem')
      return
    }
    
    setLoading(true)
    
    try {
      await api.patch(`/users/${user.id}`, { user: passwordData })
      toast.success('Senha alterada com sucesso!')
      setChangingPassword(false)
      setPasswordData({ current_password: '', password: '', password_confirmation: '' })
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao alterar senha')
    } finally {
      setLoading(false)
    }
  }

  const handleDeleteAccount = async () => {
    setLoading(true)
    
    try {
      await api.delete(`/users/${user.id}`)
      toast.success('Conta excluída. Até logo!')
      logout()
      navigate('/')
    } catch (error) {
      toast.error(error.response?.data?.message || 'Erro ao excluir conta')
    } finally {
      setLoading(false)
    }
  }

  const getRoleBadge = (role) => {
    const badges = {
      admin: { color: 'bg-red-500/20 text-red-400 border-red-500/30', label: 'Administrador' },
      developer: { color: 'bg-accent-500/20 text-accent-400 border-accent-500/30', label: 'Desenvolvedor' },
      gamer: { color: 'bg-green-500/20 text-green-400 border-green-500/30', label: 'Gamer' }
    }
    const badge = badges[role] || badges.gamer
    return (
      <span className={`px-3 py-1 rounded-full text-sm border ${badge.color}`}>
        {badge.label}
      </span>
    )
  }

  if (!user) return null

  return (
    <div className="max-w-2xl mx-auto">
      <h1 className="text-3xl font-display font-bold text-white mb-8 flex items-center gap-3">
        <User className="h-8 w-8 text-primary-400" />
        Meu Perfil
      </h1>

      {/* Profile Card */}
      <div className="card p-6 mb-6">
        <div className="flex items-start justify-between mb-6">
          <div className="flex items-center gap-4">
            <div className="w-20 h-20 rounded-full bg-gradient-to-br from-primary-500 to-accent-500 flex items-center justify-center">
              <span className="text-3xl font-bold text-white">
                {user.name?.charAt(0).toUpperCase()}
              </span>
            </div>
            <div>
              <h2 className="text-2xl font-bold text-white">{user.name}</h2>
              <p className="text-dark-400">{user.email}</p>
              <div className="mt-2">
                {getRoleBadge(user.role)}
              </div>
            </div>
          </div>
          
          {!editing && (
            <button
              onClick={() => setEditing(true)}
              className="btn-secondary"
            >
              <Edit3 className="h-4 w-4 mr-2" />
              Editar
            </button>
          )}
        </div>

        {editing ? (
          <form onSubmit={handleUpdateProfile} className="space-y-4">
            <div>
              <label className="label">Nome</label>
              <input
                type="text"
                value={formData.name}
                onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                className="input"
                required
              />
            </div>
            <div>
              <label className="label">Email</label>
              <input
                type="email"
                value={formData.email}
                onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                className="input"
                required
              />
            </div>
            <div className="flex gap-3">
              <button type="submit" disabled={loading} className="btn-primary">
                {loading ? <Loader2 className="h-5 w-5 animate-spin" /> : (
                  <>
                    <Save className="h-4 w-4 mr-2" />
                    Salvar
                  </>
                )}
              </button>
              <button
                type="button"
                onClick={() => {
                  setEditing(false)
                  setFormData({ name: user.name, email: user.email })
                }}
                className="btn-secondary"
              >
                Cancelar
              </button>
            </div>
          </form>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4 text-sm">
            <div className="flex items-center gap-3 text-dark-400">
              <Mail className="h-5 w-5" />
              <span>{user.email}</span>
            </div>
            <div className="flex items-center gap-3 text-dark-400">
              <Shield className="h-5 w-5" />
              <span className="capitalize">{user.role}</span>
            </div>
            <div className="flex items-center gap-3 text-dark-400">
              <Calendar className="h-5 w-5" />
              <span>Membro desde {new Date(user.created_at).toLocaleDateString('pt-BR')}</span>
            </div>
          </div>
        )}
      </div>

      {/* Change Password */}
      <div className="card p-6 mb-6">
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-lg font-semibold text-white flex items-center gap-2">
            <Key className="h-5 w-5 text-primary-400" />
            Alterar Senha
          </h3>
          {!changingPassword && (
            <button
              onClick={() => setChangingPassword(true)}
              className="btn-secondary text-sm"
            >
              Alterar
            </button>
          )}
        </div>

        {changingPassword && (
          <form onSubmit={handleChangePassword} className="space-y-4">
            <div>
              <label className="label">Nova Senha</label>
              <input
                type="password"
                value={passwordData.password}
                onChange={(e) => setPasswordData({ ...passwordData, password: e.target.value })}
                className="input"
                placeholder="Mínimo 6 caracteres"
                required
                minLength={6}
              />
            </div>
            <div>
              <label className="label">Confirmar Nova Senha</label>
              <input
                type="password"
                value={passwordData.password_confirmation}
                onChange={(e) => setPasswordData({ ...passwordData, password_confirmation: e.target.value })}
                className="input"
                placeholder="Repita a nova senha"
                required
              />
            </div>
            <div className="flex gap-3">
              <button type="submit" disabled={loading} className="btn-primary">
                {loading ? <Loader2 className="h-5 w-5 animate-spin" /> : 'Alterar Senha'}
              </button>
              <button
                type="button"
                onClick={() => {
                  setChangingPassword(false)
                  setPasswordData({ current_password: '', password: '', password_confirmation: '' })
                }}
                className="btn-secondary"
              >
                Cancelar
              </button>
            </div>
          </form>
        )}
      </div>

      {/* Danger Zone */}
      <div className="card p-6 border-red-500/30">
        <h3 className="text-lg font-semibold text-red-400 flex items-center gap-2 mb-4">
          <AlertCircle className="h-5 w-5" />
          Zona de Perigo
        </h3>
        
        {!deleteConfirm ? (
          <div className="flex items-center justify-between">
            <div>
              <p className="text-white font-medium">Excluir minha conta</p>
              <p className="text-dark-400 text-sm">Esta ação não pode ser desfeita</p>
            </div>
            <button
              onClick={() => setDeleteConfirm(true)}
              className="btn-secondary text-red-400 border-red-500/30 hover:bg-red-500/10"
            >
              <Trash2 className="h-4 w-4 mr-2" />
              Excluir
            </button>
          </div>
        ) : (
          <div className="bg-red-500/10 border border-red-500/30 rounded-lg p-4">
            <p className="text-red-300 mb-4">
              Tem certeza? Todos os seus dados serão permanentemente excluídos.
            </p>
            <div className="flex gap-3">
              <button
                onClick={handleDeleteAccount}
                disabled={loading}
                className="bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-lg flex items-center"
              >
                {loading ? <Loader2 className="h-5 w-5 animate-spin" /> : (
                  <>
                    <Trash2 className="h-4 w-4 mr-2" />
                    Sim, excluir minha conta
                  </>
                )}
              </button>
              <button
                onClick={() => setDeleteConfirm(false)}
                className="btn-secondary"
              >
                Cancelar
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

export default Profile
