import React, { useState, useEffect, useRef } from 'react';
import { Plus, Search, Users, Upload, Download, Settings, Edit2, Trash2 } from 'lucide-react';
import * as XLSX from 'xlsx';
import ManageOptionsModal from '../components/ManageOptionsModal';
import { useAuth, authFetch } from '../contexts/AuthContext';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '../components/ui/dialog';
import { useConfirmDialog } from '../hooks/use-confirm-dialog';
import { useNotice } from '../contexts/NoticeContext';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '../components/ui/select';

function combinarDireccionConUbigeo(direccion: string, resultado: any): string {
  const normalizar = (value: string) => value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
  const ubicacion = [...new Set(
    [resultado.distrito, resultado.provincia, resultado.departamento]
      .filter((value): value is string => typeof value === 'string' && value.trim().length > 0)
      .map((value: string) => value.trim())
      .filter((value: string, index: number, values: string[]) =>
        values.findIndex((item) => normalizar(item) === normalizar(value)) === index
      )
  )];
  const direccionActual = direccion.trim();
  if (!ubicacion.length) return direccionActual;
  if (normalizar(direccionActual).includes(normalizar(ubicacion.join(' ')))) return direccionActual;
  return [direccionActual, ubicacion.join(', ')].filter(Boolean).join(', ');
}

export default function Terceros() {
  const { hasPermiso } = useAuth();
  const { confirm, confirmDialog } = useConfirmDialog();
  const { notify } = useNotice();
  const [terceros, setTerceros] = useState<any[]>([]);
  const [tiposTercero, setTiposTercero] = useState<any[]>([]);
  const [showModal, setShowModal] = useState(false);
  const [showTiposModal, setShowTiposModal] = useState(false);
  const [isLookingUpDocument, setIsLookingUpDocument] = useState(false);
  const [documentLookupUbigeo, setDocumentLookupUbigeo] = useState<{
    departamento?: string;
    provincia?: string;
    distrito?: string;
  } | null>(null);
  const documentLookupRef = useRef(0);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [searchTerm, setSearchTerm] = useState('');
  const fileInputRef = useRef<HTMLInputElement>(null);

  const [formData, setFormData] = useState({
    tipo_tercero: 'CLIENTE',
    tipo_documento_sunat: '6',
    documento_identidad: '',
    razon_social: '',
    direccion: '',
    telefono: '',
    email: ''
  });

  const fetchTerceros = () => {
    authFetch('/api/terceros')
      .then(res => res.json())
      .then(data => setTerceros(data));
  };

  const fetchTiposTercero = () => {
    authFetch('/api/tipos-tercero')
      .then(res => res.json())
      .then(data => {
        setTiposTercero(data);
        if (data.length > 0 && !editingId && formData.tipo_tercero === 'CLIENTE') {
          setFormData(prev => ({ ...prev, tipo_tercero: data[0].nombre }));
        }
      });
  };

  useEffect(() => {
    fetchTerceros();
    fetchTiposTercero();
  }, []);

  const handleDownloadTemplate = () => {
    const wsData = [
      {
        Tipo_Tercero: 'CLIENTE',
        Tipo_Doc_Sunat: '6',
        Documento: '20123456789',
        Razon_Social: 'Empresa de Ejemplo S.A.C.',
        Direccion: 'Av. Las Palmas 123',
        Telefono: '987654321',
        Email: 'contacto@ejemplo.com'
      },
      {
        Tipo_Tercero: 'PROVEEDOR',
        Tipo_Doc_Sunat: '1',
        Documento: '76543210',
        Razon_Social: 'Juan Perez',
        Direccion: '',
        Telefono: '',
        Email: ''
      },
      {
        Tipo_Tercero: 'TRABAJADOR',
        Tipo_Doc_Sunat: '1',
        Documento: '40302010',
        Razon_Social: 'Maria Garcia',
        Direccion: 'Calle Falsa 123',
        Telefono: '999888777',
        Email: 'mgarcia@ejemplo.com'
      }
    ];
    const ws = XLSX.utils.json_to_sheet(wsData);
    
    ws['!cols'] = [
      { wch: 15 }, // Tipo_Tercero
      { wch: 15 }, // Tipo_Doc_Sunat
      { wch: 20 }, // Documento
      { wch: 35 }, // Razon_Social
      { wch: 30 }, // Direccion
      { wch: 15 }, // Telefono
      { wch: 25 }  // Email
    ];

    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, "Plantilla_Directorio");
    
    XLSX.writeFile(wb, 'Plantilla_Importacion_Directorio.xlsx');
  };

  const handleFileUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    const reader = new FileReader();
    reader.onload = async (evt) => {
      try {
        const bstr = evt.target?.result;
        const wb = XLSX.read(bstr, { type: 'binary' });
        const wsname = wb.SheetNames[0];
        const ws = wb.Sheets[wsname];
        const data = XLSX.utils.sheet_to_json(ws);
        
        if (data.length === 0) {
          notify('El archivo Excel está vacío.', 'info');
          return;
        }

        const tercerosExcel = data.map((row: any) => ({
          tipo_tercero: String(row.Tipo_Tercero || row.tipo_tercero || 'CLIENTE'),
          tipo_documento_sunat: String(row.Tipo_Doc_Sunat || row.tipo_documento_sunat || '6'),
          documento_identidad: String(row.Documento || row.documento_identidad || ''),
          razon_social: String(row.Razon_Social || row.razon_social || ''),
          direccion: String(row.Direccion || row.direccion || ''),
          telefono: String(row.Telefono || row.telefono || ''),
          email: String(row.Email || row.email || '')
        })).filter(t => t.documento_identidad && t.razon_social);

        if (tercerosExcel.length === 0) {
          notify('No se encontraron registros válidos. Revisa que las columnas "Documento" y "Razon_Social" tengan datos.', 'error');
          return;
        }

        const res = await authFetch('/api/terceros/bulk', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ terceros: tercerosExcel })
        });

        if (!res.ok) {
          const errData = await res.json().catch(() => ({}));
          throw new Error(errData.error || 'Error en el servidor durante la importación');
        }
        
        const result = await res.json();
        notify(`¡Éxito! Se cargaron/actualizaron ${result.count} registros del directorio de forma masiva.`, 'success');
        fetchTerceros();
        fetchTiposTercero();
      } catch (error: any) {
        notify('Error procesando archivo: ' + error.message, 'error');
      }
      if (fileInputRef.current) fileInputRef.current.value = '';
    };
    reader.readAsBinaryString(file);
  };

  const handleEdit = (t: any) => {
    setEditingId(t.id);
    setDocumentLookupUbigeo(null);
    setFormData({
      tipo_tercero: t.tipo_tercero,
      tipo_documento_sunat: t.tipo_documento_sunat || '6',
      documento_identidad: t.documento_identidad,
      razon_social: t.razon_social,
      direccion: t.direccion || '',
      telefono: t.telefono || '',
      email: t.email || ''
    });
    setShowModal(true);
  };

  const handleDelete = async (id: number) => {
    const confirmed = await confirm({
      title: 'Eliminar registro',
      description: '¿Estás seguro de eliminar este registro?',
      confirmLabel: 'Eliminar',
      destructive: true,
    });
    if (!confirmed) return;
    try {
      const res = await authFetch(`/api/terceros/${id}`, { method: 'DELETE' });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
      fetchTerceros();
    } catch (error: any) {
      notify(error.message || 'Error al eliminar', 'error');
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const url = editingId ? `/api/terceros/${editingId}` : '/api/terceros';
      const method = editingId ? 'PUT' : 'POST';
      const datosParaGuardar = {
        ...formData,
        direccion: documentLookupUbigeo
          ? combinarDireccionConUbigeo(formData.direccion, documentLookupUbigeo)
          : formData.direccion,
      };

      const res = await authFetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(datosParaGuardar)
      });
      if (!res.ok) throw new Error('Error al guardar');
      
      resetForm();
      fetchTerceros();
    } catch (error) {
      console.error(error);
      notify('Error al guardar tercero', 'error');
    }
  };

  const resetForm = () => {
    setShowModal(false);
    setEditingId(null);
    setDocumentLookupUbigeo(null);
    setFormData({ 
      tipo_tercero: tiposTercero.length > 0 ? tiposTercero[0].nombre : 'CLIENTE', 
      tipo_documento_sunat: '6', 
      documento_identidad: '', 
      razon_social: '', 
      direccion: '', 
      telefono: '', 
      email: '' 
    });
  };

  const handleAddTipo = async (nombre: string) => {
    await authFetch('/api/tipos-tercero', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ nombre })
    });
    fetchTiposTercero();
  };

  const handleDeleteTipo = async (id: number) => {
    try {
      const res = await authFetch(`/api/tipos-tercero/${id}`, { method: 'DELETE' });
      if (!res.ok) {
        notify('No se puede eliminar el tipo de tercero. Puede estar en uso.', 'error');
      } else {
        fetchTiposTercero();
      }
    } catch (error) {
      console.error(error);
    }
  };

  useEffect(() => {
    const tipoDocumento = formData.tipo_documento_sunat;
    const documento = formData.documento_identidad.replace(/\D/g, '');
    const tipoConsulta = tipoDocumento === '6' ? 'ruc' : tipoDocumento === '1' ? 'dni' : null;
    const longitud = tipoConsulta === 'ruc' ? 11 : 8;
    setDocumentLookupUbigeo(null);
    if (!tipoConsulta || documento.length !== longitud) {
      setIsLookingUpDocument(false);
      return;
    }

    setIsLookingUpDocument(true);
    const requestId = ++documentLookupRef.current;
    const controller = new AbortController();
    const timeoutId = window.setTimeout(async () => {
      try {
        const response = await authFetch(`/api/terceros/buscar-${tipoConsulta}/${documento}`, {
          signal: controller.signal,
        });
        const result = await response.json().catch(() => ({}));
        if (!response.ok) throw new Error(result.error || `No se pudo consultar el ${tipoConsulta.toUpperCase()}.`);
        if (controller.signal.aborted) return;

        const ubigeo = {
          departamento: result.departamento,
          provincia: result.provincia,
          distrito: result.distrito,
        };
        setDocumentLookupUbigeo(ubigeo);
        setFormData((current) => {
          if (
            current.tipo_documento_sunat !== tipoDocumento ||
            current.documento_identidad.replace(/\D/g, '') !== documento
          ) return current;
          const direccionBase = current.direccion.trim();
          return {
            ...current,
            documento_identidad: result.documento_identidad || documento,
            razon_social: result.razon_social || current.razon_social,
            direccion: combinarDireccionConUbigeo(direccionBase, result) || current.direccion,
          };
        });
        notify('Datos encontrados. Revísalos antes de guardar.', 'success');
      } catch (error) {
        if (!controller.signal.aborted) {
          notify(error instanceof Error ? error.message : 'No se pudo consultar el documento.', 'error');
        }
      } finally {
        if (documentLookupRef.current === requestId) setIsLookingUpDocument(false);
      }
    }, 350);

    return () => {
      window.clearTimeout(timeoutId);
      controller.abort();
    };
  }, [formData.tipo_documento_sunat, formData.documento_identidad, notify]);

  const filteredTerceros = terceros.filter(t => 
    t.razon_social.toLowerCase().includes(searchTerm.toLowerCase()) || 
    t.documento_identidad.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold text-gray-900">Directorio (Clientes/Trabajadores/Proveedores)</h1>
        <div className="flex space-x-3">
          {hasPermiso('terceros', 'crear') && (
            <>
              <button 
                onClick={handleDownloadTemplate}
                className="bg-white border border-gray-300 text-gray-700 hover:bg-gray-50 px-4 py-2 rounded-lg flex items-center text-sm font-medium transition-colors shadow-sm"
                title="Descargar Plantilla Excel"
              >
                <Download className="w-4 h-4 mr-2" />
                Plantilla
              </button>
              <input 
                type="file" 
                accept=".xlsx, .xls" 
                className="hidden" 
                ref={fileInputRef} 
                onChange={handleFileUpload} 
              />
              <button 
                onClick={() => fileInputRef.current?.click()}
                className="bg-green-600 hover:bg-green-700 text-white px-4 py-2 rounded-lg flex items-center text-sm font-medium transition-colors shadow-sm"
              >
                <Upload className="w-4 h-4 mr-2" />
                Importar Excel
              </button>
              <button 
                onClick={() => setShowModal(true)}
                className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-lg flex items-center text-sm font-medium transition-colors shadow-sm"
              >
                <Plus className="w-4 h-4 mr-2" />
                Nuevo Registro
              </button>
            </>
          )}
        </div>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
        <div className="p-4 border-b border-gray-100 flex items-center">
          <div className="relative flex-1 max-w-md">
            <Search className="w-5 h-5 absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" />
            <input 
              type="text" 
              placeholder="Buscar por nombre o documento..." 
              value={searchTerm}
              onChange={e => setSearchTerm(e.target.value)}
              className="w-full pl-10 pr-4 py-2 border border-gray-200 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </div>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm text-gray-500">
            <thead className="text-xs text-gray-700 uppercase bg-gray-50">
              <tr>
                <th className="px-6 py-3">Tipo</th>
                <th className="px-6 py-3">Documento</th>
                <th className="px-6 py-3">Razón Social</th>
                <th className="px-6 py-3">Teléfono</th>
                <th className="px-6 py-3">Email</th>
                <th className="px-6 py-3 text-right">Acciones</th>
              </tr>
            </thead>
            <tbody>
              {filteredTerceros.map((t) => (
                <tr key={t.id} className="bg-white border-b hover:bg-gray-50">
                  <td className="px-6 py-4">
                    <span className={`px-2 py-1 rounded-full text-xs font-medium ${
                      t.tipo_tercero === 'CLIENTE' ? 'bg-indigo-100 text-indigo-800' : 
                      t.tipo_tercero === 'TRABAJADOR' ? 'bg-green-100 text-green-800' : 
                      'bg-orange-100 text-orange-800'
                    }`}>
                      {t.tipo_tercero}
                    </span>
                  </td>
                  <td className="px-6 py-4 font-medium text-gray-900">{t.documento_identidad}</td>
                  <td className="px-6 py-4">{t.razon_social}</td>
                  <td className="px-6 py-4">{t.telefono || '-'}</td>
                  <td className="px-6 py-4">{t.email || '-'}</td>
                  <td className="px-6 py-4 text-right">
                    {hasPermiso('terceros', 'editar') && (
                      <button onClick={() => handleEdit(t)} className="text-blue-600 hover:text-blue-800 mr-3" title="Editar">
                        <Edit2 className="w-4 h-4" />
                      </button>
                    )}
                    {hasPermiso('terceros', 'eliminar') && (
                      <button onClick={() => handleDelete(t.id)} className="text-red-600 hover:text-red-800" title="Eliminar">
                        <Trash2 className="w-4 h-4" />
                      </button>
                    )}
                  </td>
                </tr>
              ))}
              {filteredTerceros.length === 0 && (
                <tr>
                  <td colSpan={6} className="px-6 py-8 text-center text-gray-500">
                    {searchTerm ? 'No se encontraron registros que coincidan con la búsqueda' : 'No hay registros'}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>

      <Dialog open={showModal} onOpenChange={(open) => { if (!open) resetForm(); }}>
          <DialogContent className="max-w-md">
            <DialogHeader>
              <DialogTitle className="flex items-center gap-2">
                <Users className="size-5 text-blue-600" aria-hidden="true" />
                {editingId ? 'Editar Registro' : 'Nuevo Registro'}
              </DialogTitle>
              <DialogDescription className="sr-only">Formulario para crear o editar un registro del directorio.</DialogDescription>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="flex items-end space-x-2">
                <div className="flex-1">
                  <label htmlFor="tercero-tipo-select" className="block text-sm font-medium text-gray-700 mb-1">Tipo de Tercero</label>
                  <Select
                    value={formData.tipo_tercero}
                    onValueChange={value => setFormData({ ...formData, tipo_tercero: String(value ?? '') })}
                    items={tiposTercero.length > 0
                      ? tiposTercero.map(tipo => ({ value: tipo.nombre, label: tipo.nombre }))
                      : [{ value: 'CLIENTE', label: 'CLIENTE' }, { value: 'PROVEEDOR', label: 'PROVEEDOR' }]}
                  >
                    <SelectTrigger id="tercero-tipo-select"><SelectValue placeholder="Seleccione tipo..." /></SelectTrigger>
                    <SelectContent>
                    {tiposTercero.map(t => (
                        <SelectItem key={t.id} value={t.nombre}>{t.nombre}</SelectItem>
                    ))}
                    {tiposTercero.length === 0 && (
                      <>
                          <SelectItem value="CLIENTE">CLIENTE</SelectItem>
                          <SelectItem value="PROVEEDOR">PROVEEDOR</SelectItem>
                      </>
                    )}
                    </SelectContent>
                  </Select>
                </div>
                <button 
                  type="button"
                  onClick={() => setShowTiposModal(true)}
                  className="inline-flex size-10 items-center justify-center rounded-lg border border-gray-300 text-gray-500 transition-colors hover:bg-gray-50 hover:text-indigo-600 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500"
                  title="Gestionar Tipos de Tercero"
                >
                  <Settings className="w-5 h-5" />
                </button>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label htmlFor="tercero-documento-select" className="block text-sm font-medium text-gray-700 mb-1">Tipo Doc</label>
                  <Select
                    value={formData.tipo_documento_sunat}
                    onValueChange={value => setFormData({ ...formData, tipo_documento_sunat: String(value ?? '') })}
                    items={[
                      { value: '6', label: '6 - RUC' },
                      { value: '1', label: '1 - DNI' },
                      { value: '4', label: '4 - Carnet Extranjería' },
                      { value: '7', label: '7 - Pasaporte' },
                      { value: '0', label: '0 - Otros' },
                    ]}
                  >
                    <SelectTrigger id="tercero-documento-select"><SelectValue /></SelectTrigger>
                    <SelectContent>
                      <SelectItem value="6">6 - RUC</SelectItem>
                      <SelectItem value="1">1 - DNI</SelectItem>
                      <SelectItem value="4">4 - Carnet Extranjería</SelectItem>
                      <SelectItem value="7">7 - Pasaporte</SelectItem>
                      <SelectItem value="0">0 - Otros</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Número de Documento</label>
                  <div>
                    <input
                      required
                      type="text"
                      inputMode={formData.tipo_documento_sunat === '6' || formData.tipo_documento_sunat === '1' ? 'numeric' : 'text'}
                      maxLength={formData.tipo_documento_sunat === '6' ? 11 : formData.tipo_documento_sunat === '1' ? 8 : undefined}
                      value={formData.documento_identidad}
                      onChange={e => setFormData({...formData, documento_identidad: e.target.value})}
                      className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                    />
                    {isLookingUpDocument && (
                      <p className="mt-1 text-xs text-gray-500" role="status" aria-live="polite">
                        Consultando {formData.tipo_documento_sunat === '6' ? 'RUC' : 'DNI'}…
                      </p>
                    )}
                  </div>
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Razón Social / Nombre</label>
                <input 
                  required type="text" 
                  value={formData.razon_social} onChange={e => setFormData({...formData, razon_social: e.target.value})}
                  className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Dirección</label>
                <input 
                  type="text" 
                  value={formData.direccion}
                  onChange={e => setFormData({...formData, direccion: e.target.value})}
                  onBlur={e => {
                    const direccionIngresada = e.currentTarget.value;
                    const ubigeo = documentLookupUbigeo;
                    if (ubigeo) {
                      setFormData(current => ({
                        ...current,
                        direccion: combinarDireccionConUbigeo(direccionIngresada, ubigeo),
                      }));
                    }
                  }}
                  className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Teléfono</label>
                <input 
                  type="text" 
                  value={formData.telefono} onChange={e => setFormData({...formData, telefono: e.target.value})}
                  className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Email</label>
                <input 
                  type="email" 
                  value={formData.email} onChange={e => setFormData({...formData, email: e.target.value})}
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
              </div>
              <DialogFooter className="mt-2">
                <button 
                  type="button" onClick={resetForm}
                  className="inline-flex min-h-10 items-center justify-center rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 transition-colors hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2"
                >
                  Cancelar
                </button>
                <button 
                  type="submit"
                  disabled={isLookingUpDocument}
                  className="inline-flex min-h-10 items-center justify-center rounded-md bg-indigo-600 px-4 text-sm font-medium text-white transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:cursor-wait disabled:opacity-60"
                >
                  {isLookingUpDocument ? 'Consultando…' : 'Guardar'}
                </button>
              </DialogFooter>
            </form>
          </DialogContent>
      </Dialog>

      <ManageOptionsModal
        isOpen={showTiposModal}
        onClose={() => setShowTiposModal(false)}
        title="Gestionar Tipos de Tercero"
        items={tiposTercero}
        onAdd={handleAddTipo}
        onDelete={handleDeleteTipo}
        placeholder="Ej. TRANSPORTISTA, SOCIO..."
      />
      {confirmDialog}
    </div>
  );
}
