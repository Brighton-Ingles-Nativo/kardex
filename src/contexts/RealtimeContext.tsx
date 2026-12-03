import React, { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from 'react';
import { io } from 'socket.io-client';
import { useAuth } from './AuthContext';

export type RealtimeResource = 'productos' | 'movimientos';
type Listener = () => void;
type RealtimeContextValue = { subscribe: (resource: RealtimeResource, listener: Listener) => () => void };

const RealtimeContext = createContext<RealtimeContextValue | null>(null);

export function RealtimeProvider({ children }: { children: React.ReactNode }) {
  const { usuario } = useAuth();
  const empresaId = usuario?.empresaActivaId ?? null;
  const listeners = useRef(new Map<RealtimeResource, Set<Listener>>());
  const connectedOnce = useRef(false);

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

  const value = useMemo(() => ({ subscribe }), [subscribe]);

  useEffect(() => {
    if (!usuario || !empresaId) return;
    const socket = io({
      path: '/socket.io',
      withCredentials: true,
      auth: { empresaId },
      reconnection: true,
    });
    socket.on('data:changed', (event: { empresaId?: number; resource?: RealtimeResource }) => {
      if (event.empresaId !== empresaId || (event.resource !== 'productos' && event.resource !== 'movimientos')) return;
      dispatch(event.resource);
    });
    socket.on('connect', () => {
      if (connectedOnce.current) {
        dispatch('productos');
        dispatch('movimientos');
      }
      connectedOnce.current = true;
    });
    return () => { socket.disconnect(); };
  }, [dispatch, empresaId, usuario?.id]);

  return <RealtimeContext.Provider value={value}>{children}</RealtimeContext.Provider>;
}

export function useRealtimeRevision(resource: RealtimeResource): number {
  const context = useContext(RealtimeContext);
  if (!context) throw new Error('useRealtimeRevision debe usarse dentro de RealtimeProvider.');
  const [revision, setRevision] = useState(0);
  useEffect(() => context.subscribe(resource, () => setRevision((current) => current + 1)), [context, resource]);
  return revision;
}
