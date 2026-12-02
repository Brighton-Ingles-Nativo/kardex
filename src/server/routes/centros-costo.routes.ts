import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { parseId, toApiShape } from '../orm-utils.js';

const router = Router();

router.get('/centros-costo', checkPermiso('centros_costo', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.centroCosto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { codigo: 'asc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/centros-costo', checkPermiso('centros_costo', 'crear'), async (req, res) => {
  const { codigo, nombre, descripcion = '' } = req.body;
  if (!codigo || !nombre) return res.status(400).json({ error: 'Código y nombre son requeridos' });
  try {
    const row = await prisma.centroCosto.create({
      data: { empresaId: req.empresaId!, codigo: String(codigo).toUpperCase().trim(), nombre: String(nombre).trim(), descripcion: String(descripcion).trim() },
    });
    return res.json(toApiShape(row));
  } catch { return res.status(500).json({ error: 'El código ya existe o error interno.' }); }
});
router.put('/centros-costo/:id', checkPermiso('centros_costo', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  const { codigo, nombre, descripcion = '', activo = true } = req.body;
  if (!codigo || !nombre) return res.status(400).json({ error: 'Código y nombre son requeridos' });
  try {
    const updated = await prisma.centroCosto.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { codigo: String(codigo).toUpperCase().trim(), nombre: String(nombre).trim(), descripcion: String(descripcion).trim(), activo: Boolean(activo) },
    });
    if (!updated.count) return res.status(404).json({ error: 'Centro de costo no encontrado' });
    return res.json(toApiShape(await prisma.centroCosto.findUniqueOrThrow({ where: { empresaId_id: { empresaId: req.empresaId!, id } } })));
  } catch { return res.status(500).json({ error: 'El código ya existe o error interno.' }); }
});
router.delete('/centros-costo/:id', checkPermiso('centros_costo', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    if (await prisma.movimientoCabecera.count({ where: { empresaId: req.empresaId!, centroCostoId: id } })) {
      return res.status(400).json({ error: 'No se puede eliminar: tiene movimientos asignados.' });
    }
    await prisma.centroCosto.delete({ where: { empresaId_id: { empresaId: req.empresaId!, id } } });
    return res.json({ success: true });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

router.get('/centros-costo/:id/movimientos', checkPermiso('centros_costo', 'ver'), async (req, res) => {
  const centroCostoId = parseId(req.params.id);
  if (!centroCostoId) return res.status(400).json({ error: 'ID inválido' });
  try {
    const details = await prisma.movimientoDetalle.findMany({
      where: {
        empresaId: req.empresaId!,
        OR: [
          { centroCostoId, cabecera: { is: { empresaId: req.empresaId!, estado: { not: 'ANULADO' } } } },
          { centroCostoId: null, cabecera: { is: { empresaId: req.empresaId!, centroCostoId, estado: { not: 'ANULADO' } } } },
        ],
      },
      include: {
        cabecera: { include: { tercero: true, area: true, proyecto: true, centroCosto: true } },
        producto: true,
      },
      orderBy: { cabecera: { fecha: 'desc' } },
    });
    const rows = details.flatMap((detail) => {
      const header = detail.cabecera;
      const product = detail.producto;
      if (!header || (!product && !detail.productoNombre)) return [];
      return [{
        id: header.id, fecha: header.fecha, tipo_operacion: header.tipoOperacion,
        codigo_operacion_sunat: header.codigoOperacionSunat, numero_comprobante: header.numeroComprobante,
        serie_comprobante: header.serieComprobante, tipo_comprobante: header.tipoComprobante,
        estado: header.estado, moneda: header.moneda,
        tercero_nombre: header.tercero?.razonSocial ?? null, area_nombre: header.area?.nombre ?? null,
        proyecto_nombre: detail.proyectoNombre ?? header.proyecto?.nombre ?? null,
        centro_costo_nombre: detail.centroCostoNombre ?? header.centroCosto?.nombre ?? null,
        cantidad: detail.cantidad, precio_unitario: detail.precioUnitario,
        porcentaje_descuento: detail.porcentajeDescuento, porcentaje_impuesto: detail.porcentajeImpuesto,
        costo_unitario: detail.costoUnitario, costo_total: detail.costoTotal,
        producto_codigo: product?.codigo ?? null,
        producto_nombre: detail.productoNombre ?? product?.nombre ?? null,
      }];
    });
    return res.json(rows);
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

export default router;
