import React from 'react';
import { Link } from 'react-router-dom';
import { Bell } from 'lucide-react';
import { authFetch, useAuth } from '@/contexts/AuthContext';
import { useRealtime, useRealtimeRevision } from '@/contexts/RealtimeContext';
import { Popover, PopoverContent, PopoverTrigger } from '@/components/ui/popover';

export default function NotificationBell() {
  const { usuario } = useAuth();
  const { alerts } = useRealtime();
  const revision = useRealtimeRevision('movimientos');
  const isSuperAdmin = usuario?.roles.some((role) => role.nombre === 'SUPER_ADMIN');
  const [pending, setPending] = React.useState(0);
  React.useEffect(() => {
    let active = true;
    if (!isSuperAdmin) { setPending(0); return; }
    authFetch('/api/movimientos/pendientes-anulacion')
      .then((response) => response.ok ? response.json() : { total: 0 })
      .then((data) => { if (active) setPending(Number(data.total) || 0); })
      .catch(() => {});
    return () => { active = false; };
  }, [isSuperAdmin, revision, usuario?.empresaActivaId]);
  const total = alerts.length + pending;
  return (
    <Popover>
      <PopoverTrigger aria-label={`Notificaciones: ${total}`} className="relative inline-flex size-9 items-center justify-center rounded-md text-gray-500 hover:bg-gray-100">
        <Bell className="size-[18px]" />
        {total > 0 && <span className="absolute right-0.5 top-0.5 flex min-w-4 items-center justify-center rounded-full border-2 border-white bg-red-500 px-0.5 text-[9px] font-bold text-white">{total}</span>}
      </PopoverTrigger>
      <PopoverContent align="end" className="w-[min(24rem,calc(100vw-2rem))] p-0">
        <p className="border-b px-4 py-3 text-sm font-semibold">Notificaciones</p>
        <div className="max-h-96 overflow-y-auto">
          {pending > 0 && <Link to="/movimientos?tab=solicitudes-anulacion" className="block border-b px-4 py-3 text-sm hover:bg-gray-50">{pending} solicitudes de anulación pendientes</Link>}
          {alerts.map((alert) => <Link key={alert.id} to="/productos" className="block border-b px-4 py-3 hover:bg-gray-50">
            <p className="text-sm font-medium">{alert.titulo}</p>
            <p className="mt-1 text-xs leading-5 text-gray-600">{alert.mensaje}</p>
          </Link>)}
          {total === 0 && <p className="px-4 py-6 text-sm text-gray-500">No hay notificaciones pendientes.</p>}
        </div>
      </PopoverContent>
    </Popover>
  );
}
