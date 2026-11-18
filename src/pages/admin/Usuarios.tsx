import React, { useState, useEffect } from 'react';
import { useAuth, authFetch } from '../../contexts/AuthContext';
import { Users, Plus, Edit2, Key, UserX, UserCheck, Shield, Check, ChevronDown } from 'lucide-react';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '../../components/ui/dialog';
import { Popover } from '@base-ui/react/popover';

interface Role { id: number; nombre: string }
interface EmpresaAcceso {
  id: number;
  nombre: string;
  roles: Role[];
  permisos: string[];
}
interface EmpresaOpcion {
  empresa_id: number;
  empresa_codigo: string;
  empresa_nombre: string;
  can_create: boolean;
  can_edit?: boolean;
  existe?: boolean;
  activo?: boolean;
  roles_asignados?: number[];
  roles: Role[];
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

function isValidEmail(value: string): boolean {
  return /^[^\s@]+@[^\s@]+$/.test(value);
}

export default function UsuariosPage() {
  const { hasPermiso, usuario: currentUser, cambiarEmpresa } = useAuth();
  const [usuarios, setUsuarios] = useState<Usuario[]>([]);
  const [companyOptions, setCompanyOptions] = useState<EmpresaOpcion[]>([]);
  const [editingCompanyOptions, setEditingCompanyOptions] = useState<EmpresaOpcion[]>([]);
  const [roles, setRoles] = useState<Role[]>([]);
  const [loading, setLoading] = useState(true);
  const [loadingEditingCompanies, setLoadingEditingCompanies] = useState(false);
  const [showModal, setShowModal] = useState(false);
  const [showPasswordModal, setShowPasswordModal] = useState(false);
  const [editingUser, setEditingUser] = useState<Usuario | null>(null);
  const [passwordUserId, setPasswordUserId] = useState<number | null>(null);
  const [form, setForm] = useState({ nombre: '', email: '', password: '', empresaIds: [] as number[], roles: [] as number[] });
  const [newPassword, setNewPassword] = useState('');
  const [error, setError] = useState('');
  const [saving, setSaving] = useState(false);
  const [selectedRoleNames, setSelectedRoleNames] = useState<string[]>([]);
  const [companyPickerOpen, setCompanyPickerOpen] = useState(false);

  const assignableCompanies = companyOptions.filter(company => company.can_create);
  const canCreateUsers = assignableCompanies.length > 0 || ((currentUser?.empresas ?? []) as EmpresaAcceso[]).some(company =>
    company.roles.some(role => role.nombre === 'SUPER_ADMIN') || company.permisos.includes('usuarios:crear'),
  );

  const fetchData = async () => {
    try {
      const [usersRes, rolesRes, companiesRes] = await Promise.all([
        authFetch(`/api/usuarios`),
        authFetch(`/api/roles`),
        authFetch(`/api/usuarios/empresas/opciones`),
      ]);
      if (usersRes.ok) setUsuarios(await usersRes.json());
      if (rolesRes.ok) setRoles(await rolesRes.json());
      if (companiesRes.ok) setCompanyOptions(await companiesRes.json());
    } catch (err) {
      console.error('Error loading data:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { fetchData(); }, []);

  const openCreate = () => {
    setEditingUser(null);
    setEditingCompanyOptions([]);
    setLoadingEditingCompanies(false);
    const empresaId = assignableCompanies.some(company => company.empresa_id === currentUser?.empresaActivaId)
      ? currentUser?.empresaActivaId ?? 0
      : assignableCompanies[0]?.empresa_id ?? 0;
    const primaryCompany = assignableCompanies.find(company => company.empresa_id === empresaId);
    setForm({ nombre: '', email: '', password: '', empresaIds: empresaId ? [empresaId] : [], roles: [] });
    setRoles(primaryCompany?.roles ?? []);
    setSelectedRoleNames([]);
    setCompanyPickerOpen(false);
    setError('');
    setShowModal(true);
  };

  const openEdit = async (user: Usuario) => {
    setEditingUser(user);
    setForm({
      nombre: user.nombre,
      email: user.email,
      password: '',
      empresaIds: [],
      roles: user.roles.map(r => r.id),
    });
    setSelectedRoleNames(user.roles.map(role => role.nombre));
    setEditingCompanyOptions([]);
    setLoadingEditingCompanies(true);
    setCompanyPickerOpen(false);
    setError('');
    setShowModal(true);

    try {
      const res = await authFetch(`/api/usuarios/${user.id}/empresas`);
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'No se pudieron cargar las empresas del usuario');

      const options: EmpresaOpcion[] = data;
      const activeCompanyIds = options
        .filter(company => company.existe && company.activo)
        .map(company => company.empresa_id);
      setEditingCompanyOptions(options);
      setForm(previous => ({ ...previous, empresaIds: activeCompanyIds }));
    } catch (err: any) {
      setError(err.message || 'No se pudieron cargar las empresas del usuario');
    } finally {
      setLoadingEditingCompanies(false);
    }
  };

  const openPasswordChange = (userId: number) => {
    setPasswordUserId(userId);
    setNewPassword('');
    setError('');
    setShowPasswordModal(true);
  };

  const handleSave = async () => {
    setError('');
    const nombre = form.nombre.trim();
    const email = form.email.trim().toLowerCase();
    if (!nombre) {
      setError('El nombre es requerido');
      return;
    }
    if (!email) {
      setError('El email es requerido');
      return;
    }
    if (!isValidEmail(email)) {
      setError('Ingresa un email válido');
      return;
    }
    if (form.empresaIds.length === 0) {
      setError('El usuario debe conservar acceso a al menos una empresa seleccionada');
      return;
    }
    if (!editingUser && selectedRoleNames.length === 0) {
      setError('Selecciona al menos un rol');
      return;
    }
    if (!editingUser && form.password.length > 0 && form.password.length < 6) {
      setError('La contraseña debe tener al menos 6 caracteres');
      return;
    }
    setSaving(true);
    try {
      const url = editingUser
        ? `/api/usuarios/${editingUser.id}`
        : `/api/usuarios`;
      
      const body: Record<string, unknown> = { nombre, email };
      if (!editingUser) {
        body.password = form.password;
        body.empresas = form.empresaIds.map(empresaId => {
          const company = assignableCompanies.find(option => option.empresa_id === empresaId);
          if (!company) throw new Error('Una de las empresas seleccionadas ya no está disponible');
          const mappedRoles = selectedRoleNames.map(roleName => company.roles.find(role => role.nombre === roleName));
          const missingRoleIndex = mappedRoles.findIndex(role => !role);
          if (missingRoleIndex >= 0) {
            throw new Error(`El rol ${selectedRoleNames[missingRoleIndex]} no está disponible en ${company.empresa_nombre}`);
          }
          return {
            empresa_id: empresaId,
            roles: mappedRoles.filter((role): role is Role => Boolean(role)).map(role => role.id),
          };
        });
      }
      if (editingUser) {
        if (loadingEditingCompanies || editingCompanyOptions.length === 0) {
          throw new Error('Espera a que se carguen las empresas del usuario');
        }
        body.empresas = editingCompanyOptions.map(company => {
          const activo = form.empresaIds.includes(company.empresa_id);
          let roleIds = company.roles_asignados ?? [];

          if (company.empresa_id === currentUser?.empresaActivaId) {
            roleIds = form.roles;
          } else if (activo && (!company.existe || !company.activo) && roleIds.length === 0) {
            const mappedRoles = selectedRoleNames.map(roleName => company.roles.find(role => role.nombre === roleName));
            const missingRoleIndex = mappedRoles.findIndex(role => !role);
            if (missingRoleIndex >= 0) {
              throw new Error(`El rol ${selectedRoleNames[missingRoleIndex]} no está disponible en ${company.empresa_nombre}`);
            }
            roleIds = mappedRoles.filter((role): role is Role => Boolean(role)).map(role => role.id);
            if (roleIds.length === 0) {
              throw new Error(`Asigna al menos un rol para agregar acceso a ${company.empresa_nombre}`);
            }
          }

          return { empresa_id: company.empresa_id, activo, roles: roleIds };
        });
      }

      const res = await authFetch(url, {
        method: editingUser ? 'PUT' : 'POST',
        headers: !editingUser ? { 'X-Empresa-Id': String(form.empresaIds[0]) } : undefined,
        body: JSON.stringify(body),
      });

      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error || 'Error al guardar');
      }

      setShowModal(false);
      if (!editingUser && !form.empresaIds.includes(currentUser?.empresaActivaId ?? 0)) {
        cambiarEmpresa(form.empresaIds[0]);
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
    const role = roles.find(item => item.id === rolId);
    const isSelected = form.roles.includes(rolId);
    setForm(prev => ({
      ...prev,
      roles: isSelected
        ? prev.roles.filter(r => r !== rolId)
        : [...prev.roles, rolId],
    }));
    if (role) {
      setSelectedRoleNames(previous => isSelected
        ? previous.filter(name => name !== role.nombre)
        : [...previous, role.nombre]);
    }
  };

  const toggleCompany = (empresaId: number) => {
    const nextEmpresaIds = form.empresaIds.includes(empresaId)
      ? form.empresaIds.filter(id => id !== empresaId)
      : [...form.empresaIds, empresaId];

    if (!editingUser) {
      const primaryCompany = assignableCompanies.find(company => company.empresa_id === nextEmpresaIds[0]);
      const nextRoles = primaryCompany?.roles ?? [];
      const nextRoleNames = selectedRoleNames.filter(name => nextRoles.some(role => role.nombre === name));
      const nextRoleIds = nextRoles.filter(role => nextRoleNames.includes(role.nombre)).map(role => role.id);
      setRoles(nextRoles);
      setSelectedRoleNames(nextRoleNames);
      setForm(previous => ({ ...previous, empresaIds: nextEmpresaIds, roles: nextRoleIds }));
    } else {
      setForm(previous => ({ ...previous, empresaIds: nextEmpresaIds }));
    }
    setError('');
  };

  const selectorCompanies = editingUser ? editingCompanyOptions : assignableCompanies;
  const selectedCompanyNames = selectorCompanies
    .filter(company => form.empresaIds.includes(company.empresa_id))
    .map(company => company.empresa_nombre);
  const companySelectionLabel = selectedCompanyNames.length
    ? selectedCompanyNames.join(', ')
    : 'Selecciona una o varias empresas';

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
        {canCreateUsers && (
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
                {editingUser
                  ? 'Administra las empresas a las que este usuario tiene acceso.'
                  : 'El usuario se agregará a las empresas seleccionadas. Si el email ya existe, se añade el acceso a esa cuenta y conserva su contraseña.'}
              </DialogDescription>
            </DialogHeader>
            <div className="px-6 pb-6 space-y-4">
              {error && <div className="bg-red-50 text-red-600 text-sm px-4 py-2.5 rounded-xl">{error}</div>}
              <div>
                  <label htmlFor="usuario-empresa-select" className="mb-1 block text-sm font-medium text-gray-700">
                    {editingUser ? 'Empresas con acceso' : 'Empresas donde tendrá acceso'}
                  </label>
                  <Popover.Root open={companyPickerOpen} onOpenChange={setCompanyPickerOpen}>
                    <Popover.Trigger
                      id="usuario-empresa-select"
                      type="button"
                      aria-label="Seleccionar empresas"
                      disabled={loadingEditingCompanies || (Boolean(editingUser) && editingCompanyOptions.length === 0)}
                      className="inline-flex h-10 w-full items-center justify-between gap-2 rounded-lg border border-gray-300 bg-white px-3 text-left text-sm text-gray-900 outline-none transition-colors hover:border-gray-400 focus-visible:border-indigo-500 focus-visible:ring-2 focus-visible:ring-indigo-500/20"
                    >
                      <span className={`min-w-0 flex-1 truncate ${selectedCompanyNames.length ? '' : 'text-gray-500'}`}>
                        {companySelectionLabel}
                      </span>
                      <ChevronDown className="size-4 shrink-0 text-gray-500" aria-hidden="true" />
                    </Popover.Trigger>
                    <Popover.Portal>
                      <Popover.Positioner align="start" side="bottom" sideOffset={4} className="z-50 outline-none">
                        <Popover.Popup className="w-(--anchor-width) overflow-hidden rounded-lg border border-gray-200 bg-white text-gray-900 shadow-lg outline-none data-open:animate-in data-open:fade-in-0 data-open:zoom-in-95 data-closed:animate-out data-closed:fade-out-0 data-closed:zoom-out-95">
                          <div className="max-h-64 overflow-y-auto p-1">
                            {selectorCompanies.length > 0 ? selectorCompanies.map(company => {
                              const selected = form.empresaIds.includes(company.empresa_id);
                              const canToggle = !editingUser
                                || Boolean(company.can_edit || (company.can_create && (!company.existe || !company.activo)));
                              return (
                                <button
                                  key={company.empresa_id}
                                  type="button"
                                  aria-pressed={selected}
                                  disabled={!canToggle || loadingEditingCompanies}
                                  onClick={() => toggleCompany(company.empresa_id)}
                                  className={`flex min-h-9 w-full items-center gap-2 rounded-md px-2.5 py-2 text-left text-sm outline-none transition-colors hover:bg-gray-100 focus-visible:bg-gray-100 disabled:cursor-not-allowed disabled:opacity-50 ${selected ? 'text-indigo-700' : 'text-gray-700'}`}
                                >
                                  <span className="flex size-4 shrink-0 items-center justify-center text-indigo-600">
                                    {selected && <Check className="size-4" aria-hidden="true" />}
                                  </span>
                                  <span className="min-w-0 flex-1 truncate">{company.empresa_nombre}</span>
                                </button>
                              );
                            }) : (
                              <p className="px-2.5 py-3 text-sm text-gray-500">
                                {loadingEditingCompanies ? 'Cargando empresas…' : 'No hay empresas disponibles para asignar.'}
                              </p>
                            )}
                          </div>
                          {selectorCompanies.length > 0 && (
                            <p className="border-t border-gray-100 px-3 py-2 text-xs text-gray-500">
                              {editingUser ? 'Desmarca una empresa para retirar su acceso.' : 'Puedes seleccionar varias empresas.'}
                            </p>
                          )}
                        </Popover.Popup>
                      </Popover.Positioner>
                    </Popover.Portal>
                  </Popover.Root>
              </div>
              
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Nombre</label>
                  <input required value={form.nombre} onChange={e => setForm({...form, nombre: e.target.value})} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400" placeholder="Nombre completo" />
              </div>
              
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Email de la cuenta</label>
                <input required type="email" value={form.email} onChange={e => setForm({...form, email: e.target.value})} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400" placeholder="usuario@email.com" />
                {form.email.trim() && !isValidEmail(form.email.trim()) && <p className="mt-1 text-xs text-red-600">Ingresa un email válido.</p>}
              </div>
              
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Contraseña para una cuenta nueva</label>
                    <input type="password" value={form.password} onChange={e => setForm({...form, password: e.target.value})} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400" placeholder="Déjala vacía si la cuenta ya existe" />
                    {form.password.length > 0 && form.password.length < 6 && <p className="mt-1 text-xs text-red-600">La contraseña debe tener al menos 6 caracteres.</p>}
                  </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  {editingUser ? 'Roles en la empresa activa' : 'Roles'}
                </label>
                {roles.length === 0 ? (
                  <p className="col-span-2 text-sm text-gray-500">No hay roles disponibles para esta empresa.</p>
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
              <button type="button" onClick={handleSave} disabled={saving || loadingEditingCompanies || !form.nombre.trim() || !isValidEmail(form.email.trim()) || (editingUser && (editingCompanyOptions.length === 0 || !form.empresaIds.length)) || (!editingUser && (!form.empresaIds.length || !selectedRoleNames.length))} className="inline-flex min-h-10 items-center justify-center rounded-md bg-indigo-600 px-4 text-sm font-medium text-white transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:opacity-50">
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

