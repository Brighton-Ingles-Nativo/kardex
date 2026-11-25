import { Router } from 'express';
import { prisma } from '../prisma.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { parseId, toApiShape } from '../orm-utils.js';

const router = Router();

router.get('/kardex/:productoId', checkPermiso('kardex', 'ver'), async (req, res) => {
  const productoId = parseId(req.params.productoId);
  if (!productoId) return res.status(400).json({ error: 'ID inválido' });
  try {
    const entries = await prisma.kardex.findMany({
      where: { empresaId: req.empresaId!, productoId },
      include: { movimientoDetalle: { include: { cabecera: true } } },
      orderBy: { fecha: 'asc' },
    });
    return res.json(entries.map(({ movimientoDetalle, ...entry }) => toApiShape({
      ...entry,
      tipoComprobante: movimientoDetalle?.cabecera?.tipoComprobante ?? null,
      serieComprobante: movimientoDetalle?.cabecera?.serieComprobante ?? null,
      numeroComprobante: movimientoDetalle?.cabecera?.numeroComprobante ?? null,
      codigoOperacionSunat: movimientoDetalle?.cabecera?.codigoOperacionSunat ?? null,
    })));
  } catch (error) { return res.status(500).json({ error: String(error) }); }
});

export default router;
