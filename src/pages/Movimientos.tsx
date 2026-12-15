import React, { useState, useEffect } from 'react';
import { useSearchParams } from 'react-router-dom';
import { Plus, CheckCircle, XCircle, Edit2, Trash2, FileText, Upload, Printer, Download, RefreshCw } from 'lucide-react';
import * as XLSX from 'xlsx';
import SearchableSelect from '../components/SearchableSelect';
import ManageOptionsModal from '../components/ManageOptionsModal';
import { useAuth, authFetch } from '../contexts/AuthContext';
import { useRealtimeRevision } from '../contexts/RealtimeContext';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '../components/ui/dialog';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '../components/ui/select';
import { nextProductCode, validProductNumber, formatProductNumber } from '../lib/product-codes';
import { useConfirmDialog } from '../hooks/use-confirm-dialog';
import { useNotice } from '../contexts/NoticeContext';

type MovimientosTab = 'REGISTRAR' | 'HISTORIAL' | 'SOLICITUDES_ANULACION';

interface SolicitudAnulacion {
  id: number;
  fecha: string | null;
  tipo_operacion: string;
  tipo_comprobante: string | null;
  serie_comprobante: string | null;
  numero_comprobante: string | null;
  observaciones: string | null;
  tercero_nombre: string | null;
  tercero_documento: string | null;
  usuario_nombre: string | null;
  area_nombre: string | null;
  proyecto_nombre: string | null;
  centro_costo_nombre: string | null;
  detalles: {
    id: number;
    cantidad: number;
    producto_codigo: string | null;
    producto_nombre: string | null;
    unidad_medida: string | null;
    centro_costo_nombre: string | null;
    proyecto_nombre: string | null;
  }[];
}

function formatMovementDate(value: string | null): string {
  if (!value) return 'Sin fecha';
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? 'Sin fecha'
    : date.toLocaleString('es-PE', { dateStyle: 'medium', timeStyle: 'short' });
}

export default function Movimientos() {
  const { hasPermiso, usuario } = useAuth();
  const productosRevision = useRealtimeRevision('productos');
  const movimientosRevision = useRealtimeRevision('movimientos');
  const { confirm, confirmDialog } = useConfirmDialog();
  const { notify } = useNotice();
  const [searchParams, setSearchParams] = useSearchParams();
  const isSuperAdmin = usuario?.roles?.some((r: any) => r.nombre === 'SUPER_ADMIN') || false;
  const [activeTab, setActiveTab] = useState<MovimientosTab>(() =>
    searchParams.get('tab') === 'solicitudes-anulacion' && isSuperAdmin
      ? 'SOLICITUDES_ANULACION'
      : hasPermiso('movimientos', 'crear') ? 'REGISTRAR' : 'HISTORIAL',
  );
  const [productos, setProductos] = useState<any[]>([]);
  const [tiposExistencia, setTiposExistencia] = useState<any[]>([]);
  const [codigosBase, setCodigosBase] = useState<any[]>([]);
  const [terceros, setTerceros] = useState<any[]>([]);
  const [areas, setAreas] = useState<any[]>([]);
  const [proyectos, setProyectos] = useState<any[]>([]);
  const [centrosCosto, setCentrosCosto] = useState<any[]>([]);
  const [tiposComprobante, setTiposComprobante] = useState<any[]>([]);
  const [tiposOperacion, setTiposOperacion] = useState<any[]>([]);
  const [historial, setHistorial] = useState<any[]>([]);
  const [solicitudesAnulacion, setSolicitudesAnulacion] = useState<SolicitudAnulacion[]>([]);
  const [isLoadingSolicitudes, setIsLoadingSolicitudes] = useState(false);
  const [solicitudesError, setSolicitudesError] = useState('');
  const [editingId, setEditingId] = useState<number | null>(null);
  const [manageModal, setManageModal] = useState<{
    isOpen: boolean;
    type: 'AREA' | 'PROYECTO' | 'COMPROBANTE';
    title: string;
    items: any[];
  } | null>(null);
  const [showPreviewModal, setShowPreviewModal] = useState(false);
  const [isViewOnlyPrint, setIsViewOnlyPrint] = useState(false);
  const [showQuickProductModal, setShowQuickProductModal] = useState(false);
  const [quickProductTargetIndex, setQuickProductTargetIndex] = useState<number | null>(null);
  const [savingQuickProduct, setSavingQuickProduct] = useState(false);
  const [quickProduct, setQuickProduct] = useState({ es_activo: false, nombre: '', codigo_existencia_sunat: '', codigo_base_id: '', codigo_correlativo: '' });

  const initialDetalle = {
    producto_id: '',
    producto_nombre: '',
    centro_costo_id: '',
    centro_costo_nombre: '',
    proyecto_id: '',
    proyecto_nombre: '',
    cantidad: '',
    precio_unitario: '',
    porcentaje_descuento: '0',
    porcentaje_impuesto: '18',
    incluye_igv: false
  };

  const initialForm = {
    tipo_operacion: 'ENTRADA',
    codigo_operacion_sunat: '02',
    tipo_comprobante: '01',
    serie_comprobante: '',
    numero_comprobante: '',
    observaciones: '',
    tercero_id: '',
    area_id: '',
    proyecto_id: '',
    centro_costo_id: '',
    documento_pdf: '',
    moneda: 'PEN',
    tipo_cambio: '1.00',
    detalles: [{ ...initialDetalle }]
  };

  const quickProductBase = codigosBase.find((base) => String(base.id) === quickProduct.codigo_base_id);
  const sugerirCorrelativo = (id: string) => {
    const base = codigosBase.find(item => String(item.id) === id);
    return base ? nextProductCode(base.codigo, productos).slice(base.codigo.length) : '';
  };

  const [formData, setFormData] = useState(initialForm);
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [isUploading, setIsUploading] = useState(false);

  const closePreviewModal = () => {
    setShowPreviewModal(false);
    if (isViewOnlyPrint) {
      setIsViewOnlyPrint(false);
      setFormData(initialForm);
    }
  };

  const handleOperacionSunatChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const code = e.target.value;
    const tipoOp = tiposOperacion.find(t => t.codigo_sunat === code);
    let tipo = tipoOp ? tipoOp.tipo_movimiento : 'ENTRADA';
    
    setFormData(prev => {
      const isAutoFill = code === '08' || code === '01';
      const updatedDetalles = isAutoFill ? prev.detalles.map(det => {
        const prod = productos.find(p => p.id.toString() === det.producto_id);
        return prod ? { 
          ...det, 
          cantidad: code === '08' ? (prod.stock_actual || 0).toString() : det.cantidad,
          precio_unitario: (prod.costo_promedio || 0).toString() 
        } : det;
      }) : prev.detalles;

      return {
        ...prev,
        codigo_operacion_sunat: code,
        tipo_operacion: tipo,
        tercero_id: '',
        detalles: updatedDetalles
      };
    });
  };

  const fetchHistorial = () => {
    authFetch('/api/movimientos')
      .then(res => res.json())
      .then(data => setHistorial(data));
  };

  const fetchSolicitudesAnulacion = async () => {
    if (!isSuperAdmin) return;
    setIsLoadingSolicitudes(true);
    setSolicitudesError('');
    try {
      const res = await authFetch('/api/movimientos/solicitudes-anulacion');
      const data = await res.json();
      if (res.ok) {
        setSolicitudesAnulacion(Array.isArray(data) ? data : []);
        return;
      }

      if (res.status !== 400 || data?.error !== 'ID inválido') {
        throw new Error(data?.error || 'No se pudieron cargar las solicitudes.');
      }

      // Older running backends route this static path through /:id. Fall back to
      // the existing list and detail endpoints so the review tab still works.
      const [movementsResponse, detailsResponse] = await Promise.all([
        authFetch('/api/movimientos'),
        authFetch('/api/movimientos/detalles'),
      ]);
      const [movements, allDetails] = await Promise.all([
        movementsResponse.json(),
        detailsResponse.json(),
      ]);
      if (!movementsResponse.ok) {
        throw new Error(movements?.error || 'No se pudo cargar el historial de movimientos.');
      }
      if (!detailsResponse.ok) {
        throw new Error(allDetails?.error || 'No se pudieron cargar los detalles de movimientos.');
      }

      const requests = (Array.isArray(movements) ? movements : [])
        .filter((movement: any) => movement.estado === 'SOLICITUD_ANULACION')
        .map((movement: any) => ({
          ...movement,
          usuario_nombre: movement.usuario_nombre || null,
          tercero_documento: movement.tercero_documento || null,
          detalles: (Array.isArray(allDetails) ? allDetails : [])
            .filter((detail: any) => Number(detail.id) === Number(movement.id))
            .map((detail: any, index: number) => ({
              id: index,
              cantidad: Number(detail.cantidad) || 0,
              producto_codigo: detail.producto_codigo || null,
              producto_nombre: detail.producto_nombre || null,
              unidad_medida: null,
              centro_costo_nombre: detail.centro_costo_nombre || null,
              proyecto_nombre: detail.proyecto_nombre || null,
            })),
        }));
      setSolicitudesAnulacion(requests);
    } catch (error: any) {
      setSolicitudesError(error.message || 'No se pudieron cargar las solicitudes.');
    } finally {
      setIsLoadingSolicitudes(false);
    }
  };

  const selectTab = (tab: MovimientosTab) => {
    setActiveTab(tab);
    setSearchParams(currentParams => {
      const nextParams = new URLSearchParams(currentParams);
      if (tab === 'SOLICITUDES_ANULACION') nextParams.set('tab', 'solicitudes-anulacion');
      else nextParams.delete('tab');
      return nextParams;
    }, { replace: true });
  };

  const visibleTabs: MovimientosTab[] = [
    ...(hasPermiso('movimientos', 'crear') ? ['REGISTRAR' as const] : []),
    'HISTORIAL',
    ...(isSuperAdmin ? ['SOLICITUDES_ANULACION' as const] : []),
  ];
  const tabIds: Record<MovimientosTab, string> = {
    REGISTRAR: 'movimientos-registrar-tab',
    HISTORIAL: 'movimientos-historial-tab',
    SOLICITUDES_ANULACION: 'movimientos-solicitudes-tab',
  };
  const handleTabKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
    const currentIndex = visibleTabs.indexOf(activeTab);
    let nextIndex = currentIndex;
    if (event.key === 'ArrowRight') nextIndex = (currentIndex + 1) % visibleTabs.length;
    else if (event.key === 'ArrowLeft') nextIndex = (currentIndex - 1 + visibleTabs.length) % visibleTabs.length;
    else if (event.key === 'Home') nextIndex = 0;
    else if (event.key === 'End') nextIndex = visibleTabs.length - 1;
    else return;

    event.preventDefault();
    const nextTab = visibleTabs[nextIndex];
    selectTab(nextTab);
    document.getElementById(tabIds[nextTab])?.focus();
  };

  const handleExportExcel = () => {
    if (historial.length === 0) {
      notify('No hay movimientos en el historial para exportar.', 'info');
      return;
    }

    const wsData = historial.map(mov => ({
      ID: mov.id,
      Fecha: new Date(mov.fecha).toLocaleString(),
      Operacion: mov.tipo_operacion,
      'Código SUNAT': mov.codigo_operacion_sunat || '',
      Estado: mov.estado === 'SOLICITUD_ANULACION' ? 'PENDIENTE ANULAR' : mov.estado,
      Comprobante: mov.numero_comprobante ? `${mov.tipo_comprobante || ''} ${mov.serie_comprobante ? mov.serie_comprobante + '-' : ''}${mov.numero_comprobante}` : '-',
      Tercero: mov.tercero_nombre || '-',
      'Área': mov.area_nombre || '-',
      Proyecto: mov.proyecto_nombre || '-',
      'Centro Costo': mov.centro_costo_nombre || '-',
      Moneda: mov.moneda || 'PEN',
      'Tipo Cambio': Number(mov.tipo_cambio) || 1.0,
      Observaciones: mov.observaciones || ''
    }));

    const ws = XLSX.utils.json_to_sheet(wsData);
    
    ws['!cols'] = [
      { wch: 10 }, // ID
      { wch: 22 }, // Fecha
      { wch: 15 }, // Operacion
      { wch: 15 }, // Código SUNAT
      { wch: 18 }, // Estado
      { wch: 25 }, // Comprobante
      { wch: 35 }, // Tercero
      { wch: 20 }, // Área
      { wch: 20 }, // Proyecto
      { wch: 20 }, // Centro Costo
      { wch: 10 }, // Moneda
      { wch: 12 }, // Tipo Cambio
      { wch: 40 }  // Observaciones
    ];

    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, "Historial_Movimientos");
    
    XLSX.writeFile(wb, 'Historial_Movimientos.xlsx');
  };

  const handleExportExcelDetallado = async () => {
    try {
      const resHistorial = await authFetch('/api/movimientos');
      if (!resHistorial.ok) throw new Error('Error al obtener el historial de movimientos.');
      const cabeceras = await resHistorial.json();

      if (cabeceras.length === 0) {
        notify('No hay movimientos en el historial para exportar.', 'info');
        return;
      }

      // Fetch the details for all movements in parallel
      const detailedMovements = await Promise.all(
        cabeceras.map(async (cab: any) => {
          const resDet = await authFetch(`/api/movimientos/${cab.id}`);
          if (!resDet.ok) return { ...cab, detalles: [] };
          return resDet.json();
        })
      );

      const wsData: any[] = [];
      for (const mov of detailedMovements) {
        const terc = terceros.find(t => t.id === mov.tercero_id);
        const area = areas.find(a => a.id === mov.area_id);
        const proy = proyectos.find(p => p.id === mov.proyecto_id);
        const cc = centrosCosto.find(c => c.id === mov.centro_costo_id);

        const terceroNombre = terc ? terc.razon_social : '-';
        const terceroDocumento = terc ? terc.documento_identidad : '-';
        const areaNombre = area ? area.nombre : '-';
        const proyNombre = proy ? proy.nombre : '-';
        const ccNombre = cc ? cc.nombre : '-';

        if (!mov.detalles || mov.detalles.length === 0) {
          wsData.push({
            'NRO DE REG': mov.id,
            'FECHA DE REGISTRO': new Date(mov.fecha).toLocaleDateString(),
            'TIPO DE OPERACIÓN': mov.tipo_operacion,
            'MONEDA': mov.moneda || 'PEN',
            'COMPROBANTE/DOCUMENTO': mov.tipo_comprobante || '-',
            'NRO DE C/P DOC': mov.numero_comprobante ? `${mov.serie_comprobante ? mov.serie_comprobante + '-' : ''}${mov.numero_comprobante}` : '-',
            'PROVEEDOR/TRABAJADOR': terceroNombre,
            'RUC/DNI': terceroDocumento,
            'CENTRO DE COSTO': ccNombre,
            'AREA': areaNombre,
            'PROYECTO': proyNombre,
            'CODIGO DE PRODUCTO': '-',
            'DESCRIPCION DEL PRODUCTO': '-',
            'CANTIDAD': 0,
            'VALOR UNITARIO': 0,
            'VALOR TOTAL': 0,
            'IGV': 0,
            'PRECIO': 0
          });
        } else {
          for (const det of mov.detalles) {
            const prod = productos.find(p => p.id === det.producto_id);
            const prodCodigo = prod ? prod.codigo : '-';
            const prodNombre = prod ? prod.nombre : '-';

            const valorUnitario = Number(det.costo_unitario) || 0;
            const valorTotal = Number(det.costo_total) || 0;
            const porcentajeImpuesto = Number(det.porcentaje_impuesto) || 0;
            const igv = Number((valorTotal * (porcentajeImpuesto / 100)).toFixed(2));
            const precio = Number((valorTotal + igv).toFixed(2));

            wsData.push({
              'NRO DE REG': mov.id,
              'FECHA DE REGISTRO': new Date(mov.fecha).toLocaleDateString(),
              'TIPO DE OPERACIÓN': mov.tipo_operacion,
              'MONEDA': mov.moneda || 'PEN',
              'COMPROBANTE/DOCUMENTO': mov.tipo_comprobante || '-',
              'NRO DE C/P DOC': mov.numero_comprobante ? `${mov.serie_comprobante ? mov.serie_comprobante + '-' : ''}${mov.numero_comprobante}` : '-',
              'PROVEEDOR/TRABAJADOR': terceroNombre,
              'RUC/DNI': terceroDocumento,
              'CENTRO DE COSTO': ccNombre,
              'AREA': areaNombre,
              'PROYECTO': proyNombre,
              'CODIGO DE PRODUCTO': prodCodigo,
              'DESCRIPCION DEL PRODUCTO': prodNombre,
              'CANTIDAD': Number(det.cantidad) || 0,
              'VALOR UNITARIO': valorUnitario,
              'VALOR TOTAL': valorTotal,
              'IGV': igv,
              'PRECIO': precio
            });
          }
        }
      }

      const ws = XLSX.utils.json_to_sheet(wsData);
      
      ws['!cols'] = [
        { wch: 12 }, // NRO DE REG
        { wch: 20 }, // FECHA DE REGISTRO
        { wch: 18 }, // TIPO DE OPERACIÓN
        { wch: 10 }, // MONEDA
        { wch: 22 }, // COMPROBANTE/DOCUMENTO
        { wch: 18 }, // NRO DE C/P DOC
        { wch: 30 }, // PROVEEDOR/TRABAJADOR
        { wch: 15 }, // RUC/DNI
        { wch: 20 }, // CENTRO DE COSTO
        { wch: 15 }, // AREA
        { wch: 15 }, // PROYECTO
        { wch: 18 }, // CODIGO DE PRODUCTO
        { wch: 30 }, // DESCRIPCION DEL PRODUCTO
        { wch: 12 }, // CANTIDAD
        { wch: 15 }, // VALOR UNITARIO
        { wch: 15 }, // VALOR TOTAL
        { wch: 12 }, // IGV
        { wch: 12 }  // PRECIO
      ];

      const wb = XLSX.utils.book_new();
      XLSX.utils.book_append_sheet(wb, ws, "Hoja1");
      
      XLSX.writeFile(wb, 'Historial_Movimientos_Detallado.xlsx');
    } catch (error: any) {
      console.error(error);
      notify('Error al exportar excel detallado: ' + error.message, 'error');
    }
  };

  useEffect(() => {
    authFetch('/api/productos')
      .then(res => res.json())
      .then(data => setProductos(data));
    authFetch('/api/tipos-existencia')
      .then(res => res.json())
      .then(data => setTiposExistencia(Array.isArray(data) ? data : []));
    authFetch('/api/codigos-producto')
      .then(res => res.json())
      .then(data => setCodigosBase(Array.isArray(data) ? data.filter((base: any) => base.estado === true) : []));
    authFetch('/api/terceros')
      .then(res => res.json())
      .then(data => setTerceros(data));
    authFetch('/api/areas')
      .then(res => res.json())
      .then(data => setAreas(data));
    authFetch('/api/proyectos')
      .then(res => res.json())
      .then(data => setProyectos(data));
    authFetch('/api/centros-costo')
      .then(res => res.json())
      .then(data => setCentrosCosto(data.filter((c: any) => c.activo)));
    authFetch('/api/tipos-comprobante')
      .then(res => res.json())
      .then(data => setTiposComprobante(data));
    authFetch('/api/tipos-operacion')
      .then(res => res.json())
      .then(data => setTiposOperacion(data));
    fetchHistorial();
  }, []);

  useEffect(() => {
    if (productosRevision > 0) {
      authFetch('/api/productos').then(res => res.json()).then(data => setProductos(data));
    }
  }, [productosRevision]);

  useEffect(() => {
    if (isSuperAdmin) fetchSolicitudesAnulacion();
  }, [isSuperAdmin]);

  useEffect(() => {
    if (movimientosRevision === 0) return;
    fetchHistorial();
    if (isSuperAdmin) void fetchSolicitudesAnulacion();
  }, [isSuperAdmin, movimientosRevision]);

  useEffect(() => {
    if (searchParams.get('tab') === 'solicitudes-anulacion' && isSuperAdmin) {
      setActiveTab('SOLICITUDES_ANULACION');
    }
  }, [isSuperAdmin, searchParams]);
  const handleSubmit = async (e: React.FormEvent, estado: string) => {
    e.preventDefault();
    try {
      let documento_pdf = formData.documento_pdf;

      // Handle file upload if present
      if (selectedFile) {
        setIsUploading(true);
        const fileData = new FormData();
        fileData.append('documento', selectedFile);
        
        const uploadRes = await authFetch('/api/upload-comprobante', {
          method: 'POST',
          body: fileData
        });

        if (uploadRes.ok) {
          const uploadInfo = await uploadRes.json();
          documento_pdf = uploadInfo.path;
        } else {
          const uploadErr = await uploadRes.json();
          throw new Error(uploadErr.error || 'Error al subir el archivo PDF');
        }
      }

      const payload = {
        tipo_operacion: formData.tipo_operacion,
        codigo_operacion_sunat: formData.codigo_operacion_sunat,
        tipo_comprobante: formData.tipo_comprobante,
        serie_comprobante: formData.serie_comprobante,
        numero_comprobante: formData.numero_comprobante,
        observaciones: formData.observaciones,
        tercero_id: formData.tercero_id ? Number(formData.tercero_id) : null,
        area_id: null,
        proyecto_id: null,
        centro_costo_id: null,
        documento_pdf,
        moneda: formData.moneda,
        tipo_cambio: Number(formData.tipo_cambio) || 1,
        estado,
        detalles: formData.detalles.map(det => {
          const rawPrice = Number(det.precio_unitario) || 0;
          const impP = Number(det.porcentaje_impuesto) || 0;
          const finalPrice = det.incluye_igv ? (rawPrice / (1 + impP / 100)) : rawPrice;
          return {
            producto_id: Number(det.producto_id),
            centro_costo_id: det.centro_costo_id ? Number(det.centro_costo_id) : null,
            proyecto_id: det.proyecto_id ? Number(det.proyecto_id) : null,
            cantidad: Number(det.cantidad),
            precio_unitario: Number(finalPrice.toFixed(4)),
            porcentaje_descuento: Number(det.porcentaje_descuento) || 0,
            porcentaje_impuesto: Number(det.porcentaje_impuesto) || 0
          };
        })
      };

      const url = editingId ? `/api/movimientos/${editingId}` : '/api/movimientos';
      const method = editingId ? 'PUT' : 'POST';

      const res = await authFetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      
      setIsUploading(false);
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error);
      }

      setFormData(initialForm);
      setSelectedFile(null);
      setEditingId(null);
      notify(`Movimiento ${estado.toLowerCase()} con éxito`, 'success');
      fetchHistorial();
      fetchSolicitudesAnulacion();
      selectTab('HISTORIAL');
      return true;
    } catch (error: any) {
      console.error(error);
      notify('Error al guardar movimiento: ' + error.message, 'error');
      return false;
    }
  };

  const handleEditDraft = async (id: number) => {
    try {
      const res = await authFetch(`/api/movimientos/${id}`);
      if (!res.ok) throw new Error('No se pudo cargar el movimiento');
      const mov = await res.json();
      
      setFormData({
        tipo_operacion: mov.tipo_operacion || 'ENTRADA',
        codigo_operacion_sunat: mov.codigo_operacion_sunat || '02',
        tipo_comprobante: mov.tipo_comprobante || '01',
        serie_comprobante: mov.serie_comprobante || '',
        numero_comprobante: mov.numero_comprobante || '',
        observaciones: mov.observaciones || '',
        tercero_id: mov.tercero_id ? mov.tercero_id.toString() : '',
        area_id: mov.area_id ? mov.area_id.toString() : '',
        proyecto_id: mov.proyecto_id ? mov.proyecto_id.toString() : '',
        centro_costo_id: mov.centro_costo_id ? mov.centro_costo_id.toString() : '',
        documento_pdf: mov.documento_pdf || '',
        moneda: mov.moneda || 'PEN',
        tipo_cambio: (mov.tipo_cambio || 1).toString(),
        detalles: mov.detalles.map((d: any) => ({
          producto_id: d.producto_id?.toString() || '',
          producto_nombre: d.producto_nombre || d.producto?.nombre || '',
          centro_costo_id: (d.centro_costo_id ?? mov.centro_costo_id)?.toString() || '',
          centro_costo_nombre: d.centro_costo || '',
          proyecto_id: (d.proyecto_id ?? mov.proyecto_id)?.toString() || '',
          proyecto_nombre: d.proyecto || '',
          cantidad: d.cantidad.toString(),
          precio_unitario: d.precio_unitario.toString(),
          porcentaje_descuento: d.porcentaje_descuento.toString(),
          porcentaje_impuesto: d.porcentaje_impuesto.toString(),
          incluye_igv: false
        }))
      });
      setEditingId(mov.id);
      selectTab('REGISTRAR');
    } catch (error: any) {
      notify(error.message, 'error');
    }
  };

  const handleViewPrint = async (id: number) => {
    try {
      const res = await authFetch(`/api/movimientos/${id}`);
      if (!res.ok) throw new Error('No se pudo cargar el movimiento');
      const mov = await res.json();
      
      setFormData({
        tipo_operacion: mov.tipo_operacion || 'ENTRADA',
        codigo_operacion_sunat: mov.codigo_operacion_sunat || '02',
        tipo_comprobante: mov.tipo_comprobante || '01',
        serie_comprobante: mov.serie_comprobante || '',
        numero_comprobante: mov.numero_comprobante || '',
        observaciones: mov.observaciones || '',
        tercero_id: mov.tercero_id ? mov.tercero_id.toString() : '',
        area_id: mov.area_id ? mov.area_id.toString() : '',
        proyecto_id: mov.proyecto_id ? mov.proyecto_id.toString() : '',
        centro_costo_id: mov.centro_costo_id ? mov.centro_costo_id.toString() : '',
        documento_pdf: mov.documento_pdf || '',
        moneda: mov.moneda || 'PEN',
        tipo_cambio: (mov.tipo_cambio || 1).toString(),
        detalles: mov.detalles.map((d: any) => ({
          producto_id: d.producto_id?.toString() || '',
          producto_nombre: d.producto_nombre || d.producto?.nombre || '',
          centro_costo_id: (d.centro_costo_id ?? mov.centro_costo_id)?.toString() || '',
          centro_costo_nombre: d.centro_costo || '',
          proyecto_id: (d.proyecto_id ?? mov.proyecto_id)?.toString() || '',
          proyecto_nombre: d.proyecto || '',
          cantidad: d.cantidad.toString(),
          precio_unitario: d.precio_unitario.toString(),
          porcentaje_descuento: d.porcentaje_descuento.toString(),
          porcentaje_impuesto: d.porcentaje_impuesto.toString(),
          incluye_igv: false
        }))
      });
      setIsViewOnlyPrint(true);
      setShowPreviewModal(true);
    } catch (error: any) {
      notify(error.message, 'error');
    }
  };

  const cambiarEstado = async (id: number, nuevoEstado: string) => {
    const actionText = nuevoEstado === 'SOLICITUD_ANULACION' ? 'solicitar la anulación de' : 
                       nuevoEstado === 'ANULADO' ? 'aprobar anulación / anular' : 
                       nuevoEstado === 'CONFIRMADO' ? 'rechazar anulación / confirmar' : nuevoEstado.toLowerCase();
    const confirmed = await confirm({
      title: 'Confirmar cambio de estado',
      description: `¿Estás seguro de que deseas ${actionText} este movimiento?`,
      confirmLabel: 'Continuar',
      destructive: nuevoEstado === 'ANULADO',
    });
    if (!confirmed) return;
    try {
      const res = await authFetch(`/api/movimientos/${id}/estado`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ estado: nuevoEstado })
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error);
      }
      
      if (nuevoEstado === 'SOLICITUD_ANULACION') {
        notify('La solicitud de anulación ha sido enviada y está pendiente de aprobación por el administrador.', 'success');
      } else {
        notify(`Movimiento ${nuevoEstado.toLowerCase()} con éxito`, 'success');
      }
      
      fetchHistorial();
      fetchSolicitudesAnulacion();
    } catch (error: any) {
      console.error(error);
      notify('Error al cambiar estado: ' + error.message, 'error');
    }
  };

  const agregarDetalle = () => {
    setFormData({ ...formData, detalles: [...formData.detalles, { ...initialDetalle }] });
  };

  const quitarDetalle = (index: number) => {
    if (formData.detalles.length > 1) {
      const newDetalles = formData.detalles.filter((_, i) => i !== index);
      setFormData({ ...formData, detalles: newDetalles });
    }
  };

  const actualizarDetalle = (index: number, field: string, value: any) => {
    const newDetalles = [...formData.detalles];
    let newValue = value;

    // Special logic for Operation 08 (Salidas) and 01 (Venta)
    if (field === 'producto_id' && (formData.codigo_operacion_sunat === '08' || formData.codigo_operacion_sunat === '01')) {
      const prod = productos.find(p => p.id.toString() === value);
      if (prod) {
        // Pre-load with stock (only for 08) and average cost
        newDetalles[index] = { 
          ...newDetalles[index], 
          producto_id: value,
          cantidad: formData.codigo_operacion_sunat === '08' ? (prod.stock_actual || 0).toString() : newDetalles[index].cantidad,
          precio_unitario: (prod.costo_promedio || 0).toString()
        };
        setFormData({ ...formData, detalles: newDetalles });
        return;
      }
    }

    if (field === 'cantidad' && formData.tipo_operacion === 'SALIDA') {
      const prodId = newDetalles[index].producto_id;
      const prod = productos.find(p => p.id.toString() === prodId);
      if (prod) {
        const stock = Number(prod.stock_actual) || 0;
        if (Number(value) > stock) {
          newValue = stock.toString();
        }
      }
    }

    newDetalles[index] = { ...newDetalles[index], [field]: newValue };
    setFormData({ ...formData, detalles: newDetalles });
  };

  const abrirAltaRapidaProducto = (index: number, nombre: string) => {
    const tipoPredeterminado = tiposExistencia.find((tipo) => tipo.codigo_sunat === '01') ?? tiposExistencia[0];
    const codigoBasePredeterminado = codigosBase[0];
    setQuickProductTargetIndex(index);
    setQuickProduct({
      es_activo: false,
      nombre,
      codigo_existencia_sunat: tipoPredeterminado?.codigo_sunat ?? '',
      codigo_base_id: codigoBasePredeterminado ? String(codigoBasePredeterminado.id) : '',
      codigo_correlativo: sugerirCorrelativo(String(codigoBasePredeterminado?.id ?? '')),
    });
    setShowQuickProductModal(true);
  };

  const guardarProductoRapido = async (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const tipoExistencia = tiposExistencia.find((tipo) => tipo.codigo_sunat === quickProduct.codigo_existencia_sunat);
    if (!quickProductBase || !tipoExistencia) {
      notify('Selecciona el tipo de existencia y el prefijo del código.', 'error');
      return;
    }
    if (!validProductNumber(quickProduct.codigo_correlativo.trim())) {
      notify('El correlativo debe ser un entero positivo.', 'error');
      return;
    }

    setSavingQuickProduct(true);
    try {
      const response = await authFetch('/api/movimientos/productos', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          nombre: quickProduct.nombre.trim(),
          es_activo: quickProduct.es_activo,
          codigo_base_id: Number(quickProduct.codigo_base_id),
          codigo_correlativo: formatProductNumber(quickProduct.codigo_correlativo.trim()),
          codigo_existencia_sunat: tipoExistencia.codigo_sunat,
          tipo_mercaderia: tipoExistencia.nombre,
          stock_actual: 0,
        }),
      });
      const product = await response.json();
      if (!response.ok) throw new Error(product?.error || 'No se pudo crear el producto.');
      if (quickProductTargetIndex !== null) {
        setProductos((current) => [product, ...current.filter((item) => item.id !== product.id)]);
        actualizarDetalle(quickProductTargetIndex, 'producto_id', String(product.id));
      }
      setShowQuickProductModal(false);
      setQuickProductTargetIndex(null);
      notify(`Producto ${product.codigo} agregado y seleccionado en el detalle.`, 'success');
    } catch (error: any) {
      notify(error.message || 'No se pudo crear el producto.', 'error');
    } finally {
      setSavingQuickProduct(false);
    }
  };

  const handleAddOption = async (name: string) => {
    if (!manageModal) return;
    const { type } = manageModal;
    let url = '';
    if (type === 'AREA') url = '/api/areas';
    if (type === 'PROYECTO') url = '/api/proyectos';
    if (type === 'COMPROBANTE') url = '/api/tipos-comprobante';

    const res = await authFetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ nombre: name })
    });

    if (res.ok) {
      const data = await res.json();
      if (type === 'AREA') {
        setAreas([...areas, data]);
        setFormData({ ...formData, area_id: data.id.toString() });
        setManageModal(prev => prev ? { ...prev, items: [...areas, data] } : null);
      }
      if (type === 'PROYECTO') {
        setProyectos([...proyectos, data]);
        setFormData({ ...formData, proyecto_id: data.id.toString() });
        setManageModal(prev => prev ? { ...prev, items: [...proyectos, data] } : null);
      }
      if (type === 'COMPROBANTE') {
        setTiposComprobante([...tiposComprobante, data]);
        setFormData({ ...formData, tipo_comprobante: data.codigo_sunat || data.nombre });
        setManageModal(prev => prev ? { ...prev, items: [...tiposComprobante, data] } : null);
      }
    }
  };

  const handleDeleteOption = async (id: number) => {
    if (!manageModal) return;
    const { type } = manageModal;
    let url = '';
    if (type === 'AREA') url = `/api/areas/${id}`;
    if (type === 'PROYECTO') url = `/api/proyectos/${id}`;
    if (type === 'COMPROBANTE') url = `/api/tipos-comprobante/${id}`;

    const res = await authFetch(url, { method: 'DELETE' });
    if (res.ok) {
      if (type === 'AREA') {
        const newItems = areas.filter(a => a.id !== id);
        setAreas(newItems);
        setManageModal(prev => prev ? { ...prev, items: newItems } : null);
      }
      if (type === 'PROYECTO') {
        const newItems = proyectos.filter(p => p.id !== id);
        setProyectos(newItems);
        setManageModal(prev => prev ? { ...prev, items: newItems } : null);
      }
      if (type === 'COMPROBANTE') {
        const newItems = tiposComprobante.filter(tc => tc.id !== id);
        setTiposComprobante(newItems);
        setManageModal(prev => prev ? { ...prev, items: newItems } : null);
      }
    } else {
      const data = await res.json();
      throw new Error(data.error || 'Error al eliminar');
    }
  };

  const resumen = formData.detalles.reduce((acc, det) => {
    const cant = Number(det.cantidad) || 0;
    const prec = Number(det.precio_unitario) || 0;
    const descP = Number(det.porcentaje_descuento) || 0;
    const impP = Number(det.porcentaje_impuesto) || 0;
    const inclIgv = !!det.incluye_igv;

    const precBase = inclIgv ? (prec / (1 + impP / 100)) : prec;

    const subtotalBruto = cant * precBase;
    const descuento = subtotalBruto * (descP / 100);
    const subtotalNeto = subtotalBruto - descuento;
    const impuestos = subtotalNeto * (impP / 100);
    const total = subtotalNeto + impuestos;

    return {
      bruto: acc.bruto + subtotalBruto,
      descuento: acc.descuento + descuento,
      neto: acc.neto + subtotalNeto,
      impuestos: acc.impuestos + impuestos,
      total: acc.total + total
    };
  }, { bruto: 0, descuento: 0, neto: 0, impuestos: 0, total: 0 });

  return (
    <div className="space-y-6 max-w-7xl">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold text-gray-900">Movimientos</h1>
        {activeTab === 'HISTORIAL' && (
          <div className="flex space-x-3">
            <button 
              onClick={handleExportExcel}
              className="bg-green-600 hover:bg-green-700 text-white px-4 py-2 rounded-lg flex items-center text-sm font-medium transition-colors shadow-sm"
            >
              <Download className="w-4 h-4 mr-2" />
              Exportar Excel Simple
            </button>
            <button 
              onClick={handleExportExcelDetallado}
              className="bg-emerald-600 hover:bg-emerald-700 text-white px-4 py-2 rounded-lg flex items-center text-sm font-medium transition-colors shadow-sm"
            >
              <Download className="w-4 h-4 mr-2" />
              Exportar Excel Detallado
            </button>
          </div>
        )}
      </div>

      <div className="flex flex-wrap border-b border-gray-200" role="tablist" aria-label="Secciones de movimientos" onKeyDown={handleTabKeyDown}>
        {hasPermiso('movimientos', 'crear') && (
          <button
            type="button"
            id={tabIds.REGISTRAR}
            role="tab"
            aria-selected={activeTab === 'REGISTRAR'}
            aria-controls="movimientos-registrar-panel"
            tabIndex={activeTab === 'REGISTRAR' ? 0 : -1}
            className={`py-2 px-4 font-medium text-sm border-b-2 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-blue-500 ${activeTab === 'REGISTRAR' ? 'border-blue-500 text-blue-600' : 'border-transparent text-gray-500 hover:text-gray-700'}`}
            onClick={() => selectTab('REGISTRAR')}
          >
            {editingId ? 'Editar Borrador' : 'Registrar Movimiento'}
          </button>
        )}
        <button
          type="button"
          id={tabIds.HISTORIAL}
          role="tab"
          aria-selected={activeTab === 'HISTORIAL'}
          aria-controls="movimientos-historial-panel"
          tabIndex={activeTab === 'HISTORIAL' ? 0 : -1}
          className={`py-2 px-4 font-medium text-sm border-b-2 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-blue-500 ${activeTab === 'HISTORIAL' ? 'border-blue-500 text-blue-600' : 'border-transparent text-gray-500 hover:text-gray-700'}`}
          onClick={() => {
            selectTab('HISTORIAL');
            setEditingId(null);
            setFormData(initialForm);
          }}
        >
          Historial de Movimientos
        </button>
        {isSuperAdmin && (
          <button
            type="button"
            id={tabIds.SOLICITUDES_ANULACION}
            role="tab"
            aria-selected={activeTab === 'SOLICITUDES_ANULACION'}
            aria-controls="movimientos-solicitudes-panel"
            tabIndex={activeTab === 'SOLICITUDES_ANULACION' ? 0 : -1}
            className={`inline-flex items-center gap-2 py-2 px-4 font-medium text-sm border-b-2 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-blue-500 ${activeTab === 'SOLICITUDES_ANULACION' ? 'border-blue-500 text-blue-600' : 'border-transparent text-gray-500 hover:text-gray-700'}`}
            onClick={() => selectTab('SOLICITUDES_ANULACION')}
          >
            Solicitudes de anulación
            {solicitudesAnulacion.length > 0 && (
              <span className={`rounded-full px-2 py-0.5 text-xs font-semibold ${activeTab === 'SOLICITUDES_ANULACION' ? 'bg-blue-100 text-blue-700' : 'bg-amber-100 text-amber-800'}`}>
                {solicitudesAnulacion.length}
              </span>
            )}
          </button>
        )}
      </div>

      {activeTab === 'REGISTRAR' && (
        <div id="movimientos-registrar-panel" role="tabpanel" aria-labelledby="movimientos-registrar-tab" className="bg-white rounded-xl shadow-sm border border-gray-100 p-6 w-full">
          <form className="space-y-6">
          {/* 1. Datos Generales de la Operación */}
          <div className="grid grid-cols-1 md:grid-cols-12 gap-6 bg-gray-50/50 p-5 rounded-xl border border-gray-100">
            <div className="md:col-span-6">
              <label className="block text-sm font-semibold text-gray-700 mb-1.5">Tipo de Operación</label>
              <SearchableSelect
                value={formData.codigo_operacion_sunat}
                onChange={(val) => handleOperacionSunatChange({ target: { value: val } } as any)}
                options={tiposOperacion.map(t => ({
                  value: t.codigo_sunat,
                  label: `${t.codigo_sunat} - ${t.nombre}`
                }))}
              />
              <p className="text-[10px] font-medium text-blue-600 mt-1.5 uppercase tracking-wider">
                Clasificación: {formData.tipo_operacion}
              </p>
            </div>
            <div className="md:col-span-3">
              <label className="block text-sm font-semibold text-gray-700 mb-1.5">Moneda</label>
              <SearchableSelect
                value={formData.moneda}
                onChange={val => setFormData({ ...formData, moneda: val })}
                options={[
                  { value: 'PEN', label: 'Soles (PEN)' },
                  { value: 'USD', label: 'Dólares (USD)' },
                  { value: 'EUR', label: 'Euros (EUR)' },
                  { value: 'MXN', label: 'Pesos (MXN)' },
                ]}
              />
            </div>
            <div className="md:col-span-3">
              <label className="block text-sm font-semibold text-gray-700 mb-1.5">Tipo de Cambio</label>
              <input 
                type="number" step="0.001" min="0.001"
                value={formData.tipo_cambio} onChange={e => setFormData({...formData, tipo_cambio: e.target.value})}
                className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 disabled:bg-gray-100 disabled:text-gray-400 font-medium"
                disabled={formData.moneda === 'PEN'}
              />
            </div>
          </div>

          {/* 2. Referencia de Documento y Entidad */}
          <div className="grid grid-cols-1 gap-4 lg:grid-cols-12 lg:items-end">
            <div className={formData.tipo_operacion === 'AJUSTE' ? 'lg:col-span-6' : 'lg:col-span-4'}>
              <label className="mb-1.5 block text-sm font-semibold text-gray-700">Tipo de comprobante</label>
              <div className="flex min-w-0 gap-2">
                <SearchableSelect
                  className="min-w-0 flex-1"
                  value={formData.tipo_comprobante}
                  onChange={val => setFormData({ ...formData, tipo_comprobante: val })}
                  options={tiposComprobante.map(tc => ({
                    value: tc.codigo_sunat || tc.nombre,
                    label: tc.codigo_sunat ? `${tc.codigo_sunat} - ${tc.nombre}` : tc.nombre
                  }))}
                />
                {hasPermiso('movimientos', 'crear') && (
                  <button
                    type="button"
                    onClick={() => setManageModal({
                      isOpen: true,
                      type: 'COMPROBANTE',
                      title: 'Gestionar Tipos de Comprobante',
                      items: tiposComprobante
                    })}
                    className="shrink-0 rounded-lg bg-gray-100 px-3 py-2 text-gray-600 transition-colors hover:bg-gray-200"
                  >+</button>
                )}
              </div>
            </div>

            <div className="lg:col-span-2">
              <label className="mb-1.5 block text-sm font-semibold text-gray-700">Serie</label>
              <input
                type="text" placeholder="F001"
                value={formData.serie_comprobante}
                onChange={e => setFormData({...formData, serie_comprobante: e.target.value})}
                onBlur={e => {
                  if (e.target.value) {
                    setFormData({...formData, serie_comprobante: e.target.value.padStart(4, '0')});
                  }
                }}
                className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm uppercase focus:outline-none focus:ring-2 focus:ring-blue-500"
                maxLength={4}
              />
            </div>

            <div className={formData.tipo_operacion === 'AJUSTE' ? 'lg:col-span-4' : 'lg:col-span-3'}>
              <label className="mb-1.5 block text-sm font-semibold text-gray-700">Correlativo</label>
              <input
                type="text" placeholder="Número correlativo"
                value={formData.numero_comprobante}
                onChange={e => setFormData({...formData, numero_comprobante: e.target.value})}
                className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                maxLength={10}
              />
            </div>

            {formData.tipo_operacion !== 'AJUSTE' && (
              <div className="lg:col-span-3">
                <label className="mb-1.5 block text-sm font-semibold text-gray-700">
                  {['07', '08'].includes(formData.codigo_operacion_sunat) ? 'Responsable / Trabajador' : (formData.tipo_operacion === 'ENTRADA' ? 'Proveedor' : 'Cliente')}
                </label>
                <SearchableSelect
                  className="w-full"
                  value={formData.tercero_id}
                  onChange={val => setFormData({ ...formData, tercero_id: val })}
                  options={terceros
                    .filter(t => {
                      if (['07', '08'].includes(formData.codigo_operacion_sunat)) return t.tipo_tercero === 'TRABAJADOR';
                      return formData.tipo_operacion === 'ENTRADA' ? t.tipo_tercero === 'PROVEEDOR' : t.tipo_tercero === 'CLIENTE';
                    })
                    .map(t => ({
                      value: t.id,
                      label: t.razon_social,
                      sublabel: t.documento_identidad
                    }))}
                  placeholder="Seleccione..."
                />
              </div>
            )}

            {/*
            <div>
              <label className="block text-sm font-semibold text-gray-700 mb-1.5">Área</label>
              <SearchableSelect
                value={formData.area_id}
                onChange={val => setFormData({ ...formData, area_id: val })}
                options={areas.map(a => ({ value: a.id, label: a.nombre }))}
              />
            </div>
            */}
          </div>

          <div className="border-t border-gray-200 pt-6">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-lg font-medium text-gray-900">Detalle del Movimiento</h3>
              {/* cuadno se seleccione en operacions 08_saldida se bloquee en detalle el valor
                despues se precargue con el ultimo valor que se ingreso  al seleccionar un producto eraldo*/}
              <button 
                type="button" onClick={agregarDetalle}
                className="text-sm text-blue-600 hover:text-blue-800 font-medium flex items-center"
              >
                <Plus className="w-4 h-4 mr-1" />
                Agregar Item
              </button>
            </div>
            
            <div className="space-y-4">
              {formData.detalles.map((detalle, index) => {
                const cant = Number(detalle.cantidad) || 0;
                const prec = Number(detalle.precio_unitario) || 0;
                const descP = Number(detalle.porcentaje_descuento) || 0;
                const impP = Number(detalle.porcentaje_impuesto) || 0;
                const inclIgv = !!detalle.incluye_igv;
                
                const precBase = inclIgv ? (prec / (1 + impP / 100)) : prec;
                const totalFila = cant * precBase * (1 - descP / 100) * (1 + impP / 100);

                return (
                  <div key={index} className="grid grid-cols-1 md:grid-cols-12 gap-3 items-end bg-gray-50/50 p-3 rounded-lg border border-gray-100 relative group">
                    <div className="md:col-span-3">
                      <label className="block text-[10px] uppercase font-bold text-gray-500 mb-1">Producto</label>
                      <SearchableSelect
                        value={detalle.producto_id}
                        onChange={val => actualizarDetalle(index, 'producto_id', val)}
                        onCreateOption={hasPermiso('movimientos', 'crear') && formData.tipo_operacion !== 'SALIDA' && tiposExistencia.length > 0 && codigosBase.length > 0
                          ? (nombre) => abrirAltaRapidaProducto(index, nombre)
                          : undefined}
                        options={productos.map(p => ({
                          value: p.id,
                          label: p.nombre,
                          sublabel: p.codigo
                        }))}
                        initialOptionsLimit={5}
                        placeholder="Seleccione..."
                        required
                      />
                    </div>
                    <div className="md:col-span-2">
                      <label className="block text-[10px] uppercase font-bold text-gray-500 mb-1">Cant.</label>
                      <input 
                        required type="number" step="0.01" min="0.01"
                        max={formData.tipo_operacion === 'SALIDA' ? (productos.find(p => p.id.toString() === detalle.producto_id)?.stock_actual || 999999) : 999999}
                        value={detalle.cantidad} onChange={e => actualizarDetalle(index, 'cantidad', e.target.value)}
                        className={`w-full px-2 py-1.5 text-sm border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 ${formData.tipo_operacion === 'SALIDA' ? 'bg-amber-50 focus:ring-amber-500' : ''}`}
                      />
                      {formData.tipo_operacion === 'SALIDA' && detalle.producto_id && (
                        <span className="text-[9px] text-amber-600 font-medium absolute -bottom-4 left-3">
                          Max: {productos.find(p => p.id.toString() === detalle.producto_id)?.stock_actual || 0}
                        </span>
                      )}
                    </div>
                    <div className="md:col-span-2">
                      <label className="block text-[10px] uppercase font-bold text-gray-500 mb-1">Valor</label>
                      <input 
                        required type="number" min="0" step="0.0001"
                        disabled={formData.codigo_operacion_sunat === '01'}
                        value={detalle.precio_unitario} onChange={e => actualizarDetalle(index, 'precio_unitario', e.target.value)}
                        className={`w-full px-2 py-1.5 text-sm border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 ${formData.codigo_operacion_sunat === '01' ? 'bg-gray-100 font-medium' : ''}`}
                      />
                    </div>
                    <div className="md:col-span-1 flex flex-col items-center justify-center pb-1.5">
                      <label className="block text-[10px] uppercase font-bold text-gray-500 mb-2.5 text-center">Inc. IGV</label>
                      <input 
                        type="checkbox"
                        checked={inclIgv} 
                        onChange={e => actualizarDetalle(index, 'incluye_igv', e.target.checked)}
                        className="w-4 h-4 text-blue-600 border-gray-300 rounded focus:ring-blue-500 cursor-pointer"
                      />
                    </div>
                    <div className="md:col-span-1">
                      <label className="block text-[10px] uppercase font-bold text-gray-500 mb-1">% Desc.</label>
                      <input 
                        type="number" min="0" max="100" step="0.01"
                        value={detalle.porcentaje_descuento} onChange={e => actualizarDetalle(index, 'porcentaje_descuento', e.target.value)}
                        className="w-full px-2 py-1.5 text-sm border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                      />
                    </div>
                    <div className="md:col-span-1">
                      <label className="block text-[10px] uppercase font-bold text-gray-500 mb-1">% Imp.</label>
                      <input 
                        type="number" min="0" max="100" step="0.01"
                        value={detalle.porcentaje_impuesto} onChange={e => actualizarDetalle(index, 'porcentaje_impuesto', e.target.value)}
                        className="w-full px-2 py-1.5 text-sm border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                      />
                    </div>
                    <div className="md:col-span-1 text-right font-medium text-xs text-gray-600 self-center pt-4">
                      {totalFila.toFixed(2)}
                    </div>
                    <div className="md:col-span-1 flex justify-end pb-1">
                      {formData.detalles.length > 1 && (
                        <button 
                          type="button" onClick={() => quitarDetalle(index)}
                          className="p-1.5 text-red-400 hover:text-red-600 hover:bg-red-50 rounded-md transition-colors"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      )}
                    </div>
                    <div className="md:col-span-12 grid grid-cols-1 md:grid-cols-2 gap-3">
                      <div>
                        <label className="block text-[10px] uppercase font-bold text-gray-500 mb-1">Centro de Costo</label>
                        <SearchableSelect
                          value={detalle.centro_costo_id}
                          onChange={val => actualizarDetalle(index, 'centro_costo_id', val)}
                          options={centrosCosto.map(cc => ({
                            value: cc.id,
                            label: `${cc.codigo} — ${cc.nombre}`
                          }))}
                          placeholder="Seleccione centro de costo..."
                        />
                      </div>
                      <div>
                        <label className="block text-[10px] uppercase font-bold text-gray-500 mb-1">Proyecto</label>
                        <SearchableSelect
                          value={detalle.proyecto_id}
                          onChange={val => actualizarDetalle(index, 'proyecto_id', val)}
                          options={proyectos.map(p => ({ value: p.id, label: p.nombre }))}
                          placeholder="Seleccione proyecto..."
                        />
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Resumen Financiero */}
            <div className="mt-6 bg-gray-50 p-4 rounded-lg border border-gray-200">
              <h4 className="text-sm font-medium text-gray-700 mb-3">Resumen Financiero Total ({formData.moneda})</h4>
              <div className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-gray-500">Subtotal Bruto:</span>
                  <span className="font-medium">{resumen.bruto.toFixed(2)}</span>
                </div>
                <div className="flex justify-between text-red-600">
                  <span>Descuento Total:</span>
                  <span>-{resumen.descuento.toFixed(2)}</span>
                </div>
                <div className="flex justify-between border-t border-gray-200 pt-2">
                  <span className="text-gray-500">Subtotal Neto:</span>
                  <span className="font-medium">{resumen.neto.toFixed(2)}</span>
                </div>
                <div className="flex justify-between text-blue-600">
                  <span>Impuestos Totales:</span>
                  <span>{resumen.impuestos.toFixed(2)}</span>
                </div>
                <div className="flex justify-between border-t border-gray-200 pt-2 text-lg font-bold text-gray-900">
                  <span>Total General:</span>
                  <span>{resumen.total.toFixed(2)}</span>
                </div>
              </div>
            </div>
          </div>
          {/* Digital Documentation */}
          {/* Digital Documentation & Remarks */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 border-t border-gray-100 pt-6">
            <div className="bg-blue-50/50 p-4 rounded-xl border border-blue-100">
              <label className="block text-sm font-semibold text-blue-800 mb-2 flex items-center">
                <Upload className="w-4 h-4 mr-2" />
                Sustento Digital (PDF)
              </label>
              <div className="flex items-center space-x-4">
                <input 
                  type="file" 
                  accept="application/pdf"
                  onChange={e => setSelectedFile(e.target.files?.[0] || null)}
                  className="block w-full text-xs text-gray-500
                    file:mr-4 file:py-2 file:px-4
                    file:rounded-full file:border-0
                    file:text-xs file:font-bold
                    file:bg-blue-600 file:text-white
                    hover:file:bg-blue-700 transition-all cursor-pointer"
                />
                {formData.documento_pdf && (
                  <a 
                    href={formData.documento_pdf} 
                    target="_blank" 
                    rel="noreferrer"
                    className="text-xs text-blue-600 hover:text-blue-800 font-medium flex items-center whitespace-nowrap bg-white px-3 py-2 rounded-lg border border-blue-200 shadow-sm"
                  >
                    <FileText className="w-3 h-3 mr-1" />
                    Ver PDF
                  </a>
                )}
              </div>
              <p className="text-[10px] text-blue-500 mt-2 italic font-medium">
                * Recomendado para auditoría de compras. Máximo 5MB.
              </p>
            </div>

            <div className="space-y-2">
              <label className="block text-sm font-semibold text-gray-700 flex items-center">
                <FileText className="w-4 h-4 mr-2 text-gray-400" />
                Notas / Observaciones
              </label>
              <textarea 
                rows={3}
                placeholder="Ingrese detalles adicionales sobre el movimiento..."
                value={formData.observaciones} onChange={e => setFormData({...formData, observaciones: e.target.value})}
                className="w-full px-3 py-2 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 bg-white"
              />
            </div>
          </div>

          <div className="flex justify-end pt-4 space-x-3">
            {editingId && (
              <button 
                type="button"
                onClick={() => {
                  setEditingId(null);
                  setFormData(initialForm);
                  selectTab('HISTORIAL');
                }}
                className="px-6 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50"
              >
                Cancelar Edición
              </button>
            )}
            <button 
              type="button"
              onClick={(e) => handleSubmit(e, 'BORRADOR')}
              className="px-6 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50"
            >
              {editingId ? 'Actualizar Borrador' : 'Guardar como Borrador'}
            </button>
            <button 
              type="button"
              disabled={isUploading}
              onClick={() => setShowPreviewModal(true)}
              className={`px-6 py-2 text-sm font-medium text-white bg-blue-600 rounded-lg hover:bg-blue-700 flex items-center ${isUploading ? 'opacity-50 cursor-not-allowed' : ''}`}
            >
              {isUploading ? (
                <>Cargando PDF...</>
              ) : (
                <>
                  <Plus className="w-4 h-4 mr-2" />
                  Confirmar Movimiento
                </>
              )}
            </button>
          </div>
        </form>
      </div>
      )}

      {activeTab === 'SOLICITUDES_ANULACION' && isSuperAdmin && (
        <section id="movimientos-solicitudes-panel" role="tabpanel" aria-labelledby="movimientos-solicitudes-tab" className="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm">
          <div className="border-b border-gray-200 px-5 py-5 sm:px-6">
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <h2 className="text-base font-semibold text-gray-900">Solicitudes pendientes de revisión</h2>
                <p className="mt-1 text-sm text-gray-600">Revisa el movimiento antes de aprobar o rechazar su anulación.</p>
              </div>
              <span className="rounded-full bg-amber-100 px-3 py-1 text-sm font-semibold text-amber-900">
                {solicitudesAnulacion.length} {solicitudesAnulacion.length === 1 ? 'pendiente' : 'pendientes'}
              </span>
            </div>
            <p className="mt-4 rounded-lg bg-amber-50 px-3 py-2 text-sm text-amber-900">
              La fecha indicada corresponde al movimiento. El sistema no registra por separado la fecha ni el motivo de la solicitud de anulación.
            </p>
          </div>

          {solicitudesError && (
            <div className="m-5 flex flex-wrap items-center justify-between gap-3 rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-800 sm:m-6" role="alert">
              <span>{solicitudesError}</span>
              <button
                type="button"
                onClick={fetchSolicitudesAnulacion}
                className="inline-flex min-h-9 items-center gap-2 rounded-md border border-red-300 bg-white px-3 font-medium text-red-800 transition hover:bg-red-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-red-500"
              >
                <RefreshCw className="size-4" aria-hidden="true" />
                Reintentar
              </button>
            </div>
          )}

          {isLoadingSolicitudes ? (
            <div className="space-y-4 p-5 sm:p-6" aria-label="Cargando solicitudes">
              {[0, 1].map(item => (
                <div key={item} className="animate-pulse border-b border-gray-100 pb-5 last:border-0">
                  <div className="h-5 w-64 max-w-full rounded bg-gray-200" />
                  <div className="mt-3 h-4 w-96 max-w-full rounded bg-gray-100" />
                  <div className="mt-2 h-4 w-3/4 rounded bg-gray-100" />
                </div>
              ))}
            </div>
          ) : solicitudesError && solicitudesAnulacion.length === 0 ? null : solicitudesAnulacion.length === 0 ? (
            <div className="px-5 py-12 text-center sm:px-6">
              <CheckCircle className="mx-auto size-8 text-emerald-600" aria-hidden="true" />
              <h3 className="mt-3 text-sm font-semibold text-gray-900">No hay solicitudes pendientes</h3>
              <p className="mt-1 text-sm text-gray-600">Cuando se solicite anular un movimiento, aparecerá aquí para su revisión.</p>
            </div>
          ) : (
            <div className="divide-y divide-gray-200 px-5 sm:px-6">
              {solicitudesAnulacion.map(solicitud => {
                const documento = [
                  solicitud.tipo_comprobante,
                  [solicitud.serie_comprobante, solicitud.numero_comprobante].filter(Boolean).join('-'),
                ].filter(Boolean).join(' · ') || `Movimiento #${solicitud.id}`;

                return (
                  <article key={solicitud.id} className="grid gap-5 py-5 lg:grid-cols-[minmax(0,1fr)_auto] lg:items-start">
                    <div className="min-w-0">
                      <div className="flex flex-wrap items-center gap-2">
                        <h3 className="font-semibold text-gray-900">Movimiento #{solicitud.id} · {solicitud.tipo_operacion}</h3>
                        <span className="rounded-full bg-amber-100 px-2.5 py-1 text-xs font-semibold text-amber-900">Pendiente</span>
                      </div>
                      <p className="mt-1 text-sm text-gray-600">Comprobante: {documento}</p>

                      <dl className="mt-4 grid gap-x-6 gap-y-3 text-sm sm:grid-cols-2 xl:grid-cols-3">
                        <div>
                          <dt className="text-xs font-medium uppercase tracking-wide text-gray-500">Fecha del movimiento</dt>
                          <dd className="mt-1 text-gray-900">{formatMovementDate(solicitud.fecha)}</dd>
                        </div>
                        <div>
                          <dt className="text-xs font-medium uppercase tracking-wide text-gray-500">Solicitante</dt>
                          <dd className="mt-1 text-gray-900">{solicitud.usuario_nombre || 'No disponible'}</dd>
                        </div>
                        <div>
                          <dt className="text-xs font-medium uppercase tracking-wide text-gray-500">Tercero</dt>
                          <dd className="mt-1 text-gray-900">
                            {solicitud.tercero_nombre || 'No registrado'}
                            {solicitud.tercero_documento && <span className="text-gray-500"> · {solicitud.tercero_documento}</span>}
                          </dd>
                        </div>
                        <div>
                          <dt className="text-xs font-medium uppercase tracking-wide text-gray-500">Área / proyecto</dt>
                          <dd className="mt-1 text-gray-900">{[solicitud.area_nombre, solicitud.proyecto_nombre].filter(Boolean).join(' / ') || '—'}</dd>
                        </div>
                        <div>
                          <dt className="text-xs font-medium uppercase tracking-wide text-gray-500">Centro de costo</dt>
                          <dd className="mt-1 text-gray-900">{solicitud.centro_costo_nombre || '—'}</dd>
                        </div>
                      </dl>

                      {solicitud.observaciones && (
                        <p className="mt-4 text-sm text-gray-700">
                          <span className="font-medium text-gray-900">Observaciones del movimiento: </span>
                          {solicitud.observaciones}
                        </p>
                      )}

                      <div className="mt-4">
                        <h4 className="text-xs font-medium uppercase tracking-wide text-gray-500">Productos del movimiento</h4>
                        {solicitud.detalles.length > 0 ? (
                          <ul className="mt-2 space-y-1.5 text-sm text-gray-800">
                            {solicitud.detalles.map(detalle => (
                              <li key={detalle.id} className="flex flex-wrap gap-x-2">
                                <span className="font-medium">{detalle.producto_nombre || 'Producto sin nombre'}</span>
                                {detalle.producto_codigo && <span className="text-gray-500">({detalle.producto_codigo})</span>}
                                <span className="text-gray-600">— {new Intl.NumberFormat('es-PE').format(detalle.cantidad)} {detalle.unidad_medida || ''}</span>
                                {(detalle.centro_costo_nombre || detalle.proyecto_nombre) && (
                                  <span className="basis-full text-xs text-gray-500">
                                    {[detalle.centro_costo_nombre && `Centro de costo: ${detalle.centro_costo_nombre}`, detalle.proyecto_nombre && `Proyecto: ${detalle.proyecto_nombre}`].filter(Boolean).join(' · ')}
                                  </span>
                                )}
                              </li>
                            ))}
                          </ul>
                        ) : (
                          <p className="mt-2 text-sm text-gray-600">Este movimiento no tiene productos asociados.</p>
                        )}
                      </div>
                    </div>

                    <div className="flex flex-wrap gap-2 lg:w-52 lg:flex-col">
                      {hasPermiso('movimientos', 'editar') ? (
                        <>
                          <button
                            type="button"
                            onClick={() => cambiarEstado(solicitud.id, 'ANULADO')}
                            className="inline-flex min-h-10 flex-1 items-center justify-center gap-2 rounded-lg bg-red-600 px-3 text-sm font-medium text-white transition hover:bg-red-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-red-500 focus-visible:ring-offset-2 lg:flex-none"
                          >
                            <CheckCircle className="size-4" aria-hidden="true" />
                            Aprobar anulación
                          </button>
                          <button
                            type="button"
                            onClick={() => cambiarEstado(solicitud.id, 'CONFIRMADO')}
                            className="inline-flex min-h-10 flex-1 items-center justify-center gap-2 rounded-lg border border-gray-300 bg-white px-3 text-sm font-medium text-gray-700 transition hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 lg:flex-none"
                          >
                            <XCircle className="size-4" aria-hidden="true" />
                            Rechazar solicitud
                          </button>
                        </>
                      ) : (
                        <p className="rounded-lg bg-gray-50 p-3 text-sm text-gray-600">Tienes acceso de consulta; no cuentas con permiso para resolver solicitudes.</p>
                      )}
                    </div>
                  </article>
                );
              })}
            </div>
          )}
        </section>
      )}

      {activeTab === 'HISTORIAL' && (
        <div id="movimientos-historial-panel" role="tabpanel" aria-labelledby="movimientos-historial-tab" className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm text-gray-500">
              <thead className="text-xs text-gray-700 uppercase bg-gray-50">
                <tr>
                  {/* <th className="px-4 py-3 w-16">ID</th> */}
                  <th className="px-4 py-3 w-40">Fecha</th>
                  <th className="px-4 py-3">Operación</th>
                  <th className="px-4 py-3">Estado</th>
                  <th className="px-4 py-3">Comprobante</th>
                  <th className="px-4 py-3">Tercero</th>
                  <th className="px-4 py-3">Área/Proyecto</th>
                  <th className="px-4 py-3">Centro Costo</th>
                  <th className="px-4 py-3 text-center">Doc.</th>
                  <th className="px-4 py-3 text-right">Acciones</th>
                </tr>
              </thead>
              <tbody>
                {historial.map((mov) => (
                  <tr key={mov.id} className="bg-white border-b hover:bg-gray-50">
                    {/* <td className="px-4 py-4 font-medium text-gray-900">#{mov.id}</td> */}
                    <td className="px-4 py-4">{new Date(mov.fecha).toLocaleString()}</td>
                    <td className="px-4 py-4 font-medium">{mov.tipo_operacion}</td>
                    <td className="px-4 py-4">
                      <span className={`px-2 py-1 rounded-full text-xs font-medium ${
                        mov.estado === 'CONFIRMADO' ? 'bg-blue-100 text-blue-800' : 
                        mov.estado === 'BORRADOR' ? 'bg-gray-100 text-gray-800' : 
                        mov.estado === 'SOLICITUD_ANULACION' ? 'bg-orange-100 text-orange-800' : 'bg-red-100 text-red-800'
                      }`}>
                        {mov.estado === 'SOLICITUD_ANULACION' ? 'PENDIENTE ANULAR' : mov.estado}
                      </span>
                    </td>
                    <td className="px-4 py-4">{mov.numero_comprobante}</td>
                    <td className="px-4 py-4">{mov.tercero_nombre || '-'}</td>
                    <td className="px-4 py-4 text-xs">
                      <div>{mov.area_nombre || '-'}</div>
                      <div className="text-gray-400">{mov.proyecto_nombre || ''}</div>
                    </td>
                    <td className="px-4 py-4">
                      {mov.centro_costo_nombre ? (
                        <span className="px-2 py-0.5 rounded text-xs font-medium bg-indigo-50 text-indigo-700">
                          {mov.centro_costo_nombre}
                        </span>
                      ) : <span className="text-gray-300">—</span>}
                    </td>
                    <td className="px-4 py-4 text-center">
                      {mov.documento_pdf ? (
                        <a 
                          href={mov.documento_pdf} 
                          target="_blank" 
                          rel="noreferrer"
                          className="text-blue-500 hover:text-blue-700 inline-block"
                          title="Ver Comprobante PDF"
                        >
                          <FileText className="w-5 h-5" />
                        </a>
                      ) : (
                        <span className="text-gray-300">—</span>
                      )}
                    </td>
                    <td className="px-4 py-4 text-right space-x-3">
                      {mov.estado === 'BORRADOR' && hasPermiso('movimientos', 'editar') && (
                        <>
                          <button 
                            onClick={() => handleEditDraft(mov.id)}
                            className="text-gray-500 hover:text-gray-800" title="Editar Borrador"
                          >
                            <Edit2 className="w-5 h-5 inline" />
                          </button>
                          <button 
                            onClick={() => cambiarEstado(mov.id, 'CONFIRMADO')}
                            className="text-blue-600 hover:text-blue-800" title="Confirmar"
                          >
                            <CheckCircle className="w-5 h-5 inline" />
                          </button>
                        </>
                      )}
                      {mov.estado === 'CONFIRMADO' && hasPermiso('movimientos', 'editar') && (
                        <button 
                          onClick={() => cambiarEstado(mov.id, isSuperAdmin ? 'ANULADO' : 'SOLICITUD_ANULACION')}
                          className="text-red-600 hover:text-red-800" title={isSuperAdmin ? "Anular Directamente" : "Solicitar Anulación"}
                        >
                          <XCircle className="w-5 h-5 inline" />
                        </button>
                      )}
                      {mov.estado === 'SOLICITUD_ANULACION' && hasPermiso('movimientos', 'editar') && (
                        <>
                          {!isSuperAdmin && (
                            <span className="text-orange-500 text-xs font-medium mr-2" title="Anulación Pendiente de Aprobación">Pendiente</span>
                          )}
                          {isSuperAdmin && (
                            <>
                              <button 
                                onClick={() => cambiarEstado(mov.id, 'ANULADO')}
                                className="text-red-600 hover:text-red-800" title="Aprobar Anulación"
                              >
                                <CheckCircle className="w-5 h-5 inline" />
                              </button>
                              <button 
                                onClick={() => cambiarEstado(mov.id, 'CONFIRMADO')}
                                className="text-gray-600 hover:text-gray-800" title="Rechazar Anulación"
                              >
                                <XCircle className="w-5 h-5 inline" />
                              </button>
                            </>
                          )}
                        </>
                      )}
                      <button 
                        onClick={() => handleViewPrint(mov.id)}
                        className="text-gray-500 hover:text-gray-800" title="Ver Formato / Imprimir"
                      >
                        <Printer className="w-5 h-5 inline" />
                      </button>
                    </td>
                  </tr>
                ))}
                {historial.length === 0 && (
                  <tr>
                    <td colSpan={9} className="px-6 py-8 text-center text-gray-500">No hay movimientos registrados</td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      )}
      {manageModal && (
        <ManageOptionsModal
          isOpen={manageModal.isOpen}
          onClose={() => setManageModal(null)}
          title={manageModal.title}
          items={manageModal.items}
          onAdd={handleAddOption}
          onDelete={handleDeleteOption}
          deleteDescription="El comprobante se desactivará y dejará de aparecer en nuevos movimientos. Se conservará para consultar los registros existentes."
        />
      )}

      <Dialog open={showPreviewModal} onOpenChange={(open) => { if (!open) closePreviewModal(); }}>
        <DialogContent className="max-w-4xl print:fixed print:left-0 print:top-0 print:max-h-none print:w-full print:max-w-none print:translate-x-0 print:translate-y-0 print:overflow-visible print:rounded-none print:border-0 print:p-0 print:shadow-none">
          <DialogTitle className="sr-only">Vista previa de movimiento</DialogTitle>
          <DialogDescription className="sr-only">Documento de movimiento para imprimir.</DialogDescription>
          <style>{`
            @media print {
              html, body { margin: 0 !important; padding: 0 !important; }
              #root { display: none !important; }
              [data-slot="dialog-backdrop"] { display: none !important; }
              [data-slot="dialog-content"] {
                position: static !important;
                inset: auto !important;
                transform: none !important;
                width: 100% !important;
                max-height: none !important;
                overflow: visible !important;
                border: 0 !important;
                padding: 0 !important;
                box-shadow: none !important;
              }
              #print-area {
                position: static !important;
                width: 100% !important;
                margin: 0 !important;
              }
              @page { size: auto; margin: 5mm; }
            }
          `}</style>
            <div id="print-area" className="border-2 border-black p-4 bg-white text-black font-sans text-sm">
              <div className="flex justify-between items-start border-b-2 border-black pb-4 mb-4">
                <div className="w-1/4">
                  <h2 className="text-xl font-bold uppercase tracking-widest text-gray-800">PALMA DEL RIO</h2>
                  <p className="text-[10px] tracking-widest text-gray-500 uppercase">INMOBILIARIA / EDUCACIÓN</p>
                </div>
                <div className="w-2/4 text-center">
                  <h1 className="text-xl font-bold uppercase">
                    {tiposOperacion.find(t => t.codigo_sunat === formData.codigo_operacion_sunat)?.nombre || formData.tipo_operacion}
                  </h1>
                </div>
                <div className="w-1/4 text-right text-[10px] space-y-1">
                  <p>Versión: 1</p>
                  <p>N.° COMPROBANTE: {[formData.serie_comprobante, formData.numero_comprobante?.replace(/^0+(?=\d)/, '')].filter(Boolean).join('-') || '—'}</p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-x-8 gap-y-2 mb-6">
                <div className="flex border-b border-gray-400">
                  <span className="font-bold w-1/3">SOLICITA:</span>
                  <span className="flex-1 uppercase">{terceros.find(t => t.id === Number(formData.tercero_id))?.razon_social || ''}</span>
                </div>
                <div className="flex border-b border-gray-400">
                  <span className="font-bold w-1/3">FECHA:</span>
                  <span className="flex-1">{new Date().toLocaleDateString()}</span>
                </div>
                <div className="flex border-b border-gray-400">
                  <span className="font-bold w-1/3">CENTRO DE COSTO:</span>
                  <span className="flex-1 uppercase">{centrosCosto.find(cc => cc.id === Number(formData.centro_costo_id))?.nombre || ''}</span>
                </div>
                <div className="flex border-b border-gray-400">
                  <span className="font-bold w-1/3">HORA:</span>
                  <span className="flex-1">{new Date().toLocaleTimeString()}</span>
                </div>
                <div className="flex border-b border-gray-400">
                  <span className="font-bold w-1/3">PROYECTO:</span>
                  <span className="flex-1 uppercase">{proyectos.find(p => p.id === Number(formData.proyecto_id))?.nombre || ''}</span>
                </div>
                <div className="flex border-b border-gray-400">
                  <span className="font-bold w-1/3">LÍNEA / ÁREA:</span>
                  <span className="flex-1 uppercase">{areas.find(a => a.id === Number(formData.area_id))?.nombre || ''}</span>
                </div>
              </div>

              <table className="w-full border-collapse border-2 border-black text-center mb-2">
                <thead>
                  <tr className="border-b-2 border-black font-bold">
                    <th className="border-r border-black py-2 w-1/6">CÓDIGO</th>
                    <th className="border-r border-black py-2 w-3/6">DESCRIPCIÓN ARTICULO</th>
                    <th className="border-r border-black py-2 w-1/6">UNIDAD</th>
                    <th className="py-2 w-1/6">C.PEDIDA</th>
                  </tr>
                </thead>
                <tbody>
                  {formData.detalles.map((det, i) => {
                    const prod = productos.find(p => p.id.toString() === det.producto_id);
                    const centroCosto = centrosCosto.find(cc => cc.id === Number(det.centro_costo_id))?.nombre || det.centro_costo_nombre;
                    const proyecto = proyectos.find(p => p.id === Number(det.proyecto_id))?.nombre || det.proyecto_nombre;
                    return (
                      <tr key={i} className="border-b border-black h-8">
                        <td className="border-r border-black px-2 uppercase">{prod?.codigo || ''}</td>
                        <td className="border-r border-black px-2 uppercase text-left">
                          <div>{prod?.nombre || det.producto_nombre || ''}</div>
                          {centroCosto || proyecto ? (
                            <div className="text-[10px] font-normal normal-case text-gray-600">
                              {[centroCosto && `Centro de costo: ${centroCosto}`, proyecto && `Proyecto: ${proyecto}`].filter(Boolean).join(' · ')}
                            </div>
                          ) : null}
                        </td>
                        <td className="border-r border-black px-2 uppercase">{prod?.unidad_medida || ''}</td>
                        <td className="border-r border-black px-2">{det.cantidad || ''}</td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>

              <div className="mb-4 border border-black p-2">
                <span className="font-bold">OBSERVACIONES:</span>
                <p className="mt-1 whitespace-pre-wrap">{formData.observaciones || ''}</p>
              </div>

              <div className="flex justify-between items-end mt-6 mb-6 px-12">
                <div className="w-1/3 text-center border-t border-black pt-2 font-bold text-xs">
                  QUIEN AUTORIZA LA ENTREGA
                </div>
                <div className="w-1/3 text-center border-t border-black pt-2 font-bold text-xs">
                  QUIEN RECIBE EL MATERIAL
                </div>
              </div>
            </div>

            <div className="flex justify-end pt-6 space-x-3 print:hidden">
              <button 
                  onClick={closePreviewModal}
                className="px-6 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50"
              >
                Cerrar
              </button>
              {!isViewOnlyPrint ? (
                <button 
                  onClick={async (e) => {
                    const success = await handleSubmit(e as any, 'CONFIRMADO');
                    if (success) {
                      window.print();
                      setShowPreviewModal(false);
                    }
                  }}
                  className="px-6 py-2 text-sm font-medium text-white bg-blue-600 rounded-lg hover:bg-blue-700 flex items-center"
                >
                  <CheckCircle className="w-4 h-4 mr-2" />
                  Guardar e Imprimir
                </button>
              ) : (
                <button 
                  onClick={() => window.print()}
                  className="px-6 py-2 text-sm font-medium text-white bg-blue-600 rounded-lg hover:bg-blue-700 flex items-center"
                >
                  <Printer className="w-4 h-4 mr-2" />
                  Imprimir
                </button>
              )}
            </div>
        </DialogContent>
      </Dialog>
      <Dialog
        open={showQuickProductModal}
        onOpenChange={(open) => {
          if (!open && !savingQuickProduct) {
            setShowQuickProductModal(false);
            setQuickProductTargetIndex(null);
          }
        }}
      >
        <DialogContent className="max-w-lg">
          <DialogHeader>
            <DialogTitle>Agregar producto al catálogo</DialogTitle>
            <DialogDescription>
              Completa los datos básicos. La unidad se asigna automáticamente y el stock se registra con este movimiento.
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={guardarProductoRapido} className="space-y-4">
            <div>
              <label htmlFor="movimiento-producto-nombre" className="mb-1 block text-sm font-medium text-gray-700">Nombre</label>
              <input
                id="movimiento-producto-nombre"
                required
                autoFocus
                value={quickProduct.nombre}
                onChange={(event) => setQuickProduct((current) => ({ ...current, nombre: event.target.value }))}
                className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
              />
            </div>
            <div>
              <label className="mb-1 block text-sm font-medium text-gray-700">Tipo de existencia</label>
              <Select
                value={quickProduct.codigo_existencia_sunat}
                onValueChange={(value) => setQuickProduct((current) => ({ ...current, codigo_existencia_sunat: String(value ?? '') }))}
                items={tiposExistencia.map((tipo) => ({ value: tipo.codigo_sunat, label: tipo.nombre }))}
              >
                <SelectTrigger><SelectValue placeholder="Selecciona el tipo..." /></SelectTrigger>
                <SelectContent>
                  {tiposExistencia.map((tipo) => (
                    <SelectItem key={tipo.id} value={tipo.codigo_sunat}>{tipo.nombre}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              <div>
                <label className="mb-1 block text-sm font-medium text-gray-700">Prefijo del código</label>
                <Select
                  value={quickProduct.codigo_base_id}
                  onValueChange={(value) => setQuickProduct((current) => ({
                    ...current,
                    codigo_base_id: String(value ?? ''),
                    codigo_correlativo: sugerirCorrelativo(String(value ?? '')),
                  }))}
                  items={codigosBase.map((base) => ({ value: String(base.id), label: `${base.codigo} - ${base.nombre}` }))}
                >
                  <SelectTrigger><SelectValue placeholder="Selecciona un prefijo..." /></SelectTrigger>
                  <SelectContent>
                    {codigosBase.map((base) => (
                      <SelectItem key={base.id} value={String(base.id)}>{base.codigo} - {base.nombre}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
              <div>
                <label htmlFor="movimiento-producto-codigo" className="mb-1 block text-sm font-medium text-gray-700">Código del producto</label>
                {quickProductBase ? (
                  <div className="flex">
                    <span className="inline-flex items-center rounded-l-lg border border-r-0 border-gray-300 bg-gray-100 px-3 font-mono text-sm text-gray-600">
                      {quickProductBase.codigo}
                    </span>
                    <input
                      id="movimiento-producto-codigo"
                      required
                      inputMode="numeric"
                      pattern="[0-9]*"
                      aria-label="Correlativo numérico del código"
                      placeholder="000001"
                      value={quickProduct.codigo_correlativo}
                      onChange={(event) => setQuickProduct((current) => ({ ...current, codigo_correlativo: event.target.value.replace(/\D/g, '') }))}
                      className="min-w-0 flex-1 rounded-r-lg border border-gray-300 px-3 py-2 font-mono outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                    />
                  </div>
                ) : (
                  <input
                    id="movimiento-producto-codigo"
                    readOnly
                    value=""
                    placeholder="Selecciona un prefijo"
                    className="w-full rounded-lg border border-gray-300 bg-gray-50 px-3 py-2 font-mono text-gray-600 outline-none"
                  />
                )}
              </div>
              <label className="flex cursor-pointer items-center justify-between text-sm font-medium text-gray-700">
                ¿Es un activo?
                <span className="flex items-center gap-2">
                  <span aria-hidden="true">{quickProduct.es_activo ? 'Sí' : 'No'}</span>
                  <input
                    type="checkbox"
                    role="switch"
                    className="peer sr-only"
                    checked={quickProduct.es_activo}
                    onChange={event => setQuickProduct({ ...quickProduct, es_activo: event.target.checked })}
                  />
                  <span aria-hidden="true" className="flex h-6 w-11 rounded-full bg-gray-300 p-0.5 transition-colors peer-checked:bg-indigo-600 peer-focus-visible:ring-2 peer-focus-visible:ring-indigo-500 peer-focus-visible:ring-offset-2">
                    <span className={`size-5 rounded-full bg-white shadow transition-transform ${quickProduct.es_activo ? 'translate-x-5' : ''}`} />
                  </span>
                </span>
              </label>
            </div>
            <DialogFooter>
              <button
                type="button"
                disabled={savingQuickProduct}
                onClick={() => {
                  setShowQuickProductModal(false);
                  setQuickProductTargetIndex(null);
                }}
                className="inline-flex min-h-10 items-center justify-center rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 hover:bg-gray-50 disabled:opacity-50"
              >
                Cancelar
              </button>
              <button
                type="submit"
                disabled={savingQuickProduct || tiposExistencia.length === 0 || codigosBase.length === 0}
                className="inline-flex min-h-10 items-center justify-center rounded-md bg-indigo-600 px-4 text-sm font-medium text-white hover:bg-indigo-700 disabled:opacity-50"
              >
                {savingQuickProduct ? 'Guardando…' : 'Agregar y seleccionar'}
              </button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
      {confirmDialog}
    </div>
  );
}
