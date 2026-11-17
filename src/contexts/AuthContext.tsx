import React, { createContext, useContext, useState, useEffect, useCallback } from 'react';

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
let activeEmpresaId: number | null = readStoredEmpresaId();

function readStoredEmpresaId(): number | null {
  if (typeof window === 'undefined') return null;
  const raw = localStorage.getItem(ACTIVE_COMPANY_KEY);
  const value = raw ? Number(raw) : NaN;
  return Number.isSafeInteger(value) && value > 0 ? value : null;
}

function setActiveEmpresaId(empresaId: number | null): void {
  activeEmpresaId = empresaId;
  if (typeof window === 'undefined') return;
  if (empresaId) localStorage.setItem(ACTIVE_COMPANY_KEY, String(empresaId));
  else localStorage.removeItem(ACTIVE_COMPANY_KEY);
}

function forActiveCompany(usuario: Usuario, empresaId: number): Usuario {
  const empresa = usuario.empresas.find((item) => item.id === empresaId);
  if (!empresa) return usuario;
  return { ...usuario, empresaActivaId: empresa.id, roles: empresa.roles, permisos: empresa.permisos };
}

function removeLegacyTokens(): void {
  LEGACY_TOKEN_KEYS.forEach((key) => localStorage.removeItem(key));
}

function isMutation(method: string): boolean {
  return !['GET', 'HEAD', 'OPTIONS'].includes(method.toUpperCase());
}

/** Sends browser requests with the HttpOnly session cookie and CSRF header. */
export async function authFetch(url: string, options: RequestInit = {}): Promise<Response> {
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
    if (browserCsrfToken) headers.set('X-CSRF-Token', browserCsrfToken);
  }

  const response = await fetch(url, { ...options, method, headers, credentials: 'include' });
  if (response.status === 401 && url.startsWith('/api/')) {
    browserCsrfToken = null;
    window.dispatchEvent(new Event('auth:expired'));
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

  const loadUser = useCallback(async () => {
    removeLegacyTokens();
    try {
      const res = await authFetch('/api/auth/me');
      if (res.ok) {
        const data = await res.json();
        const serverEmpresaActivaId = data.empresaActivaId ?? data.empresa_activa_id ?? null;
        const selectedEmpresaId = data.empresas?.some((empresa: EmpresaAccess) => empresa.id === activeEmpresaId)
          ? activeEmpresaId
          : serverEmpresaActivaId;
        setActiveEmpresaId(selectedEmpresaId ?? null);
        const normalizedUser = { ...data, empresaActivaId: selectedEmpresaId };
        setUsuario(selectedEmpresaId ? forActiveCompany(normalizedUser, selectedEmpresaId) : normalizedUser);
        const csrfRes = await fetch('/api/auth/csrf', { credentials: 'include' });
        if (csrfRes.ok) {
          const csrfData = await csrfRes.json();
          browserCsrfToken = csrfData.csrfToken;
        }
      } else {
        browserCsrfToken = null;
        setActiveEmpresaId(null);
        setUsuario(null);
      }
    } catch {
      browserCsrfToken = null;
      setActiveEmpresaId(null);
      setUsuario(null);
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadUser();
  }, [loadUser]);

  useEffect(() => {
    const handleExpiredSession = () => {
      browserCsrfToken = null;
      setUsuario(null);
    };
    window.addEventListener('auth:expired', handleExpiredSession);
    return () => window.removeEventListener('auth:expired', handleExpiredSession);
  }, []);

  useEffect(() => {
    const handleCompanyAccessRevoked = () => { void loadUser(); };
    window.addEventListener('empresa:access-revoked', handleCompanyAccessRevoked);
    return () => window.removeEventListener('empresa:access-revoked', handleCompanyAccessRevoked);
  }, [loadUser]);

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
