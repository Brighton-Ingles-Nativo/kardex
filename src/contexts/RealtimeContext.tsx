import React, { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from 'react';
import { io } from 'socket.io-client';
import { useAuth } from './AuthContext';
import { useNotice } from './NoticeContext';

export type RealtimeResource = 'productos' | 'movimientos' | 'alertas-stock';
export type StockAlert = {
  id: string; empresaId: number; productoId: number; codigo: string; nombre: string;
  titulo: string; mensaje: string; probabilidad: number; horizonteDias: number;
};
type Listener = () => void;
type RealtimeContextValue = { subscribe: (resource: RealtimeResource, listener: Listener) => () => void; alerts: StockAlert[] };

const RealtimeContext = createContext<RealtimeContextValue | null>(null);

export function RealtimeProvider({ children }: { children: React.ReactNode }) {
  const { usuario } = useAuth();
  const { notify } = useNotice();
  const [alerts, setAlerts] = useState<StockAlert[]>([]);
  const empresaId = usuario?.empresaActivaId ?? null;
  const listeners = useRef(new Map<RealtimeResource, Set<Listener>>());
  const connectedOnce = useRef(false);
  const resources = useMemo<RealtimeResource[]>(() => {
    if (!usuario) return [];
    const isSuperAdmin = usuario.roles.some((role) => role.nombre === 'SUPER_ADMIN');
    const canReadDashboard = isSuperAdmin || usuario.permisos.includes('dashboard:ver');
    return [
      ...(isSuperAdmin || canReadDashboard || usuario.permisos.includes('productos:ver') ? ['productos' as const] : []),
      ...(isSuperAdmin || canReadDashboard || usuario.permisos.includes('movimientos:ver') ? ['movimientos' as const] : []),
      ...(isSuperAdmin || usuario.permisos.includes('productos:ver') ? ['alertas-stock' as const] : []),
    ];
  }, [usuario]);

  const dispatch = useCallback((resource: RealtimeResource) => {
    listeners.current.get(resource)?.forEach((listener) => listener());
  }, []);

  const subscribe = useCallback((resource: RealtimeResource, listener: Listener) => {
    const resourceListeners = listeners.current.get(resource) ?? new Set<Listener>();
    resourceListeners.add(listener);
    listeners.current.set(resource, resourceListeners);
    return () => {
      resourceListeners.delete(listener);
      if (resourceListeners.size === 0) listeners.current.delete(resource);
    };
  }, []);

  const value = useMemo(() => ({ subscribe, alerts }), [subscribe, alerts]);

  useEffect(() => {
    setAlerts([]);
    if (!usuario || !empresaId || resources.length === 0) return;
    const socket = io({
      path: '/socket.io',
      transports: ['websocket'],
      withCredentials: true,
      auth: { empresaId },
      reconnection: true,
    });
    socket.on('data:changed', (event: { empresaId?: number; resource?: RealtimeResource }) => {
      if (event.empresaId !== empresaId || (event.resource !== 'productos' && event.resource !== 'movimientos')) return;
      dispatch(event.resource);
    });
    socket.on('stock:alerts', (event: { empresaId: number; alerts: StockAlert[] }) => {
      if (event.empresaId !== empresaId || !Array.isArray(event.alerts)) return;
      setAlerts(event.alerts);
      const key = `kardex-stock-alerts:${usuario.id}:${empresaId}`;
      let seen: string[] = [];
      try {
        const stored = JSON.parse(localStorage.getItem(key) ?? '[]');
        if (Array.isArray(stored)) seen = stored.filter((id): id is string => typeof id === 'string');
      } catch { /* Keep alerts usable if local storage is unavailable. */ }
      const fresh = event.alerts.filter((alert) => !seen.includes(alert.id));
      if (fresh.length === 1) notify(fresh[0].mensaje, 'info');
      else if (fresh.length > 1) notify(`${fresh.length} productos requieren revisar su reposición. Consulta la campana de notificaciones.`, 'info');
      try { localStorage.setItem(key, JSON.stringify(event.alerts.map((alert) => alert.id))); } catch { /* The visible list still works. */ }
      dispatch('alertas-stock');
    });
    socket.on('connect', () => {
      socket.emit('realtime:subscribe', resources, (response: { ok?: boolean; resources?: RealtimeResource[] }) => {
        if (!response?.ok) {
          socket.disconnect();
          return;
        }
        if (connectedOnce.current) response.resources?.forEach(dispatch);
        connectedOnce.current = true;
      });
    });
    return () => { socket.disconnect(); };
  }, [dispatch, empresaId, notify, resources, usuario?.id]);

  return <RealtimeContext.Provider value={value}>{children}</RealtimeContext.Provider>;
}

export function useRealtimeRevision(resource: RealtimeResource): number {
  const { subscribe } = useRealtime();
  const [revision, setRevision] = useState(0);
  useEffect(() => subscribe(resource, () => setRevision((current) => current + 1)), [subscribe, resource]);
  return revision;
}

export function useRealtime() {
  const context = useContext(RealtimeContext);
  if (!context) throw new Error('useRealtime debe usarse dentro de RealtimeProvider.');
  return context;
}
