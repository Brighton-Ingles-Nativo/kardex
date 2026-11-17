import React, { useEffect, useMemo, useState } from 'react';
import { Building2, Check, Plus, Save, ArrowRightLeft } from 'lucide-react';
import { Link } from 'react-router-dom';
import { authFetch, useAuth } from '@/contexts/AuthContext';

interface Empresa {
  id: number;
  codigo: string;
  nombre: string;
  activo: boolean;
}

export default function EmpresasPage() {
  const { usuario, cambiarEmpresa, refreshUserData, hasPermiso } = useAuth();
  const [empresas, setEmpresas] = useState<Empresa[]>([]);
  const [nombre, setNombre] = useState('');
  const [codigo, setCodigo] = useState('');
  const [nombreActual, setNombreActual] = useState('');
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  const currentCompany = useMemo(
    () => usuario?.empresas.find(({ id }) => id === usuario.empresaActivaId),
    [usuario?.empresas, usuario?.empresaActivaId],
  );

  const loadCompanies = async () => {
    try {
      const response = await authFetch('/api/empresas');
      if (!response.ok) throw new Error('No se pudieron cargar las empresas');
      const data = await response.json();
      setEmpresas(data);
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'Error al cargar empresas');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { void loadCompanies(); }, []);
  useEffect(() => { setNombreActual(currentCompany?.nombre ?? ''); }, [currentCompany?.id, currentCompany?.nombre]);

  const createCompany = async (event: React.FormEvent) => {
    event.preventDefault();
    setSaving(true);
    setError('');
    setNotice('');
    try {
      const response = await authFetch('/api/empresas', {
        method: 'POST',
        body: JSON.stringify({ nombre, codigo }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'No se pudo crear la empresa');
      setNombre('');
      setCodigo('');
      await refreshUserData();
      await loadCompanies();
      setNotice(`Se creó ${data.nombre}. Tu cuenta ya puede cambiar a esa empresa.`);
    } catch (createError) {
      setError(createError instanceof Error ? createError.message : 'Error al crear empresa');
    } finally {
      setSaving(false);
    }
  };

  const renameCompany = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!currentCompany) return;
    setSaving(true);
    setError('');
    setNotice('');
    try {
      const response = await authFetch(`/api/empresas/${currentCompany.id}`, {
        method: 'PUT',
        body: JSON.stringify({ nombre: nombreActual }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'No se pudo actualizar la empresa');
      await refreshUserData();
      await loadCompanies();
      setNotice('Nombre de empresa actualizado.');
    } catch (saveError) {
      setError(saveError instanceof Error ? saveError.message : 'Error al actualizar empresa');
    } finally {
      setSaving(false);
    }
  };

  if (loading) return <div className="py-20 text-center text-sm text-gray-500">Cargando empresas…</div>;

  return (
    <div className="mx-auto max-w-5xl space-y-8">
      <header className="flex items-center gap-3">
        <span className="flex size-11 items-center justify-center rounded-xl bg-indigo-100 text-indigo-700">
          <Building2 className="size-5" aria-hidden="true" />
        </span>
        <div>
          <h1 className="text-2xl font-semibold text-gray-900">Empresas</h1>
          <p className="text-sm text-gray-500">Una misma cuenta puede tener acceso a varias empresas.</p>
        </div>
      </header>

      {error && <div role="alert" className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">{error}</div>}
      {notice && <div role="status" className="rounded-lg border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">{notice}</div>}

      <section className="rounded-xl border border-gray-200 bg-white shadow-sm">
        <div className="border-b border-gray-100 px-5 py-4">
          <h2 className="font-semibold text-gray-900">Empresas con acceso para tu cuenta</h2>
          <p className="mt-1 text-sm text-gray-500">El selector del sidebar cambia el contexto sin cerrar tu sesión.</p>
        </div>
        <div className="divide-y divide-gray-100">
          {empresas.map((empresa) => {
            const active = empresa.id === usuario?.empresaActivaId;
            return (
              <div key={empresa.id} className="flex items-center justify-between gap-4 px-5 py-4">
                <div className="min-w-0">
                  <p className="truncate font-medium text-gray-900">{empresa.nombre}</p>
                  <p className="text-xs text-gray-500">{empresa.codigo}</p>
                </div>
                {active ? (
                  <span className="inline-flex items-center gap-1.5 rounded-full bg-emerald-50 px-3 py-1.5 text-xs font-medium text-emerald-700">
                    <Check className="size-3.5" aria-hidden="true" /> Activa
                  </span>
                ) : (
                  <button
                    type="button"
                    onClick={() => cambiarEmpresa(empresa.id)}
                    className="inline-flex items-center gap-2 rounded-lg border border-gray-200 px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50"
                  >
                    <ArrowRightLeft className="size-4" aria-hidden="true" /> Cambiar a esta empresa
                  </button>
                )}
              </div>
            );
          })}
          {empresas.length === 0 && <p className="px-5 py-6 text-sm text-gray-500">Tu usuario no tiene empresas asignadas.</p>}
        </div>
      </section>

      {currentCompany && hasPermiso('empresas', 'editar') && (
        <section className="rounded-xl border border-gray-200 bg-white p-5 shadow-sm">
          <h2 className="font-semibold text-gray-900">Editar empresa activa</h2>
          <form onSubmit={renameCompany} className="mt-4 flex flex-col gap-3 sm:flex-row">
            <input
              value={nombreActual}
              onChange={(event) => setNombreActual(event.target.value)}
              aria-label="Nombre de empresa activa"
              className="h-10 min-w-0 flex-1 rounded-lg border border-gray-300 px-3 text-sm outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-100"
            />
            <button disabled={saving} className="inline-flex h-10 items-center justify-center gap-2 rounded-lg bg-indigo-600 px-4 text-sm font-medium text-white hover:bg-indigo-700 disabled:opacity-50">
              <Save className="size-4" aria-hidden="true" /> Guardar nombre
            </button>
          </form>
        </section>
      )}

      {hasPermiso('empresas', 'crear') && (
        <section className="rounded-xl border border-gray-200 bg-white p-5 shadow-sm">
          <div className="flex items-start justify-between gap-3">
            <div>
              <h2 className="font-semibold text-gray-900">Agregar empresa</h2>
              <p className="mt-1 text-sm text-gray-500">La empresa nueva empezará sin productos, movimientos ni catálogos.</p>
            </div>
            <Plus className="mt-0.5 size-5 text-indigo-600" aria-hidden="true" />
          </div>
          <form onSubmit={createCompany} className="mt-4 grid gap-3 sm:grid-cols-[1fr_220px_auto]">
            <input
              value={nombre}
              onChange={(event) => setNombre(event.target.value)}
              placeholder="Nombre de empresa"
              aria-label="Nombre de empresa nueva"
              required
              className="h-10 rounded-lg border border-gray-300 px-3 text-sm outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-100"
            />
            <input
              value={codigo}
              onChange={(event) => setCodigo(event.target.value.toUpperCase().replace(/\s+/g, '_'))}
              placeholder="Código, por ejemplo NUEVA_EMPRESA"
              aria-label="Código de empresa nueva"
              required
              minLength={2}
              maxLength={40}
              className="h-10 rounded-lg border border-gray-300 px-3 text-sm outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-100"
            />
            <button disabled={saving} className="inline-flex h-10 items-center justify-center gap-2 rounded-lg bg-indigo-600 px-4 text-sm font-medium text-white hover:bg-indigo-700 disabled:opacity-50">
              <Plus className="size-4" aria-hidden="true" /> Crear
            </button>
          </form>
          <p className="mt-3 text-xs text-gray-500">
            Tu cuenta será administradora de la nueva empresa. Asigna a otras personas desde{' '}
            <Link to="/admin/usuarios" className="font-medium text-indigo-600 hover:underline">Usuarios</Link> después de cambiar a ella.
          </p>
        </section>
      )}
    </div>
  );
}
