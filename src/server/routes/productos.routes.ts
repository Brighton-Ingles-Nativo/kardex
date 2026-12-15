import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';
import { emitDataChanged } from '../realtime.js';
import { predictCompanyStockRisk } from '../services/stock-prediction.service.js';
import { listStockAlerts } from '../services/stock-alerts.service.js';

import { formatProductNumber, validProductNumber, nextProductCodeFromCodes } from '../../lib/product-codes.js';

const router = Router();

async function nextProductCode(empresaId: number, prefix: string): Promise<string> {
  const products = await prisma.producto.findMany({
    where: { empresaId, codigo: { startsWith: prefix } },
    select: { codigo: true },
  });
  return nextProductCodeFromCodes(prefix, products.map(({ codigo }) => codigo));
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
  const esActivo = req.body?.es_activo ?? false;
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
  const esActivo = req.body?.es_activo ?? false;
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

router.get('/notificaciones/stock', checkPermiso('productos', 'ver'), async (req, res) => {
  try { return res.json(await listStockAlerts(req.empresaId!)); }
  catch { return res.status(500).json({ error: 'No se pudieron cargar las alertas de stock.' }); }
});

router.get('/productos/predicciones-stock', checkPermiso('productos', 'ver'), async (req, res) => {
  try {
    const predictions = await predictCompanyStockRisk(req.empresaId!);
    return res.json(toApiShape(predictions));
  } catch (error) {
    console.error('Error al calcular riesgo predictivo de stock:', error);
    return res.status(500).json({ error: 'No se pudo calcular la predicción de stock.' });
  }
});

router.get('/productos', checkPermiso('productos', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.producto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { id: 'desc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
const createProduct = async (req: any, res: any) => {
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
    const esActivo = req.body.es_activo;
    if (esActivo !== undefined && typeof esActivo !== 'boolean') {
      return res.status(400).json({ error: 'Indica si el producto es un activo.' });
    }
    const productData = {
      esActivo: esActivo ?? false,
      empresaId,
      nombre,
      unidadMedida: await defaultProductUnit(empresaId),
      tipoMercaderia: tipo_mercaderia,
      stockActual: Number(stock_actual),
      codigoExistenciaSunat: String(codigo_existencia_sunat),
    };

    if (req.body.codigo_correlativo !== undefined) {
      const correlativo = typeof req.body?.codigo_correlativo === 'string'
        ? req.body.codigo_correlativo.trim()
        : '';
      if (!validProductNumber(correlativo)) {
        return res.status(400).json({ error: 'El correlativo debe ser un entero positivo.' });
      }
      const product = await prisma.producto.create({
        data: { ...productData, codigo: `${prefix}${formatProductNumber(correlativo)}` },
      });
      emitDataChanged(empresaId, 'productos');
      return res.json(toApiShape(product));
    }

    for (let attempt = 0; attempt < 5; attempt++) {
      const codigo = await nextProductCode(empresaId, prefix);
      try {
        const product = await prisma.producto.create({ data: { ...productData, codigo } });
        emitDataChanged(empresaId, 'productos');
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
};
router.post('/productos', checkPermiso('productos', 'crear'), createProduct);
router.post('/movimientos/productos', checkPermiso('movimientos', 'crear'), createProduct);
router.post('/productos/bulk', checkPermiso('productos', 'crear'), async (req, res) => {
  const productos = req.body?.productos;
  if (!Array.isArray(productos) || productos.length === 0) {
    return res.status(400).json({ error: 'No hay productos para importar.' });
  }

  try {
    const empresaId = req.empresaId!;
    const [basesCodigo, tiposExistencia, unidadMedida] = await Promise.all([
      prisma.codigoProducto.findMany({ where: { empresaId, estado: true } }),
      prisma.tipoExistencia.findMany({ where: { empresaId, activo: true } }),
      defaultProductUnit(empresaId),
    ]);
    const filasValidadas: Array<{
      baseCodigo: (typeof basesCodigo)[number];
      tipoExistencia: (typeof tiposExistencia)[number];
      nombre: string;
      stockActual: number;
      esActivo?: boolean;
      correlativo: string;
    }> = [];

    for (const [index, item] of productos.entries()) {
      const fila = index + 1;
      const codigoBaseId = parseId(String(item?.codigo_base_id ?? ''));
      const baseCodigo = basesCodigo.find((base) => base.id === codigoBaseId);
      if (!baseCodigo) {
        return res.status(400).json({ error: `Fila ${fila}: selecciona un prefijo de código activo.` });
      }

      const codigoExistenciaSunat = String(item?.codigo_existencia_sunat ?? '').trim();
      const tipoExistencia = tiposExistencia.find((tipo) => tipo.codigoSunat === codigoExistenciaSunat);
      if (!tipoExistencia) {
        return res.status(400).json({ error: `Fila ${fila}: selecciona un tipo de existencia activo.` });
      }

      const nombre = typeof item?.nombre === 'string' ? item.nombre.trim() : '';
      if (!nombre) return res.status(400).json({ error: `Fila ${fila}: el nombre del producto es obligatorio.` });

      const stockActual = Number(item?.stock_actual);
      if (!Number.isFinite(stockActual) || stockActual < 0) {
        return res.status(400).json({ error: `Fila ${fila}: el stock actual debe ser un número igual o mayor que cero.` });
      }

      const correlativo = String(item?.codigo_correlativo ?? '').trim();
      if (item.codigo_correlativo !== undefined && !validProductNumber(correlativo)) {
        return res.status(400).json({ error: `Fila ${fila}: ingresa un entero positivo en el correlativo.` });
      }

      const esActivo = item.es_activo;
      if (esActivo !== undefined && typeof esActivo !== 'boolean') {
        return res.status(400).json({ error: `Fila ${fila}: indica si el producto es un activo.` });
      }
      filasValidadas.push({ esActivo, baseCodigo, tipoExistencia, nombre, stockActual, correlativo });
    }

    const resultado = await prisma.$transaction(async (tx) => {
      const codigosExistentes = await tx.producto.findMany({
        where: { empresaId },
        select: { codigo: true },
      });
      const codigosReservados = new Set(codigosExistentes.map(({ codigo }) => codigo));
      let creados = 0;
      let actualizados = 0;

      for (const fila of filasValidadas) {
        const prefijo = fila.baseCodigo.codigo.trim().toUpperCase();
        const codigo = fila.correlativo
          ? `${prefijo}${formatProductNumber(fila.correlativo)}`
          : nextProductCodeFromCodes(prefijo, [...codigosReservados]);
        const yaExiste = codigosReservados.has(codigo);

        await tx.producto.upsert({
          where: { empresaId_codigo: { empresaId, codigo } },
          create: {
            empresaId,
            codigo,
            esActivo: fila.esActivo ?? false,
            nombre: fila.nombre,
            unidadMedida,
            tipoMercaderia: fila.tipoExistencia.nombre,
            stockActual: fila.stockActual,
            codigoExistenciaSunat: fila.tipoExistencia.codigoSunat,
          },
          update: {
            esActivo: fila.esActivo,
            nombre: fila.nombre,
            unidadMedida,
            tipoMercaderia: fila.tipoExistencia.nombre,
            stockActual: fila.stockActual,
            codigoExistenciaSunat: fila.tipoExistencia.codigoSunat,
          },
        });

        codigosReservados.add(codigo);
        if (yaExiste) actualizados++;
        else creados++;
      }

      return { creados, actualizados };
    });

    if (resultado.creados + resultado.actualizados > 0) emitDataChanged(empresaId, 'productos');
    return res.json({ success: true, count: resultado.creados + resultado.actualizados, ...resultado });
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(409).json({ error: 'No se pudo reservar un código de producto. Revisa los correlativos e inténtalo nuevamente.' });
    return res.status(500).json({ error: String(error) });
  }
});
router.put('/productos/:id', checkPermiso('productos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    const { codigo, nombre, unidad_medida, tipo_mercaderia, stock_actual = 0, codigo_existencia_sunat = '01' } = req.body;
    const esActivo = req.body.es_activo;
    if (esActivo !== undefined && typeof esActivo !== 'boolean') {
      return res.status(400).json({ error: 'Indica si el producto es un activo.' });
    }
    const result = await prisma.producto.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { codigo, nombre, esActivo, unidadMedida: unidad_medida, tipoMercaderia: tipo_mercaderia, stockActual: Number(stock_actual), codigoExistenciaSunat: String(codigo_existencia_sunat) },
    });
    if (!result.count) return res.status(404).json({ error: 'Producto no encontrado' });
    emitDataChanged(req.empresaId!, 'productos');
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
    emitDataChanged(req.empresaId!, 'productos');
    return res.json({ success: true });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

export default router;
