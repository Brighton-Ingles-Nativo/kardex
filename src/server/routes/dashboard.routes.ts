import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { toApiShape } from '../orm-utils.js';

const router = Router();

router.get('/dashboard', checkPermiso('dashboard', 'ver'), async (req, res) => {
  const empresaId = req.empresaId!;
  try {
    const now = new Date();
    const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    const weekStart = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 6);
    const [products, movementsThisMonth, entriesThisMonth, exitsThisMonth, recentMovements, weekMovements, pendingCancellations] = await Promise.all([
      prisma.producto.findMany({
        where: { empresaId },
        select: {
          id: true,
          codigo: true,
          nombre: true,
          unidadMedida: true,
          stockActual: true,
          stockMinimo: true,
          costoPromedio: true,
        },
      }),
      prisma.movimientoCabecera.count({ where: { empresaId, fecha: { gte: monthStart } } }),
      prisma.movimientoCabecera.count({ where: { empresaId, fecha: { gte: monthStart }, tipoOperacion: 'ENTRADA' } }),
      prisma.movimientoCabecera.count({ where: { empresaId, fecha: { gte: monthStart }, tipoOperacion: 'SALIDA' } }),
      prisma.movimientoCabecera.findMany({
        where: { empresaId },
        select: {
          id: true,
          fecha: true,
          tipoOperacion: true,
          tipoComprobante: true,
          serieComprobante: true,
          numeroComprobante: true,
          estado: true,
          tercero: { select: { razonSocial: true } },
          usuario: { select: { nombre: true } },
          _count: { select: { detalles: true } },
        },
        orderBy: [{ fecha: 'desc' }, { id: 'desc' }],
        take: 6,
      }),
      prisma.movimientoCabecera.findMany({
        where: { empresaId, fecha: { gte: weekStart } },
        select: { fecha: true, tipoOperacion: true },
      }),
      prisma.movimientoCabecera.count({ where: { empresaId, estado: 'SOLICITUD_ANULACION' } }),
    ]);

    const alerts = products.filter((product) =>
      Number(product.stockMinimo ?? 0) > 0
      && product.stockActual !== null
      && Number(product.stockActual) <= Number(product.stockMinimo),
    );
    const inventoryValue = products.reduce((total, product) =>
      total + Number(product.stockActual ?? 0) * Number(product.costoPromedio ?? 0), 0,
    );

    const formatDateKey = (date: Date) => [
      date.getFullYear(),
      String(date.getMonth() + 1).padStart(2, '0'),
      String(date.getDate()).padStart(2, '0'),
    ].join('-');
    const activityByDay = Array.from({ length: 7 }, (_, index) => {
      const date = new Date(weekStart);
      date.setDate(weekStart.getDate() + index);
      return {
        fecha: formatDateKey(date),
        etiqueta: date.toLocaleDateString('es-PE', { weekday: 'short', day: 'numeric' }).replace('.', ''),
        entradas: 0,
        salidas: 0,
      };
    });
    const activityIndex = new Map(activityByDay.map((day, index) => [day.fecha, index]));
    for (const movement of weekMovements) {
      if (!movement.fecha) continue;
      const index = activityIndex.get(formatDateKey(movement.fecha));
      if (index === undefined) continue;
      if (movement.tipoOperacion === 'ENTRADA') activityByDay[index].entradas += 1;
      if (movement.tipoOperacion === 'SALIDA') activityByDay[index].salidas += 1;
    }

    return res.json({
      totalProductos: products.length,
      valorInventario: inventoryValue,
      movimientosMes: movementsThisMonth,
      entradasMes: entriesThisMonth,
      salidasMes: exitsThisMonth,
      solicitudesAnulacion: pendingCancellations,
      actividadSemanal: activityByDay,
      ultimosMovimientos: toApiShape(recentMovements.map(({ tercero, usuario, _count, ...movement }) => ({
        ...movement,
        terceroNombre: tercero?.razonSocial ?? null,
        usuarioNombre: usuario?.nombre ?? null,
        detallesCount: _count.detalles,
      }))),
      alertasStockCount: alerts.length,
      alertasStock: toApiShape(alerts
        .sort((left, right) => Number(left.stockActual ?? 0) - Number(right.stockActual ?? 0))
        .slice(0, 5)),
    });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

export default router;
