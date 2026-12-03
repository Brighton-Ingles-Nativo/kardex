import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { parseId, toApiShape } from '../orm-utils.js';
import { comprobanteUrl } from '../comprobantes.js';
import { applyKardex, serializableTransaction } from '../services/kardex.service.js';
import { emitDataChanged } from '../realtime.js';

const router = Router();

function nullableId(value: unknown): number | null {
  if (value === undefined || value === null || value === '') return null;
  const id = Number(value);
  return Number.isSafeInteger(id) && id > 0 ? id : null;
}

router.get('/movimientos', checkPermiso('movimientos', 'ver'), async (req, res) => {
  try {
    const requestedLimit = Number(req.query.limit);
    const take = Number.isSafeInteger(requestedLimit) && requestedLimit > 0
      ? Math.min(requestedLimit, 100)
      : undefined;
    const records = await prisma.movimientoCabecera.findMany({
      where: { empresaId: req.empresaId! },
      include: { tercero: true, area: true, proyecto: true, centroCosto: true },
      ...(take ? { take } : {}),
      orderBy: [{ fecha: 'desc' }, { id: 'desc' }],
    });
    return res.json(records.map((record) => toApiShape({
      ...record,
      documentoPdf: comprobanteUrl(record.documentoPdf, req.empresaId!),
      terceroNombre: record.tercero?.razonSocial ?? null,
      areaNombre: record.area?.nombre ?? null,
      proyectoNombre: record.proyecto?.nombre ?? null,
      centroCostoNombre: record.centroCosto?.nombre ?? null,
      tercero: undefined, area: undefined, proyecto: undefined, centroCosto: undefined,
    })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

router.get('/movimientos/detalles', checkPermiso('movimientos', 'ver'), async (req, res) => {
  try {
    const records = await prisma.movimientoCabecera.findMany({
      where: { empresaId: req.empresaId! },
      include: {
        tercero: true,
        area: true,
        proyecto: true,
        centroCosto: true,
        detalles: { include: { producto: true }, orderBy: { id: 'asc' } },
      },
      orderBy: { fecha: 'desc' },
    });
    const rows = records.flatMap((header) => header.detalles.flatMap((detail) => {
      const product = detail.producto;
      if (!product && !detail.productoNombre) return [];
      return [{
        id: header.id, fecha: header.fecha, tipo_operacion: header.tipoOperacion,
        codigo_operacion_sunat: header.codigoOperacionSunat, numero_comprobante: header.numeroComprobante,
        serie_comprobante: header.serieComprobante, tipo_comprobante: header.tipoComprobante,
        estado: header.estado, moneda: header.moneda, tipo_cambio: header.tipoCambio,
        observaciones: header.observaciones, tercero_nombre: header.tercero?.razonSocial ?? null,
        tercero_documento: header.tercero?.documentoIdentidad ?? null,
        area_nombre: header.area?.nombre ?? null,
        proyecto_nombre: detail.proyectoNombre ?? header.proyecto?.nombre ?? null,
        centro_costo_nombre: detail.centroCostoNombre ?? header.centroCosto?.nombre ?? null,
        cantidad: detail.cantidad, precio_unitario: detail.precioUnitario,
        porcentaje_descuento: detail.porcentajeDescuento, porcentaje_impuesto: detail.porcentajeImpuesto,
        costo_unitario: detail.costoUnitario, costo_total: detail.costoTotal,
        producto_codigo: product?.codigo ?? null,
        producto_nombre: detail.productoNombre ?? product?.nombre ?? null,
      }];
    }));
    return res.json(rows);
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

router.post('/movimientos', checkPermiso('movimientos', 'crear'), async (req: any, res) => {
  const empresaId = req.empresaId as number;
  const {
    tipo_operacion, tipo_comprobante, serie_comprobante = '', numero_comprobante, observaciones,
    detalles, tercero_id, area_id, proyecto_id, centro_costo_id, documento_pdf,
    estado = 'CONFIRMADO', moneda = 'PEN', tipo_cambio = 1, codigo_operacion_sunat = '02',
  } = req.body;
  if (!Array.isArray(detalles)) return res.status(400).json({ error: 'detalles debe ser un array' });
  try {
    const header = await serializableTransaction(async (tx) => {
      const movement = await tx.movimientoCabecera.create({
        data: {
          empresaId,
          tipoOperacion: tipo_operacion, tipoComprobante: tipo_comprobante,
          serieComprobante: serie_comprobante, numeroComprobante: numero_comprobante,
          observaciones, terceroId: nullableId(tercero_id), areaId: nullableId(area_id),
          proyectoId: nullableId(proyecto_id), centroCostoId: nullableId(centro_costo_id),
          documentoPdf: comprobanteUrl(documento_pdf || null, empresaId), estado, moneda, tipoCambio: Number(tipo_cambio),
          codigoOperacionSunat: codigo_operacion_sunat, usuarioId: req.usuario.id,
        },
      });
      const headerForKardex = { id: movement.id, empresaId, tipoOperacion: movement.tipoOperacion, estado: movement.estado, moneda: movement.moneda, tipoCambio: movement.tipoCambio };
      for (const item of detalles) {
        const productoId = Number(item.producto_id);
        const product = await tx.producto.findUnique({ where: { empresaId_id: { empresaId, id: productoId } } });
        if (!product) throw new Error(`Producto ${item.producto_id} no encontrado`);
        const centroCostoId = nullableId(item.centro_costo_id);
        const proyectoId = nullableId(item.proyecto_id);
        const centroCosto = centroCostoId === null ? null : await tx.centroCosto.findUnique({ where: { empresaId_id: { empresaId, id: centroCostoId } } });
        const proyecto = proyectoId === null ? null : await tx.proyecto.findUnique({ where: { empresaId_id: { empresaId, id: proyectoId } } });
        if (centroCostoId !== null && !centroCosto) throw new Error(`Centro de costo ${centroCostoId} no encontrado`);
        if (proyectoId !== null && !proyecto) throw new Error(`Proyecto ${proyectoId} no encontrado`);
        const quantity = Number(item.cantidad);
        const unitPrice = Number(item.precio_unitario) || 0;
        const discount = Number(item.porcentaje_descuento) || 0;
        const tax = Number(item.porcentaje_impuesto) || 0;
        const netUnitCost = unitPrice * (1 - discount / 100);
        const documentTotal = quantity * netUnitCost;
        let kardexUnitCost = 0;
        if (tipo_operacion === 'ENTRADA') kardexUnitCost = netUnitCost * Number(tipo_cambio);
        if (tipo_operacion === 'SALIDA' && estado === 'CONFIRMADO') {
          if (Number(product.stockActual ?? 0) < quantity) throw new Error(`Stock insuficiente para producto ${product.nombre}`);
          kardexUnitCost = Number(product.costoPromedio ?? 0);
        }
        const detail = await tx.movimientoDetalle.create({
          data: {
            empresaId, cabeceraId: movement.id, productoId, cantidad: quantity,
            productoNombre: product.nombre,
            centroCostoId,
            centroCostoNombre: centroCosto?.nombre ?? null,
            proyectoId,
            proyectoNombre: proyecto?.nombre ?? null,
            precioUnitario: unitPrice, porcentajeDescuento: discount, porcentajeImpuesto: tax,
            costoUnitario: netUnitCost, costoTotal: documentTotal,
          },
        });
        if (estado === 'CONFIRMADO') {
          await applyKardex(tx, {
            id: detail.id, productoId, cantidad: quantity,
            costoUnitario: kardexUnitCost, costoTotal: quantity * kardexUnitCost,
          }, headerForKardex);
        }
      }
      return movement;
    });
    emitDataChanged(empresaId, 'movimientos');
    if (estado === 'CONFIRMADO') emitDataChanged(empresaId, 'productos');
    return res.json(toApiShape({ ...header, documentoPdf: comprobanteUrl(header.documentoPdf, empresaId) }));
  } catch (error) { return res.status(400).json({ error: String(error) }); }
});

router.get('/movimientos/pendientes-anulacion', checkPermiso('movimientos', 'ver'), async (_req, res) => {
  try {
    const total = await prisma.movimientoCabecera.count({ where: { empresaId: _req.empresaId!, estado: 'SOLICITUD_ANULACION' } });
    return res.json({ total });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.get('/movimientos/solicitudes-anulacion', checkPermiso('movimientos', 'ver'), async (req, res) => {
  try {
    const records = await prisma.movimientoCabecera.findMany({
      where: { empresaId: req.empresaId!, estado: 'SOLICITUD_ANULACION' },
      include: {
        tercero: { select: { razonSocial: true, documentoIdentidad: true } },
        usuario: { select: { nombre: true } },
        area: { select: { nombre: true } },
        proyecto: { select: { nombre: true } },
        centroCosto: { select: { nombre: true } },
        detalles: {
          include: { producto: { select: { codigo: true, nombre: true, unidadMedida: true } } },
          orderBy: { id: 'asc' },
        },
      },
      orderBy: [{ fecha: 'desc' }, { id: 'desc' }],
    });
    return res.json(toApiShape(records.map(record => ({
      id: record.id,
      fecha: record.fecha,
      tipoOperacion: record.tipoOperacion,
      tipoComprobante: record.tipoComprobante,
      serieComprobante: record.serieComprobante,
      numeroComprobante: record.numeroComprobante,
      observaciones: record.observaciones,
      terceroNombre: record.tercero?.razonSocial ?? null,
      terceroDocumento: record.tercero?.documentoIdentidad ?? null,
      usuarioNombre: record.usuario?.nombre ?? null,
      areaNombre: record.area?.nombre ?? null,
      proyectoNombre: record.proyecto?.nombre ?? null,
      centroCostoNombre: record.centroCosto?.nombre ?? null,
      detalles: record.detalles.map(detail => ({
        id: detail.id,
        cantidad: detail.cantidad,
        productoCodigo: detail.producto?.codigo ?? null,
        productoNombre: detail.productoNombre ?? detail.producto?.nombre ?? null,
        unidadMedida: detail.producto?.unidadMedida ?? null,
        centroCostoNombre: detail.centroCostoNombre ?? record.centroCosto?.nombre ?? null,
        proyectoNombre: detail.proyectoNombre ?? record.proyecto?.nombre ?? null,
      })),
    }))));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.get('/movimientos/:id', checkPermiso('movimientos', 'ver'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    const header = await prisma.movimientoCabecera.findUnique({
      where: { empresaId_id: { empresaId: req.empresaId!, id } },
      include: {
        detalles: {
          include: { producto: { select: { codigo: true, nombre: true, unidadMedida: true } } },
          orderBy: { id: 'asc' },
        },
      },
    });
    if (!header) return res.status(404).json({ error: 'Not found' });
    return res.json(toApiShape({ ...header, documentoPdf: comprobanteUrl(header.documentoPdf, req.empresaId!) }));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

router.put('/movimientos/:id', checkPermiso('movimientos', 'editar'), async (req: any, res) => {
  const headerId = parseId(req.params.id);
  const empresaId = req.empresaId as number;
  const {
    tipo_operacion, tipo_comprobante, serie_comprobante = '', numero_comprobante, observaciones,
    detalles, tercero_id, area_id, proyecto_id, centro_costo_id, documento_pdf,
    estado = 'BORRADOR', moneda = 'PEN', tipo_cambio = 1, codigo_operacion_sunat = '02',
  } = req.body;
  if (!headerId) return res.status(400).json({ error: 'ID inválido' });
  if (!Array.isArray(detalles)) return res.status(400).json({ error: 'detalles debe ser un array' });
  try {
    const header = await serializableTransaction(async (tx) => {
      const existing = await tx.movimientoCabecera.findUnique({ where: { empresaId_id: { empresaId, id: headerId } } });
      if (!existing) throw new Error('Movimiento no encontrado');
      if (existing.estado !== 'BORRADOR') throw new Error('Solo se pueden modificar movimientos en estado BORRADOR');
      const movement = await tx.movimientoCabecera.update({
        where: { empresaId_id: { empresaId, id: headerId } },
        data: {
          tipoOperacion: tipo_operacion, tipoComprobante: tipo_comprobante,
          serieComprobante: serie_comprobante, numeroComprobante: numero_comprobante,
          observaciones, terceroId: nullableId(tercero_id), areaId: nullableId(area_id),
          proyectoId: nullableId(proyecto_id), centroCostoId: nullableId(centro_costo_id),
          documentoPdf: comprobanteUrl(documento_pdf || null, empresaId), moneda, tipoCambio: Number(tipo_cambio),
          codigoOperacionSunat: codigo_operacion_sunat, estado, usuarioId: req.usuario.id,
        },
      });
      await tx.movimientoDetalle.deleteMany({ where: { empresaId, cabeceraId: headerId } });
      const headerForKardex = { id: movement.id, empresaId, tipoOperacion: movement.tipoOperacion, estado: movement.estado, moneda: movement.moneda, tipoCambio: movement.tipoCambio };
      for (const item of detalles) {
        const productoId = Number(item.producto_id);
        const product = await tx.producto.findUnique({ where: { empresaId_id: { empresaId, id: productoId } } });
        if (!product) throw new Error(`Producto ${item.producto_id} no encontrado`);
        const centroCostoId = nullableId(item.centro_costo_id);
        const proyectoId = nullableId(item.proyecto_id);
        const centroCosto = centroCostoId === null ? null : await tx.centroCosto.findUnique({ where: { empresaId_id: { empresaId, id: centroCostoId } } });
        const proyecto = proyectoId === null ? null : await tx.proyecto.findUnique({ where: { empresaId_id: { empresaId, id: proyectoId } } });
        if (centroCostoId !== null && !centroCosto) throw new Error(`Centro de costo ${centroCostoId} no encontrado`);
        if (proyectoId !== null && !proyecto) throw new Error(`Proyecto ${proyectoId} no encontrado`);
        const quantity = Number(item.cantidad);
        const unitPrice = Number(item.precio_unitario) || 0;
        const discount = Number(item.porcentaje_descuento) || 0;
        const tax = Number(item.porcentaje_impuesto) || 0;
        const netUnitCost = unitPrice * (1 - discount / 100);
        const documentTotal = quantity * netUnitCost;
        let kardexUnitCost = 0;
        if (tipo_operacion === 'ENTRADA') kardexUnitCost = netUnitCost * Number(tipo_cambio);
        if (tipo_operacion === 'SALIDA' && estado === 'CONFIRMADO') {
          if (Number(product.stockActual ?? 0) < quantity) throw new Error(`Stock insuficiente para producto ${product.nombre}`);
          kardexUnitCost = Number(product.costoPromedio ?? 0);
        }
        const detail = await tx.movimientoDetalle.create({
          data: {
            empresaId, cabeceraId: headerId, productoId, cantidad: quantity,
            productoNombre: product.nombre,
            centroCostoId,
            centroCostoNombre: centroCosto?.nombre ?? null,
            proyectoId,
            proyectoNombre: proyecto?.nombre ?? null,
            precioUnitario: unitPrice, porcentajeDescuento: discount, porcentajeImpuesto: tax,
            costoUnitario: netUnitCost, costoTotal: documentTotal,
          },
        });
        if (estado === 'CONFIRMADO') {
          await applyKardex(tx, {
            id: detail.id, productoId, cantidad: quantity,
            costoUnitario: kardexUnitCost, costoTotal: quantity * kardexUnitCost,
          }, headerForKardex);
        }
      }
      return movement;
    });
    emitDataChanged(empresaId, 'movimientos');
    if (estado === 'CONFIRMADO') emitDataChanged(empresaId, 'productos');
    return res.json(toApiShape({ ...header, documentoPdf: comprobanteUrl(header.documentoPdf, empresaId) }));
  } catch (error) { return res.status(400).json({ error: String(error) }); }
});

router.put('/movimientos/:id/estado', checkPermiso('movimientos', 'editar'), async (req: any, res) => {
  const headerId = parseId(req.params.id);
  const empresaId = req.empresaId as number;
  const { estado } = req.body;
  const userId = req.usuario.id;
  if (!headerId) return res.status(400).json({ error: 'ID inválido' });
  try {
    const result = await serializableTransaction(async (tx) => {
      const movement = await tx.movimientoCabecera.findUnique({
        where: { empresaId_id: { empresaId, id: headerId } }, include: { detalles: { orderBy: { id: 'asc' } } },
      });
      if (!movement) throw new Error('Movimiento no encontrado');
      if (movement.estado === estado) {
        const { detalles: _detalles, ...headerOnly } = movement;
        return { header: headerOnly, stockChanged: false, changed: false };
      }
      const stockChanged = (movement.estado === 'BORRADOR' && estado === 'CONFIRMADO')
        || (['CONFIRMADO', 'SOLICITUD_ANULACION'].includes(movement.estado ?? '') && estado === 'ANULADO');
      if (movement.estado === 'ANULADO') throw new Error('Un movimiento anulado no puede cambiar de estado');

      if (movement.estado === 'BORRADOR' && estado === 'CONFIRMADO') {
        for (const detail of movement.detalles) {
          let unitCost = Number(detail.costoUnitario) * Number(movement.tipoCambio ?? 1);
          let totalCost = Number(detail.costoTotal) * Number(movement.tipoCambio ?? 1);
          if (movement.tipoOperacion === 'SALIDA') {
            const product = detail.productoId === null ? null : await tx.producto.findUnique({
              where: { empresaId_id: { empresaId, id: detail.productoId } },
            });
            if (!product) throw new Error(`Producto ${detail.productoId} no encontrado`);
            if (Number(product.stockActual ?? 0) < Number(detail.cantidad)) throw new Error(`Stock insuficiente para producto ${product.nombre}`);
            unitCost = Number(product.costoPromedio ?? 0);
            totalCost = Number(detail.cantidad) * unitCost;
          }
          await applyKardex(tx, { ...detail, costoUnitario: unitCost, costoTotal: totalCost }, movement);
        }
      } else if (
        (movement.estado === 'CONFIRMADO' || movement.estado === 'SOLICITUD_ANULACION') && estado === 'ANULADO'
      ) {
        const superAdminRole = await tx.usuarioEmpresaRol.findFirst({
          where: { usuarioId: userId, empresaId, rol: { is: { nombre: 'SUPER_ADMIN' } } },
          select: { usuarioId: true },
        });
        if (!superAdminRole) throw new Error('Solo el SUPER_ADMIN puede aprobar o anular directamente un movimiento.');
        for (const detail of movement.detalles) {
          let unitCost = Number(detail.costoUnitario) * Number(movement.tipoCambio ?? 1);
          let totalCost = Number(detail.costoTotal) * Number(movement.tipoCambio ?? 1);
          if (movement.tipoOperacion === 'SALIDA') {
            const kardexEntry = await tx.kardex.findFirst({
              where: { empresaId, movimientoDetalleId: detail.id, tipoOperacion: movement.tipoOperacion },
            });
            if (kardexEntry) {
              unitCost = Number(kardexEntry.costoUnitario);
              totalCost = Math.abs(Number(kardexEntry.costoTotal));
            }
          }
          await applyKardex(tx, { ...detail, costoUnitario: unitCost, costoTotal: totalCost }, movement, true);
        }
      } else if (!(
        (movement.estado === 'CONFIRMADO' && estado === 'SOLICITUD_ANULACION')
        || (movement.estado === 'SOLICITUD_ANULACION' && estado === 'CONFIRMADO')
      )) {
        throw new Error(`Transición de estado no válida: ${movement.estado} -> ${estado}`);
      }

      const header = await tx.movimientoCabecera.update({
        where: { empresaId_id: { empresaId, id: headerId } },
        data: { estado, usuarioId: userId },
      });
      return { header, stockChanged, changed: true };
    });
    if (result.changed) emitDataChanged(empresaId, 'movimientos');
    if (result.stockChanged) emitDataChanged(empresaId, 'productos');
    return res.json(toApiShape({ ...result.header, documentoPdf: comprobanteUrl(result.header.documentoPdf, req.empresaId!) }));
  } catch (error) { return res.status(400).json({ error: String(error) }); }
});

export default router;
