import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';

const router = Router();

router.get('/tipos-tercero', checkPermiso('terceros', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.tipoTercero.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/tipos-tercero', checkPermiso('terceros', 'editar'), async (req, res) => {
  try {
    const nombre = String(req.body.nombre).toUpperCase().trim();
    return res.json(toApiShape(await prisma.tipoTercero.create({ data: { empresaId: req.empresaId!, nombre } })));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.json({ success: true });
    return res.status(500).json({ error: String(error) });
  }
});
router.delete('/tipos-tercero/:id', checkPermiso('terceros', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try { await prisma.tipoTercero.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
  catch { return res.status(500).json({ error: 'No se puede eliminar el tipo. Puede estar en uso.' }); }
});


router.get('/terceros', checkPermiso('terceros', 'ver'), async (req, res) => {
  try { return res.json(toApiShape(await prisma.tercero.findMany({ where: { empresaId: req.empresaId! }, orderBy: { id: 'desc' } }))); }
  catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.post('/terceros', checkPermiso('terceros', 'crear'), async (req, res) => {
  try {
    const { tipo_tercero, documento_identidad, razon_social, direccion, telefono, email, tipo_documento_sunat = '6' } = req.body;
    const row = await prisma.tercero.create({
      data: { empresaId: req.empresaId!, tipoTercero: tipo_tercero, documentoIdentidad: documento_identidad, razonSocial: razon_social, direccion, telefono, email, tipoDocumentoSunat: tipo_documento_sunat },
    });
    return res.json(toApiShape(row));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.put('/terceros/:id', checkPermiso('terceros', 'editar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    const { tipo_tercero, documento_identidad, razon_social, direccion, telefono, email, tipo_documento_sunat = '6' } = req.body;
    const updated = await prisma.tercero.updateMany({
      where: { id, empresaId: req.empresaId! },
      data: { tipoTercero: tipo_tercero, documentoIdentidad: documento_identidad, razonSocial: razon_social, direccion, telefono, email, tipoDocumentoSunat: tipo_documento_sunat },
    });
    if (!updated.count) return res.status(404).json({ error: 'Tercero no encontrado' });
    return res.json(toApiShape(await prisma.tercero.findUniqueOrThrow({ where: { empresaId_id: { empresaId: req.empresaId!, id } } })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});
router.delete('/terceros/:id', checkPermiso('terceros', 'eliminar'), async (req, res) => {
  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ error: 'ID inválido' });
  try {
    if (await prisma.movimientoCabecera.count({ where: { empresaId: req.empresaId!, terceroId: id } })) {
      return res.status(400).json({ error: 'No se puede eliminar un tercero con movimientos registrados.' });
    }
    await prisma.tercero.deleteMany({ where: { id, empresaId: req.empresaId! } });
    return res.json({ success: true });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});


router.post('/terceros/bulk', checkPermiso('terceros', 'crear'), async (req, res) => {
  const { terceros } = req.body;
  if (!Array.isArray(terceros)) return res.status(400).json({ error: 'La data enviada no es un array' });
  try {
    let count = 0;
    await prisma.$transaction(async (tx) => {
      const empresaId = req.empresaId!;
      for (const item of terceros) {
        const { tipo_tercero = 'CLIENTE', documento_identidad, razon_social, direccion = '', telefono = '', email = '', tipo_documento_sunat = '6' } = item;
        if (!documento_identidad || !razon_social) continue;
        const tipoTercero = String(tipo_tercero).toUpperCase().trim();
        await tx.tipoTercero.upsert({
          where: { empresaId_nombre: { empresaId, nombre: tipoTercero } },
          create: { empresaId, nombre: tipoTercero },
          update: {},
        });
        await tx.tercero.upsert({
          where: { empresaId_documentoIdentidad: { empresaId, documentoIdentidad: String(documento_identidad).trim() } },
          create: {
            empresaId,
            tipoTercero,
            documentoIdentidad: String(documento_identidad).trim(),
            razonSocial: String(razon_social).trim(),
            direccion: String(direccion).trim(),
            telefono: String(telefono).trim(),
            email: String(email).trim(),
            tipoDocumentoSunat: String(tipo_documento_sunat).trim(),
          },
          update: {
            tipoTercero,
            razonSocial: String(razon_social).trim(),
            direccion: String(direccion).trim(),
            telefono: String(telefono).trim(),
            email: String(email).trim(),
            tipoDocumentoSunat: String(tipo_documento_sunat).trim(),
          },
        });
        count++;
      }
    });
    return res.json({ success: true, count });
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

export default router;
