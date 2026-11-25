import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { parseId, toApiShape } from '../orm-utils.js';

const router = Router();

async function nextNumericCode(
  codes: Array<string | null>,
  options: { start: number; excludeZeroZero?: boolean },
): Promise<string> {
  const numeric = codes
    .filter((code): code is string => Boolean(code && /^\d+$/.test(code)))
    .filter((code) => !options.excludeZeroZero || code !== '00')
    .sort((a, b) => (a < b ? 1 : a > b ? -1 : 0))[0];
  return String(numeric ? Number.parseInt(numeric, 10) + 1 : options.start).padStart(2, '0');
}

router.get('/tipos-operacion', checkPermiso('movimientos', 'ver'), async (req, res) => {
  const incluirInactivos = req.query.incluir_inactivos === 'true';
  try { return res.json(toApiShape(await prisma.tipoOperacion.findMany({ where: { empresaId: req.empresaId!, ...(incluirInactivos ? {} : { activo: true }) }, orderBy: { codigoSunat: 'asc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/tipos-operacion', checkPermiso('movimientos', 'editar'), async (req, res) => {
  try {
    const { nombre, codigo_sunat, tipo_movimiento } = req.body;
    const empresaId = req.empresaId!;
    const row = await prisma.tipoOperacion.upsert({
      where: { empresaId_codigoSunat: { empresaId, codigoSunat: String(codigo_sunat) } },
      create: { empresaId, codigoSunat: String(codigo_sunat), nombre: String(nombre).toUpperCase().trim(), tipoMovimiento: tipo_movimiento, activo: true },
      update: { nombre: String(nombre).toUpperCase().trim(), tipoMovimiento: tipo_movimiento, activo: true },
    });
    return res.json(toApiShape(row));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.delete('/tipos-operacion/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    const result = await prisma.tipoOperacion.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: false } });
    if (!result.count) return res.status(404).json({ error: 'Tipo de operación no encontrado.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo desactivar el tipo de operación.' }); }
});
router.patch('/tipos-operacion/:id/estado', checkPermiso('movimientos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id || typeof req.body?.activo !== 'boolean') return res.status(400).json({ error: 'ID o estado inválido.' });
  try {
    const result = await prisma.tipoOperacion.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: req.body.activo } });
    if (!result.count) return res.status(404).json({ error: 'Tipo de operación no encontrado.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo actualizar el tipo de operación.' }); }
});

router.get('/tipos-comprobante', checkPermiso('movimientos', 'ver'), async (req, res) => {
  const incluirInactivos = req.query.incluir_inactivos === 'true';
  try { return res.json(toApiShape(await prisma.tipoComprobante.findMany({ where: { empresaId: req.empresaId!, ...(incluirInactivos ? {} : { activo: true }) }, orderBy: { nombre: 'asc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/tipos-comprobante', checkPermiso('movimientos', 'editar'), async (req, res) => {
  try {
    const empresaId = req.empresaId!;
    const nombre = String(req.body.nombre).toUpperCase().trim();
    const code = req.body.codigo_sunat
      ? String(req.body.codigo_sunat).padStart(2, '0')
      : nombre === 'OTROS'
        ? '00'
        : await nextNumericCode(
            (await prisma.tipoComprobante.findMany({ where: { empresaId }, select: { codigoSunat: true } })).map(({ codigoSunat }) => codigoSunat),
            { start: 13, excludeZeroZero: true },
          );
    const row = await prisma.tipoComprobante.upsert({
      where: { empresaId_nombre: { empresaId, nombre } },
      create: { empresaId, nombre, codigoSunat: code, activo: true },
      update: { codigoSunat: code, activo: true },
    });
    return res.json(toApiShape(row));
  } catch (error) {
    console.error(error);
    return res.status(500).json({ error: String(error) });
  }
});
router.delete('/tipos-comprobante/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    const result = await prisma.tipoComprobante.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: false } });
    if (!result.count) return res.status(404).json({ error: 'Tipo de comprobante no encontrado.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo desactivar el tipo de comprobante.' }); }
});
router.patch('/tipos-comprobante/:id/estado', checkPermiso('movimientos', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id || typeof req.body?.activo !== 'boolean') return res.status(400).json({ error: 'ID o estado inválido.' });
  try {
    const result = await prisma.tipoComprobante.updateMany({ where: { id, empresaId: req.empresaId! }, data: { activo: req.body.activo } });
    if (!result.count) return res.status(404).json({ error: 'Tipo de comprobante no encontrado.' });
    return res.json({ success: true });
  } catch { return res.status(500).json({ error: 'No se pudo actualizar el tipo de comprobante.' }); }
});


router.get('/areas', checkPermiso('movimientos', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.area.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/areas', checkPermiso('movimientos', 'editar'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.area.create({ data: { empresaId: req.empresaId!, nombre: String(req.body.nombre).toUpperCase().trim() } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.delete('/areas/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try { await prisma.area.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
  catch { return res.status(500).json({ error: 'No se puede eliminar el área.' }); }
});

router.get('/proyectos', checkPermiso('movimientos', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.proyecto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/proyectos', checkPermiso('movimientos', 'editar'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.proyecto.create({ data: { empresaId: req.empresaId!, nombre: String(req.body.nombre).toUpperCase().trim() } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.delete('/proyectos/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try { await prisma.proyecto.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
  catch { return res.status(500).json({ error: 'No se puede eliminar el proyecto.' }); }
});

export default router;
