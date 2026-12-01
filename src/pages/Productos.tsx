import React, { useState, useEffect, useRef } from 'react';
import { Plus, Search, Settings, Edit2, Trash2, Upload, Download } from 'lucide-react';
import * as XLSX from 'xlsx';
import ManageOptionsModal from '../components/ManageOptionsModal';
import { useAuth, authFetch } from '../contexts/AuthContext';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '../components/ui/dialog';
import { useConfirmDialog } from '../hooks/use-confirm-dialog';
import { useNotice } from '../contexts/NoticeContext';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '../components/ui/select';

const normalizeProductName = (value: string) =>
  value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();

const textSimilarity = (left: string, right: string) => {
  if (!left || !right) return 0;

  let previousRow = Array.from({ length: right.length + 1 }, (_, index) => index);
  for (let leftIndex = 1; leftIndex <= left.length; leftIndex++) {
    const currentRow = [leftIndex];
    for (let rightIndex = 1; rightIndex <= right.length; rightIndex++) {
      const substitutionCost = left[leftIndex - 1] === right[rightIndex - 1] ? 0 : 1;
      currentRow[rightIndex] = Math.min(
        currentRow[rightIndex - 1] + 1,
        previousRow[rightIndex] + 1,
        previousRow[rightIndex - 1] + substitutionCost,
      );
    }
    previousRow = currentRow;
  }

  return 1 - previousRow[right.length] / Math.max(left.length, right.length);
};

const productNameSimilarity = (query: string, productName: string) => {
  const queryWords = normalizeProductName(query).split(/\s+/).filter(Boolean);
  const productWords = normalizeProductName(productName).split(/\s+/).filter(Boolean);
  if (queryWords.length === 0 || productWords.length === 0) return 0;

  const wordScores = queryWords.map((queryWord) => Math.max(
    ...productWords.map((productWord) => textSimilarity(queryWord, productWord.slice(0, queryWord.length))),
  ));
  return wordScores.reduce((total, score) => total + score, 0) / wordScores.length;
};

const nextProductCode = (prefix: string, products: any[]) => {
  const numericSuffixes = products
    .map((product) => String(product.codigo ?? '').trim())
    .filter((code) => code.toUpperCase().startsWith(prefix.toUpperCase()))
    .map((code) => code.slice(prefix.length))
    .filter((suffix) => /^\d+$/.test(suffix));
  const highestNumber = numericSuffixes.reduce((highest, suffix) => Math.max(highest, Number(suffix)), -1);
  const width = Math.max(4, ...numericSuffixes.map((suffix) => suffix.length));
  return `${prefix}${String(highestNumber + 1).padStart(width, '0')}`;
};

const defaultProductUnit = (units: any[]) =>
  units.find((unit) => String(unit.nombre).trim().toUpperCase() === 'UND')?.nombre
  ?? units[0]?.nombre
  ?? 'UND';

export default function Productos() {
  const { hasPermiso } = useAuth();
  const { confirm, confirmDialog } = useConfirmDialog();
  const { notify } = useNotice();
  const [productos, setProductos] = useState<any[]>([]);
  const [unidades, setUnidades] = useState<any[]>([]);
  const [tiposExistencia, setTiposExistencia] = useState<any[]>([]);
  const [codigosBase, setCodigosBase] = useState<any[]>([]);
  const [showModal, setShowModal] = useState(false);
  const [showTiposModal, setShowTiposModal] = useState(false);
  const [showNameSuggestions, setShowNameSuggestions] = useState(false);
  const [activeNameSuggestion, setActiveNameSuggestion] = useState(-1);
  const [codigoBaseId, setCodigoBaseId] = useState('');
  const [editingId, setEditingId] = useState<number | null>(null);
  const [searchTerm, setSearchTerm] = useState('');
  const fileInputRef = useRef<HTMLInputElement>(null);
  
  const [formData, setFormData] = useState({
    codigo: '',
    nombre: '',
    unidad_medida: 'UND',
    tipo_mercaderia: 'MERCADERIA',
    codigo_existencia_sunat: '01',
    stock_actual: '0'
  });

  const normalizedNameQuery = normalizeProductName(formData.nombre);
  const nameSuggestions = normalizedNameQuery.length < 3
    ? []
    : [...new Map(
        productos
          .filter((product) => product.id !== editingId && typeof product.nombre === 'string')
          .map((product) => {
            const name = String(product.nombre).trim();
            return [normalizeProductName(name), { name, similarity: productNameSimilarity(formData.nombre, name) }] as const;
          })
          .filter(([, suggestion]) => suggestion.similarity >= 0.72)
      ).values()]
        .sort((left, right) => right.similarity - left.similarity || left.name.localeCompare(right.name, 'es'))
        .slice(0, 8)
        .map(({ name }) => name);
  const codigoBaseSeleccionado = codigosBase.find((base) => String(base.id) === codigoBaseId);
  const codigoCorrelativo = codigoBaseSeleccionado && formData.codigo.startsWith(codigoBaseSeleccionado.codigo)
    ? formData.codigo.slice(codigoBaseSeleccionado.codigo.length)
    : '';

  const chooseNameSuggestion = (name: string) => {
    setFormData((current) => ({ ...current, nombre: name }));
    setShowNameSuggestions(false);
    setActiveNameSuggestion(-1);
  };

  const handleNameKeyDown = (event: React.KeyboardEvent<HTMLInputElement>) => {
    if (!showNameSuggestions || nameSuggestions.length === 0) {
      if (event.key === 'ArrowDown' && nameSuggestions.length > 0) {
        event.preventDefault();
        setShowNameSuggestions(true);
        setActiveNameSuggestion(0);
      }
      return;
    }

    if (event.key === 'ArrowDown') {
      event.preventDefault();
      setActiveNameSuggestion((current) => (current + 1) % nameSuggestions.length);
    } else if (event.key === 'ArrowUp') {
      event.preventDefault();
      setActiveNameSuggestion((current) => (current <= 0 ? nameSuggestions.length - 1 : current - 1));
    } else if (event.key === 'Enter' && activeNameSuggestion >= 0) {
      event.preventDefault();
      chooseNameSuggestion(nameSuggestions[activeNameSuggestion]);
    } else if (event.key === 'Escape') {
      setShowNameSuggestions(false);
      setActiveNameSuggestion(-1);
    }
  };

  const handleCodigoBaseChange = (value: string | number | null) => {
    const id = String(value ?? '');
    const base = codigosBase.find((item) => String(item.id) === id);
    setCodigoBaseId(id);
    setFormData((current) => ({
      ...current,
      codigo: !base ? '' : nextProductCode(base.codigo, productos),
    }));
  };

  const handleCodigoCorrelativoChange = (value: string) => {
    if (!codigoBaseSeleccionado) return;
    const digits = value.replace(/\D/g, '');
    setFormData((current) => ({ ...current, codigo: `${codigoBaseSeleccionado.codigo}${digits}` }));
  };

  const fetchProductos = () => {
    authFetch('/api/productos')
      .then(res => res.json())
      .then(data => setProductos(data));
  };

  const fetchUnidades = () => {
    authFetch('/api/unidades')
      .then(res => res.json())
      .then(data => setUnidades(data));
  };

  const fetchTiposExistencia = () => {
    authFetch('/api/tipos-existencia')
      .then(res => res.json())
      .then(data => setTiposExistencia(data));
  };

  const fetchCodigosBase = async () => {
    try {
      const response = await authFetch('/api/codigos-producto');
      const data = await response.json().catch(() => null);
      if (!response.ok) throw new Error(data?.error || 'No se pudieron cargar los prefijos de producto.');
      if (!Array.isArray(data)) throw new Error('La respuesta de prefijos de producto no es válida.');
      setCodigosBase(data.filter((base: any) => base.estado === true));
    } catch (error) {
      console.error('Error al cargar prefijos de producto:', error);
      notify(error instanceof Error ? error.message : 'No se pudieron cargar los prefijos de producto.', 'error');
    }
  };

  useEffect(() => {
    fetchProductos();
    fetchUnidades();
    fetchTiposExistencia();
    fetchCodigosBase();
  }, []);

  useEffect(() => {
    if (editingId || unidades.length === 0) return;
    const unitName = defaultProductUnit(unidades);
    setFormData((current) => current.unidad_medida === unitName
      ? current
      : { ...current, unidad_medida: unitName });
  }, [editingId, unidades]);

  useEffect(() => {
    if (editingId || codigoBaseId || codigosBase.length === 0) return;
    setCodigoBaseId(String(codigosBase[0].id));
  }, [codigoBaseId, codigosBase, editingId]);

  useEffect(() => {
    if (editingId || !codigoBaseSeleccionado) return;
    setFormData((current) => ({
      ...current,
      codigo: nextProductCode(codigoBaseSeleccionado.codigo, productos),
    }));
  }, [codigoBaseId, codigoBaseSeleccionado, editingId, productos]);

  const handleDownloadTemplate = () => {
    const wsData = [
      {
        Codigo: 'EJEMPLO-001',
        Nombre: 'Producto de Ejemplo',
        Unidad_Medida: 'UNIDAD',
        Tipo_Mercaderia: 'MERCADERIA',
        Stock_Minimo: 5,
        Codigo_Sunat: '01'
      }
    ];
    const ws = XLSX.utils.json_to_sheet(wsData);
    
    // Mejorar el ancho de las columnas
    ws['!cols'] = [
      { wch: 15 }, // Codigo
      { wch: 35 }, // Nombre
      { wch: 15 }, // Unidad_Medida
      { wch: 18 }, // Tipo_Mercaderia
      { wch: 15 }, // Stock_Minimo
      { wch: 15 }  // Codigo_Sunat
    ];

    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, "Plantilla_Productos");
    
    XLSX.writeFile(wb, 'Plantilla_Importacion_Productos.xlsx');
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!editingId && !codigoBaseSeleccionado) {
      notify('Selecciona un prefijo para el código del producto.', 'error');
      return;
    }
    if (!editingId && codigoBaseSeleccionado?.es_activo && !/^\d+$/.test(codigoCorrelativo)) {
      notify('Ingresa solo números en el correlativo del activo.', 'error');
      return;
    }
    try {
      const url = editingId ? `/api/productos/${editingId}` : '/api/productos';
      const method = editingId ? 'PUT' : 'POST';
      const payload = editingId
        ? formData
        : {
            ...formData,
            codigo_base_id: Number(codigoBaseId),
            codigo_correlativo: codigoBaseSeleccionado?.es_activo ? codigoCorrelativo : undefined,
          };
      
      const res = await authFetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      
      if (!res.ok) {
        const data = await res.json().catch(() => ({}));
        throw new Error(data.error || 'Error al guardar');
      }
      
      setShowModal(false);
      setEditingId(null);
      setCodigoBaseId('');
      setShowNameSuggestions(false);
      setActiveNameSuggestion(-1);
      setFormData({ codigo: '', nombre: '', unidad_medida: defaultProductUnit(unidades), tipo_mercaderia: 'MERCADERIA', codigo_existencia_sunat: '01', stock_actual: '0' });
      fetchProductos();
    } catch (error) {
      console.error(error);
      notify('Error al guardar producto', 'error');
    }
  };

  const handleEdit = (prod: any) => {
    setEditingId(prod.id);
    setCodigoBaseId('');
    setFormData({
      codigo: prod.codigo,
      nombre: prod.nombre,
      unidad_medida: prod.unidad_medida,
      tipo_mercaderia: prod.tipo_mercaderia,
      codigo_existencia_sunat: prod.codigo_existencia_sunat || '01',
      stock_actual: prod.stock_actual?.toString() || '0'
    });
    setShowModal(true);
  };

  const handleDeleteProduct = async (id: number) => {
    const confirmed = await confirm({
      title: 'Eliminar producto',
      description: '¿Estás seguro de eliminar este producto?',
      confirmLabel: 'Eliminar',
      destructive: true,
    });
    if (!confirmed) return;
    try {
      const res = await authFetch(`/api/productos/${id}`, { method: 'DELETE' });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
      fetchProductos();
    } catch (error: any) {
      notify(error.message || 'Error al eliminar', 'error');
    }
  };

  const handleAddTipo = async (nombre: string, codigoSunat?: string) => {
    const res = await authFetch('/api/tipos-existencia', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ nombre, codigo_sunat: codigoSunat })
    });
    if (!res.ok) {
      const data = await res.json();
      throw new Error(data.error || 'No se pudo agregar el tipo de existencia.');
    }
    fetchTiposExistencia();
  };

  const handleDeleteTipo = async (id: number) => {
    try {
      const res = await authFetch(`/api/tipos-existencia/${id}`, { method: 'DELETE' });
      if (!res.ok) {
        notify('No se puede eliminar el tipo. Puede estar asociado a algún producto.', 'error');
      } else {
        fetchTiposExistencia();
      }
    } catch (error) {
      console.error(error);
    }
  };

  const resetForm = () => {
    setShowModal(false);
    setEditingId(null);
    setCodigoBaseId('');
    setShowNameSuggestions(false);
    setActiveNameSuggestion(-1);
    setFormData({ codigo: '', nombre: '', unidad_medida: defaultProductUnit(unidades), tipo_mercaderia: 'MERCADERIA', codigo_existencia_sunat: '01', stock_actual: '0' });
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

        const productosExcel = data.map((row: any) => ({
          codigo: String(row.Codigo || row.codigo || ''),
          nombre: String(row.Nombre || row.nombre || ''),
          unidad_medida: String(row.Unidad_Medida || row.Unidad || row.unidad_medida || 'UNIDAD'),
          tipo_mercaderia: String(row.Tipo_Mercaderia || row.Tipo || row.tipo_mercaderia || 'MERCADERIA'),
          stock_minimo: Number(row.Stock_Minimo || row.stock_minimo || 0),
          codigo_existencia_sunat: String(row.Codigo_Sunat || row.codigo_existencia_sunat || '01')
        })).filter(p => p.codigo && p.nombre);

        if (productosExcel.length === 0) {
          notify('No se encontraron productos válidos. Asegúrate de que las columnas tengan los títulos "Codigo" y "Nombre".', 'error');
          return;
        }

        const res = await authFetch('/api/productos/bulk', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ productos: productosExcel })
        });

        if (!res.ok) {
          const errData = await res.json().catch(() => ({}));
          throw new Error(errData.error || 'Error en el servidor durante la importación');
        }
        const result = await res.json();
        
        notify(`¡Éxito! Se cargaron/actualizaron ${result.count} productos de forma masiva.`, 'success');
        fetchProductos();
        fetchUnidades();
        fetchTiposExistencia();
      } catch (error: any) {
        notify('Error procesando archivo: ' + error.message, 'error');
      }
      if (fileInputRef.current) fileInputRef.current.value = '';
    };
    reader.readAsBinaryString(file);
  };

  const filteredProductos = productos.filter(prod => 
    prod.nombre.toLowerCase().includes(searchTerm.toLowerCase()) || 
    prod.codigo.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold text-gray-900">Productos</h1>
        <div className="flex space-x-3">
          {hasPermiso('productos', 'crear') && (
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
                Nuevo Producto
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
              placeholder="Buscar productos..." 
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
                <th className="px-6 py-3">Código</th>
                <th className="px-6 py-3">Nombre</th>
                <th className="px-6 py-3">U.M.</th>
                <th className="px-6 py-3">Tipo</th>
                <th className="px-6 py-3 text-right">Stock Mín.</th>
                <th className="px-6 py-3 text-right">Stock</th>
                <th className="px-6 py-3 text-right">Costo Promedio</th>
                <th className="px-6 py-3 text-right">Acciones</th>
              </tr>
            </thead>
            <tbody>
              {filteredProductos.map((prod) => (
                <tr key={prod.id} className="bg-white border-b hover:bg-gray-50">
                  <td className="px-6 py-4 font-medium text-gray-900">{prod.codigo}</td>
                  <td className="px-6 py-4">{prod.nombre}</td>
                  <td className="px-6 py-4">{prod.unidad_medida}</td>
                  <td className="px-6 py-4">{prod.tipo_mercaderia}</td>
                  <td className="px-6 py-4 text-right text-gray-500">{prod.stock_minimo}</td>
                  <td className="px-6 py-4 text-right font-medium">
                    <span className={prod.stock_actual <= prod.stock_minimo && prod.stock_minimo > 0 ? 'text-red-600 font-bold' : ''}>
                      {prod.stock_actual}
                    </span>
                  </td>
                  <td className="px-6 py-4 text-right">S/ {prod.costo_promedio.toFixed(4)}</td>
                  <td className="px-6 py-4 text-right">
                    {hasPermiso('productos', 'editar') && (
                      <button onClick={() => handleEdit(prod)} className="text-blue-600 hover:text-blue-800 mr-3" title="Editar">
                        <Edit2 className="w-4 h-4" />
                      </button>
                    )}
                    {hasPermiso('productos', 'eliminar') && (
                      <button onClick={() => handleDeleteProduct(prod.id)} className="text-red-600 hover:text-red-800" title="Eliminar">
                        <Trash2 className="w-4 h-4" />
                      </button>
                    )}
                  </td>
                </tr>
              ))}
              {filteredProductos.length === 0 && (
                <tr>
                  <td colSpan={8} className="px-6 py-8 text-center text-gray-500">
                    {searchTerm ? 'No se encontraron productos que coincidan con la búsqueda' : 'No hay productos registrados'}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>

      <Dialog open={showModal} onOpenChange={(open) => { if (!open) resetForm(); }}>
          <DialogContent className="max-w-xl">
            <DialogHeader>
              <DialogTitle>{editingId ? 'Editar Producto' : 'Nuevo Producto'}</DialogTitle>
              <DialogDescription className="sr-only">Formulario para crear o editar un producto.</DialogDescription>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="flex min-w-0 items-end gap-2">
                <div className="min-w-0 flex-1">
                  <label htmlFor="producto-existencia-select" className="block text-sm font-medium text-gray-700 mb-1">Tipo Existencia</label>
                  <Select
                    value={formData.codigo_existencia_sunat}
                    onValueChange={value => {
                      const val = String(value ?? '');
                      const tipoObj = tiposExistencia.find(t => t.codigo_sunat === val);
                      setFormData({...formData, codigo_existencia_sunat: val, tipo_mercaderia: tipoObj ? tipoObj.nombre : 'MERCADERIA'});
                    }}
                    items={tiposExistencia.length > 0
                      ? tiposExistencia.map(tipo => ({ value: tipo.codigo_sunat, label: tipo.nombre }))
                      : [{ value: '01', label: 'MERCADERIA' }]}
                  >
                    <SelectTrigger id="producto-existencia-select"><SelectValue placeholder="Seleccione tipo..." /></SelectTrigger>
                    <SelectContent>
                    {tiposExistencia.map(t => (
                        <SelectItem key={t.id} value={t.codigo_sunat}>{t.nombre}</SelectItem>
                    ))}
                    {tiposExistencia.length === 0 && (
                        <SelectItem value="01">MERCADERIA</SelectItem>
                    )}
                    </SelectContent>
                  </Select>
                </div>
                <button
                  type="button"
                  onClick={() => setShowTiposModal(true)}
                  className="inline-flex size-10 shrink-0 items-center justify-center rounded-lg border border-gray-300 text-gray-500 transition-colors hover:bg-gray-50 hover:text-indigo-600 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500"
                  title="Gestionar Tipos de Existencia"
                >
                  <Settings className="w-5 h-5" />
                </button>
              </div>
              {editingId ? (
                <div>
                  <label htmlFor="producto-codigo-input" className="block text-sm font-medium text-gray-700 mb-1">Código</label>
                  <input
                    id="producto-codigo-input"
                    required
                    type="text"
                    value={formData.codigo}
                    onChange={(event) => setFormData({ ...formData, codigo: event.target.value })}
                    className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                  />
                </div>
              ) : (
                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                  <div>
                    <label htmlFor="producto-prefijo-select" className="block text-sm font-medium text-gray-700 mb-1">Prefijo del código</label>
                    <Select
                      value={codigoBaseId}
                      onValueChange={handleCodigoBaseChange}
                      items={codigosBase.map((base) => ({
                        value: String(base.id),
                        label: `${base.codigo} - ${base.nombre}`,
                      }))}
                    >
                      <SelectTrigger id="producto-prefijo-select"><SelectValue placeholder="Selecciona un prefijo..." /></SelectTrigger>
                      <SelectContent>
                        {codigosBase.map((base) => (
                          <SelectItem key={base.id} value={String(base.id)}>{base.codigo} - {base.nombre}</SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>
                  <div>
                    <label htmlFor="producto-codigo-input" className="block text-sm font-medium text-gray-700 mb-1">Código</label>
                    {codigoBaseSeleccionado?.es_activo ? (
                      <div className="flex">
                        <span className="inline-flex items-center rounded-l-lg border border-r-0 border-gray-300 bg-gray-100 px-3 font-mono text-sm text-gray-600">
                          {codigoBaseSeleccionado.codigo}
                        </span>
                        <input
                          id="producto-codigo-input"
                          required
                          type="text"
                          inputMode="numeric"
                          pattern="[0-9]*"
                          aria-label="Correlativo numérico del código"
                          placeholder="0000"
                          value={codigoCorrelativo}
                          onChange={(event) => handleCodigoCorrelativoChange(event.target.value)}
                          className="min-w-0 flex-1 rounded-r-lg border border-gray-300 px-3 py-2 font-mono outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                        />
                      </div>
                    ) : (
                      <input
                        id="producto-codigo-input"
                        type="text"
                        readOnly
                        value={formData.codigo}
                        placeholder={codigoBaseSeleccionado ? 'Generando código...' : 'Selecciona un prefijo'}
                        className="w-full rounded-lg border border-gray-300 bg-gray-50 px-3 py-2 font-mono text-gray-600 outline-none"
                      />
                    )}
                  </div>
                </div>
              )}
              <div>
                <label htmlFor="producto-nombre-input" className="block text-sm font-medium text-gray-700 mb-1">Nombre</label>
                <div className="relative">
                  <input
                  id="producto-nombre-input"
                  required type="text" 
                  role="combobox"
                  aria-autocomplete="list"
                  aria-expanded={showNameSuggestions && nameSuggestions.length > 0}
                  aria-controls="producto-nombre-sugerencias"
                  aria-activedescendant={activeNameSuggestion >= 0 ? `producto-nombre-sugerencia-${activeNameSuggestion}` : undefined}
                  autoComplete="off"
                  value={formData.nombre}
                  onFocus={() => setShowNameSuggestions(true)}
                  onBlur={() => { setShowNameSuggestions(false); setActiveNameSuggestion(-1); }}
                  onKeyDown={handleNameKeyDown}
                  onChange={e => {
                    setFormData({ ...formData, nombre: e.target.value });
                    setShowNameSuggestions(true);
                    setActiveNameSuggestion(-1);
                  }}
                  className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                  />
                  {showNameSuggestions && nameSuggestions.length > 0 && (
                    <div
                      id="producto-nombre-sugerencias"
                      role="listbox"
                      aria-label="Sugerencias de nombres de productos"
                      className="absolute z-20 mt-1 max-h-56 w-full overflow-y-auto rounded-lg border border-gray-200 bg-white py-1 shadow-lg"
                    >
                      {nameSuggestions.map((name, index) => (
                        <button
                          key={`${normalizeProductName(name)}-${index}`}
                          id={`producto-nombre-sugerencia-${index}`}
                          type="button"
                          role="option"
                          aria-selected={activeNameSuggestion === index}
                          tabIndex={-1}
                          onPointerDown={(event) => event.preventDefault()}
                          onMouseEnter={() => setActiveNameSuggestion(index)}
                          onClick={() => chooseNameSuggestion(name)}
                          className={`block w-full px-3 py-2 text-left text-sm ${activeNameSuggestion === index ? 'bg-indigo-50 text-indigo-900' : 'text-gray-700 hover:bg-gray-50'}`}
                        >
                          {name}
                        </button>
                      ))}
                    </div>
                  )}
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Stock</label>
                <input 
                  required type="number" min="0" step="0.01"
                  value={formData.stock_actual} onChange={e => setFormData({...formData, stock_actual: e.target.value})}
                  className="w-full rounded-lg border border-gray-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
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
                  className="inline-flex min-h-10 items-center justify-center rounded-md bg-indigo-600 px-4 text-sm font-medium text-white transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2"
                >
                  Guardar
                </button>
              </DialogFooter>
            </form>
          </DialogContent>
      </Dialog>

      <ManageOptionsModal
        isOpen={showTiposModal}
        onClose={() => setShowTiposModal(false)}
        title="Gestionar Tipos de Existencia"
        items={tiposExistencia}
        onAdd={handleAddTipo}
        onDelete={handleDeleteTipo}
        deleteDescription="El tipo se desactivará y dejará de aparecer en nuevos formularios. Se conservará para los registros existentes."
        codeLabel="Código SUNAT"
        placeholder="Ej. SUMINISTROS, REPUESTOS..."
      />
      {confirmDialog}
    </div>
  );
}
