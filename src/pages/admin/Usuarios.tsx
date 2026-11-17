import React, { useState, useEffect, useRef } from 'react';
import { useAuth, authFetch } from '../../contexts/AuthContext';
import { Users, Plus, Edit2, Key, UserX, UserCheck, Shield } from 'lucide-react';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '../../components/ui/dialog';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '../../components/ui/select';



interface Role { id: number; nombre: string }
interface EmpresaAcceso {
  id: number;
  nombre: string;
  roles: Role[];
  permisos: string[];
}
interface Usuario {
  id: number;
  nombre: string;
  email: string;
  activo: boolean;
  cuenta_activa?: boolean;
  creado_en: string;
  ultimo_login: string | null;
  roles: Role[];
}

export default function UsuariosPage() {
  const { hasPermiso, usuario: currentUser, cambiarEmpresa } = useAuth();
  const [usuarios, setUsuarios] = useState<Usuario[]>([]);
  const [roles, setRoles] = useState<Role[]>([]);
  const [loadingRoles, setLoadingRoles] = useState(false);
  const [loading, setLoading] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const [showPasswordModal, setShowPasswordModal] = useState(false);
  const [editingUser, setEditingUser] = useState<Usuario | null>(null);
  const [passwordUserId, setPasswordUserId] = useState<number | null>(null);
  const [form, setForm] = useState({ nombre: '', email: '', password: '', empresaId: 0, roles: [] as number[] });
  const [newPassword, setNewPassword] = useState('');
  const [error, setError] = useState('');
  const [saving, setSaving] = useState(false);
  const rolesRequestId = useRef(0);

  const assignableCompanies = ((currentUser?.empresas ?? []) as EmpresaAcceso[]).filter(company =>
    company.roles.some(role => role.nombre === 'SUPER_ADMIN') || company.permisos.includes('usuarios:crear'),
  );

  const loadRolesForCompany = async (empresaId: number) => {
    const requestId = ++rolesRequestId.current;
    setLoadingRoles(true);
    setRoles([]);
    try {
      const response = await authFetch('/api/roles', {
        headers: { 'X-Empresa-Id': String(empresaId) },
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'No se pudieron cargar los roles');
      if (requestId === rolesRequestId.current) setRoles(data);
    } catch (roleError) {
      if (requestId === rolesRequestId.current) {
        setError(roleError instanceof Error ? roleError.message : 'No se pudieron cargar los roles');
      }
    } finally {
      if (requestId === rolesRequestId.current) setLoadingRoles(false);
    }
  };

  const fetchData = async () => {
    try {
      const [usersRes, rolesRes] = await Promise.all([
        authFetch(`/api/usuarios`),
        authFetch(`/api/roles`),
      ]);
      if (usersRes.ok) setUsuarios(await usersRes.json());
      if (rolesRes.ok) setRoles(await rolesRes.json());
    } catch (err) {
      console.error('Error loading data:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { fetchData(); }, []);

  const openCreate = () => {
    setEditingUser(null);
    const empresaId = assignableCompanies.some(company => company.id === currentUser?.empresaActivaId)
      ? currentUser?.empresaActivaId ?? 0
      : assignableCompanies[0]?.id ?? 0;
    setForm({ nombre: '', email: '', password: '', empresaId, roles: [] });
    setError('');
    setShowModal(true);
    if (empresaId) void loadRolesForCompany(empresaId);
  };

  const openEdit = (user: Usuario) => {
    setEditingUser(user);
    setForm({
      nombre: user.nombre,
      email: user.email,
      password: '',
      empresaId: currentUser?.empresaActivaId ?? 0,
      roles: user.roles.map(r => r.id),
    });
    setError('');
    setShowModal(true);
  };

  const openPasswordChange = (userId: number) => {
    setPasswordUserId(userId);
    setNewPassword('');
    setError('');
    setShowPasswordModal(true);
  };

  const handleSave = async () => {
    setError('');
    setSaving(true);
    try {
      const url = editingUser
        ? `/api/usuarios/${editingUser.id}`
        : `/api/usuarios`;
      
      const body: any = {
        nombre: form.nombre,
        email: form.email,
        roles: form.roles,
      };
      if (!editingUser) {
        body.password = form.password;
      }
      if (editingUser) {
        body.activo = editingUser.activo;
      }

      const res = await authFetch(url, {
        method: editingUser ? 'PUT' : 'POST',
        headers: !editingUser ? { 'X-Empresa-Id': String(form.empresaId) } : undefined,
        body: JSON.stringify(body),
      });

      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error || 'Error al guardar');
      }

      setShowModal(false);
      if (!editingUser && form.empresaId !== currentUser?.empresaActivaId) {
        cambiarEmpresa(form.empresaId);
      }
      await fetchData();
    } catch (err: any) {
      setError(err.message);
    } finally {
      setSaving(false);
    }
  };

  const handlePasswordChange = async () => {
    if (!passwordUserId || newPassword.length < 6) {
      setError('La contraseña debe tener al menos 6 caracteres');
      return;
    }
    setSaving(true);
    try {
      const res = await authFetch(`/api/usuarios/${passwordUserId}/password`, {
        method: 'PUT',
        body: JSON.stringify({ password: newPassword }),
      });
      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error || 'Error al cambiar contraseña');
      }
      setShowPasswordModal(false);
    } catch (err: any) {
      setError(err.message);
    } finally {
      setSaving(false);
    }
  };

  const toggleActive = async (user: Usuario) => {
    try {
      const res = await authFetch(`/api/usuarios/${user.id}`, {
        method: 'PUT',
        body: JSON.stringify({ activo: !user.activo }),
      });
      if (res.ok) fetchData();
    } catch (err) {
      console.error(err);
    }
  };

  const toggleRole = (rolId: number) => {
    setForm(prev => ({
      ...prev,
      roles: prev.roles.includes(rolId)
        ? prev.roles.filter(r => r !== rolId)
        : [...prev.roles, rolId],
    }));
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center py-20">
        <div className="w-8 h-8 border-4 border-indigo-500 border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div>
      {/* Header */}
      <div className="flex items-center justify-between mb-6">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 bg-indigo-100 rounded-xl flex items-center justify-center">
            <Users className="w-5 h-5 text-indigo-600" />
          </div>
          <div>
            <h1 className="text-2xl font-bold text-gray-800">Usuarios</h1>
            <p className="text-sm text-gray-500">{usuarios.length} cuentas con acceso a la empresa activa</p>
          </div>
        </div>
        {assignableCompanies.length > 0 && (
          <button onClick={openCreate} className="flex items-center gap-2 bg-indigo-600 hover:bg-indigo-700 text-white px-4 py-2.5 rounded-xl text-sm font-medium transition-colors shadow-sm">
            <Plus className="w-4 h-4" /> Agregar usuario
          </button>
        )}
      </div>

      {/* Table */}
      <div className="bg-white rounded-xl border border-gray-200 shadow-sm overflow-hidden">
        <table className="w-full">
          <thead>
            <tr className="bg-gray-50 border-b border-gray-200">
              <th className="text-left px-5 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Usuario</th>
              <th className="text-left px-5 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Roles</th>
              <th className="text-left px-5 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Estado</th>
              <th className="text-left px-5 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Último Acceso</th>
              <th className="text-right px-5 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Acciones</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-100">
            {usuarios.map(user => (
              <tr key={user.id} className={`hover:bg-gray-50/50 transition-colors ${!user.activo ? 'opacity-50' : ''}`}>
                <td className="px-5 py-4">
                  <div className="flex items-center gap-3">
                    <div className="w-9 h-9 rounded-full bg-gradient-to-br from-indigo-500 to-purple-600 flex items-center justify-center text-white text-sm font-semibold flex-shrink-0">
                      {user.nombre.charAt(0).toUpperCase()}
                    </div>
                    <div>
                      <p className="font-medium text-gray-800 text-sm">{user.nombre}</p>
                  <p className="text-xs text-gray-400">{user.email}</p>
                  {user.cuenta_activa === false && <p className="mt-0.5 text-xs font-medium text-red-600">Cuenta compartida desactivada</p>}
                    </div>
                  </div>
                </td>
                <td className="px-5 py-4">
                  <div className="flex flex-wrap gap-1.5">
                    {user.roles.map(role => (
                      <span key={role.id} className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md text-xs font-medium ${
                        role.nombre === 'SUPER_ADMIN' 
                          ? 'bg-amber-100 text-amber-700' 
                          : 'bg-indigo-50 text-indigo-600'
                      }`}>
                        <Shield className="w-3 h-3" />
                        {role.nombre}
                      </span>
                    ))}
                    {user.roles.length === 0 && (
                      <span className="text-xs text-gray-400 italic">Sin roles</span>
                    )}
                  </div>
                </td>
                <td className="px-5 py-4">
                  <span className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-medium ${
                    user.activo ? 'bg-green-50 text-green-700' : 'bg-red-50 text-red-600'
                  }`}>
                    <span className={`w-1.5 h-1.5 rounded-full ${user.activo ? 'bg-green-500' : 'bg-red-400'}`} />
                    {user.activo ? 'Con acceso' : 'Sin acceso'}
                  </span>
                </td>
                <td className="px-5 py-4 text-sm text-gray-500">
                  {user.ultimo_login 
                    ? new Date(user.ultimo_login).toLocaleString('es-PE', { dateStyle: 'short', timeStyle: 'short' })
                    : <span className="text-gray-300 italic">Nunca</span>
                  }
                </td>
                <td className="px-5 py-4 text-right">
                  {user.id !== currentUser?.id && (
                    <div className="flex items-center gap-1 justify-end">
                      {hasPermiso('usuarios', 'editar') && (
                        <>
                          <button onClick={() => openEdit(user)} title="Editar" className="p-1.5 text-gray-400 hover:text-indigo-600 hover:bg-indigo-50 rounded-lg transition-colors">
                            <Edit2 className="w-4 h-4" />
                          </button>
                          <button onClick={() => openPasswordChange(user.id)} title="Cambiar contraseña" className="p-1.5 text-gray-400 hover:text-amber-600 hover:bg-amber-50 rounded-lg transition-colors">
                            <Key className="w-4 h-4" />
                          </button>
                          <button onClick={() => toggleActive(user)} title={user.activo ? 'Quitar acceso a esta empresa' : 'Dar acceso a esta empresa'} className={`p-1.5 rounded-lg transition-colors ${user.activo ? 'text-gray-400 hover:text-red-600 hover:bg-red-50' : 'text-gray-400 hover:text-green-600 hover:bg-green-50'}`}>
                            {user.activo ? <UserX className="w-4 h-4" /> : <UserCheck className="w-4 h-4" />}
                          </button>
                        </>
                      )}
                    </div>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Create/Edit Modal */}
      <Dialog open={showModal} onOpenChange={(open) => { if (!open) setShowModal(false); }}>
          <DialogContent className="max-w-lg p-0">
            <DialogHeader className="border-b border-gray-100 px-6 py-4">
              <DialogTitle>{editingUser ? 'Editar acceso' : 'Agregar usuario'}</DialogTitle>
              <DialogDescription>
                El usuario se agregará a la empresa seleccionada. Si el email ya existe, se añade el acceso a esa cuenta y conserva su contraseña.
              </DialogDescription>
            </DialogHeader>
            <div className="p-6 space-y-4">
              {error && <div className="bg-red-50 text-red-600 text-sm px-4 py-2.5 rounded-xl">{error}</div>}
              {!editingUser && (
                <>
                  <div>
                    <label htmlFor="usuario-empresa-select" className="mb-1 block text-sm font-medium text-gray-700">Empresa donde tendrá acceso</label>
                    <Select
                      value={form.empresaId ? String(form.empresaId) : null}
                      onValueChange={value => {
                        const empresaId = Number(value);
                        if (!Number.isSafeInteger(empresaId) || empresaId <= 0) return;
                        setForm(previous => ({ ...previous, empresaId, roles: [] }));
                        setError('');
                        void loadRolesForCompany(empresaId);
                      }}
                      items={assignableCompanies.map(company => ({ value: String(company.id), label: company.nombre }))}
                    >
                      <SelectTrigger id="usuario-empresa-select"><SelectValue placeholder="Selecciona una empresa" /></SelectTrigger>
                      <SelectContent>
                        {assignableCompanies.map(company => (
                          <SelectItem key={company.id} value={String(company.id)}>{company.nombre}</SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>

                </>
              )}
              
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Nombre</label>
                <input value={form.nombre} onChange={e => setForm({...form, nombre: e.target.value})} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400" placeholder="Nombre completo" />
              </div>
              
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Email de la cuenta</label>
                <input type="email" value={form.email} onChange={e => setForm({...form, email: e.target.value})} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400" placeholder="usuario@email.com" />
              </div>
              
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Contraseña para una cuenta nueva</label>
                    <input type="password" value={form.password} onChange={e => setForm({...form, password: e.target.value})} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400" placeholder="Déjala vacía si la cuenta ya existe" />
                  </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Roles</label>
                {loadingRoles ? (
                  <p className="col-span-2 text-sm text-gray-500">Cargando roles de la empresa…</p>
                ) : (
                <div className="grid grid-cols-2 gap-2">
                  {roles.map(role => (
                    <label key={role.id} className={`flex items-center gap-2 px-3 py-2.5 rounded-xl border cursor-pointer transition-all text-sm ${
                      form.roles.includes(role.id) 
                        ? 'border-indigo-300 bg-indigo-50 text-indigo-700' 
                        : 'border-gray-200 hover:border-gray-300 text-gray-600'
                    }`}>
                      <input type="checkbox" checked={form.roles.includes(role.id)} onChange={() => toggleRole(role.id)} className="accent-indigo-600" />
                      <Shield className="w-3.5 h-3.5" />
                      {role.nombre}
                    </label>
                  ))}
                </div>
                )}
              </div>
            </div>
            <DialogFooter className="mt-0 border-t border-gray-100 bg-gray-50/70 px-6 py-4">
              <button type="button" onClick={() => setShowModal(false)} className="inline-flex min-h-10 items-center justify-center rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 transition-colors hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2">Cancelar</button>
              <button type="button" onClick={handleSave} disabled={saving || loadingRoles || !form.nombre || !form.email || (!editingUser && !form.empresaId)} className="inline-flex min-h-10 items-center justify-center rounded-md bg-indigo-600 px-4 text-sm font-medium text-white transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:opacity-50">
                {saving ? 'Guardando...' : editingUser ? 'Actualizar' : 'Crear Usuario'}
              </button>
            </DialogFooter>
          </DialogContent>
      </Dialog>

      {/* Password Change Modal */}
      <Dialog open={showPasswordModal} onOpenChange={(open) => { if (!open) setShowPasswordModal(false); }}>
          <DialogContent className="max-w-sm p-0">
            <DialogHeader className="border-b border-gray-100 px-6 py-4">
              <DialogTitle>Cambiar Contraseña</DialogTitle>
              <DialogDescription>Cambiarás la contraseña de la cuenta compartida y se cerrarán sus sesiones en todas las empresas.</DialogDescription>
            </DialogHeader>
            <div className="p-6 space-y-4">
              {error && <div className="bg-red-50 text-red-600 text-sm px-4 py-2.5 rounded-xl">{error}</div>}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Nueva contraseña</label>
                <input type="password" value={newPassword} onChange={e => setNewPassword(e.target.value)} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400" placeholder="Mínimo 6 caracteres" />
              </div>
            </div>
            <DialogFooter className="mt-0 border-t border-gray-100 bg-gray-50/70 px-6 py-4">
              <button type="button" onClick={() => setShowPasswordModal(false)} className="inline-flex min-h-10 items-center justify-center rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 transition-colors hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2">Cancelar</button>
              <button type="button" onClick={handlePasswordChange} disabled={saving || newPassword.length < 6} className="inline-flex min-h-10 items-center justify-center rounded-md bg-amber-500 px-4 text-sm font-medium text-white transition-colors hover:bg-amber-600 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-amber-500 focus-visible:ring-offset-2 disabled:opacity-50">
                {saving ? 'Guardando...' : 'Cambiar Contraseña'}
              </button>
            </DialogFooter>
          </DialogContent>
      </Dialog>
    </div>
  );
}

