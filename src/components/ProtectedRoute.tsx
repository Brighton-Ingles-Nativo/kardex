import React from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';
import SessionRecovery from './SessionRecovery';

interface ProtectedRouteProps {
  children: React.ReactNode;
  modulo?: string;
  accion?: string;
}

/**
 * Route guard component:
 * - If not authenticated → redirect to /login
 * - If modulo+accion specified and user lacks permission → show access denied
 * - Otherwise → render children
 */
export default function ProtectedRoute({ children, modulo, accion = 'ver' }: ProtectedRouteProps) {
  const { usuario, isLoading, hasPermiso, sessionError } = useAuth();

  if (isLoading) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-center">
          <div className="w-12 h-12 border-4 border-indigo-500 border-t-transparent rounded-full animate-spin mx-auto mb-4" />
          <p className="text-gray-600 text-sm">Cargando...</p>
        </div>
      </div>
    );
  }

  if (!usuario) {
    if (sessionError) return <SessionRecovery />;
    return <Navigate to="/login" replace />;
  }

  if (modulo && !hasPermiso(modulo, accion)) {
    return (
      <div className="flex flex-col items-center justify-center py-20">
        <div className="bg-white rounded-2xl shadow-lg p-10 text-center max-w-md">
          <div className="w-16 h-16 bg-red-100 rounded-full flex items-center justify-center mx-auto mb-4">
            <svg className="w-8 h-8 text-red-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 15v2m0 0v2m0-2h2m-2 0H10m-4.93 2.93a10 10 0 1114.86-14.86" />
            </svg>
          </div>
          <h2 className="text-xl font-bold text-gray-800 mb-2">Acceso Denegado</h2>
          <p className="text-gray-500 text-sm">No tiene permisos para acceder a esta sección.</p>
          <p className="text-gray-400 text-xs mt-2">Permiso requerido: <code className="bg-gray-100 px-2 py-0.5 rounded">{modulo}:{accion}</code></p>
        </div>
      </div>
    );
  }

  return <>{children}</>;
}
