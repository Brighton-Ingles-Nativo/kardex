/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import React from 'react';
import { BrowserRouter, Routes, Route, Link, Navigate, Outlet, useLocation } from 'react-router-dom';
import { Bell, ChevronRight } from 'lucide-react';
import { AuthProvider, useAuth, authFetch } from '@/contexts/AuthContext';
import ProtectedRoute from '@/components/ProtectedRoute';
import { NoticeProvider } from '@/contexts/NoticeContext';
import { RealtimeProvider, useRealtimeRevision } from '@/contexts/RealtimeContext';
import AppSidebar from '@/components/AppSidebar';
import { SidebarInset, SidebarProvider, SidebarTrigger } from '@/components/ui/sidebar';
import Login from '@/pages/Login';
import PerfilPage from '@/pages/Perfil';
import Dashboard from '@/pages/Dashboard';
import Productos from '@/pages/Productos';
import Movimientos from '@/pages/Movimientos';
import Kardex from '@/pages/Kardex';
import Terceros from '@/pages/Terceros';
import CentrosCosto from '@/pages/CentrosCosto';
import EmpresasPage from '@/pages/admin/Empresas';
import UsuariosPage from '@/pages/admin/Usuarios';
import RolesPage from '@/pages/admin/Roles';
import Configuracion from '@/pages/Configuracion';

function NotificationBell() {
  const { usuario } = useAuth();
  const isSuperAdmin = usuario?.roles.some(role => role.nombre === 'SUPER_ADMIN');
  const empresaActivaId = usuario?.empresaActivaId;
  const [pendientes, setPendientes] = React.useState(0);
  const movimientosRevision = useRealtimeRevision('movimientos');

  React.useEffect(() => {
    if (!isSuperAdmin) return;

    const fetchPendientes = () => {
      authFetch('/api/movimientos/pendientes-anulacion')
        .then(response => response.json())
        .then(data => setPendientes(data.total))
        .catch(() => {});
    };

    fetchPendientes();
  }, [empresaActivaId, isSuperAdmin, movimientosRevision]);

  if (!isSuperAdmin) return null;

  return (
    <Link
      to="/movimientos"
      aria-label={pendientes > 0 ? `${pendientes} solicitudes pendientes de anulación` : 'Solicitudes de anulación'}
      className="relative inline-flex size-9 items-center justify-center rounded-md text-gray-500 transition-colors hover:bg-gray-100 hover:text-gray-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500"
    >
      <Bell className="size-[18px]" aria-hidden="true" />
      {pendientes > 0 && (
        <span className="absolute right-0.5 top-0.5 flex size-4 items-center justify-center rounded-full border-2 border-white bg-red-500 text-[9px] font-bold leading-none text-white">
          {pendientes}
        </span>
      )}
    </Link>
  );
}

function Layout({ children }: { children: React.ReactNode }) {
  const { usuario } = useAuth();
  const { pathname } = useLocation();
  const pageLabels: Record<string, string> = {
    '/': 'Dashboard',
    '/perfil': 'Mi perfil',
    '/productos': 'Productos',
    '/terceros': 'Directorio',
    '/movimientos': 'Movimientos',
    '/kardex': 'Kardex',
    '/centros-costo': 'Centro de Costo',
    '/admin/usuarios': 'Usuarios',
    '/admin/roles': 'Roles y Permisos',
    '/admin/empresas': 'Empresas',
    '/configuracion': 'Configuración',
  };
  const currentPage = pageLabels[pathname] ?? 'Gestión de Inventario';

  return (
    <SidebarProvider>
      <AppSidebar />
      <SidebarInset>
        <header className="flex h-16 shrink-0 items-center justify-between gap-3 border-b border-gray-200 bg-white px-4 transition-[width,height] ease-linear md:px-8 group-has-data-[collapsible=icon]/sidebar-wrapper:h-12">
          <div className="flex min-w-0 items-center gap-2">
            <SidebarTrigger className="-ml-1" />
            <span className="mx-1 hidden h-5 w-px bg-gray-200 sm:block" aria-hidden="true" />
            <nav aria-label="Ruta de navegación" className="flex min-w-0 items-center gap-2 text-sm">
              <span className="hidden truncate text-gray-500 sm:inline">{usuario?.empresas.find(empresa => empresa.id === usuario.empresaActivaId)?.nombre}</span>
              <ChevronRight className="hidden size-3.5 shrink-0 text-gray-400 sm:block" aria-hidden="true" />
              <span className="truncate font-medium text-gray-800">{currentPage}</span>
            </nav>
          </div>
          {usuario && (
            <div className="flex shrink-0 items-center gap-1 sm:gap-2">
              <NotificationBell />
              <div className="hidden items-center gap-1.5 sm:flex">
                {usuario.roles.map(role => (
                  <span key={role.id} className="rounded-md bg-indigo-50 px-2 py-1 text-xs font-medium text-indigo-700">
                    {role.nombre}
                  </span>
                ))}
              </div>
            </div>
          )}
        </header>
        <div key={usuario?.empresaActivaId} className="min-w-0 flex-1 overflow-auto p-4 md:p-8">{children}</div>
      </SidebarInset>
    </SidebarProvider>
  );
}

function AppRoutes() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route element={<ProtectedRoute><Layout><Outlet /></Layout></ProtectedRoute>}>
        <Route index element={<ProtectedRoute modulo="dashboard" accion="ver"><Dashboard /></ProtectedRoute>} />
        <Route path="perfil" element={<PerfilPage />} />
        <Route path="productos" element={<ProtectedRoute modulo="productos" accion="ver"><Productos /></ProtectedRoute>} />
        <Route path="terceros" element={<ProtectedRoute modulo="terceros" accion="ver"><Terceros /></ProtectedRoute>} />
        <Route path="movimientos" element={<ProtectedRoute modulo="movimientos" accion="ver"><Movimientos /></ProtectedRoute>} />
        <Route path="kardex" element={<ProtectedRoute modulo="kardex" accion="ver"><Kardex /></ProtectedRoute>} />
        <Route path="centros-costo" element={<ProtectedRoute modulo="centros_costo" accion="ver"><CentrosCosto /></ProtectedRoute>} />
        <Route path="admin/empresas" element={<ProtectedRoute modulo="empresas" accion="ver"><EmpresasPage /></ProtectedRoute>} />
        <Route path="admin/usuarios" element={<ProtectedRoute modulo="usuarios" accion="ver"><UsuariosPage /></ProtectedRoute>} />
        <Route path="admin/roles" element={<ProtectedRoute modulo="roles" accion="ver"><RolesPage /></ProtectedRoute>} />
        <Route path="configuracion" element={<Configuracion />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <RealtimeProvider>
          <NoticeProvider>
            <AppRoutes />
          </NoticeProvider>
        </RealtimeProvider>
      </AuthProvider>
    </BrowserRouter>
  );
}
