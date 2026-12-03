import React, { createContext, useContext, useState, useEffect, useCallback, useRef } from 'react';

interface Role {
  id: number;
  nombre: string;
  descripcion?: string;
}

interface EmpresaAccess {
  id: number;
  codigo: string;
  nombre: string;
  roles: Role[];
  permisos: string[];
}

interface Usuario {
  id: number;
  nombre: string;
  email: string;
  roles: Role[];
  permisos: string[];
  activo: boolean;
  creado_en?: string;
  ultimo_login?: string;
  empresas: EmpresaAccess[];
  empresaActivaId: number | null;
}

interface AuthContextValue {
  usuario: Usuario | null;
  isLoading: boolean;
  isAuthenticated: boolean;
  sessionError: string;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
  hasPermiso: (modulo: string, accion: string) => boolean;
  cambiarEmpresa: (empresaId: number) => void;
  refreshUserData: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);
const LEGACY_TOKEN_KEYS = ['accessToken', 'refreshToken'];
const ACTIVE_COMPANY_KEY = 'kardex_empresa_activa';
let browserCsrfToken: string | null = null;
let sessionVersion = 0;
let activeEmpresaId: number | null = readStoredEmpresaId();

function readStoredEmpresaId(): number | null {
  if (typeof window === 'undefined') return null;
  try {
    const raw = localStorage.getItem(ACTIVE_COMPANY_KEY);
    const value = raw ? Number(raw) : NaN;
    return Number.isSafeInteger(value) && value > 0 ? value : null;
  } catch { return null; }
}

function setActiveEmpresaId(empresaId: number | null): void {
  activeEmpresaId = empresaId;
  if (typeof window === 'undefined') return;
  try {
    if (empresaId) localStorage.setItem(ACTIVE_COMPANY_KEY, String(empresaId));
    else localStorage.removeItem(ACTIVE_COMPANY_KEY);
  } catch { /* The active company remains available in memory. */ }
}

function forActiveCompany(usuario: Usuario, empresaId: number): Usuario {
  const empresa = usuario.empresas.find((item) => item.id === empresaId);
  if (!empresa) return usuario;
  return { ...usuario, empresaActivaId: empresa.id, roles: empresa.roles, permisos: empresa.permisos };
}

function removeLegacyTokens(): void {
  try { LEGACY_TOKEN_KEYS.forEach((key) => localStorage.removeItem(key)); } catch { /* Cookie authentication does not require local storage. */ }
}

function isMutation(method: string): boolean {
  return !['GET', 'HEAD', 'OPTIONS'].includes(method.toUpperCase());
}

function isSessionRejection(status: number, data: { code?: string; error?: string } | null): boolean {
  return status === 401 && (['SESSION_REQUIRED', 'SESSION_INVALID', 'SESSION_EXPIRED', 'ACCOUNT_DISABLED'].includes(data?.code ?? '')
    || ['Sesión requerida', 'Sesión inválida', 'Sesión expirada', 'Sesión expirada o cuenta desactivada'].includes(data?.error ?? ''));
}

function expireSession(version: number) {
  if (version !== sessionVersion) return;
  sessionVersion++;
  browserCsrfToken = null;
  window.dispatchEvent(new Event('auth:expired'));
}

async function fetchCsrf(version: number): Promise<Response> {
  const response = await fetch('/api/auth/csrf', { credentials: 'include' });
  const data = await response.clone().json().catch(() => null);
  if (version === sessionVersion) {
    if (response.ok) browserCsrfToken = data?.csrfToken ?? null;
    else if (isSessionRejection(response.status, data)) expireSession(version);
  }
  return response;
}

/** Sends browser requests with the HttpOnly session cookie and CSRF header. */
export async function authFetch(url: string, options: RequestInit = {}): Promise<Response> {
  const version = sessionVersion;
  const headers = new Headers(options.headers);
  const method = options.method || 'GET';
  const hasFormDataBody = typeof FormData !== 'undefined' && options.body instanceof FormData;

  if (options.body && !hasFormDataBody && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }
  if (url.startsWith('/api/') && activeEmpresaId && !headers.has('X-Empresa-Id')) {
    headers.set('X-Empresa-Id', String(activeEmpresaId));
  }

  if (isMutation(method)) {
    if (!browserCsrfToken && url.startsWith('/api/')) {
      const csrfResponse = await fetchCsrf(version);
      if (!csrfResponse.ok) return csrfResponse;
    }
    if (browserCsrfToken) headers.set('X-CSRF-Token', browserCsrfToken);
  }
  if (version !== sessionVersion) throw new Error('La sesión cambió. Vuelve a realizar la operación.');

  let response = await fetch(url, { ...options, method, headers, credentials: 'include' });
  // A missing/stale CSRF token rejects the request before its handler runs, so it is safe to retry once.
  if (response.status === 403 && isMutation(method) && version === sessionVersion) {
    const data = await response.clone().json().catch(() => null);
    if (data?.code === 'CSRF_INVALID') {
      const csrfResponse = await fetchCsrf(version);
      if (csrfResponse.ok && version === sessionVersion && browserCsrfToken) {
        headers.set('X-CSRF-Token', browserCsrfToken);
        response = await fetch(url, { ...options, method, headers, credentials: 'include' });
      }
    }
  }
  if (response.status === 401 && url.startsWith('/api/')) {
    const data = await response.clone().json().catch(() => null);
    if (isSessionRejection(response.status, data)) expireSession(version);
  }
  if (response.status === 403 && url.startsWith('/api/')) {
    const body = await response.clone().json().catch(() => null);
    if (body?.code === 'EMPRESA_FORBIDDEN') {
      window.dispatchEvent(new Event('empresa:access-revoked'));
    }
  }
  return response;
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [usuario, setUsuario] = useState<Usuario | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [sessionError, setSessionError] = useState('');
  const restoreSequence = useRef(0);

  const loadUser = useCallback(async () => {
    const sequence = ++restoreSequence.current;
    const version = sessionVersion;
    removeLegacyTokens();
    try {
      const res = await fetch('/api/auth/me', {
        credentials: 'include',
        headers: activeEmpresaId ? { 'X-Empresa-Id': String(activeEmpresaId) } : {},
      });
      const data = await res.json().catch(() => null);
      if (sequence !== restoreSequence.current || version !== sessionVersion) return;
      if (res.ok) {
        if (!data?.id || !Array.isArray(data.empresas)) throw new Error('No se pudo recuperar la sesión.');
        const serverEmpresaActivaId = data.empresaActivaId ?? data.empresa_activa_id ?? null;
        const selectedEmpresaId = data.empresas?.some((empresa: EmpresaAccess) => empresa.id === activeEmpresaId)
          ? activeEmpresaId
          : serverEmpresaActivaId;
        setActiveEmpresaId(selectedEmpresaId ?? null);
        const normalizedUser = { ...data, empresaActivaId: selectedEmpresaId };
        setUsuario(selectedEmpresaId ? forActiveCompany(normalizedUser, selectedEmpresaId) : normalizedUser);
        setSessionError('');
        // CSRF recovery can be retried by authFetch; a temporary failure must not discard the user.
        await fetchCsrf(version).catch(() => {});
      } else if (isSessionRejection(res.status, data) || data?.code === 'NO_EMPRESA_ACCESS') {
        sessionVersion++;
        browserCsrfToken = null;
        setActiveEmpresaId(null);
        setUsuario(null);
        setSessionError('');
      } else {
        throw new Error('No se pudo comprobar la sesión. Revisa la conexión e inténtalo nuevamente.');
      }
    } catch {
      if (sequence === restoreSequence.current && version === sessionVersion) {
        setSessionError('No se pudo comprobar la sesión. Revisa la conexión e inténtalo nuevamente.');
      }
    } finally {
      if (sequence === restoreSequence.current) setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadUser();
  }, [loadUser]);

  useEffect(() => {
    const handleExpiredSession = () => {
      browserCsrfToken = null;
      setUsuario(null);
      setSessionError('');
    };
    window.addEventListener('auth:expired', handleExpiredSession);
    return () => window.removeEventListener('auth:expired', handleExpiredSession);
  }, []);

  useEffect(() => {
    const handleCompanyAccessRevoked = () => { void loadUser(); };
    window.addEventListener('empresa:access-revoked', handleCompanyAccessRevoked);
    return () => window.removeEventListener('empresa:access-revoked', handleCompanyAccessRevoked);
  }, [loadUser]);

  useEffect(() => {
    const retryConnection = () => { if (sessionError) void loadUser(); };
    const restoreOnReturn = () => { if (document.visibilityState === 'visible') void loadUser(); };
    window.addEventListener('online', retryConnection);
    document.addEventListener('visibilitychange', restoreOnReturn);
    return () => {
      window.removeEventListener('online', retryConnection);
      document.removeEventListener('visibilitychange', restoreOnReturn);
    };
  }, [loadUser, sessionError]);

  const login = async (email: string, password: string) => {
    const res = await fetch('/api/auth/login', {
      method: 'POST',
      credentials: 'include',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    });

    if (!res.ok) {
      const data = await res.json();
      throw new Error(data.error || 'Error al iniciar sesión');
    }

    const data = await res.json();
    sessionVersion++;
    restoreSequence.current++;
    setSessionError('');
    setIsLoading(false);
    removeLegacyTokens();
    browserCsrfToken = data.csrfToken || null;
    const savedId = readStoredEmpresaId();
    const selectedEmpresaId = data.usuario.empresas?.some((empresa: EmpresaAccess) => empresa.id === savedId)
      ? savedId
      : data.usuario.empresaActivaId;
    setActiveEmpresaId(selectedEmpresaId ?? null);
    setUsuario(selectedEmpresaId ? forActiveCompany(data.usuario, selectedEmpresaId) : data.usuario);
  };

  const logout = useCallback(async () => {
    sessionVersion++;
    restoreSequence.current++;
    try {
      await fetch('/api/auth/logout', {
        method: 'POST',
        credentials: 'include',
        headers: browserCsrfToken ? { 'X-CSRF-Token': browserCsrfToken } : {},
      });
    } catch {
      // Clear local UI state even if the server cannot be reached.
    }
    removeLegacyTokens();
    browserCsrfToken = null;
    setActiveEmpresaId(null);
    setUsuario(null);
    setSessionError('');
  }, []);

  const hasPermiso = (modulo: string, accion: string): boolean => {
    if (!usuario) return false;
    if (usuario.roles.some((role) => role.nombre === 'SUPER_ADMIN')) return true;
    return usuario.permisos.includes(`${modulo}:${accion}`);
  };

  const cambiarEmpresa = (empresaId: number) => {
    if (!usuario?.empresas.some((empresa) => empresa.id === empresaId)) {
      throw new Error('No tiene acceso a la empresa seleccionada');
    }
    setActiveEmpresaId(empresaId);
    setUsuario(forActiveCompany(usuario, empresaId));
    window.dispatchEvent(new Event('empresa:changed'));
  };

  const refreshUserData = async () => {
    await loadUser();
  };

  return (
    <AuthContext.Provider value={{
      usuario,
      isLoading,
      isAuthenticated: !!usuario,
      sessionError,
      login,
      logout,
      hasPermiso,
      cambiarEmpresa,
      refreshUserData,
    }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth debe usarse dentro de un AuthProvider');
  }
  return context;
}
