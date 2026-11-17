import React, { useState, useEffect } from 'react';
import { Plus, Edit2, Trash2, TrendingUp, TrendingDown, DollarSign, ToggleLeft, ToggleRight } from 'lucide-react';
import { useAuth, authFetch } from '../contexts/AuthContext';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '../components/ui/dialog';
import { useConfirmDialog } from '../hooks/use-confirm-dialog';
import { useNotice } from '../contexts/NoticeContext';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '../components/ui/select';

interface CentroCosto {
  id: number;
  codigo: string;
  nombre: string;
  descripcion: string;
  activo: boolean;
}

interface MovimientoCentroCosto {
  id: number;
  fecha: string;
  tipo_operacion: string;
  codigo_operacion_sunat: string;
  numero_comprobante: string;
  serie_comprobante: string;
  tipo_comprobante: string;
  estado: string;
  moneda: string;
  tercero_nombre: string;
  area_nombre: string;
  proyecto_nombre: string;
  cantidad: number;
  precio_unitario: number;
  costo_unitario: number;
  costo_total: number;
  producto_codigo: string;
  producto_nombre: string;
}

const initialForm = { codigo: '', nombre: '', descripcion: '' };

export default function CentrosCosto() {
  const { hasPermiso } = useAuth();
  const { confirm, confirmDialog } = useConfirmDialog();
  const { notify } = useNotice();
  const [activeTab, setActiveTab] = useState<'GESTION' | 'REPORTE'>('GESTION');
  const [centros, setCentros] = useState<CentroCosto[]>([]);
  const [movimientos, setMovimientos] = useState<MovimientoCentroCosto[]>([]);
  const [selectedCentro, setSelectedCentro] = useState<string>('');
  const [showModal, setShowModal] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [formData, setFormData] = useState(initialForm);
  const [loadingReport, setLoadingReport] = useState(false);

  const fetchCentros = () => {
    authFetch('/api/centros-costo')
      .then(res => res.json())
      .then(data => setCentros(data))
      .catch(err => console.error('Error cargando centros:', err));
  };

  useEffect(() => {
    fetchCentros();
  }, []);

  useEffect(() => {
    if (!selectedCentro) {
      setMovimientos([]);
      return;
    }
    setLoadingReport(true);
    authFetch(`/api/centros-costo/${selectedCentro}/movimientos`)
      .then(res => res.json())
      .then(data => setMovimientos(data))
      .catch(err => console.error('Error cargando reporte:', err))
      .finally(() => setLoadingReport(false));
  }, [selectedCentro]);

  const handleOpenModal = (centro?: CentroCosto) => {
    if (centro) {
      setEditingId(centro.id);
      setFormData({ codigo: centro.codigo, nombre: centro.nombre, descripcion: centro.descripcion || '' });
    } else {
      setEditingId(null);
      setFormData(initialForm);
    }
    setShowModal(true);
  };

  const handleCloseModal = () => {
    setShowModal(false);
    setEditingId(null);
    setFormData(initialForm);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const url = editingId ? `/api/centros-costo/${editingId}` : '/api/centros-costo';
      const method = editingId ? 'PUT' : 'POST';
      const res = await authFetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(formData),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error);
      }
      handleCloseModal();
      fetchCentros();
    } catch (error: any) {
      notify('Error: ' + error.message, 'error');
    }
  };

  const handleToggleActivo = async (centro: CentroCosto) => {
    try {
      const res = await authFetch(`/api/centros-costo/${centro.id}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ ...centro, activo: !centro.activo }),
      });
      if (!res.ok) throw new Error('Error al cambiar estado');
      fetchCentros();
    } catch (error: any) {
      notify(error.message, 'error');
    }
  };

  const handleDelete = async (id: number) => {
    const confirmed = await confirm({
      title: 'Eliminar centro de costo',
      description: '¿Estás seguro de eliminar este centro de costo?',
      confirmLabel: 'Eliminar',
      destructive: true,
    });
    if (!confirmed) return;
    try {
      const res = await authFetch(`/api/centros-costo/${id}`, { method: 'DELETE' });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
      fetchCentros();
    } catch (error: any) {
      notify(error.message, 'error');
    }
  };

  // Totals for report
  const totalEntradas = movimientos
    .filter(m => m.tipo_operacion === 'ENTRADA')
    .reduce((sum, m) => sum + Number(m.costo_total), 0);

  const totalSalidas = movimientos
    .filter(m => m.tipo_operacion === 'SALIDA')
    .reduce((sum, m) => sum + Math.abs(Number(m.costo_total)), 0);

  const centroSeleccionado = centros.find(c => c.id === Number(selectedCentro));

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex justify-between items-center">
        <div className="flex items-center space-x-3">
          <div className="w-10 h-10 bg-indigo-100 rounded-xl flex items-center justify-center">
            <DollarSign className="w-5 h-5 text-indigo-600" />
          </div>
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Centro de Costo</h1>
            <p className="text-sm text-gray-500">Clasifica y reporta gastos por unidad de negocio</p>
          </div>
        </div>
        {activeTab === 'GESTION' && hasPermiso('centros_costo', 'crear') && (
          <button
            onClick={() => handleOpenModal()}
            className="bg-indigo-600 hover:bg-indigo-700 text-white px-4 py-2 rounded-lg flex items-center text-sm font-medium transition-colors shadow-sm"
           >
            <Plus className="w-4 h-4 mr-2" />
            Nuevo Centro
          </button>
        )}
      </div>

      {/* Tabs */}
      <div className="flex border-b border-gray-200">
        <button
          className={`py-2 px-5 font-medium text-sm border-b-2 transition-colors ${activeTab === 'GESTION' ? 'border-indigo-500 text-indigo-600' : 'border-transparent text-gray-500 hover:text-gray-700'}`}
          onClick={() => setActiveTab('GESTION')}
        >
          Gestión
        </button>
        <button
          className={`py-2 px-5 font-medium text-sm border-b-2 transition-colors ${activeTab === 'REPORTE' ? 'border-indigo-500 text-indigo-600' : 'border-transparent text-gray-500 hover:text-gray-700'}`}
          onClick={() => setActiveTab('REPORTE')}
        >
          Reporte por Centro
        </button>
      </div>

      {/* ─── TAB: GESTIÓN ─── */}
      {activeTab === 'GESTION' && (
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
          <table className="w-full text-left text-sm text-gray-500">
            <thead className="text-xs text-gray-700 uppercase bg-gray-50">
              <tr>
                <th className="px-6 py-3">Código</th>
                <th className="px-6 py-3">Nombre</th>
                <th className="px-6 py-3">Descripción</th>
                <th className="px-6 py-3 text-center">Estado</th>
                <th className="px-6 py-3 text-right">Acciones</th>
              </tr>
            </thead>
            <tbody>
              {centros.map(c => (
                <tr key={c.id} className="bg-white border-b hover:bg-gray-50">
                  <td className="px-6 py-4">
                    <span className="font-mono text-xs bg-indigo-50 text-indigo-700 px-2 py-1 rounded font-semibold">
                      {c.codigo}
                    </span>
                  </td>
                  <td className="px-6 py-4 font-medium text-gray-900">{c.nombre}</td>
                  <td className="px-6 py-4 text-gray-500 max-w-xs truncate">{c.descripcion || '—'}</td>
                  <td className="px-6 py-4 text-center">
                    {hasPermiso('centros_costo', 'editar') ? (
                      <button
                        onClick={() => handleToggleActivo(c)}
                        className={`inline-flex items-center px-2 py-1 rounded-full text-xs font-medium transition-colors ${
                          c.activo ? 'bg-green-100 text-green-700 hover:bg-green-200' : 'bg-gray-100 text-gray-500 hover:bg-gray-200'
                        }`}
                        title={c.activo ? 'Clic para desactivar' : 'Clic para activar'}
                      >
                        {c.activo ? (
                          <><ToggleRight className="w-3.5 h-3.5 mr-1" />Activo</>
                        ) : (
                          <><ToggleLeft className="w-3.5 h-3.5 mr-1" />Inactivo</>
                        )}
                      </button>
                    ) : (
                      <span className={`inline-flex items-center px-2 py-1 rounded-full text-xs font-medium ${
                        c.activo ? 'bg-green-100 text-green-700' : 'bg-gray-100 text-gray-500'
                      }`}>
                        {c.activo ? 'Activo' : 'Inactivo'}
                      </span>
                    )}
                  </td>
                  <td className="px-6 py-4 text-right space-x-3">
                    {hasPermiso('centros_costo', 'editar') && (
                      <button
                        onClick={() => handleOpenModal(c)}
                        className="text-indigo-500 hover:text-indigo-800"
                        title="Editar"
                      >
                        <Edit2 className="w-4 h-4 inline" />
                      </button>
                    )}
                    {hasPermiso('centros_costo', 'eliminar') && (
                      <button
                        onClick={() => handleDelete(c.id)}
                        className="text-red-500 hover:text-red-800"
                        title="Eliminar"
                      >
                        <Trash2 className="w-4 h-4 inline" />
                      </button>
                    )}
                  </td>
                </tr>
              ))}
              {centros.length === 0 && (
                <tr>
                  <td colSpan={5} className="px-6 py-10 text-center text-gray-400">
                    <DollarSign className="w-8 h-8 mx-auto mb-2 opacity-30" />
                    No hay centros de costo registrados. Crea el primero.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      )}

      {/* ─── TAB: REPORTE ─── */}
      {activeTab === 'REPORTE' && (
        <div className="space-y-5">
          {/* Selector */}
          <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-5">
            <label htmlFor="centro-costo-reporte" className="block text-sm font-medium text-gray-700 mb-2">Seleccionar Centro de Costo</label>
            <Select
              value={selectedCentro || null}
              onValueChange={value => setSelectedCentro(value == null ? '' : String(value))}
              items={[
                { value: null, label: '— Seleccione un centro —' },
                ...centros.filter(centro => centro.activo).map(centro => ({
                  value: String(centro.id),
                  label: `${centro.codigo} — ${centro.nombre}`,
                })),
              ]}
             >
              <SelectTrigger id="centro-costo-reporte" className="max-w-md"><SelectValue placeholder="— Seleccione un centro —" /></SelectTrigger>
              <SelectContent>
                <SelectItem value={null}>— Seleccione un centro —</SelectItem>
                {centros.filter(centro => centro.activo).map(centro => (
                  <SelectItem key={centro.id} value={String(centro.id)}>{centro.codigo} — {centro.nombre}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>

          {/* Summary cards */}
          {selectedCentro && (
            <>
              <div className="grid grid-cols-3 gap-4">
                <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-5">
                  <p className="text-xs text-gray-500 mb-1">Movimientos</p>
                  <p className="text-2xl font-bold text-gray-900">{movimientos.length}</p>
                  <p className="text-xs text-gray-400 mt-1">{centroSeleccionado?.nombre}</p>
                </div>
                <div className="bg-blue-50 rounded-xl shadow-sm border border-blue-100 p-5">
                  <div className="flex items-center justify-between mb-1">
                    <p className="text-xs text-blue-600 font-medium">Total Entradas</p>
                    <TrendingUp className="w-4 h-4 text-blue-500" />
                  </div>
                  <p className="text-2xl font-bold text-blue-700">
                    S/ {totalEntradas.toLocaleString('es-PE', { minimumFractionDigits: 2 })}
                  </p>
                </div>
                <div className="bg-red-50 rounded-xl shadow-sm border border-red-100 p-5">
                  <div className="flex items-center justify-between mb-1">
                    <p className="text-xs text-red-600 font-medium">Total Salidas</p>
                    <TrendingDown className="w-4 h-4 text-red-500" />
                  </div>
                  <p className="text-2xl font-bold text-red-700">
                    S/ {totalSalidas.toLocaleString('es-PE', { minimumFractionDigits: 2 })}
                  </p>
                </div>
              </div>

              {/* Detail table */}
              <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
                <div className="px-6 py-4 border-b border-gray-100 bg-gray-50">
                  <h3 className="text-sm font-semibold text-gray-700">Detalle de Movimientos</h3>
                </div>
                {loadingReport ? (
                  <div className="py-16 text-center text-gray-400">Cargando...</div>
                ) : (
                  <div className="overflow-x-auto">
                    <table className="w-full text-left text-sm text-gray-500">
                      <thead className="text-xs text-gray-700 uppercase bg-gray-50">
                        <tr>
                          <th className="px-4 py-3">Fecha</th>
                          <th className="px-4 py-3">Operación</th>
                          <th className="px-4 py-3">Producto</th>
                          <th className="px-4 py-3">Tercero</th>
                          <th className="px-4 py-3">Área</th>
                          <th className="px-4 py-3">Proyecto</th>
                          <th className="px-4 py-3 text-right">Cant.</th>
                          <th className="px-4 py-3 text-right">C.U.</th>
                          <th className="px-4 py-3 text-right">Total</th>
                        </tr>
                      </thead>
                      <tbody>
                        {movimientos.map((m, i) => (
                          <tr key={i} className="border-b hover:bg-gray-50">
                            <td className="px-4 py-3 whitespace-nowrap">{new Date(m.fecha).toLocaleDateString('es-PE')}</td>
                            <td className="px-4 py-3">
                              <span className={`px-2 py-0.5 rounded-full text-xs font-medium ${
                                m.tipo_operacion === 'ENTRADA' ? 'bg-blue-100 text-blue-700' : 'bg-red-100 text-red-700'
                              }`}>
                                {m.codigo_operacion_sunat} – {m.tipo_operacion}
                              </span>
                            </td>
                            <td className="px-4 py-3">
                              <span className="font-medium text-gray-800">{m.producto_codigo}</span>
                              <span className="text-gray-400 text-xs block">{m.producto_nombre}</span>
                            </td>
                            <td className="px-4 py-3 text-gray-600">{m.tercero_nombre || '—'}</td>
                            <td className="px-4 py-3 text-gray-500 text-xs">{m.area_nombre || '—'}</td>
                            <td className="px-4 py-3 text-gray-500 text-xs">{m.proyecto_nombre || '—'}</td>
                            <td className="px-4 py-3 text-right font-medium">{Number(m.cantidad)}</td>
                            <td className="px-4 py-3 text-right">{Number(m.costo_unitario).toFixed(4)}</td>
                            <td className={`px-4 py-3 text-right font-semibold ${
                              m.tipo_operacion === 'ENTRADA' ? 'text-blue-700' : 'text-red-700'
                            }`}>
                              {m.tipo_operacion === 'SALIDA' ? '-' : ''}
                              S/ {Math.abs(Number(m.costo_total)).toFixed(2)}
                            </td>
                          </tr>
                        ))}
                        {movimientos.length === 0 && (
                          <tr>
                            <td colSpan={9} className="px-4 py-10 text-center text-gray-400">
                              No hay movimientos para este centro de costo.
                            </td>
                          </tr>
                        )}
                      </tbody>
                      {movimientos.length > 0 && (
                        <tfoot className="bg-gray-50 font-semibold text-gray-700 text-sm">
                          <tr>
                            <td colSpan={8} className="px-4 py-3 text-right">Neto (Entradas − Salidas):</td>
                            <td className={`px-4 py-3 text-right text-base font-bold ${
                              totalEntradas - totalSalidas >= 0 ? 'text-green-700' : 'text-red-700'
                            }`}>
                              S/ {(totalEntradas - totalSalidas).toLocaleString('es-PE', { minimumFractionDigits: 2 })}
                            </td>
                          </tr>
                        </tfoot>
                      )}
                    </table>
                  </div>
                )}
              </div>
            </>
          )}

          {!selectedCentro && (
            <div className="bg-white rounded-xl shadow-sm border border-gray-100 py-20 text-center">
              <DollarSign className="w-10 h-10 mx-auto text-gray-300 mb-3" />
              <p className="text-gray-400 text-sm">Selecciona un centro de costo para ver su reporte</p>
            </div>
          )}
        </div>
      )}

      {/* ─── MODAL: CREAR / EDITAR ─── */}
      <Dialog open={showModal} onOpenChange={(open) => { if (!open) handleCloseModal(); }}>
          <DialogContent className="max-w-md">
            <DialogHeader>
              <DialogTitle className="flex items-center gap-2">
                <DollarSign className="size-5 text-indigo-600" aria-hidden="true" />
                {editingId ? 'Editar Centro de Costo' : 'Nuevo Centro de Costo'}
              </DialogTitle>
              <DialogDescription className="sr-only">Formulario para crear o editar un centro de costo.</DialogDescription>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Código <span className="text-red-500">*</span>
                  </label>
                  <input
                    required
                    type="text"
                    placeholder="ej. CC-001"
                    value={formData.codigo}
                    onChange={e => setFormData({ ...formData, codigo: e.target.value.toUpperCase() })}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-indigo-500 font-mono uppercase"
                    maxLength={20}
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Nombre <span className="text-red-500">*</span>
                  </label>
                  <input
                    required
                    type="text"
                    placeholder="ej. Administración"
                    value={formData.nombre}
                    onChange={e => setFormData({ ...formData, nombre: e.target.value })}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-indigo-500"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Descripción</label>
                <textarea
                  rows={3}
                  placeholder="Descripción opcional del centro de costo..."
                  value={formData.descripcion}
                  onChange={e => setFormData({ ...formData, descripcion: e.target.value })}
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-indigo-500 resize-none"
                />
              </div>
              <DialogFooter className="mt-2">
                <button
                  type="button"
                  onClick={handleCloseModal}
                  className="inline-flex min-h-10 items-center justify-center rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 transition-colors hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2"
                >
                  Cancelar
                </button>
                <button
                  type="submit"
                  className="inline-flex min-h-10 items-center justify-center rounded-md bg-indigo-600 px-4 text-sm font-medium text-white transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2"
                >
                  {editingId ? 'Guardar Cambios' : 'Crear Centro'}
                </button>
              </DialogFooter>
            </form>
          </DialogContent>
      </Dialog>
      {confirmDialog}
    </div>
  );
}
