import React, { useState, useEffect } from 'react';
import { FileSpreadsheet } from 'lucide-react';
import SearchableSelect from '../components/SearchableSelect';
import { authFetch } from '../contexts/AuthContext';

export default function Kardex() {
  const [productos, setProductos] = useState<any[]>([]);
  const [selectedProducto, setSelectedProducto] = useState<string>('');
  const [kardexData, setKardexData] = useState<any[]>([]);

  useEffect(() => {
    authFetch('/api/productos')
      .then(res => res.json())
      .then(data => setProductos(data));
  }, []);

  useEffect(() => {
    if (selectedProducto) {
      authFetch(`/api/kardex/${selectedProducto}`)
        .then(res => res.json())
        .then(data => setKardexData(data));
    } else {
      setKardexData([]);
    }
  }, [selectedProducto]);

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold text-gray-900">Kardex Valorizado</h1>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4">
        <div className="max-w-md">
          <label className="block text-sm font-medium text-gray-700 mb-1">Seleccionar Producto</label>
          <SearchableSelect
            value={selectedProducto}
            onChange={val => setSelectedProducto(val)}
            options={productos.map(p => ({
              value: p.id,
              label: p.nombre,
              sublabel: p.codigo
            }))}
            placeholder="Seleccione un producto..."
          />
        </div>
      </div>

      {selectedProducto && (
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
          <div className="px-6 py-4 border-b border-gray-100 flex justify-between items-center bg-gray-50">
            <h3 className="text-lg font-medium text-gray-900 flex items-center">
              <FileSpreadsheet className="w-5 h-5 mr-2 text-blue-600" />
              Detalle de Movimientos (Método Promedio Ponderado)
            </h3>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm text-gray-500 border-collapse">
              <thead className="text-xs text-gray-700 uppercase bg-gray-100">
                <tr>
                  <th rowSpan={2} className="px-4 py-3 border border-gray-200">Fecha</th>
                  <th rowSpan={2} className="px-4 py-3 border border-gray-200">Operación</th>
                  <th rowSpan={2} className="px-4 py-3 border border-gray-200">Comprobante</th>
                  <th colSpan={3} className="px-4 py-2 border border-gray-200 text-center bg-blue-50">Entradas / Salidas</th>
                  <th colSpan={3} className="px-4 py-2 border border-gray-200 text-center bg-green-50">Saldos</th>
                </tr>
                <tr>
                  <th className="px-4 py-2 border border-gray-200 text-right bg-blue-50/50">Cant.</th>
                  <th className="px-4 py-2 border border-gray-200 text-right bg-blue-50/50">C.U.</th>
                  <th className="px-4 py-2 border border-gray-200 text-right bg-blue-50/50">Total</th>
                  <th className="px-4 py-2 border border-gray-200 text-right bg-green-50/50">Cant.</th>
                  <th className="px-4 py-2 border border-gray-200 text-right bg-green-50/50">C.U.</th>
                  <th className="px-4 py-2 border border-gray-200 text-right bg-green-50/50">Total</th>
                </tr>
              </thead>
              <tbody>
                {kardexData.map((row, i) => (
                  <tr key={i} className="bg-white hover:bg-gray-50">
                    <td className="px-4 py-3 border border-gray-200">{new Date(row.fecha).toLocaleDateString()}</td>
                    <td className="px-4 py-3 border border-gray-200 font-medium">
                      {row.codigo_operacion_sunat ? `${row.codigo_operacion_sunat} - ` : ''}{row.tipo_operacion}
                    </td>
                    <td className="px-4 py-3 border border-gray-200 text-gray-600 text-xs">
                      {row.tipo_comprobante} {row.serie_comprobante ? `${row.serie_comprobante}-` : ''}{row.numero_comprobante}
                    </td>
                    
                    {/* Transaccion */}
                    <td className={`px-4 py-3 border border-gray-200 text-right ${row.tipo_operacion === 'ENTRADA' ? 'text-blue-600' : 'text-red-600'}`}>
                      {row.cantidad}
                    </td>
                    <td className="px-4 py-3 border border-gray-200 text-right">S/ {row.costo_unitario.toFixed(4)}</td>
                    <td className={`px-4 py-3 border border-gray-200 text-right font-medium ${row.tipo_operacion === 'ENTRADA' ? 'text-blue-600' : 'text-red-600'}`}>
                      S/ {row.costo_total.toFixed(2)}
                    </td>

                    {/* Saldos */}
                    <td className="px-4 py-3 border border-gray-200 text-right font-bold bg-gray-50/50">{row.saldo_cantidad}</td>
                    <td className="px-4 py-3 border border-gray-200 text-right bg-gray-50/50">S/ {row.saldo_costo_unitario.toFixed(4)}</td>
                    <td className="px-4 py-3 border border-gray-200 text-right font-bold bg-gray-50/50">S/ {row.saldo_costo_total.toFixed(2)}</td>
                  </tr>
                ))}
                {kardexData.length === 0 && (
                  <tr>
                    <td colSpan={9} className="px-4 py-8 text-center text-gray-500 border border-gray-200">
                      No hay movimientos registrados para este producto
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  );
}
