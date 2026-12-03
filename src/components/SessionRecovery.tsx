import React, { useState } from 'react';
import { useAuth } from '@/contexts/AuthContext';

export default function SessionRecovery() {
  const { sessionError, refreshUserData } = useAuth();
  const [retrying, setRetrying] = useState(false);
  return <div className="flex min-h-screen items-center justify-center bg-gray-50 p-6">
    <div className="w-full max-w-md rounded-xl border border-gray-200 bg-white p-6">
      <h1 className="text-lg font-semibold text-gray-900">No se pudo recuperar la conexión</h1>
      <p role="status" className="mt-2 text-sm text-gray-600">{sessionError}</p>
      <button type="button" disabled={retrying} onClick={() => {
        setRetrying(true);
        void refreshUserData().finally(() => setRetrying(false));
      }} className="mt-5 rounded-lg bg-indigo-600 px-4 py-2 text-sm font-medium text-white disabled:opacity-50">
        {retrying ? 'Comprobando sesión…' : 'Reintentar'}
      </button>
    </div>
  </div>;
}
