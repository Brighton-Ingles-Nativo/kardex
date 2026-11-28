import React, { useState, useEffect } from 'react';
import { useAuth, authFetch } from '../../contexts/AuthContext';
import { Shield, Plus, Edit2, Trash2, Check, Users, Lock } from 'lucide-react';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '../../components/ui/dialog';
import { useConfirmDialog } from '../../hooks/use-confirm-dialog';
import { useNotice } from '../../contexts/NoticeContext';



interface Role { id: number; nombre: string; descripcion: string; es_sistema: boolean; total_permisos: number; total_usuarios: number }
interface Permiso { id: number; modulo: string; accion: string; descripcion: string; asignado: boolean }

const MODULO_LABELS: Record<string, string> = {
  dashboard: 'Dashboard',
  productos: 'Productos',
  terceros: 'Directorio',
  movimientos: 'Movimientos',
  kardex: 'Kardex',
  centros_costo: 'Centros de Costo',
  usuarios: 'Usuarios',
  roles: 'Roles',
};

const ACCION_LABELS: Record<string, string> = {
  ver: 'Ver',
  crear: 'Crear',
  editar: 'Editar',
  eliminar: 'Eliminar',
};

export default function RolesPage() {
  const { hasPermiso } = useAuth();
  const { confirm, confirmDialog } = useConfirmDialog();
  const { notify } = useNotice();
  const [roles, setRoles] = useState<Role[]>([]);
  const [selectedRole, setSelectedRole] = useState<Role | null>(null);
  const [permisos, setPermisos] = useState<Permiso[]>([]);
  const [loading, setLoading] = useState(true);
  const [loadingPermisos, setLoadingPermisos] = useState(false);
  const [saving, setSaving] = useState(false);
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showEditModal, setShowEditModal] = useState(false);
  const [formNombre, setFormNombre] = useState('');
  const [formDescripcion, setFormDescripcion] = useState('');
  const [error, setError] = useState('');

  const fetchRoles = async () => {
    try {
      const res = await authFetch(`/api/roles`);
      if (res.ok) {
        const data = await res.json();
        setRoles(data);
        // Auto-select first role if none selected
        if (!selectedRole && data.length > 0) {
          loadPermisos(data[0]);
        }
      }
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const loadPermisos = async (role: Role) => {
    setSelectedRole(role);
    setLoadingPermisos(true);
    try {
      const res = await authFetch(`/api/roles/${role.id}/permisos`);
      if (res.ok) setPermisos(await res.json());
    } catch (err) {
      console.error(err);
    } finally {
      setLoadingPermisos(false);
    }
  };

  useEffect(() => { fetchRoles(); }, []);

  // Group permisos by modulo for the matrix display
  const permisosByModulo = permisos.reduce((acc, p) => {
    if (!acc[p.modulo]) acc[p.modulo] = {};
    acc[p.modulo][p.accion] = p;
    return acc;
  }, {} as Record<string, Record<string, Permiso>>);

  const allAcciones = ['ver', 'crear', 'editar', 'eliminar'];
  const modulos = Object.keys(MODULO_LABELS);

  const togglePermiso = async (permiso: Permiso) => {
    if (!selectedRole || selectedRole.es_sistema) return;

    const updated = permisos.map(p => 
      p.id === permiso.id ? { ...p, asignado: !p.asignado } : p
    );
    setPermisos(updated);

    // Auto-save
    setSaving(true);
    try {
      const assignedIds = updated.filter(p => p.asignado).map(p => p.id);
      await authFetch(`/api/roles/${selectedRole.id}/permisos`, {
        method: 'PUT',
        body: JSON.stringify({ permiso_ids: assignedIds }),
      });
      fetchRoles(); // Refresh counts
    } catch (err) {
      // Revert on error
      setPermisos(permisos);
      console.error(err);
    } finally {
      setSaving(false);
    }
  };

  const toggleModuloRow = async (modulo: string) => {
    if (!selectedRole || selectedRole.es_sistema) return;

    const moduloPermisos = permisos.filter(p => p.modulo === modulo);
    const allAssigned = moduloPermisos.every(p => p.asignado);
    
    const updated = permisos.map(p => 
      p.modulo === modulo ? { ...p, asignado: !allAssigned } : p
    );
    setPermisos(updated);

    setSaving(true);
    try {
      const assignedIds = updated.filter(p => p.asignado).map(p => p.id);
      await authFetch(`/api/roles/${selectedRole.id}/permisos`, {
        method: 'PUT',
        body: JSON.stringify({ permiso_ids: assignedIds }),
      });
      fetchRoles();
    } catch (err) {
      setPermisos(permisos);
    } finally {
      setSaving(false);
    }
  };

  const handleCreateRole = async () => {
    if (!formNombre.trim()) return;
    setError('');
    try {
      const res = await authFetch(`/api/roles`, {
        method: 'POST',
        body: JSON.stringify({ nombre: formNombre, descripcion: formDescripcion }),
      });
      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error);
      }
      setShowCreateModal(false);
      setFormNombre('');
      setFormDescripcion('');
      fetchRoles();
    } catch (err: any) {
      setError(err.message);
    }
  };

  const handleEditRole = async () => {
    if (!selectedRole || !formNombre.trim()) return;
    setError('');
    try {
      const res = await authFetch(`/api/roles/${selectedRole.id}`, {
        method: 'PUT',
        body: JSON.stringify({ nombre: formNombre, descripcion: formDescripcion }),
      });
      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error);
      }
      setShowEditModal(false);
      fetchRoles();
    } catch (err: any) {
      setError(err.message);
    }
  };

  const handleDeleteRole = async (role: Role) => {
    if (role.es_sistema) return;
    const confirmed = await confirm({
      title: `Eliminar el rol "${role.nombre}"`,
      description: 'Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar rol',
      destructive: true,
    });
    if (!confirmed) return;
    try {
      const res = await authFetch(`/api/roles/${role.id}`, { method: 'DELETE' });
      if (!res.ok) {
        const data = await res.json();
        notify(data.error, 'error');
        return;
      }
      if (selectedRole?.id === role.id) {
        setSelectedRole(null);
        setPermisos([]);
      }
      fetchRoles();
    } catch (err: any) {
      notify(err.message, 'error');
    }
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
          <div className="w-10 h-10 bg-purple-100 rounded-xl flex items-center justify-center">
            <Shield className="w-5 h-5 text-purple-600" />
          </div>
          <div>
            <h1 className="text-2xl font-bold text-gray-800">Roles y Permisos</h1>
            <p className="text-sm text-gray-500">Los roles y permisos se administran por empresa.</p>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-12 gap-6">
        {/* Left Panel: Role List */}
        <div className="col-span-4">
          <div className="bg-white rounded-xl border border-gray-200 shadow-sm">
            <div className="px-4 py-3 border-b border-gray-100 flex items-center justify-between">
              <h3 className="font-semibold text-gray-700 text-sm">Roles de la empresa activa</h3>
              {hasPermiso('roles', 'crear') && (
                <button onClick={() => { setFormNombre(''); setFormDescripcion(''); setError(''); setShowCreateModal(true); }} className="p-1.5 text-indigo-600 hover:bg-indigo-50 rounded-lg transition-colors" title="Crear rol">
                  <Plus className="w-4 h-4" />
                </button>
              )}
            </div>
            <div className="divide-y divide-gray-50">
              {roles.map(role => (
                <div
                  key={role.id}
                  onClick={() => loadPermisos(role)}
                  className={`px-4 py-3 cursor-pointer transition-all ${
                    selectedRole?.id === role.id 
                      ? 'bg-indigo-50 border-l-3 border-l-indigo-500' 
                      : 'hover:bg-gray-50'
                  }`}
                >
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      {role.es_sistema ? (
                        <Lock className="w-3.5 h-3.5 text-amber-500" />
                      ) : (
                        <Shield className="w-3.5 h-3.5 text-indigo-400" />
                      )}
                      <span className={`font-medium text-sm ${selectedRole?.id === role.id ? 'text-indigo-700' : 'text-gray-700'}`}>
                        {role.nombre}
                      </span>
                    </div>
                    {!role.es_sistema && hasPermiso('roles', 'eliminar') && (
                      <button onClick={(e) => { e.stopPropagation(); handleDeleteRole(role); }} className="p-1 text-gray-300 hover:text-red-500 rounded transition-colors">
                        <Trash2 className="w-3.5 h-3.5" />
                      </button>
                    )}
                  </div>
                  <p className="text-xs text-gray-400 mt-0.5 ml-5.5">{role.descripcion || 'Sin descripción'}</p>
                  <div className="flex gap-3 mt-1.5 ml-5.5">
                    <span className="text-xs text-gray-400 flex items-center gap-1">
                      <Check className="w-3 h-3" /> {role.total_permisos} permisos
                    </span>
                    <span className="text-xs text-gray-400 flex items-center gap-1">
                      <Users className="w-3 h-3" /> {role.total_usuarios} usuarios
                    </span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Right Panel: Permission Matrix */}
        <div className="col-span-8">
          {selectedRole ? (
            <div className="bg-white rounded-xl border border-gray-200 shadow-sm">
              <div className="px-5 py-4 border-b border-gray-100 flex items-center justify-between">
                <div>
                  <div className="flex items-center gap-2">
                    <h3 className="font-semibold text-gray-800">Permisos de: {selectedRole.nombre}</h3>
                    {selectedRole.es_sistema && (
                      <span className="px-2 py-0.5 bg-amber-100 text-amber-600 text-xs rounded-md font-medium">Sistema</span>
                    )}
                    {saving && (
                      <span className="px-2 py-0.5 bg-blue-50 text-blue-500 text-xs rounded-md font-medium animate-pulse">Guardando...</span>
                    )}
                  </div>
                  <p className="text-xs text-gray-400 mt-0.5">{selectedRole.descripcion || 'Sin descripción'}</p>
                </div>
                {!selectedRole.es_sistema && hasPermiso('roles', 'editar') && (
                  <button onClick={() => { setFormNombre(selectedRole.nombre); setFormDescripcion(selectedRole.descripcion || ''); setError(''); setShowEditModal(true); }} className="p-1.5 text-gray-400 hover:text-indigo-600 hover:bg-indigo-50 rounded-lg transition-colors">
                    <Edit2 className="w-4 h-4" />
                  </button>
                )}
              </div>

              {loadingPermisos ? (
                <div className="flex items-center justify-center py-16">
                  <div className="w-6 h-6 border-3 border-indigo-400 border-t-transparent rounded-full animate-spin" />
                </div>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full">
                    <thead>
                      <tr className="bg-gray-50/80">
                        <th className="text-left px-5 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider w-48">Módulo</th>
                        {allAcciones.map(accion => (
                          <th key={accion} className="text-center px-3 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider w-24">
                            {ACCION_LABELS[accion]}
                          </th>
                        ))}
                        <th className="text-center px-3 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider w-20">Todos</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-gray-50">
                      {modulos.map(modulo => {
                        const moduloPermisos = permisosByModulo[modulo] || {};
                        const availablePermisos = Object.values(moduloPermisos) as Permiso[];
                        const allAssigned = availablePermisos.length > 0 && availablePermisos.every(p => p.asignado);
                        const someAssigned = availablePermisos.some(p => p.asignado);

                        return (
                          <tr key={modulo} className="hover:bg-gray-50/50 transition-colors">
                            <td className="px-5 py-3">
                              <span className="font-medium text-sm text-gray-700">{MODULO_LABELS[modulo]}</span>
                            </td>
                            {allAcciones.map(accion => {
                              const permiso = moduloPermisos[accion];
                              if (!permiso) {
                                return (
                                  <td key={accion} className="text-center px-3 py-3">
                                    <span className="text-gray-200">—</span>
                                  </td>
                                );
                              }
                              return (
                                <td key={accion} className="text-center px-3 py-3">
                                  <button
                                    onClick={() => togglePermiso(permiso)}
                                    disabled={selectedRole.es_sistema || !hasPermiso('roles', 'editar')}
                                    className={`w-8 h-8 rounded-lg border-2 flex items-center justify-center transition-all ${
                                      permiso.asignado
                                        ? 'bg-indigo-500 border-indigo-500 text-white shadow-sm shadow-indigo-200'
                                        : 'border-gray-200 text-transparent hover:border-gray-300'
                                    } ${(selectedRole.es_sistema || !hasPermiso('roles', 'editar')) ? 'cursor-not-allowed opacity-60' : 'cursor-pointer'}`}
                                  >
                                    <Check className="w-4 h-4" />
                                  </button>
                                </td>
                              );
                            })}
                            <td className="text-center px-3 py-3">
                              <button
                                onClick={() => toggleModuloRow(modulo)}
                                disabled={selectedRole.es_sistema || !hasPermiso('roles', 'editar') || availablePermisos.length === 0}
                                className={`w-8 h-8 rounded-lg border-2 flex items-center justify-center transition-all ${
                                  allAssigned
                                    ? 'bg-green-500 border-green-500 text-white shadow-sm shadow-green-200'
                                    : someAssigned
                                      ? 'bg-indigo-200 border-indigo-300 text-indigo-600'
                                      : 'border-gray-200 text-transparent hover:border-gray-300'
                                } ${(selectedRole.es_sistema || !hasPermiso('roles', 'editar')) ? 'cursor-not-allowed opacity-60' : 'cursor-pointer'}`}
                                title="Seleccionar/deseleccionar todos"
                              >
                                <Check className="w-4 h-4" />
                              </button>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          ) : (
            <div className="bg-white rounded-xl border border-gray-200 shadow-sm flex items-center justify-center py-24">
              <div className="text-center">
                <Shield className="w-12 h-12 text-gray-200 mx-auto mb-3" />
                <p className="text-gray-400">Seleccione un rol para ver sus permisos</p>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Create/Edit Role Modal */}
      <Dialog open={showCreateModal || showEditModal} onOpenChange={(open) => {
        if (!open) {
          setShowCreateModal(false);
          setShowEditModal(false);
        }
      }}>
          <DialogContent className="max-w-md">
            <DialogHeader>
              <DialogTitle>{showEditModal ? 'Editar Rol' : 'Nuevo Rol'}</DialogTitle>
              <DialogDescription className="sr-only">Formulario para crear o editar un rol.</DialogDescription>
            </DialogHeader>
            <div className="space-y-4">
              {error && <div className="bg-red-50 text-red-600 text-sm px-4 py-2.5 rounded-xl">{error}</div>}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Nombre del Rol</label>
                <input value={formNombre} onChange={e => setFormNombre(e.target.value)} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400 uppercase" placeholder="Ej: SUPERVISOR" />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Descripción</label>
                <textarea value={formDescripcion} onChange={e => setFormDescripcion(e.target.value)} className="w-full border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500/30 focus:border-indigo-400 resize-none" rows={2} placeholder="Descripción del rol..." />
              </div>
            </div>
            <DialogFooter className="border-t border-gray-100 bg-gray-50/70 px-6 py-4">
              <button type="button" onClick={() => { setShowCreateModal(false); setShowEditModal(false); }} className="inline-flex min-h-10 items-center justify-center rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 transition-colors hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2">Cancelar</button>
              <button type="button" onClick={showEditModal ? handleEditRole : handleCreateRole} disabled={!formNombre.trim()} className="inline-flex min-h-10 items-center justify-center rounded-md bg-indigo-600 px-4 text-sm font-medium text-white transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:opacity-50">
                {showEditModal ? 'Actualizar' : 'Crear Rol'}
              </button>
            </DialogFooter>
          </DialogContent>
      </Dialog>
      {confirmDialog}
    </div>
  );
}

