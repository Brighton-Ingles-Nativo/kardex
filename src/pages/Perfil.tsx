import React, { useEffect, useState } from 'react';
import { CalendarDays, KeyRound, Mail, Save, ShieldCheck, UserRound } from 'lucide-react';
import { authFetch, useAuth } from '../contexts/AuthContext';

function isValidEmail(value: string): boolean {
  return /^[^\s@]+@[^\s@]+$/.test(value);
}

async function getApiError(response: Response, fallback: string): Promise<string> {
  const data = await response.json().catch(() => null);
  return data?.error || fallback;
}

export default function PerfilPage() {
  const { usuario, refreshUserData } = useAuth();
  const [nombre, setNombre] = useState(usuario?.nombre ?? '');
  const [email, setEmail] = useState(usuario?.email ?? '');
  const [savingProfile, setSavingProfile] = useState(false);
  const [profileError, setProfileError] = useState('');
  const [profileSuccess, setProfileSuccess] = useState('');
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [savingPassword, setSavingPassword] = useState(false);
  const [passwordError, setPasswordError] = useState('');
  const [passwordSuccess, setPasswordSuccess] = useState('');

  useEffect(() => {
    setNombre(usuario?.nombre ?? '');
    setEmail(usuario?.email ?? '');
  }, [usuario?.nombre, usuario?.email]);

  const saveProfile = async (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setProfileError('');
    setProfileSuccess('');

    const normalizedName = nombre.trim();
    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedName || !normalizedEmail) {
      setProfileError('El nombre y el correo electrónico son requeridos.');
      return;
    }
    if (!isValidEmail(normalizedEmail)) {
      setProfileError('Ingresa un correo electrónico válido.');
      return;
    }

    setSavingProfile(true);
    try {
      const response = await authFetch('/api/auth/me', {
        method: 'PATCH',
        body: JSON.stringify({ nombre: normalizedName, email: normalizedEmail }),
      });
      if (!response.ok) throw new Error(await getApiError(response, 'No se pudo actualizar el perfil.'));
      await refreshUserData();
      setProfileSuccess('Tus datos se actualizaron correctamente.');
    } catch (error) {
      setProfileError(error instanceof Error ? error.message : 'No se pudo actualizar el perfil.');
    } finally {
      setSavingProfile(false);
    }
  };

  const changePassword = async (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setPasswordError('');
    setPasswordSuccess('');

    if (!currentPassword) {
      setPasswordError('Ingresa tu contraseña actual.');
      return;
    }
    if (newPassword.length < 6) {
      setPasswordError('La nueva contraseña debe tener al menos 6 caracteres.');
      return;
    }
    if (newPassword !== confirmPassword) {
      setPasswordError('La confirmación no coincide con la nueva contraseña.');
      return;
    }

    setSavingPassword(true);
    try {
      const response = await authFetch('/api/auth/me/password', {
        method: 'PUT',
        body: JSON.stringify({ currentPassword, newPassword }),
      });
      if (!response.ok) throw new Error(await getApiError(response, 'No se pudo actualizar la contraseña.'));
      setCurrentPassword('');
      setNewPassword('');
      setConfirmPassword('');
      setPasswordSuccess('Contraseña actualizada. Se cerraron las demás sesiones de tu cuenta.');
    } catch (error) {
      setPasswordError(error instanceof Error ? error.message : 'No se pudo actualizar la contraseña.');
    } finally {
      setSavingPassword(false);
    }
  };

  const initials = (usuario?.nombre ?? '')
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map(part => part.charAt(0).toUpperCase())
    .join('');

  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <header className="flex items-start gap-3">
        <span className="flex size-11 shrink-0 items-center justify-center rounded-xl bg-indigo-100 text-indigo-700">
          <UserRound className="size-5" aria-hidden="true" />
        </span>
        <div>
          <h1 className="text-2xl font-semibold text-gray-900">Mi perfil</h1>
          <p className="mt-1 text-sm text-gray-500">Administra los datos de tu cuenta de usuario.</p>
        </div>
      </header>

      <section className="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm">
        <div className="flex items-center gap-3 border-b border-gray-100 px-5 py-4 sm:px-6">
          <span className="flex size-10 shrink-0 items-center justify-center rounded-full bg-indigo-100 text-sm font-semibold text-indigo-700">
            {initials || <UserRound className="size-4" aria-hidden="true" />}
          </span>
          <div className="min-w-0">
            <h2 className="truncate font-semibold text-gray-900">{usuario?.nombre}</h2>
            <p className="truncate text-sm text-gray-500">{usuario?.email}</p>
          </div>
        </div>

        <form onSubmit={saveProfile} className="space-y-5 p-5 sm:p-6">
          <div className="grid gap-5 sm:grid-cols-2">
            <div>
              <label htmlFor="perfil-nombre" className="mb-1.5 block text-sm font-medium text-gray-700">Nombre</label>
              <input
                id="perfil-nombre"
                required
                autoComplete="name"
                value={nombre}
                onChange={event => setNombre(event.target.value)}
                className="w-full rounded-lg border border-gray-300 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
              />
            </div>
            <div>
              <label htmlFor="perfil-email" className="mb-1.5 block text-sm font-medium text-gray-700">Correo electrónico</label>
              <div className="relative">
                <Mail className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-gray-400" aria-hidden="true" />
                <input
                  id="perfil-email"
                  required
                  type="email"
                  autoComplete="email"
                  value={email}
                  onChange={event => setEmail(event.target.value)}
                  className="w-full rounded-lg border border-gray-300 bg-white py-2.5 pl-9 pr-3 text-sm text-gray-900 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                />
              </div>
            </div>
          </div>

          <p className="text-xs text-gray-500">El nombre y correo pertenecen a tu cuenta y se reflejan en todas las empresas a las que tienes acceso.</p>
          {profileError && <p role="alert" className="rounded-lg bg-red-50 px-3 py-2.5 text-sm text-red-700">{profileError}</p>}
          {profileSuccess && <p role="status" className="rounded-lg bg-green-50 px-3 py-2.5 text-sm text-green-700">{profileSuccess}</p>}

          <div className="flex justify-end border-t border-gray-100 pt-4">
            <button
              type="submit"
              disabled={savingProfile || !nombre.trim() || !isValidEmail(email.trim())}
              className="inline-flex min-h-10 items-center gap-2 rounded-lg bg-indigo-600 px-4 text-sm font-medium text-white transition hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50"
            >
              <Save className="size-4" aria-hidden="true" />
              {savingProfile ? 'Guardando…' : 'Guardar cambios'}
            </button>
          </div>
        </form>
      </section>

      <section className="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm">
        <div className="flex items-start gap-3 border-b border-gray-100 px-5 py-4 sm:px-6">
          <span className="flex size-9 shrink-0 items-center justify-center rounded-lg bg-amber-50 text-amber-700">
            <KeyRound className="size-4" aria-hidden="true" />
          </span>
          <div>
            <h2 className="font-semibold text-gray-900">Cambiar contraseña</h2>
            <p className="mt-0.5 text-sm text-gray-500">Confirma tu contraseña actual para establecer una nueva.</p>
          </div>
        </div>

        <form onSubmit={changePassword} className="space-y-4 p-5 sm:p-6">
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="sm:col-span-2">
              <label htmlFor="perfil-current-password" className="mb-1.5 block text-sm font-medium text-gray-700">Contraseña actual</label>
              <input
                id="perfil-current-password"
                required
                type="password"
                autoComplete="current-password"
                value={currentPassword}
                onChange={event => setCurrentPassword(event.target.value)}
                className="w-full rounded-lg border border-gray-300 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
              />
            </div>
            <div>
              <label htmlFor="perfil-new-password" className="mb-1.5 block text-sm font-medium text-gray-700">Nueva contraseña</label>
              <input
                id="perfil-new-password"
                required
                minLength={6}
                type="password"
                autoComplete="new-password"
                value={newPassword}
                onChange={event => setNewPassword(event.target.value)}
                className="w-full rounded-lg border border-gray-300 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
              />
            </div>
            <div>
              <label htmlFor="perfil-confirm-password" className="mb-1.5 block text-sm font-medium text-gray-700">Confirmar nueva contraseña</label>
              <input
                id="perfil-confirm-password"
                required
                minLength={6}
                type="password"
                autoComplete="new-password"
                value={confirmPassword}
                onChange={event => setConfirmPassword(event.target.value)}
                className="w-full rounded-lg border border-gray-300 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
              />
            </div>
          </div>

          <div className="flex items-start gap-2 rounded-lg bg-gray-50 px-3 py-2.5 text-xs leading-5 text-gray-600">
            <ShieldCheck className="mt-0.5 size-4 shrink-0 text-gray-500" aria-hidden="true" />
            <p>Al guardar, se cerrarán las demás sesiones de tu cuenta. Esta sesión permanecerá abierta.</p>
          </div>
          {passwordError && <p role="alert" className="rounded-lg bg-red-50 px-3 py-2.5 text-sm text-red-700">{passwordError}</p>}
          {passwordSuccess && <p role="status" className="rounded-lg bg-green-50 px-3 py-2.5 text-sm text-green-700">{passwordSuccess}</p>}

          <div className="flex justify-end border-t border-gray-100 pt-4">
            <button
              type="submit"
              disabled={savingPassword || !currentPassword || newPassword.length < 6 || confirmPassword !== newPassword}
              className="inline-flex min-h-10 items-center gap-2 rounded-lg border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 transition hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50"
            >
              <KeyRound className="size-4" aria-hidden="true" />
              {savingPassword ? 'Actualizando…' : 'Actualizar contraseña'}
            </button>
          </div>
        </form>
      </section>

      {(usuario?.creado_en || usuario?.ultimo_login) && (
        <div className="flex flex-wrap gap-x-5 gap-y-2 px-1 text-xs text-gray-500">
          {usuario.creado_en && (
            <span className="inline-flex items-center gap-1.5">
              <CalendarDays className="size-3.5" aria-hidden="true" />
              Cuenta creada {new Date(usuario.creado_en).toLocaleDateString('es-PE')}
            </span>
          )}
          {usuario.ultimo_login && <span>Último acceso {new Date(usuario.ultimo_login).toLocaleString('es-PE')}</span>}
        </div>
      )}
    </div>
  );
}
