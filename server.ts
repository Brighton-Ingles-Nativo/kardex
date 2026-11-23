import express from 'express';
import path from 'path';
import cors from 'cors';
import dotenv from 'dotenv';
import multer from 'multer';
import fs from 'fs';
import type { Prisma } from './src/generated/prisma/client';
import { prisma } from './src/server/prisma.js';
import { initAuthTables } from './src/server/initAuth.js';
import { initDB } from './src/server/initDB.js';
import authRoutes from './src/server/routes/auth.routes.js';
import empresasRoutes from './src/server/routes/empresas.routes.js';
import usuariosRoutes from './src/server/routes/usuarios.routes.js';
import rolesRoutes from './src/server/routes/roles.routes.js';
import { requireEmpresa, verifySession } from './src/server/middleware/auth.js';
import { checkPermiso } from './src/server/middleware/checkPermiso.js';
import { isUniqueConstraintError, parseId, toApiShape } from './src/server/orm-utils.js';

dotenv.config();

type TransactionClient = Prisma.TransactionClient;
type MovementHeader = {
  id: number;
  empresaId: number;
  tipoOperacion: string;
  estado: string | null;
  moneda: string | null;
  tipoCambio: number | null;
};
type MovementDetail = {
  id: number;
  productoId: number | null;
  cantidad: number;
  costoUnitario: number;
  costoTotal: number;
};

async function applyKardex(
  tx: TransactionClient,
  detail: MovementDetail,
  header: MovementHeader,
  isReversal = false,
) {
  if (detail.productoId === null) throw new Error('El detalle no tiene producto asociado');
  const product = await tx.producto.findUnique({
    where: { empresaId_id: { empresaId: header.empresaId, id: detail.productoId } },
  });
  if (!product) throw new Error(`Producto ${detail.productoId} no encontrado`);

  const quantity = Number(detail.cantidad);
  const unitCost = Number(detail.costoUnitario);
  const totalCost = Number(detail.costoTotal);
  let kardexQuantity = header.tipoOperacion === 'SALIDA' ? -quantity : quantity;
  let effectiveTotalCost = header.tipoOperacion === 'SALIDA' ? -totalCost : totalCost;
  if (isReversal) {
    kardexQuantity = -kardexQuantity;
    effectiveTotalCost = -effectiveTotalCost;
  }

  const currentStock = Number(product.stockActual ?? 0);
  const currentAverageCost = Number(product.costoPromedio ?? 0);
  const newStock = currentStock + kardexQuantity;
  if (newStock < 0) throw new Error(`Stock insuficiente para producto ${product.nombre}`);

  let balanceTotalCost = currentStock * currentAverageCost + effectiveTotalCost;
  if (newStock <= 0.0001) balanceTotalCost = 0;
  const newAverageCost = newStock > 0 ? balanceTotalCost / newStock : currentAverageCost;
  const operation = isReversal ? `ANULACION ${header.tipoOperacion}` : header.tipoOperacion;

  await tx.kardex.create({
    data: {
      empresaId: header.empresaId,
      productoId: product.id,
      movimientoDetalleId: detail.id,
      tipoOperacion: operation,
      cantidad: kardexQuantity,
      costoUnitario: unitCost,
      costoTotal: effectiveTotalCost,
      saldoCantidad: newStock,
      saldoCostoUnitario: newAverageCost,
      saldoCostoTotal: balanceTotalCost,
    },
  });
  await tx.producto.update({
    where: { empresaId_id: { empresaId: header.empresaId, id: product.id } },
    data: { stockActual: newStock, costoPromedio: newAverageCost },
  });
}

async function serializableTransaction<T>(operation: (tx: TransactionClient) => Promise<T>): Promise<T> {
  for (let attempt = 0; ; attempt++) {
    try {
      return await prisma.$transaction(operation, { isolationLevel: 'Serializable' });
    } catch (error) {
      const isConflict = typeof error === 'object' && error !== null && 'code' in error && error.code === 'P2034';
      if (!isConflict || attempt >= 2) throw error;
    }
  }
}

function nullableId(value: unknown): number | null {
  if (value === undefined || value === null || value === '') return null;
  const id = Number(value);
  return Number.isSafeInteger(id) && id > 0 ? id : null;
}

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

function comprobanteUrl(filePath: string | null, empresaId: number): string | null {
  if (!filePath) return null;
  const filename = path.basename(filePath);
  if (!/^\d+-\d+\.pdf$/i.test(filename)) return null;
  return `/api/archivos/comprobantes/${encodeURIComponent(filename)}?empresaId=${empresaId}`;
}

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

async function startServer() {
  const app = express();
  const port = process.env.PORT ? Number(process.env.PORT) : 3001;
  if (Number.isNaN(port)) throw new Error('PORT inválido');

  const configuredOrigins = (process.env.CORS_ORIGINS || '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
  const allowedOrigins = new Set([
    ...configuredOrigins,
    ...(process.env.NODE_ENV === 'production' ? [] : [
      'http://localhost:5173',
      'http://127.0.0.1:5173',
    ]),
  ]);

  await initAuthTables();
  await initDB();
  app.use(cors({
    origin: (origin, callback) => {
      if (!origin || allowedOrigins.has(origin)) return callback(null, true);
      return callback(null, false);
    },
    credentials: true,
  }));
  app.use(express.json());
  app.use('/api/auth', authRoutes);

  app.get('/api/health', (_req, res) => res.json({ status: 'ok', db: 'postgres' }));

  app.use('/api', verifySession, requireEmpresa);
  app.use('/api/empresas', empresasRoutes);
  app.use('/api/usuarios', usuariosRoutes);
  app.use('/api/roles', rolesRoutes);

  app.post('/api/upload-comprobante', checkPermiso('movimientos', 'crear'), (req, res) => {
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

  app.get('/api/archivos/comprobantes/:filename', checkPermiso('movimientos', 'ver'), async (req, res) => {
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

  app.get('/api/unidades', checkPermiso('productos', 'ver'), async (req, res) => {
    try {
      return res.json(toApiShape(await prisma.unidadMedida.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } })));
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/unidades', checkPermiso('productos', 'editar'), async (req, res) => {
    try {
      const unit = await prisma.unidadMedida.create({ data: { empresaId: req.empresaId!, nombre: String(req.body.nombre).toUpperCase().trim() } });
      return res.json(toApiShape(unit));
    } catch { return res.status(500).json({ error: 'Error al agregar unidad o la unidad ya existe' }); }
  });
  app.delete('/api/unidades/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) return res.status(400).json({ error: 'ID inválido' });
    try { await prisma.unidadMedida.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
    catch { return res.status(500).json({ error: 'No se puede eliminar la unidad. Puede estar en uso.' }); }
  });

  app.get('/api/tipos-existencia', checkPermiso('productos', 'ver'), async (req, res) => {
    try {
      return res.json(toApiShape(await prisma.tipoExistencia.findMany({ where: { empresaId: req.empresaId! }, orderBy: { codigoSunat: 'asc' } })));
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/tipos-existencia', checkPermiso('productos', 'editar'), async (req, res) => {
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
  app.delete('/api/tipos-existencia/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) return res.status(400).json({ error: 'ID inválido' });
    try { await prisma.tipoExistencia.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
    catch { return res.status(500).json({ error: 'No se puede eliminar el tipo. Puede estar en uso.' }); }
  });

  app.get('/api/productos', checkPermiso('productos', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.producto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { id: 'desc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/productos', checkPermiso('productos', 'crear'), async (req, res) => {
    try {
      const { codigo, nombre, unidad_medida, tipo_mercaderia, stock_minimo = 0, codigo_existencia_sunat = '01' } = req.body;
      const product = await prisma.producto.create({
        data: { empresaId: req.empresaId!, codigo, nombre, unidadMedida: unidad_medida, tipoMercaderia: tipo_mercaderia, stockMinimo: Number(stock_minimo), codigoExistenciaSunat: String(codigo_existencia_sunat) },
      });
      return res.json(toApiShape(product));
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/productos/bulk', checkPermiso('productos', 'crear'), async (req, res) => {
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
  app.put('/api/productos/:id', checkPermiso('productos', 'editar'), async (req, res) => {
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
  app.delete('/api/productos/:id', checkPermiso('productos', 'eliminar'), async (req, res) => {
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

  app.get('/api/tipos-tercero', checkPermiso('terceros', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.tipoTercero.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/tipos-tercero', checkPermiso('terceros', 'editar'), async (req, res) => {
    try {
      const nombre = String(req.body.nombre).toUpperCase().trim();
      return res.json(toApiShape(await prisma.tipoTercero.create({ data: { empresaId: req.empresaId!, nombre } })));
    } catch (error) {
      if (isUniqueConstraintError(error)) return res.json({ success: true });
      return res.status(500).json({ error: String(error) });
    }
  });
  app.delete('/api/tipos-tercero/:id', checkPermiso('terceros', 'eliminar'), async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) return res.status(400).json({ error: 'ID inválido' });
    try { await prisma.tipoTercero.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
    catch { return res.status(500).json({ error: 'No se puede eliminar el tipo. Puede estar en uso.' }); }
  });

  app.get('/api/tipos-operacion', checkPermiso('movimientos', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.tipoOperacion.findMany({ where: { empresaId: req.empresaId! }, orderBy: { codigoSunat: 'asc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/tipos-operacion', checkPermiso('movimientos', 'editar'), async (req, res) => {
    try {
      const { nombre, codigo_sunat, tipo_movimiento } = req.body;
      const empresaId = req.empresaId!;
      const row = await prisma.tipoOperacion.upsert({
        where: { empresaId_codigoSunat: { empresaId, codigoSunat: String(codigo_sunat) } },
        create: { empresaId, codigoSunat: String(codigo_sunat), nombre: String(nombre).toUpperCase().trim(), tipoMovimiento: tipo_movimiento },
        update: { nombre: String(nombre).toUpperCase().trim(), tipoMovimiento: tipo_movimiento },
      });
      return res.json(toApiShape(row));
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.delete('/api/tipos-operacion/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) return res.status(400).json({ error: 'ID inválido' });
    try { await prisma.tipoOperacion.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
    catch { return res.status(500).json({ error: 'No se puede eliminar el tipo. Puede estar en uso.' }); }
  });

  app.get('/api/tipos-comprobante', checkPermiso('movimientos', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.tipoComprobante.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/tipos-comprobante', checkPermiso('movimientos', 'editar'), async (req, res) => {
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
        create: { empresaId, nombre, codigoSunat: code },
        update: { codigoSunat: code },
      });
      return res.json(toApiShape(row));
    } catch (error) {
      console.error(error);
      return res.status(500).json({ error: String(error) });
    }
  });
  app.delete('/api/tipos-comprobante/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) return res.status(400).json({ error: 'ID inválido' });
    try { await prisma.tipoComprobante.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
    catch { return res.status(500).json({ error: 'No se puede eliminar el tipo. Puede estar en uso.' }); }
  });

  app.get('/api/terceros', checkPermiso('terceros', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.tercero.findMany({ where: { empresaId: req.empresaId! }, orderBy: { id: 'desc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/terceros', checkPermiso('terceros', 'crear'), async (req, res) => {
    try {
      const { tipo_tercero, documento_identidad, razon_social, direccion, telefono, email, tipo_documento_sunat = '6' } = req.body;
      const row = await prisma.tercero.create({
        data: { empresaId: req.empresaId!, tipoTercero: tipo_tercero, documentoIdentidad: documento_identidad, razonSocial: razon_social, direccion, telefono, email, tipoDocumentoSunat: tipo_documento_sunat },
      });
      return res.json(toApiShape(row));
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.put('/api/terceros/:id', checkPermiso('terceros', 'editar'), async (req, res) => {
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
  app.delete('/api/terceros/:id', checkPermiso('terceros', 'eliminar'), async (req, res) => {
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

  app.get('/api/areas', checkPermiso('movimientos', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.area.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/areas', checkPermiso('movimientos', 'editar'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.area.create({ data: { empresaId: req.empresaId!, nombre: String(req.body.nombre).toUpperCase().trim() } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.delete('/api/areas/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) return res.status(400).json({ error: 'ID inválido' });
    try { await prisma.area.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
    catch { return res.status(500).json({ error: 'No se puede eliminar el área.' }); }
  });

  app.get('/api/proyectos', checkPermiso('movimientos', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.proyecto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { nombre: 'asc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/proyectos', checkPermiso('movimientos', 'editar'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.proyecto.create({ data: { empresaId: req.empresaId!, nombre: String(req.body.nombre).toUpperCase().trim() } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.delete('/api/proyectos/:id', checkPermiso('movimientos', 'eliminar'), async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) return res.status(400).json({ error: 'ID inválido' });
    try { await prisma.proyecto.deleteMany({ where: { id, empresaId: req.empresaId! } }); return res.json({ success: true }); }
    catch { return res.status(500).json({ error: 'No se puede eliminar el proyecto.' }); }
  });

  app.post('/api/terceros/bulk', checkPermiso('terceros', 'crear'), async (req, res) => {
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

  app.get('/api/centros-costo', checkPermiso('centros_costo', 'ver'), async (req, res) => {
    try { return res.json(toApiShape(await prisma.centroCosto.findMany({ where: { empresaId: req.empresaId! }, orderBy: { codigo: 'asc' } }))); }
    catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.post('/api/centros-costo', checkPermiso('centros_costo', 'crear'), async (req, res) => {
    const { codigo, nombre, descripcion = '' } = req.body;
    if (!codigo || !nombre) return res.status(400).json({ error: 'Código y nombre son requeridos' });
    try {
      const row = await prisma.centroCosto.create({
        data: { empresaId: req.empresaId!, codigo: String(codigo).toUpperCase().trim(), nombre: String(nombre).trim(), descripcion: String(descripcion).trim() },
      });
      return res.json(toApiShape(row));
    } catch { return res.status(500).json({ error: 'El código ya existe o error interno.' }); }
  });
  app.put('/api/centros-costo/:id', checkPermiso('centros_costo', 'editar'), async (req, res) => {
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
  app.delete('/api/centros-costo/:id', checkPermiso('centros_costo', 'eliminar'), async (req, res) => {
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

  app.get('/api/centros-costo/:id/movimientos', checkPermiso('centros_costo', 'ver'), async (req, res) => {
    const centroCostoId = parseId(req.params.id);
    if (!centroCostoId) return res.status(400).json({ error: 'ID inválido' });
    try {
      const details = await prisma.movimientoDetalle.findMany({
        where: { empresaId: req.empresaId!, cabecera: { is: { empresaId: req.empresaId!, centroCostoId, estado: { not: 'ANULADO' } } } },
        include: {
          cabecera: { include: { tercero: true, area: true, proyecto: true } },
          producto: true,
        },
        orderBy: { cabecera: { fecha: 'desc' } },
      });
      const rows = details.flatMap((detail) => {
        const header = detail.cabecera;
        const product = detail.producto;
        if (!header || !product) return [];
        return [{
          id: header.id, fecha: header.fecha, tipo_operacion: header.tipoOperacion,
          codigo_operacion_sunat: header.codigoOperacionSunat, numero_comprobante: header.numeroComprobante,
          serie_comprobante: header.serieComprobante, tipo_comprobante: header.tipoComprobante,
          estado: header.estado, moneda: header.moneda,
          tercero_nombre: header.tercero?.razonSocial ?? null, area_nombre: header.area?.nombre ?? null,
          proyecto_nombre: header.proyecto?.nombre ?? null,
          cantidad: detail.cantidad, precio_unitario: detail.precioUnitario,
          porcentaje_descuento: detail.porcentajeDescuento, porcentaje_impuesto: detail.porcentajeImpuesto,
          costo_unitario: detail.costoUnitario, costo_total: detail.costoTotal,
          producto_codigo: product.codigo, producto_nombre: product.nombre,
        }];
      });
      return res.json(rows);
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });

  app.get('/api/movimientos', checkPermiso('movimientos', 'ver'), async (req, res) => {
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

  app.get('/api/movimientos/detalles', checkPermiso('movimientos', 'ver'), async (req, res) => {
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
        if (!product) return [];
        return [{
          id: header.id, fecha: header.fecha, tipo_operacion: header.tipoOperacion,
          codigo_operacion_sunat: header.codigoOperacionSunat, numero_comprobante: header.numeroComprobante,
          serie_comprobante: header.serieComprobante, tipo_comprobante: header.tipoComprobante,
          estado: header.estado, moneda: header.moneda, tipo_cambio: header.tipoCambio,
          observaciones: header.observaciones, tercero_nombre: header.tercero?.razonSocial ?? null,
          tercero_documento: header.tercero?.documentoIdentidad ?? null,
          area_nombre: header.area?.nombre ?? null, proyecto_nombre: header.proyecto?.nombre ?? null,
          centro_costo_nombre: header.centroCosto?.nombre ?? null,
          cantidad: detail.cantidad, precio_unitario: detail.precioUnitario,
          porcentaje_descuento: detail.porcentajeDescuento, porcentaje_impuesto: detail.porcentajeImpuesto,
          costo_unitario: detail.costoUnitario, costo_total: detail.costoTotal,
          producto_codigo: product.codigo, producto_nombre: product.nombre,
        }];
      }));
      return res.json(rows);
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });

  app.post('/api/movimientos', checkPermiso('movimientos', 'crear'), async (req: any, res) => {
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
      return res.json(toApiShape({ ...header, documentoPdf: comprobanteUrl(header.documentoPdf, empresaId) }));
    } catch (error) { return res.status(400).json({ error: String(error) }); }
  });

  app.get('/api/movimientos/pendientes-anulacion', checkPermiso('movimientos', 'ver'), async (_req, res) => {
    try {
      const total = await prisma.movimientoCabecera.count({ where: { empresaId: _req.empresaId!, estado: 'SOLICITUD_ANULACION' } });
      return res.json({ total });
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.get('/api/movimientos/solicitudes-anulacion', checkPermiso('movimientos', 'ver'), async (req, res) => {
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
          productoNombre: detail.producto?.nombre ?? null,
          unidadMedida: detail.producto?.unidadMedida ?? null,
        })),
      }))));
    } catch (error) { return res.status(500).json({ error: String(error) }); }
  });
  app.get('/api/movimientos/:id', checkPermiso('movimientos', 'ver'), async (req, res) => {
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

  app.put('/api/movimientos/:id', checkPermiso('movimientos', 'editar'), async (req: any, res) => {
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
      return res.json(toApiShape({ ...header, documentoPdf: comprobanteUrl(header.documentoPdf, empresaId) }));
    } catch (error) { return res.status(400).json({ error: String(error) }); }
  });

  app.put('/api/movimientos/:id/estado', checkPermiso('movimientos', 'editar'), async (req: any, res) => {
    const headerId = parseId(req.params.id);
    const empresaId = req.empresaId as number;
    const { estado } = req.body;
    const userId = req.usuario.id;
    if (!headerId) return res.status(400).json({ error: 'ID inválido' });
    try {
      const header = await serializableTransaction(async (tx) => {
        const movement = await tx.movimientoCabecera.findUnique({
          where: { empresaId_id: { empresaId, id: headerId } }, include: { detalles: { orderBy: { id: 'asc' } } },
        });
        if (!movement) throw new Error('Movimiento no encontrado');
      if (movement.estado === estado) {
        const { detalles: _detalles, ...headerOnly } = movement;
        return headerOnly;
      }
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

        return tx.movimientoCabecera.update({
          where: { empresaId_id: { empresaId, id: headerId } },
          data: { estado, usuarioId: userId },
        });
      });
      return res.json(toApiShape({ ...header, documentoPdf: comprobanteUrl(header.documentoPdf, req.empresaId!) }));
    } catch (error) { return res.status(400).json({ error: String(error) }); }
  });

  app.get('/api/kardex/:productoId', checkPermiso('kardex', 'ver'), async (req, res) => {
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

  app.get('/api/dashboard', checkPermiso('dashboard', 'ver'), async (req, res) => {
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

  const distPath = path.join(process.cwd(), 'dist');
  app.use(express.static(distPath));
  app.get('*', (_req, res) => {
    const indexPath = path.join(distPath, 'index.html');
    res.sendFile(indexPath, (error) => {
      if (error) res.status(404).send('Vite development server is running on port 5173. Go to http://localhost:5173/');
    });
  });

  app.listen(port, '0.0.0.0', () => console.log(`Server running on http://localhost:${port}`));
}

startServer().catch((error) => {
  console.error('No se pudo iniciar el backend:', error);
  process.exitCode = 1;
});
