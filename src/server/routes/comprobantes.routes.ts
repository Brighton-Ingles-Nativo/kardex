import { Router } from 'express';
import fs from 'fs';
import path from 'path';
import multer from 'multer';
import { checkPermiso } from '../middleware/checkPermiso.js';
import { comprobanteUrl } from '../comprobantes.js';

const router = Router();

const storage = multer.diskStorage({
  destination: (req, _file, cb) => {
    if (!req.empresaId) return cb(new Error('Empresa activa requerida'), '');
    const dir = path.join('uploads', 'empresas', String(req.empresaId), 'comprobantes');
    if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
    cb(null, dir);
  },
  filename: (_req, file, cb) => {
    const suffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
    cb(null, suffix + path.extname(file.originalname));
  },
});

const upload = multer({
  storage,
  fileFilter: (_req, file, cb) => file.mimetype === 'application/pdf'
    ? cb(null, true)
    : cb(new Error('Solo se permiten archivos PDF')),
  limits: { fileSize: 5 * 1024 * 1024 },
});

router.post('/upload-comprobante', checkPermiso('movimientos', 'crear'), (req, res) => {
  upload.single('documento')(req, res, (error) => {
    if (error instanceof multer.MulterError) {
      return res.status(400).json({ error: `Error de carga: ${error.message}` });
    }
    if (error) return res.status(500).json({ error: `Error inesperado: ${error.message}` });
    if (!req.file) return res.status(400).json({ error: 'No se subió ningún archivo' });
    return res.json({
      filename: req.file.filename,
      path: comprobanteUrl(req.file.filename, req.empresaId!)!,
    });
  });
});

router.get('/archivos/comprobantes/:filename', checkPermiso('movimientos', 'ver'), async (req, res) => {
  const filename = req.params.filename;
  if (path.basename(filename) !== filename || !/^\d+-\d+\.pdf$/i.test(filename)) {
    return res.status(400).json({ error: 'Nombre de archivo inválido' });
  }

  const empresaId = req.empresaId!;
  try {
    let absolutePath = path.resolve('uploads', 'empresas', String(empresaId), 'comprobantes', filename);
    if (!fs.existsSync(absolutePath)) {
      if (req.empresa?.codigo !== 'PALMA_DEL_RIO') {
        return res.status(404).json({ error: 'Archivo no encontrado' });
      }
      absolutePath = path.resolve('uploads', 'comprobantes', filename);
    }
    if (!fs.existsSync(absolutePath)) return res.status(404).json({ error: 'Archivo no encontrado' });

    res.setHeader('Cache-Control', 'private, no-store');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    return res.sendFile(absolutePath, (error) => {
      if (error && !res.headersSent) res.status(404).json({ error: 'Archivo no encontrado' });
    });
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

export default router;
