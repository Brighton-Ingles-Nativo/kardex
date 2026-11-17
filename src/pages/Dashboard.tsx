import React, { useEffect, useState } from 'react';
import { Package, DollarSign, ArrowRightLeft, AlertTriangle } from 'lucide-react';
import { authFetch } from '../contexts/AuthContext';

export default function Dashboard() {
  const [stats, setStats] = useState<any>(null);

  useEffect(() => {
    authFetch('/api/dashboard')
      .then(res => res.json())
      .then(data => setStats(data));
  }, []);

  if (!stats) return <div>Cargando...</div>;

  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-bold text-gray-900">Dashboard</h1>
      
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6 flex items-center">
          <div className="p-3 rounded-full bg-blue-50 text-blue-600 mr-4">
            <Package className="w-6 h-6" />
          </div>
          <div>
            <p className="text-sm font-medium text-gray-500">Total Productos</p>
            <p className="text-2xl font-bold text-gray-900">{stats.totalProductos}</p>
          </div>
        </div>
        
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6 flex items-center">
          <div className="p-3 rounded-full bg-green-50 text-green-600 mr-4">
            <DollarSign className="w-6 h-6" />
          </div>
          <div>
            <p className="text-sm font-medium text-gray-500">Valor Inventario</p>
            <p className="text-2xl font-bold text-gray-900">${stats.valorInventario.toFixed(2)}</p>
          </div>
        </div>

        <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6 flex items-center">
          <div className="p-3 rounded-full bg-purple-50 text-purple-600 mr-4">
            <ArrowRightLeft className="w-6 h-6" />
          </div>
          <div>
            <p className="text-sm font-medium text-gray-500">Movimientos Recientes</p>
            <p className="text-2xl font-bold text-gray-900">{stats.ultimosMovimientos.length}</p>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-6">
          <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
            <div className="px-6 py-4 border-b border-gray-100">
              <h3 className="text-lg font-medium text-gray-900">Últimos Movimientos</h3>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm text-gray-500">
                <thead className="text-xs text-gray-700 uppercase bg-gray-50">
                  <tr>
                    <th className="px-6 py-3">Fecha</th>
                    <th className="px-6 py-3">Operación</th>
                    <th className="px-6 py-3">Estado</th>
                    <th className="px-6 py-3">Comprobante</th>
                    <th className="px-6 py-3">Tercero</th>
                    <th className="px-6 py-3">Producto</th>
                    <th className="px-6 py-3 text-right">Cantidad</th>
                  </tr>
                </thead>
                <tbody>
                  {stats.ultimosMovimientos.map((mov: any, i: number) => (
                    <tr key={i} className="bg-white border-b hover:bg-gray-50">
                      <td className="px-6 py-4">{new Date(mov.fecha).toLocaleString()}</td>
                      <td className="px-6 py-4">
                        <span className={`px-2 py-1 rounded-full text-xs font-medium ${
                          mov.tipo_operacion === 'ENTRADA' ? 'bg-green-100 text-green-800' : 'bg-red-100 text-red-800'
                        }`}>
                          {mov.tipo_operacion}
                        </span>
                      </td>
                      <td className="px-6 py-4">
                        <span className={`px-2 py-1 rounded-full text-xs font-medium ${
                          mov.estado === 'CONFIRMADO' ? 'bg-blue-100 text-blue-800' : 
                          mov.estado === 'BORRADOR' ? 'bg-gray-100 text-gray-800' : 'bg-red-100 text-red-800'
                        }`}>
                          {mov.estado}
                        </span>
                      </td>
                      <td className="px-6 py-4">{mov.numero_comprobante}</td>
                      <td className="px-6 py-4 text-gray-600">{mov.tercero_nombre || '-'}</td>
                      <td className="px-6 py-4">{mov.producto_nombre}</td>
                      <td className="px-6 py-4 text-right font-medium">{mov.cantidad}</td>
                    </tr>
                  ))}
                  {stats.ultimosMovimientos.length === 0 && (
                    <tr>
                      <td colSpan={7} className="px-6 py-8 text-center text-gray-500">No hay movimientos recientes</td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* Alertas de Stock */}
        <div className="lg:col-span-1">
          <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6">
            <div className="flex items-center justify-between mb-4">
              <h2 className="text-lg font-bold text-gray-900 flex items-center">
                <AlertTriangle className="w-5 h-5 mr-2 text-amber-500" />
                Alertas de Inventario
              </h2>
            </div>
            <div className="space-y-4">
              {stats.alertasStock?.map((prod: any) => (
                <div key={prod.id} className="flex items-center justify-between p-3 bg-amber-50 rounded-lg border border-amber-100">
                  <div>
                    <p className="font-medium text-amber-900">{prod.nombre}</p>
                    <p className="text-sm text-amber-700">Código: {prod.codigo}</p>
                  </div>
                  <div className="text-right">
                    <p className="font-bold text-red-600">{prod.stock_actual} {prod.unidad_medida}</p>
                    <p className="text-xs text-amber-700">Mínimo: {prod.stock_minimo}</p>
                  </div>
                </div>
              ))}
              {(!stats.alertasStock || stats.alertasStock.length === 0) && (
                <p className="text-sm text-gray-500 text-center py-4">No hay alertas de stock bajo.</p>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
