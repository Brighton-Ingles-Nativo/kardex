import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';

const router = Router();

router.get('/unidades', checkPermiso('productos', 'ver'), async (req, res) => {
  try {
    return res.json(toApiShape(await prisma.unidadMedida.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/unidades', checkPermiso('productos', 'editar'), async (req, res) => {
  try {
    const unit = await prisma.unidadMedida.create({ data: { empresaId: req.empresaId!, nombre: String(req.body.nombre).toUpperCase().trim() } });
    return res.json(toApiShape(unit));
  } catch { return res.status(500).json({ error: 'Error al agregar unidad o la unidad ya existe' }); }
});
router.delete('/unidades/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try { await prisma.unidadMedida.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
  catch { return res.status(500).json({ error: 'No se puede eliminar la unidad. Puede estar en uso.' }); }
});

router.get('/tipos-existencia', checkPermiso('productos', 'ver'), async (req, res) => {
  try {
    return res.json(toApiShape(await prisma.tipoExistencia.findMany({ where: { empresaId: req.empresaId! }, orderBy: { codigoSunat: 'asc' } })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/tipos-existencia', checkPermiso('productos', 'editar'), async (req, res) => {
  try {
    const codigoSunat = typeof req.body?.codigo_sunat === 'string' ? req.body.codigo_sunat.trim() : '';
    const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim() : '';
    if (!codigoSunat) return res.status(400).json({ error: 'El código SUNAT es obligatorio.' });
    if (!nombre) return res.status(400).json({ error: 'El nombre del tipo es obligatorio.' });
    const row = await prisma.tipoExistencia.create({
      data: { empresaId: req.empresaId!, codigoSunat: codigoSunat.padStart(2, '0'), nombre: nombre.toUpperCase() },
    });
    return res.json(toApiShape(row));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(409).json({ error: 'Ya existe un tipo de existencia con ese código SUNAT.' });
    console.error('Error in POST /api/tipos-existencia:', error);
    return res.status(500).json({ error: String(error) });
  }
});
router.delete('/tipos-existencia/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try { await prisma.tipoExistencia.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
  catch { return res.status(500).json({ error: 'No se puede eliminar el tipo. Puede estar en uso.' }); }
});

router.get('/productos', checkPermiso('productos', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.producto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { id: 'desc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/productos', checkPermiso('productos', 'crear'), async (req, res) => {
  try {
    const { codigo, nombre, unidad_medida, tipo_mercaderia, stock_minimo = 0, codigo_existencia_sunat = '01' } = req.body;
    const product = await prisma.producto.create({
      data: { empresaId: req.empresaId!, codigo, nombre, unidadMedida: unidad_medida, tipoMercaderia: tipo_mercaderia, stockMinimo: Number(stock_minimo), codigoExistenciaSunat: String(codigo_existencia_sunat) },
    });
    return res.json(toApiShape(product));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/productos/bulk', checkPermiso('productos', 'crear'), async (req, res) => {
  const { productos } = req.body;
  if (!Array.isArray(productos)) return res.status(400).json({ error: 'La data enviada no es un array' });
  try {
    let count = 0;
    await prisma.$transaction(async (tx) => {
      for (const item of productos) {
        const { codigo, nombre, unidad_medida = 'UNIDAD', tipo_mercaderia = 'MERCADERIA', stock_minimo = 0, codigo_existencia_sunat = '01' } = item;
        if (!codigo || !nombre) continue;
        const unit = String(unidad_medida).toUpperCase().trim();
        const empresaId = req.empresaId!;
        await tx.unidadMedida.upsert({
          where: { empresaId_nombre: { empresaId, nombre: unit } },
          create: { empresaId, nombre: unit },
          update: {},
        });
        await tx.producto.upsert({
          where: { empresaId_codigo: { empresaId, codigo: String(codigo).trim() } },
          create: {
            empresaId,
            codigo: String(codigo).trim(), nombre: String(nombre).trim(), unidadMedida: unit,
            tipoMercaderia: tipo_mercaderia, stockMinimo: Number(stock_minimo),
            codigoExistenciaSunat: String(codigo_existencia_sunat),
          },
          update: {
            nombre: String(nombre).trim(), unidadMedida: unit, tipoMercaderia: tipo_mercaderia,
            stockMinimo: Number(stock_minimo), codigoExistenciaSunat: String(codigo_existencia_sunat),
          },
        });
        count++;
      }
    });
    return res.json({ success: true, count });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.put('/productos/:id', checkPermiso('productos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    const { codigo, nombre, unidad_medida, tipo_mercaderia, stock_minimo = 0, codigo_existencia_sunat = '01' } = req.body;
    const result = await prisma.producto.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { codigo, nombre, unidadMedida: unidad_medida, tipoMercaderia: tipo_mercaderia, stockMinimo: Number(stock_minimo), codigoExistenciaSunat: String(codigo_existencia_sunat) },
    });
    if (!result.count) return res.status(404).json({ error: 'Producto no encontrado' });
    return res.json(toApiShape(await prisma.producto.findUniqueOrThrow({ where: { empresaId_id: { empresaId: req.empresaId!, id } } })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.delete('/productos/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    if (await prisma.movimientoDetalle.count({ where: { empresaId: req.empresaId!, productoId: id } })) {
      return res.status(400).json({ error: 'No se puede eliminar un producto con movimientos registrados.' });
    }
    if (await prisma.kardex.count({ where: { empresaId: req.empresaId!, productoId: id } })) {
      return res.status(400).json({ error: 'No se puede eliminar un producto con movimientos de kardex registrados.' });
    }
    await prisma.producto.deleteMany({ where: { id, empresaId: req.empresaId! } });
    return res.json({ success: true });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

export default router;
