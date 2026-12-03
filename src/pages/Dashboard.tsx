import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  ArrowDownToLine,
  ArrowRight,
  ArrowUpFromLine,
  Building2,
  ClipboardList,
  Package,
  Plus,
  RefreshCw,
  Settings,
  Shield,
  TriangleAlert,
  Users,
} from 'lucide-react';
import { authFetch, useAuth } from '../contexts/AuthContext';
import { useRealtimeRevision } from '../contexts/RealtimeContext';
import { canAccessConfiguration } from '../lib/configuration-permissions';

interface RecentMovement {
  id: number;
  fecha: string | null;
  tipo_operacion: string;
  tipo_comprobante: string | null;
  serie_comprobante: string | null;
  numero_comprobante: string | null;
  estado: string | null;
  tercero_nombre: string | null;
  usuario_nombre: string | null;
  detalles_count: number;
}

interface StockAlert {
  id: number;
  codigo: string;
  nombre: string;
  unidad_medida: string;
  stock_actual: number | null;
  stock_minimo: number | null;
}

interface DailyActivity {
  fecha: string;
  etiqueta: string;
  entradas: number;
  salidas: number;
}

interface DashboardData {
  totalProductos: number;
  valorInventario: number;
  movimientosMes: number;
  entradasMes: number;
  salidasMes: number;
  solicitudesAnulacion: number;
  actividadSemanal: DailyActivity[];
  ultimosMovimientos: RecentMovement[];
  alertasStockCount: number;
  alertasStock: StockAlert[];
}

const currencyFormatter = new Intl.NumberFormat('es-PE', { style: 'currency', currency: 'PEN' });
const numberFormatter = new Intl.NumberFormat('es-PE');

function formatDate(value: string | null): string {
  if (!value) return 'Sin fecha';
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? 'Sin fecha'
    : date.toLocaleDateString('es-PE', { day: '2-digit', month: 'short', year: 'numeric' });
}

function formatDocument(movement: RecentMovement): string {
  const number = [movement.serie_comprobante, movement.numero_comprobante].filter(Boolean).join('-');
  if (!number && !movement.tipo_comprobante) return 'Sin comprobante';
  return [movement.tipo_comprobante, number].filter(Boolean).join(' · ');
}

function statusLabel(status: string | null): string {
  switch (status) {
    case 'CONFIRMADO': return 'Confirmado';
    case 'BORRADOR': return 'Borrador';
    case 'SOLICITUD_ANULACION': return 'Anulación pendiente';
    case 'ANULADO': return 'Anulado';
    default: return status || 'Sin estado';
  }
}

function statusClass(status: string | null): string {
  switch (status) {
    case 'CONFIRMADO': return 'bg-emerald-50 text-emerald-700';
    case 'BORRADOR': return 'bg-gray-100 text-gray-700';
    case 'SOLICITUD_ANULACION': return 'bg-amber-50 text-amber-800';
    case 'ANULADO': return 'bg-red-50 text-red-700';
    default: return 'bg-gray-100 text-gray-700';
  }
}

function LoadingDashboard() {
  return (
    <div className="mx-auto max-w-7xl space-y-7" aria-label="Cargando resumen">
      <div className="space-y-2">
        <div className="h-8 w-56 animate-pulse rounded-md bg-gray-200" />
        <div className="h-4 w-80 max-w-full animate-pulse rounded bg-gray-100" />
      </div>
      <div className="h-28 animate-pulse rounded-xl border border-gray-200 bg-white" />
      <div className="grid gap-5 xl:grid-cols-[minmax(0,1.6fr)_minmax(290px,0.8fr)]">
        <div className="h-72 animate-pulse rounded-xl border border-gray-200 bg-white" />
        <div className="h-72 animate-pulse rounded-xl border border-gray-200 bg-white" />
      </div>
      <div className="h-64 animate-pulse rounded-xl border border-gray-200 bg-white" />
    </div>
  );
}

export default function Dashboard() {
  const { usuario, hasPermiso } = useAuth();
  const productosRevision = useRealtimeRevision('productos');
  const movimientosRevision = useRealtimeRevision('movimientos');
  const [stats, setStats] = useState<DashboardData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);
  const activeCompany = usuario?.empresas.find(company => company.id === usuario.empresaActivaId);
  const isSuperAdmin = usuario?.roles.some(role => role.nombre === 'SUPER_ADMIN') ?? false;

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError('');

    authFetch('/api/dashboard')
      .then(async response => {
        const data = await response.json().catch(() => null);
        if (!response.ok) throw new Error(data?.error || 'No se pudo cargar el resumen');
        return data as DashboardData;
      })
      .then(data => { if (active) setStats(data); })
      .catch(cause => {
        if (active) setError(cause instanceof Error ? cause.message : 'No se pudo cargar el resumen');
      })
      .finally(() => { if (active) setLoading(false); });

    return () => { active = false; };
  }, [usuario?.empresaActivaId, reloadKey, productosRevision, movimientosRevision]);

  if (loading && !stats) return <LoadingDashboard />;

  if (error && !stats) {
    return (
      <div className="mx-auto max-w-7xl rounded-xl border border-red-200 bg-white p-6" role="alert">
        <div className="flex items-start gap-3">
          <TriangleAlert className="mt-0.5 size-5 shrink-0 text-red-600" aria-hidden="true" />
          <div className="flex-1">
            <h1 className="font-semibold text-gray-900">No se pudo cargar el dashboard</h1>
            <p className="mt-1 text-sm text-gray-600">{error}</p>
            <button
              type="button"
              onClick={() => setReloadKey(value => value + 1)}
              className="mt-4 inline-flex min-h-9 items-center gap-2 rounded-lg border border-gray-300 px-3 text-sm font-medium text-gray-700 transition hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500"
            >
              <RefreshCw className="size-4" aria-hidden="true" />
              Reintentar
            </button>
          </div>
        </div>
      </div>
    );
  }

  if (!stats) return null;

  const maxDailyActivity = Math.max(
    1,
    ...stats.actividadSemanal.map(day => day.entradas + day.salidas),
  );
  const hasRecentActivity = stats.actividadSemanal.some(day => day.entradas + day.salidas > 0);
  const isMovementsEmpty = stats.ultimosMovimientos.length === 0;
  const adminShortcuts = [
    hasPermiso('usuarios', 'ver') && { to: '/admin/usuarios', label: 'Usuarios', description: 'Cuentas y accesos', icon: Users },
    hasPermiso('empresas', 'ver') && { to: '/admin/empresas', label: 'Empresas', description: 'Organizaciones', icon: Building2 },
    hasPermiso('roles', 'ver') && { to: '/admin/roles', label: 'Roles y permisos', description: 'Perfiles de acceso', icon: Shield },
    canAccessConfiguration(hasPermiso) && { to: '/configuracion', label: 'Configuración', description: 'Catálogos del sistema', icon: Settings },
  ].filter((item): item is NonNullable<typeof item> => Boolean(item));

  return (
    <main className="mx-auto max-w-7xl space-y-7">
      <header className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl font-semibold tracking-[-0.025em] text-gray-900 sm:text-3xl">
            Resumen operativo
          </h1>
          <p className="mt-1.5 text-sm text-gray-600">
            {activeCompany?.nombre ? `${activeCompany.nombre} · ` : ''}
            Inventario y actividad de la empresa activa.
          </p>
        </div>
        {hasPermiso('movimientos', 'crear') && (
          <Link
            to="/movimientos"
            className="inline-flex min-h-10 items-center justify-center gap-2 self-start rounded-lg bg-indigo-600 px-4 text-sm font-medium text-white shadow-sm transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 sm:self-auto"
          >
            <Plus className="size-4" aria-hidden="true" />
            Registrar movimiento
          </Link>
        )}
      </header>

      {isSuperAdmin && stats.solicitudesAnulacion > 0 && (
        <Link
          to="/movimientos?tab=solicitudes-anulacion"
          className="flex flex-col gap-2 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-amber-950 transition hover:bg-amber-100 sm:flex-row sm:items-center sm:justify-between"
        >
          <span className="inline-flex items-center gap-2 text-sm font-medium">
            <TriangleAlert className="size-4 shrink-0 text-amber-700" aria-hidden="true" />
            {stats.solicitudesAnulacion} {stats.solicitudesAnulacion === 1 ? 'solicitud de anulación requiere' : 'solicitudes de anulación requieren'} revisión.
          </span>
          <span className="inline-flex items-center gap-1 text-sm font-semibold">
            Revisar solicitudes <ArrowRight className="size-4" aria-hidden="true" />
          </span>
        </Link>
      )}

      {error && (
        <div className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-900" role="status">
          <span>No se pudo actualizar el resumen; se muestran los últimos datos cargados.</span>
          <button type="button" onClick={() => setReloadKey(value => value + 1)} className="font-medium underline underline-offset-2 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-amber-700">
            Reintentar
          </button>
        </div>
      )}

      <section className="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm" aria-label="Indicadores del inventario">
        <div className="grid divide-y divide-gray-100 sm:grid-cols-2 sm:divide-x sm:divide-y-0 xl:grid-cols-4">
          <div className="px-5 py-5 sm:px-6">
            <p className="text-sm font-medium text-gray-500">Productos registrados</p>
            <p className="mt-2 text-2xl font-semibold tabular-nums text-gray-900">{numberFormatter.format(stats.totalProductos)}</p>
            <p className="mt-1 text-xs text-gray-500">En el catálogo de esta empresa</p>
          </div>
          <div className="px-5 py-5 sm:px-6">
            <p className="text-sm font-medium text-gray-500">Valor del inventario</p>
            <p className="mt-2 text-2xl font-semibold tabular-nums text-gray-900">{currencyFormatter.format(stats.valorInventario)}</p>
            <p className="mt-1 text-xs text-gray-500">Según stock y costo promedio · PEN</p>
          </div>
          <div className="px-5 py-5 sm:px-6">
            <p className="text-sm font-medium text-gray-500">Movimientos del mes</p>
            <p className="mt-2 text-2xl font-semibold tabular-nums text-gray-900">{numberFormatter.format(stats.movimientosMes)}</p>
            <p className="mt-1 flex flex-wrap gap-x-3 text-xs text-gray-500">
              <span className="inline-flex items-center gap-1"><ArrowDownToLine className="size-3.5 text-emerald-600" aria-hidden="true" /> {stats.entradasMes} entradas</span>
              <span className="inline-flex items-center gap-1"><ArrowUpFromLine className="size-3.5 text-indigo-600" aria-hidden="true" /> {stats.salidasMes} salidas</span>
            </p>
          </div>
          <div className="px-5 py-5 sm:px-6">
            <p className="text-sm font-medium text-gray-500">Productos bajo mínimo</p>
            <p className={`mt-2 text-2xl font-semibold tabular-nums ${stats.alertasStockCount > 0 ? 'text-amber-700' : 'text-gray-900'}`}>
              {numberFormatter.format(stats.alertasStockCount)}
            </p>
            <p className="mt-1 text-xs text-gray-500">Requieren reposición o revisión</p>
          </div>
        </div>
      </section>

      <div className="grid gap-5 xl:grid-cols-[minmax(0,1.55fr)_minmax(300px,0.85fr)]">
        <section className="rounded-xl border border-gray-200 bg-white p-5 shadow-sm sm:p-6" aria-labelledby="actividad-semanal-heading">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <h2 id="actividad-semanal-heading" className="text-base font-semibold text-gray-900">Actividad de los últimos 7 días</h2>
              <p className="mt-1 text-sm text-gray-500">Cantidad de movimientos registrados por día.</p>
            </div>
            <div className="flex items-center gap-3 text-xs text-gray-600" aria-label="Leyenda del gráfico">
              <span className="inline-flex items-center gap-1.5"><span className="size-2 rounded-full bg-emerald-500" />Entradas</span>
              <span className="inline-flex items-center gap-1.5"><span className="size-2 rounded-full bg-indigo-500" />Salidas</span>
            </div>
          </div>

          {hasRecentActivity ? (
            <div className="mt-6" role="img" aria-label="Gráfico de entradas y salidas de los últimos siete días">
              <div className="flex h-36 items-end justify-between gap-2 border-b border-gray-200 px-1 sm:gap-4">
                {stats.actividadSemanal.map(day => {
                  const total = day.entradas + day.salidas;
                  const height = (total / maxDailyActivity) * 100;
                  return (
                    <div key={day.fecha} className="grid h-36 min-w-0 flex-1 grid-rows-[16px_minmax(0,1fr)_16px] justify-items-center gap-2">
                      <span className="text-xs font-medium tabular-nums text-gray-700">{total || ''}</span>
                      <div className="flex h-full w-full max-w-10 items-end overflow-hidden rounded-t-md bg-gray-50" title={`${day.etiqueta}: ${day.entradas} entradas, ${day.salidas} salidas`}>
                        {total > 0 ? (
                          <div className="flex w-full flex-col justify-end overflow-hidden rounded-t-md" style={{ height: `${Math.max(height, 8)}%` }}>
                            {day.entradas > 0 && <span className="block w-full bg-emerald-500" style={{ height: `${(day.entradas / total) * 100}%` }} />}
                            {day.salidas > 0 && <span className="block w-full bg-indigo-500" style={{ height: `${(day.salidas / total) * 100}%` }} />}
                          </div>
                        ) : <span className="block h-1 w-full rounded-t bg-gray-200" />}
                      </div>
                      <span className="h-4 truncate text-[11px] capitalize text-gray-500">{day.etiqueta}</span>
                    </div>
                  );
                })}
              </div>
            </div>
          ) : (
            <div className="mt-6 flex min-h-36 items-center justify-center rounded-lg bg-gray-50 px-4 text-center">
              <p className="max-w-sm text-sm text-gray-500">Todavía no hay movimientos registrados en los últimos siete días.</p>
            </div>
          )}
        </section>

        <section className="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm" aria-labelledby="stock-alerts-heading">
          <div className="flex items-start justify-between gap-3 px-5 py-5 sm:px-6">
            <div>
              <h2 id="stock-alerts-heading" className="text-base font-semibold text-gray-900">Atención de inventario</h2>
              <p className="mt-1 text-sm text-gray-500">Productos que llegaron a su mínimo.</p>
            </div>
            <span className={`inline-flex min-w-8 items-center justify-center rounded-full px-2 py-1 text-xs font-semibold tabular-nums ${stats.alertasStockCount > 0 ? 'bg-amber-100 text-amber-800' : 'bg-emerald-50 text-emerald-700'}`}>
              {stats.alertasStockCount}
            </span>
          </div>
          {stats.alertasStock.length > 0 ? (
            <ul className="divide-y divide-gray-100 border-t border-gray-100">
              {stats.alertasStock.map(product => (
                <li key={product.id} className="flex items-center justify-between gap-3 px-5 py-3.5 sm:px-6">
                  <div className="min-w-0">
                    <p className="truncate text-sm font-medium text-gray-900">{product.nombre}</p>
                    <p className="mt-0.5 truncate text-xs text-gray-500">Código {product.codigo} · Mínimo {numberFormatter.format(Number(product.stock_minimo ?? 0))}</p>
                  </div>
                  <p className="shrink-0 text-right text-sm font-semibold tabular-nums text-amber-700">
                    {numberFormatter.format(Number(product.stock_actual ?? 0))}
                    <span className="ml-1 text-xs font-normal text-gray-500">{product.unidad_medida}</span>
                  </p>
                </li>
              ))}
            </ul>
          ) : (
            <div className="border-t border-gray-100 px-5 py-7 text-center sm:px-6">
              <Package className="mx-auto size-5 text-emerald-600" aria-hidden="true" />
              <p className="mt-2 text-sm font-medium text-gray-800">Todo el stock está sobre su mínimo</p>
              <p className="mt-1 text-xs text-gray-500">No hay productos que requieran reposición ahora.</p>
            </div>
          )}
          {hasPermiso('productos', 'ver') && stats.alertasStockCount > 0 && (
            <div className="border-t border-gray-100 px-5 py-3 sm:px-6">
              <Link to="/productos" className="inline-flex items-center gap-1 text-sm font-medium text-indigo-700 hover:text-indigo-800 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500">
                Revisar productos <ArrowRight className="size-4" aria-hidden="true" />
              </Link>
            </div>
          )}
        </section>
      </div>

      <section className="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm" aria-labelledby="recent-movements-heading">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-gray-100 px-5 py-4 sm:px-6">
          <div>
            <h2 id="recent-movements-heading" className="text-base font-semibold text-gray-900">Movimientos recientes</h2>
            <p className="mt-1 text-sm text-gray-500">Últimas operaciones registradas en esta empresa.</p>
          </div>
          {hasPermiso('movimientos', 'ver') && (
            <Link to="/movimientos" className="inline-flex items-center gap-1 text-sm font-medium text-indigo-700 hover:text-indigo-800 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500">
              Ver historial <ArrowRight className="size-4" aria-hidden="true" />
            </Link>
          )}
        </div>

        {isMovementsEmpty ? (
          <div className="px-5 py-10 text-center sm:px-6">
            <ClipboardList className="mx-auto size-6 text-gray-400" aria-hidden="true" />
            <p className="mt-2 text-sm font-medium text-gray-800">Todavía no hay movimientos</p>
            <p className="mt-1 text-sm text-gray-500">Cuando registres una entrada o salida, aparecerá aquí.</p>
            {hasPermiso('movimientos', 'crear') && (
              <Link to="/movimientos" className="mt-4 inline-flex items-center gap-2 rounded-lg bg-indigo-600 px-3.5 py-2 text-sm font-medium text-white transition hover:bg-indigo-700">
                <Plus className="size-4" aria-hidden="true" /> Registrar movimiento
              </Link>
            )}
          </div>
        ) : (
          <>
            <div className="divide-y divide-gray-100 md:hidden">
              {stats.ultimosMovimientos.map(movement => (
                <article key={movement.id} className="space-y-2.5 px-5 py-4">
                  <div className="flex items-start justify-between gap-3">
                    <div>
                      <p className="text-sm font-medium text-gray-900">{formatDocument(movement)}</p>
                      <p className="mt-0.5 text-xs text-gray-500">{formatDate(movement.fecha)} · {movement.tercero_nombre || 'Sin tercero'}</p>
                    </div>
                    <span className={`inline-flex shrink-0 rounded-full px-2 py-1 text-[11px] font-medium ${statusClass(movement.estado)}`}>
                      {statusLabel(movement.estado)}
                    </span>
                  </div>
                  <div className="flex items-center justify-between gap-3 text-xs text-gray-600">
                    <span className={`inline-flex items-center gap-1 font-medium ${movement.tipo_operacion === 'ENTRADA' ? 'text-emerald-700' : 'text-indigo-700'}`}>
                      {movement.tipo_operacion === 'ENTRADA'
                        ? <ArrowDownToLine className="size-3.5" aria-hidden="true" />
                        : <ArrowUpFromLine className="size-3.5" aria-hidden="true" />}
                      {movement.tipo_operacion === 'ENTRADA' ? 'Entrada' : 'Salida'}
                    </span>
                    <span>{movement.detalles_count} {movement.detalles_count === 1 ? 'producto' : 'productos'}{movement.usuario_nombre ? ` · ${movement.usuario_nombre}` : ''}</span>
                  </div>
                </article>
              ))}
            </div>
            <div className="hidden overflow-x-auto md:block">
              <table className="w-full min-w-[740px] text-left text-sm">
                <thead className="bg-gray-50 text-xs font-medium uppercase tracking-wide text-gray-500">
                  <tr>
                    <th className="px-5 py-3 sm:px-6">Fecha</th>
                    <th className="px-5 py-3">Operación</th>
                    <th className="px-5 py-3">Comprobante</th>
                    <th className="px-5 py-3">Tercero</th>
                    <th className="px-5 py-3">Productos</th>
                    <th className="px-5 py-3">Estado</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-100">
                  {stats.ultimosMovimientos.map(movement => (
                    <tr key={movement.id} className="transition-colors hover:bg-gray-50/70">
                      <td className="whitespace-nowrap px-5 py-3.5 text-gray-600 sm:px-6">{formatDate(movement.fecha)}</td>
                      <td className="px-5 py-3.5">
                        <span className={`inline-flex items-center gap-1.5 font-medium ${movement.tipo_operacion === 'ENTRADA' ? 'text-emerald-700' : 'text-indigo-700'}`}>
                          {movement.tipo_operacion === 'ENTRADA'
                            ? <ArrowDownToLine className="size-4" aria-hidden="true" />
                            : <ArrowUpFromLine className="size-4" aria-hidden="true" />}
                          {movement.tipo_operacion === 'ENTRADA' ? 'Entrada' : 'Salida'}
                        </span>
                      </td>
                      <td className="max-w-48 truncate px-5 py-3.5 text-gray-700">{formatDocument(movement)}</td>
                      <td className="max-w-52 truncate px-5 py-3.5 text-gray-600">{movement.tercero_nombre || '—'}</td>
                      <td className="px-5 py-3.5 tabular-nums text-gray-600">{movement.detalles_count}</td>
                      <td className="px-5 py-3.5">
                        <span className={`inline-flex rounded-full px-2 py-1 text-xs font-medium ${statusClass(movement.estado)}`}>
                          {statusLabel(movement.estado)}
                        </span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </>
        )}
      </section>

      {adminShortcuts.length > 0 && (
        <section aria-labelledby="admin-shortcuts-heading">
          <div className="mb-3 flex items-center justify-between gap-3">
            <div>
              <h2 id="admin-shortcuts-heading" className="text-base font-semibold text-gray-900">Administración del sistema</h2>
              <p className="mt-1 text-sm text-gray-500">Accesos de gestión disponibles para tu usuario.</p>
            </div>
          </div>
          <div className="grid gap-2 sm:grid-cols-2 xl:grid-cols-4">
            {adminShortcuts.map(({ to, label, description, icon: Icon }) => (
              <Link
                key={to}
                to={to}
                className="group flex min-h-16 items-center gap-3 rounded-xl border border-gray-200 bg-white px-4 py-3 transition-colors hover:border-indigo-200 hover:bg-indigo-50/40 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500"
              >
                <span className="flex size-9 shrink-0 items-center justify-center rounded-lg bg-gray-100 text-gray-600 transition-colors group-hover:bg-indigo-100 group-hover:text-indigo-700">
                  <Icon className="size-4" aria-hidden="true" />
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block truncate text-sm font-medium text-gray-900">{label}</span>
                  <span className="mt-0.5 block truncate text-xs text-gray-500">{description}</span>
                </span>
                <ArrowRight className="size-4 shrink-0 text-gray-400 transition group-hover:translate-x-0.5 group-hover:text-indigo-600" aria-hidden="true" />
              </Link>
            ))}
          </div>
        </section>
      )}

      <div className="flex flex-wrap items-center justify-between gap-3 border-t border-gray-200 pt-4 text-xs text-gray-500">
        <span>Los indicadores corresponden a {activeCompany?.nombre || 'la empresa activa'}.</span>
        <button
          type="button"
          onClick={() => setReloadKey(value => value + 1)}
          disabled={loading}
          className="inline-flex min-h-8 items-center gap-1.5 rounded-md px-2 text-gray-600 transition hover:bg-gray-100 hover:text-gray-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 disabled:cursor-wait disabled:opacity-60"
        >
          <RefreshCw className={`size-3.5 ${loading ? 'animate-spin' : ''}`} aria-hidden="true" />
          {loading ? 'Actualizando…' : 'Actualizar resumen'}
        </button>
      </div>
    </main>
  );
}
