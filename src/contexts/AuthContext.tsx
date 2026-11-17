import React, { createContext, useContext, useState, useEffect, useCallback } from 'react';

interface Role {
  id: number;
  nombre: string;
  descripcion?: string;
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
}

interface AuthContextValue {
  usuario: Usuario | null;
  isLoading: boolean;
  isAuthenticated: boolean;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
  hasPermiso: (modulo: string, accion: string) => boolean;
  refreshUserData: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);
const LEGACY_TOKEN_KEYS = ['accessToken', 'refreshToken'];
let browserCsrfToken: string | null = null;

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

  if (isMutation(method)) {
    if (browserCsrfToken) headers.set('X-CSRF-Token', browserCsrfToken);
  }

  const response = await fetch(url, { ...options, method, headers, credentials: 'include' });
  if (response.status === 401 && url.startsWith('/api/')) {
    browserCsrfToken = null;
    window.dispatchEvent(new Event('auth:expired'));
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
        setUsuario(data);
        const csrfRes = await fetch('/api/auth/csrf', { credentials: 'include' });
        if (csrfRes.ok) {
          const csrfData = await csrfRes.json();
          browserCsrfToken = csrfData.csrfToken;
        }
      } else {
        setUsuario(null);
      }
    } catch {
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
    setUsuario(data.usuario);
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
    setUsuario(null);
  }, []);

  const hasPermiso = (modulo: string, accion: string): boolean => {
    if (!usuario) return false;
    return usuario.permisos.includes(`${modulo}:${accion}`);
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
