import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';

const router = Router();

async function nextProductCode(empresaId: number, prefix: string): Promise<string> {
  const products = await prisma.producto.findMany({
    where: { empresaId, codigo: { startsWith: prefix } },
    select: { codigo: true },
  });
  const suffixes = products
    .map(({ codigo }) => codigo.slice(prefix.length))
    .filter((suffix) => /^\d+$/.test(suffix))
    .filter((suffix) => Number.isSafeInteger(Number(suffix)));
  const highestNumber = suffixes.reduce((highest, suffix) => Math.max(highest, Number(suffix)), -1);
  const width = Math.max(4, ...suffixes.map((suffix) => suffix.length));
  return `${prefix}${String(highestNumber + 1).padStart(width, '0')}`;
}

async function defaultProductUnit(empresaId: number): Promise<string> {
  const units = await prisma.unidadMedida.findMany({
    where: { empresaId, activo: true },
    select: { nombre: true },
    orderBy: { nombre: 'asc' },
  });
  return units.find((unit) => unit.nombre.trim().toUpperCase() === 'UND')?.nombre
    ?? units[0]?.nombre
    ?? 'UND';
}

router.get('/unidades', checkPermiso('productos', 'ver'), async (req, res) => {
  const incluirInactivos = req.query.incluir_inactivos === 'true';
  try {
    return res.json(toApiShape(await prisma.unidadMedida.findMany({ where: { empresaId: req.empresaId!, ...(incluirInactivos ? {} : { activo: true }) }, orderBy: { nombre: 'asc' } })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/unidades', checkPermiso('productos', 'editar'), async (req, res) => {
  try {
    const nombre = String(req.body.nombre).toUpperCase().trim();
    const unit = await prisma.unidadMedida.upsert({
      where: { empresaId_nombre: { empresaId: req.empresaId!, nombre } },
      create: { empresaId: req.empresaId!, nombre, activo: true },
      update: { activo: true },
    });
    return res.json(toApiShape(unit));
  } catch { return res.status(500).json({ error: 'Error al agregar unidad o la unidad ya existe' }); }
});
router.delete('/unidades/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    const result = await prisma.unidadMedida.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: false } });
    if (!result.count) return res.status(404).json({ error: 'Unidad no encontrada.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo desactivar la unidad.' }); }
});
router.patch('/unidades/:id/estado', checkPermiso('productos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id || typeof req.body?.activo !== 'boolean') return res.status(400).json({ error: 'ID o estado inválido.' });
  try {
    const result = await prisma.unidadMedida.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: req.body.activo } });
    if (!result.count) return res.status(404).json({ error: 'Unidad no encontrada.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo actualizar la unidad.' }); }
});

router.get('/tipos-existencia', checkPermiso('productos', 'ver'), async (req, res) => {
  const incluirInactivos = req.query.incluir_inactivos === 'true';
  try {
    return res.json(toApiShape(await prisma.tipoExistencia.findMany({ where: { empresaId: req.empresaId!, ...(incluirInactivos ? {} : { activo: true }) }, orderBy: { codigoSunat: 'asc' } })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/tipos-existencia', checkPermiso('productos', 'editar'), async (req, res) => {
  try {
    const codigoSunat = typeof req.body?.codigo_sunat === 'string' ? req.body.codigo_sunat.trim() : '';
    const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim() : '';
    if (!codigoSunat) return res.status(400).json({ error: 'El código SUNAT es obligatorio.' });
    if (!nombre) return res.status(400).json({ error: 'El nombre del tipo es obligatorio.' });
    const row = await prisma.tipoExistencia.upsert({
      where: { empresaId_codigoSunat: { empresaId: req.empresaId!, codigoSunat: codigoSunat.padStart(2, '0') } },
      create: { empresaId: req.empresaId!, codigoSunat: codigoSunat.padStart(2, '0'), nombre: nombre.toUpperCase(), activo: true },
      update: { nombre: nombre.toUpperCase(), activo: true },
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
  try {
    const result = await prisma.tipoExistencia.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: false } });
    if (!result.count) return res.status(404).json({ error: 'Tipo de existencia no encontrado.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo desactivar el tipo de existencia.' }); }
});
router.patch('/tipos-existencia/:id/estado', checkPermiso('productos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id || typeof req.body?.activo !== 'boolean') return res.status(400).json({ error: 'ID o estado inválido.' });
  try {
    const result = await prisma.tipoExistencia.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: req.body.activo } });
    if (!result.count) return res.status(404).json({ error: 'Tipo de existencia no encontrado.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo actualizar el tipo de existencia.' }); }
});

router.get('/codigos-producto', checkPermiso('productos', 'ver'), async (req, res) => {
  try {
    return res.json(toApiShape(await prisma.codigoProducto.findMany({
      where: { empresaId: req.empresaId! },
      orderBy: [{ codigo: 'asc' }, { id: 'asc' }],
    })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/codigos-producto', checkPermiso('productos', 'editar'), async (req, res) => {
  const codigo = typeof req.body?.codigo === 'string' ? req.body.codigo.trim().toUpperCase() : '';
  const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim().toUpperCase() : '';
  const descripcion = typeof req.body?.descripcion === 'string' ? req.body.descripcion.trim() : '';
  const esActivo = req.body?.es_activo;
  if (!codigo) return res.status(400).json({ error: 'El código base es obligatorio.' });
  if (!nombre) return res.status(400).json({ error: 'El nombre es obligatorio.' });
  if (typeof esActivo !== 'boolean') return res.status(400).json({ error: 'Indica si el código base corresponde a un activo.' });

  try {
    const row = await prisma.codigoProducto.create({
      data: { empresaId: req.empresaId!, codigo, nombre, descripcion: descripcion || null, esActivo },
    });
    return res.status(201).json(toApiShape(row));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(409).json({ error: 'Ya existe un código base con ese código.' });
    return res.status(500).json({ error: String(error) });
  }
});
router.put('/codigos-producto/:id', checkPermiso('productos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  const codigo = typeof req.body?.codigo === 'string' ? req.body.codigo.trim().toUpperCase() : '';
  const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim().toUpperCase() : '';
  const descripcion = typeof req.body?.descripcion === 'string' ? req.body.descripcion.trim() : '';
  const esActivo = req.body?.es_activo;
  if (!id) return res.status(400).json({ error: 'ID inválido.' });
  if (!codigo) return res.status(400).json({ error: 'El código base es obligatorio.' });
  if (!nombre) return res.status(400).json({ error: 'El nombre es obligatorio.' });
  if (typeof esActivo !== 'boolean') return res.status(400).json({ error: 'Indica si el código base corresponde a un activo.' });

  try {
    const result = await prisma.codigoProducto.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { codigo, nombre, descripcion: descripcion || null, esActivo },
    });
    if (!result.count) return res.status(404).json({ error: 'Código base no encontrado.' });
    return res.json(toApiShape(await prisma.codigoProducto.findUniqueOrThrow({ where: { id } })));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(409).json({ error: 'Ya existe un código base con ese código.' });
    return res.status(500).json({ error: String(error) });
  }
});
router.delete('/codigos-producto/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido.' });
  try {
    const result = await prisma.codigoProducto.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { estado: false },
    });
    if (!result.count) return res.status(404).json({ error: 'Código base no encontrado.' });
    return res.json({ success: true });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.patch('/codigos-producto/:id/estado', checkPermiso('productos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id || typeof req.body?.estado !== 'boolean') return res.status(400).json({ error: 'ID o estado inválido.' });
  try {
    const result = await prisma.codigoProducto.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { estado: req.body.estado },
    });
    if (!result.count) return res.status(404).json({ error: 'Código base no encontrado.' });
    return res.json({ success: true });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

router.get('/productos', checkPermiso('productos', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.producto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { id: 'desc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/productos', checkPermiso('productos', 'crear'), async (req, res) => {
  const empresaId = req.empresaId!;
  const codigoBaseId = parseId(String(req.body?.codigo_base_id ?? ''));
  const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim() : '';
  if (!codigoBaseId) return res.status(400).json({ error: 'Selecciona un prefijo de código válido.' });
  if (!nombre) return res.status(400).json({ error: 'El nombre del producto es obligatorio.' });

  try {
    const codigoBase = await prisma.codigoProducto.findFirst({
      where: { id: codigoBaseId, empresaId, estado: true },
    });
    if (!codigoBase) return res.status(400).json({ error: 'El prefijo seleccionado no está disponible.' });

    const prefix = codigoBase.codigo.trim().toUpperCase();
    const { tipo_mercaderia, stock_actual = 0, codigo_existencia_sunat = '01' } = req.body;
    const productData = {
      empresaId,
      nombre,
      unidadMedida: await defaultProductUnit(empresaId),
      tipoMercaderia: tipo_mercaderia,
      stockActual: Number(stock_actual),
      codigoExistenciaSunat: String(codigo_existencia_sunat),
    };

    if (codigoBase.esActivo) {
      const correlativo = typeof req.body?.codigo_correlativo === 'string'
        ? req.body.codigo_correlativo.trim()
        : '';
      if (!/^\d+$/.test(correlativo)) {
        return res.status(400).json({ error: 'El correlativo del activo debe contener solo números.' });
      }
      const product = await prisma.producto.create({
        data: { ...productData, codigo: `${prefix}${correlativo}` },
      });
      return res.json(toApiShape(product));
    }

    for (let attempt = 0; attempt < 5; attempt++) {
      const codigo = await nextProductCode(empresaId, prefix);
      try {
        const product = await prisma.producto.create({ data: { ...productData, codigo } });
        return res.json(toApiShape(product));
      } catch (error) {
        if (isUniqueConstraintError(error) && attempt < 4) continue;
        if (isUniqueConstraintError(error)) return res.status(409).json({ error: 'No se pudo reservar el siguiente código. Intenta nuevamente.' });
        throw error;
      }
    }
    return res.status(409).json({ error: 'No se pudo generar el siguiente código.' });
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(409).json({ error: 'Ese código de producto ya existe.' });
    return res.status(500).json({ error: String(error) });
  }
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
    const { codigo, nombre, unidad_medida, tipo_mercaderia, stock_actual = 0, codigo_existencia_sunat = '01' } = req.body;
    const result = await prisma.producto.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { codigo, nombre, unidadMedida: unidad_medida, tipoMercaderia: tipo_mercaderia, stockActual: Number(stock_actual), codigoExistenciaSunat: String(codigo_existencia_sunat) },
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
